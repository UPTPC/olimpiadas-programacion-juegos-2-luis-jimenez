# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `produccion`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Añadida caché no sensible de UX (`user://session_cache.json`: `username`, `role`, `cached_at`, TTL 24h, sin tokens/claves) solo en nativo/APK dentro de `scripts/ApiClient.gd`; en Web confía en `pq_session` `HttpOnly` y valida siempre con `GET /api/session/me` (limpia caché ante `401`/`403` o `logout`).
* Agregado botón **`[ CERRAR SESIÓN ]`** en `scenes/opciones.tscn` / `scripts/opciones.gd` con estado de carga, limpieza total y retorno limpio al login (sin pantalla negra en Web).
* Verificado con `godot --headless --quit` y `verify_api_client.gd`, re-exportado Web y desplegado en `produccion`.

## Promoción a `superadmin` en Turso
```sh
turso db shell proyecto-quimera < db/migration_002_user_role.sql
turso db shell proyecto-quimera "UPDATE users SET role = 'superadmin', updated_at = CAST(strftime('%s', 'now') AS INTEGER) WHERE username = '<TU_USUARIO>';"
turso db shell proyecto-quimera "SELECT id, username, role FROM users WHERE username = '<TU_USUARIO>';"
```

## Siguiente Paso
* Revisar el diff en `produccion`, ejecutar la migración en Turso, promover tu cuenta a `superadmin` y confirmar `git commit` / `git push` cuando valides localmente.
