# Uso de IA y Decisiones Técnicas — Proyecto Quimera

Resumen transparente de cómo se integró la inteligencia artificial en el desarrollo de **Proyecto Quimera (Elysium OS // Sector Siete)** y de las decisiones arquitectónicas tomadas o corregidas con **criterio humano** en la rama `avance`.

---

## 1. Cómo se integró la IA en el flujo de desarrollo

La IA se utilizó como asistente de ingeniería bajo supervisión directa del autor, dividida en cuatro frentes concretos:

1. **Diseño y estructuración narrativa/técnica:** Iteración sobre el lore de **Corporación Elysium**, la progresión de la campaña de **7 días**, la bifurcación del Día 7 en dos finales cinematográficos (`corporativo` y `hacker`) y la redacción de documentación técnica de soporte.
2. **Implementación y refactor quirúrgico:** Creación de módulos aislados (como `scripts/autocompletado_terminal.gd`, escenas finales con SVGs vectoriales y endpoints serverless en TypeScript), así como ajustes puntuales en `scripts/ApiClient.gd`, `scripts/gestor_progreso.gd`, `scripts/menu_principal.gd` y `scripts/pantalla_acceso.gd`.
3. **Depuración enfocada:** Diagnóstico de fallos reales en la exportación Web/WASM (resolución de `_base_url` con `window.location.origin`, carrera entre `logout()` y `fetch_me`, aislamiento de archivos locales por usuario y contrato de `PUT /api/progress/sync`).
4. **Verificación headless automatizada:** Mantenimiento de suites `SceneTree` (`verify_dia5.gd`, `verify_dia6.gd`, `verify_dia7.gd`, `verify_persistencia_barras.gd`) para validar reglas de misión, anti-bypass, permisos POSIX, persistencia de barras y escenas de cierre sin depender exclusivamente de pruebas manuales.

---

## 2. Decisiones técnicas tomadas y corregidas con criterio humano

Aunque la IA propuso alternativas técnicas y refactors en varios puntos, las siguientes decisiones se fijaron o corrigieron explícitamente con criterio humano para priorizar estabilidad, alcance real y compatibilidad de despliegue:

### A. Conservar lógica legacy descartada y extraer solo lore útil hacia la campaña de 7 días
En lugar de borrar o reactivar mecánicas antiguas incompatibles con el nuevo escritorio **Elysium OS**, se decidió mantener la base legacy descartada fuera del flujo activo y **rescatar únicamente el lore narrativo valioso** (control mental, reescritura de conciencia y conflicto de *Proyecto Quimera*) para integrarlo de forma coherente en la campaña de 7 días y en sus dos finales.

### B. Rechazar un refactor masivo de los 4 `incidente_*.gd` e `incidente_*_fs.gd` antes del cierre
Aunque unificar por completo los cuatro escenarios (`hospital`, `empresa`, `electrica`, `aeroespacial`) y sus sistemas de archivos en una única clase base genérica lucía atractivo en papel, se **rechazó explícitamente realizar ese refactor masivo antes del cierre**. Los 4 incidentes ya estaban probados y blindados contra *softlocks* y bypasses; reescribirlos cerca de la entrega introducía un riesgo innecesario de regresiones.

### C. Mantener Ciberarena detrás de `CIBERARENA_ENABLED` por el límite de Vercel Hobby
El plan **Vercel Hobby** impone un límite estricto de **12 Serverless Functions** por despliegue. Para no bloquear la publicación de producción ni mezclar funciones experimentales de Ciberarena / Liga Sector 7 con el núcleo estable, se decidió mantener Ciberarena gobernada por la constante `CIBERARENA_ENABLED` en `scripts/menu_principal.gd`:
* Rama `avance`: `CIBERARENA_ENABLED = true` (desarrollo y pruebas internas).
* Ramas `main` y `produccion`: `CIBERARENA_ENABLED = false` (despliegue limpio dentro del límite de 12 endpoints).

### D. Mantener exportación Web single-threaded en lugar de exigir `SharedArrayBuffer` / COOP-COEP
Se descartó activar hilos múltiples en Web/WASM porque exige cabeceras `Cross-Origin-Opener-Policy` (`same-origin`) y `Cross-Origin-Embedder-Policy` (`require-corp`), que complican la integración con recursos externos, cookies y algunos navegadores/móviles. La exportación **single-threaded** ofrece mayor compatibilidad real y menor fricción en Vercel.

### E. Disciplina de ahorro de tokens y compuerta de validación antes de promover cambios
Para evitar cambios extensos sin contexto o gasto innecesario de tokens, se instituyó un flujo estricto basado en `TOKEN_BUDGET.md` y `docs/CONTEXTO_RAPIDO.md`:
* Leer solo los archivos y rangos necesarios para cada micro-tarea.
* Prohibir que la IA ejecute `git commit`, `git push` o cambios de rama sin aprobación explícita.
* Validar **siempre** con pruebas headless (`verify_*.gd`) y revisión humana en Godot/Web antes de promover cambios de `avance` hacia `main` o `produccion`.

---

## 3. Balance
La IA aceleró la escritura de documentación, pruebas automatizadas, escenas finales y depuración de casos borde, pero la **arquitectura final, el control de alcance, el criterio de estabilidad y las decisiones de despliegue** se mantuvieron siempre bajo decisión y revisión humana.
