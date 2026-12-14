# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Ajustada la validación de token del **Día 4** en `scripts/datos_evidencia.gd` y `scripts/main_terminal.gd`: ahora es estrictamente manual en consola (bloqueando doble clic y clics de autocompletado sobre el token) y muestra una pista orientada a revisar `correo_rrhh` tras 3 intentos fallidos o 35s de espera sin revelar el token.
* Conservados aislamiento por día, cascada estricta del Día 4, revelación progresiva hasta `d4_quimera_maestro.log`, decisión final (`sellar`/`blindar` vs. `liberar`), flujo sin reducción tras aciertos y licencia GNU GPL v3.0.

## Siguiente Paso
* Probar manualmente en Godot el flujo de `validar <token>` en Día 4 (3 fallos / 35s de espera -> pista a `correo_rrhh` -> ingreso manual) y decidir si procede commit en `avance`.
