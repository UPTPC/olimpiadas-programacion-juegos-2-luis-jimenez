// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

import type { DbClient, SqlArg, SqlResult, SqlStatement } from "./types.js";

export class DatabaseError extends Error {
  public readonly code: string;

  constructor(message: string, code: string = "DB_ERROR") {
    super(message);
    this.name = "DatabaseError";
    this.code = code;
  }
}

interface HranaValue {
  type: "null" | "integer" | "float" | "text" | "blob";
  value?: string | number;
}

interface HranaExecuteResult {
  cols: Array<{ name: string | null }>;
  rows: Array<HranaValue[]>;
  affected_row_count: number;
}

interface HranaStepResult {
  type: "ok" | "error";
  response?: {
    type: string;
    result?: HranaExecuteResult;
  };
  error?: {
    message?: string;
    code?: string;
  };
}

interface HranaPipelineResponse {
  baton?: string | null;
  base_url?: string | null;
  results?: HranaStepResult[];
}

interface LocalSqliteDb {
  exec(sql: string): void;
  prepare(sql: string): {
    all(...params: unknown[]): Array<Record<string, unknown>>;
    run(...params: unknown[]): { changes: number | bigint };
  };
}

const localDbCache = new Map<string, LocalSqliteDb>();

function toHranaArg(arg: SqlArg): HranaValue {
  if (arg === null) {
    return { type: "null" };
  }
  if (typeof arg === "number") {
    if (!Number.isFinite(arg)) {
      throw new DatabaseError("Valor numérico no finito en consulta SQL.", "DB_INVALID_ARG");
    }
    if (Number.isInteger(arg)) {
      return { type: "integer", value: String(arg) };
    }
    return { type: "float", value: arg };
  }
  return { type: "text", value: arg };
}

function fromHranaValue(cell: HranaValue | undefined): unknown {
  if (!cell || cell.type === "null") {
    return null;
  }
  if (cell.type === "integer") {
    const parsed = Number(cell.value);
    return Number.isSafeInteger(parsed) ? parsed : String(cell.value ?? "");
  }
  if (cell.type === "float") {
    return Number(cell.value);
  }
  return cell.value ?? "";
}

function mapHranaErrorCode(rawMessage: string): string {
  const upper = rawMessage.toUpperCase();
  if (upper.includes("UNIQUE") || upper.includes("CONSTRAINT")) {
    return "SQLITE_CONSTRAINT";
  }
  return "DB_QUERY_ERROR";
}

function normalizeTursoHttpUrl(rawUrl: string): string {
  if (rawUrl.startsWith("libsql://")) {
    return "https://" + rawUrl.slice("libsql://".length).replace(/\/+$/, "");
  }
  if (rawUrl.startsWith("https://") || rawUrl.startsWith("http://")) {
    return rawUrl.replace(/\/+$/, "");
  }
  throw new DatabaseError("Esquema de TURSO_DATABASE_URL no soportado.", "DB_CONFIG");
}

function createTursoHttpClient(baseUrl: string, authToken: string): DbClient {
  const endpoint = `${normalizeTursoHttpUrl(baseUrl)}/v2/pipeline`;

  async function postPipeline(
    targetEndpoint: string,
    requests: Array<Record<string, unknown>>,
    baton?: string | null
  ): Promise<HranaPipelineResponse> {
    const body: Record<string, unknown> = { requests };
    if (baton) {
      body["baton"] = baton;
    }

    let response: Response;
    try {
      response = await fetch(targetEndpoint, {
        method: "POST",
        headers: {
          Authorization: `Bearer ${authToken}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify(body),
      });
    } catch {
      throw new DatabaseError("No se pudo conectar con Turso.", "DB_UNAVAILABLE");
    }

    if (!response.ok) {
      throw new DatabaseError("Error de respuesta del servidor Turso.", "DB_HTTP_ERROR");
    }

    try {
      return (await response.json()) as HranaPipelineResponse;
    } catch {
      throw new DatabaseError("Respuesta inválida de Turso.", "DB_BAD_RESPONSE");
    }
  }

  async function sendRollback(targetEndpoint: string, baton: string | null | undefined): Promise<void> {
    if (!baton) {
      return;
    }
    try {
      await postPipeline(
        targetEndpoint,
        [
          { type: "execute", stmt: { sql: "ROLLBACK;" } },
          { type: "close" },
        ],
        baton
      );
    } catch {
      // Ignorar fallo secundario en rollback explícito
    }
  }

  function resolveNextEndpoint(payload: HranaPipelineResponse, fallback: string): string {
    const nextBase = payload.base_url?.trim();
    if (nextBase) {
      return `${normalizeTursoHttpUrl(nextBase)}/v2/pipeline`;
    }
    return fallback;
  }

  async function runPipeline(stmts: readonly SqlStatement[], transactional: boolean): Promise<SqlResult[]> {
    const requests: Array<Record<string, unknown>> = [
      { type: "execute", stmt: { sql: "PRAGMA foreign_keys = ON;" } },
    ];
    if (transactional) {
      requests.push({ type: "execute", stmt: { sql: "BEGIN IMMEDIATE;" } });
    }
    for (const st of stmts) {
      requests.push({
        type: "execute",
        stmt: {
          sql: st.sql,
          args: (st.args ?? []).map(toHranaArg),
        },
      });
    }
    if (!transactional) {
      requests.push({ type: "close" });
    }

    const payload = await postPipeline(endpoint, requests);
    const nextEndpoint = resolveNextEndpoint(payload, endpoint);
    const stepResults = payload.results ?? [];
    const offset = transactional ? 2 : 1;
    const expectedEnd = offset + stmts.length;

    for (let i = 0; i < stepResults.length; i++) {
      const step = stepResults[i];
      if (step && step.type === "error") {
        if (transactional) {
          await sendRollback(nextEndpoint, payload.baton);
        }
        const msg = step.error?.message ?? "Error en consulta SQL.";
        throw new DatabaseError("Error de persistencia.", mapHranaErrorCode(msg));
      }
    }

    if (stepResults.length < expectedEnd) {
      if (transactional) {
        await sendRollback(nextEndpoint, payload.baton);
      }
      throw new DatabaseError("Respuesta incompleta de Turso.", "DB_BAD_RESPONSE");
    }

    if (transactional) {
      if (!payload.baton) {
        throw new DatabaseError("No se recibió baton de transacción desde Turso.", "DB_BAD_RESPONSE");
      }
      let commitPayload: HranaPipelineResponse;
      try {
        commitPayload = await postPipeline(
          nextEndpoint,
          [
            { type: "execute", stmt: { sql: "COMMIT;" } },
            { type: "close" },
          ],
          payload.baton
        );
      } catch (err: unknown) {
        await sendRollback(nextEndpoint, payload.baton);
        throw err;
      }
      const commitResults = commitPayload.results ?? [];
      for (const step of commitResults) {
        if (step && step.type === "error") {
          await sendRollback(resolveNextEndpoint(commitPayload, nextEndpoint), commitPayload.baton);
          const msg = step.error?.message ?? "Error al confirmar transacción SQL.";
          throw new DatabaseError("Error de persistencia.", mapHranaErrorCode(msg));
        }
      }
      if (commitResults.length < 1) {
        await sendRollback(resolveNextEndpoint(commitPayload, nextEndpoint), commitPayload.baton);
        throw new DatabaseError("Respuesta incompleta al confirmar transacción en Turso.", "DB_BAD_RESPONSE");
      }
    }

    const out: SqlResult[] = [];
    for (let i = offset; i < expectedEnd; i++) {
      const step = stepResults[i];
      const execResult = step?.response?.result;
      if (!execResult) {
        out.push({ rows: [], rowsAffected: 0 });
        continue;
      }
      const rows: Array<Record<string, unknown>> = [];
      for (const rawRow of execResult.rows) {
        const obj: Record<string, unknown> = {};
        for (let c = 0; c < execResult.cols.length; c++) {
          const colName = execResult.cols[c]?.name ?? `col_${c}`;
          obj[colName] = fromHranaValue(rawRow[c]);
        }
        rows.push(obj);
      }
      out.push({
        rows,
        rowsAffected: execResult.affected_row_count ?? 0,
      });
    }
    return out;
  }

  return {
    async execute(stmt: SqlStatement): Promise<SqlResult> {
      const results = await runPipeline([stmt], false);
      return results[0] ?? { rows: [], rowsAffected: 0 };
    },
    async transaction(stmts: readonly SqlStatement[]): Promise<SqlResult[]> {
      if (stmts.length === 0) {
        return [];
      }
      return runPipeline(stmts, true);
    },
  };
}

async function openLocalSqlite(location: string): Promise<LocalSqliteDb> {
  const cached = localDbCache.get(location);
  if (cached) {
    return cached;
  }
  const sqliteMod = await import("node:sqlite");
  const db = new sqliteMod.DatabaseSync(location);
  db.exec("PRAGMA foreign_keys = ON;");
  localDbCache.set(location, db);
  return db;
}

function isWriteQuery(sql: string): boolean {
  const trimmed = sql.trimStart().toUpperCase();
  return (
    trimmed.startsWith("INSERT") ||
    trimmed.startsWith("UPDATE") ||
    trimmed.startsWith("DELETE") ||
    trimmed.startsWith("REPLACE")
  );
}

function runLocalStmt(db: LocalSqliteDb, stmt: SqlStatement): SqlResult {
  // node:sqlite admite placeholders posicionales "?" (convertir ?N -> ?)
  const convertedArgs: SqlArg[] = [];
  const rawArgs = stmt.args ?? [];
  const normalizedSql = stmt.sql.replace(/\?(\d+)/g, (_m: string, idxStr: string) => {
    const idx = Number(idxStr) - 1;
    const val = idx >= 0 && idx < rawArgs.length ? (rawArgs[idx] ?? null) : null;
    convertedArgs.push(val);
    return "?";
  });

  const hasNumbered = convertedArgs.length > 0;
  const finalArgs = hasNumbered ? convertedArgs : [...rawArgs];
  const prepared = db.prepare(normalizedSql);

  try {
    if (isWriteQuery(normalizedSql) && !normalizedSql.toUpperCase().includes("RETURNING")) {
      const runInfo = prepared.run(...finalArgs);
      return { rows: [], rowsAffected: Number(runInfo.changes) };
    }
    const rows = prepared.all(...finalArgs);
    return { rows, rowsAffected: rows.length };
  } catch (err: unknown) {
    const msg = err instanceof Error ? err.message : "SQL error";
    throw new DatabaseError("Error de persistencia.", mapHranaErrorCode(msg));
  }
}

function createLocalSqliteClient(location: string): DbClient {
  return {
    async execute(stmt: SqlStatement): Promise<SqlResult> {
      const db = await openLocalSqlite(location);
      db.exec("PRAGMA foreign_keys = ON;");
      return runLocalStmt(db, stmt);
    },
    async transaction(stmts: readonly SqlStatement[]): Promise<SqlResult[]> {
      if (stmts.length === 0) {
        return [];
      }
      const db = await openLocalSqlite(location);
      db.exec("PRAGMA foreign_keys = ON;");
      db.exec("BEGIN IMMEDIATE;");
      try {
        const results: SqlResult[] = [];
        for (const st of stmts) {
          results.push(runLocalStmt(db, st));
        }
        db.exec("COMMIT;");
        return results;
      } catch (err: unknown) {
        try {
          db.exec("ROLLBACK;");
        } catch {
          // Ignorar fallo secundario en rollback
        }
        throw err;
      }
    },
  };
}

export function getDbClient(): DbClient {
  const rawUrl = process.env.TURSO_DATABASE_URL?.trim() ?? "";
  if (!rawUrl) {
    throw new DatabaseError("TURSO_DATABASE_URL no está configurada.", "DB_CONFIG");
  }

  if (rawUrl === ":memory:" || rawUrl.startsWith("file:")) {
    const isProductionRuntime =
      process.env.VERCEL_ENV === "production" ||
      (process.env.NODE_ENV === "production" && process.env.ALLOW_LOCALHOST_DEV !== "true");
    if (isProductionRuntime) {
      throw new DatabaseError("SQLite local no está permitido en producción.", "DB_CONFIG");
    }
    const location = rawUrl === ":memory:" ? ":memory:" : rawUrl.slice("file:".length);
    return createLocalSqliteClient(location);
  }

  const authToken = process.env.TURSO_AUTH_TOKEN?.trim() ?? "";
  if (!authToken) {
    throw new DatabaseError("TURSO_AUTH_TOKEN no está configurada.", "DB_CONFIG");
  }
  return createTursoHttpClient(rawUrl, authToken);
}
