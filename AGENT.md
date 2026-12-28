# AGENT.md — Contrato de Desarrollo para Proyecto Quimera

Este documento rige el comportamiento de los agentes de IA en **Antigravity IDE** sobre el repositorio de **Proyecto Quimera (Elysium OS // Sector Siete)** para las Olimpiadas Universitarias de Programación de Juegos (UPTPC, enero de 2027).

---

## 1. Regla Prioritaria de Ahorro de Tokens
* **Antes de inspeccionar archivos o planificar cambios**, lee `TOKEN_BUDGET.md`, `ESTADO_PROYECTO.md` y `GIT_WORKFLOW.md` (y `docs/CONTEXTO_RAPIDO.md` cuando necesites mapa rápido).
* Aplica sin excepción las restricciones de lectura por rangos, exclusión de binarios/`.godot/` y respuestas breves definidas en `TOKEN_BUDGET.md`.

---

## 2. Identidad, Idioma y Stack Técnico
* **Motor y lenguaje:** **Godot Engine `4.8.stable`** con **GDScript** tipado.
* **Backend y persistencia remota:** **Vercel Serverless Functions** (TypeScript, tope de **12 funciones** en plan Hobby) + **Turso / libSQL** (`db/schema.sql`).
* **Autenticación:** Cookies **`HttpOnly` (`pq_session`)** para cuentas multiusuario, más modo local/invitado offline-first vía `scripts/ApiClient.gd`.
* **Despliegue activo:** https://proyecto-quimera.vercel.app
* **Idioma del proyecto:** Todo el código, comentarios, UI, narrativas, logs simulados y documentación deben estar en **español**.
* **Plataformas objetivo:** PC (escritorio), Web (WASM single-threaded) y adaptación Móvil.
* **Optimización para bajos recursos:** Evitar procesos pesados por frame (`_process`), asignaciones innecesarias en bucles y texturas/efectos sobrecargados.

---

## 3. Lineamientos Clave de Diseño (Estado Actual)
* **Campaña principal de 7 días (Corporación Elysium / Elysium OS // Sector Siete):**
  * **Días 1–7:** Progresión completa en escritorio `scenes/escritorio_os.tscn` con terminal Linux simulada (`scripts/shell_linux.gd`), autocompletado `Tab`, permisos POSIX por día, persistencia de barras (`integridad` / `amenaza`) con `clamp(...)` y lore de control mental.
  * **Cierre Día 7:** Bifurcación en dos finales cinematográficos interactivos con SVGs propios (`assets/final_corporativo_iceberg.svg`, `assets/final_hacker_p2p.svg`) y pantalla de **créditos dinámicos** (`scenes/creditos.tscn`).
* **Modo Incidentes:** 4 escenarios aislados (`hospital`, `empresa`, `electrica`, `aeroespacial`). **No** realizar refactors masivos de los `incidente_*.gd` / `incidente_*_fs.gd` sin autorización explícita.
* **Sistema de Trofeos v2:** **14 trofeos** (**475 puntos**) con persistencia aislada por usuario.
* **Ciberarena (feature flag):** Controlada por `CIBERARENA_ENABLED` en `scripts/menu_principal.gd` (`true` en `avance`, `false` en `main`/`produccion`).

---

## 4. Restricciones de Operación
* No modificar archivos que no correspondan a la micro-tarea solicitada.
* No ejecutar `git commit`, `git push` ni cambios de rama salvo indicación explícita; dejar los cambios listos y reportar `git status -s`.
* Validar los cambios con pruebas headless (`verify_dia5.gd`, `verify_dia6.gd`, `verify_dia7.gd`, `verify_persistencia_barras.gd`) cuando aplique.
