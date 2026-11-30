# GIT_WORKFLOW.md — Reglas de Commits y Push (Antigravity IDE)

Este archivo define el flujo obligatorio de control de versiones para **Proyecto Quimera (`v2.0`)**.

---

## 1. Commits Automáticos por Avance (Local)
* **Cada micro-tarea o avance verificado** debe cerrarse inmediatamente con un `git commit` local.
* **Antes de confirmar el commit:**
  1. Verificar con `git status -s` que no entren archivos temporales, logs ni carpetas ignoradas (`.godot/`, `export/`).
  2. Actualizar en máximo 3 líneas la sección `Último Avance` en `ESTADO_PROYECTO.md` si corresponde.
* **Formato de mensaje de commit:** Breve, en español e imperativo usando prefijos claros:
  * `feat:` nueva funcionalidad o mecánica (`feat: implementar barra de intrusion con clamp`)
  * `fix:` corrección de error (`fix: ajustar escala de terminal en pantalla movil`)
  * `docs:` cambios en archivos `.md` (`docs: agregar reglas de flujo git`)
  * `refactor:` reorganización sin cambiar comportamiento (`refactor: separar logica de comandos`)

---

## 2. Regla Estricta de Push (Solo bajo Instrucción)
* **Prohibido ejecutar `git push` por iniciativa propia.**
* Todos los commits quedan acumulados en local hasta que el usuario dé la orden explícita (por ejemplo: *"haz push a main"* o *"sube los cambios a la rama dev"*).
* **Al recibir la orden de push:**
  1. Confirmar la rama actual con `git branch --show-current`.
  2. Ejecutar `git push origin <rama_solicitada>`.
  3. Reportar únicamente el hash corto del último commit subido y el resultado del envío.