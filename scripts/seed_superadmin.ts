// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)
//
// Script CLI idempotente para crear/actualizar el superadmin `luistech`.
// Uso:
//   TURSO_DATABASE_URL=... TURSO_AUTH_TOKEN=... npx tsx scripts/seed_superadmin.ts
//   (opcional) SUPERADMIN_INITIAL_PASSWORD=...

import { randomBytes, randomUUID } from "node:crypto";
import { hashPassword, nowUnixSeconds } from "../api/_lib/security.js";
import { getDbClient } from "../api/_lib/turso.js";
import { INCIDENT_IDS, type SqlStatement } from "../api/_lib/types.js";

const SUPERADMIN_USERNAME = "luistech";

function resolveInitialPassword(): { password: string; generated: boolean } {
  const fromEnv = process.env.SUPERADMIN_INITIAL_PASSWORD;
  if (typeof fromEnv === "string" && fromEnv.length > 0) {
    if (fromEnv.length < 10 || fromEnv.length > 128) {
      throw new Error("SUPERADMIN_INITIAL_PASSWORD debe tener entre 10 y 128 caracteres.");
    }
    return { password: fromEnv, generated: false };
  }
  const generatedPassword = randomBytes(18).toString("base64url");
  return { password: generatedPassword, generated: true };
}

async function main(): Promise<void> {
  const db = getDbClient();
  const now = nowUnixSeconds();
  const { password, generated } = resolveInitialPassword();
  const { hashHex, saltHex } = hashPassword(password);

  const existingRes = await db.execute({
    sql: "SELECT id FROM users WHERE username = ?1 LIMIT 1",
    args: [SUPERADMIN_USERNAME],
  });
  const existingRow = existingRes.rows[0];

  const stmts: SqlStatement[] = [];
  let userId: string;
  let created = false;

  if (existingRow) {
    userId = String(existingRow["id"] ?? "");
    stmts.push({
      sql:
        "UPDATE users " +
        "SET password_hash = ?2, password_salt = ?3, role = 'superadmin', must_change_password = 1, updated_at = ?4 " +
        "WHERE id = ?1",
      args: [userId, hashHex, saltHex, now],
    });
  } else {
    created = true;
    userId = randomUUID();
    stmts.push({
      sql:
        "INSERT INTO users (id, username, password_hash, password_salt, role, must_change_password, created_at, updated_at, last_seen_at) " +
        "VALUES (?1, ?2, ?3, ?4, 'superadmin', 1, ?5, ?5, ?5)",
      args: [userId, SUPERADMIN_USERNAME, hashHex, saltHex, now],
    });
    stmts.push({
      sql:
        "INSERT INTO story_progress (user_id, current_day, integrity, flow_rate, trace_marker, flags_json, revision, updated_at) " +
        "VALUES (?1, 1, 100, 0.0, '[RASTRO S7]', '{}', 1, ?2)",
      args: [userId, now],
    });
    for (const incidentId of INCIDENT_IDS) {
      stmts.push({
        sql:
          "INSERT INTO incident_progress (user_id, incident_id, status, state_json, completed_at, revision, updated_at) " +
          "VALUES (?1, ?2, 'pending', '{}', NULL, 1, ?3)",
        args: [userId, incidentId, now],
      });
    }
  }

  stmts.push({
    sql:
      "INSERT INTO user_plans (user_id, plan, status, expires_at, updated_at) " +
      "VALUES (?1, 'pro', 'active', NULL, ?2) " +
      "ON CONFLICT(user_id) DO UPDATE SET " +
      "  plan = 'pro', " +
      "  status = 'active', " +
      "  updated_at = excluded.updated_at",
    args: [userId, now],
  });

  await db.transaction(stmts);

  console.log(
    created
      ? `Superadmin '${SUPERADMIN_USERNAME}' creado (id=${userId}, role=superadmin, plan=pro, must_change_password=1).`
      : `Superadmin '${SUPERADMIN_USERNAME}' actualizado (id=${userId}, role=superadmin, plan=pro, must_change_password=1).`
  );

  if (generated) {
    console.log("Contraseña temporal generada (se muestra UNA sola vez — cámbiala al iniciar sesión):");
    console.log(password);
  }
}

main().catch((err: unknown) => {
  const msg = err instanceof Error ? err.message : "Error desconocido.";
  console.error(`Error en seed_superadmin: ${msg}`);
  process.exit(1);
});
