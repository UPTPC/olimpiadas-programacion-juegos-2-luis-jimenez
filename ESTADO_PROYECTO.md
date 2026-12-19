# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `produccion`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Eliminado `CUENTA: SIN SESIÓN ACTIVA` de `scenes/menu_principal.tscn` / `scripts/menu_principal.gd`: `BarraCuenta` ahora inicia oculta (`visible = false`) y solo aparece tras autenticar (usuario + `[ DIAGNÓSTICO / ADMIN ]` si `superadmin` + `[ CERRAR SESIÓN ]`).
* Añadido auto-ajuste dinámico (`_ajustar_layout_responsivo()` en `size_changed`) y contenedores full-rect flexibles en `menu_principal.{tscn,gd}` para adaptar `LogoASCII`, márgenes, separación y ancho de `MarcoPuerta` en escritorio y móvil horizontal sin recortes.
* Re-exportado el Web build conservando el wrapper responsivo `public/index.html` (`100dvh`, `safe-area-inset-*`, aviso no bloqueante vertical) sin tocar `export_presets.cfg`, `/api/*` ni `ApiClient.gd` (rama `produccion`).

## Promoción a `superadmin` en Turso
```sh
turso db shell proyecto-quimera < db/migration_002_user_role.sql
turso db shell proyecto-quimera "UPDATE users SET role = 'superadmin', updated_at = CAST(strftime('%s', 'now') AS INTEGER) WHERE username = '<TU_USUARIO>';"
turso db shell proyecto-quimera "SELECT id, username, role FROM users WHERE username = '<TU_USUARIO>';"
```

## Siguiente Paso
* Revisar el diff en `produccion`, ejecutar la migración en Turso, promover tu cuenta a `superadmin` y confirmar `git commit` / `git push` cuando valides localmente.
