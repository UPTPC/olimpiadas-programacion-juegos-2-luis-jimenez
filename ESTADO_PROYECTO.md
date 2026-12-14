# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Bloqueado de forma limpia y reversible el acceso al **Modo Incidentes** mediante `MODO_INCIDENTES_HABILITADO = false` en `scripts/datos_incidentes.gd`, con aviso de no disponible en `scripts/menu_principal.gd` y guarda en `scripts/selector_incidentes.gd`.
* Conservados intactos la historia completa (Días 1–4), el inicio/prólogo, `scripts/main_terminal.gd`, `scenes/*.tscn` y la licencia GNU GPL v3.0.

## Siguiente Paso
* Integrar `avance` en `main` para cierre de entrega y reactivar `MODO_INCIDENTES_HABILITADO` al retomar el desarrollo en `avance`.
