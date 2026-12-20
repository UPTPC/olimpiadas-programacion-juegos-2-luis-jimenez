# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Creado `scripts/autocompletado_terminal.gd` (`class_name AutocompletadoTerminal`, `RefCounted` puro): completa comandos (`ShellLinux.listar_comandos_linux()` + campaña) y rutas VFS (relativas, `~/`, `/`, `../`), filtra solo directorios en `cd`/`rmdir`, oculta dotfiles salvo prefijo `.`, calcula LCP, lista sugerencias en doble `Tab` y opera tras `|`, `;`, `&&`, `>` y `>>`.
* Integrado `KEY_TAB` (`gui_input` + respaldo `_input` para Web/HTML5 con deduplicación por frame) e historial `KEY_UP` / `KEY_DOWN` (sin duplicados consecutivos y preservando borrador) en `scripts/main_terminal.gd`, sin tocar `.tscn`, incidentes ni Ciberarena.
* Verificado con `godot --headless --quit` y suite headless `AutocompletadoTerminal` + `ShellLinux` en `avance`; **`git commit` pendiente**.

## Siguiente Paso
* Revisar visualmente Ciberarena en Godot/Web y confirmar `git commit` en `avance` antes de diseñar reglas de **Liga Sector 7** o **Brecha Directa**.
