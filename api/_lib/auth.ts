// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

import { randomUUID } from "node:crypto";
import {
  extractSessionToken,
  generateSessionToken,
  getHeaderValue,
  hashClientIp,
  hashSessionToken,
  nowUnixSeconds,
} from "./security.js";
import {
  INCIDENT_IDS,
  type ApiRequest,
  type DbClient,
  type IncidentId,
  type IncidentProgressDTO,
  type IncidentStatus,
  type SessionSnapshot,
  type SqlStatement,
  type StoryProgressDTO,
  type UserPublic,
  type UserRole,
} from "./types.js";

export function normalizeUserRole(raw: unknown): UserRole {
  return raw === "superadmin" ? "superadmin" : "player";
}

export const SESSION_TTL_SECONDS = 60 * 60 * 24 * 7; // 7 días

const USERNAME_PATTERN = /^[A-Za-z0-9_.-]{3,24}$/;

export function validateCredentialsInput(
  body: Record<string, unknown>
): { ok: true; username: string; password: string } | { ok: false; error: string } {
  const rawUsername = body["username"];
  const rawPassword = body["password"];

  if (typeof rawUsername !== "string" || typeof rawPassword !== "string") {
    return { ok: false, error: "Se requieren username y password de tipo texto." };
  }
  const username = rawUsername.trim();
  if (!USERNAME_PATTERN.test(username)) {
    return {
      ok: false,
      error: "El username debe tener entre 3 y 24 caracteres válidos (letras, números, _ . -).",
    };
  }
  if (rawPassword.length < 10 || rawPassword.length > 128) {
    return {
      ok: false,
      error: "La contraseña debe tener entre 10 y 128 caracteres.",
    };
  }
  return { ok: true, username, password: rawPassword };
}

export function buildCreateSessionStatement(
  userId: string,
  req: ApiRequest,
  now: number
): { stmt: SqlStatement; rawToken: string; maxAgeSeconds: number } {
  const rawToken = generateSessionToken();
  const tokenHash = hashSessionToken(rawToken);
  const sessionId = randomUUID();
  const expiresAt = now + SESSION_TTL_SECONDS;
  const ipHash = hashClientIp(req);
  const ua = getHeaderValue(req, "user-agent").slice(0, 200) || null;

  const stmt: SqlStatement = {
    sql: "INSERT INTO sessions (id, user_id, token_hash, created_at, expires_at, revoked_at, last_seen_at, ip_hash, user_agent) VALUES (?1, ?2, ?3, ?4, ?5, NULL, ?4, ?6, ?7)",
    args: [sessionId, userId, tokenHash, now, expiresAt, ipHash, ua],
  };
  return { stmt, rawToken, maxAgeSeconds: SESSION_TTL_SECONDS };
}

export async function createSession(
  db: DbClient,
  userId: string,
  req: ApiRequest
): Promise<{ rawToken: string; maxAgeSeconds: number }> {
  const now = nowUnixSeconds();
  const built = buildCreateSessionStatement(userId, req, now);
  await db.transaction([
    built.stmt,
    {
      sql: "UPDATE users SET last_seen_at = ?2, updated_at = ?2 WHERE id = ?1",
      args: [userId, now],
    },
  ]);
  return { rawToken: built.rawToken, maxAgeSeconds: built.maxAgeSeconds };
}

export async function authenticateSession(
  db: DbClient,
  req: ApiRequest
): Promise<{ sessionId: string; user: UserPublic } | null> {
  const rawToken = extractSessionToken(req);
  if (!rawToken) {
    return null;
  }
  const tokenHash = hashSessionToken(rawToken);
  const now = nowUnixSeconds();

  const res = await db.execute({
    sql:
      "SELECT s.id AS session_id, u.id AS user_id, u.username, u.role, u.must_change_password, u.created_at, u.last_seen_at " +
      "FROM sessions s JOIN users u ON u.id = s.user_id " +
      "WHERE s.token_hash = ?1 AND s.revoked_at IS NULL AND s.expires_at > ?2 LIMIT 1",
    args: [tokenHash, now],
  });
  const row = res.rows[0];
  if (!row) {
    return null;
  }

  const sessionId = String(row["session_id"] ?? "");
  const userId = String(row["user_id"] ?? "");
  if (!sessionId || !userId) {
    return null;
  }

  await db.transaction([
    {
      sql: "UPDATE sessions SET last_seen_at = ?2 WHERE id = ?1",
      args: [sessionId, now],
    },
    {
      sql: "UPDATE users SET last_seen_at = ?2 WHERE id = ?1",
      args: [userId, now],
    },
  ]);

  return {
    sessionId,
    user: {
      id: userId,
      username: String(row["username"] ?? ""),
      role: normalizeUserRole(row["role"]),
      must_change_password: Boolean(Number(row["must_change_password"] ?? 0)),
      created_at: Number(row["created_at"] ?? now),
      last_seen_at: now,
    },
  };
}

function safeParseJsonObject(raw: unknown): Record<string, unknown> {
  if (typeof raw !== "string") {
    return {};
  }
  try {
    const parsed: unknown = JSON.parse(raw);
    if (typeof parsed === "object" && parsed !== null && !Array.isArray(parsed)) {
      return parsed as Record<string, unknown>;
    }
  } catch {
    // Retornar objeto vacío si JSON corrupto
  }
  return {};
}

export async function loadProgressSnapshot(db: DbClient, user: UserPublic): Promise<SessionSnapshot> {
  let resolvedUser: UserPublic = user;
  if (user.role === undefined || user.must_change_password === undefined) {
    const roleRes = await db.execute({
      sql: "SELECT role, must_change_password FROM users WHERE id = ?1 LIMIT 1",
      args: [user.id],
    });
    const roleRow = roleRes.rows[0];
    resolvedUser = {
      ...user,
      role: user.role ?? normalizeUserRole(roleRow?.["role"]),
      must_change_password:
        user.must_change_password ?? Boolean(Number(roleRow?.["must_change_password"] ?? 0)),
    };
  }

  const storyRes = await db.execute({
    sql:
      "SELECT current_day, integrity, flow_rate, trace_marker, flags_json, revision, updated_at " +
      "FROM story_progress WHERE user_id = ?1 LIMIT 1",
    args: [resolvedUser.id],
  });
  const storyRow = storyRes.rows[0];
  const story: StoryProgressDTO = {
    current_day: Number(storyRow?.["current_day"] ?? 1),
    integrity: Number(storyRow?.["integrity"] ?? 100),
    flow_rate: Number(storyRow?.["flow_rate"] ?? 0.0),
    trace_marker: String(storyRow?.["trace_marker"] ?? "[RASTRO S7]"),
    flags: safeParseJsonObject(storyRow?.["flags_json"]),
    revision: Number(storyRow?.["revision"] ?? 1),
    updated_at: Number(storyRow?.["updated_at"] ?? resolvedUser.created_at),
  };

  const incRes = await db.execute({
    sql:
      "SELECT incident_id, status, state_json, completed_at, revision, updated_at " +
      "FROM incident_progress WHERE user_id = ?1",
    args: [resolvedUser.id],
  });

  const byId = new Map<IncidentId, IncidentProgressDTO>();
  for (const row of incRes.rows) {
    const idRaw = String(row["incident_id"] ?? "") as IncidentId;
    if (!INCIDENT_IDS.includes(idRaw)) {
      continue;
    }
    const statusRaw = String(row["status"] ?? "pending") as IncidentStatus;
    const completedRaw = row["completed_at"];
    byId.set(idRaw, {
      incident_id: idRaw,
      status: statusRaw,
      state: safeParseJsonObject(row["state_json"]),
      completed_at: completedRaw === null || completedRaw === undefined ? null : Number(completedRaw),
      revision: Number(row["revision"] ?? 1),
      updated_at: Number(row["updated_at"] ?? resolvedUser.created_at),
    });
  }

  const incidents: IncidentProgressDTO[] = INCIDENT_IDS.map((id) => {
    const existing = byId.get(id);
    if (existing) {
      return existing;
    }
    return {
      incident_id: id,
      status: "pending",
      state: {},
      completed_at: null,
      revision: 1,
      updated_at: resolvedUser.created_at,
    };
  });

  return { user: resolvedUser, story, incidents };
}
