# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Pulido el arranque progresivo del Día 2 (`scripts/dia_2_datos.gd` y `scripts/main_terminal.gd`) a `0.60x` sin avisos redundantes en Paso 1/4 y asegurando `VELOCIDAD_BASE` al reanudar sesión guardada.
* Habilitado el doble clic en modo operador para `nmap 192.168.10.55` en el Día 1 (`[NMAP] 192.168.10.55`).

## Siguiente Paso
* Validar manualmente el flujo de Día 1 y Día 2 antes de construir los Días 3 y 4 con topes `clamp`.
