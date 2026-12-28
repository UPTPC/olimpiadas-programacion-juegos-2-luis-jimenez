// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

export type LigaMode = "ranked" | "practice";
export type LigaAccessTier = "open" | "pro" | "institution";

export interface OleadaCatalogEntry {
  id: string;
  mode: LigaMode;
  access_tier: LigaAccessTier;
  inicio_utc: string;
  fin_utc: string;
  puntos_base: number;
  bono_tiempo_max: number;
  penalizacion_reintento: number;
  duracion_objetivo_seg: number;
  flag_pattern: RegExp;
  min_elapsed_sec: number;
  check_ids: ReadonlySet<string>;
}

const DEFAULT_FLAG_PATTERN = /^S7\{[A-Za-z0-9_-]{4,64}\}$/;

// Fuente única del catálogo de Liga Sector 7 (sincronizado con data/liga_oleadas.json).
export const OLEADA_CATALOG: ReadonlyMap<string, OleadaCatalogEntry> = new Map([
  [
    "ctf_forense_01",
    {
      id: "ctf_forense_01",
      mode: "ranked",
      access_tier: "open",
      inicio_utc: "2025-01-01T00:00:00Z",
      fin_utc: "2027-12-31T23:59:59Z",
      puntos_base: 1000,
      bono_tiempo_max: 400,
      penalizacion_reintento: 75,
      duracion_objetivo_seg: 180,
      flag_pattern: DEFAULT_FLAG_PATTERN,
      min_elapsed_sec: 1,
      check_ids: new Set(["ctf_for_01_meta", "ctf_for_01_decode", "ctf_for_01_flag"]),
    },
  ],
  [
    "scada_red_01",
    {
      id: "scada_red_01",
      mode: "ranked",
      access_tier: "open",
      inicio_utc: "2026-01-01T00:00:00Z",
      fin_utc: "2026-01-07T23:59:59Z",
      puntos_base: 1200,
      bono_tiempo_max: 500,
      penalizacion_reintento: 100,
      duracion_objetivo_seg: 240,
      flag_pattern: DEFAULT_FLAG_PATTERN,
      min_elapsed_sec: 1,
      check_ids: new Set(["scada_check_1", "scada_check_2", "scada_check_3"]),
    },
  ],
]);

const VALID_OLEADA_IDS: ReadonlySet<string> = new Set(OLEADA_CATALOG.keys());

export function getCatalog(): ReadonlyMap<string, OleadaCatalogEntry> {
  return OLEADA_CATALOG;
}

export function getValidOleadaIds(): ReadonlySet<string> {
  return VALID_OLEADA_IDS;
}

export function getOleada(oleadaId: string): OleadaCatalogEntry | undefined {
  return OLEADA_CATALOG.get(oleadaId.trim());
}

export interface OleadaWindowValidation {
  ok: boolean;
  status: "active" | "upcoming" | "closed" | "open_override" | "invalid";
  inicio_unix: number;
  fin_unix: number;
  remaining_sec: number;
}

export interface WindowValidationOptions {
  allowOutsideWindow?: boolean;
}

export function isOutsideWindowOverrideEnabled(): boolean {
  const raw = (process.env["LIGA_ALLOW_OUTSIDE_WINDOW"] ?? "").trim().toLowerCase();
  return raw === "1" || raw === "true" || raw === "yes";
}

function parseIsoUtcToUnix(iso: string): number {
  const ms = Date.parse(iso);
  if (!Number.isFinite(ms)) {
    return 0;
  }
  return Math.floor(ms / 1000);
}

export function validateOleadaWindow(
  oleada: OleadaCatalogEntry,
  nowUnix: number = Math.floor(Date.now() / 1000),
  options: WindowValidationOptions = {}
): OleadaWindowValidation {
  const inicioUnix = parseIsoUtcToUnix(oleada.inicio_utc);
  const finUnix = parseIsoUtcToUnix(oleada.fin_utc);
  const allowOverride = options.allowOutsideWindow ?? isOutsideWindowOverrideEnabled();

  if (finUnix <= inicioUnix) {
    if (allowOverride) {
      return { ok: true, status: "open_override", inicio_unix: inicioUnix, fin_unix: finUnix, remaining_sec: 0 };
    }
    return { ok: false, status: "invalid", inicio_unix: inicioUnix, fin_unix: finUnix, remaining_sec: 0 };
  }

  if (nowUnix < inicioUnix) {
    if (allowOverride) {
      return { ok: true, status: "open_override", inicio_unix: inicioUnix, fin_unix: finUnix, remaining_sec: 0 };
    }
    return { ok: false, status: "upcoming", inicio_unix: inicioUnix, fin_unix: finUnix, remaining_sec: 0 };
  }

  if (nowUnix > finUnix) {
    if (allowOverride) {
      return { ok: true, status: "open_override", inicio_unix: inicioUnix, fin_unix: finUnix, remaining_sec: 0 };
    }
    return { ok: false, status: "closed", inicio_unix: inicioUnix, fin_unix: finUnix, remaining_sec: 0 };
  }

  return {
    ok: true,
    status: "active",
    inicio_unix: inicioUnix,
    fin_unix: finUnix,
    remaining_sec: Math.max(0, finUnix - nowUnix),
  };
}

export function validateFlagFormat(flag: string, oleada?: OleadaCatalogEntry): boolean {
  const clean = flag.trim();
  const pattern = oleada?.flag_pattern ?? DEFAULT_FLAG_PATTERN;
  return pattern.test(clean);
}
