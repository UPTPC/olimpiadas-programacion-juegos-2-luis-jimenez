# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Creados `scripts/consola_animada.gd` (`ConsolaAnimada`) y `scripts/comandos_avanzados.gd` (`ComandosAvanzados`) con salida escalonada por `Tween`, barras de progreso y cancelación segura.
* Implementados `nmap`, `ssh` (con prompt dinámico y `exit`/`logout`), `sudo` (Directiva Sector 7 y `sudo -l`), `whoami` enriquecido, `enum4linux` y `ping`/`traza` animados en `scripts/main_terminal.gd`.
* Actualizados `ayuda` y `manual_comandos` en `scripts/datos_evidencia.gd` retirando `[Próximamente en v1.1]` y preservando `correo_rrhh` y la persistencia de Día 2.

## Siguiente Paso
* Implementar el contenido, datos y escalado de ritmo para el Día 3 manteniendo los topes con `clamp` sobre la máquina de estados.
