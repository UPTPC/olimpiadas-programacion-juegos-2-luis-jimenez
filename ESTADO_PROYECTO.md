# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Diferenciada la pantalla de transición de inicio de jornada en `scripts/main_terminal.gd` (`_obtener_banner_transicion_dia`) para Día 3 (señal interferida en `s7-node.internal`) y Día 4 (`[ROOT-OVERRIDE]` crítico), manteniendo intactos los Días 1–2 y la espera por tecla/clic.
* Conservados aislamiento estricto de Día 2 (`scripts/dia_2_datos.gd` intacto), ritmo `0.75x` en Día 3 (`DatosEvidencia.Dia3`), pistas intermedias de Quimera, persistencia y brecha del 70%.

## Siguiente Paso
* Ejecutar pruebas headless/manuales de transiciones y flujo de Día 1, Día 2 y Día 3 antes de confirmar commit.
