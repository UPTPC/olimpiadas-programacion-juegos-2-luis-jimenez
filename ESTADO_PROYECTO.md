# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Diversificados los desafíos/logs del Día 3 en `DatosEvidencia.Dia3` (`scripts/datos_evidencia.gd`) combinando `enum4linux`, `nmap` (descarte de señuelo), contención dual, `ssh` + `base64`/`rot13`, `sudo`, `grep -n`, `correlacionar` y `exiftool d3_volcado_s7b.png` con pistas intermedias de Quimera.
* Ajustado `_modificar_velocidad_extraccion` en `scripts/main_terminal.gd` para no reducir ni alterar el flujo del Día 3 tras un acierto defensivo, manteniendo intacto el Día 2 y todas las mecánicas previas.

## Siguiente Paso
* Ejecutar pruebas headless/manuales de Día 1, Día 2 y Día 3 antes de confirmar commit en rama `avance`.
