# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Agregadas pausas de lectura por tecla en cierre de turno y cambio de jornada, más el evento único de brecha crítica del 70% (`_verificar_brecha_70`) con pulso visual/sonoro y reacción del intruso en `scripts/main_terminal.gd`.
* Agregados micro-sucesos de telemetría, `[RASTRO S7] Contención X/4` y progresión de tono del intruso en Día 2.

## Siguiente Paso
* Validar manualmente el flujo de Día 1 y Día 2 antes de construir los Días 3 y 4 con topes `clamp`.
