# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `produccion`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Alineados `public/index.html` y `public/admin.html` con las constantes, sistemas operativos, prompts, archivos y comandos reales de Godot (`DSI-OS-K-7.1`, `MED-OS 4.2`, `ANDINA-OS 7.4`, `SCADA-RED 9.1`, `ORBIT-CTRL 6.0`, `TOKEN_PUZZLE_CLAVE = SECTOR7-SSH`, `SL-UCI-4829-OK`, `verificar_integridad`, `verificar_despacho`, `verificar_enlace`).
* Mantenidos `payload` estructurados por incidente (`incident_code` + `payload` + `expected_revision`), `flags` de Historia (`correo_rrhh`, `manual_comandos`, `puzzle_sellar_resuelto`, `puzzle_logs_resuelto`, `modo_auditor`), Ciberarena bloqueada y `[ DIAGNÓSTICO / API ]` + `/admin` exclusivos para `superadmin`.
* Auditados `ApiClient.gd`, `menu_principal.gd`, `main_terminal.gd`, `selector_incidentes.gd`, `gestor_progreso.gd`, `datos_incidentes.gd` y los 4 incidentes (`export_presets.cfg` intacto, rama `produccion`, sin `git commit`).

## Promoción a `superadmin` en Turso
```sh
turso db shell proyecto-quimera < db/migration_002_user_role.sql
turso db shell proyecto-quimera "UPDATE users SET role = 'superadmin', updated_at = CAST(strftime('%s', 'now') AS INTEGER) WHERE username = '<TU_USUARIO>';"
turso db shell proyecto-quimera "SELECT id, username, role FROM users WHERE username = '<TU_USUARIO>';"
```

## Siguiente Paso
* Revisar el diff en `produccion`, ejecutar la migración en Turso, promover tu cuenta a `superadmin` y confirmar `git commit` / `git push` cuando valides localmente.
