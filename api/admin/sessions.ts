// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

import { requireSuperAdmin } from "../_lib/admin.js";
import { nowUnixSeconds, sendJson } from "../_lib/security.js";
import type { ApiRequest, ApiResponse, UserRole } from "../_lib/types.js";

export default async function handler(req: ApiRequest, res: ApiResponse): Promise<void> {
  const admin = await requireSuperAdmin(req, res, ["GET"]);
  if (!admin) {
    return;
  }

  try {
    const startedAt = Date.now();
    const now = nowUnixSeconds();

    const result = await admin.db.execute({
      sql:
        "SELECT s.id, u.username, u.role, s.last_seen_at, s.expires_at, s.created_at " +
        "FROM sessions s JOIN users u ON u.id = s.user_id " +
        "WHERE s.revoked_at IS NULL AND s.expires_at > ?1 " +
        "ORDER BY s.last_seen_at DESC LIMIT 200",
      args: [now],
    });

    const dbLatencyMs = Math.max(0, Date.now() - startedAt);

    const sessions = result.rows.map((row) => {
      const id = String(row["id"] ?? "");
      const role: UserRole = row["role"] === "superadmin" ? "superadmin" : "player";
      return {
        id,
        username: String(row["username"] ?? ""),
        role,
        last_seen_at: Number(row["last_seen_at"] ?? 0),
        expires_at: Number(row["expires_at"] ?? 0),
        created_at: Number(row["created_at"] ?? 0),
        is_current: id === admin.sessionId,
      };
    });

    sendJson(res, 200, {
      ok: true,
      server_time: now,
      db_latency_ms: dbLatencyMs,
      current_session_id: admin.sessionId,
      sessions,
    });
  } catch {
    sendJson(res, 500, { error: "No se pudieron consultar las sesiones activas." });
  }
}
