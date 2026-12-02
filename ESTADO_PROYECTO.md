# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Conservada la capitalización exacta de argumentos Base64/ROT13 en `_on_vista_terminal_meta_clicked()` de `scripts/main_terminal.gd` (`f6dff1d` previo).
* Añadida validación estricta de caracteres Base64 y bytes UTF-8 (`_es_utf8_valido()`) en `scripts/datos_capacitacion_dia1.gd` evitando `Unicode parsing error`.

## Siguiente Paso
* Ampliar los casos de Día 2–3 e incidentes con correlación de logs cruzados (`DatosEvidencia.validar_cruce()`).
