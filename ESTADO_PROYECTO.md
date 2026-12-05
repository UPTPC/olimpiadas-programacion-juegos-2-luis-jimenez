# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Reestructurado exclusivamente el Día 2 en `scripts/dia_2_datos.gd` y `scripts/main_terminal.gd` con 5 archivos propios (`d2_alerta_perimetro.log`, `d2_canal_s7.log`, `d2_respaldo_red.log`, `d2_cron_s7.log`, `d2_captura_nodo.png`) y metadatos dedicados.
* Eliminada la inyección masiva y el ruido falso heredado en Día 2; al pasar a `OPERACION_ACTIVA` (`0.60x`) solo se libera el paso 1 y cada reto siguiente avanza al resolver el anterior.
* Integrados `whoami`, `nmap`, `ssh`/`exit`, `enum4linux` y `sudo` gradualmente en las 4 fases del Día 2 manteniendo intactos Día 1, `correo_rrhh`, `manual_comandos` y comandos `test_dia`.

## Siguiente Paso
* Validar manualmente el flujo completo del Día 2 antes de construir los Días 3 y 4 con topes `clamp`.
