# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Agregado `modo_instructor` persistible en `scripts/gestor_progreso.gd` (`d8f197b` previo) para separar etapa con asistencia/autocompletado de modalidad manual.
* Reestructurado el arranque y prólogo del Día 1 en `scripts/main_terminal.gd` en modo capacitación sin alertas de intrusión, reservando el ataque y barra `clamp` para Días 2–3.

## Siguiente Paso
* Ampliar comandos Linux (`grep`, `correlacionar`) para investigación y cruce de logs en campaña e incidentes.
