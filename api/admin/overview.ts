// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

import { requireSuperAdmin } from "../_lib/admin.js";
import { nowUnixSeconds, sendJson } from "../_lib/security.js";
import { INCIDENT_IDS, type ApiRequest, type ApiResponse, type IncidentId } from "../_lib/types.js";

interface RateLimitAggregate {
  scope: string;
  active_buckets: number;
  total_hits: number;
  blocked_buckets: number;
  max_blocked_until: number;
  latest_activity: number;
}

export default async function handler(req: ApiRequest, res: ApiResponse): Promise<void> {
  const admin = await requireSuperAdmin(req, res, ["GET"]);
  if (!admin) {
    return;
  }

  try {
    const startedAt = Date.now();
    const now = nowUnixSeconds();
    const active15mCutoff = now - 900;
    const online5mCutoff = now - 300;
    const rateWindowCutoff = now - 3600;

    const usersRes = await admin.db.execute({
      sql:
        "SELECT " +
        "COUNT(*) AS total, " +
        "SUM(CASE WHEN role = 'superadmin' THEN 1 ELSE 0 END) AS superadmins, " +
        "SUM(CASE WHEN last_seen_at >= ?1 THEN 1 ELSE 0 END) AS active_15m " +
        "FROM users",
      args: [active15mCutoff],
    });

    const sessionsRes = await admin.db.execute({
      sql:
        "SELECT " +
        "SUM(CASE WHEN revoked_at IS NULL AND expires_at > ?1 THEN 1 ELSE 0 END) AS active, " +
        "SUM(CASE WHEN revoked_at IS NULL AND expires_at > ?1 AND last_seen_at >= ?2 THEN 1 ELSE 0 END) AS online_5m, " +
        "SUM(CASE WHEN revoked_at IS NOT NULL THEN 1 ELSE 0 END) AS revoked " +
        "FROM sessions",
      args: [now, online5mCutoff],
    });

    const storyRes = await admin.db.execute({
      sql:
        "SELECT current_day, COUNT(*) AS users_count, " +
        "ROUND(AVG(integrity), 1) AS avg_integrity, " +
        "ROUND(AVG(flow_rate), 3) AS avg_flow_rate " +
        "FROM story_progress GROUP BY current_day ORDER BY current_day ASC",
    });

    const incidentsRes = await admin.db.execute({
      sql:
        "SELECT incident_id, " +
        "SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END) AS completed, " +
        "SUM(CASE WHEN status = 'in_progress' THEN 1 ELSE 0 END) AS in_progress, " +
        "SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END) AS pending " +
        "FROM incident_progress GROUP BY incident_id",
    });

    const rateRes = await admin.db.execute({
      sql:
        "SELECT bucket_key, hit_count, blocked_until, updated_at " +
        "FROM rate_limits WHERE updated_at >= ?1 OR blocked_until > ?2 " +
        "ORDER BY updated_at DESC LIMIT 500",
      args: [rateWindowCutoff, now],
    });

    const dbLatencyMs = Math.max(0, Date.now() - startedAt);

    const uRow = usersRes.rows[0];
    const sRow = sessionsRes.rows[0];

    const storyByDay = [1, 2, 3, 4].map((day) => {
      const match = storyRes.rows.find((r) => Number(r["current_day"] ?? 0) === day);
      return {
        current_day: day,
        users_count: Number(match?.["users_count"] ?? 0),
        avg_integrity: match ? Number(match["avg_integrity"] ?? 0) : 0,
        avg_flow_rate: match ? Number(match["avg_flow_rate"] ?? 0) : 0,
      };
    });

    const incMap = new Map<IncidentId, { completed: number; in_progress: number; pending: number }>();
    for (const row of incidentsRes.rows) {
      const idRaw = String(row["incident_id"] ?? "") as IncidentId;
      if (INCIDENT_IDS.includes(idRaw)) {
        incMap.set(idRaw, {
          completed: Number(row["completed"] ?? 0),
          in_progress: Number(row["in_progress"] ?? 0),
          pending: Number(row["pending"] ?? 0),
        });
      }
    }
    const incidentsByCode = INCIDENT_IDS.map((code) => {
      const stats = incMap.get(code) ?? { completed: 0, in_progress: 0, pending: 0 };
      return {
        incident_code: code,
        completed: stats.completed,
        in_progress: stats.in_progress,
        pending: stats.pending,
      };
    });

    // Agrupa por prefijo de categoría ("auth:login", "progress:sync", etc.) sin exponer ip_hash ni user_id
    const windowMap = new Map<string, RateLimitAggregate>();
    let totalBlockedBuckets = 0;
    for (const row of rateRes.rows) {
      const rawKey = String(row["bucket_key"] ?? "");
      const parts = rawKey.split(":");
      const scope = parts.slice(0, 2).join(":") || "other";
      const hits = Number(row["hit_count"] ?? 0);
      const blockedUntil = Number(row["blocked_until"] ?? 0);
      const updatedAt = Number(row["updated_at"] ?? 0);
      const isBlocked = blockedUntil > now;
      if (isBlocked) {
        totalBlockedBuckets += 1;
      }

      const current = windowMap.get(scope);
      if (!current) {
        windowMap.set(scope, {
          scope,
          active_buckets: 1,
          total_hits: hits,
          blocked_buckets: isBlocked ? 1 : 0,
          max_blocked_until: isBlocked ? blockedUntil : 0,
          latest_activity: updatedAt,
        });
      } else {
        current.active_buckets += 1;
        current.total_hits += hits;
        if (isBlocked) {
          current.blocked_buckets += 1;
          if (blockedUntil > current.max_blocked_until) {
            current.max_blocked_until = blockedUntil;
          }
        }
        if (updatedAt > current.latest_activity) {
          current.latest_activity = updatedAt;
        }
      }
    }

    const windows = Array.from(windowMap.values()).sort((a, b) => b.latest_activity - a.latest_activity);

    sendJson(res, 200, {
      ok: true,
      server_time: now,
      db_latency_ms: dbLatencyMs,
      actor: {
        id: admin.user.id,
        username: admin.user.username,
        role: admin.user.role,
      },
      users: {
        total: Number(uRow?.["total"] ?? 0),
        superadmins: Number(uRow?.["superadmins"] ?? 0),
        active_15m: Number(uRow?.["active_15m"] ?? 0),
      },
      sessions: {
        active: Number(sRow?.["active"] ?? 0),
        online_5m: Number(sRow?.["online_5m"] ?? 0),
        revoked: Number(sRow?.["revoked"] ?? 0),
      },
      progress: {
        story_by_day: storyByDay,
        incidents_by_code: incidentsByCode,
      },
      rate_limits: {
        total_buckets: rateRes.rows.length,
        blocked_buckets: totalBlockedBuckets,
        windows,
      },
    });
  } catch {
    sendJson(res, 500, { error: "No se pudo obtener la telemetría del sistema." });
  }
}
