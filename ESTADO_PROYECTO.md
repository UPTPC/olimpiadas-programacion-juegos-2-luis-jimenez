# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Agregada variedad de retos en Día 2 (`d43f8fb`: `correlacionar`/`cruzar` con `DatosEvidencia.validar_cruce()`, sellado Base64, red/puertos y EXIF) con ritmo suave `0.60x` y apertura de `PanelDiaCompletado(2)`.
* Extraído `_reportar_comando_no_reconocido()` en `scripts/main_terminal.gd` eliminando 4 bloques duplicados; licencias GPL v3.0 y `ATRIBUCIONES_AUDIO.md` actualizadas.

## Siguiente Paso
* Configurar la progresión y escalado de ritmo para los Días 3 y 4 manteniendo los topes con `clamp`.
