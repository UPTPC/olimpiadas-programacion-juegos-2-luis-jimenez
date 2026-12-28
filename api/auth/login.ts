// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

import { createSession, loadProgressSnapshot, validateCredentialsInput } from "../_lib/auth.js";
import {
  buildSessionCookie,
  enforceRateLimit,
  handleCorsAndOrigin,
  hashClientIp,
  isNativeClient,
  readJsonBody,
  sendJson,
  verifyDummyPassword,
  verifyPassword,
} from "../_lib/security.js";
import { getDbClient } from "../_lib/turso.js";
import type { ApiRequest, ApiResponse, UserRole } from "../_lib/types.js";

const GENERIC_AUTH_ERROR = "Credenciales inválidas.";

export default async function handler(req: ApiRequest, res: ApiResponse): Promise<void> {
  if (!handleCorsAndOrigin(req, res, ["POST"])) {
    return;
  }

  let db;
  try {
    db = getDbClient();
  } catch {
    sendJson(res, 500, { error: "Servicio de base de datos no disponible." });
    return;
  }

  try {
    const ipBucket = `auth:login:${hashClientIp(req)}`;
    const rl = await enforceRateLimit(db, ipBucket, 10, 15 * 60, 15 * 60);
    if (!rl.allowed) {
      res.setHeader("Retry-After", String(rl.retryAfter));
      sendJson(res, 429, { error: "Demasiados intentos de inicio de sesión. Intenta más tarde." });
      return;
    }

    const parsed = await readJsonBody(req);
    if (!parsed.ok) {
      sendJson(res, parsed.status, { error: parsed.error });
      return;
    }

    const creds = validateCredentialsInput(parsed.data);
    if (!creds.ok) {
      await verifyDummyPassword("invalid-input-placeholder");
      sendJson(res, 401, { error: GENERIC_AUTH_ERROR });
      return;
    }

    const userRes = await db.execute({
      sql: "SELECT id, username, role, password_hash, password_salt, created_at, last_seen_at FROM users WHERE username = ?1 LIMIT 1",
      args: [creds.username],
    });
    const row = userRes.rows[0];

    if (!row) {
      await verifyDummyPassword(creds.password);
      sendJson(res, 401, { error: GENERIC_AUTH_ERROR });
      return;
    }

    const storedHash = String(row["password_hash"] ?? "");
    const storedSalt = String(row["password_salt"] ?? "");
    if (!(await verifyPassword(creds.password, storedHash, storedSalt))) {
      sendJson(res, 401, { error: GENERIC_AUTH_ERROR });
      return;
    }

    const userId = String(row["id"] ?? "");
    const role: UserRole = row["role"] === "superadmin" ? "superadmin" : "player";
    const sessionInfo = await createSession(db, userId, req);
    const snapshot = await loadProgressSnapshot(db, {
      id: userId,
      username: String(row["username"] ?? creds.username),
      role,
      created_at: Number(row["created_at"] ?? 0),
      last_seen_at: Math.floor(Date.now() / 1000),
    });

    res.setHeader("Set-Cookie", buildSessionCookie(sessionInfo.rawToken, sessionInfo.maxAgeSeconds));
    const responseBody: Record<string, unknown> = {
      user: snapshot.user,
      story: snapshot.story,
      incidents: snapshot.incidents,
    };
    if (isNativeClient(req)) {
      responseBody["session_token"] = sessionInfo.rawToken;
      responseBody["expires_in"] = sessionInfo.maxAgeSeconds;
    }
    sendJson(res, 200, responseBody);
  } catch {
    sendJson(res, 500, { error: "No se pudo iniciar sesión." });
  }
}
