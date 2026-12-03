# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Agregado menú `PanelDiaCompletado` por código en `scripts/main_terminal.gd` (`d4a48bc` previo) al completar el día con 3 botones: `Repetir día`, `Guardar y salir al menú principal` y `Pasar al siguiente día`.
* Validados en caliente los tres botones, reinicio limpio del Día 1, avance al Día 2 con barra de intrusión activa y guardado.

## Siguiente Paso
* Ampliar los casos de Día 2–3 e incidentes con correlación de logs cruzados (`DatosEvidencia.validar_cruce()`).
