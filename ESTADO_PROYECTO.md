# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Ampliado el estado tras brecha del 70% en `scripts/main_terminal.gd` con parpadeo visual periódico (`_reproducir_pulso_sutil_70`) e intervenciones puntuales de consola (`_disparar_intervencion_consola_70`) con restauración automática de control.
* Agregadas pausas de lectura por tecla en cierre de turno y cambio de jornada.

## Siguiente Paso
* Validar manualmente el flujo de Día 1 y Día 2 antes de construir los Días 3 y 4 con topes `clamp`.
