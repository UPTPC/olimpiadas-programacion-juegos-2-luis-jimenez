# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Implementado **Incidente 3 (Red Eléctrica Nacional — `SCADA-RED 9.1`)** en [incidente_electrica.tscn](scenes/incidente_electrica.tscn), [incidente_electrica.gd](scripts/incidente_electrica.gd) e [incidente_electrica_fs.gd](scripts/incidente_electrica_fs.gd), habilitado en `scripts/datos_incidentes.gd` (sin tokens ni pérdida de vidas).
* Añadido sistema de archivos virtual (`~/despacho`, `~/subestaciones`, `~/telemetria`, `~/respaldos`, `~/papelera`), comandos de auditoría/contención (`ls`, `cd`, `cat`, `grep`, `diff`, `sha256sum`, `mv`, `rm`, `verificar_despacho`, `help`, `aislar`, `restaurar`), alerta de desequilibrio al cargar `perfil_temporada_baja.cfg` y Simulador de Subestaciones interactivo en vivo (MW, Hz, desvío).
* Interfaz SCADA industrial con 4 ventanas redimensionables/colapsables/maximizables, riel lateral, diagrama eléctrico vivo y foco automático en consola; conservados intactos Incidentes 1–2, Historia (Días 1–4), Ciberarena y licencia GNU GPL v3.0.

## Siguiente Paso
* Probar localmente `scenes/incidente_electrica.tscn` en `1152x648` desde el selector de incidentes (completando `incidente_02` o lanzando la escena) y decidir cuándo hacer `git push origin avance`.
