# ESTADO_PROYECTO.md — Estado Actual de Proyecto Quimera (v2.0)

* **Rama activa:** `avance`
* **Licencia:** GNU GPL v3.0 (`LICENSE` y `README.md`).
* **Base existente:** `v1.0`/`v1.1` en `scenes/` y `scripts/` (commit `4683d5b`).

## Último Avance
* Rediseñado visualmente Incidente 1 (`scripts/incidente_hospital.gd`, manteniendo intacta `scenes/incidente_hospital.tscn` y `scripts/incidente_hospital_fs.gd`) sobre la estructura de escritorio de sistema operativo del Incidente 2, adaptada por completo al **Hospital San Lucas (`MED-OS 4.2`)** con paleta verde-petróleo/clínica, trazos ECG/cruces, marca de agua hospitalaria, barra superior, íconos en escritorio y dock inferior.
* Conservadas ventanas amplias en `1152x648` con soporte completo de colapso (`[-]` / `[+]`), maximizado/restaurado (`[▢]` / `[❐]`), cierre (`[x]`), redimensionamiento por bordes/esquina (`CURSOR_HSIZE`, `CURSOR_VSIZE`, `CURSOR_FDIAGSIZE`), orden al frente (`move_to_front()`) y recuperación automática de foco en comandos.
* Conservados intactos archivos/carpetas/pistas y lógica del Incidente 1, Historia (Días 1–4), Incidente 2 (`incidente_empresa`), selector de incidentes, Ciberarena y licencia GNU GPL v3.0.

## Siguiente Paso
* Probar localmente `scenes/incidente_hospital.tscn` en `1152x648` (colapso, redimensionamiento, dock, exploración, terminal y validación de token) antes de confirmar commit en `avance`.
