// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

import { requireSuperAdmin } from "../../_lib/admin.js";
import {
  buildClearSessionCookie,
  nowUnixSeconds,
  readJsonBody,
  sendJson,
} from "../../_lib/security.js";
import type { ApiRequest, ApiResponse } from "../../_lib/types.js";

const SESSION_ID_PATTERN = /^[0-9a-fA-F-]{8,64}$/;

export default async function handler(req: ApiRequest, res: ApiResponse): Promise<void> {
  const admin = await requireSuperAdmin(req, res, ["POST"]);
  if (!admin) {
    return;
  }

  try {
    const parsed = await readJsonBody(req);
    if (!parsed.ok) {
      sendJson(res, parsed.status, { error: parsed.error });
      return;
    }

    const rawId = parsed.data["session_id"];
    if (typeof rawId !== "string" || !SESSION_ID_PATTERN.test(rawId.trim())) {
      sendJson(res, 400, { error: "session_id inválido." });
      return;
    }
    const sessionId = rawId.trim();
    const now = nowUnixSeconds();

    const updateRes = await admin.db.execute({
      sql: "UPDATE sessions SET revoked_at = ?1, last_seen_at = ?1 WHERE id = ?2 AND revoked_at IS NULL",
      args: [now, sessionId],
    });

    if (updateRes.rowsAffected === 0) {
      sendJson(res, 404, { error: "Sesión no encontrada o ya revocada." });
      return;
    }

    if (sessionId === admin.sessionId) {
      res.setHeader("Set-Cookie", buildClearSessionCookie());
    }

    sendJson(res, 200, {
      ok: true,
      revoked_session_id: sessionId,
      revoked_at: now,
    });
  } catch {
    sendJson(res, 500, { error: "No se pudo revocar la sesión." });
  }
}
