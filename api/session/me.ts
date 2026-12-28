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
  sendJson,
} from "../_lib/security.js";
import { getDbClient } from "../_lib/turso.js";
import type { ApiRequest, ApiResponse } from "../_lib/types.js";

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
    const ipBucket = `session:me:${hashClientIp(req)}`;
    const rl = await enforceRateLimit(db, ipBucket, 120, 5 * 60, 5 * 60);
    if (!rl.allowed) {
      res.setHeader("Retry-After", String(rl.retryAfter));
      sendJson(res, 429, { error: "Demasiadas solicitudes. Intenta más tarde." });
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
