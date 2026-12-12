# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Corregidos ternarios de `Array[String]` en `scripts/main_terminal.gd` (`_verificar_fin_dia2`, `grep`), agregadas pistas breves de Quimera por paso del Día 2 (`scripts/dia_2_datos.gd`) y transiciones suaves de cierre y cambio de jornada.
* Implementada cascada estricta paso a paso y reacciones del intruso ligadas a acciones reales en Día 2.

## Siguiente Paso
* Validar manualmente el flujo de Día 1 y Día 2 antes de construir los Días 3 y 4 con topes `clamp`.
