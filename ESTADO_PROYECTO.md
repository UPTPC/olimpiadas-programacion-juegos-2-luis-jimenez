# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `produccion`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Añadido rol `user` / `superadmin` en `db/schema.sql` y migración `db/migration_002_user_role.sql` (`register` rechaza `role` y fuerza `'user'`; `login` y `GET /api/session/me` exponen `user.role` sin hashes).
* Creados `api/_lib/admin.ts`, `api/admin/overview.ts`, `api/admin/sessions.ts`, `api/admin/sessions/revoke.ts`, `public/admin.html` y cabeceras `no-store` / `noindex` en `vercel.json` para `/admin` y `/api/admin/*`.
* Integrado menú de inicio (`scenes/menu_principal.tscn` / `scripts/menu_principal.gd`) con `scripts/ApiClient.gd` (`user_role`, pestañas Iniciar sesión / Registrarse, validación local, anti-doble-envío y acceso `CONSOLA ADMIN` exclusivo para `superadmin`).

## Promoción a `superadmin` en Turso
```sh
turso db shell proyecto-quimera < db/migration_002_user_role.sql
turso db shell proyecto-quimera "UPDATE users SET role = 'superadmin', updated_at = CAST(strftime('%s', 'now') AS INTEGER) WHERE username = '<TU_USUARIO>';"
turso db shell proyecto-quimera "SELECT id, username, role FROM users WHERE username = '<TU_USUARIO>';"
```

## Siguiente Paso
* Revisar el diff en `produccion`, ejecutar la migración en Turso, promover tu cuenta a `superadmin` y confirmar `git commit` / `git push` cuando valides localmente.
