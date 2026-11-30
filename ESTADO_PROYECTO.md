# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Creados `scenes/selector_incidentes.tscn` y `scripts/selector_incidentes.gd` con listado de `DatosIncidentes`, estado desbloqueado/completado, vidas e inicio vía `GestorProgreso.iniciar_incidente()` (`4305bfa` previo).
* Conectado botón `"MODO INCIDENTES"` en `scripts/menu_principal.gd` hacia `res://scenes/selector_incidentes.tscn`.

## Siguiente Paso
* Conectar `main_terminal.gd` con el modo incidente (`modo_incidente`, vidas/descuento y `completar_incidente()`).
