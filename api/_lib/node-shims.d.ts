// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)
//
// Declaraciones mínimas de built-ins de Node.js para verificación estricta sin node_modules.

declare const process: {
  readonly env: Record<string, string | undefined>;
};

interface BufferConstructorLike {
  from(input: string, encoding?: string): Uint8Array & { toString(encoding?: string): string };
  concat(list: readonly Uint8Array[]): Uint8Array & { toString(encoding?: string): string };
  byteLength(input: string, encoding?: string): number;
}

declare const Buffer: BufferConstructorLike;

declare module "node:crypto" {
  export interface ScryptOptions {
    N?: number;
    r?: number;
    p?: number;
    maxmem?: number;
  }
  export function randomBytes(size: number): Uint8Array & { toString(encoding?: string): string };
  export function randomUUID(): string;
  export function scrypt(
    password: string,
    salt: string | Uint8Array,
    keylen: number,
    options: ScryptOptions,
    callback: (err: Error | null, derivedKey: Uint8Array & { toString(encoding?: string): string }) => void
  ): void;
  export function scryptSync(
    password: string,
    salt: string | Uint8Array,
    keylen: number,
    options?: ScryptOptions
  ): Uint8Array & { toString(encoding?: string): string };
  export function createHash(algorithm: string): {
    update(data: string | Uint8Array): { digest(encoding: string): string };
  };
  export function timingSafeEqual(a: Uint8Array, b: Uint8Array): boolean;
}

declare module "node:sqlite" {
  export interface StatementSyncRunResult {
    changes: number | bigint;
    lastInsertRowid: number | bigint;
  }
  export interface StatementSync {
    all(...params: unknown[]): Array<Record<string, unknown>>;
    run(...params: unknown[]): StatementSyncRunResult;
  }
  export class DatabaseSync {
    constructor(location: string);
    exec(sql: string): void;
    prepare(sql: string): StatementSync;
    close(): void;
  }
}
