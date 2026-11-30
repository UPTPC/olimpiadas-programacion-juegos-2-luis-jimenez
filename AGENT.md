# AGENT.md — Contrato de Desarrollo para Proyecto Quimera (v2.0)

Este documento rige el comportamiento de los agentes de IA en **Antigravity IDE** sobre el repositorio de **Proyecto Quimera** para las Olimpiadas Universitarias de Programación de Juegos (UPTPC, enero de 2027).

---

## 1. Regla Prioritaria de Ahorro de Tokens
* **Antes de inspeccionar archivos o planificar cambios**, lee `TOKEN_BUDGET.md`, `ESTADO_PROYECTO.md` y `GIT_WORKFLOW.md`.
* Aplica sin excepción las restricciones de lectura por rangos, exclusión de binarios/`.godot/` y respuestas breves definidas en `TOKEN_BUDGET.md`.

---

## 2. Identidad, Idioma y Stack Técnico
* **Motor y lenguaje:** Godot Engine `4.7.2` con **GDScript** tipado.
* **Idioma del proyecto:** Todo el código, comentarios, UI, narrativas, logs simulados y documentación deben estar en **español**.
* **Plataformas objetivo:** PC (escritorio), Web y Móvil. Toda entrada, escalado de interfaz y rendimiento deben contemplar estas tres exportaciones desde el diseño base.
* **Optimización para bajos recursos:** El juego debe correr fluido en equipos modestos (CPUs antiguas, poca RAM, gráficos integrados). Evitar procesos pesados por frame (`_process`), asignaciones innecesarias en bucles y texturas/efectos sobrecargados.

---

## 3. Lineamientos Clave de Diseño (v2.0)
* **Campaña principal de 3 días (Corporación ELYSIUM GROUP / DSI-OS-K-7.1):**
  * **Día 1:** Sesión guiada con instructor y **sin barra de intrusión** activa (enfocado en familiarización, consola y fundamentos).
  * **Día 2 en adelante:** Ataque activo con **barra de velocidad dinámica** acotada estrictamente mediante `clamp(...)` (nunca sin topes mínimo y máximo explícitos).
* **Terminal y investigación:** Comandos Linux reales útiles para el flujo de investigación, correlación de **logs cruzados** y análisis de **evidencias con metadatos**.
* **Modo independiente por incidentes:** Modo separado con escenarios desbloqueables progresivamente (por ejemplo, banco, hospital, etc.) y sistema de **vidas/intentos**.
* **Horizonte técnico futuro:** Mantener la lógica de juego bien desacoplada de la capa visual de Godot para que, si más adelante se decide portar o complementar con TypeScript/Node/Vercel y base de datos en Turso (ranking global), el modelo de datos e incidentes sea fácil de trasladar.

---

## 4. Restricciones de Operación
* No modificar archivos que no correspondan a la micro-tarea solicitada.
* No ejecutar `git commit` ni `git push` salvo indicación explícita; dejar los cambios listos y reportar `git status -s`.