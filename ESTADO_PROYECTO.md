# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Reestructurado el Día 1 en `scripts/datos_capacitacion_dia1.gd` (`081ff22` previo) a 5 retos únicos por mecánica: `estado_impresoras.log` (`grep`), `chequeo_red.log` (`ping`), `muestra_codificada.ctf` (`base64 -d` + `rot13`), `auditoria_puertos.ctf` (`nmap` + cerrar puerto) y `credencial_practica.jpg` (`exiftool`).
* Actualizado `scripts/main_terminal.gd` exigiendo doble capa `base64 -d` -> `rot13`, sin repetición de `grep`, con rotación limpia y cierre humorístico.

## Siguiente Paso
* Ampliar los casos de Día 2–3 e incidentes con correlación de logs cruzados (`DatosEvidencia.validar_cruce()`).
