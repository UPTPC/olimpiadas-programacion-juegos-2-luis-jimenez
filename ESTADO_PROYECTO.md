# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Ajustado `_on_lista_archivos_item_activated()` en `scripts/main_terminal.gd` (`9564114` previo) para que el doble clic en Día 1 con instructor cargue siempre `leer <archivo>` primero sin saltar directo a `grep`.
* Mantenida la secuencia `leer <archivo>` -> `grep` -> `extraer`/`capturar` con detalle práctico útil y rotación limpia de pendientes.

## Siguiente Paso
* Ampliar los casos de Día 2–3 e incidentes con correlación de logs cruzados (`DatosEvidencia.validar_cruce()`).
