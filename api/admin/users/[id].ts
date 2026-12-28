// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

import { authenticateSession } from "../../_lib/auth.js";
import {
  enforceRateLimit,
  handleCorsAndOrigin,
  nowUnixSeconds,
  readJsonBody,
  sendJson,
} from "../../_lib/security.js";
import { getDbClient } from "../../_lib/turso.js";
import {
  USER_PLANS,
  USER_PLAN_STATUSES,
  type ApiRequest,
  type ApiResponse,
  type DbClient,
  type UserPlan,
  type UserPlanStatus,
} from "../../_lib/types.js";

function extractUserId(req: ApiRequest): string {
  const fromQuery = req.query?.["id"];
  if (typeof fromQuery === "string" && fromQuery.trim()) {
    return fromQuery.trim();
  }
  if (Array.isArray(fromQuery) && typeof fromQuery[0] === "string" && fromQuery[0].trim()) {
    return fromQuery[0].trim();
  }
  if (typeof req.url === "string") {
    try {
      const pathname = new URL(req.url, "http://localhost").pathname;
      const parts = pathname.split("/").filter((part) => part.length > 0);
      const last = parts[parts.length - 1] ?? "";
      if (last && last !== "users") {
        return decodeURIComponent(last).trim();
      }
    } catch {
      return "";
    }
  }
  return "";
}

export default async function handler(req: ApiRequest, res: ApiResponse): Promise<void> {
  if (!handleCorsAndOrigin(req, res, ["PATCH"])) {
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

    const rl = await enforceRateLimit(db, `admin:users:patch:${auth.user.id}`, 30, 60, 60);
    if (!rl.allowed) {
      res.setHeader("Retry-After", String(rl.retryAfter));
      sendJson(res, 429, { error: "Demasiadas solicitudes. Intenta más tarde." });
      return;
    }

    if (auth.user.role !== "superadmin") {
      sendJson(res, 403, { error: "Acceso denegado: se requiere rol superadmin." });
      return;
    }

    const targetUserId = extractUserId(req);
    if (!targetUserId || targetUserId.length > 128) {
      sendJson(res, 400, { error: "ID de usuario inválido." });
      return;
    }

    const parsed = await readJsonBody(req);
    if (!parsed.ok) {
      sendJson(res, parsed.status, { error: parsed.error });
      return;
    }

    const body = parsed.data;
    const rawPlan = body["plan"];
    const rawStatus = body["status"];
    const rawExpiresAt = body["expires_at"];
    const revokeSessions = body["revoke_sessions"] === true;

    const hasPlanUpdate = rawPlan !== undefined;
    if (!hasPlanUpdate && !revokeSessions) {
      sendJson(res, 400, {
        error: "Debes indicar al menos 'plan' o 'revoke_sessions: true'.",
      });
      return;
    }

    let nextPlan: UserPlan | null = null;
    let nextStatus: UserPlanStatus = "active";
    let nextExpiresAt: number | null = null;

    if (hasPlanUpdate) {
      if (typeof rawPlan !== "string" || !USER_PLANS.includes(rawPlan as UserPlan)) {
        sendJson(res, 400, {
          error: "Plan inválido. Valores permitidos: free, pro, institution.",
        });
        return;
      }
      nextPlan = rawPlan as UserPlan;

      if (rawStatus !== undefined) {
        if (
          typeof rawStatus !== "string" ||
          !USER_PLAN_STATUSES.includes(rawStatus as UserPlanStatus)
        ) {
          sendJson(res, 400, {
            error: "Estado de plan inválido. Valores permitidos: active, past_due, cancelled, expired.",
          });
          return;
        }
        nextStatus = rawStatus as UserPlanStatus;
      }

      if (rawExpiresAt !== undefined && rawExpiresAt !== null) {
        if (typeof rawExpiresAt !== "number" || !Number.isInteger(rawExpiresAt) || rawExpiresAt < 0) {
          sendJson(res, 400, { error: "expires_at debe ser un entero Unix o null." });
          return;
        }
        nextExpiresAt = rawExpiresAt;
      }
    }

    const userRes = await db.execute({
      sql: "SELECT id FROM users WHERE id = ?1 LIMIT 1",
      args: [targetUserId],
    });
    if (!userRes.rows[0]) {
      sendJson(res, 404, { error: "Usuario no encontrado." });
      return;
    }

    const now = nowUnixSeconds();
    let revokedCount = 0;

    if (nextPlan !== null) {
      await db.execute({
        sql:
          "INSERT INTO user_plans (user_id, plan, status, expires_at, updated_at) " +
          "VALUES (?1, ?2, ?3, ?4, ?5) " +
          "ON CONFLICT(user_id) DO UPDATE SET " +
          "  plan = excluded.plan, " +
          "  status = excluded.status, " +
          "  expires_at = excluded.expires_at, " +
          "  updated_at = excluded.updated_at",
        args: [targetUserId, nextPlan, nextStatus, nextExpiresAt, now],
      });
    }

    if (revokeSessions) {
      const revokeRes = await db.execute({
        sql: "UPDATE sessions SET revoked_at = ?2 WHERE user_id = ?1 AND revoked_at IS NULL",
        args: [targetUserId, now],
      });
      revokedCount = revokeRes.rowsAffected;
    }

    sendJson(res, 200, {
      ok: true,
      user_id: targetUserId,
      plan_updated: nextPlan !== null,
      ...(nextPlan !== null
        ? { plan: nextPlan, status: nextStatus, expires_at: nextExpiresAt }
        : {}),
      revoked_sessions: revokedCount,
    });
  } catch {
    sendJson(res, 500, { error: "No se pudo actualizar el usuario." });
  }
}
