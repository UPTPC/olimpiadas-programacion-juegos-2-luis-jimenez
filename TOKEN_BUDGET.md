# TOKEN_BUDGET.md — Protocolo Obligatorio de Ahorro de Tokens (Antigravity IDE)

Este archivo define reglas estrictas de ejecución para minimizar el consumo de tokens de entrada y salida en cada sesión de **Proyecto Quimera (`v2.0`)**. Todo agente debe aplicar estas directrices antes de ejecutar herramientas o generar código.

---

## 1. Orden de Lectura Obligatorio al Iniciar Sesión
1. Leer **únicamente** `AGENT.md`, `TOKEN_BUDGET.md` y `ESTADO_PROYECTO.md` (en ese orden).
2. Consultar `ARQUITECTURA_V2.md` **solo** si la tarea requiere crear nodos, escenas o conectar módulos nuevos.
3. **Prohibido** escanear el repositorio completo (`find`, `ls -R`, `tree`) o leer múltiples scripts `.gd` de forma preventiva.

---

## 2. Reglas de Lectura de Archivos (Input Savings)
* **Archivos prohibidos de lectura:** Nunca abrir ni inspeccionar carpetas o archivos binarios/generados: `.godot/`, `export/`, `*.import`, `*.png`, `*.ogg`, `*.wav`, `*.mp3`, `*.ttf`, `*.uid`.
* **Escenas `.tscn` y recursos `.tres`:** No leer archivos `.tscn` completos salvo que sea estrictamente necesario para depurar un nodo roto. Priorizar la lectura de scripts `.gd`.
* **Lectura parcial por rangos:** En archivos `.gd` mayores a 150 líneas, usar búsqueda puntual (`grep` de función/señal) y leer **solo el rango de líneas necesario** (`start_line` / `end_line`) en lugar del archivo completo.
* **Sin relecturas redundantes:** No volver a leer un archivo que ya fue modificado o leído en el mismo turno.

---

## 3. Reglas de Edición y Código (Output Savings)
* **Edición quirúrgica (Diffs mínimos):** Nunca reescribir un archivo `.gd` completo si solo cambia una función, variable o bloque. Aplicar reemplazos puntuales sobre las líneas afectadas.
* **Código limpio y directo:** Escribir GDScript tipado (`var velocidad: float = 0.0`), modular y sin comentarios obvios que repitan lo que hace la línea. Documentar únicamente fórmulas críticas (ej. cálculo `clamp` de intrusión o estructura de metadatos).
* **Sin bloques de código repetidos en el chat:** Al terminar una edición en disco, **no imprimir el archivo completo ni fragmentos largos en la respuesta**; indicar únicamente ruta del archivo, líneas/funciones modificadas y resultado de verificación.

---

## 4. Flujo de Trabajo Atómico y Git
* **Una micro-tarea por turno:** Ejecutar cambios pequeños, verificables y autocontenidos (ej. "implementar comando `grep` con flags básicos" o "crear recurso base de incidente") para cerrar cada bloque con un commit limpio.
* **Verificación previa a commits `.gd`:** Antes de confirmar cualquier commit que incluya scripts `.gd`, ejecutar una comprobación rápida en terminal (`godot --headless --quit` si el binario `godot` está disponible, o chequeo de sintaxis/referencias) y reportar si hubo errores.
* **Actualización breve de estado:** Al finalizar cada hito, actualizar en máximo 5 líneas la sección `Último avance` y `Siguiente paso` en `ESTADO_PROYECTO.md`.
* **Commits solo bajo instrucción:** Preparar los cambios listos para commit (`git status -s`), ejecutando `git commit` / `git push` únicamente cuando el usuario lo indique o al cerrar el hito acordado.

---

## 5. Formato de Respuesta del Agente
* **Cero relleno conversacional:** Omitir saludos, introducciones largas, resúmenes repetitivos de lo que pidió el usuario y despedidas.
* **Estructura máxima por respuesta:**
  1. **Acción ejecutada** (1–3 viñetas con archivo y cambio exacto).
  2. **Verificación** (resultado de sintaxis/ejecución o comando rápido de prueba).
  3. **Siguiente micro-tarea** (1 línea concreta).