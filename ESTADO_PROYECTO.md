# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `produccion`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Desactivado temporalmente Modo Incidentes (`MODO_INCIDENTES_HABILITADO = false` en `scripts/datos_incidentes.gd`): el menú principal muestra `MODO INCIDENTES (NO DISPONIBLE)` con aviso inline y `selector_incidentes.gd` bloquea carga/inicio.
* Re-exportado `public/index.pck`, actualizado `BUILD_PCK_VERSION` / `fileSizes` a `30535d75` (hash SHA-256 corto, mismo tamaño `7963728` bytes) en `public/index.html` y desplegado en `produccion`.

## Promoción a `superadmin` en Turso
```sh
turso db shell proyecto-quimera < db/migration_002_user_role.sql
turso db shell proyecto-quimera "UPDATE users SET role = 'superadmin', updated_at = CAST(strftime('%s', 'now') AS INTEGER) WHERE username = '<TU_USUARIO>';"
turso db shell proyecto-quimera "SELECT id, username, role FROM users WHERE username = '<TU_USUARIO>';"
```

## Siguiente Paso
* Validar en Chrome Android (vertical y horizontal) el foco en login y terminal tras el despliegue en `produccion`.
