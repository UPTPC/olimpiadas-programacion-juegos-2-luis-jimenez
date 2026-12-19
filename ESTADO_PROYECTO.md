# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Implementado **Incidente 4 (Centro Aeroespacial — `ORBIT-CTRL 6.0`)** en [incidente_aeroespacial.tscn](scenes/incidente_aeroespacial.tscn), [incidente_aeroespacial.gd](scripts/incidente_aeroespacial.gd) e [incidente_aeroespacial_fs.gd](scripts/incidente_aeroespacial_fs.gd), habilitado en `scripts/datos_incidentes.gd` (con `DESBLOQUEAR_TODOS_PARA_PRUEBAS = true`).
* Añadido sistema de archivos orbital (`~/orbita`, `~/efemerides`, `~/telemetria_rf`, `~/respaldos`, `~/papelera`), comandos (`ls`, `cd`, `cat`, `grep`, `diff`, `sha256sum`, `mv`, `rm`, `verificar_enlace`, `help`, `azimut`, `resincronizar`, `aislar`, `restaurar`), alerta de deriva al cargar `bloque_orbita_2025_desfasado.eph` y panel interactivo de Azimut/Señal con radar polar en vivo.
* Eliminadas todas las alusiones y referencias a vidas en todo el Modo Incidentes (catálogo e Incidentes 1–4); conservados intactos Historia (Días 1–4), Ciberarena y licencia GNU GPL v3.0.

## Siguiente Paso
* Probar localmente los 4 incidentes desde `scenes/selector_incidentes.tscn` en `1152x648` y decidir cuándo desactivar `DESBLOQUEAR_TODOS_PARA_PRUEBAS` y ejecutar `git push origin avance`.
