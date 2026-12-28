// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

import { createHash, randomUUID } from "node:crypto";
import { authenticateSession } from "../_lib/auth.js";
import {
  getCatalog,
  validateFlagFormat,
  validateOleadaWindow,
  type OleadaCatalogEntry,
} from "../_lib/liga_catalog.js";
import {
  buildClearSessionCookie,
  enforceRateLimit,
  getHeaderValue,
  handleCorsAndOrigin,
  hasDangerousKeys,
  isPlainObject,
  nowUnixSeconds,
  readJsonBody,
  sendJson,
} from "../_lib/security.js";
import { DatabaseError, getDbClient } from "../_lib/turso.js";
import type {
  ApiRequest,
  ApiResponse,
  DbClient,
  LigaSubmitResponse,
  SqlStatement,
} from "../_lib/types.js";

const MAX_REINTENTOS = 50;
const MAX_IDEMPOTENCY_KEY_LEN = 128;
const MAX_NONCE_LEN = 128;
const MAX_FLAG_LEN = 128;

interface ScoreBreakdown {
  puntaje_total: number;
  puntos_base_ganados: number;
  bono_tiempo: number;
  penalizacion_reintentos: number;
  checks_completados: number;
  total_checks: number;
  tiempo_seg: number;
}

// Fórmula exacta alineada con LigaTelemetria.calcular_puntaje (scripts/liga_telemetria.gd)
function calcularPuntaje(
  oleada: OleadaCatalogEntry,
  checksCompletados: number,
  tiempoSeg: number,
  reintentos: number
): ScoreBreakdown {
  const totalChecks = oleada.check_ids.size;
  const totalChecksDenom = Math.max(1, totalChecks);
  const checksOk = Math.max(0, Math.min(totalChecks, checksCompletados));
  const precision = Math.max(0, Math.min(1, checksOk / totalChecksDenom));

  const puntosBase = Math.max(0, oleada.puntos_base);
  const bonoMax = Math.max(0, oleada.bono_tiempo_max);
  const penReintento = Math.max(0, oleada.penalizacion_reintento);
  const duracionObj = Math.max(1, oleada.duracion_objetivo_seg);

  const tiempoLimpio = Math.max(0, tiempoSeg);
  const reintentosLimpios = Math.max(0, reintentos);
  const factorTiempo = Math.max(0, Math.min(1, 1 - tiempoLimpio / duracionObj));

  const baseGanada = Math.round(puntosBase * precision);
  const bonoTiempo = Math.round(bonoMax * factorTiempo * precision);
  const maxSinPenalizacion = baseGanada + bonoTiempo;
  const penalizacion = Math.max(0, Math.min(maxSinPenalizacion, reintentosLimpios * penReintento));
  const total = Math.max(0, Math.min(puntosBase + bonoMax, maxSinPenalizacion - penalizacion));

  return {
    puntaje_total: total,
    puntos_base_ganados: baseGanada,
    bono_tiempo: bonoTiempo,
    penalizacion_reintentos: penalizacion,
    checks_completados: checksOk,
    total_checks: totalChecks,
    tiempo_seg: Math.round(tiempoLimpio * 10) / 10,
  };
}

const LEADERBOARD_CTE =
  "WITH ranked_per_user AS ( " +
  "  SELECT s.user_id, s.puntaje_total, s.checks_completed, s.reintentos, s.tiempo_seg, s.created_at, " +
  "         ROW_NUMBER() OVER ( " +
  "           PARTITION BY s.user_id " +
  "           ORDER BY s.puntaje_total DESC, s.checks_completed DESC, s.reintentos ASC, s.tiempo_seg ASC, s.created_at ASC, s.user_id ASC " +
  "         ) AS rn " +
  "  FROM liga_submissions s " +
  "  WHERE s.oleada_id = ?1 " +
  "), leaderboard AS ( " +
  "  SELECT user_id, " +
  "         ROW_NUMBER() OVER ( " +
  "           ORDER BY puntaje_total DESC, checks_completed DESC, reintentos ASC, tiempo_seg ASC, created_at ASC, user_id ASC " +
  "         ) AS rank " +
  "  FROM ranked_per_user WHERE rn = 1 " +
  ") ";

async function getUserRank(db: DbClient, oleadaId: string, userId: string): Promise<number> {
  const res = await db.execute({
    sql: LEADERBOARD_CTE + "SELECT rank FROM leaderboard WHERE user_id = ?2 LIMIT 1",
    args: [oleadaId, userId],
  });
  return Number(res.rows[0]?.["rank"] ?? 0);
}

interface ExistingSubmissionRow {
  id: string;
  oleada_id: string;
  checks_completed: number;
  total_checks: number;
  tiempo_seg: number;
  reintentos: number;
  puntaje_total: number;
  payload_hash: string;
}

async function findExistingSubmission(
  db: DbClient,
  userId: string,
  idempotencyKey: string
): Promise<ExistingSubmissionRow | null> {
  const res = await db.execute({
    sql:
      "SELECT id, oleada_id, checks_completed, total_checks, tiempo_seg, reintentos, puntaje_total, payload_hash " +
      "FROM liga_submissions WHERE user_id = ?1 AND idempotency_key = ?2 LIMIT 1",
    args: [userId, idempotencyKey],
  });
  const row = res.rows[0];
  if (!row) {
    return null;
  }
  return {
    id: String(row["id"] ?? ""),
    oleada_id: String(row["oleada_id"] ?? ""),
    checks_completed: Number(row["checks_completed"] ?? 0),
    total_checks: Number(row["total_checks"] ?? 0),
    tiempo_seg: Number(row["tiempo_seg"] ?? 0),
    reintentos: Number(row["reintentos"] ?? 0),
    puntaje_total: Number(row["puntaje_total"] ?? 0),
    payload_hash: String(row["payload_hash"] ?? ""),
  };
}

async function respondWithExisting(
  db: DbClient,
  res: ApiResponse,
  existing: ExistingSubmissionRow,
  userId: string,
  expectedHash: string
): Promise<void> {
  if (existing.payload_hash !== expectedHash) {
    sendJson(res, 409, {
      error: "La idempotency_key ya fue utilizada con un payload diferente.",
    });
    return;
  }
  const oleada = getCatalog().get(existing.oleada_id);
  const breakdown = oleada
    ? calcularPuntaje(oleada, existing.checks_completed, existing.tiempo_seg, existing.reintentos)
    : {
        puntaje_total: existing.puntaje_total,
        puntos_base_ganados: 0,
        bono_tiempo: 0,
        penalizacion_reintentos: 0,
        checks_completados: existing.checks_completed,
        total_checks: existing.total_checks,
      };
  const rankActual = await getUserRank(db, existing.oleada_id, userId);
  const responseBody: LigaSubmitResponse = {
    ok: true,
    submission_id: existing.id,
    puntaje_total: existing.puntaje_total,
    puntos_base_ganados: breakdown.puntos_base_ganados,
    bono_tiempo: breakdown.bono_tiempo,
    penalizacion_reintentos: breakdown.penalizacion_reintentos,
    checks_completados: existing.checks_completed,
    total_checks: existing.total_checks,
    rank_actual: rankActual,
  };
  sendJson(res, 200, responseBody as unknown as Record<string, unknown>);
}

export default async function handler(req: ApiRequest, res: ApiResponse): Promise<void> {
  if (!handleCorsAndOrigin(req, res, ["POST"])) {
    return;
  }

  let db: DbClient;
  try {
    db = getDbClient();
  } catch {
    sendJson(res, 500, { error: "Servicio de base de datos no disponible." });
    return;
  }

  try {
    const auth = await authenticateSession(db, req);
    if (!auth) {
      res.setHeader("Set-Cookie", buildClearSessionCookie());
      sendJson(res, 401, { error: "Sesión no válida o expirada." });
      return;
    }

    const rl = await enforceRateLimit(db, `liga:submit:${auth.user.id}`, 10, 5 * 60, 5 * 60);
    if (!rl.allowed) {
      res.setHeader("Retry-After", String(rl.retryAfter));
      sendJson(res, 429, { error: "Límite de envíos a la Liga excedido. Intenta más tarde." });
      return;
    }

    const parsed = await readJsonBody(req);
    if (!parsed.ok) {
      sendJson(res, parsed.status, { error: parsed.error });
      return;
    }

    const body = parsed.data;
    if (!isPlainObject(body) || hasDangerousKeys(body)) {
      sendJson(res, 400, { error: "El cuerpo JSON no es válido." });
      return;
    }

    const bodyIdem = typeof body["idempotency_key"] === "string" ? body["idempotency_key"].trim() : "";
    const headerIdem = getHeaderValue(req, "idempotency-key").trim();
    if (bodyIdem && headerIdem && bodyIdem !== headerIdem) {
      sendJson(res, 400, { error: "idempotency_key en body y header Idempotency-Key no coinciden." });
      return;
    }
    const idempotencyKey = bodyIdem || headerIdem;
    if (!idempotencyKey || idempotencyKey.length > MAX_IDEMPOTENCY_KEY_LEN) {
      sendJson(res, 400, {
        error: `Se requiere idempotency_key válida (1..${MAX_IDEMPOTENCY_KEY_LEN} caracteres).`,
      });
      return;
    }

    const rawOleadaId = body["oleada_id"];
    if (typeof rawOleadaId !== "string") {
      sendJson(res, 400, { error: "oleada_id es obligatorio." });
      return;
    }
    const oleadaId = rawOleadaId.trim();
    const oleada = getCatalog().get(oleadaId);
    if (!oleada) {
      sendJson(res, 400, { error: "oleada_id no pertenece al catálogo." });
      return;
    }

    const now = nowUnixSeconds();
    const windowCheck = validateOleadaWindow(oleada, now);
    if (!windowCheck.ok) {
      sendJson(res, 403, {
        error: `La oleada ${oleadaId} no está activa (${windowCheck.status}).`,
      });
      return;
    }

    const rawTiempo = body["tiempo_seg"];
    const maxTiempoSeg = Math.max(3600, oleada.duracion_objetivo_seg * 20);
    if (typeof rawTiempo !== "number" || !Number.isFinite(rawTiempo) || rawTiempo < 0 || rawTiempo > maxTiempoSeg) {
      sendJson(res, 400, {
        error: `tiempo_seg debe ser un número finito entre 0 y ${maxTiempoSeg}.`,
      });
      return;
    }

    const rawReintentos = body["reintentos"];
    if (
      typeof rawReintentos !== "number" ||
      !Number.isInteger(rawReintentos) ||
      rawReintentos < 0 ||
      rawReintentos > MAX_REINTENTOS
    ) {
      sendJson(res, 400, {
        error: `reintentos debe ser un entero entre 0 y ${MAX_REINTENTOS}.`,
      });
      return;
    }

    const rawChecks = body["checks"];
    if (!Array.isArray(rawChecks)) {
      sendJson(res, 400, { error: "checks debe ser un arreglo de IDs de check." });
      return;
    }
    const seenChecks = new Set<string>();
    for (const item of rawChecks) {
      if (typeof item !== "string") {
        sendJson(res, 400, { error: "Cada elemento de checks debe ser un texto (ID de check)." });
        return;
      }
      const checkId = item.trim();
      if (!oleada.check_ids.has(checkId)) {
        sendJson(res, 400, { error: `Check no válido para la oleada ${oleadaId}: ${checkId}.` });
        return;
      }
      if (seenChecks.has(checkId)) {
        sendJson(res, 400, { error: `Check duplicado en la solicitud: ${checkId}.` });
        return;
      }
      seenChecks.add(checkId);
    }
    const normalizedChecks = [...seenChecks].sort();

    let attemptNonce: string | null = null;
    if (body["attempt_nonce"] !== undefined && body["attempt_nonce"] !== null) {
      if (typeof body["attempt_nonce"] !== "string") {
        sendJson(res, 400, { error: "attempt_nonce debe ser texto." });
        return;
      }
      const trimmedNonce = body["attempt_nonce"].trim();
      if (!trimmedNonce || trimmedNonce.length > MAX_NONCE_LEN) {
        sendJson(res, 400, { error: "attempt_nonce no es válido." });
        return;
      }
      attemptNonce = trimmedNonce;
    }

    let submittedFlag: string | null = null;
    if (body["flag"] !== undefined && body["flag"] !== null) {
      if (typeof body["flag"] !== "string") {
        sendJson(res, 400, { error: "flag debe ser texto." });
        return;
      }
      const trimmedFlag = body["flag"].trim();
      if (trimmedFlag.length > 0) {
        if (trimmedFlag.length > MAX_FLAG_LEN || !validateFlagFormat(trimmedFlag, oleada)) {
          sendJson(res, 400, { error: "Formato de bandera inválido. Se espera S7{...}." });
          return;
        }
        submittedFlag = trimmedFlag;
      }
    }

    const score = calcularPuntaje(oleada, normalizedChecks.length, rawTiempo, rawReintentos);
    const checksJson = JSON.stringify(normalizedChecks);
    const hashPayload: Record<string, unknown> = {
      oleada_id: oleadaId,
      checks: normalizedChecks,
      tiempo_seg: rawTiempo,
      reintentos: rawReintentos,
      attempt_nonce: attemptNonce,
    };
    if (submittedFlag !== null) {
      hashPayload["flag"] = submittedFlag;
    }
    const payloadHash = createHash("sha256")
      .update(JSON.stringify(hashPayload))
      .digest("hex");

    const existing = await findExistingSubmission(db, auth.user.id, idempotencyKey);
    if (existing) {
      await respondWithExisting(db, res, existing, auth.user.id, payloadHash);
      return;
    }

    if (attemptNonce) {
      const attemptRes = await db.execute({
        sql:
          "SELECT started_at, expires_at, used_at FROM liga_attempts " +
          "WHERE user_id = ?1 AND oleada_id = ?2 AND nonce = ?3 LIMIT 1",
        args: [auth.user.id, oleadaId, attemptNonce],
      });
      const attemptRow = attemptRes.rows[0];
      if (!attemptRow || attemptRow["used_at"] !== null || Number(attemptRow["expires_at"] ?? 0) <= now) {
        sendJson(res, 409, {
          error: "attempt_nonce no existe, no corresponde a la oleada, ya fue usado o expiró.",
        });
        return;
      }
      const startedAt = Number(attemptRow["started_at"] ?? now);
      const serverElapsed = Math.max(0, now - startedAt);
      const minExpected = Math.max(0, oleada.min_elapsed_sec);
      if (serverElapsed >= 5 && minExpected > 0 && rawTiempo < minExpected) {
        sendJson(res, 400, {
          error: `tiempo_seg (${rawTiempo}s) es inferior al mínimo esperado para este intento.`,
        });
        return;
      }
    }

    const submissionId = randomUUID();
    const stmts: SqlStatement[] = [];

    if (attemptNonce) {
      stmts.push({
        sql:
          "UPDATE liga_attempts SET used_at = ?4 " +
          "WHERE user_id = ?1 AND oleada_id = ?2 AND nonce = ?3 AND used_at IS NULL AND expires_at > ?4",
        args: [auth.user.id, oleadaId, attemptNonce, now],
      });
      stmts.push({
        sql:
          "INSERT INTO liga_submissions " +
          "(id, user_id, oleada_id, idempotency_key, checks_completed, total_checks, tiempo_seg, reintentos, puntaje_total, checks_json, payload_hash, created_at) " +
          "SELECT ?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11, ?12 WHERE changes() = 1",
        args: [
          submissionId,
          auth.user.id,
          oleadaId,
          idempotencyKey,
          score.checks_completados,
          score.total_checks,
          score.tiempo_seg,
          rawReintentos,
          score.puntaje_total,
          checksJson,
          payloadHash,
          now,
        ],
      });
    } else {
      stmts.push({
        sql:
          "INSERT INTO liga_submissions " +
          "(id, user_id, oleada_id, idempotency_key, checks_completed, total_checks, tiempo_seg, reintentos, puntaje_total, checks_json, payload_hash, created_at) " +
          "VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11, ?12)",
        args: [
          submissionId,
          auth.user.id,
          oleadaId,
          idempotencyKey,
          score.checks_completados,
          score.total_checks,
          score.tiempo_seg,
          rawReintentos,
          score.puntaje_total,
          checksJson,
          payloadHash,
          now,
        ],
      });
    }

    let results;
    try {
      results = await db.transaction(stmts);
    } catch (err: unknown) {
      if (err instanceof DatabaseError && err.code === "SQLITE_CONSTRAINT") {
        const raced = await findExistingSubmission(db, auth.user.id, idempotencyKey);
        if (raced) {
          await respondWithExisting(db, res, raced, auth.user.id, payloadHash);
          return;
        }
      }
      throw err;
    }

    if (attemptNonce && (results[0]?.rowsAffected ?? 0) === 0) {
      sendJson(res, 409, {
        error: "attempt_nonce no existe, no corresponde a la oleada, ya fue usado o expiró.",
      });
      return;
    }

    const rankActual = await getUserRank(db, oleadaId, auth.user.id);
    const responseBody: LigaSubmitResponse = {
      ok: true,
      submission_id: submissionId,
      puntaje_total: score.puntaje_total,
      puntos_base_ganados: score.puntos_base_ganados,
      bono_tiempo: score.bono_tiempo,
      penalizacion_reintentos: score.penalizacion_reintentos,
      checks_completados: score.checks_completados,
      total_checks: score.total_checks,
      rank_actual: rankActual,
    };

    sendJson(res, 200, responseBody as unknown as Record<string, unknown>);
  } catch {
    sendJson(res, 500, { error: "No se pudo registrar el resultado en la Liga." });
  }
}
