// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

import { randomUUID } from "node:crypto";
import { buildCreateSessionStatement, loadProgressSnapshot, validateCredentialsInput } from "../_lib/auth.js";
import {
  buildSessionCookie,
  enforceRateLimit,
  handleCorsAndOrigin,
  hashClientIp,
  hashPassword,
  nowUnixSeconds,
  readJsonBody,
  sendJson,
} from "../_lib/security.js";
import { DatabaseError, getDbClient } from "../_lib/turso.js";
import { INCIDENT_IDS, type ApiRequest, type ApiResponse, type SqlStatement } from "../_lib/types.js";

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
    const ipBucket = `auth:register:${hashClientIp(req)}`;
    const rl = await enforceRateLimit(db, ipBucket, 5, 15 * 60, 15 * 60);
    if (!rl.allowed) {
      res.setHeader("Retry-After", String(rl.retryAfter));
      sendJson(res, 429, { error: "Demasiados intentos de registro. Intenta más tarde." });
      return;
    }

    const parsed = await readJsonBody(req);
    if (!parsed.ok) {
      sendJson(res, parsed.status, { error: parsed.error });
      return;
    }

    if (Object.prototype.hasOwnProperty.call(parsed.data, "role")) {
      sendJson(res, 400, { error: "No se permite especificar el rol en el registro público." });
      return;
    }

    const creds = validateCredentialsInput(parsed.data);
    if (!creds.ok) {
      sendJson(res, 400, { error: creds.error });
      return;
    }

    const existing = await db.execute({
      sql: "SELECT id FROM users WHERE username = ?1 LIMIT 1",
      args: [creds.username],
    });
    if (existing.rows.length > 0) {
      sendJson(res, 409, { error: "El nombre de usuario no está disponible." });
      return;
    }

    const { hashHex, saltHex } = await hashPassword(creds.password);
    const now = nowUnixSeconds();
    const userId = randomUUID();
    const sessionPlan = buildCreateSessionStatement(userId, req, now);

    const stmts: SqlStatement[] = [
      {
        sql: "INSERT INTO users (id, username, role, password_hash, password_salt, created_at, updated_at, last_seen_at) VALUES (?1, ?2, 'user', ?3, ?4, ?5, ?5, ?5)",
        args: [userId, creds.username, hashHex, saltHex, now],
      },
      {
        sql: "INSERT INTO story_progress (user_id, current_day, integrity, flow_rate, trace_marker, flags_json, revision, updated_at) VALUES (?1, 1, 100, 0.0, '[RASTRO S7]', '{}', 1, ?2)",
        args: [userId, now],
      },
    ];

    for (const incidentId of INCIDENT_IDS) {
      stmts.push({
        sql: "INSERT INTO incident_progress (user_id, incident_id, status, state_json, completed_at, revision, updated_at) VALUES (?1, ?2, 'pending', '{}', NULL, 1, ?3)",
        args: [userId, incidentId, now],
      });
    }
    stmts.push(sessionPlan.stmt);

    await db.transaction(stmts);

    const snapshot = await loadProgressSnapshot(db, {
      id: userId,
      username: creds.username,
      role: "user",
      created_at: now,
      last_seen_at: now,
    });

    res.setHeader("Set-Cookie", buildSessionCookie(sessionPlan.rawToken, sessionPlan.maxAgeSeconds));
    sendJson(res, 201, {
      user: snapshot.user,
      story: snapshot.story,
      incidents: snapshot.incidents,
    });
  } catch (err: unknown) {
    if (err instanceof DatabaseError && err.code === "SQLITE_CONSTRAINT") {
      sendJson(res, 409, { error: "El nombre de usuario no está disponible." });
      return;
    }
    sendJson(res, 500, { error: "No se pudo completar el registro." });
  }
}
