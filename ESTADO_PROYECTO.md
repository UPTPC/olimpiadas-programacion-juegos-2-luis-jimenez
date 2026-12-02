# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Eliminados duplicados `[RETO]` en `scripts/main_terminal.gd` (`4568a14` previo): cada archivo del Día 1 es 1 ítem unificado con doble clic directo en modo instructor y comando manual en modo sin asistencia.
* Añadido `obtener_detalle_extraccion()` en `scripts/datos_capacitacion_dia1.gd` para imprimir explícitamente el dato, PID, puerto o texto decodificado extraído al completar cada reto.

## Siguiente Paso
* Ampliar los casos de Día 2–3 e incidentes con correlación de logs cruzados (`DatosEvidencia.validar_cruce()`).
