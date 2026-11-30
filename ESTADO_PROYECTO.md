# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Creado `scripts/datos_incidentes.gd` con catálogo base (`banco_01`, `hospital_01`, `logistica_01`) y orden de desbloqueo (`a88c659` previo).
* Conectado `DatosIncidentes` en `scripts/gestor_progreso.gd` con `iniciar_incidente()`, `completar_incidente()`, vidas y guardado en `user://progreso_quimera_v2.cfg`.

## Siguiente Paso
* Conectar la UI de selección de incidentes y el menú principal con `GestorProgreso` y `DatosIncidentes`.
