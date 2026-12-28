// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

import { randomBytes, randomUUID } from "node:crypto";
import { authenticateSession } from "../_lib/auth.js";
import { getOleada, validateOleadaWindow } from "../_lib/liga_catalog.js";
import {
  buildClearSessionCookie,
  enforceRateLimit,
  handleCorsAndOrigin,
  nowUnixSeconds,
  readJsonBody,
  sendJson,
} from "../_lib/security.js";
import { getDbClient } from "../_lib/turso.js";
import type {
  ApiRequest,
  ApiResponse,
  DbClient,
  LigaAttemptStartResponse,
} from "../_lib/types.js";

const ATTEMPT_TTL_SECONDS = 3600;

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

    const rl = await enforceRateLimit(db, `liga:start:${auth.user.id}`, 20, 5 * 60, 5 * 60);
    if (!rl.allowed) {
      res.setHeader("Retry-After", String(rl.retryAfter));
      sendJson(res, 429, { error: "Límite de inicios de intento excedido. Intenta más tarde." });
      return;
    }

    const parsed = await readJsonBody(req);
    if (!parsed.ok) {
      sendJson(res, parsed.status, { error: parsed.error });
      return;
    }

    const rawOleadaId = parsed.data["oleada_id"];
    if (typeof rawOleadaId !== "string") {
      sendJson(res, 400, { error: "oleada_id no es válido o no pertenece al catálogo." });
      return;
    }
    const oleadaId = rawOleadaId.trim();
    const oleada = getOleada(oleadaId);
    if (!oleada) {
      sendJson(res, 400, { error: "oleada_id no es válido o no pertenece al catálogo." });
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
    const expiresAt = now + ATTEMPT_TTL_SECONDS;
    const attemptId = randomUUID();
    const nonce = randomBytes(24).toString("base64url");

    await db.execute({
      sql:
        "INSERT INTO liga_attempts (id, user_id, oleada_id, nonce, started_at, expires_at, used_at) " +
        "VALUES (?1, ?2, ?3, ?4, ?5, ?6, NULL)",
      args: [attemptId, auth.user.id, oleadaId, nonce, now, expiresAt],
    });

    const payload: LigaAttemptStartResponse = {
      ok: true,
      attempt_nonce: nonce,
      oleada_id: oleadaId,
      started_at: now,
      expires_at: expiresAt,
    };

    sendJson(res, 201, payload as unknown as Record<string, unknown>);
  } catch {
    sendJson(res, 500, { error: "No se pudo iniciar el intento de la Liga." });
  }
}
