# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Separados datos del Día 1 y Día 2 en `scripts/dia_1_datos.gd` y `scripts/dia_2_datos.gd` manteniendo `DatosCapacitacionDia1` sin duplicar tablas.
* Implementada máquina de estados `EstadoJornada` (`INICIO_LECTURA`, `OPERACION_ACTIVA`, `INTERVENCION_CRITICA`, `JORNADA_COMPLETADA`) en `scripts/main_terminal.gd`.
* En Día 2, `INICIO_LECTURA` pausa el temporizador/avance del hacker en `0.0` hasta ejecutar `cerrar` u `operar`, pasando a `OPERACION_ACTIVA` (`0.60x`).

## Siguiente Paso
* Configurar la progresión y escalado de ritmo para los Días 3 y 4 manteniendo los topes con `clamp` sobre la nueva máquina de estados.
