// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

import { createHash, randomBytes, scrypt, timingSafeEqual } from "node:crypto";
import type { ApiRequest, ApiResponse, DbClient } from "./types.js";

export const SESSION_COOKIE_NAME = "pq_session";
export const MAX_JSON_BODY_BYTES = 32768;

const SCRYPT_N = 16384;
const SCRYPT_R = 8;
const SCRYPT_P = 1;
const SCRYPT_KEYLEN = 64;

const DUMMY_SALT_HEX = "00112233445566778899aabbccddeeff";
let dummyHashPromise: Promise<string> | null = null;

function scryptAsync(
  password: string,
  salt: Uint8Array,
  keylen: number
): Promise<Uint8Array & { toString(encoding?: string): string }> {
  return new Promise((resolve, reject) => {
    scrypt(password, salt, keylen, { N: SCRYPT_N, r: SCRYPT_R, p: SCRYPT_P }, (err, derivedKey) => {
      if (err) {
        reject(err);
        return;
      }
      resolve(derivedKey);
    });
  });
}

function getDummyHashHex(): Promise<string> {
  if (!dummyHashPromise) {
    dummyHashPromise = scryptAsync(
      "dummy-password-placeholder",
      Buffer.from(DUMMY_SALT_HEX, "hex"),
      SCRYPT_KEYLEN
    ).then((derived) => derived.toString("hex"));
    dummyHashPromise.catch(() => {
      dummyHashPromise = null;
    });
  }
  return dummyHashPromise;
}

export function getHeaderValue(req: ApiRequest, name: string): string {
  const lower = name.toLowerCase();
  const value = req.headers[lower] ?? req.headers[name];
  if (Array.isArray(value)) {
    return value[0] ?? "";
  }
  return typeof value === "string" ? value : "";
}

export function applySecurityHeaders(res: ApiResponse): void {
  res.setHeader("X-Content-Type-Options", "nosniff");
  res.setHeader("X-Frame-Options", "DENY");
  res.setHeader("Referrer-Policy", "no-referrer");
  res.setHeader("Cache-Control", "no-store");
  res.setHeader("Pragma", "no-cache");
  res.setHeader("Content-Security-Policy", "default-src 'none'; frame-ancestors 'none'");
  res.setHeader("Strict-Transport-Security", "max-age=31536000; includeSubDomains; preload");
  res.setHeader("Vary", "Origin");
}

export function sendJson(res: ApiResponse, statusCode: number, body: Record<string, unknown>): void {
  res.statusCode = statusCode;
  res.setHeader("Content-Type", "application/json; charset=utf-8");
  res.end(JSON.stringify(body));
}

function getAllowedOrigins(): Set<string> {
  const allowed = new Set<string>();
  const envOrigins = process.env.ALLOWED_ORIGINS ?? "";
  for (const part of envOrigins.split(",")) {
    const trimmed = part.trim().replace(/\/+$/, "");
    if (trimmed) {
      allowed.add(trimmed);
    }
  }
  const vercelUrl = process.env.VERCEL_URL?.trim();
  if (vercelUrl) {
    allowed.add(`https://${vercelUrl.replace(/^https?:\/\//, "").replace(/\/+$/, "")}`);
  }
  const branchUrl = process.env.VERCEL_BRANCH_URL?.trim();
  if (branchUrl) {
    allowed.add(`https://${branchUrl.replace(/^https?:\/\//, "").replace(/\/+$/, "")}`);
  }
  const prodUrl = process.env.VERCEL_PROJECT_PRODUCTION_URL?.trim();
  if (prodUrl) {
    allowed.add(`https://${prodUrl.replace(/^https?:\/\//, "").replace(/\/+$/, "")}`);
  }
  return allowed;
}

function isOriginAllowed(origin: string): boolean {
  const normalized = origin.trim().replace(/\/+$/, "");
  if (!normalized) {
    return true;
  }
  if (getAllowedOrigins().has(normalized)) {
    return true;
  }
  if (process.env.ALLOW_LOCALHOST_DEV === "true" && process.env.NODE_ENV !== "production") {
    if (/^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(normalized)) {
      return true;
    }
  }
  return false;
}

export function handleCorsAndOrigin(
  req: ApiRequest,
  res: ApiResponse,
  allowedMethods: readonly string[]
): boolean {
  applySecurityHeaders(res);
  const origin = getHeaderValue(req, "origin");

  if (origin) {
    if (!isOriginAllowed(origin)) {
      sendJson(res, 403, { error: "Origen no permitido." });
      return false;
    }
    res.setHeader("Access-Control-Allow-Origin", origin.trim().replace(/\/+$/, ""));
    res.setHeader("Access-Control-Allow-Credentials", "true");
    res.setHeader("Access-Control-Allow-Headers", "Content-Type, Authorization, X-Client-Platform");
    res.setHeader("Access-Control-Allow-Methods", [...allowedMethods, "OPTIONS"].join(", "));
  }

  const method = (req.method ?? "").toUpperCase();
  if (method === "OPTIONS") {
    res.statusCode = 204;
    res.end();
    return false;
  }
  if (!allowedMethods.includes(method)) {
    res.setHeader("Allow", [...allowedMethods, "OPTIONS"].join(", "));
    sendJson(res, 405, { error: "Método HTTP no permitido." });
    return false;
  }
  return true;
}

export async function hashPassword(password: string): Promise<{ hashHex: string; saltHex: string }> {
  const salt = randomBytes(16);
  const derived = await scryptAsync(password, salt, SCRYPT_KEYLEN);
  return {
    hashHex: derived.toString("hex"),
    saltHex: salt.toString("hex"),
  };
}

export async function verifyPassword(password: string, storedHashHex: string, storedSaltHex: string): Promise<boolean> {
  if (!/^[0-9a-f]{32}$/i.test(storedSaltHex) || !/^[0-9a-f]{128}$/i.test(storedHashHex)) {
    return false;
  }
  const salt = Buffer.from(storedSaltHex, "hex");
  const expected = Buffer.from(storedHashHex, "hex");
  const actual = await scryptAsync(password, salt, SCRYPT_KEYLEN);
  if (actual.length !== expected.length) {
    return false;
  }
  return timingSafeEqual(actual, expected);
}

export async function verifyDummyPassword(password: string): Promise<void> {
  const dummyHashHex = await getDummyHashHex();
  await verifyPassword(password, dummyHashHex, DUMMY_SALT_HEX);
}

export function generateSessionToken(): string {
  return randomBytes(32).toString("base64url");
}

const TOKEN_FORMAT_PATTERN = /^[A-Za-z0-9\-_]+$/;
const DANGEROUS_KEYS = new Set(["__proto__", "constructor", "prototype"]);

function getSessionPepper(): string {
  const pepper = process.env.SESSION_PEPPER?.trim() ?? "";
  if (!pepper && process.env.NODE_ENV === "production") {
    throw new Error("SESSION_PEPPER es obligatorio en producción.");
  }
  return pepper;
}

export function hashSessionToken(rawToken: string): string {
  const pepper = getSessionPepper();
  return createHash("sha256")
    .update(pepper ? `${pepper}:${rawToken}` : rawToken)
    .digest("hex");
}

export function hashClientIp(req: ApiRequest): string {
  const vercelForwarded = getHeaderValue(req, "x-vercel-forwarded-for").trim();
  const realIp = getHeaderValue(req, "x-real-ip").trim();
  const forwarded = getHeaderValue(req, "x-forwarded-for");
  const forwardedParts = forwarded
    .split(",")
    .map((part) => part.trim())
    .filter((part) => part.length > 0);
  const trustedForwardedIp =
    forwardedParts.length > 0 ? (forwardedParts[forwardedParts.length - 1] ?? "") : "";
  const rawIp =
    (vercelForwarded ? (vercelForwarded.split(",")[0]?.trim() ?? "") : "") ||
    realIp ||
    trustedForwardedIp ||
    req.socket?.remoteAddress ||
    "unknown";
  const pepper = getSessionPepper();
  return createHash("sha256")
    .update(pepper ? `ip:${pepper}:${rawIp}` : `ip:${rawIp}`)
    .digest("hex")
    .slice(0, 32);
}

export function parseBearerToken(req: ApiRequest): string | null {
  const authHeader = getHeaderValue(req, "authorization").trim();
  if (!authHeader) {
    return null;
  }
  const match = /^Bearer\s+([^\s]+)$/i.exec(authHeader);
  if (!match) {
    return null;
  }
  const token = match[1] ?? "";
  if (!token || token.length > 256 || !TOKEN_FORMAT_PATTERN.test(token)) {
    return null;
  }
  return token;
}

export function extractSessionToken(req: ApiRequest): string | null {
  return parseBearerToken(req) ?? parseCookie(req, SESSION_COOKIE_NAME);
}

export function isNativeClient(req: ApiRequest): boolean {
  return getHeaderValue(req, "x-client-platform").trim().toLowerCase() === "native";
}

export function parseCookie(req: ApiRequest, cookieName: string): string | null {
  const rawHeader = getHeaderValue(req, "cookie");
  if (!rawHeader) {
    return null;
  }
  const parts = rawHeader.split(";");
  for (const part of parts) {
    const eqIndex = part.indexOf("=");
    if (eqIndex <= 0) {
      continue;
    }
    const key = part.slice(0, eqIndex).trim();
    if (key === cookieName) {
      const val = part.slice(eqIndex + 1).trim();
      if (!val || val.length > 256 || !TOKEN_FORMAT_PATTERN.test(val)) {
        return null;
      }
      return val;
    }
  }
  return null;
}

export function buildSessionCookie(rawToken: string, maxAgeSeconds: number): string {
  return `${SESSION_COOKIE_NAME}=${rawToken}; HttpOnly; Secure; SameSite=Lax; Path=/; Max-Age=${Math.floor(maxAgeSeconds)}`;
}

export function buildClearSessionCookie(): string {
  return `${SESSION_COOKIE_NAME}=; HttpOnly; Secure; SameSite=Lax; Path=/; Max-Age=0`;
}

export function nowUnixSeconds(): number {
  return Math.floor(Date.now() / 1000);
}

export async function enforceRateLimit(
  db: DbClient,
  bucketKey: string,
  maxHits: number,
  windowSeconds: number,
  blockSeconds: number
): Promise<{ allowed: boolean; retryAfter: number }> {
  const now = nowUnixSeconds();
  const res = await db.execute({
    sql:
      "INSERT INTO rate_limits (bucket_key, window_start, hit_count, blocked_until, updated_at) " +
      "VALUES (?1, ?2, 1, 0, ?2) " +
      "ON CONFLICT(bucket_key) DO UPDATE SET " +
      "window_start = CASE " +
      "  WHEN blocked_until > ?2 THEN window_start " +
      "  WHEN ?2 - window_start >= ?3 THEN ?2 " +
      "  ELSE window_start " +
      "END, " +
      "hit_count = CASE " +
      "  WHEN blocked_until > ?2 THEN hit_count " +
      "  WHEN ?2 - window_start >= ?3 THEN 1 " +
      "  ELSE hit_count + 1 " +
      "END, " +
      "blocked_until = CASE " +
      "  WHEN blocked_until > ?2 THEN blocked_until " +
      "  WHEN ?2 - window_start >= ?3 THEN 0 " +
      "  WHEN hit_count + 1 > ?4 THEN ?2 + ?5 " +
      "  ELSE 0 " +
      "END, " +
      "updated_at = ?2 " +
      "RETURNING window_start, hit_count, blocked_until",
    args: [bucketKey, now, windowSeconds, maxHits, blockSeconds],
  });

  const row = res.rows[0];
  const blockedUntil = Number(row?.["blocked_until"] ?? 0);
  if (blockedUntil > now) {
    return { allowed: false, retryAfter: blockedUntil - now };
  }
  return { allowed: true, retryAfter: 0 };
}

export function isPlainObject(value: unknown): value is Record<string, unknown> {
  if (typeof value !== "object" || value === null || Array.isArray(value)) {
    return false;
  }
  const proto = Object.getPrototypeOf(value);
  return proto === Object.prototype || proto === null;
}

export function hasDangerousKeys(value: unknown): boolean {
  if (Array.isArray(value)) {
    for (const item of value) {
      if (hasDangerousKeys(item)) {
        return true;
      }
    }
    return false;
  }
  if (typeof value === "object" && value !== null) {
    for (const key of Object.keys(value)) {
      if (DANGEROUS_KEYS.has(key)) {
        return true;
      }
      if (hasDangerousKeys((value as Record<string, unknown>)[key])) {
        return true;
      }
    }
  }
  return false;
}

export async function readJsonBody(
  req: ApiRequest,
  maxBytes: number = MAX_JSON_BODY_BYTES
): Promise<{ ok: true; data: Record<string, unknown> } | { ok: false; status: number; error: string }> {
  const contentType = getHeaderValue(req, "content-type").toLowerCase();
  if (!contentType.includes("application/json")) {
    return { ok: false, status: 415, error: "Content-Type debe ser application/json." };
  }

  if (req.body !== undefined && req.body !== null) {
    if (typeof req.body === "string") {
      if (Buffer.byteLength(req.body, "utf8") > maxBytes) {
        return { ok: false, status: 413, error: "Cuerpo JSON demasiado grande." };
      }
      try {
        const parsed: unknown = JSON.parse(req.body);
        if (!isPlainObject(parsed)) {
          return { ok: false, status: 400, error: "El cuerpo debe ser un objeto JSON." };
        }
        if (hasDangerousKeys(parsed)) {
          return { ok: false, status: 400, error: "El cuerpo JSON contiene claves no permitidas." };
        }
        return { ok: true, data: parsed };
      } catch {
        return { ok: false, status: 400, error: "JSON inválido." };
      }
    }
    if (isPlainObject(req.body)) {
      if (hasDangerousKeys(req.body)) {
        return { ok: false, status: 400, error: "El cuerpo JSON contiene claves no permitidas." };
      }
      const encoded = JSON.stringify(req.body);
      if (Buffer.byteLength(encoded, "utf8") > maxBytes) {
        return { ok: false, status: 413, error: "Cuerpo JSON demasiado grande." };
      }
      return { ok: true, data: req.body };
    }
    return { ok: false, status: 400, error: "El cuerpo debe ser un objeto JSON." };
  }

  const asyncIterFn = req[Symbol.asyncIterator];
  if (typeof asyncIterFn !== "function") {
    return { ok: false, status: 400, error: "Cuerpo JSON requerido." };
  }

  const chunks: Uint8Array[] = [];
  let totalBytes = 0;
  try {
    const iterator = asyncIterFn.call(req);
    while (true) {
      const step = await iterator.next();
      if (step.done) {
        break;
      }
      const chunkVal = step.value;
      const bytes =
        typeof chunkVal === "string"
          ? Buffer.from(chunkVal, "utf8")
          : chunkVal instanceof Uint8Array
            ? chunkVal
            : Buffer.from(String(chunkVal), "utf8");
      totalBytes += bytes.byteLength;
      if (totalBytes > maxBytes) {
        return { ok: false, status: 413, error: "Cuerpo JSON demasiado grande." };
      }
      chunks.push(bytes);
    }
  } catch {
    return { ok: false, status: 400, error: "No se pudo leer el cuerpo de la solicitud." };
  }

  if (totalBytes === 0) {
    return { ok: false, status: 400, error: "Cuerpo JSON vacío." };
  }

  const rawText = Buffer.concat(chunks).toString("utf8");
  try {
    const parsed: unknown = JSON.parse(rawText);
    if (!isPlainObject(parsed)) {
      return { ok: false, status: 400, error: "El cuerpo debe ser un objeto JSON." };
    }
    if (hasDangerousKeys(parsed)) {
      return { ok: false, status: 400, error: "El cuerpo JSON contiene claves no permitidas." };
    }
    return { ok: true, data: parsed };
  } catch {
    return { ok: false, status: 400, error: "JSON inválido." };
  }
}
