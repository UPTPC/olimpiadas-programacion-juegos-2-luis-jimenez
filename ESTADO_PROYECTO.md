# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Agregados comandos de depuración `test_dia <1|2|3>` y alias `test_dia1/2/3` en `scripts/main_terminal.gd` (`0016570` previo), protegidos por `modo_debug` y ocultos del `ayuda` del jugador.
* Cada salto reinicia barra e integridad y configura Día 1 (inducción sin barra) o Días 2–3 (ataque activo con `clamp`).

## Siguiente Paso
* Ampliar comandos Linux reales (`grep`, `correlacionar`) para investigación y cruce de logs en campaña e incidentes.
