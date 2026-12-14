# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Agregados micro-sucesos de telemetría Sector 7, rastro visible `[RASTRO S7] Contención X/4` y progresión de tono del intruso por paso en Día 2 (`scripts/dia_2_datos.gd` y `scripts/main_terminal.gd`).
* Corregidos ternarios de `Array[String]`, agregadas pistas breves de Quimera y transiciones suaves entre jornadas.

## Siguiente Paso
* Validar manualmente el flujo de Día 1 y Día 2 antes de construir los Días 3 y 4 con topes `clamp`.
