# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `produccion`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Restaurada sección de registro en el login (`scenes/menu_principal.tscn` / `scripts/menu_principal.gd`) con pestañas `[ INICIAR SESIÓN ]` / `[ REGISTRARSE ]`, confirmación de contraseña, validación local, conexión a `ApiClient.register()` (`POST /api/auth/register`) y manejo de errores `409`/registro en `_on_api_error`.
* Re-exportado `public/index.pck`, actualizado `BUILD_PCK_VERSION` / `fileSizes` en `public/index.html` (cache-busting inmutable) y desplegado en `produccion`.

## Promoción a `superadmin` en Turso
```sh
turso db shell proyecto-quimera < db/migration_002_user_role.sql
turso db shell proyecto-quimera "UPDATE users SET role = 'superadmin', updated_at = CAST(strftime('%s', 'now') AS INTEGER) WHERE username = '<TU_USUARIO>';"
turso db shell proyecto-quimera "SELECT id, username, role FROM users WHERE username = '<TU_USUARIO>';"
```

## Siguiente Paso
* Validar en Chrome Android (vertical y horizontal) el foco en login y terminal tras el despliegue en `produccion`.
