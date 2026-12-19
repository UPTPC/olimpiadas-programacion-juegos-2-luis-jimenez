// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

import { authenticateSession } from "./auth.js";
import {
  buildClearSessionCookie,
  enforceRateLimit,
  handleCorsAndOrigin,
  hashClientIp,
  sendJson,
} from "./security.js";
import { getDbClient } from "./turso.js";
import type { ApiRequest, ApiResponse, DbClient, UserPublic } from "./types.js";

export interface AdminContext {
  db: DbClient;
  sessionId: string;
  user: UserPublic;
}

export async function requireSuperAdmin(
  req: ApiRequest,
  res: ApiResponse,
  allowedMethods: readonly string[] = ["GET"]
): Promise<AdminContext | null> {
  if (!handleCorsAndOrigin(req, res, allowedMethods)) {
    return null;
  }

  let db: DbClient;
  try {
    db = getDbClient();
  } catch {
    sendJson(res, 500, { error: "Servicio de base de datos no disponible." });
    return null;
  }

  try {
    const ipBucket = `admin:access:${hashClientIp(req)}`;
    const rl = await enforceRateLimit(db, ipBucket, 120, 5 * 60, 5 * 60);
    if (!rl.allowed) {
      res.setHeader("Retry-After", String(rl.retryAfter));
      sendJson(res, 429, { error: "Demasiadas solicitudes de administración. Intenta más tarde." });
      return null;
    }

    const auth = await authenticateSession(db, req);
    if (!auth) {
      res.setHeader("Set-Cookie", buildClearSessionCookie());
      sendJson(res, 401, { error: "Sesión no válida o expirada." });
      return null;
    }

    if (auth.user.role !== "superadmin") {
      sendJson(res, 403, { error: "Acceso restringido a superadmin." });
      return null;
    }

    return {
      db,
      sessionId: auth.sessionId,
      user: auth.user,
    };
  } catch {
    sendJson(res, 500, { error: "No se pudo verificar el acceso administrativo." });
    return null;
  }
}
