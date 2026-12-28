// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

import { authenticateSession } from "../_lib/auth.js";
import {
  enforceRateLimit,
  handleCorsAndOrigin,
  hashClientIp,
  sendJson,
} from "../_lib/security.js";
import { getDbClient } from "../_lib/turso.js";
import type {
  ApiRequest,
  ApiResponse,
  DbClient,
  LigaRankingEntry,
  LigaRankingResponse,
} from "../_lib/types.js";

const DEFAULT_LIMIT = 20;
const MAX_LIMIT = 50;
// Catálogo sincronizado con data/liga_oleadas.json
const VALID_OLEADA_IDS: ReadonlySet<string> = new Set(["med_os_01", "scada_red_01"]);

function getValidOleadaIds(): ReadonlySet<string> {
  return VALID_OLEADA_IDS;
}

function parseQueryParams(req: ApiRequest): {
  oleadaId: string | null;
  limit: number;
  offset: number;
  error: string | null;
} {
  let url: URL;
  try {
    url = new URL(req.url ?? "/", "http://localhost");
  } catch {
    return { oleadaId: null, limit: DEFAULT_LIMIT, offset: 0, error: "URL de consulta inválida." };
  }

  const oleadaId = (url.searchParams.get("oleada_id") ?? "").trim();
  if (!oleadaId) {
    return { oleadaId: null, limit: DEFAULT_LIMIT, offset: 0, error: "El parámetro oleada_id es obligatorio." };
  }
  if (!getValidOleadaIds().has(oleadaId)) {
    return { oleadaId: null, limit: DEFAULT_LIMIT, offset: 0, error: "oleada_id no pertenece al catálogo." };
  }

  const rawLimit = url.searchParams.get("limit");
  let limit = DEFAULT_LIMIT;
  if (rawLimit !== null && rawLimit.trim() !== "") {
    const parsedLimit = Number(rawLimit);
    if (!Number.isInteger(parsedLimit) || parsedLimit < 1 || parsedLimit > MAX_LIMIT) {
      return {
        oleadaId: null,
        limit: DEFAULT_LIMIT,
        offset: 0,
        error: `limit debe ser un entero entre 1 y ${MAX_LIMIT}.`,
      };
    }
    limit = parsedLimit;
  }

  const rawOffset = url.searchParams.get("offset");
  let offset = 0;
  if (rawOffset !== null && rawOffset.trim() !== "") {
    const parsedOffset = Number(rawOffset);
    if (!Number.isInteger(parsedOffset) || parsedOffset < 0) {
      return {
        oleadaId: null,
        limit: DEFAULT_LIMIT,
        offset: 0,
        error: "offset debe ser un entero >= 0.",
      };
    }
    offset = parsedOffset;
  }

  return { oleadaId, limit, offset, error: null };
}

function mapRankingRow(row: Record<string, unknown>): LigaRankingEntry {
  return {
    rank: Number(row["rank"] ?? 0),
    username: String(row["username"] ?? ""),
    puntaje_total: Number(row["puntaje_total"] ?? 0),
    checks_completados: Number(row["checks_completed"] ?? 0),
    total_checks: Number(row["total_checks"] ?? 0),
    reintentos: Number(row["reintentos"] ?? 0),
    tiempo_seg: Number(row["tiempo_seg"] ?? 0),
    submitted_at: Number(row["created_at"] ?? 0),
  };
}

const LEADERBOARD_CTE =
  "WITH ranked_per_user AS ( " +
  "  SELECT s.user_id, u.username, s.puntaje_total, s.checks_completed, s.total_checks, " +
  "         s.reintentos, s.tiempo_seg, s.created_at, " +
  "         ROW_NUMBER() OVER ( " +
  "           PARTITION BY s.user_id " +
  "           ORDER BY s.puntaje_total DESC, s.checks_completed DESC, s.reintentos ASC, s.tiempo_seg ASC, s.created_at ASC, s.user_id ASC " +
  "         ) AS rn " +
  "  FROM liga_submissions s " +
  "  JOIN users u ON u.id = s.user_id " +
  "  WHERE s.oleada_id = ?1 " +
  "), leaderboard AS ( " +
  "  SELECT user_id, username, puntaje_total, checks_completed, total_checks, reintentos, tiempo_seg, created_at, " +
  "         ROW_NUMBER() OVER ( " +
  "           ORDER BY puntaje_total DESC, checks_completed DESC, reintentos ASC, tiempo_seg ASC, created_at ASC, user_id ASC " +
  "         ) AS rank " +
  "  FROM ranked_per_user WHERE rn = 1 " +
  ") ";

async function loadMyBest(
  db: DbClient,
  oleadaId: string,
  userId: string
): Promise<LigaRankingEntry | null> {
  const res = await db.execute({
    sql:
      LEADERBOARD_CTE +
      "SELECT rank, username, puntaje_total, checks_completed, total_checks, reintentos, tiempo_seg, created_at " +
      "FROM leaderboard WHERE user_id = ?2 LIMIT 1",
    args: [oleadaId, userId],
  });
  const row = res.rows[0];
  return row ? mapRankingRow(row) : null;
}

export default async function handler(req: ApiRequest, res: ApiResponse): Promise<void> {
  if (!handleCorsAndOrigin(req, res, ["GET"])) {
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
    const ipHash = hashClientIp(req);
    const rl = await enforceRateLimit(db, `liga:ranking:${ipHash}`, 60, 5 * 60, 5 * 60);
    if (!rl.allowed) {
      res.setHeader("Retry-After", String(rl.retryAfter));
      sendJson(res, 429, { error: "Límite de consultas de ranking excedido. Intenta más tarde." });
      return;
    }

    const params = parseQueryParams(req);
    if (params.error || !params.oleadaId) {
      sendJson(res, 400, { error: params.error ?? "Parámetros inválidos." });
      return;
    }

    const [countRes, listRes] = await Promise.all([
      db.execute({
        sql: "SELECT COUNT(DISTINCT user_id) AS total FROM liga_submissions WHERE oleada_id = ?1",
        args: [params.oleadaId],
      }),
      db.execute({
        sql:
          LEADERBOARD_CTE +
          "SELECT rank, username, puntaje_total, checks_completed, total_checks, reintentos, tiempo_seg, created_at " +
          "FROM leaderboard ORDER BY rank ASC LIMIT ?2 OFFSET ?3",
        args: [params.oleadaId, params.limit, params.offset],
      }),
    ]);

    const total = Number(countRes.rows[0]?.["total"] ?? 0);
    const entries: LigaRankingEntry[] = listRes.rows.map(mapRankingRow);

    const payload: LigaRankingResponse = {
      ok: true,
      oleada_id: params.oleadaId,
      total,
      limit: params.limit,
      offset: params.offset,
      entries,
    };

    const auth = await authenticateSession(db, req);
    if (auth) {
      payload.my_best = await loadMyBest(db, params.oleadaId, auth.user.id);
    }

    sendJson(res, 200, payload as unknown as Record<string, unknown>);
  } catch {
    sendJson(res, 500, { error: "No se pudo consultar el ranking de la Liga." });
  }
}
