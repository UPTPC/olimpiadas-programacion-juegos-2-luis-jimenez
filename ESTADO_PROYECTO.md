# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Suavizada la viñeta perimetral del filtro CRT (`vignette_intensity = 0.12`, `vignette_smoothness = 0.28`) desde GDScript en `scripts/main_terminal.gd`, `scripts/menu_principal.gd` y `scripts/trofeos.gd`, manteniendo el pulido visual CRT Sector 7 (`StyleBoxFlat`, `line_separation`, jerarquía BBCode) sin tocar `scenes/*.tscn`.
* Conservados intactos los Días 1–4, inicio/prólogo, parpadeo/intervención tras 70%, validación manual del token, bloqueo del Modo Incidentes y licencia GNU GPL v3.0.

## Siguiente Paso
* Verificar en ejecución local la legibilidad de bordes/esquinas en menú, terminal y trofeos.
