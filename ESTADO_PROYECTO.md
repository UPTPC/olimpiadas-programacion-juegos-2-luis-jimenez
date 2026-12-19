# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `produccion`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Corregido el botón **Salir** en Web (`scripts/menu_principal.gd`): evita `get_tree().quit()` (pantalla negra), revoca la sesión vía `ApiClient.logout()` (`POST /api/auth/logout` limpia `pq_session` y marca `revoked_at`), restaura `capa_transicion.modulate.a = 0.0` y regresa al formulario de **Iniciar sesión** listo.
* Conservado el comportamiento nativo (`get_tree().quit()`) en escritorio/APK (`not OS.has_feature("web")`).
* Verificado con `godot --headless --quit` y `verify_api_client.gd` en la rama `produccion` (`git commit` pendiente).

## Promoción a `superadmin` en Turso
```sh
turso db shell proyecto-quimera < db/migration_002_user_role.sql
turso db shell proyecto-quimera "UPDATE users SET role = 'superadmin', updated_at = CAST(strftime('%s', 'now') AS INTEGER) WHERE username = '<TU_USUARIO>';"
turso db shell proyecto-quimera "SELECT id, username, role FROM users WHERE username = '<TU_USUARIO>';"
```

## Siguiente Paso
* Revisar el diff en `produccion`, ejecutar la migración en Turso, promover tu cuenta a `superadmin` y confirmar `git commit` / `git push` cuando valides localmente.
