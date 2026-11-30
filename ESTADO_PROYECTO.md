# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Conectado `main_terminal.gd` con `modo_incidente` (`3b1076d` previo): carga `velocidad_base` y `vidas` al iniciar sin afectar campaña ni v1.0/v1.1.
* Descuento de vidas y reintento ante `disparar_game_over()`, más llamada a `GestorProgreso.completar_incidente()` al resolver el caso.

## Siguiente Paso
* Ampliar los comandos Linux de investigación y cruce de logs (`grep`, `correlacionar` o similares) para los incidentes v2.0.
