// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

import { authenticateSession } from "../_lib/auth.js";
import {
  enforceRateLimit,
  handleCorsAndOrigin,
  hashPassword,
  nowUnixSeconds,
  readJsonBody,
  sendJson,
  verifyPassword,
} from "../_lib/security.js";
import { getDbClient } from "../_lib/turso.js";
import type { ApiRequest, ApiResponse, DbClient } from "../_lib/types.js";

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
      sendJson(res, 401, { error: "No autenticado." });
      return;
    }

    const rl = await enforceRateLimit(db, `auth:change-password:${auth.user.id}`, 10, 15 * 60, 15 * 60);
    if (!rl.allowed) {
      res.setHeader("Retry-After", String(rl.retryAfter));
      sendJson(res, 429, { error: "Demasiados intentos. Intenta más tarde." });
      return;
    }

    const parsed = await readJsonBody(req);
    if (!parsed.ok) {
      sendJson(res, parsed.status, { error: parsed.error });
      return;
    }

    const currentPassword = parsed.data["current_password"];
    const newPassword = parsed.data["new_password"];

    if (typeof currentPassword !== "string" || typeof newPassword !== "string") {
      sendJson(res, 400, {
        error: "Se requieren current_password y new_password de tipo texto.",
      });
      return;
    }
    if (currentPassword.length === 0 || currentPassword.length > 128) {
      sendJson(res, 400, { error: "Contraseña actual inválida." });
      return;
    }
    if (newPassword.length < 10 || newPassword.length > 128) {
      sendJson(res, 400, {
        error: "La nueva contraseña debe tener entre 10 y 128 caracteres.",
      });
      return;
    }
    if (newPassword === currentPassword) {
      sendJson(res, 400, {
        error: "La nueva contraseña debe ser diferente a la actual.",
      });
      return;
    }

    const userRes = await db.execute({
      sql: "SELECT password_hash, password_salt FROM users WHERE id = ?1 LIMIT 1",
      args: [auth.user.id],
    });
    const row = userRes.rows[0];
    if (!row) {
      sendJson(res, 404, { error: "Usuario no encontrado." });
      return;
    }

    const storedHash = String(row["password_hash"] ?? "");
    const storedSalt = String(row["password_salt"] ?? "");
    if (!(await verifyPassword(currentPassword, storedHash, storedSalt))) {
      sendJson(res, 401, { error: "La contraseña actual es incorrecta." });
      return;
    }

    const { hashHex, saltHex } = await hashPassword(newPassword);
    const now = nowUnixSeconds();

    const txResults = await db.transaction([
      {
        sql:
          "UPDATE users " +
          "SET password_hash = ?2, password_salt = ?3, must_change_password = 0, updated_at = ?4 " +
          "WHERE id = ?1",
        args: [auth.user.id, hashHex, saltHex, now],
      },
      {
        sql:
          "UPDATE sessions " +
          "SET revoked_at = ?3 " +
          "WHERE user_id = ?1 AND id <> ?2 AND revoked_at IS NULL",
        args: [auth.user.id, auth.sessionId, now],
      },
    ]);

    const revokedOtherSessions = txResults[1]?.rowsAffected ?? 0;

    sendJson(res, 200, {
      ok: true,
      must_change_password: false,
      revoked_other_sessions: revokedOtherSessions,
    });
  } catch {
    sendJson(res, 500, { error: "No se pudo cambiar la contraseña." });
  }
}
