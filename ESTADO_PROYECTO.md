# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `produccion`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* En `main_terminal.tscn`/`main_terminal.gd`, `PrologoOverlay` queda `PRESET_FULL_RECT`, `FOCUS_NONE` y `MOUSE_FILTER_STOP`; avance táctil/clic deduplicado por frame (`InputEventScreenTouch` vs `MOUSE_BUTTON_LEFT`) en prólogo, fin de día, transición de jornada y créditos, ignorando la franja inferior de gestos.
* Eliminado `grab_focus()` automático al entrar al login (`menu_principal.gd`) y al iniciar o cambiar de día en terminal (`main_terminal.gd`); restaurar foco tras pausa solo en escritorio no táctil.
* En `public/index.html`, aplicado `touch-action: manipulation` en controles táctiles sin afectar el scroll del historial en Godot; re-exportado `public/index.pck`.

## Promoción a `superadmin` en Turso
```sh
turso db shell proyecto-quimera < db/migration_002_user_role.sql
turso db shell proyecto-quimera "UPDATE users SET role = 'superadmin', updated_at = CAST(strftime('%s', 'now') AS INTEGER) WHERE username = '<TU_USUARIO>';"
turso db shell proyecto-quimera "SELECT id, username, role FROM users WHERE username = '<TU_USUARIO>';"
```

## Siguiente Paso
* Validar en Chrome Android (vertical y horizontal) el foco en login y terminal tras el despliegue en `produccion`.
