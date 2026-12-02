# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Añadidos retos de red en `scripts/datos_capacitacion_dia1.gd` (`8d1028e` previo): `chequeo_red.txt` (`ping 192.168.10.10`) y `auditoria_puertos.txt` (`nmap 192.168.10.55` + cierre de puerto `2323`).
* Integrados `ping`, `nmap` y `cortar`/`bloquear` de Día 1 en `scripts/main_terminal.gd` alternando con `grep`, Base64/ROT13 y `exiftool` en la ventana de 3 ítems.

## Siguiente Paso
* Ampliar los casos de Día 2–3 e incidentes con correlación de logs cruzados (`DatosEvidencia.validar_cruce()`).
