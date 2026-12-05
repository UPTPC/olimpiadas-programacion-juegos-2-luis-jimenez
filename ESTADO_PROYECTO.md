# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Agregado estado `SENALES_INTRUSION` en `scripts/main_terminal.gd` al cerrar `correo_rrhh` en Día 2, con pulso visual en terminal y audio `AudioError` (`error.wav`).
* Muestra alerta previa de tráfico/escaneo anómalo manteniendo el temporizador de amenaza pausado (`0.0`) hasta confirmar con `continuar` (o Enter).
* Al avanzar desde el aviso, inicia `OPERACION_ACTIVA` con flujo `0.60x` y arranca el temporizador de ataques del hacker.

## Siguiente Paso
* Configurar la progresión y escalado de ritmo para los Días 3 y 4 manteniendo los topes con `clamp` sobre la nueva máquina de estados.
