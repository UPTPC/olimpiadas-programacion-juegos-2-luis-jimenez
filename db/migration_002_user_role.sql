-- Proyecto Quimera - Sistema de Analisis Forense
-- Copyright (C) 2026 Luis Jimenez
-- Licencia: GNU GPL v3.0 (ver LICENSE)
--
-- Migración 002: rol de usuario ('user' | 'superadmin')
-- Ejecutar en Turso:
--   turso db shell proyecto-quimera < db/migration_002_user_role.sql
--
-- Nota sobre idempotencia en SQLite/libSQL:
-- SQLite no soporta "ALTER TABLE ... ADD COLUMN IF NOT EXISTS".
-- Antes de aplicar en una base ya existente, puedes comprobar con:
--   PRAGMA table_info(users);
-- Si la columna "role" ya existe, SQLite devolverá "duplicate column name: role"
-- y no alterará filas existentes; el resto del bloque es idempotente.

PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS schema_migrations (
    id TEXT PRIMARY KEY,
    applied_at INTEGER NOT NULL
);

ALTER TABLE users
    ADD COLUMN role TEXT NOT NULL DEFAULT 'user'
    CHECK (role IN ('user', 'superadmin'));

UPDATE users
    SET role = 'user'
    WHERE role IS NULL OR role NOT IN ('user', 'superadmin');

CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);

INSERT OR IGNORE INTO schema_migrations (id, applied_at)
VALUES ('002_user_role', CAST(strftime('%s', 'now') AS INTEGER));
