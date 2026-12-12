# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Implementada cascada estricta paso a paso en Día 2 (`scripts/dia_2_datos.gd` y `scripts/main_terminal.gd`): cada log solo muestra el primer paso y revela el siguiente tras ejecutar el comando previo.
* Eliminadas las réplicas espontáneas del intruso por temporizador en Día 2 y agregadas reacciones específicas por comando/acción.

## Siguiente Paso
* Validar manualmente el flujo de Día 1 y Día 2 antes de construir los Días 3 y 4 con topes `clamp`.
