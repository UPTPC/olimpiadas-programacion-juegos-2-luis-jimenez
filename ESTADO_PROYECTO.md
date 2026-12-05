# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Habilitado el doble clic en modo operador para ejecutar `nmap 192.168.10.55` en el reto `auditoria_puertos.ctf` del Día 1 (`[NMAP] 192.168.10.55` en `ListaArchivos` y enlace `[url=nmap 192.168.10.55]` en `scripts/datos_capacitacion_dia1.gd`), reutilizando `_on_entrada_comando_text_submitted`.
* Día 2 dosificado en 4 pasos exclusivos (`scripts/dia_2_datos.gd` y `scripts/main_terminal.gd`) a `0.60x` tras `SENALES_INTRUSION`.

## Siguiente Paso
* Validar manualmente el flujo de Día 1 y Día 2 antes de construir los Días 3 y 4 con topes `clamp`.
