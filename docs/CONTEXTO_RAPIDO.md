# CONTEXTO_RAPIDO.md — Índice de Referencia (Proyecto Quimera)

Tabla compacta para ubicar rangos de líneas sin releer archivos completos. Actualizar solo si una función se desplaza de forma significativa.

| Archivo | Función / Sección | Rango de líneas | Notas / Dependencias |
|---|---|---|---|
| `scripts/shell_linux.gd` | Variables (`comandos_extra_handler`, `rutas_protegidas`, `_arch_data`) | `30–32` | Hooks de incidentes, rutas protegidas y catálogo Arch |
| `scripts/shell_linux.gd` | `_init` / `establecer_contexto_directorio` | `35–69` | Contexto inicial (`soporte`, `lab-soporte`) |
| `scripts/shell_linux.gd` | `reiniciar_vfs_aislado` / `_asegurar_archivos_arch_base` | `70–145` | Aísla VFS e inyecta `/etc/os-release`, `/proc/*` |
| `scripts/shell_linux.gd` | `configurar_permisos_dia` | `176–232` | Permisos POSIX por día de campaña |
| `scripts/shell_linux.gd` | Helpers POSIX y VFS (`obtener_nodo`, `listar_hijos`, `_inicializar_vfs`) | `233–498` | Carga JSON (`L370`), respaldo (`L429`), procesos (`L486`) |
| `scripts/shell_linux.gd` | Rutas, lectura y escritura (`normalizar_ruta`, `escribir_archivo`) | `499–811` | Resolución de rutas y mutación de archivos |
| `scripts/shell_linux.gd` | Parser y dispatch (`ejecutar_linea`, `match cmd:`, `_arch_data`, case-sensitive) | `812–1168` | `uname` `6.12.6-arch1-1` (`L1110`), fallback Arch (`L1157`) |
| `scripts/comandos_arch_data.gd` | `ComandosArchData` (prioritarios Sección B + catálogo Sección C + VFS base) | `1–end` | `fastfetch`, `pacman`, `yay`, `elysium-update`/`elysium update`, `lsb_release`, `free`, `df`, `lscpu`, `htop`, ~260+ cmds |
| `scripts/shell_linux.gd` | `_cmd_history`, `_cmd_echo`, `_cmd_cd`, `_cmd_ls`, `_formatear_tam` | `1142–1279` | Navegación y listado |
| `scripts/shell_linux.gd` | `_cmd_cat`, `_cmd_head_tail`, `_cmd_find`, `_cmd_tree` | `1280–1424` | Lectura y exploración de árbol |
| `scripts/shell_linux.gd` | `_cmd_touch`, `_cmd_mkdir`, `_cmd_rm`, `_cmd_cp`, `_cmd_mv` | `1425–1625` | `rm` (`L1496`, `L1517`) y `mv` (`L1573`, `L1598`) validan `rutas_protegidas` |
| `scripts/shell_linux.gd` | `_cmd_grep`, `_cmd_wc`, `_cmd_sort`, `_cmd_uniq`, `_cmd_diff`, `_cmd_cut` | `1626–1993` | Análisis y filtrado de logs |
| `scripts/shell_linux.gd` | `_cmd_strings`, `_cmd_base64`, `_cmd_rot13`, `_cmd_tr`, `_cmd_awk`, `_cmd_hash` | `1994–2336` | Forense y decodificación |
| `scripts/shell_linux.gd` | `_cmd_stat`, `_cmd_file`, `_cmd_exiftool`, `_cmd_ps`, `_cmd_kill` | `2337–2527` | Metadatos y procesos |
| `scripts/shell_linux.gd` | `_cmd_ip`, `_cmd_ping`, `_cmd_traceroute`, `_cmd_nmap`, `_cmd_netstat`, `_cmd_ufw`, `_cmd_iptables`, `_cmd_crontab` | `2528–2627` | Red, firewall y cron |
| `scripts/shell_linux.gd` | `_aplicar_modo_chmod`, `_cmd_chmod`, `_cmd_chown`, `_cmd_test_dia`, `_cmd_test_fin_dia` | `2628–2760` | Permisos y utilidades de test |
| `scripts/autocompletado_terminal.gd` | `reiniciar_estado` / `completar` | `11–194` | Punto de entrada principal del tab-complete |
| `scripts/autocompletado_terminal.gd` | `_completar_comando` / `_completar_ruta` | `195–end` | Autocompletado de comandos y rutas VFS |
| `scripts/fish_input_helper.gd` | `buscar_sugerencia`, `formatear_bbcode_linea` | `1–end` | Autosugerencias ghost-text (historial → comandos) y resaltado sintaxis case-sensitive estilo fish |
| `scripts/app_terminal.gd` | `_construir_ui`, `_actualizar_overlay_fish`, `_formatear_prompt_fish_bbcode` | `85–225`, `307–335` | Overlay fish sobre `LineEdit`, prompt compacto con `~` y `❯`, aceptar con `→`/`End` |
| `scripts/app_archivos.gd` | `RUTA_ICO_BASE` y toolbar Dolphin (`_btn_vista`, `_btn_actualizar`) | `9`, `140–144`, `309`, `319` | Iconos de vista lista/iconos y refrescar |
| `scripts/intro_dia.gd` | `_ir_al_escritorio` | `278–299` | Día 1 enruta a `pantalla_login_so.tscn`; Días 2–7 van directo a `escritorio_os.tscn` |
| `scenes/pantalla_login_so.tscn` / `scripts/pantalla_login_so.gd` | Login SDDM / Plasma sin contraseña (solo Día 1) | `1–end` | Lee `usuario_actual` desde `shell_linux.gd` (`soporte`), transición fade `0.30 s` a `escritorio_os.tscn` |
| `scripts/gestor_snap_ventanas.gd` | `detectar_zona`, `calcular_rect_snap`, `actualizar_preview` | `1–end` | Helper KWin snap magnético (`<= 18 px` izq/der/top) y panel preview translúcido `#3daee9` |
| `scripts/ventana_base.gd` | `_crear_handles_resize`, `_aplicar_snap`, `_on_barra_titulo_gui_input` | `1–end` | Redimensionado libre (izq/der/inf/esq) y snap/despegue automático con restauración `_rect_previo` |
| `scripts/datos_incidentes.gd` | Catálogo / metadatos de incidentes | `1–119` | Datos base de los 4 escenarios |
| `scripts/selector_incidentes.gd` | UI selector (`%ListaIncidentes`) | `1–223` | Carga y selección de incidentes |
| `scripts/incidente_hospital_fs.gd` / `.gd` | VFS y lógica Hospital | `1–1030` / `1–1875` | Usa `shell_linux.gd` + `comandos_extra_handler` |
| `scripts/incidente_empresa_fs.gd` / `.gd` | VFS y lógica Empresa | `1–1204` / `1–1589` | Usa `shell_linux.gd` + `comandos_extra_handler` |
| `scripts/incidente_electrica_fs.gd` / `.gd` | VFS y lógica Eléctrica | `1–1332` / `1–1781` | Usa `shell_linux.gd` + `comandos_extra_handler` |
| `scripts/incidente_aeroespacial_fs.gd` / `.gd` | VFS y lógica Aeroespacial | `1–1242` / `1–1626` | Usa `shell_linux.gd` + `comandos_extra_handler` |
