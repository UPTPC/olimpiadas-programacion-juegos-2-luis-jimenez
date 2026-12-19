-- Proyecto Quimera - Sistema de Analisis Forense
-- Copyright (C) 2026 Luis Jimenez
-- Licencia: GNU GPL v3.0 (ver LICENSE)
--
-- Esquema relacional para Turso (libSQL / SQLite)
-- Ejecutar con: turso db shell <db-name> < db/schema.sql

PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS users (
    id TEXT PRIMARY KEY,
    username TEXT NOT NULL UNIQUE COLLATE NOCASE
        CHECK (length(username) BETWEEN 3 AND 24),
    role TEXT NOT NULL DEFAULT 'user'
        CHECK (role IN ('user', 'superadmin')),
    password_hash TEXT NOT NULL,
    password_salt TEXT NOT NULL,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    last_seen_at INTEGER NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);

CREATE TABLE IF NOT EXISTS schema_migrations (
    id TEXT PRIMARY KEY,
    applied_at INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS sessions (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    -- Solo SHA-256 hex del token (con SESSION_PEPPER opcional); nunca el token en claro
    token_hash TEXT NOT NULL UNIQUE,
    created_at INTEGER NOT NULL,
    expires_at INTEGER NOT NULL,
    revoked_at INTEGER,
    last_seen_at INTEGER NOT NULL,
    ip_hash TEXT,
    user_agent TEXT
);

CREATE INDEX IF NOT EXISTS idx_sessions_user_id ON sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_sessions_expires_at ON sessions(expires_at);

CREATE TABLE IF NOT EXISTS story_progress (
    user_id TEXT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    current_day INTEGER NOT NULL DEFAULT 1
        CHECK (current_day BETWEEN 1 AND 4),
    integrity INTEGER NOT NULL DEFAULT 100
        CHECK (integrity BETWEEN 0 AND 100),
    flow_rate REAL NOT NULL DEFAULT 0.0
        CHECK (flow_rate >= 0.0 AND flow_rate <= 25.0),
    trace_marker TEXT NOT NULL DEFAULT '[RASTRO S7]'
        CHECK (length(trace_marker) <= 64),
    flags_json TEXT NOT NULL DEFAULT '{}'
        CHECK (json_valid(flags_json) AND length(flags_json) <= 16384),
    revision INTEGER NOT NULL DEFAULT 1
        CHECK (revision >= 1),
    updated_at INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS incident_progress (
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    incident_id TEXT NOT NULL
        CHECK (incident_id IN ('hospital', 'empresa', 'electrica', 'aeroespacial')),
    status TEXT NOT NULL DEFAULT 'pending'
        CHECK (status IN ('pending', 'in_progress', 'completed')),
    state_json TEXT NOT NULL DEFAULT '{}'
        CHECK (json_valid(state_json) AND length(state_json) <= 16384),
    completed_at INTEGER,
    revision INTEGER NOT NULL DEFAULT 1
        CHECK (revision >= 1),
    updated_at INTEGER NOT NULL,
    PRIMARY KEY (user_id, incident_id)
);

CREATE TABLE IF NOT EXISTS rate_limits (
    bucket_key TEXT PRIMARY KEY,
    window_start INTEGER NOT NULL,
    hit_count INTEGER NOT NULL DEFAULT 1
        CHECK (hit_count >= 0),
    blocked_until INTEGER NOT NULL DEFAULT 0,
    updated_at INTEGER NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_rate_limits_updated_at ON rate_limits(updated_at);

INSERT OR IGNORE INTO schema_migrations (id, applied_at)
VALUES ('002_user_role', CAST(strftime('%s', 'now') AS INTEGER));
