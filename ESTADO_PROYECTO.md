# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Añadido panel inicial de RR. HH. (`PanelAvisoRRHH`) con botón `Cerrar` al entrar al Día 2 en `scripts/main_terminal.gd` (`b423e7b` previo), pausando el contador y el hacker hasta cerrarlo.
* Al pulsar `Cerrar`, el Día 2 arranca con velocidad suave (`0.35`, `0.8x`) acotada con `clamp` y conserva `PanelDiaCompletado` oscuro.

## Siguiente Paso
* Configurar la progresión completa de los Días 2, 3 y 4 y ampliar la correlación de logs cruzados (`DatosEvidencia.validar_cruce()`).
