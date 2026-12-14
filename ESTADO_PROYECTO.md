# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Ajustada la lectura inicial del Día 3 (`DatosEvidencia.Dia3.obtener_aviso_lectura_inicial` y `obtener_encabezado_jornada_activa` en `scripts/datos_evidencia.gd`, integrados en `scripts/main_terminal.gd`) para mostrar interferencia y huellas visibles del intruso desde el arranque, manteniendo temporizador pausado, ritmo `0.75x`, `correo_rrhh`/`manual_comandos` persistentes y aviso `cerrar`/`operar`.
* Conservados aislamiento estricto del Día 2 (`scripts/dia_2_datos.gd` intacto), variedad de comandos del Día 3, flujo sin reducción tras aciertos y transición diferenciada en Días 3 y 4.

## Siguiente Paso
* Ejecutar pruebas headless/manuales del arranque y cascada completa del Día 3 antes de ordenar el commit en rama `avance`.
