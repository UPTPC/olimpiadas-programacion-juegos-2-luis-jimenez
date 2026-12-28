-- Proyecto Quimera - Sistema de Analisis Forense
-- Copyright (C) 2026 Luis Jimenez
-- Licencia: GNU GPL v3.0 (ver LICENSE)
--
-- Esquema relacional para Turso (libSQL / SQLite)
-- Ejecutar con: turso db shell <db-name> < db/schema.sql

PRAGMA foreign_keys = ON;

-- Migración para bases de datos Turso existentes (ejecutar una sola vez si users ya existe):
--   ALTER TABLE users ADD COLUMN role TEXT NOT NULL DEFAULT 'player' CHECK (role IN ('player', 'superadmin'));
--   ALTER TABLE users ADD COLUMN must_change_password INTEGER NOT NULL DEFAULT 0;

CREATE TABLE IF NOT EXISTS users (
    id TEXT PRIMARY KEY,
    username TEXT NOT NULL UNIQUE COLLATE NOCASE
        CHECK (length(username) BETWEEN 3 AND 24),
    password_hash TEXT NOT NULL,
    password_salt TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'player'
        CHECK (role IN ('player', 'superadmin')),
    must_change_password INTEGER NOT NULL DEFAULT 0,
    created_at INTEGER NOT NULL,
    updated_at INTEGER NOT NULL,
    last_seen_at INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS user_plans (
    user_id TEXT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    plan TEXT NOT NULL DEFAULT 'free' CHECK (plan IN ('free', 'pro', 'institution')),
    status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'past_due', 'cancelled', 'expired')),
    expires_at INTEGER,
    updated_at INTEGER NOT NULL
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
        CHECK (current_day BETWEEN 1 AND 7),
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

CREATE TABLE IF NOT EXISTS liga_attempts (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    oleada_id TEXT NOT NULL,
    nonce TEXT NOT NULL UNIQUE,
    started_at INTEGER NOT NULL,
    expires_at INTEGER NOT NULL,
    used_at INTEGER
);

CREATE INDEX IF NOT EXISTS idx_liga_attempts_expires ON liga_attempts(expires_at);

CREATE TABLE IF NOT EXISTS liga_submissions (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    oleada_id TEXT NOT NULL,
    idempotency_key TEXT NOT NULL,
    checks_completed INTEGER NOT NULL,
    total_checks INTEGER NOT NULL,
    tiempo_seg REAL NOT NULL,
    reintentos INTEGER NOT NULL,
    puntaje_total INTEGER NOT NULL,
    checks_json TEXT NOT NULL,
    payload_hash TEXT NOT NULL,
    created_at INTEGER NOT NULL,
    UNIQUE (user_id, idempotency_key)
);

CREATE INDEX IF NOT EXISTS idx_liga_ranking ON liga_submissions(oleada_id, puntaje_total DESC, checks_completed DESC, reintentos ASC, tiempo_seg ASC, created_at ASC, user_id ASC);
CREATE INDEX IF NOT EXISTS idx_liga_user_oleada ON liga_submissions(user_id, oleada_id, puntaje_total DESC);
