# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Reforzado el parpadeo de señales previas de intrusión en Día 2 (`scripts/main_terminal.gd`) con destellos marcados en `margen_principal`, `vista_terminal` y `%CapaTransicion` sincronizados con `AudioError`, manteniendo el temporizador en `0.0` hasta `OPERACION_ACTIVA` (`0.60x`).
* Corregida `Nueva Partida` en `scripts/menu_principal.gd` y `scripts/main_terminal.gd` para reiniciar explícitamente a Día 1, amenaza `0` y estado/archivos limpios, preservando la continuidad con `dia_actual` para reanudar sesión.
* Protegido el avance al Día 3 (`DIA_MAXIMO_IMPLEMENTADO = 2`) en el menú de fin de día y comandos `test_dia`/`test_fin_dia`, bloqueando y avisando limpiamente mientras Día 3 está en desarrollo.

## Siguiente Paso
* Implementar el contenido, datos y escalado de ritmo para el Día 3 manteniendo los topes con `clamp` sobre la máquina de estados.
