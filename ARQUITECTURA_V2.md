# ARQUITECTURA_V2.md — Diseño Técnico de Proyecto Quimera

Documento de referencia arquitectónica del estado actual de **Proyecto Quimera (Elysium OS // Sector Siete)** en la rama `avance`.

---

## 1. Stack Técnico y Despliegue
| Capa | Tecnología / Detalle |
| :--- | :--- |
| **Motor de juego** | **Godot Engine `4.8.stable`** (GDScript tipado, resolución base `1152x648`) |
| **Exportación Web** | Build **WASM single-threaded** en `public/` (sin depender de `SharedArrayBuffer` / COOP-COEP) |
| **Backend Serverless** | **Vercel Serverless Functions** en TypeScript (`api/`, límite de **12 funciones** en Vercel Hobby) |
| **Base de Datos** | **Turso / libSQL** (`db/schema.sql`) |
| **Autenticación** | Cookies **`HttpOnly` (`pq_session`)** (`api/auth/*`, `api/session/me.ts`) + cliente offline-first (`scripts/ApiClient.gd`) |
| **Producción** | https://proyecto-quimera.vercel.app |

En build Web, `ApiClient._ready()` resuelve `_base_url` dinámicamente mediante `window.location.origin` (y usa `http://localhost:3000` únicamente en debug de escritorio).

---

## 2. Desacoplamiento por Capas
* **Datos y VFS (`data/`, `db/`):** Sistema de archivos virtual `data/vfs_elysium_base.json` y esquema SQL `db/schema.sql`.
* **Simulación y reglas (`scripts/`):** Intérprete Linux (`shell_linux.gd`), autocompletado (`autocompletado_terminal.gd`), sugerencias estilo *fish* (`fish_input_helper.gd`), misiones por jornada (`misiones_dia*.gd`), gestor de progreso (`gestor_progreso.gd`) y trofeos (`gestor_logros.gd`).
* **Interfaz y escenas (`scenes/`, `assets/`, `shaders/`):** Escritorio **Elysium OS** (`escritorio_os.tscn`), transiciones de día (`intro_dia.tscn`, `cierre_dia.tscn`), finales cinematográficos, créditos, incidentes, menú y panel de administración.

---

## 3. Campaña de 7 Días, Dos Finales y Créditos Dinámicos
* **Campaña completa (Días 1–7):** El usuario inicia sesión en `pantalla_login_so.tscn` (Día 1) y avanza por 7 jornadas resolviendo investigaciones reales en terminal Linux simulada con permisos POSIX progresivos y persistencia de barras (`integridad` / `amenaza`, acotadas con `clampi`).
* **Lore y cierre del Día 7:** La trama culmina en la revelación de control mental de **Proyecto Quimera**. `cierre_dia.tscn` oculta `boton_continuar` y ofrece dos decisiones excluyentes:
  * **Corporativo** → `scenes/final_corporativo.tscn` + `assets/final_corporativo_iceberg.svg`
  * **Hacker** → `scenes/final_hacker.tscn` + `assets/final_hacker_p2p.svg`
* **Créditos dinámicos:** Ambas escenas finales desembocan en `scenes/creditos.tscn` (`scripts/creditos.gd`), que adapta encabezado, paleta y mensaje según el final elegido (`corporativo`, `hacker` o `general`).

---

## 4. Modo Incidentes y Sistema de Trofeos v2
* **4 escenarios aislados (`selector_incidentes.tscn`):**
  1. `incidente_01` — Hospital San Lucas (`incidente_hospital.tscn`)
  2. `incidente_02` — Grupo Andina S.A. (`incidente_empresa.tscn`)
  3. `incidente_03` — Red Eléctrica Nacional (`incidente_electrica.tscn`)
  4. `incidente_04` — Centro Aeroespacial (`incidente_aeroespacial.tscn`)
* **Trofeos v2 (`gestor_logros.gd`, `trofeos.tscn`):** **14 trofeos** por un total de **475 puntos** entre Historia e Incidentes, con persistencia aislada por usuario.

---

## 5. Aislamiento Multiusuario y Sincronización
* **Archivos aislados en disco por cuenta:**
  * `user://progreso_u_<hash16>.cfg`
  * `user://trofeos_u_<hash16>.json`
  * `user://sync_queue_u_<hash16>.json`
* **Sincronización remota:** `PUT /api/progress/sync` con control de concurrencia optimista mediante `revision` y coalescencia de payloads `story` / `incident` / `incidents` en `ApiClient.gd`.
* **Cierre de sesión seguro en Web:** Al salir o cerrar sesión se invoca `api.logout()`, se limpia el estado local y se marca `skip_auto_login_once` para evitar condiciones de carrera con `fetch_me` en `pantalla_acceso.tscn`.

---

## 6. Feature Flag de Ciberarena
* Los módulos de **Ciberarena / Liga Sector 7 / Brecha Directa** están controlados por `CIBERARENA_ENABLED` en `scripts/menu_principal.gd`:
  * `avance`: `true` (en desarrollo).
  * `main` / `produccion`: `false` (respetando el límite de 12 Serverless Functions en Vercel Hobby).

---

## 7. Verificación Headless
Suites automatizadas en la raíz del proyecto: `verify_dia5.gd`, `verify_dia6.gd`, `verify_dia7.gd` y `verify_persistencia_barras.gd`.
