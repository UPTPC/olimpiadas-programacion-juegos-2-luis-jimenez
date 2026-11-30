# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Implementada ventana activa de 3 problemas en Día 1 (`2c3ae5a` previo) con `construir_ventana_inicial()` y `rotar_ventana_resuelto()` en `scripts/datos_capacitacion_dia1.gd`.
* Conectados `refrescar_lista_archivos()` y `_resolver_objetivo_dia1()` en `scripts/main_terminal.gd` para retirar ítems resueltos e incorporar el siguiente pendiente.

## Siguiente Paso
* Ampliar los casos de Día 2–3 e incidentes con correlación de logs cruzados (`DatosEvidencia.validar_cruce()`).
