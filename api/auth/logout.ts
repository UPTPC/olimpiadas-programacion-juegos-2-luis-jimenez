// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

import {
  SESSION_COOKIE_NAME,
  buildClearSessionCookie,
  enforceRateLimit,
  handleCorsAndOrigin,
  hashClientIp,
  hashSessionToken,
  nowUnixSeconds,
  parseBearerToken,
  parseCookie,
  sendJson,
} from "../_lib/security.js";
import { getDbClient } from "../_lib/turso.js";
import type { ApiRequest, ApiResponse } from "../_lib/types.js";

export default async function handler(req: ApiRequest, res: ApiResponse): Promise<void> {
  if (!handleCorsAndOrigin(req, res, ["POST"])) {
    return;
  }

  let db;
  try {
    db = getDbClient();
  } catch {
    res.setHeader("Set-Cookie", buildClearSessionCookie());
    sendJson(res, 500, { error: "Servicio de base de datos no disponible." });
    return;
  }

  try {
    const ipBucket = `auth:logout:${hashClientIp(req)}`;
    const rl = await enforceRateLimit(db, ipBucket, 30, 5 * 60, 5 * 60);
    if (!rl.allowed) {
      res.setHeader("Retry-After", String(rl.retryAfter));
      sendJson(res, 429, { error: "Demasiadas solicitudes. Intenta más tarde." });
      return;
    }

    const tokensToRevoke = new Set<string>();
    const bearerToken = parseBearerToken(req);
    if (bearerToken) {
      tokensToRevoke.add(bearerToken);
    }
    const cookieToken = parseCookie(req, SESSION_COOKIE_NAME);
    if (cookieToken) {
      tokensToRevoke.add(cookieToken);
    }
    if (tokensToRevoke.size > 0) {
      const now = nowUnixSeconds();
      for (const rawToken of tokensToRevoke) {
        const tokenHash = hashSessionToken(rawToken);
        await db.execute({
          sql: "UPDATE sessions SET revoked_at = ?1, last_seen_at = ?1 WHERE token_hash = ?2 AND revoked_at IS NULL",
          args: [now, tokenHash],
        });
      }
    }

    res.setHeader("Set-Cookie", buildClearSessionCookie());
    sendJson(res, 200, { ok: true });
  } catch {
    res.setHeader("Set-Cookie", buildClearSessionCookie());
    sendJson(res, 500, { error: "No se pudo cerrar la sesión." });
  }
}
