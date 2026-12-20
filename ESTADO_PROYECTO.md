# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Creado `scripts/shell_linux.gd` (`class_name ShellLinux`) con VFS, navegación (`pwd`, `cd`, `ls -l/-a/-la/-lh`, `find`, `tree`), archivos (`cat`, `head`, `tail`, `echo`, `touch`, `mkdir`, `rm`, `cp`, `mv`), texto/forense (`grep -i/-r/-n/-v/-c`, `wc`, `sort`, `uniq`, `strings`, `base64 -d`, `tr`, `md5sum`, `sha256sum`, `exiftool`, `file`, `cut`, `stat`), sistema/red (`whoami`, `id`, `hostname`, `uname`, `date`, `ps`, `kill`, `ip`/`ifconfig`, `ping`, `traceroute`, `nmap`, `netstat`/`ss`, `ufw`/`iptables`, `crontab -l`, `env`, `sudo`, `chmod`, `chown`, `history`, `clear`), tuberías (`|`) y redirecciones (`>`, `>>`).
* Integrado en `scripts/main_terminal.gd` y eliminados los alias no-Linux (`leer`, `cortar`, `archivos`, `dir`, `limpiar`, `ayuda`, `analizar`, `metadatos`, `leer_exif`, `traza`, `decodificar`) sin modificar `.tscn`, layout UI ni Ciberarena.
* Verificado con `godot --headless --quit` y suite headless de tuberías/redirecciones/VFS en `avance`; **`git commit` pendiente**.

## Siguiente Paso
* Revisar visualmente Ciberarena en Godot/Web y confirmar `git commit` en `avance` antes de diseñar reglas de **Liga Sector 7** o **Brecha Directa**.
