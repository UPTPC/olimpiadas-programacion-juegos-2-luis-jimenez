# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Corregido el disparo de `grep` en el Día 3 (`dia3_grep_resuelto` en `scripts/main_terminal.gd` y `d3_auditoria_turnos.log` en `scripts/datos_evidencia.gd`): filtrar `03:17` / `9c41a8e07f12b305` ahora desbloquea `d3_telemetria_s7b.log` si aún no estaba activo y avanza el flujo hacia `sudo logs` o `correlacionar` con enlaces clicables sin repetir salida estancada.
* Conservados aislamiento del Día 2 (`scripts/dia_2_datos.gd` intacto), `lista_archivos` sin ítems `[ACCIÓN]`, pistas de Quimera rumbo al Día 4, flujo sin reducción tras aciertos y transición diferenciada en Días 3 y 4.

## Siguiente Paso
* Validar en Godot la secuencia `grep -n 03:17 d3_auditoria_turnos.log` -> `sudo logs` -> `correlacionar` -> `exiftool` en ambos órdenes posibles.
