# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Implementada bifurcación funcional en Día 3 (`DatosEvidencia.Dia3` en `scripts/datos_evidencia.gd` y `_registrar_bifurcacion_red_dia3` en `scripts/main_terminal.gd`): `cortar <puerto_real>` desbloquea `d3_enlace_interno.log` y `bloquear <ip_real>` desbloquea `d3_pivote_ip.log` (espejo local + pista intermedia de Quimera), permitiendo avanzar la cadena limpiamente por cualquiera de las dos vías.
* Conservados aislamiento del Día 2 (`scripts/dia_2_datos.gd` intacto), ritmo `0.75x`, flujo sin reducción tras aciertos, alerta escalonada y transición diferenciada en Días 3 y 4.

## Siguiente Paso
* Validar en pruebas locales ambas ramas (`bloquear` y `cortar`) del Día 3 y continuar con el Día 4.
