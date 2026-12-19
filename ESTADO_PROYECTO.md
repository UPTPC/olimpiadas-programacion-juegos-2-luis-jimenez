# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `produccion`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Optimizado el rendimiento WebGL2 de Godot 4.7.2: cambiado `screen_texture` en `assets/shaders/effect_crt.gdshader` de `filter_linear_mipmap` a `filter_linear` (evita regenerar mipmaps cada frame) y condicionadas aberración cromática/parpadeo/ruido.
* Desactivados en `Web` (`menu_principal.gd` y `main_terminal.gd`) los efectos por píxel `chromatic_aberration`, `flicker_intensity` y `noise_intensity`, y limitado `actualizar_etiqueta_estado()` en `_process()` a `0.12s` (~8 Hz) manteniendo intacta toda la lógica.
* Confirmados `gl_compatibility` (escritorio/móvil) en `project.godot` y `variant/thread_support=false` en `export_presets.cfg` (solo lectura; rama `produccion`, sin `git commit`).

## Promoción a `superadmin` en Turso
```sh
turso db shell proyecto-quimera < db/migration_002_user_role.sql
turso db shell proyecto-quimera "UPDATE users SET role = 'superadmin', updated_at = CAST(strftime('%s', 'now') AS INTEGER) WHERE username = '<TU_USUARIO>';"
turso db shell proyecto-quimera "SELECT id, username, role FROM users WHERE username = '<TU_USUARIO>';"
```

## Siguiente Paso
* Revisar el diff en `produccion`, ejecutar la migración en Turso, promover tu cuenta a `superadmin` y confirmar `git commit` / `git push` cuando valides localmente.
