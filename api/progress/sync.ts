// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

import { authenticateSession, loadProgressSnapshot } from "../_lib/auth.js";
import {
  buildClearSessionCookie,
  enforceRateLimit,
  handleCorsAndOrigin,
  hasDangerousKeys,
  isPlainObject,
  nowUnixSeconds,
  readJsonBody,
  sendJson,
} from "../_lib/security.js";
import { getDbClient } from "../_lib/turso.js";
import {
  INCIDENT_IDS,
  INCIDENT_STATUSES,
  type ApiRequest,
  type ApiResponse,
  type IncidentId,
  type IncidentStatus,
  type SqlStatement,
} from "../_lib/types.js";

const MAX_STATE_JSON_BYTES = 16384;

interface ValidatedStoryPatch {
  currentDay: number;
  integrity: number;
  flowRate: number;
  traceMarker: string;
  flagsJson: string;
  expectedRevision: number;
}

interface ValidatedIncidentPatch {
  incidentId: IncidentId;
  status: IncidentStatus;
  stateJson: string;
  expectedRevision: number;
}

function parseStoryPatch(
  raw: unknown
): { ok: true; value: ValidatedStoryPatch } | { ok: false; error: string } {
  if (!isPlainObject(raw)) {
    return { ok: false, error: "El bloque 'story' debe ser un objeto." };
  }
  const currentDay = raw["current_day"];
  const integrity = raw["integrity"];
  const flowRate = raw["flow_rate"];
  const traceMarker = raw["trace_marker"];
  const flags = raw["flags"] ?? {};
  const expectedRevision = raw["expected_revision"];

  if (typeof currentDay !== "number" || !Number.isInteger(currentDay) || currentDay < 1 || currentDay > 7) {
    return { ok: false, error: "story.current_day debe ser un entero entre 1 y 7." };
  }
  if (typeof integrity !== "number" || !Number.isInteger(integrity) || integrity < 0 || integrity > 100) {
    return { ok: false, error: "story.integrity debe ser un entero entre 0 y 100." };
  }
  if (typeof flowRate !== "number" || !Number.isFinite(flowRate) || flowRate < 0.0 || flowRate > 25.0) {
    return { ok: false, error: "story.flow_rate debe estar entre 0.0 y 25.0." };
  }
  if (typeof traceMarker !== "string" || traceMarker.trim().length === 0 || traceMarker.length > 64) {
    return { ok: false, error: "story.trace_marker debe tener entre 1 y 64 caracteres." };
  }
  if (!isPlainObject(flags)) {
    return { ok: false, error: "story.flags debe ser un objeto JSON." };
  }
  if (hasDangerousKeys(flags)) {
    return { ok: false, error: "story.flags contiene claves no permitidas." };
  }
  const flagsJson = JSON.stringify(flags);
  if (Buffer.byteLength(flagsJson, "utf8") > MAX_STATE_JSON_BYTES) {
    return { ok: false, error: "story.flags excede el tamaño máximo permitido (16 KiB)." };
  }
  if (typeof expectedRevision !== "number" || !Number.isInteger(expectedRevision) || expectedRevision < 1) {
    return { ok: false, error: "story.expected_revision debe ser un entero >= 1." };
  }

  return {
    ok: true,
    value: {
      currentDay,
      integrity,
      flowRate: Math.round(flowRate * 1000) / 1000,
      traceMarker: traceMarker.trim(),
      flagsJson,
      expectedRevision,
    },
  };
}

function parseIncidentPatch(
  raw: unknown
): { ok: true; value: ValidatedIncidentPatch } | { ok: false; error: string } {
  if (!isPlainObject(raw)) {
    return { ok: false, error: "El bloque 'incident' debe ser un objeto." };
  }

  // Contrato canónico: incident_code + payload.
  // Alias legacy admitidos (solo si no contradicen al campo canónico):
  //   incident_id -> incident_code
  //   state       -> payload
  const hasCode = raw["incident_code"] !== undefined;
  const hasLegacyId = raw["incident_id"] !== undefined;
  if (hasCode && hasLegacyId && raw["incident_code"] !== raw["incident_id"]) {
    return { ok: false, error: "incident.incident_code e incident.incident_id no coinciden." };
  }
  const incidentCode = hasCode ? raw["incident_code"] : raw["incident_id"];

  const hasPayload = raw["payload"] !== undefined;
  const hasLegacyState = raw["state"] !== undefined;
  const payloadValue = hasPayload ? raw["payload"] : (hasLegacyState ? raw["state"] : {});

  const status = raw["status"];
  const expectedRevision = raw["expected_revision"];

  if (typeof incidentCode !== "string" || !INCIDENT_IDS.includes(incidentCode as IncidentId)) {
    return { ok: false, error: "incident.incident_code no es válido (usa hospital, empresa, electrica o aeroespacial)." };
  }
  if (typeof status !== "string" || !INCIDENT_STATUSES.includes(status as IncidentStatus)) {
    return { ok: false, error: "incident.status no es válido (usa pending, in_progress o completed)." };
  }
  if (!isPlainObject(payloadValue)) {
    return { ok: false, error: "incident.payload debe ser un objeto JSON." };
  }
  if (hasDangerousKeys(payloadValue)) {
    return { ok: false, error: "incident.payload contiene claves no permitidas." };
  }
  if (hasPayload && hasLegacyState) {
    if (!isPlainObject(raw["state"]) || JSON.stringify(raw["payload"]) !== JSON.stringify(raw["state"])) {
      return { ok: false, error: "incident.payload e incident.state no coinciden." };
    }
  }
  const stateJson = JSON.stringify(payloadValue);
  if (Buffer.byteLength(stateJson, "utf8") > MAX_STATE_JSON_BYTES) {
    return { ok: false, error: "incident.payload excede el tamaño máximo permitido (16 KiB)." };
  }
  if (typeof expectedRevision !== "number" || !Number.isInteger(expectedRevision) || expectedRevision < 1) {
    return { ok: false, error: "incident.expected_revision debe ser un entero >= 1." };
  }

  return {
    ok: true,
    value: {
      incidentId: incidentCode as IncidentId,
      status: status as IncidentStatus,
      stateJson,
      expectedRevision,
    },
  };
}

export default async function handler(req: ApiRequest, res: ApiResponse): Promise<void> {
  if (!handleCorsAndOrigin(req, res, ["PUT"])) {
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
    const auth = await authenticateSession(db, req);
    if (!auth) {
      res.setHeader("Set-Cookie", buildClearSessionCookie());
      sendJson(res, 401, { error: "Sesión no válida o expirada." });
      return;
    }

    const userBucket = `progress:sync:${auth.user.id}`;
    const rl = await enforceRateLimit(db, userBucket, 60, 5 * 60, 5 * 60);
    if (!rl.allowed) {
      res.setHeader("Retry-After", String(rl.retryAfter));
      sendJson(res, 429, { error: "Límite de sincronización excedido. Intenta más tarde." });
      return;
    }

    const parsed = await readJsonBody(req);
    if (!parsed.ok) {
      sendJson(res, parsed.status, { error: parsed.error });
      return;
    }

    const hasStory = parsed.data["story"] !== undefined;
    const hasIncident = parsed.data["incident"] !== undefined;
    if (!hasStory && !hasIncident) {
      sendJson(res, 400, { error: "Debes incluir al menos 'story' o 'incident' en el payload." });
      return;
    }

    let storyPatch: ValidatedStoryPatch | null = null;
    if (hasStory) {
      const checked = parseStoryPatch(parsed.data["story"]);
      if (!checked.ok) {
        sendJson(res, 400, { error: checked.error });
        return;
      }
      storyPatch = checked.value;
    }

    let incidentPatch: ValidatedIncidentPatch | null = null;
    if (hasIncident) {
      const checked = parseIncidentPatch(parsed.data["incident"]);
      if (!checked.ok) {
        sendJson(res, 400, { error: checked.error });
        return;
      }
      incidentPatch = checked.value;
    }

    const now = nowUnixSeconds();
    const stmts: SqlStatement[] = [];

    if (storyPatch && incidentPatch) {
      // Actualización atómica en pareja: ambos cambian solo si ambas revisiones coinciden
      stmts.push({
        sql:
          "UPDATE story_progress " +
          "SET current_day = ?2, integrity = ?3, flow_rate = ?4, trace_marker = ?5, flags_json = ?6, revision = revision + 1, updated_at = ?7 " +
          "WHERE user_id = ?1 AND revision = ?8 " +
          "AND EXISTS (SELECT 1 FROM incident_progress WHERE user_id = ?1 AND incident_id = ?9 AND revision = ?10)",
        args: [
          auth.user.id,
          storyPatch.currentDay,
          storyPatch.integrity,
          storyPatch.flowRate,
          storyPatch.traceMarker,
          storyPatch.flagsJson,
          now,
          storyPatch.expectedRevision,
          incidentPatch.incidentId,
          incidentPatch.expectedRevision,
        ],
      });
      const completedAtExpr = incidentPatch.status === "completed" ? "COALESCE(completed_at, ?6)" : "NULL";
      stmts.push({
        sql:
          `UPDATE incident_progress SET status = ?3, state_json = ?4, completed_at = ${completedAtExpr}, revision = revision + 1, updated_at = ?6 ` +
          "WHERE user_id = ?1 AND incident_id = ?2 AND revision = ?5 AND changes() = 1 " +
          "AND EXISTS (SELECT 1 FROM story_progress WHERE user_id = ?1 AND revision = ?7)",
        args: [
          auth.user.id,
          incidentPatch.incidentId,
          incidentPatch.status,
          incidentPatch.stateJson,
          incidentPatch.expectedRevision,
          now,
          storyPatch.expectedRevision + 1,
        ],
      });
    } else if (storyPatch) {
      stmts.push({
        sql:
          "UPDATE story_progress " +
          "SET current_day = ?2, integrity = ?3, flow_rate = ?4, trace_marker = ?5, flags_json = ?6, revision = revision + 1, updated_at = ?7 " +
          "WHERE user_id = ?1 AND revision = ?8",
        args: [
          auth.user.id,
          storyPatch.currentDay,
          storyPatch.integrity,
          storyPatch.flowRate,
          storyPatch.traceMarker,
          storyPatch.flagsJson,
          now,
          storyPatch.expectedRevision,
        ],
      });
    } else if (incidentPatch) {
      const completedAtExpr = incidentPatch.status === "completed" ? "COALESCE(completed_at, ?6)" : "NULL";
      stmts.push({
        sql:
          `UPDATE incident_progress SET status = ?3, state_json = ?4, completed_at = ${completedAtExpr}, revision = revision + 1, updated_at = ?6 ` +
          "WHERE user_id = ?1 AND incident_id = ?2 AND revision = ?5",
        args: [
          auth.user.id,
          incidentPatch.incidentId,
          incidentPatch.status,
          incidentPatch.stateJson,
          incidentPatch.expectedRevision,
          now,
        ],
      });
    }

    const results = await db.transaction(stmts);
    const conflict = results.some((r) => r.rowsAffected === 0);

    const snapshot = await loadProgressSnapshot(db, auth.user);
    if (conflict) {
      sendJson(res, 409, {
        error: "Conflicto de revisión: el progreso remoto cambió.",
        current: {
          story: snapshot.story,
          incidents: snapshot.incidents,
        },
      });
      return;
    }

    sendJson(res, 200, {
      ok: true,
      story: snapshot.story,
      incidents: snapshot.incidents,
    });
  } catch {
    sendJson(res, 500, { error: "No se pudo sincronizar el progreso." });
  }
}
