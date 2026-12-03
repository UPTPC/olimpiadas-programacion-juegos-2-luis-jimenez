# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Agregados comandos dev `test_fin_dia` y `test_menu_dia` (con parámetro opcional `[1|2|3]`) en `scripts/main_terminal.gd` (`55156fe` previo) para abrir directo el menú `PanelDiaCompletado`.
* Verificados en caliente los tres botones (`Repetir día`, `Guardar y salir al menú principal`, `Pasar al siguiente día`), `test_dia` y `test_maestro`.

## Siguiente Paso
* Ampliar los casos de Día 2–3 e incidentes con correlación de logs cruzados (`DatosEvidencia.validar_cruce()`).
