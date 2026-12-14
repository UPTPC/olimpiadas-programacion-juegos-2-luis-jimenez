# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Rediseñada la alerta de apertura del Día 3 (`DatosEvidencia.Dia3.obtener_pasos_alerta_temprana` en `scripts/datos_evidencia.gd` y `_mostrar_senales_previas_intrusion_dia3` en `scripts/main_terminal.gd`) con secuencia escalonada en consola (`consola_animada`), estado por nodo/canal (`s7-node.internal`, `pg-quimera:5432`, `perímetro-ext`), traza `/dev/pts/0` del intruso y pausa `0.0` con flujo `0.75x`.
* Conservados aislamiento del Día 2 (`scripts/dia_2_datos.gd` intacto), variedad de comandos del Día 3, flujo sin reducción tras aciertos y transición diferenciada en Días 3 y 4.

## Siguiente Paso
* Ejecutar pruebas headless/manuales de la alerta de apertura y cascada del Día 3 antes de ordenar el commit.
