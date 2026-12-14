# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Asegurado el retorno automático del foco al `LineEdit` de comandos tras ejecutar órdenes (por `Enter` o botón) en `scripts/main_terminal.gd` y `scripts/incidente_hospital.gd`, respetando pausas, esperas explícitas y paneles modales (`panel_dia_completado`, `_panel_intro`, `_panel_exito`, `intervencion_70_activa`).
* Conservados intactos el aislamiento por día en Historia, el mini-SO del Incidente 1 (`SL-UCI-4829-OK`), el bloqueo de `incidente_02`/`incidente_03` y la licencia GNU GPL v3.0.

## Siguiente Paso
* Probar en ejecución local el flujo continuo de comandos en terminal y confirmar commit en `avance`.
