# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Eliminadas las réplicas espontáneas del intruso por temporizador en Día 2 y agregadas reacciones específicas por comando/acción (`scripts/dia_2_datos.gd` y `scripts/main_terminal.gd`).
* Refinados los logs y pistas del Día 2 a `0.60x` sin logs falsos pesados.

## Siguiente Paso
* Validar manualmente el flujo de Día 1 y Día 2 antes de construir los Días 3 y 4 con topes `clamp`.
