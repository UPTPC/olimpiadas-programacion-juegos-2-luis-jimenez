# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Ajustado `_on_lista_archivos_item_activated()` en `scripts/main_terminal.gd` (`1f559b0` previo) para que el doble clic en Día 1 con instructor autocompleten `leer <archivo>` en la barra y enfoque el input sin consumir el archivo.
* Solo al ejecutar la extracción se muestra el dato extraído, se retira el archivo y rota el siguiente; modo sin asistencia mantiene entrada manual.

## Siguiente Paso
* Ampliar los casos de Día 2–3 e incidentes con correlación de logs cruzados (`DatosEvidencia.validar_cruce()`).
