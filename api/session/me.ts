// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

import { authenticateSession, loadProgressSnapshot } from "../_lib/auth.js";
import { buildUserCapabilities } from "../_lib/entitlements.js";
import {
  buildClearSessionCookie,
  enforceRateLimit,
  handleCorsAndOrigin,
  hashClientIp,
  hashSessionToken,
  parseCookie,
  sendJson,
  SESSION_COOKIE_NAME,
} from "../_lib/security.js";
import { getDbClient } from "../_lib/turso.js";
import type { ApiRequest, ApiResponse } from "../_lib/types.js";

const SESSION_ME_WINDOW_SECONDS = 5 * 60;
const SESSION_ME_BLOCK_SECONDS = 60;
const SESSION_ME_MAX_PER_SESSION = 60;
const SESSION_ME_MAX_PER_IP_NAT = 600;

export default async function handler(req: ApiRequest, res: ApiResponse): Promise<void> {
  if (!handleCorsAndOrigin(req, res, ["GET"])) {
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
    const rawToken = parseCookie(req, SESSION_COOKIE_NAME);
    if (rawToken) {
      const tokenBucket = `session:me:tok:${hashSessionToken(rawToken).slice(0, 24)}`;
      const rlTok = await enforceRateLimit(
        db,
        tokenBucket,
        SESSION_ME_MAX_PER_SESSION,
        SESSION_ME_WINDOW_SECONDS,
        SESSION_ME_BLOCK_SECONDS
      );
      if (!rlTok.allowed) {
        res.setHeader("Retry-After", String(rlTok.retryAfter));
        sendJson(res, 429, { error: "Demasiadas solicitudes para esta sesión. Intenta más tarde." });
        return;
      }
    }

    const ipBucket = `session:me:ip:${hashClientIp(req)}`;
    const rlIp = await enforceRateLimit(
      db,
      ipBucket,
      SESSION_ME_MAX_PER_IP_NAT,
      SESSION_ME_WINDOW_SECONDS,
      SESSION_ME_BLOCK_SECONDS
    );
    if (!rlIp.allowed) {
      res.setHeader("Retry-After", String(rlIp.retryAfter));
      sendJson(res, 429, { error: "Demasiadas solicitudes desde esta red. Intenta más tarde." });
      return;
    }

    const auth = await authenticateSession(db, req);
    if (!auth) {
      res.setHeader("Set-Cookie", buildClearSessionCookie());
      sendJson(res, 401, { error: "Sesión no válida o expirada." });
      return;
    }

    const snapshot = await loadProgressSnapshot(db, auth.user);
    sendJson(res, 200, {
      user: snapshot.user,
      story: snapshot.story,
      incidents: snapshot.incidents,
      capabilities: buildUserCapabilities(snapshot.user),
    });
  } catch {
    sendJson(res, 500, { error: "No se pudo verificar la sesión." });
  }
}
