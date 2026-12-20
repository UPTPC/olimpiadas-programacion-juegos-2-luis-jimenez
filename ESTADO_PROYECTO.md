# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `produccion`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Envoltura de formulario de acceso (`scenes/menu_principal.tscn` / `scripts/menu_principal.gd`) en `ScrollPrincipal` con `EspaciadorTeclado` reactivo (`DisplayServer.virtual_keyboard_get_height()`), auto-scroll al campo enfocado y modo compacto en horizontal con teclado abierto.
* Envoltura del historial de terminal (`scenes/main_terminal.tscn` / `scripts/main_terminal.gd`) en `ScrollHistorial` manteniendo el prompt anclado sobre el teclado, margen inferior reactivo, auto-scroll al final y ocultado temporal de paneles laterales cuando falta espacio.
* Sincronizado `public/index.html` con `window.visualViewport` (`--vvh` / `--vv-top`), `interactive-widget=resizes-content`, `scrollIntoView({ block: 'nearest' })` y modo compacto horizontal (`kb-open`/`kb-landscape`).

## Promoción a `superadmin` en Turso
```sh
turso db shell proyecto-quimera < db/migration_002_user_role.sql
turso db shell proyecto-quimera "UPDATE users SET role = 'superadmin', updated_at = CAST(strftime('%s', 'now') AS INTEGER) WHERE username = '<TU_USUARIO>';"
turso db shell proyecto-quimera "SELECT id, username, role FROM users WHERE username = '<TU_USUARIO>';"
```

## Siguiente Paso
* Validar en Chrome Android (vertical y horizontal) el foco en login y terminal tras el despliegue en `produccion`.
