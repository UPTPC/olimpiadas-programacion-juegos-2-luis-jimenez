# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Corregida la rotación de Día 1 en `scripts/main_terminal.gd` y `scripts/datos_capacitacion_dia1.gd` (`58c4207` previo): ningún archivo se resuelve solo con `cat`/`leer`, sino mediante su comando real (`grep`, `base64`/`rot13`, `exiftool`).
* Añadidas guías `[TAREA]` por archivo y resolución completa en `grep` para rotar los 6 ejercicios manteniendo ventana activa de 3 hasta agotar pendientes.

## Siguiente Paso
* Ampliar los casos de Día 2–3 e incidentes con correlación de logs cruzados (`DatosEvidencia.validar_cruce()`).
