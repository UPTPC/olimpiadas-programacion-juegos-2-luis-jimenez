// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

import { authenticateSession } from "../_lib/auth.js";
import {
  enforceRateLimit,
  handleCorsAndOrigin,
  nowUnixSeconds,
  sendJson,
} from "../_lib/security.js";
import { getDbClient } from "../_lib/turso.js";
import type { ApiRequest, ApiResponse, DbClient } from "../_lib/types.js";

async function safeCountLigaSubmissions(db: DbClient): Promise<number> {
  try {
    const res = await db.execute({
      sql: "SELECT COUNT(*) AS total FROM liga_submissions",
    });
    return Number(res.rows[0]?.["total"] ?? 0);
  } catch {
    // Tolerante si la tabla liga_submissions aún no existe en la base de datos
    return 0;
  }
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

    const rl = await enforceRateLimit(db, `admin:overview:${auth.user.id}`, 60, 60, 60);
    if (!rl.allowed) {
      res.setHeader("Retry-After", String(rl.retryAfter));
      sendJson(res, 429, { error: "Demasiadas solicitudes. Intenta más tarde." });
      return;
    }

    if (auth.user.role !== "superadmin") {
      sendJson(res, 403, { error: "Acceso denegado: se requiere rol superadmin." });
      return;
    }

    const now = nowUnixSeconds();
    const cutoff24h = now - 24 * 60 * 60;
    const cutoff7d = now - 7 * 24 * 60 * 60;

    const usersRes = await db.execute({
      sql:
        "SELECT " +
        "  COUNT(*) AS total_users, " +
        "  COALESCE(SUM(CASE WHEN last_seen_at >= ?1 THEN 1 ELSE 0 END), 0) AS active_users_24h, " +
        "  COALESCE(SUM(CASE WHEN last_seen_at >= ?2 THEN 1 ELSE 0 END), 0) AS active_users_7d " +
        "FROM users",
      args: [cutoff24h, cutoff7d],
    });
    const usersRow = usersRes.rows[0];
    const totalUsers = Number(usersRow?.["total_users"] ?? 0);
    const activeUsers24h = Number(usersRow?.["active_users_24h"] ?? 0);
    const activeUsers7d = Number(usersRow?.["active_users_7d"] ?? 0);

    const byDayRes = await db.execute({
      sql:
        "SELECT COALESCE(sp.current_day, 1) AS day, COUNT(*) AS total " +
        "FROM users u LEFT JOIN story_progress sp ON sp.user_id = u.id " +
        "GROUP BY COALESCE(sp.current_day, 1)",
    });
    const byDay: Record<string, number> = {
      "1": 0,
      "2": 0,
      "3": 0,
      "4": 0,
      "5": 0,
      "6": 0,
      "7": 0,
    };
    for (const row of byDayRes.rows) {
      const dayNum = Math.min(7, Math.max(1, Number(row["day"] ?? 1)));
      const key = String(dayNum);
      byDay[key] = (byDay[key] ?? 0) + Number(row["total"] ?? 0);
    }

    const byPlanRes = await db.execute({
      sql:
        "SELECT COALESCE(p.plan, 'free') AS plan, COUNT(*) AS total " +
        "FROM users u LEFT JOIN user_plans p ON p.user_id = u.id " +
        "GROUP BY COALESCE(p.plan, 'free')",
    });
    const byPlan: Record<"free" | "pro" | "institution", number> = {
      free: 0,
      pro: 0,
      institution: 0,
    };
    for (const row of byPlanRes.rows) {
      const plan = String(row["plan"] ?? "free");
      const total = Number(row["total"] ?? 0);
      if (plan === "pro" || plan === "institution" || plan === "free") {
        byPlan[plan] = total;
      }
    }

    const totalLigaSubmissions = await safeCountLigaSubmissions(db);

    sendJson(res, 200, {
      ok: true,
      total_users: totalUsers,
      active_users_24h: activeUsers24h,
      active_users_7d: activeUsers7d,
      total_liga_submissions: totalLigaSubmissions,
      by_day: byDay,
      by_plan: byPlan,
    });
  } catch {
    sendJson(res, 500, { error: "No se pudo obtener el resumen administrativo." });
  }
}
