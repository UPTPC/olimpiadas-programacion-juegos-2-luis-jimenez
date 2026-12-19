# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `produccion`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Ajustada la responsividad y orientación horizontal en `public/index.html` (wrapper `#game-viewport` del cargador real de Godot 4.7.2) y `public/admin.html`: `100dvh`, `max-width: 100vw`, `overflow-x: clip`, `safe-area-inset-*`, `clamp()` y aviso discreto no bloqueante en móvil vertical (`(orientation: portrait) and (max-width: 900px)`) que se oculta con teclado virtual (`max-height: 500px`).
* Configurado `project.godot` con `viewport_width=1152`, `viewport_height=648`, `window/stretch/mode="canvas_items"`, `window/stretch/aspect="expand"` y `window/handheld/orientation=4` (`sensor_landscape`), sin alterar `ApiClient.gd`, `/api/*` ni `export_presets.cfg`.
* Verificados JS inline, `tsc --noEmit` y `godot --headless --quit` en la rama `produccion` (`git commit` pendiente).

## Promoción a `superadmin` en Turso
```sh
turso db shell proyecto-quimera < db/migration_002_user_role.sql
turso db shell proyecto-quimera "UPDATE users SET role = 'superadmin', updated_at = CAST(strftime('%s', 'now') AS INTEGER) WHERE username = '<TU_USUARIO>';"
turso db shell proyecto-quimera "SELECT id, username, role FROM users WHERE username = '<TU_USUARIO>';"
```

## Siguiente Paso
* Revisar el diff en `produccion`, ejecutar la migración en Turso, promover tu cuenta a `superadmin` y confirmar `git commit` / `git push` cuando valides localmente.
