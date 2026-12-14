# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Ocultados los indicadores explícitos de pasos/progreso restante del Día 3 en `scripts/datos_evidencia.gd` y `scripts/main_terminal.gd`, escalonando `d3_volcado_s7b.png` tras la correlación para evitar disparos múltiples.
* Reparado el tipado `Array[String]` en `refrescar_lista_archivos` y `obtener_archivos_paso`, y añadidas guardas + autocompletado explícito en `_on_lista_archivos_item_activated` y `_on_vista_terminal_meta_clicked` para evitar ambigüedades por doble clic, manteniendo intacto el Día 2.

## Siguiente Paso
* Validar manualmente el flujo completo del Día 3 en Godot y continuar con la estructura del Día 4.
