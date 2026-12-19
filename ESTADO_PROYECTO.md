# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Añadido aterrizaje web mínimo en `public/index.html` (y cabeceras de seguridad para `/` en `vercel.json`) para eliminar el `404` en `https://proyecto-quimera.vercel.app/` sin afectar `/api/*`, usando cookie `HttpOnly` `pq_session` sin `localStorage` ni `innerHTML`.
* Implementado el cliente HTTP tipado `scripts/ApiClient.gd` (registrado como autoload en `project.godot`) con soporte `register`, `login`, `logout`, `me` y `sync` (`incident_code`/`payload`, `expected_revision`, manejo de `409` sin sobrescribir y `401` hacia autenticación), sin secretos ni tokens en disco.
* Añadidos hooks mínimos desacoplados en `scripts/gestor_progreso.gd` manteniendo intactos Historia (Días 1–4), Modo Incidentes (sin referencias a vidas), Ciberarena y licencia GNU GPL v3.0 (rama `produccion`, sin `git push`).

## Siguiente Paso
* Revisar y subir `produccion` cuando lo confirmes para publicar `public/index.html`, y ejecutar la checklist de pruebas cruzadas (`F5`, `409` entre pestañas, `logout` → `401`, `Origin`).
