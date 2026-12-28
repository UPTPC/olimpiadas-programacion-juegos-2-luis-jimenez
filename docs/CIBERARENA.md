# Ciberarena — Arquitectura y Modos

Módulo competitivo y de práctica táctica de **Proyecto Quimera**, con estética unificada **Elysium OS // Sector Siete** (`#141a22` → `#0d1117`, superficie `#1b212a`, acento cian `#3daee9` para Liga y ámbar `#f0b849` para Brecha).

## Modos disponibles

| Modo | Descripción | Conectividad | Impacto en campaña |
| :--- | :--- | :--- | :--- |
| **Liga Sector 7 (CTF)** | Retos CTF / banderas encadenados (`med_os_01`, `scada_red_01`) con telemetría y ranking global. | Requiere sesión autenticada para envío oficial y tabla global. | Independiente de `incident_progress`. |
| **Brecha Directa** | Duelo táctico 1 vs 1 por turnos contra IA determinista (`atacar`, `defender/parchear`, `escanear`), integridad `clamp(0, 100)`, máx. 20 rondas. | 100% local / Offline OK. | Totalmente aislado de `liga_telemetria.gd` e `incident_progress`. |

## Archivos clave

- **Helpers compartidos**
  - `scripts/ciberarena_ui_theme.gd` (`CiberarenaUITheme`): paleta, factories de `StyleBoxFlat`, botones primarios/secundarios, badges, shader de fondo y SFX UI discreto usando `res://assets/audio/sfx/*.wav`.
  - `scripts/ciberarena_session_helper.gd` (`CiberarenaSessionHelper`): constantes de navegación, resolución de alias y lectura reactiva del estado de `ApiClient` (`AUTHENTICATED`, `UNAUTHENTICATED`, `OFFLINE`, `UNKNOWN`).
- **Hub Ciberarena**
  - `scenes/ciberarena.tscn`, `scripts/ciberarena.gd`: tarjetas diferenciadas de ambos modos e indicador real vinculado a `ApiClient.get_auth_state()` y la señal `auth_state_changed`.
- **Liga Sector 7**
  - `scenes/liga_sector7.tscn`, `scripts/liga_sector7.gd`, `scripts/liga_telemetria.gd`, `data/liga_oleadas.json`.
- **Brecha Directa**
  - `scenes/brecha_directa.tscn`, `scripts/brecha_directa.gd`: ficha informativa con fondo `shaders/fondo_elysium.gdshader` en ámbar `#f0b849` y acceso al duelo.
  - `scripts/brecha_reglas.gd` (`BrechaReglas`): motor de reglas por turnos e IA determinista.
  - `scenes/brecha_duelo.tscn`, `scripts/brecha_duelo.gd`: interfaz jugable (barras de integridad, log, botones/atajos `1`/`2`/`3`, revancha y retorno con `ESC`).

## Contrato HTTP `api/liga/*`

Todos los endpoints usan autenticación de sesión (`authenticateSession`) y rate limiting por usuario.

1. **`POST /api/liga/start`**
   - Body JSON: `{ "oleada_id": "med_os_01" | "scada_red_01" }`
   - Respuesta `200`: `{ ok: true, attempt_nonce, oleada_id, started_at, expires_at }` (TTL de 3600 s).
   - Uso: emitir un `attempt_nonce` de un solo uso antes de iniciar un intento competitivo.

2. **`POST /api/liga/submit`**
   - Headers: `Idempotency-Key` (máx. 128 chars) para evitar duplicados ante reintentos de red.
   - Body JSON: `oleada_id`, `attempt_nonce`, `checks` (lista/conjunto de check IDs validados del catálogo), `reintentos` (0–50) y telemetría asociada.
   - El servidor recalcula el puntaje autoritativo con la misma fórmula que `LigaTelemetria.calcular_puntaje` (`puntos_base`, `bono_tiempo_max`, `penalizacion_reintento`) y persiste en BD.

3. **`GET /api/liga/ranking`**
   - Query params: `oleada_id` (obligatorio), `limit` (1–50, default 20), `offset` (>= 0, default 0).
   - Orden: `puntaje_total DESC, checks_completed DESC, reintentos ASC, tiempo_seg ASC, created_at ASC, user_id ASC`.
