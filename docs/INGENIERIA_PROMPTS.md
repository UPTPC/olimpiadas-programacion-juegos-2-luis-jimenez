# Ingeniería de Prompts — Proyecto Quimera

Registro técnico de **5 casos reales** resueltos en la rama `avance` de **Proyecto Quimera (Elysium OS // Sector Siete)** aplicando prompts acotados por archivo, restricciones verificables y validación headless o manual antes de integrar cada cambio.

---

## Caso 1: Aislamiento de progreso multiusuario y contrato `PUT /api/progress/sync` (`revision` optimista)

* **Objetivo:** Aislar completamente el progreso local y los trofeos por cuenta de usuario para evitar mezclas de partidas en el mismo equipo/navegador, asegurar la persistencia al cerrar cada día y alinear el payload de `ApiClient.sync_progress()` con el contrato `PUT /api/progress/sync` (incluyendo control de concurrencia optimista mediante `revision`).
* **Contexto cargado:** `scripts/gestor_progreso.gd`, `scripts/ApiClient.gd`, `scripts/cierre_dia.gd`, `scripts/escritorio_os.gd`, `api/progress/sync.ts`.
* **Restricciones verificables:**
  * Usar archivos aislados por usuario (`user://progreso_u_<hash16>.cfg`, `user://trofeos_u_<hash16>.json`, `user://sync_queue_u_<hash16>.json`).
  * No enviar objetos `story` o `incidents` vacíos en `PUT /api/progress/sync`; discriminar entre `incident` (con `incident_code`/`incident_id`) e `incidents`.
  * En `logout()`, invocar `GestorProgreso.limpiar_sesion_local()` antes de cerrar la sesión remota.
  * No modificar escenas `.tscn` ni los scripts de los 4 incidentes.
* **Salida esperada:** Cambios quirúrgicos en `scripts/ApiClient.gd` (coalescencia de payload y limpieza de sesión local), `scripts/gestor_progreso.gd` (rutas aisladas por hash de usuario), `scripts/cierre_dia.gd` (`guardar_progreso()` al avanzar/cerrar día) y `scripts/escritorio_os.gd` (`guardar_partida_actual(false)` en `finalizar_dia_actual()`).
* **Validación (headless/manual):** Verificación de sintaxis/carga con Godot headless y revisión manual de cambio de cuenta (local/invitado vs. cuenta autenticada) comprobando que las partidas y la cola de sincronización no se sobrescriben entre usuarios.
* **Iteración final:** Integrado en commit `47d480f` (`fix(progreso): aislamiento multiusuario, persistencia al cerrar dia y contrato sync`), preservando compatibilidad con `revision` optimista en `PUT /api/progress/sync` y con el flujo offline-first.

---

## Caso 2: Restauración del lore de control mental, dos finales en Día 7 y créditos dinámicos

* **Objetivo:** Restaurar la trama original de control mental dentro de **Corporación Elysium**, implementar la bifurcación final del Día 7 hacia dos desenlaces cinematográficos interactivos (`final_corporativo.tscn` y `final_hacker.tscn`) con ilustraciones SVG vectoriales propias (`final_corporativo_iceberg.svg`, `final_hacker_p2p.svg`) y añadir una pantalla de créditos (`creditos.tscn`) que adapte encabezado, acento y cierre según el final elegido.
* **Contexto cargado:** `data/vfs_elysium_base.json`, `scripts/misiones_dia7.gd`, `scripts/cierre_dia.gd`, `scenes/creditos.tscn`, `scripts/creditos.gd`, `scripts/escritorio_os.gd`, `verify_dia7.gd`.
* **Restricciones verificables:**
  * En el Día 7, `cierre_dia.tscn` debe ocultar `boton_continuar` y mostrar exclusivamente `[ BLINDAR Y SELLAR · CORPORATIVO ]` y `[ LIBERAR Y PUBLICAR · HACKER ]`.
  * Cada botón debe apuntar a una escena existente: `res://scenes/final_corporativo.tscn` y `res://scenes/final_hacker.tscn`, y ambas deben desembocar en `res://scenes/creditos.tscn`.
  * Las ilustraciones de cierre deben ser SVG vectoriales ligeros en `assets/` para no penalizar el peso del `.pck` Web.
  * El botón **Créditos** no debe quedar expuesto en el menú principal (se accede al finalizar la campaña).
* **Salida esperada:** Dos escenas cinematográficas interactivas (`scenes/final_corporativo.tscn` + `scripts/final_corporativo.gd` y `scenes/final_hacker.tscn` + `scripts/final_hacker.gd`), sus SVGs (`assets/final_corporativo_iceberg.svg` y `assets/final_hacker_p2p.svg`), `scenes/creditos.tscn` + `scripts/creditos.gd`, y actualización de `cierre_dia.gd`, `misiones_dia7.gd` y `verify_dia7.gd`.
* **Validación (headless/manual):** Ejecución de `verify_dia7.gd` confirmando existencia de ambas escenas finales, botones visibles en `cierre_dia.tscn`, ocultamiento de `boton_continuar`, 14/14 pasos del Día 7 y ausencia de referencias meta; revisión visual en Godot/Web de animaciones *typewriter* y mini-interacciones.
* **Iteración final:** Completado en tres commits encadenados: `984ce47` (lore, bifurcación Día 7 y créditos), `0e5f9c3` (escenas cinematográficas y SVGs) y `2d60542` (retiro del botón **Créditos** del menú principal para mostrarlos solo al finalizar).

---

## Caso 3: Fix de `_base_url` en build Web usando `window.location.origin` (`ApiClient.gd`)

* **Objetivo:** Corregir las peticiones fallidas a `/api/*` en la exportación Web/WASM de Vercel cuando `_base_url` quedaba vacío en tiempo de ejecución, resolviendo dinámicamente el origen del navegador mediante `window.location.origin` sin romper el flujo local de escritorio (`http://localhost:3000`).
* **Contexto cargado:** `scripts/ApiClient.gd` (métodos `_ready()` y `_manejar_fallo()`).
* **Restricciones verificables:**
  * Solo usar `JavaScriptBridge.eval("window.location.origin", true)` cuando `OS.has_feature("web")` sea verdadero y `_base_url.is_empty()`.
  * Recortar espacios y barra final (`strip_edges().trim_suffix("/")`) para evitar URLs con doble barra (`//api/...`).
  * Mantener `http://localhost:3000` únicamente en builds no-Web de depuración.
  * Registrar `push_warning(...)` en fallos de `/api/auth/*` con código HTTP y bandera de error de red para diagnosticar rápido en consola del navegador.
* **Salida esperada:** Diff mínimo en `scripts/ApiClient.gd` (8 líneas añadidas, 1 modificada) sin alterar firmas públicas, colas ni contratos de endpoints.
* **Validación (headless/manual):** Verificación de carga sin errores de parsing en Godot headless y prueba en navegador sobre el despliegue de Vercel (`https://proyecto-quimera.vercel.app`) comprobando que las llamadas a `/api/auth/*` y `/api/session/me` resuelven al origen correcto.
* **Iteración final:** Integrado en commit `23eac7d` (`fix(api): resolver _base_url con window.location.origin en build Web`).

---

## Caso 4: Fix de cierre de sesión / botón Salir en Web evitando carrera con `fetch_me`

* **Objetivo:** Evitar que en la build Web el botón **Salir** intente ejecutar `get_tree().quit()` (inefectivo en navegador) y corregir la condición de carrera en la que, al cerrar sesión y volver a `pantalla_acceso.tscn`, una llamada automática de `fetch_me` / auto-login reabría la sesión recién cerrada.
* **Contexto cargado:** `scripts/menu_principal.gd` (`_on_boton_salir_pressed()`, `_abrir_modal_auth()`, `_on_auth_logout_pressed()`) y `scripts/pantalla_acceso.gd` (`_ready()`).
* **Restricciones verificables:**
  * En Web (`OS.has_feature("web")`), `_on_boton_salir_pressed()` debe ejecutar `api.logout()` si hay sesión activa y regresar a `ESCENA_PANTALLA_ACCESO` en lugar de llamar `get_tree().quit()`.
  * Proteger `_abrir_modal_auth()` y `_on_auth_logout_pressed()` con el flag `transicion_en_curso` y revertirlo si `change_scene_to_file(...) != OK`.
  * Usar una marca temporal en el árbol de escenas (`get_tree().set_meta("skip_auto_login_once", true)`) que `pantalla_acceso.gd` consuma y elimine inmediatamente en `_ready()` para omitir el auto-login únicamente tras un logout explícito.
* **Salida esperada:** Ediciones mínimas en `scripts/menu_principal.gd` y `scripts/pantalla_acceso.gd`, preservando el cierre nativo `get_tree().quit()` en PC/escritorio y el comportamiento de sesión en recargas normales del navegador.
* **Validación (headless/manual):** Revisión manual en exportación Web comprobando los tres flujos (Salir, cambiar de cuenta y Cerrar sesión), verificando que la pantalla permanece en `pantalla_acceso.tscn` sin reautenticación accidental.
* **Iteración final:** Integrado en commit `257c1d5` (`fix(auth): volver a pantalla_acceso al salir/cerrar sesion en Web y evitar carrera con fetch_me`).

---

## Caso 5: Verificación headless automatizada (`verify_dia7.gd` y `verify_persistencia_barras.gd`)

* **Objetivo:** Sustituir pruebas manuales repetitivas en el editor por scripts `SceneTree` ejecutables en modo `--headless` que validen la campaña de Día 7 de extremo a extremo (permisos `root`, anti-bypass por `echo`, 14 pasos, barras, `cierre_dia.tscn`, escenas finales) y la persistencia exacta de barras heredadas (`integridad` / `amenaza`) entre días.
* **Contexto cargado:** `verify_dia7.gd`, `verify_persistencia_barras.gd`, `scripts/shell_linux.gd`, `scripts/misiones_dia7.gd`, `scripts/escritorio_os.gd`, `scripts/cierre_dia.gd`, `scripts/gestor_progreso.gd`.
* **Restricciones verificables:**
  * Ejecutar sin GPU/ventana mediante `SceneTree` y devolver código de salida `0` si `_fallos == 0` o `1` en caso contrario.
  * `verify_dia7.gd` debe verificar explícitamente: aislamiento de PID `7701` (ausente en Día 6, presente en Día 7), permisos `rwx` en `/root`, rechazo de comandos falsos con `echo`, 14/14 pasos válidos, 6 interrupciones del hacker, `alerta_audio=true` en el Paso 9, barras de respaldo `72/65 → 71/67` y visibilidad de ambos botones de final en `cierre_dia.tscn`.
  * `verify_persistencia_barras.gd` debe probar el ciclo completo: `guardar_estado_heredado(92, 32)` → `establecer_dia(4)` → instanciar `escritorio_os.tscn`, salto `79/51` a Día 5 y reinicio de respaldo (`88/38` en Día 4).
* **Salida esperada:** Dos suites ligeras y deterministas en la raíz del proyecto que puedan re-ejecutarse tras cualquier ajuste narrativo, de shell o de persistencia antes de hacer commit.
* **Validación (headless/manual):** Ejecución directa por CLI (`godot --headless --script res://verify_dia7.gd` y `godot --headless --script res://verify_persistencia_barras.gd`), obteniendo `[OK]` en todas las aserciones y salida `=== TODO OK: 0 fallos ===` (código `0`).
* **Iteración final:** Scripts mantenidos y actualizados junto con los cambios de finales (`984ce47`, `0e5f9c3`), sirviendo como compuerta de regresión automatizada previa a cada promoción entre `avance`, `main` y `produccion`.
