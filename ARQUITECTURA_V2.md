# ARQUITECTURA_V2.md — Diseño Técnico de Proyecto Quimera v2.0

Documento de referencia modular para evolucionar la base actual (`v1.0`/`v1.1`, commit `4683d5b`) hacia **Proyecto Quimera v2.0**.

---

## 1. Desacoplamiento General (Lógica vs. Presentación)
Para mantener bajo consumo en PCs de bajos recursos, facilitar pruebas y conservar la puerta abierta a una futura variante web/ranking (TypeScript/Node/Vercel + Turso):
* **Capa de datos y reglas (`core/` o `data/`):** Recursos (`.tres`), definiciones de días/incidentes, esquemas de logs, metadatos de evidencias y reglas de puntuación/vidas sin dependencias de nodos visuales complejos.
* **Capa de simulación y terminal (`systems/`):** Motor de comandos Linux, evaluador de deducciones/evidencias y controlador de presión/intrusión.
* **Capa de interfaz y escenas (`ui/` / `scenes/`):** Terminal DSI-OS-K-7.1, visores de logs/evidencias, HUD adaptable a escritorio/web/móvil y menús de campaña/incidentes.

---

## 2. Campaña de 3 Días y Barra de Intrusión con `clamp`
* **Día 1 (Modo Instructor):**
  * Sin barra de intrusión (`intrusion_activa = false`).
  * Guía paso a paso del instructor para conocer comandos, lectura de registros y recolección de primeras evidencias sin presión de tiempo/avance hostil.
* **Día 2 y Día 3 (Ataque Activo):**
  * Barra de intrusión activa (`intrusion_activa = true`) con **velocidad dinámica** calculada según estado del caso, ritmo de investigación y acciones del jugador.
  * **Tope obligatorio con `clamp`:** Toda actualización del progreso o velocidad de intrusión debe pasar por `clamp(valor, min_val, max_val)` para impedir desbordes, valores negativos o incrementos descontrolados en frames irregulares o pausas.

---

## 3. Comandos Linux, Logs Cruzados y Evidencias con Metadatos
* **Comandos Linux reales:** Implementar un intérprete limpio con subconjunto real y coherente de comandos (navegación, inspección de archivos, filtrado/búsqueda en logs, revisión de conexiones/procesos/hashes según el escenario), devolviendo salidas realistas y mensajes de error claros en español.
* **Logs cruzados:** Múltiples fuentes de registro (por ejemplo, accesos, red/autenticación, aplicación/sistema) que exigen contrastar marcas de tiempo, IPs, usuarios, hosts o IDs de sesión para confirmar una hipótesis.
* **Evidencias con metadatos:** Cada evidencia recolectada debe estructurar metadatos explícitos (identificador, origen/ruta, marca de tiempo, autor/usuario o hash/firma, relevancia y estado de verificación) para evitar deducciones al azar.

---

## 4. Modo Independiente por Incidentes y Vidas
* **Flujo separado de la campaña:** Accesible desde el menú principal como un modo autocontenido de casos/incidentes (ej. entorno bancario, entorno hospitalario y futuros escenarios desbloqueables).
* **Progresión desbloqueable:** Completar un incidente desbloquea el siguiente y guarda el progreso local de forma ligera.
* **Sistema de vidas/intentos:** Cada incidente cuenta con un número definido de vidas/intentos; errores críticos, acciones desacertadas o agotamiento del margen de intrusión descuentan vidas y permiten reintentar o reiniciar el incidente.

---

## 5. Compatibilidad Multiplataforma y Bajo Consumo
* **UI responsiva:** Layouts (`Control` / contenedores) legibles en resoluciones de escritorio, ventana web y pantallas táctiles/móviles, con controles accesibles sin depender exclusivamente de atajos físicos de teclado.
* **Rendimiento:** Evitar `get_tree().get_nodes_in_group` o búsquedas de archivos en cada tick; cargar datos bajo demanda y reutilizar nodos de UI cuando haya listas de logs o evidencias.