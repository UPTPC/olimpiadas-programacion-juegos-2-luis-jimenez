# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Habilitado el clic autocompletable (`[url=base64 -d ...]`, `[url=sellar ...]`) en `d3_pivote_ip.log`, `d3_enlace_interno.log` (`scripts/datos_evidencia.gd`) y en la cascada SSH/ROT13 del Día 3 (`scripts/main_terminal.gd`), manteniendo deshabilitado el autocompletado en Modo Auditor.
* Conservados aislamiento del Día 2 (`scripts/dia_2_datos.gd` intacto), bifurcación `bloquear`/`cortar`, ritmo `0.75x`, flujo sin reducción tras aciertos y transición diferenciada en Días 3 y 4.

## Siguiente Paso
* Validar en Godot la ejecución por clic y teclado de `base64 -d` -> `rot13` -> `sellar` en `d3_pivote_ip.log` y continuar con el Día 4.
