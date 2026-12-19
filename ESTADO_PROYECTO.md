# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `produccion`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Implementado shell/menú jugable ligero en `public/index.html` (no existe export Web de Godot): tras `register` (`201`), `login` (`200`) o `/api/session/me` (`200`) entra de inmediato al menú del juego con **Modo Historia** (Días 1–4, terminal retro), **Modo Incidentes** (`hospital`, `empresa`, `electrica`, `aeroespacial`, sin "vidas") y **Ciberarena** (bloqueada/próximamente), conectado a `PUT /api/progress/sync` con `expected_revision` y banner de conflicto `409`.
* Mantenidos `/admin` y `[ DIAGNÓSTICO / API ]` ocultos para usuarios `user` y visibles solo cuando `role === "superadmin"`.
* Alineado `scripts/menu_principal.gd` para entrar directamente al menú del juego tras autenticación/rehidratación con `ApiClient.user_role` expuesto (rama `produccion`, sin `git commit`).

## Promoción a `superadmin` en Turso
```sh
turso db shell proyecto-quimera < db/migration_002_user_role.sql
turso db shell proyecto-quimera "UPDATE users SET role = 'superadmin', updated_at = CAST(strftime('%s', 'now') AS INTEGER) WHERE username = '<TU_USUARIO>';"
turso db shell proyecto-quimera "SELECT id, username, role FROM users WHERE username = '<TU_USUARIO>';"
```

## Siguiente Paso
* Revisar el diff en `produccion`, ejecutar la migración en Turso, promover tu cuenta a `superadmin` y confirmar `git commit` / `git push` cuando valides localmente.
