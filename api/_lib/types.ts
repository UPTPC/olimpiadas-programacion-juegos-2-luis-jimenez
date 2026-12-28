// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

export type IncidentId = "hospital" | "empresa" | "electrica" | "aeroespacial";
export type IncidentStatus = "pending" | "in_progress" | "completed";
export type UserRole = "player" | "superadmin";
export type UserPlan = "free" | "pro" | "institution";
export type UserPlanStatus = "active" | "past_due" | "cancelled" | "expired";

export const USER_ROLES: readonly UserRole[] = ["player", "superadmin"] as const;
export const USER_PLANS: readonly UserPlan[] = ["free", "pro", "institution"] as const;
export const USER_PLAN_STATUSES: readonly UserPlanStatus[] = [
  "active",
  "past_due",
  "cancelled",
  "expired",
] as const;

export const INCIDENT_IDS: readonly IncidentId[] = [
  "hospital",
  "empresa",
  "electrica",
  "aeroespacial",
] as const;

export const INCIDENT_STATUSES: readonly IncidentStatus[] = [
  "pending",
  "in_progress",
  "completed",
] as const;

export type SqlArg = string | number | null;

export interface SqlStatement {
  sql: string;
  args?: readonly SqlArg[];
}

export interface SqlResult {
  rows: Array<Record<string, unknown>>;
  rowsAffected: number;
}

export interface DbClient {
  execute(stmt: SqlStatement): Promise<SqlResult>;
  transaction(stmts: readonly SqlStatement[]): Promise<SqlResult[]>;
}

export interface ApiRequest {
  method?: string;
  url?: string;
  query?: Record<string, string | string[] | undefined>;
  headers: Record<string, string | string[] | undefined>;
  body?: unknown;
  socket?: {
    remoteAddress?: string;
  };
  [Symbol.asyncIterator]?: () => AsyncIterator<unknown>;
}

export interface ApiResponse {
  statusCode: number;
  setHeader(name: string, value: string | string[]): void;
  getHeader?(name: string): string | string[] | number | undefined;
  end(chunk?: string): void;
}

export interface UserPublic {
  id: string;
  username: string;
  role?: UserRole;
  must_change_password?: boolean;
  created_at: number;
  last_seen_at: number;
}

export interface StoryProgressDTO {
  current_day: number;
  integrity: number;
  flow_rate: number;
  trace_marker: string;
  flags: Record<string, unknown>;
  revision: number;
  updated_at: number;
}

export interface IncidentProgressDTO {
  incident_id: IncidentId;
  status: IncidentStatus;
  state: Record<string, unknown>;
  completed_at: number | null;
  revision: number;
  updated_at: number;
}

export interface SessionSnapshot {
  user: UserPublic;
  story: StoryProgressDTO;
  incidents: IncidentProgressDTO[];
}

export interface LigaRankingEntry {
  rank: number;
  username: string;
  puntaje_total: number;
  checks_completados: number;
  total_checks: number;
  reintentos: number;
  tiempo_seg: number;
  submitted_at: number;
}

export interface LigaRankingResponse {
  ok: true;
  oleada_id: string;
  total: number;
  limit: number;
  offset: number;
  entries: LigaRankingEntry[];
  my_best?: LigaRankingEntry | null;
}

export interface LigaSubmitResponse {
  ok: true;
  submission_id: string;
  puntaje_total: number;
  puntos_base_ganados: number;
  bono_tiempo: number;
  penalizacion_reintentos: number;
  checks_completados: number;
  total_checks: number;
  rank_actual: number;
}

export interface LigaAttemptStartResponse {
  ok: true;
  attempt_nonce: string;
  oleada_id: string;
  started_at: number;
  expires_at: number;
}
