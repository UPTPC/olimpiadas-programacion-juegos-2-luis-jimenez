# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `produccion`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* En `vercel.json` y `public/index.html`, configurada caché inmutable (`max-age=31536000, immutable`) para assets Godot versionados con `?v=`, revalidación para `/` e `/index.html` y caché segura para unversioned sin afectar `/api/*` ni `/admin` (`no-store`). `index.pck` y `index.js` cargan con `?v=` vía `engine.init` + `engine.preloadFile(..., 'index.pck')`.
* Migrados `hashPassword`, `verifyPassword` y `verifyDummyPassword` (`api/_lib/security.ts`, `api/auth/login.ts`, `api/auth/register.ts`, `api/_lib/node-shims.d.ts`) a `crypto.scrypt` asíncrono con caché lazy del hash dummy y `timingSafeEqual`.
* Ajustado rate limit de `api/session/me.ts` para redes NAT compartidas: bucket por sesión (`60/5min`, bloqueo `60s`) más techo por IP (`600/5min`, bloqueo `60s`). Simulado en local (register/login concurrente, NAT 150 req, aislamiento 429) y desplegado en `produccion`.

## Promoción a `superadmin` en Turso
```sh
turso db shell proyecto-quimera < db/migration_002_user_role.sql
turso db shell proyecto-quimera "UPDATE users SET role = 'superadmin', updated_at = CAST(strftime('%s', 'now') AS INTEGER) WHERE username = '<TU_USUARIO>';"
turso db shell proyecto-quimera "SELECT id, username, role FROM users WHERE username = '<TU_USUARIO>';"
```

## Siguiente Paso
* Validar en Chrome Android (vertical y horizontal) el foco en login y terminal tras el despliegue en `produccion`.
