# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Añadidos retos CTF interactivos (`RETOS_DIA1`, `validar_respuesta_reto()`) en `scripts/datos_capacitacion_dia1.gd` (`2ac74de` previo).
* Implementados `extraer`/`resolver` (y `verificar`/`marcar` en Día 1) en `scripts/main_terminal.gd` para exigir la extracción del dato, borrar el archivo completado de la lista activa y rotar al siguiente pendiente.

## Siguiente Paso
* Ampliar los casos de Día 2–3 e incidentes con correlación de logs cruzados (`DatosEvidencia.validar_cruce()`).
