# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `produccion`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Ajustado el menú de inicio (`scenes/menu_principal.tscn` / `scripts/menu_principal.gd`) como compuerta de acceso enfocada solo en **Iniciar sesión** (sin botones/pestañas de registro dentro del juego; el registro permanece en web/API).
* Rehidratación automática vía `GET /api/session/me` al abrir: `401` muestra el formulario de login, `429` informa espera, y `200` habilita **Entrar a Proyecto Quimera** para acceder a Historia, Incidentes (sin "vidas") y Ciberarena desacoplada.
* Mantenido `BotonConsolaAdmin` fuera del flujo principal y visible solo cuando `ApiClient.user_role == "superadmin"` (rama `produccion`, sin `git commit`).

## Promoción a `superadmin` en Turso
```sh
turso db shell proyecto-quimera < db/migration_002_user_role.sql
turso db shell proyecto-quimera "UPDATE users SET role = 'superadmin', updated_at = CAST(strftime('%s', 'now') AS INTEGER) WHERE username = '<TU_USUARIO>';"
turso db shell proyecto-quimera "SELECT id, username, role FROM users WHERE username = '<TU_USUARIO>';"
```

## Siguiente Paso
* Revisar el diff en `produccion`, ejecutar la migración en Turso, promover tu cuenta a `superadmin` y confirmar `git commit` / `git push` cuando valides localmente.
