# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Eliminado el modal emergente de RR. HH. al iniciar el Día 2 en `scripts/main_terminal.gd` (`2ddb7ce` previo), iniciando con flujo suave `0.60x` y únicamente `correo_rrhh` + `manual_comandos` persistentes.
* Agregado encabezado ASCII en `correo_rrhh` dentro de `scripts/datos_evidencia.gd` y protegidos ambos archivos en `_eliminar_archivo_lista()`.

## Siguiente Paso
* Configurar la progresión completa de los Días 2, 3 y 4 y ampliar la correlación de logs cruzados (`DatosEvidencia.validar_cruce()`).
