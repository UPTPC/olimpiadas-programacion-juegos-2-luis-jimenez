# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Auditado y alineado el backend serverless **Vercel + Turso (`libSQL`)** en `db/schema.sql`, `api/_lib/*` y los 5 endpoints (`register`, `login`, `logout`, `me`, `sync`): contrato canónico `incident_code` + `payload` en `PUT /api/progress/sync` (con alias legacy `incident_id`/`state` validados sin contradicción).
* Reforzado `.gitignore` (`.env`, `.env.*` salvo `!.env.example`, `cookies.txt`, `.vercel/`, `node_modules/`, `*.tsbuildinfo`) y confirmado uso exclusivo de `process.env` sin secretos hardcodeados.
* Verificados `tsc --noEmit`, compilación temporal en `/tmp/pq-api-build` y suite E2E HTTP/SQLite; sin cambios en `scenes/` ni scripts de Godot, licencia GNU GPL v3.0 intacta y **sin `git commit`**.

## Siguiente Paso
* Rotar el token expuesto de Turso, enlazar y cargar variables de entorno en Vercel (`vercel link`, `vercel env add`, `vercel --prod`) en `fish` shell y probar con los comandos `curl` antes de hacer commit en `avance`.
