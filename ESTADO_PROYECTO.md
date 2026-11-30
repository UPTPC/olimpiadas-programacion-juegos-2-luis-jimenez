# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Enriquecidos los logs/archivos cotidianos del Día 1 en `scripts/datos_capacitacion_dia1.gd` (`c3c0b2f` previo) con PIDs, puertos, `OK`/`WARN`, Base64 real (`Q2FwYWNpdGFjaW9uIERpYSAx`) y ROT13 real (`Chregn qr vzcerfben 631 irevsvpnqn`).
* Agregados `rot13`, `decodificar` y `grep` en `scripts/main_terminal.gd`, más `ayuda` limpia para Día 1 y verificación en frío/caliente sin errores.

## Siguiente Paso
* Ampliar los casos de Día 2–3 e incidentes con `grep` y correlación de logs cruzados (`DatosEvidencia.validar_cruce()`).
