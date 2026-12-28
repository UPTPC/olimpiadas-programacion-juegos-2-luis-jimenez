// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

import { authenticateSession, normalizeUserRole } from "../_lib/auth.js";
import {
  enforceRateLimit,
  handleCorsAndOrigin,
  nowUnixSeconds,
  sendJson,
} from "../_lib/security.js";
import { getDbClient } from "../_lib/turso.js";
import type { ApiRequest, ApiResponse, DbClient, SqlArg } from "../_lib/types.js";

function readQueryParam(req: ApiRequest, key: string): string {
  const fromQuery = req.query?.[key];
  if (typeof fromQuery === "string") {
    return fromQuery;
  }
  if (Array.isArray(fromQuery)) {
    return fromQuery[0] ?? "";
  }
  if (typeof req.url === "string") {
    try {
      const parsed = new URL(req.url, "http://localhost");
      return parsed.searchParams.get(key) ?? "";
    } catch {
      return "";
    }
  }
  return "";
}

function escapeLikePattern(raw: string): string {
  return raw.replace(/[\\%_]/g, "\\$&");
}

function parseBoundedInt(raw: string, fallback: number, min: number, max: number): number {
  if (!raw.trim()) {
    return fallback;
  }
  const parsed = Number.parseInt(raw, 10);
  if (!Number.isFinite(parsed)) {
    return fallback;
  }
  return Math.min(max, Math.max(min, parsed));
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
    const auth = await authenticateSession(db, req);
    if (!auth) {
      sendJson(res, 401, { error: "No autenticado." });
      return;
    }

    const rl = await enforceRateLimit(db, `admin:users:${auth.user.id}`, 60, 60, 60);
    if (!rl.allowed) {
      res.setHeader("Retry-After", String(rl.retryAfter));
      sendJson(res, 429, { error: "Demasiadas solicitudes. Intenta más tarde." });
      return;
    }

    if (auth.user.role !== "superadmin") {
      sendJson(res, 403, { error: "Acceso denegado: se requiere rol superadmin." });
      return;
    }

    const search = readQueryParam(req, "search").trim().slice(0, 64);
    const limit = parseBoundedInt(readQueryParam(req, "limit"), 50, 1, 100);
    const offset = parseBoundedInt(readQueryParam(req, "offset"), 0, 0, 1_000_000);
    const now = nowUnixSeconds();

    const hasSearch = search.length > 0;
    const likePattern = hasSearch ? `%${escapeLikePattern(search)}%` : "";

    const countRes = await db.execute({
      sql: hasSearch
        ? "SELECT COUNT(*) AS total FROM users WHERE username LIKE ?1 ESCAPE '\\'"
        : "SELECT COUNT(*) AS total FROM users",
      args: hasSearch ? [likePattern] : [],
    });
    const total = Number(countRes.rows[0]?.["total"] ?? 0);

    const listArgs: SqlArg[] = hasSearch
      ? [now, likePattern, limit, offset]
      : [now, limit, offset];

    const listSql = hasSearch
      ? "SELECT " +
        "  u.id, u.username, u.role, u.must_change_password, " +
        "  COALESCE(p.plan, 'free') AS plan, " +
        "  COALESCE(p.status, 'active') AS plan_status, " +
        "  p.expires_at AS plan_expires_at, " +
        "  COALESCE(sp.current_day, 1) AS current_day, " +
        "  u.created_at, u.last_seen_at, " +
        "  (SELECT COUNT(*) FROM sessions s WHERE s.user_id = u.id AND s.revoked_at IS NULL AND s.expires_at > ?1) AS sesiones_activas " +
        "FROM users u " +
        "LEFT JOIN user_plans p ON p.user_id = u.id " +
        "LEFT JOIN story_progress sp ON sp.user_id = u.id " +
        "WHERE u.username LIKE ?2 ESCAPE '\\' " +
        "ORDER BY u.created_at DESC, u.username ASC " +
        "LIMIT ?3 OFFSET ?4"
      : "SELECT " +
        "  u.id, u.username, u.role, u.must_change_password, " +
        "  COALESCE(p.plan, 'free') AS plan, " +
        "  COALESCE(p.status, 'active') AS plan_status, " +
        "  p.expires_at AS plan_expires_at, " +
        "  COALESCE(sp.current_day, 1) AS current_day, " +
        "  u.created_at, u.last_seen_at, " +
        "  (SELECT COUNT(*) FROM sessions s WHERE s.user_id = u.id AND s.revoked_at IS NULL AND s.expires_at > ?1) AS sesiones_activas " +
        "FROM users u " +
        "LEFT JOIN user_plans p ON p.user_id = u.id " +
        "LEFT JOIN story_progress sp ON sp.user_id = u.id " +
        "ORDER BY u.created_at DESC, u.username ASC " +
        "LIMIT ?2 OFFSET ?3";

    const listRes = await db.execute({ sql: listSql, args: listArgs });

    const users = listRes.rows.map((row) => ({
      id: String(row["id"] ?? ""),
      username: String(row["username"] ?? ""),
      role: normalizeUserRole(row["role"]),
      must_change_password: Boolean(Number(row["must_change_password"] ?? 0)),
      plan: String(row["plan"] ?? "free"),
      plan_status: String(row["plan_status"] ?? "active"),
      plan_expires_at:
        row["plan_expires_at"] === null || row["plan_expires_at"] === undefined
          ? null
          : Number(row["plan_expires_at"]),
      current_day: Number(row["current_day"] ?? 1),
      created_at: Number(row["created_at"] ?? 0),
      last_seen_at: Number(row["last_seen_at"] ?? 0),
      sesiones_activas: Number(row["sesiones_activas"] ?? 0),
    }));

    sendJson(res, 200, {
      ok: true,
      total,
      limit,
      offset,
      users,
    });
  } catch {
    sendJson(res, 500, { error: "No se pudo listar los usuarios." });
  }
}
