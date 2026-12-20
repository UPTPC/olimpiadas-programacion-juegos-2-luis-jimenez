# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Creado catálogo local `data/liga_oleadas.json` con 2 oleadas de **Liga Sector 7** (`MED-OS` activa y `SCADA-RED` cerrada), cada una con ventana horaria, 3 checks encadenados, `puntos_base`, `bono_tiempo_max` y `penalizacion_reintento`.
* Creado `scripts/liga_telemetria.gd` con calculador puro/determinista (`clamp`), comparador de desempate total y persistencia local aislada en `user://liga_sector7_local.json` (separada de `incident_progress`, marcada como simulación no competitiva).
* Conectada **Liga Sector 7** en `scenes/ciberarena.tscn` / `scripts/ciberarena.gd` (oleada activa, checks, puntaje simulado y estado `activa`/`cerrada`), manteniendo **Brecha Directa** `[ EN DESARROLLO ]`; **`git commit` pendiente**.

## Siguiente Paso
* Revisar visualmente Ciberarena en Godot/Web y confirmar `git commit` en `avance` antes de diseñar reglas de **Liga Sector 7** o **Brecha Directa**.
