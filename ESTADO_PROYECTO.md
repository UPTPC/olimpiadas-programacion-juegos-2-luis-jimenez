# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Eliminado `class_name GestorProgreso` en `scripts/gestor_progreso.gd` para evitar conflicto con el singleton autoload (`efde432` previo).
* Añadida regla de verificación previa a commits `.gd` en `TOKEN_BUDGET.md` (`godot --headless --quit` o chequeo rápido).

## Siguiente Paso
* Crear el catálogo base de incidentes independientes (banco, hospital) y su flujo de selección/vidas.
