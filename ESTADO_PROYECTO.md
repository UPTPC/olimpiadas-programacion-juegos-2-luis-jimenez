# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Separada la progresión de comandos entre Día 1 (base limpia en `scripts/dia_1_datos.gd`, reservando `ssh`/`sudo`/`enum4linux`) y Día 2 (`scripts/dia_2_datos.gd` y `scripts/main_terminal.gd` en 3 fases graduales tras `SENALES_INTRUSION` a `0.60x`).
* Ajustado `whoami` en `scripts/comandos_avanzados.gd` para mostrar contexto simple de inducción en Día 1 y sesión completa de Sector 7 desde Día 2.
* Reorganizados `ayuda` y `manual_comandos` en `scripts/datos_evidencia.gd` diferenciando comandos base, contención e investigación y progresión avanzada desde Día 2.

## Siguiente Paso
* Implementar el contenido, datos y escalado de ritmo para el Día 3 manteniendo los topes con `clamp` sobre la máquina de estados.
