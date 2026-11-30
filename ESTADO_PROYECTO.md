# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Alineados comandos Linux en `scripts/main_terminal.gd` y `scripts/datos_capacitacion_dia1.gd` (`14ec588` previo): `ls -l`, `cat`/`leer` con rutas, `grep -n/-c/-v`, `base64 -d`, `rot13`, `pwd`, `whoami`, `clear`, `help`/`man`.
* Errores realistas en Día 1 sin penalización de integridad, manteniendo intactos el flujo de capacitación, separación instructor/manual y `test_dia`/`test_maestro`.

## Siguiente Paso
* Ampliar los casos de Día 2–3 e incidentes con correlación de logs cruzados (`DatosEvidencia.validar_cruce()`).
