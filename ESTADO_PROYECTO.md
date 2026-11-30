# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Registrado autoload `GestorProgreso="*res://scripts/gestor_progreso.gd"` en `project.godot` sin alterar autoloads existentes (`f004301` previo).
* Extendido `scripts/datos_evidencia.gd` con metadatos opcionales (`origen_ruta`, `timestamp`, `usuario_actor`, `hash_firma`, `fuente_log`, `relevancia`) y `validar_cruce()`, manteniendo retrocompatibilidad v1.0/v1.1.

## Siguiente Paso
* Implementar el catálogo base de incidentes independientes o conectar `GestorProgreso` con la barra de intrusión y los 3 días en la terminal.
