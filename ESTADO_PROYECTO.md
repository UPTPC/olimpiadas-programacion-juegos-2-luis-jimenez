# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera

* **Rama activa:** `avance`
* **Motor:** **Godot `4.8.stable`** (GDScript tipado, exportación Web WASM single-threaded)
* **Backend / DB:** **Vercel Serverless Functions** (TypeScript, tope 12 en Hobby) + **Turso / libSQL**
* **Despliegue en vivo:** https://proyecto-quimera.vercel.app
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`)

## Qué está listo y funcional
* **Campaña completa de 7 días** en **Elysium OS // Sector Siete** (`scenes/escritorio_os.tscn`, `scripts/shell_linux.gd`, `scripts/autocompletado_terminal.gd`, `scripts/misiones_dia*.gd`), incluyendo el lore restaurado de control mental.
* **Dos finales cinematográficos interactivos en Día 7** con ilustraciones SVG vectoriales propias:
  * `scenes/final_corporativo.tscn` (`assets/final_corporativo_iceberg.svg`)
  * `scenes/final_hacker.tscn` (`assets/final_hacker_p2p.svg`)
* **Créditos dinámicos** (`scenes/creditos.tscn`, `scripts/creditos.gd`) accesibles al finalizar la campaña (botón retirado del menú principal en `2d60542`).
* **Modo Incidentes:** 4 escenarios aislados (`hospital`, `empresa`, `electrica`, `aeroespacial`).
* **Sistema de Trofeos v2:** **14 trofeos** (**475 pts**) entre Historia e Incidentes.
* **Autenticación multiusuario y sync:** Cookies `HttpOnly` (`pq_session`), aislamiento en disco por cuenta (`user://progreso_u_<hash16>.cfg`, `user://trofeos_u_<hash16>.json`, `user://sync_queue_u_<hash16>.json`), `PUT /api/progress/sync` con `revision` optimista (`47d480f`), resolución de `_base_url` con `window.location.origin` en Web (`23eac7d`) y fix de cierre de sesión/Salir sin carrera con `fetch_me` (`257c1d5`).
* **Ciberarena:** Activa solo en `avance` mediante `CIBERARENA_ENABLED = true` (`false` en `main`/`produccion`).

## Documentación de Ingeniería e IA
* `docs/INGENIERIA_PROMPTS.md` — 5 casos reales documentados con objetivo, contexto, restricciones, salida esperada, validación e iteración final.
* `docs/USO_IA_Y_DECISIONES.md` — Integración de IA y decisiones tomadas/corregidas con criterio humano.
* `AGENT.md` y `ARQUITECTURA_V2.md` — Alineados con el estado actual (Godot 4.8.stable, 7 días, finales SVG, 14 trofeos, Vercel + Turso).

## Siguiente Paso
* Ejecutar una revisión final de la rama `avance`, validar las suites `verify_dia7.gd` y `verify_persistencia_barras.gd` y preparar la promoción controlada hacia `main` / `produccion` (manteniendo `CIBERARENA_ENABLED = false`).
