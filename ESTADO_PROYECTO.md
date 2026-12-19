# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `produccion`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Rediseñada la portada `public/index.html` con el arte ASCII exacto de Proyecto Quimera (`ARTE_LOGO_ASCII` de `scripts/menu_principal.gd`) y vista principal enfocada en **Iniciar sesión** (+ enlace secundario **Registrarse**), sin exponer pruebas de API ni endpoints a usuarios `user` o sin sesión.
* Movidos `PRUEBA DE SINCRONIZACIÓN` y `ENDPOINTS ACTIVOS DEL NODO` en `public/index.html` a la pestaña interna `#superadmin-tools` (oculta por defecto y accesible solo si `GET /api/session/me` confirma `role === "superadmin"`, enlazada a `/admin`).
* Mantenida la compuerta de `scenes/menu_principal.tscn` / `scripts/menu_principal.gd` con `ApiClient.user_role` y botón `[ DIAGNÓSTICO / ADMIN ]` exclusivo para `superadmin` (rama `produccion`, sin `git commit`).

## Promoción a `superadmin` en Turso
```sh
turso db shell proyecto-quimera < db/migration_002_user_role.sql
turso db shell proyecto-quimera "UPDATE users SET role = 'superadmin', updated_at = CAST(strftime('%s', 'now') AS INTEGER) WHERE username = '<TU_USUARIO>';"
turso db shell proyecto-quimera "SELECT id, username, role FROM users WHERE username = '<TU_USUARIO>';"
```

## Siguiente Paso
* Revisar el diff en `produccion`, ejecutar la migración en Turso, promover tu cuenta a `superadmin` y confirmar `git commit` / `git push` cuando valides localmente.
