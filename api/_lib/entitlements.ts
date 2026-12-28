// Proyecto Quimera - Sistema de Analisis Forense
// Copyright (C) 2026 Luis Jimenez
// Licencia: GNU GPL v3.0 (ver LICENSE)

export interface EntitlementResult {
  allowed: boolean;
  reason: string;
}

export interface UserCapabilities {
  liga_ranked: EntitlementResult;
  liga_practice: EntitlementResult;
  incident_files: EntitlementResult;
}

// Acceso 100% abierto actualmente; el cliente consulta capabilities en lugar de plan == "pro".
export function checkEntitlement(_user: unknown, _feature: string): EntitlementResult {
  return { allowed: true, reason: "open_access" };
}

export function buildUserCapabilities(user: unknown): UserCapabilities {
  return {
    liga_ranked: checkEntitlement(user, "liga_ranked"),
    liga_practice: checkEntitlement(user, "liga_practice"),
    incident_files: checkEntitlement(user, "incident_files"),
  };
}
