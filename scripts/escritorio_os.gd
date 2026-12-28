class_name EscritorioOS
extends Control

signal dia_cambiado(nuevo_dia: int)
signal aplicacion_solicitada(id_app: String)
signal permiso_denegado(id_app: String)
signal menu_inicio_pulsado
signal secuencia_reproducida_solicitada(dia: int)
signal exportar_bitacora_solicitada(dia: int)

@export_range(1, 30, 1) var dia_actual: int = 1
@export var usuario_actual: String = "ALFA-7"
@export var rol_actual: String = "Soporte"
@export var nivel_actual: int = 1
@export var modo_prueba_sin_restricciones: bool = false

const VentanaBaseScript = preload("res://scripts/ventana_base.gd")
const DispositivoHelperScript: GDScript = preload("res://scripts/dispositivo_helper.gd")
const ShellLinuxScript = preload("res://scripts/shell_linux.gd")
const AppTerminalScript = preload("res://scripts/app_terminal.gd")
const AppArchivosScript = preload("res://scripts/app_archivos.gd")
const MisionesDia1Script = preload("res://scripts/misiones_dia1.gd")
const MisionesDia2Script = preload("res://scripts/misiones_dia2.gd")
const MisionesDia3Script = preload("res://scripts/misiones_dia3.gd")
const MisionesDia4Script = preload("res://scripts/misiones_dia4.gd")
const MisionesDia5Script = preload("res://scripts/misiones_dia5.gd")
const MisionesDia6Script = preload("res://scripts/misiones_dia6.gd")
const MisionesDia7Script = preload("res://scripts/misiones_dia7.gd")
const FUENTE_MONO: FontFile = preload("res://assets/fonts/JetBrainsMono-VariableFont_wght.ttf")
const ESCENA_VENTANA_BASE: PackedScene = preload("res://scenes/ventana_base.tscn")
const ESCENA_CIERRE_DIA: String = "res://scenes/cierre_dia.tscn"
const ESCENA_MENU_PRINCIPAL: String = "res://scenes/menu_principal.tscn"
const RUTA_AUDIO_ALERTA_INTRUSO: String = "res://assets/audio/alerta_intruso.wav"

const NOMBRES_DIAS_ES: Array[String] = [
	"Domingo", "Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado"
]
const NOMBRES_MESES_ES: Array[String] = [
	"", "Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio",
	"Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"
]
const DESCRIPCIONES_DIA: Dictionary = {
	1: "Introducción y Diagnóstico",
	2: "Infiltración y Vectores",
	3: "Análisis Forense",
	4: "Criptografía y Ofuscación",
	5: "El Traidor Interno",
	6: "Contención Avanzada",
	7: "La Verdad de Quimera",
}
# Velocidad base (%/seg) a la que sube Amenaza y baja Integridad en simultáneo por día (curva de 7 días).
const VELOCIDAD_AMENAZA_POR_DIA: Dictionary = {
	1: 0.0,
	2: 0.08,
	3: 0.12,
	4: 0.18,
	5: 0.25,
	6: 0.35,
	7: 0.25,
}

const CATALOGO_APPS: Array[Dictionary] = [
	{
		"id": "terminal",
		"nombre": "Terminal (Konsole)",
		"descripcion": "Consola Linux interactiva del sistema",
		"icono": "res://assets/icons/terminal.svg",
		"restringida_dia1": false,
	},
	{
		"id": "archivos",
		"nombre": "Archivos (Dolphin)",
		"descripcion": "Explorador del sistema de archivos /home/soporte",
		"icono": "res://assets/icons/archivos.svg",
		"restringida_dia1": false,
	},
	{
		"id": "movihistoria",
		"nombre": "MoviHistoria v2.0",
		"descripcion": "Registro forense, requerimientos y secuencia de eventos",
		"icono": "res://assets/icons/movihistoria.svg",
		"restringida_dia1": false,
	},
	{
		"id": "bitacora",
		"nombre": "Bitácora de Incidentes",
		"descripcion": "Notas técnicas y evidencias registradas",
		"icono": "res://assets/icons/bitacora.svg",
		"restringida_dia1": false,
	},
	{
		"id": "escaner_red",
		"nombre": "Escáner de Red",
		"descripcion": "Inspección de puertos y hosts en SEC7-LAN",
		"icono": "res://assets/icons/escaner_red.svg",
		"restringida_dia1": true,
	},
	{
		"id": "cripto",
		"nombre": "Cripto-Herramientas",
		"descripcion": "Decodificación Base64, ROT13 y verificación de hashes",
		"icono": "res://assets/icons/cripto.svg",
		"restringida_dia1": true,
	},
	{
		"id": "seguridad",
		"nombre": "Centro Seguridad Quimera",
		"descripcion": "Contención de amenazas, firewall e integridad",
		"icono": "res://assets/icons/seguridad.svg",
		"restringida_dia1": true,
	},
	{
		"id": "papelera",
		"nombre": "Papelera de Reciclaje",
		"descripcion": "Archivos eliminados y elementos recuperables",
		"icono": "res://assets/icons/papelera.svg",
		"restringida_dia1": false,
	},
]

@onready var logo_elysium: Label = %LogoElysium
@onready var reloj_estado: Label = %RelojEstado
@onready var telemetria_barra: Label = %TelemetriaBarra
@onready var usuario_nivel: Label = %UsuarioNivel
@onready var area_central: Control = %AreaCentral
@onready var capa_ventanas: Control = %CapaVentanas
@onready var ventana_movihistoria: VentanaBaseScript = %VentanaMoviHistoria
@onready var titulo_requerimientos: Label = %TituloRequerimientos
@onready var estado_operaciones: Label = %EstadoOperaciones
@onready var lista_requerimientos: VBoxContainer = %ListaRequerimientos
@onready var panel_estado_barras: VBoxContainer = %PanelEstadoBarras
@onready var etiqueta_integridad: Label = %EtiquetaIntegridad
@onready var barra_integridad: ProgressBar = %BarraIntegridad
@onready var etiqueta_amenaza: Label = %EtiquetaAmenaza
@onready var barra_amenaza: ProgressBar = %BarraAmenaza
@onready var boton_inicio_e: Button = %BotonInicioE
@onready var barra_tareas: HBoxContainer = %BarraTareas
@onready var toast_alerta: Label = %TextoAlertaToast
@onready var timer_reloj: Timer = %TimerReloj
@onready var audio_alerta_intruso: AudioStreamPlayer = %AudioAlertaIntruso

@onready var panel_lanzador: PanelContainer = %PanelLanzador
@onready var campo_buscar_apps: LineEdit = %CampoBuscarApps
@onready var lista_apps_lanzador: VBoxContainer = %ListaAppsLanzador
@onready var lbl_kde_usuario_rol: Label = %LblKdeUsuarioRol
@onready var lbl_kde_dia: Label = %LblKdeDia
@onready var lbl_kde_estado: Label = %LblKdeEstado
@onready var btn_kde_reanudar: Button = %BtnKdeReanudar
@onready var btn_kde_guardar: Button = %BtnKdeGuardar
@onready var btn_kde_guardar_cerrar: Button = %BtnKdeGuardarCerrar
@onready var btn_kde_cerrar_sin_guardar: Button = %BtnKdeCerrarSinGuardar

@onready var icono_terminal: Button = %IconoTerminal
@onready var icono_archivos: Button = %IconoArchivos
@onready var icono_papelera: Button = %IconoPapelera

@onready var btn_dia_1: Button = %BtnDia1
@onready var btn_dia_2: Button = %BtnDia2
@onready var btn_dia_3: Button = %BtnDia3
@onready var btn_dia_4: Button = %BtnDia4
@onready var btn_dia_5: Button = %BtnDia5
@onready var btn_dia_6: Button = %BtnDia6
@onready var btn_dia_7: Button = %BtnDia7
@onready var btn_exportar: Button = %BtnExportarBitacora
@onready var btn_reproducir: Button = %BtnReproducirSecuencia
@onready var dock_terminal: Button = %DockTerminal
@onready var dock_archivos: Button = %DockArchivos
@onready var dock_movihistoria: Button = %DockMoviHistoria
@onready var dock_escaner: Button = %DockEscaner
@onready var dock_bitacora: Button = %DockBitacora
@onready var dock_seguridad: Button = %DockSeguridad
@onready var dock_cripto: Button = %DockCripto
@onready var pager_1: Button = %BtnPager1
@onready var pager_2: Button = %BtnPager2

var _estilo_icono_normal: StyleBoxFlat = null
var _estilo_icono_activo: StyleBoxFlat = null
var _estilo_dia_normal: StyleBoxFlat = null
var _estilo_dia_activo: StyleBoxFlat = null
var _estilo_dock_normal: StyleBoxFlat = null
var _estilo_dock_minimizada: StyleBoxFlat = null
var _estilo_dock_activo: StyleBoxFlat = null
var _estilo_lanzador_item: StyleBoxFlat = null
const CONFIG_DIAS: Dictionary = {
	3: {
		"tipo_msg_default": "broadcast",
		"toast_alerta": "[!] Interrupción del intruso en NODE-S7 (Amenaza: %d%% | Integridad: %d%%)",
		"toast_completo": "[OK] Evidencia forense Día 3 asegurada — Listo para finalizar",
	},
	4: {
		"tipo_msg_default": "broadcast",
		"toast_alerta": "[!] Interrupción del intruso en NODE-S7 (Amenaza: %d%% | Integridad: %d%%)",
		"toast_completo": "[OK] Auditoría criptográfica Día 4 completada — Listo para finalizar",
	},
	5: {
		"tipo_msg_default": "pts",
		"toast_alerta": "[!] Interrupción del intruso en NODE-S7 (Amenaza: %d%% | Integridad: %d%%)",
		"toast_completo": "[OK] Expediente interno Día 5 completado — Listo para finalizar",
	},
	6: {
		"tipo_msg_default": "pts",
		"toast_alerta": "[!] Interrupción del intruso en NODE-S7 (Amenaza: %d%% | Integridad: %d%%)",
		"toast_completo": "[OK] Contención Día 6 completada — Listo para finalizar",
	},
	7: {
		"tipo_msg_default": "pts",
		"toast_alerta": "[!] Interrupción en NODE-S7 (Amenaza: %d%% | Integridad: %d%%)",
		"toast_completo": "[OK] Expediente maestro del Día 7 completado — Listo para sellar la semana",
	},
}

var _estilo_lanzador_hover: StyleBoxFlat = null
var _estilo_badge_restringido: StyleBoxFlat = null
var _estilo_badge_pend: StyleBoxFlat = null
var _estilo_badge_hecho: StyleBoxFlat = null

var shell_vfs: ShellLinuxScript = null
var _misiones_dia1: MisionesDia1Script = null
var _misiones_dia2: MisionesDia2Script = null
var _misiones_dia3: MisionesDia3Script = null
var _misiones_dia4: MisionesDia4Script = null
var _misiones_dia5: MisionesDia5Script = null
var _misiones_dia6: MisionesDia6Script = null
var _misiones_dia7: MisionesDia7Script = null
var _tarjetas_eventos_orig: Array[Control] = []
var _tarjetas_dia1: Dictionary = {}
var _tarjetas_dia2: Dictionary = {}
var _tarjetas_dia3: Dictionary = {}
var _tarjetas_dia4: Dictionary = {}
var _tarjetas_dia5: Dictionary = {}
var _tarjetas_dia6: Dictionary = {}
var _tarjetas_dia7: Dictionary = {}
var _banner_dia1_completo: PanelContainer = null
var _btn_finalizar_dia1: Button = null
var _banner_alerta_dia2: PanelContainer = null
var _banner_dia2_completo: PanelContainer = null
var _btn_finalizar_dia2: Button = null
var _banner_dia3_completo: PanelContainer = null
var _btn_finalizar_dia3: Button = null
var _banner_dia4_completo: PanelContainer = null
var _btn_finalizar_dia4: Button = null
var _banner_dia5_completo: PanelContainer = null
var _btn_finalizar_dia5: Button = null
var _banner_dia6_completo: PanelContainer = null
var _btn_finalizar_dia6: Button = null
var _banner_dia7_completo: PanelContainer = null
var _btn_finalizar_dia7: Button = null
var _dia2_inicializado: bool = false
var _dia3_inicializado: bool = false
var _dia4_inicializado: bool = false
var _dia5_inicializado: bool = false
var _dia6_inicializado: bool = false
var _dia7_inicializado: bool = false
var _overlay_modal_intrusion: ColorRect = null
var _panel_modal_intrusion: PanelContainer = null
var _estilo_borde_modal_intrusion: StyleBoxFlat = null
var _btn_iniciar_contencion: Button = null
var _tween_pulso_alerta: Tween = null
var _cola_mensajes_hacker: Array[Dictionary] = []
var _historial_mensajes_hacker: Array[Dictionary] = []
var integridad_actual: int = 100
var amenaza_actual: int = 0
var _integridad_float: float = 100.0
var _amenaza_float: float = 0.0
var _estilo_integridad_fill: StyleBoxFlat = null
var _estilo_amenaza_fill: StyleBoxFlat = null
var _app_terminal: AppTerminalScript = null
var _app_archivos: AppArchivosScript = null
var _ventanas_apps: Dictionary = {}
var _estado_ventanas: Dictionary = {"movihistoria": "activa"}
var _escritorio_actual: int = 1
var _escritorio_por_app: Dictionary = {"movihistoria": 1}
var _indicadores_dock: Dictionary = {}
var _apps_filtradas: Array[Dictionary] = []
var _offset_cascada: int = 0
var _en_pausa: bool = false


func _ready() -> void:
	shell_vfs = ShellLinuxScript.new("soporte", "elysium-s7-node01", "/home/soporte")
	shell_vfs.comandos_dev_habilitados = _es_usuario_admin()
	shell_vfs.configurar_permisos_dia(dia_actual, modo_prueba_sin_restricciones)
	_misiones_dia1 = MisionesDia1Script.new()
	_misiones_dia2 = MisionesDia2Script.new()
	_misiones_dia3 = MisionesDia3Script.new()
	_misiones_dia4 = MisionesDia4Script.new()
	_misiones_dia5 = MisionesDia5Script.new()
	_misiones_dia6 = MisionesDia6Script.new()
	_misiones_dia7 = MisionesDia7Script.new()
	_preparar_estilos_dinamicos()
	_preparar_indicadores_dock()
	_preparar_misiones_dia1_ui()
	_preparar_misiones_dia2_ui()
	_preparar_misiones_dia3_ui()
	_preparar_misiones_dia4_ui()
	_preparar_misiones_dia5_ui()
	_preparar_misiones_dia6_ui()
	_preparar_misiones_dia7_ui()
	_preparar_modal_intrusion_ui()
	if is_instance_valid(ventana_movihistoria):
		_ventanas_apps["movihistoria"] = ventana_movihistoria
	dia_cambiado.connect(_on_dia_cambiado)
	if is_instance_valid(boton_inicio_e):
		boton_inicio_e.pressed.connect(func() -> void:
			alternar_lanzador()
			menu_inicio_pulsado.emit()
		)
	_conectar_iconos()
	_conectar_controles_ventana()
	_conectar_dock()
	_conectar_lanzador()
	_aplicar_ergonomia_movil()
	_refrescar_dock_estados()
	if is_instance_valid(timer_reloj):
		timer_reloj.timeout.connect(_actualizar_reloj)
		timer_reloj.start()
	_actualizar_reloj()
	if get_tree() != null and get_tree().has_meta("dia_campana"):
		dia_actual = maxi(1, int(get_tree().get_meta("dia_campana")))
	elif has_node("/root/GestorProgreso"):
		dia_actual = maxi(1, int(GestorProgreso.dia_actual))
	if has_node("/root/GestorProgreso"):
		GestorProgreso.establecer_dia(dia_actual)
	if get_tree() != null:
		get_tree().set_meta("dia_campana", dia_actual)
	aplicar_permisos_dia(dia_actual)


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var ev_key: InputEventKey = event as InputEventKey
		if ev_key.pressed and not ev_key.echo:
			if ev_key.keycode == KEY_ESCAPE and is_instance_valid(panel_lanzador) and panel_lanzador.visible:
				cerrar_lanzador()
				get_viewport().set_input_as_handled()
				return
			if ev_key.ctrl_pressed and ev_key.keycode == KEY_SPACE:
				alternar_lanzador()
				get_viewport().set_input_as_handled()
				return
			if ev_key.ctrl_pressed and ev_key.keycode == KEY_1:
				_marcar_pager(1)
				get_viewport().set_input_as_handled()
				return
			if ev_key.ctrl_pressed and ev_key.keycode == KEY_2:
				_marcar_pager(2)
				get_viewport().set_input_as_handled()
				return
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and is_instance_valid(panel_lanzador) and panel_lanzador.visible:
			var en_panel: bool = panel_lanzador.get_global_rect().has_point(mb.global_position)
			var en_boton_e: bool = is_instance_valid(boton_inicio_e) and boton_inicio_e.get_global_rect().has_point(mb.global_position)
			if not en_panel and not en_boton_e:
				cerrar_lanzador()


func _preparar_estilos_dinamicos() -> void:
	_estilo_icono_normal = _crear_box(Color(0.059, 0.118, 0.165, 0.74), Color(0.165, 0.290, 0.369, 0.85), 1, 8, 10, 8)
	_estilo_icono_activo = _crear_box(Color(0.078, 0.235, 0.259, 0.90), Color(0.133, 0.827, 0.651, 0.98), 2, 8, 10, 8)
	_estilo_dia_normal = _crear_box(Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), 0, 4, 8, 4)
	_estilo_dia_activo = _crear_box(Color(0.094, 0.302, 0.353, 0.72), Color(0.220, 0.741, 0.973, 0.92), 1, 4, 8, 4)
	_estilo_dock_normal = _crear_box(Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), 0, 6, 4, 4)
	_estilo_dock_minimizada = _crear_box(Color(0.075, 0.180, 0.235, 0.60), Color(0.220, 0.741, 0.973, 0.65), 1, 6, 4, 4)
	_estilo_dock_activo = _crear_box(Color(0.094, 0.282, 0.298, 0.86), Color(0.133, 0.827, 0.651, 0.96), 1, 6, 4, 4)
	_estilo_lanzador_item = _crear_box(Color(0.071, 0.133, 0.184, 0.76), Color(0.165, 0.310, 0.400, 0.60), 1, 6, 10, 7)
	_estilo_lanzador_hover = _crear_box(Color(0.098, 0.275, 0.298, 0.90), Color(0.133, 0.827, 0.651, 0.95), 1, 6, 10, 7)
	_estilo_badge_restringido = _crear_box(Color(0.310, 0.102, 0.125, 0.90), Color(0.937, 0.373, 0.404, 0.92), 1, 3, 6, 2)
	_estilo_integridad_fill = _crear_box(Color(0.133, 0.827, 0.651, 0.95), Color(0.133, 0.827, 0.651, 1.0), 0, 3, 0, 0)
	_estilo_amenaza_fill = _crear_box(Color(0.133, 0.827, 0.651, 0.95), Color(0.133, 0.827, 0.651, 1.0), 0, 3, 0, 0)
	if is_instance_valid(barra_integridad):
		barra_integridad.add_theme_stylebox_override("fill", _estilo_integridad_fill)
	if is_instance_valid(barra_amenaza):
		barra_amenaza.add_theme_stylebox_override("fill", _estilo_amenaza_fill)


func _preparar_indicadores_dock() -> void:
	var mapa_dock: Dictionary = _mapa_iconos_dock()
	for id_app: String in mapa_dock.keys():
		var btn: Button = mapa_dock[id_app] as Button
		if not is_instance_valid(btn):
			continue
		var ind: ColorRect = ColorRect.new()
		ind.name = "IndicadorEstado"
		ind.anchor_left = 0.5
		ind.anchor_right = 0.5
		ind.anchor_top = 1.0
		ind.anchor_bottom = 1.0
		ind.offset_left = -10.0
		ind.offset_right = 10.0
		ind.offset_top = -3.0
		ind.offset_bottom = -1.0
		ind.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ind.color = Color(0.0, 0.0, 0.0, 0.0)
		btn.add_child(ind)
		_indicadores_dock[id_app] = ind


func _crear_box(bg: Color, borde: Color, ancho: int, radio: int, pad_x: int = 0, pad_y: int = 0) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = borde
	sb.set_border_width_all(ancho)
	sb.set_corner_radius_all(radio)
	sb.content_margin_left = float(pad_x)
	sb.content_margin_right = float(pad_x)
	sb.content_margin_top = float(pad_y)
	sb.content_margin_bottom = float(pad_y)
	return sb


func _conectar_iconos() -> void:
	var mapa: Dictionary = _mapa_iconos_escritorio()
	for id_app: String in mapa.keys():
		var btn: Button = mapa[id_app] as Button
		if is_instance_valid(btn):
			btn.pressed.connect(func() -> void: abrir_aplicacion(id_app))


func _mapa_iconos_escritorio() -> Dictionary:
	return {
		"terminal": icono_terminal,
		"archivos": icono_archivos,
		"papelera": icono_papelera,
	}


func _mapa_iconos_dock() -> Dictionary:
	return {
		"terminal": dock_terminal,
		"archivos": dock_archivos,
		"movihistoria": dock_movihistoria,
		"escaner_red": dock_escaner,
		"bitacora": dock_bitacora,
		"seguridad": dock_seguridad,
		"cripto": dock_cripto,
	}


func _conectar_controles_ventana() -> void:
	var dias_btns: Array[Button] = [btn_dia_1, btn_dia_2, btn_dia_3, btn_dia_4, btn_dia_5, btn_dia_6, btn_dia_7]
	for idx: int in range(dias_btns.size()):
		var btn: Button = dias_btns[idx]
		var numero_dia: int = idx + 1
		if is_instance_valid(btn):
			btn.pressed.connect(func() -> void: establecer_dia(numero_dia))
	if is_instance_valid(btn_exportar):
		btn_exportar.pressed.connect(func() -> void: exportar_bitacora_solicitada.emit(dia_actual))
	if is_instance_valid(btn_reproducir):
		btn_reproducir.pressed.connect(func() -> void: secuencia_reproducida_solicitada.emit(dia_actual))
	if is_instance_valid(ventana_movihistoria):
		ventana_movihistoria.enfocada.connect(_on_ventana_enfocada)
		ventana_movihistoria.minimizada.connect(_on_ventana_minimizada)
		ventana_movihistoria.cerrada.connect(_on_ventana_cerrada)


func _conectar_dock() -> void:
	var mapa_dock: Dictionary = _mapa_iconos_dock()
	for id_app: String in mapa_dock.keys():
		var btn: Button = mapa_dock[id_app] as Button
		if is_instance_valid(btn):
			btn.pressed.connect(func() -> void: abrir_aplicacion(id_app))
	if is_instance_valid(pager_1):
		pager_1.pressed.connect(func() -> void: _marcar_pager(1))
	if is_instance_valid(pager_2):
		pager_2.pressed.connect(func() -> void: _marcar_pager(2))


func _conectar_lanzador() -> void:
	if is_instance_valid(campo_buscar_apps):
		campo_buscar_apps.text_changed.connect(_poblar_lanzador)
		campo_buscar_apps.text_submitted.connect(_on_buscar_apps_submitted)
	if is_instance_valid(btn_kde_reanudar):
		btn_kde_reanudar.pressed.connect(cerrar_lanzador)
	if is_instance_valid(btn_kde_guardar):
		btn_kde_guardar.pressed.connect(func() -> void: guardar_partida_actual(true))
	if is_instance_valid(btn_kde_guardar_cerrar):
		btn_kde_guardar_cerrar.pressed.connect(guardar_y_cerrar)
	if is_instance_valid(btn_kde_cerrar_sin_guardar):
		btn_kde_cerrar_sin_guardar.pressed.connect(cerrar_sin_guardar)
	_poblar_lanzador("")


func _aplicar_ergonomia_movil() -> void:
	if not DispositivoHelperScript.es_movil():
		return
	var tam_tactil: Vector2 = Vector2(44.0, 44.0)
	var botones_dock: Array[Button] = [
		boton_inicio_e,
		pager_1,
		pager_2,
		dock_terminal,
		dock_archivos,
		dock_movihistoria,
		dock_escaner,
		dock_bitacora,
		dock_seguridad,
		dock_cripto,
	]
	for btn: Button in botones_dock:
		if is_instance_valid(btn):
			btn.custom_minimum_size = Vector2(maxf(btn.custom_minimum_size.x, tam_tactil.x), maxf(btn.custom_minimum_size.y, tam_tactil.y))
			btn.tooltip_text = ""

	var franja_inferior: Control = get_node_or_null("LayoutPrincipal/FranjaInferior") as Control
	if is_instance_valid(franja_inferior):
		franja_inferior.custom_minimum_size = Vector2(franja_inferior.custom_minimum_size.x, maxf(franja_inferior.custom_minimum_size.y, 68.0))
	var dock_inferior: Control = get_node_or_null("%DockInferior") as Control
	if is_instance_valid(dock_inferior):
		dock_inferior.offset_top = minf(dock_inferior.offset_top, -61.0)
		dock_inferior.grow_horizontal = Control.GROW_DIRECTION_BOTH

	var barra_superior: Node = get_node_or_null("LayoutPrincipal/BarraSuperior")
	if barra_superior != null:
		_ajustar_barra_superior_movil(barra_superior, tam_tactil)

	var botones_sidebar: Array[Button] = [
		btn_dia_1, btn_dia_2, btn_dia_3, btn_dia_4, btn_dia_5, btn_dia_6, btn_dia_7,
		btn_exportar, btn_reproducir,
		btn_kde_reanudar, btn_kde_guardar, btn_kde_guardar_cerrar, btn_kde_cerrar_sin_guardar,
	]
	for btn_s: Button in botones_sidebar:
		if is_instance_valid(btn_s):
			btn_s.custom_minimum_size = Vector2(btn_s.custom_minimum_size.x, maxf(btn_s.custom_minimum_size.y, tam_tactil.y))
			btn_s.tooltip_text = ""


func _ajustar_barra_superior_movil(nodo: Node, tam_tactil: Vector2) -> void:
	if nodo is Control:
		var ctrl: Control = nodo as Control
		if not ctrl.tooltip_text.is_empty():
			ctrl.tooltip_text = ""
	if nodo is BaseButton:
		var bb: BaseButton = nodo as BaseButton
		bb.custom_minimum_size = Vector2(maxf(bb.custom_minimum_size.x, tam_tactil.x), maxf(bb.custom_minimum_size.y, tam_tactil.y))
	for hijo: Node in nodo.get_children():
		_ajustar_barra_superior_movil(hijo, tam_tactil)


func _on_buscar_apps_submitted(_texto: String) -> void:
	if _apps_filtradas.is_empty():
		return
	abrir_aplicacion(str(_apps_filtradas[0].get("id", "")))


func alternar_lanzador() -> void:
	if not is_instance_valid(panel_lanzador):
		return
	if panel_lanzador.visible:
		cerrar_lanzador()
	else:
		abrir_lanzador()


func abrir_lanzador() -> void:
	if not is_instance_valid(panel_lanzador):
		return
	_en_pausa = true
	_actualizar_cabecera_menu_kde()
	panel_lanzador.visible = true
	panel_lanzador.move_to_front()
	if is_instance_valid(campo_buscar_apps):
		campo_buscar_apps.text = ""
		_poblar_lanzador("")
		campo_buscar_apps.grab_focus()


func cerrar_lanzador() -> void:
	_en_pausa = false
	if is_instance_valid(panel_lanzador):
		panel_lanzador.visible = false


func _actualizar_cabecera_menu_kde() -> void:
	if is_instance_valid(lbl_kde_usuario_rol):
		lbl_kde_usuario_rol.text = "%s · Nivel %d · %s" % [usuario_actual, nivel_actual, rol_actual]
	if is_instance_valid(lbl_kde_dia):
		lbl_kde_dia.text = "Día %d / 7" % clampi(dia_actual, 1, 7)
	if is_instance_valid(lbl_kde_estado):
		lbl_kde_estado.text = "INT %d%% | AME %d%%" % [integridad_actual, amenaza_actual]


func _recopilar_pasos_completados() -> Dictionary:
	var pasos: Dictionary = {}
	var mapa_misiones: Dictionary = {
		"dia1": _misiones_dia1,
		"dia2": _misiones_dia2,
		"dia3": _misiones_dia3,
		"dia4": _misiones_dia4,
		"dia5": _misiones_dia5,
		"dia6": _misiones_dia6,
		"dia7": _misiones_dia7,
	}
	for clave: String in mapa_misiones.keys():
		var m: Object = mapa_misiones[clave] as Object
		if m != null and m.has_method("obtener_resumen"):
			var res: Dictionary = m.call("obtener_resumen") as Dictionary
			var estado_p: Variant = res.get("pasos", {})
			if estado_p is Dictionary:
				pasos[clave] = (estado_p as Dictionary).duplicate(true)
	return pasos


func guardar_partida_actual(mostrar_toast: bool = true) -> Error:
	var err: Error = OK
	var gp: Node = get_node_or_null("/root/GestorProgreso")
	var pasos: Dictionary = _recopilar_pasos_completados()
	if gp != null:
		if gp.has_method("guardar_partida_json"):
			err = int(gp.call("guardar_partida_json", dia_actual, pasos, integridad_actual, amenaza_actual)) as Error
		else:
			if gp.has_method("establecer_dia"):
				gp.call("establecer_dia", dia_actual)
			if gp.has_method("guardar_estado_heredado"):
				gp.call("guardar_estado_heredado", integridad_actual, amenaza_actual)
			if gp.has_method("guardar_progreso"):
				err = int(gp.call("guardar_progreso")) as Error
	if mostrar_toast and is_instance_valid(toast_alerta):
		toast_alerta.text = "[OK] Partida guardada" if err == OK else "[!] Error al guardar partida"
	return err


func guardar_y_cerrar() -> void:
	guardar_partida_actual(false)
	cerrar_lanzador()
	if get_tree() != null:
		get_tree().change_scene_to_file(ESCENA_MENU_PRINCIPAL)


func cerrar_sin_guardar() -> void:
	cerrar_lanzador()
	if get_tree() != null:
		get_tree().change_scene_to_file(ESCENA_MENU_PRINCIPAL)


func _poblar_lanzador(filtro_raw: String) -> void:
	if not is_instance_valid(lista_apps_lanzador):
		return
	for hijo: Node in lista_apps_lanzador.get_children():
		hijo.queue_free()
	_apps_filtradas.clear()

	var filtro: String = filtro_raw.strip_edges().to_lower()
	for app: Dictionary in CATALOGO_APPS:
		var nombre: String = str(app.get("nombre", ""))
		var desc: String = str(app.get("descripcion", ""))
		if filtro.is_empty() or nombre.to_lower().contains(filtro) or desc.to_lower().contains(filtro):
			_apps_filtradas.append(app)
			lista_apps_lanzador.add_child(_crear_fila_lanzador(app))

	if _apps_filtradas.is_empty():
		var vacio: Label = Label.new()
		vacio.text = "Sin coincidencias para \"%s\"" % filtro_raw.strip_edges()
		vacio.add_theme_color_override("font_color", Color(0.58, 0.72, 0.80, 0.85))
		vacio.add_theme_font_size_override("font_size", 11)
		lista_apps_lanzador.add_child(vacio)


func _crear_fila_lanzador(app: Dictionary) -> Button:
	var id_app: String = str(app.get("id", ""))
	var restringida: bool = not es_app_permitida(id_app)

	var btn: Button = Button.new()
	btn.custom_minimum_size = Vector2(0, 48)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_stylebox_override("normal", _estilo_lanzador_item)
	btn.add_theme_stylebox_override("hover", _estilo_lanzador_hover)
	btn.add_theme_stylebox_override("pressed", _estilo_lanzador_hover)
	btn.pressed.connect(func() -> void: abrir_aplicacion(id_app))

	var fila: HBoxContainer = HBoxContainer.new()
	fila.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fila.offset_left = 10.0
	fila.offset_right = -10.0
	fila.offset_top = 4.0
	fila.offset_bottom = -4.0
	fila.add_theme_constant_override("separation", 10)
	fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(fila)

	var ico: TextureRect = TextureRect.new()
	ico.custom_minimum_size = Vector2(28, 28)
	ico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ico.texture = load(str(app.get("icono", ""))) as Texture2D
	if restringida:
		ico.modulate = Color(0.65, 0.70, 0.75, 0.65)
	fila.add_child(ico)

	var textos: VBoxContainer = VBoxContainer.new()
	textos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	textos.alignment = BoxContainer.ALIGNMENT_CENTER
	textos.add_theme_constant_override("separation", 1)
	textos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_child(textos)

	var lbl_nom: Label = Label.new()
	lbl_nom.text = str(app.get("nombre", id_app))
	lbl_nom.add_theme_font_size_override("font_size", 12)
	lbl_nom.add_theme_color_override("font_color", Color(0.65, 0.74, 0.80, 0.85) if restringida else Color(0.92, 0.97, 1.0, 1.0))
	lbl_nom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	textos.add_child(lbl_nom)

	var lbl_desc: Label = Label.new()
	lbl_desc.text = str(app.get("descripcion", ""))
	lbl_desc.add_theme_font_size_override("font_size", 11)
	lbl_desc.add_theme_color_override("font_color", Color(0.56, 0.70, 0.78, 0.90))
	lbl_desc.clip_text = true
	lbl_desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	textos.add_child(lbl_desc)

	if restringida:
		var badge: PanelContainer = PanelContainer.new()
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_theme_stylebox_override("panel", _estilo_badge_restringido)
		var lbl_b: Label = Label.new()
		lbl_b.text = "[ RESTRINGIDO ]"
		lbl_b.add_theme_font_size_override("font_size", 11)
		lbl_b.add_theme_color_override("font_color", Color(0.984, 0.561, 0.584, 1.0))
		lbl_b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_child(lbl_b)
		fila.add_child(badge)

	return btn


func _obtener_datos_app(id_app: String) -> Dictionary:
	for app: Dictionary in CATALOGO_APPS:
		if str(app.get("id", "")) == id_app:
			return app
	return {}


func es_app_permitida(id_app: String) -> bool:
	if modo_prueba_sin_restricciones:
		return true
	var datos: Dictionary = _obtener_datos_app(id_app)
	if datos.is_empty():
		return true
	if bool(datos.get("restringida_dia1", false)) and dia_actual < 2:
		return false
	return true


func abrir_aplicacion(id_app: String) -> void:
	if id_app.is_empty():
		return
	cerrar_lanzador()
	var datos: Dictionary = _obtener_datos_app(id_app)
	var nombre_app: String = str(datos.get("nombre", id_app))
	if not es_app_permitida(id_app):
		if is_instance_valid(toast_alerta):
			toast_alerta.text = "[!] Permiso denegado: %s requiere Día 2+" % nombre_app
		permiso_denegado.emit(id_app)
		return

	var mapa_escritorio: Dictionary = _mapa_iconos_escritorio()
	for clave: String in mapa_escritorio.keys():
		var btn: Button = mapa_escritorio[clave] as Button
		if is_instance_valid(btn):
			btn.add_theme_stylebox_override("normal", _estilo_icono_activo if clave == id_app else _estilo_icono_normal)

	var escritorio_app: int = int(_escritorio_por_app.get(id_app, _escritorio_actual))
	if not _escritorio_por_app.has(id_app) or str(_estado_ventanas.get(id_app, "cerrada")) == "cerrada":
		escritorio_app = _escritorio_actual
		_escritorio_por_app[id_app] = escritorio_app
	elif escritorio_app != _escritorio_actual:
		_marcar_pager(escritorio_app)

	var ventana: VentanaBaseScript = _obtener_o_crear_ventana(id_app, datos)
	if is_instance_valid(ventana):
		if ventana.visible:
			ventana.traer_al_frente()
		else:
			ventana.abrir_o_restaurar()
	_actualizar_tooltips_pager()
	aplicacion_solicitada.emit(id_app)


func _obtener_o_crear_ventana(id_app: String, datos: Dictionary) -> VentanaBaseScript:
	if _ventanas_apps.has(id_app) and is_instance_valid(_ventanas_apps[id_app]):
		return _ventanas_apps[id_app] as VentanaBaseScript
	if not is_instance_valid(capa_ventanas):
		return null
	var win: VentanaBaseScript = ESCENA_VENTANA_BASE.instantiate() as VentanaBaseScript
	win.id_ventana = id_app
	win.titulo_ventana = "[ %s ] — Corporación Elysium // Sector Siete" % str(datos.get("nombre", id_app))
	win.tamano_minimo_ventana = Vector2(420, 260)

	var lbl_t: Label = win.find_child("TituloWin", true, false) as Label
	if lbl_t != null:
		lbl_t.text = win.titulo_ventana
	var ico_w: TextureRect = win.find_child("IconoWin", true, false) as TextureRect
	if ico_w != null and not str(datos.get("icono", "")).is_empty():
		ico_w.texture = load(str(datos.get("icono", ""))) as Texture2D

	var cuerpo: Control = win.find_child("ContenidoVentana", true, false) as Control
	if cuerpo != null:
		match id_app:
			"terminal":
				var term: AppTerminalScript = AppTerminalScript.new(shell_vfs)
				term.vfs_modificado.connect(_on_vfs_modificado)
				term.comando_ejecutado.connect(registrar_comando_terminal)
				cuerpo.add_child(term)
				_app_terminal = term
				_vaciar_cola_mensajes_hacker()
			"archivos":
				var ruta_inicial_arch: String = shell_vfs.home_dir if (shell_vfs != null and not shell_vfs.home_dir.is_empty()) else "/home/soporte"
				var arch: AppArchivosScript = AppArchivosScript.new(shell_vfs, ruta_inicial_arch)
				arch.ruta_cambiada.connect(func(nueva_ruta: String) -> void:
					if lbl_t != null:
						lbl_t.text = "Dolphin — %s — Corporación Elysium // Proyecto Quimera" % nueva_ruta
				)
				cuerpo.add_child(arch)
				_app_archivos = arch
			_:
				var vbox: VBoxContainer = VBoxContainer.new()
				vbox.add_theme_constant_override("separation", 8)
				var lbl_h: Label = Label.new()
				lbl_h.text = str(datos.get("nombre", id_app)).to_upper()
				lbl_h.add_theme_font_size_override("font_size", 13)
				lbl_h.add_theme_color_override("font_color", Color(0.133, 0.827, 0.651, 1.0))
				vbox.add_child(lbl_h)
				var lbl_d: Label = Label.new()
				lbl_d.text = "%s\n\nMódulo listo en DSI-OS-K-7.1 (Día %d)." % [str(datos.get("descripcion", "")), dia_actual]
				lbl_d.add_theme_font_size_override("font_size", 12)
				lbl_d.add_theme_color_override("font_color", Color(0.80, 0.89, 0.95, 1.0))
				lbl_d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				vbox.add_child(lbl_d)
				cuerpo.add_child(vbox)

	var paso: float = float((_offset_cascada % 5) * 28)
	_offset_cascada += 1
	if id_app == "terminal":
		win.position = Vector2(18.0, 24.0)
		win.size = Vector2(560.0, 460.0)
	elif id_app == "archivos":
		win.position = Vector2(100.0 + paso, 36.0 + paso)
		win.size = Vector2(760.0, 448.0)
	else:
		win.position = Vector2(180.0 + paso, 36.0 + paso)
		win.size = Vector2(540.0, 340.0)
	win.enfocada.connect(_on_ventana_enfocada)
	win.minimizada.connect(_on_ventana_minimizada)
	win.cerrada.connect(_on_ventana_cerrada)
	capa_ventanas.add_child(win)
	_ventanas_apps[id_app] = win
	return win


func _on_vfs_modificado() -> void:
	if is_instance_valid(_app_archivos):
		_app_archivos.actualizar_vista()


func _marcar_pager(escritorio: int) -> void:
	_escritorio_actual = clampi(escritorio, 1, 2)
	if is_instance_valid(pager_1):
		var activo_1: bool = (_escritorio_actual == 1)
		pager_1.add_theme_stylebox_override("normal", _estilo_dia_activo if activo_1 else _estilo_dia_normal)
		pager_1.add_theme_color_override("font_color", Color(0.937, 0.941, 0.945, 1.0) if activo_1 else Color(0.663, 0.780, 0.855, 0.90))
	if is_instance_valid(pager_2):
		var activo_2: bool = (_escritorio_actual == 2)
		pager_2.add_theme_stylebox_override("normal", _estilo_dia_activo if activo_2 else _estilo_dia_normal)
		pager_2.add_theme_color_override("font_color", Color(0.937, 0.941, 0.945, 1.0) if activo_2 else Color(0.663, 0.780, 0.855, 0.90))

	for k_var: Variant in _ventanas_apps.keys():
		var id_win: String = str(k_var)
		var win: Control = _ventanas_apps[id_win] as Control
		if not is_instance_valid(win):
			continue
		var estado: String = str(_estado_ventanas.get(id_win, "cerrada"))
		if estado != "abierta" and estado != "activa":
			continue
		var esc_win: int = int(_escritorio_por_app.get(id_win, 1))
		win.visible = (esc_win == _escritorio_actual)

	if int(_escritorio_por_app.get("terminal", 1)) == _escritorio_actual and str(_estado_ventanas.get("terminal", "cerrada")) == "activa" and is_instance_valid(_app_terminal):
		_app_terminal.call_deferred("enfocar_entrada")
	_actualizar_tooltips_pager()


func _actualizar_tooltips_pager() -> void:
	if DispositivoHelperScript.es_movil():
		if is_instance_valid(pager_1):
			pager_1.tooltip_text = ""
		if is_instance_valid(pager_2):
			pager_2.tooltip_text = ""
		return
	var c1: int = 0
	var c2: int = 0
	for k_var: Variant in _ventanas_apps.keys():
		var id_win: String = str(k_var)
		var estado: String = str(_estado_ventanas.get(id_win, "cerrada"))
		if estado == "cerrada":
			continue
		if int(_escritorio_por_app.get(id_win, 1)) == 2:
			c2 += 1
		else:
			c1 += 1
	if is_instance_valid(pager_1):
		pager_1.tooltip_text = "Escritorio 1 · %d ventana(s) (Ctrl+1)" % c1
	if is_instance_valid(pager_2):
		pager_2.tooltip_text = "Escritorio 2 · %d ventana(s) (Ctrl+2)" % c2


func _on_ventana_enfocada(id_win: String) -> void:
	for k: String in _estado_ventanas.keys():
		if str(_estado_ventanas[k]) == "activa" and k != id_win:
			_estado_ventanas[k] = "abierta"
	_estado_ventanas[id_win] = "activa"
	if not _escritorio_por_app.has(id_win):
		_escritorio_por_app[id_win] = _escritorio_actual
	_refrescar_dock_estados()
	_actualizar_tooltips_pager()
	if id_win == "terminal" and is_instance_valid(_app_terminal):
		_app_terminal.call_deferred("enfocar_entrada")


func _on_ventana_minimizada(id_win: String) -> void:
	_estado_ventanas[id_win] = "minimizada"
	_refrescar_dock_estados()
	_actualizar_tooltips_pager()


func _on_ventana_cerrada(id_win: String) -> void:
	_estado_ventanas[id_win] = "cerrada"
	_refrescar_dock_estados()
	_actualizar_tooltips_pager()


func _refrescar_dock_estados() -> void:
	var mapa_dock: Dictionary = _mapa_iconos_dock()
	for clave: String in mapa_dock.keys():
		var b_dock: Button = mapa_dock[clave] as Button
		if not is_instance_valid(b_dock):
			continue
		var permitida: bool = es_app_permitida(clave)
		b_dock.modulate = Color(1.0, 1.0, 1.0, 1.0) if permitida else Color(0.65, 0.72, 0.78, 0.65)
		var estado: String = str(_estado_ventanas.get(clave, "cerrada"))
		var ind: ColorRect = _indicadores_dock.get(clave) as ColorRect
		match estado:
			"activa":
				b_dock.add_theme_stylebox_override("normal", _estilo_dock_activo)
				if ind != null:
					ind.offset_left = -11.0
					ind.offset_right = 11.0
					ind.color = Color(0.133, 0.827, 0.651, 1.0)
			"abierta":
				b_dock.add_theme_stylebox_override("normal", _estilo_dock_normal)
				if ind != null:
					ind.offset_left = -8.0
					ind.offset_right = 8.0
					ind.color = Color(0.133, 0.827, 0.651, 0.75)
			"minimizada":
				b_dock.add_theme_stylebox_override("normal", _estilo_dock_minimizada)
				if ind != null:
					ind.offset_left = -6.0
					ind.offset_right = 6.0
					ind.color = Color(0.220, 0.741, 0.973, 0.92)
			_:
				b_dock.add_theme_stylebox_override("normal", _estilo_dock_normal)
				if ind != null:
					ind.color = Color(0.0, 0.0, 0.0, 0.0)


func _actualizar_reloj() -> void:
	if not is_instance_valid(reloj_estado):
		return
	var dt: Dictionary = Time.get_datetime_dict_from_system()
	var wd: int = clampi(int(dt.get("weekday", 0)), 0, 6)
	var mes: int = clampi(int(dt.get("month", 1)), 1, 12)
	reloj_estado.text = "%s, %02d de %s de %04d, %02d:%02d:%02d" % [
		NOMBRES_DIAS_ES[wd],
		int(dt.get("day", 1)),
		NOMBRES_MESES_ES[mes],
		int(dt.get("year", 2026)),
		int(dt.get("hour", 0)),
		int(dt.get("minute", 0)),
		int(dt.get("second", 0)),
	]


func establecer_dia(nuevo_dia: int) -> void:
	var dia_seguro: int = maxi(1, nuevo_dia)
	dia_actual = dia_seguro
	if has_node("/root/GestorProgreso"):
		GestorProgreso.establecer_dia(dia_seguro)
	if get_tree() != null:
		get_tree().set_meta("dia_campana", dia_seguro)
	dia_cambiado.emit(dia_seguro)


func finalizar_dia_actual() -> void:
	if has_node("/root/GestorProgreso"):
		GestorProgreso.establecer_dia(dia_actual)
		if GestorProgreso.has_method("guardar_estado_heredado"):
			GestorProgreso.guardar_estado_heredado(integridad_actual, amenaza_actual)
	guardar_partida_actual(false)
	var es_auditor: bool = false
	if has_node("/root/GestorProgreso") and GestorProgreso.has_method("es_modo_instructor_activo"):
		es_auditor = not bool(GestorProgreso.es_modo_instructor_activo())
	var gestor_logros: Node = get_node_or_null("/root/GestorLogros")
	if gestor_logros != null and gestor_logros.has_method("registrar_dia_completado"):
		gestor_logros.registrar_dia_completado(dia_actual, integridad_actual, es_auditor)
	if get_tree() != null:
		get_tree().set_meta("dia_completado", dia_actual)
		get_tree().set_meta("dia_campana", dia_actual)
		get_tree().set_meta("integridad_final", integridad_actual)
		get_tree().set_meta("amenaza_final", amenaza_actual)
		get_tree().change_scene_to_file(ESCENA_CIERRE_DIA)


func _on_dia_cambiado(nuevo_dia: int) -> void:
	aplicar_permisos_dia(nuevo_dia)


func _actualizar_rol_y_nivel(dia_seguro: int) -> void:
	if dia_seguro <= 1:
		nivel_actual = 1
		rol_actual = "Soporte"
	elif dia_seguro == 2:
		nivel_actual = 2
		rol_actual = "Operador"
	elif dia_seguro == 3:
		nivel_actual = 2
		rol_actual = "Operador · sector7"
	elif dia_seguro >= 7:
		nivel_actual = 4
		rol_actual = "Root · Acceso Total"
	else:
		nivel_actual = mini(dia_seguro - 1, 7)
		rol_actual = "Auditor · sector7"


func aplicar_permisos_dia(dia: int) -> void:
	var dia_seguro: int = maxi(1, dia)
	dia_actual = dia_seguro
	if shell_vfs != null:
		shell_vfs.configurar_permisos_dia(dia_seguro, modo_prueba_sin_restricciones)
		usuario_actual = shell_vfs.usuario_actual
	_actualizar_rol_y_nivel(dia_seguro)
	if is_instance_valid(_app_terminal):
		_app_terminal.actualizar_prompt()
	if is_instance_valid(_app_archivos):
		_app_archivos.actualizar_vista()
	var es_dia1: bool = (dia_seguro == 1)
	var es_dia2: bool = (dia_seguro == 2)
	var es_dia3: bool = (dia_seguro == 3)
	var es_dia4: bool = (dia_seguro == 4)
	var es_dia5: bool = (dia_seguro == 5)
	var es_dia6: bool = (dia_seguro == 6)
	var es_dia7: bool = (dia_seguro == 7)
	var fase2_dia2: bool = (_misiones_dia2 != null and _misiones_dia2.fase2_desbloqueada)
	var mostrar_estado: bool = (modo_prueba_sin_restricciones or fase2_dia2) if es_dia2 else (modo_prueba_sin_restricciones or dia_seguro >= 2)
	if is_instance_valid(panel_estado_barras):
		panel_estado_barras.visible = mostrar_estado
	if is_instance_valid(barra_integridad):
		barra_integridad.visible = mostrar_estado
	if is_instance_valid(barra_amenaza):
		barra_amenaza.visible = mostrar_estado
	var gp: Node = get_node_or_null("/root/GestorProgreso")
	var tiene_heredado: bool = gp != null and bool(gp.get("tiene_estado_heredado"))
	if es_dia2 and not _dia2_inicializado and not fase2_dia2 and _misiones_dia2 != null and not _misiones_dia2.alerta_pendiente:
		_dia2_inicializado = true
		if tiene_heredado:
			integridad_actual = clampi(int(gp.get("integridad_heredada")), 0, 100)
			amenaza_actual = clampi(int(gp.get("amenaza_heredada")), 0, 100)
		else:
			integridad_actual = 100
			amenaza_actual = 0
	elif es_dia3 and not _dia3_inicializado:
		_dia3_inicializado = true
		if tiene_heredado:
			integridad_actual = clampi(int(gp.get("integridad_heredada")), 0, 100)
			amenaza_actual = clampi(int(gp.get("amenaza_heredada")), 0, 100)
		else:
			integridad_actual = MisionesDia3Script.INTEGRIDAD_INICIAL
			amenaza_actual = MisionesDia3Script.AMENAZA_INICIAL
	elif es_dia4 and not _dia4_inicializado:
		_dia4_inicializado = true
		if tiene_heredado:
			integridad_actual = clampi(int(gp.get("integridad_heredada")), 0, 100)
			amenaza_actual = clampi(int(gp.get("amenaza_heredada")), 0, 100)
		else:
			integridad_actual = MisionesDia4Script.INTEGRIDAD_INICIAL
			amenaza_actual = MisionesDia4Script.AMENAZA_INICIAL
	elif es_dia5 and not _dia5_inicializado:
		_dia5_inicializado = true
		if tiene_heredado:
			integridad_actual = clampi(int(gp.get("integridad_heredada")), 0, 100)
			amenaza_actual = clampi(int(gp.get("amenaza_heredada")), 0, 100)
		else:
			integridad_actual = MisionesDia5Script.INTEGRIDAD_INICIAL
			amenaza_actual = MisionesDia5Script.AMENAZA_INICIAL
	elif es_dia6 and not _dia6_inicializado:
		_dia6_inicializado = true
		if tiene_heredado:
			integridad_actual = clampi(int(gp.get("integridad_heredada")), 0, 100)
			amenaza_actual = clampi(int(gp.get("amenaza_heredada")), 0, 100)
		else:
			integridad_actual = MisionesDia6Script.INTEGRIDAD_INICIAL
			amenaza_actual = MisionesDia6Script.AMENAZA_INICIAL
	elif es_dia7 and not _dia7_inicializado:
		_dia7_inicializado = true
		if tiene_heredado:
			integridad_actual = clampi(int(gp.get("integridad_heredada")), 0, 100)
			amenaza_actual = clampi(int(gp.get("amenaza_heredada")), 0, 100)
		else:
			integridad_actual = MisionesDia7Script.INTEGRIDAD_INICIAL
			amenaza_actual = MisionesDia7Script.AMENAZA_INICIAL
	elif dia_seguro > 7 and tiene_heredado:
		integridad_actual = clampi(int(gp.get("integridad_heredada")), 0, 100)
		amenaza_actual = clampi(int(gp.get("amenaza_heredada")), 0, 100)
	actualizar_barras_estado(integridad_actual, amenaza_actual)

	var desc_dia: String = str(DESCRIPCIONES_DIA.get(dia_seguro, "Operación Activa"))
	if is_instance_valid(titulo_requerimientos):
		if es_dia1:
			titulo_requerimientos.text = "INDUCCIÓN GUIADA — DÍA 1 · TERMINAL LINUX"
		elif es_dia2:
			titulo_requerimientos.text = (
				"OPERACIÓN DÍA 2 — FASE 2: CONTENCIÓN DEL HACKER"
				if fase2_dia2
				else "OPERACIÓN DÍA 2 — FASE 1: RUTINA DE OPERADOR"
			)
		elif es_dia3:
			titulo_requerimientos.text = "OPERACIÓN DÍA 3 — FORENSE Y ARCHIVOS OCULTOS"
		elif es_dia4:
			titulo_requerimientos.text = "OPERACIÓN DÍA 4 — CRIPTOGRAFÍA Y OFUSCACIÓN"
		elif es_dia5:
			titulo_requerimientos.text = "OPERACIÓN DÍA 5 — EL TRAIDOR INTERNO"
		elif es_dia6:
			titulo_requerimientos.text = "OPERACIÓN DÍA 6 — CONTENCIÓN AVANZADA"
		elif es_dia7:
			titulo_requerimientos.text = "OPERACIÓN DÍA 7 — LA VERDAD DE QUIMERA"
		else:
			titulo_requerimientos.text = "SECUENCIA DE EVENTOS — DÍA %d · %s" % [dia_seguro, desc_dia.to_upper()]
	if is_instance_valid(estado_operaciones):
		if es_dia1 and _misiones_dia1 != null:
			var comp: int = _misiones_dia1.contar_completados()
			var tot: int = MisionesDia1Script.PASOS.size()
			estado_operaciones.text = (
				"PROGRESO DÍA 1: %d / %d  |  ¡INDUCCIÓN COMPLETADA!" % [tot, tot]
				if _misiones_dia1.esta_completo()
				else "PROGRESO DÍA 1: %d / %d PASOS COMPLETADOS" % [comp, tot]
			)
		elif es_dia2 and _misiones_dia2 != null:
			var tot2: int = MisionesDia2Script.PASOS.size()
			if _misiones_dia2.esta_completo():
				estado_operaciones.text = "Progreso Día 2: %d / %d  |  ¡CONTENCIÓN COMPLETADA!" % [tot2, tot2]
			elif fase2_dia2:
				estado_operaciones.text = "Progreso Día 2: %d / %d  |  Fase 2: Contención" % [_misiones_dia2.contar_completados(), tot2]
			else:
				estado_operaciones.text = "Progreso Día 2: %d / %d  |  Fase 1: Rutina inicial" % [_misiones_dia2.contar_completados_fase1(), MisionesDia2Script.TOTAL_FASE1]
		elif es_dia3 and _misiones_dia3 != null:
			var comp3: int = _misiones_dia3.contar_completados()
			var tot3: int = MisionesDia3Script.PASOS.size()
			estado_operaciones.text = (
				"PROGRESO DÍA 3: %d / %d  |  ¡EVIDENCIA FORENSE ASEGURADA!" % [tot3, tot3]
				if _misiones_dia3.esta_completo()
				else "PROGRESO DÍA 3: %d / %d PASOS COMPLETADOS" % [comp3, tot3]
			)
		elif es_dia4 and _misiones_dia4 != null:
			var comp4: int = _misiones_dia4.contar_completados()
			var tot4: int = MisionesDia4Script.PASOS.size()
			estado_operaciones.text = (
				"PROGRESO DÍA 4: %d / %d  |  ¡CANALES CIFRADOS DESCIFRADOS!" % [tot4, tot4]
				if _misiones_dia4.esta_completo()
				else "PROGRESO DÍA 4: %d / %d PASOS COMPLETADOS" % [comp4, tot4]
			)
		elif es_dia5 and _misiones_dia5 != null:
			var comp5: int = _misiones_dia5.contar_completados()
			var tot5: int = MisionesDia5Script.PASOS.size()
			estado_operaciones.text = (
				"PROGRESO DÍA 5: %d / %d  |  ¡EXPEDIENTE INTERNO ASEGURADO!" % [tot5, tot5]
				if _misiones_dia5.esta_completo()
				else "PROGRESO DÍA 5: %d / %d PASOS COMPLETADOS" % [comp5, tot5]
			)
		elif es_dia6 and _misiones_dia6 != null:
			var comp6: int = _misiones_dia6.contar_completados()
			var tot6: int = MisionesDia6Script.PASOS.size()
			estado_operaciones.text = (
				"PROGRESO DÍA 6: %d / %d  |  ¡EVIDENCIA EN BÓVEDA Y PURGA DETENIDA!" % [tot6, tot6]
				if _misiones_dia6.esta_completo()
				else "PROGRESO DÍA 6: %d / %d PASOS COMPLETADOS" % [comp6, tot6]
			)
		elif es_dia7 and _misiones_dia7 != null:
			var comp7: int = _misiones_dia7.contar_completados()
			var tot7: int = MisionesDia7Script.PASOS.size()
			estado_operaciones.text = (
				"PROGRESO DÍA 7: %d / %d  |  ¡VERDAD DE QUIMERA EXPUESTA Y SELLADA!" % [tot7, tot7]
				if _misiones_dia7.esta_completo()
				else "PROGRESO DÍA 7: %d / %d PASOS COMPLETADOS" % [comp7, tot7]
			)
		else:
			var modo: String = "CONTENCIÓN DE INTRUSIÓN ACTIVA" if mostrar_estado else "AUDITORÍA DE SEGURIDAD EN CURSO"
			estado_operaciones.text = "ESTADO DE OPERACIONES: %s  |  EVENTOS: 4" % modo
	_actualizar_misiones_ui()
	if is_instance_valid(usuario_nivel):
		usuario_nivel.text = "OPERADOR: %s\n[Nivel %d · %s]" % [usuario_actual, nivel_actual, rol_actual]
	if is_instance_valid(telemetria_barra):
		var cpu: int = clampi(14 + (dia_seguro - 1) * 16, 10, 95)
		var ram: float = clampf(3.2 + float(dia_seguro - 1) * 0.9, 1.8, 7.6)
		telemetria_barra.text = "CPU: %d%%  |  RAM: %.1f GB / 8.0 GB  |  RED: SEC7-LAN (CIFRADO)" % [cpu, ram]
	if is_instance_valid(toast_alerta):
		if es_dia2 and fase2_dia2:
			toast_alerta.text = "[!] Intrusión activa en NODE-S7 — Contención en curso"
		elif es_dia2:
			toast_alerta.text = "[INFO] Día 2 — Rutina de Operador Nivel 2 en curso"
		elif es_dia3:
			toast_alerta.text = "[!] Día 3 — Forense activo en /sector7 (grupo sector7 asignado)"
		elif es_dia4:
			toast_alerta.text = "[!] Día 4 — Auditoría criptográfica activa en /sector7/cripto (auditor)"
		elif es_dia5:
			toast_alerta.text = "[!] Día 5 — Auditoría de integridad y firmas internas activa (auditor)"
		elif es_dia6:
			toast_alerta.text = "[!] Día 6 — Purga nocturna activa en NODE-S7 (auditor)"
		elif es_dia7:
			toast_alerta.text = "[!] Día 7 — Acceso root liberado en /root/ — Auditoría final de Quimera"
		else:
			var vel_actual_toast: float = obtener_velocidad_amenaza_dia(dia_seguro)
			toast_alerta.text = (
				"[!] Alerta: Amenaza activa detectada — Día %d" % dia_seguro
				if (mostrar_estado and not modo_prueba_sin_restricciones and vel_actual_toast > 0.0)
				else "[INFO] Día %d — Sector Siete en modo práctica / auditoría" % dia_seguro
			)
	var dias_btns: Array[Button] = [btn_dia_1, btn_dia_2, btn_dia_3, btn_dia_4, btn_dia_5, btn_dia_6, btn_dia_7]
	for idx: int in range(dias_btns.size()):
		var btn: Button = dias_btns[idx]
		if is_instance_valid(btn):
			var es_actual: bool = (idx + 1) == dia_seguro
			btn.visible = es_actual
			btn.add_theme_stylebox_override("normal", _estilo_dia_activo if es_actual else _estilo_dia_normal)
	if has_node("/root/GestorProgreso"):
		var vel_dia: float = obtener_velocidad_amenaza_dia(dia_seguro)
		GestorProgreso.calcular_velocidad_intrusion(vel_dia)
	_refrescar_dock_estados()
	if is_instance_valid(campo_buscar_apps):
		_poblar_lanzador(campo_buscar_apps.text)


func obtener_velocidad_amenaza_dia(dia: int = -1) -> float:
	var d: int = dia_actual if dia < 0 else dia
	if d <= 1:
		return 0.0
	if VELOCIDAD_AMENAZA_POR_DIA.has(d):
		return float(VELOCIDAD_AMENAZA_POR_DIA[d])
	return float(VELOCIDAD_AMENAZA_POR_DIA[7]) + (float(d - 7) * 0.12)


func _debe_avanzar_amenaza_en_vivo() -> bool:
	if _en_pausa:
		return false
	if dia_actual <= 1:
		return false
	if is_instance_valid(_overlay_modal_intrusion) and _overlay_modal_intrusion.visible:
		return false
	if dia_actual == 2:
		return _misiones_dia2 != null and _misiones_dia2.fase2_desbloqueada and not _misiones_dia2.esta_completo()
	if dia_actual == 3:
		return _misiones_dia3 != null and not _misiones_dia3.esta_completo()
	if dia_actual == 4:
		return _misiones_dia4 != null and not _misiones_dia4.esta_completo()
	if dia_actual == 5:
		return _misiones_dia5 != null and not _misiones_dia5.esta_completo()
	if dia_actual == 6:
		return _misiones_dia6 != null and not _misiones_dia6.esta_completo()
	if dia_actual == 7:
		return _misiones_dia7 != null and not _misiones_dia7.esta_completo()
	return true


func _process(delta: float) -> void:
	if delta <= 0.0 or not _debe_avanzar_amenaza_en_vivo():
		return
	var vel: float = obtener_velocidad_amenaza_dia(dia_actual)
	if vel <= 0.0:
		return
	var paso: float = vel * delta
	_amenaza_float = clampf(_amenaza_float + paso, 0.0, 95.0)
	_integridad_float = clampf(_integridad_float - paso, 5.0, 100.0)
	if is_instance_valid(barra_amenaza):
		barra_amenaza.value = _amenaza_float
	if is_instance_valid(barra_integridad):
		barra_integridad.value = _integridad_float
	var nueva_ame: int = int(round(_amenaza_float))
	var nueva_int: int = int(round(_integridad_float))
	if nueva_ame != amenaza_actual or nueva_int != integridad_actual:
		integridad_actual = nueva_int
		amenaza_actual = nueva_ame
		if _misiones_dia2 != null:
			_misiones_dia2.integridad = float(integridad_actual)
			_misiones_dia2.amenaza = float(amenaza_actual)
		_actualizar_visual_barras_texto_color()


func actualizar_barras_estado(integridad: int, amenaza: int) -> void:
	integridad_actual = clampi(integridad, 0, 100)
	amenaza_actual = clampi(amenaza, 0, 100)
	_integridad_float = float(integridad_actual)
	_amenaza_float = float(amenaza_actual)
	if _misiones_dia2 != null:
		_misiones_dia2.integridad = float(integridad_actual)
		_misiones_dia2.amenaza = float(amenaza_actual)
	if is_instance_valid(barra_integridad):
		barra_integridad.value = _integridad_float
	if is_instance_valid(barra_amenaza):
		barra_amenaza.value = _amenaza_float
	_actualizar_visual_barras_texto_color()


func _actualizar_visual_barras_texto_color() -> void:
	var col_esmeralda: Color = Color(0.133, 0.827, 0.651, 1.0)
	var col_ambar: Color = Color(0.961, 0.620, 0.043, 1.0)
	var col_rojo: Color = Color(0.937, 0.267, 0.267, 1.0)

	var col_int: Color = col_esmeralda if integridad_actual > 60 else (col_ambar if integridad_actual >= 30 else col_rojo)
	var col_ame: Color = col_esmeralda if amenaza_actual < 25 else (col_ambar if amenaza_actual < 60 else col_rojo)

	if _estilo_integridad_fill != null:
		_estilo_integridad_fill.bg_color = Color(col_int.r, col_int.g, col_int.b, 0.92)
		_estilo_integridad_fill.border_color = col_int
	if is_instance_valid(etiqueta_integridad):
		etiqueta_integridad.text = "INTEGRIDAD · %d%%" % integridad_actual
		etiqueta_integridad.add_theme_color_override("font_color", col_int.lightened(0.15))

	if _estilo_amenaza_fill != null:
		_estilo_amenaza_fill.bg_color = Color(col_ame.r, col_ame.g, col_ame.b, 0.92)
		_estilo_amenaza_fill.border_color = col_ame
	if is_instance_valid(etiqueta_amenaza):
		etiqueta_amenaza.text = "AMENAZA · %d%%" % amenaza_actual
		etiqueta_amenaza.add_theme_color_override("font_color", col_ame.lightened(0.15))


func actualizar_integridad(valor: float) -> void:
	actualizar_barras_estado(int(round(valor)), amenaza_actual)


func actualizar_amenaza(valor: float) -> void:
	actualizar_barras_estado(integridad_actual, int(round(valor)))


func obtener_progreso_dia1() -> Dictionary:
	if _misiones_dia1 == null:
		return {"completados": 0, "total": MisionesDia1Script.PASOS.size(), "pasos": {}, "completo": false}
	return _misiones_dia1.obtener_resumen()


func obtener_progreso_dia2() -> Dictionary:
	if _misiones_dia2 == null:
		return {
			"completados": 0,
			"completados_fase1": 0,
			"total_fase1": MisionesDia2Script.TOTAL_FASE1,
			"total": MisionesDia2Script.PASOS.size(),
			"fase2_desbloqueada": false,
			"pasos": {},
			"completo": false,
		}
	return _misiones_dia2.obtener_resumen()


func _obtener_progreso_dia(mision: Object, total_fallback: int) -> Dictionary:
	if mision == null:
		return {
			"completados": 0,
			"total": total_fallback,
			"pasos": {},
			"completo": false,
		}
	return mision.call("obtener_resumen") as Dictionary


func obtener_progreso_dia3() -> Dictionary:
	return _obtener_progreso_dia(_misiones_dia3, MisionesDia3Script.PASOS.size())


func obtener_progreso_dia4() -> Dictionary:
	return _obtener_progreso_dia(_misiones_dia4, MisionesDia4Script.PASOS.size())


func obtener_progreso_dia5() -> Dictionary:
	return _obtener_progreso_dia(_misiones_dia5, MisionesDia5Script.PASOS.size())


func obtener_progreso_dia6() -> Dictionary:
	return _obtener_progreso_dia(_misiones_dia6, MisionesDia6Script.PASOS.size())


func obtener_progreso_dia7() -> Dictionary:
	return _obtener_progreso_dia(_misiones_dia7, MisionesDia7Script.PASOS.size())


func _es_usuario_admin() -> bool:
	var api: Node = get_node_or_null("/root/ApiClient")
	return api != null and api.has_method("is_superadmin") and bool(api.is_superadmin())


func registrar_comando_terminal(linea: String, resultado: Dictionary, cwd_actual: String) -> void:
	for ev_raw: Variant in resultado.get("eventos", []):
		if ev_raw is Dictionary:
			var ev: Dictionary = ev_raw as Dictionary
			var tipo_ev: String = str(ev.get("tipo", ""))
			if tipo_ev == "test_dia":
				if not _es_usuario_admin():
					return
				var dia_dest: int = maxi(1, int(ev.get("dia", dia_actual)))
				establecer_dia(dia_dest)
				if is_instance_valid(toast_alerta):
					toast_alerta.text = "[DEV] Día %d activo — Usuario: %s" % [dia_dest, usuario_actual]
				return
			elif tipo_ev == "test_fin_dia":
				if not _es_usuario_admin():
					return
				var dia_fin: int = maxi(1, int(ev.get("dia", dia_actual)))
				if dia_fin != dia_actual:
					establecer_dia(dia_fin)
				if dia_fin == 1 and _misiones_dia1 != null:
					for paso: Dictionary in MisionesDia1Script.PASOS:
						_misiones_dia1.estado[str(paso["id"])] = true
				elif dia_fin == 2 and _misiones_dia2 != null:
					_misiones_dia2.completar_todos()
				elif dia_fin == 3 and _misiones_dia3 != null:
					_misiones_dia3.completar_todos()
				elif dia_fin == 4 and _misiones_dia4 != null:
					_misiones_dia4.completar_todos()
				elif dia_fin == 5 and _misiones_dia5 != null:
					_misiones_dia5.completar_todos()
				elif dia_fin == 6 and _misiones_dia6 != null:
					_misiones_dia6.completar_todos()
				elif dia_fin == 7 and _misiones_dia7 != null:
					_misiones_dia7.completar_todos()
				aplicar_permisos_dia(dia_fin)
				if is_instance_valid(toast_alerta):
					toast_alerta.text = "[DEV] Día %d completado — Listo para pasar al Día %d" % [dia_fin, mini(dia_fin + 1, 7)]
				return
			elif tipo_ev == "test_finales":
				if not _es_usuario_admin():
					return
				var modo_final: String = str(ev.get("modo", "decision"))
				if get_tree() != null:
					get_tree().set_meta("dia_completado", 7)
					get_tree().set_meta("dia_campana", 7)
					get_tree().set_meta("integridad_final", integridad_actual)
					get_tree().set_meta("amenaza_final", amenaza_actual)
					if modo_final == "corporativo":
						get_tree().set_meta("creditos_tipo_final", "corporativo")
						get_tree().change_scene_to_file("res://scenes/final_corporativo.tscn")
					elif modo_final == "hacker":
						get_tree().set_meta("creditos_tipo_final", "hacker")
						get_tree().change_scene_to_file("res://scenes/final_hacker.tscn")
					else:
						get_tree().change_scene_to_file("res://scenes/cierre_dia.tscn")
				return

	if dia_actual == 2 and _misiones_dia2 != null:
		var comp_antes: int = _misiones_dia2.contar_completados()
		var en_contencion: bool = _misiones_dia2.fase2_desbloqueada and not _misiones_dia2.esta_completo()
		var res_d2: Dictionary = _misiones_dia2.evaluar_comando(linea, resultado, cwd_actual, shell_vfs)
		if not bool(res_d2.get("cambio", false)):
			if en_contencion and not bool(resultado.get("ok", true)):
				actualizar_barras_estado(maxi(20, integridad_actual - 1), mini(95, amenaza_actual + 2))
			return
		var comp_despues: int = _misiones_dia2.contar_completados()
		if en_contencion and comp_despues > comp_antes:
			var pasos_nuevos: int = comp_despues - comp_antes
			actualizar_barras_estado(integridad_actual + pasos_nuevos, maxi(5, amenaza_actual - (8 * pasos_nuevos)))
		aplicar_permisos_dia(2)
		if bool(res_d2.get("alerta_activada", false)):
			mostrar_modal_intrusion_dia2()
		else:
			var msgs_raw: Variant = res_d2.get("mensajes_hacker", [])
			if msgs_raw is Array:
				for item_m: Variant in (msgs_raw as Array):
					if item_m is Dictionary:
						var md: Dictionary = item_m as Dictionary
						inyectar_mensaje_hacker(str(md.get("texto", "")), str(md.get("tipo", "pts")), true)
			if _misiones_dia2.esta_completo() and is_instance_valid(toast_alerta):
				toast_alerta.text = "[OK] Contención Día 2 completada — Listo para finalizar"
		return

	var mision_por_dia: Dictionary = {
		3: _misiones_dia3,
		4: _misiones_dia4,
		5: _misiones_dia5,
		6: _misiones_dia6,
		7: _misiones_dia7,
	}
	if mision_por_dia.has(dia_actual) and mision_por_dia[dia_actual] != null:
		_procesar_resultado_dia(dia_actual, mision_por_dia[dia_actual] as Object, linea, resultado, cwd_actual)
		return

	if _misiones_dia1 == null:
		return
	var cambio: bool = _misiones_dia1.evaluar_comando(linea, resultado, cwd_actual, shell_vfs)
	if not cambio:
		return
	if dia_actual == 1:
		aplicar_permisos_dia(1)
	if _misiones_dia1.esta_completo() and is_instance_valid(toast_alerta):
		toast_alerta.text = "[OK] Inducción Día 1 completada — Listo para Nivel 2"


func _es_modo_auditor() -> bool:
	var gp: Node = get_node_or_null("/root/GestorProgreso")
	if gp != null and gp.has_method("es_modo_instructor_activo"):
		return not bool(gp.call("es_modo_instructor_activo"))
	var tree: SceneTree = get_tree()
	if tree != null and tree.has_meta("modo_auditor"):
		return bool(tree.get_meta("modo_auditor"))
	return false


func _aplicar_modo_tarjeta(info: Dictionary, hecho: bool, en_auditor: bool) -> void:
	var mostrar_ayuda: bool = (not en_auditor) or hecho
	var fila_cmd: Control = info.get("fila_cmd") as Control
	var lbl_cmd: Control = info.get("lbl_cmd") as Control
	var btn_cop: Button = info.get("btn_cop") as Button
	if is_instance_valid(fila_cmd):
		fila_cmd.visible = mostrar_ayuda
	if is_instance_valid(lbl_cmd):
		lbl_cmd.visible = mostrar_ayuda
	if is_instance_valid(btn_cop):
		btn_cop.visible = mostrar_ayuda
		btn_cop.disabled = not mostrar_ayuda
		btn_cop.set_meta("paso_hecho", hecho)
	var lbl_h: Label = info.get("lbl_hallazgo") as Label
	if is_instance_valid(lbl_h):
		lbl_h.visible = hecho


func _crear_tarjeta_mision(paso: Dictionary, sb_card: StyleBoxFlat, sb_cmd: StyleBoxFlat, sb_copiar: StyleBoxFlat, sb_copiar_h: StyleBoxFlat) -> Dictionary:
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", sb_card)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	card.add_child(vbox)

	var cabecera: HBoxContainer = HBoxContainer.new()
	cabecera.add_theme_constant_override("separation", 6)
	vbox.add_child(cabecera)

	var lbl_tit: Label = Label.new()
	lbl_tit.text = str(paso["titulo"])
	lbl_tit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_tit.add_theme_font_size_override("font_size", 12)
	lbl_tit.add_theme_color_override("font_color", Color(0.910, 0.965, 0.996, 1.0))
	lbl_tit.clip_text = true
	lbl_tit.tooltip_text = str(paso["titulo"])
	cabecera.add_child(lbl_tit)

	var badge: PanelContainer = PanelContainer.new()
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var lbl_est: Label = Label.new()
	lbl_est.add_theme_font_override("font", FUENTE_MONO)
	lbl_est.add_theme_font_size_override("font_size", 11)
	badge.add_child(lbl_est)
	cabecera.add_child(badge)

	var lbl_obj: Label = Label.new()
	lbl_obj.text = str(paso["objetivo"])
	lbl_obj.add_theme_font_size_override("font_size", 12)
	lbl_obj.add_theme_color_override("font_color", Color(0.710, 0.827, 0.894, 1.0))
	lbl_obj.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(lbl_obj)

	var lbl_ruta: Label = Label.new()
	lbl_ruta.text = "Ruta: %s" % str(paso["ruta"])
	lbl_ruta.add_theme_font_override("font", FUENTE_MONO)
	lbl_ruta.add_theme_font_size_override("font_size", 11)
	lbl_ruta.add_theme_color_override("font_color", Color(0.353, 0.776, 0.961, 0.96))
	lbl_ruta.clip_text = true
	lbl_ruta.tooltip_text = str(paso["ruta"])
	vbox.add_child(lbl_ruta)

	var en_auditor_init: bool = _es_modo_auditor()
	var fila_cmd: HBoxContainer = HBoxContainer.new()
	fila_cmd.add_theme_constant_override("separation", 6)
	fila_cmd.visible = not en_auditor_init
	vbox.add_child(fila_cmd)

	var cmd_exacto: String = str(paso["comando"])
	var pill_cmd: PanelContainer = PanelContainer.new()
	pill_cmd.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pill_cmd.add_theme_stylebox_override("panel", sb_cmd)
	var lbl_cmd: Label = Label.new()
	lbl_cmd.text = "$ " + cmd_exacto
	lbl_cmd.add_theme_font_override("font", FUENTE_MONO)
	lbl_cmd.add_theme_font_size_override("font_size", 11)
	lbl_cmd.add_theme_color_override("font_color", Color(0.451, 0.945, 0.800, 1.0))
	lbl_cmd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_cmd.clip_text = false
	lbl_cmd.tooltip_text = cmd_exacto
	lbl_cmd.visible = not en_auditor_init
	pill_cmd.add_child(lbl_cmd)
	fila_cmd.add_child(pill_cmd)

	var btn_cop: Button = Button.new()
	btn_cop.text = "[ COPIAR ]"
	btn_cop.focus_mode = Control.FOCUS_NONE
	btn_cop.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn_cop.visible = not en_auditor_init
	btn_cop.disabled = en_auditor_init
	btn_cop.set_meta("paso_hecho", false)
	btn_cop.add_theme_font_override("font", FUENTE_MONO)
	btn_cop.add_theme_font_size_override("font_size", 11)
	btn_cop.add_theme_stylebox_override("normal", sb_copiar)
	btn_cop.add_theme_stylebox_override("hover", sb_copiar_h)
	btn_cop.pressed.connect(func() -> void:
		if _es_modo_auditor() and not bool(btn_cop.get_meta("paso_hecho", false)):
			return
		DisplayServer.clipboard_set(cmd_exacto)
		btn_cop.text = "[ COPIADO ]"
		if is_instance_valid(toast_alerta):
			toast_alerta.text = "[OK] Copiado — Pega en Konsole con Ctrl+V"
		var tree: SceneTree = get_tree()
		if tree != null:
			var t: SceneTreeTimer = tree.create_timer(1.2)
			t.timeout.connect(func() -> void:
				if is_instance_valid(btn_cop):
					btn_cop.text = "[ COPIAR ]"
			)
	)
	fila_cmd.add_child(btn_cop)

	var hallazgo_txt: String = str(paso.get("hallazgo", ""))
	var lbl_hallazgo: Label = null
	if not hallazgo_txt.is_empty():
		lbl_hallazgo = Label.new()
		lbl_hallazgo.text = "Hallazgo: " + hallazgo_txt
		lbl_hallazgo.visible = false
		lbl_hallazgo.add_theme_font_size_override("font_size", 11)
		lbl_hallazgo.add_theme_color_override("font_color", Color(0.451, 0.945, 0.800, 0.96))
		lbl_hallazgo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(lbl_hallazgo)

	return {
		"card": card,
		"badge": badge,
		"lbl_est": lbl_est,
		"lbl_hallazgo": lbl_hallazgo,
		"fila_cmd": fila_cmd,
		"lbl_cmd": lbl_cmd,
		"btn_cop": btn_cop,
		"cmd": cmd_exacto,
		"fase": int(paso.get("fase", 1)),
	}


func _crear_banner_finalizar(texto: String, texto_boton: String) -> Dictionary:
	var banner: PanelContainer = PanelContainer.new()
	banner.visible = false
	banner.add_theme_stylebox_override(
		"panel",
		_crear_box(Color(0.059, 0.255, 0.204, 0.94), Color(0.133, 0.827, 0.651, 0.98), 1, 5, 10, 8)
	)
	var vbox_fin: VBoxContainer = VBoxContainer.new()
	vbox_fin.add_theme_constant_override("separation", 6)
	var lbl_fin: Label = Label.new()
	lbl_fin.text = texto
	lbl_fin.add_theme_font_size_override("font_size", 11)
	lbl_fin.add_theme_color_override("font_color", Color(0.843, 1.0, 0.945, 1.0))
	lbl_fin.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_fin.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox_fin.add_child(lbl_fin)
	var btn_fin: Button = Button.new()
	btn_fin.text = texto_boton
	btn_fin.visible = false
	btn_fin.disabled = true
	btn_fin.focus_mode = Control.FOCUS_NONE
	btn_fin.add_theme_font_override("font", FUENTE_MONO)
	btn_fin.add_theme_font_size_override("font_size", 11)
	btn_fin.add_theme_color_override("font_color", Color(0.02, 0.09, 0.07, 1.0))
	btn_fin.add_theme_color_override("font_hover_color", Color(0.01, 0.06, 0.05, 1.0))
	btn_fin.add_theme_stylebox_override("normal", _crear_box(Color(0.133, 0.827, 0.651, 0.95), Color(0.32, 0.98, 0.82, 1.0), 1, 4, 14, 6))
	btn_fin.add_theme_stylebox_override("hover", _crear_box(Color(0.20, 0.92, 0.74, 1.0), Color(0.60, 1.0, 0.90, 1.0), 1, 4, 14, 6))
	btn_fin.add_theme_stylebox_override("pressed", _crear_box(Color(0.10, 0.72, 0.56, 1.0), Color(0.32, 0.98, 0.82, 1.0), 1, 4, 14, 6))
	btn_fin.pressed.connect(finalizar_dia_actual)
	vbox_fin.add_child(btn_fin)
	banner.add_child(vbox_fin)
	return {"banner": banner, "btn": btn_fin}


func _preparar_misiones_dia1_ui() -> void:
	if not is_instance_valid(lista_requerimientos) or _misiones_dia1 == null:
		return
	_tarjetas_eventos_orig.clear()
	for hijo: Node in lista_requerimientos.get_children():
		var ctrl: Control = hijo as Control
		if ctrl != null:
			_tarjetas_eventos_orig.append(ctrl)

	var sb_card: StyleBoxFlat = _crear_box(Color(0.067, 0.133, 0.184, 0.92), Color(0.184, 0.365, 0.467, 0.85), 1, 6, 10, 8)
	var sb_cmd: StyleBoxFlat = _crear_box(Color(0.031, 0.063, 0.090, 0.96), Color(0.145, 0.298, 0.384, 0.85), 1, 4, 8, 4)
	var sb_copiar: StyleBoxFlat = _crear_box(Color(0.067, 0.153, 0.204, 0.92), Color(0.220, 0.569, 0.725, 0.85), 1, 4, 8, 3)
	var sb_copiar_h: StyleBoxFlat = _crear_box(Color(0.094, 0.278, 0.290, 0.96), Color(0.133, 0.827, 0.651, 0.98), 1, 4, 8, 3)

	_tarjetas_dia1.clear()
	for paso: Dictionary in MisionesDia1Script.PASOS:
		var id_p: String = str(paso["id"])
		var info: Dictionary = _crear_tarjeta_mision(paso, sb_card, sb_cmd, sb_copiar, sb_copiar_h)
		lista_requerimientos.add_child(info["card"] as Control)
		_tarjetas_dia1[id_p] = info

	var cont_der: Control = lista_requerimientos.get_parent().get_parent().get_parent() as Control
	if cont_der != null:
		var fin1: Dictionary = _crear_banner_finalizar(
			"Inducción del Día 1 completada. Listo para ascender a Nivel 2 (Operador).",
			"[ FINALIZAR DÍA 1 ]"
		)
		_banner_dia1_completo = fin1["banner"] as PanelContainer
		_btn_finalizar_dia1 = fin1["btn"] as Button
		cont_der.add_child(_banner_dia1_completo)
		cont_der.move_child(_banner_dia1_completo, mini(2, cont_der.get_child_count() - 1))


func _preparar_misiones_dia2_ui() -> void:
	if not is_instance_valid(lista_requerimientos) or _misiones_dia2 == null:
		return

	_banner_alerta_dia2 = PanelContainer.new()
	_banner_alerta_dia2.visible = false
	_banner_alerta_dia2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_banner_alerta_dia2.add_theme_stylebox_override(
		"panel",
		_crear_box(Color(0.320, 0.082, 0.102, 0.94), Color(0.957, 0.345, 0.388, 0.98), 1, 5, 10, 7)
	)
	var lbl_alerta_d2: Label = Label.new()
	lbl_alerta_d2.text = "[!] ALERTA CRÍTICA: Acceso no autorizado detectado en NODE-S7"
	lbl_alerta_d2.add_theme_font_override("font", FUENTE_MONO)
	lbl_alerta_d2.add_theme_font_size_override("font_size", 11)
	lbl_alerta_d2.add_theme_color_override("font_color", Color(1.0, 0.80, 0.82, 1.0))
	lbl_alerta_d2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_alerta_d2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_alerta_dia2.add_child(lbl_alerta_d2)
	lista_requerimientos.add_child(_banner_alerta_dia2)

	var sb_card_f1: StyleBoxFlat = _crear_box(Color(0.067, 0.133, 0.184, 0.92), Color(0.184, 0.365, 0.467, 0.85), 1, 6, 10, 8)
	var sb_card_f2: StyleBoxFlat = _crear_box(Color(0.145, 0.090, 0.118, 0.92), Color(0.760, 0.290, 0.340, 0.88), 1, 6, 10, 8)
	var sb_cmd: StyleBoxFlat = _crear_box(Color(0.031, 0.063, 0.090, 0.96), Color(0.145, 0.298, 0.384, 0.85), 1, 4, 8, 4)
	var sb_copiar: StyleBoxFlat = _crear_box(Color(0.067, 0.153, 0.204, 0.92), Color(0.220, 0.569, 0.725, 0.85), 1, 4, 8, 3)
	var sb_copiar_h: StyleBoxFlat = _crear_box(Color(0.094, 0.278, 0.290, 0.96), Color(0.133, 0.827, 0.651, 0.98), 1, 4, 8, 3)

	_tarjetas_dia2.clear()
	for paso: Dictionary in MisionesDia2Script.PASOS:
		var id_p: String = str(paso["id"])
		var sb_c: StyleBoxFlat = sb_card_f2 if int(paso.get("fase", 1)) == 2 else sb_card_f1
		var info: Dictionary = _crear_tarjeta_mision(paso, sb_c, sb_cmd, sb_copiar, sb_copiar_h)
		lista_requerimientos.add_child(info["card"] as Control)
		_tarjetas_dia2[id_p] = info

	var cont_der: Control = lista_requerimientos.get_parent().get_parent().get_parent() as Control
	if cont_der != null:
		var fin2: Dictionary = _crear_banner_finalizar(
			"Contención del Día 2 completada. Evidencia sellada en /home/operador/contencion_dia2.txt.",
			"[ FINALIZAR DÍA 2 ]"
		)
		_banner_dia2_completo = fin2["banner"] as PanelContainer
		_btn_finalizar_dia2 = fin2["btn"] as Button
		cont_der.add_child(_banner_dia2_completo)
		cont_der.move_child(_banner_dia2_completo, mini(2, cont_der.get_child_count() - 1))


func _preparar_misiones_dia3_ui() -> void:
	if not is_instance_valid(lista_requerimientos) or _misiones_dia3 == null:
		return

	var sb_card: StyleBoxFlat = _crear_box(Color(0.067, 0.133, 0.184, 0.92), Color(0.220, 0.569, 0.725, 0.85), 1, 6, 10, 8)
	var sb_cmd: StyleBoxFlat = _crear_box(Color(0.031, 0.063, 0.090, 0.96), Color(0.145, 0.298, 0.384, 0.85), 1, 4, 8, 4)
	var sb_copiar: StyleBoxFlat = _crear_box(Color(0.067, 0.153, 0.204, 0.92), Color(0.220, 0.569, 0.725, 0.85), 1, 4, 8, 3)
	var sb_copiar_h: StyleBoxFlat = _crear_box(Color(0.094, 0.278, 0.290, 0.96), Color(0.133, 0.827, 0.651, 0.98), 1, 4, 8, 3)

	_tarjetas_dia3.clear()
	for paso: Dictionary in MisionesDia3Script.PASOS:
		var id_p: String = str(paso["id"])
		var info: Dictionary = _crear_tarjeta_mision(paso, sb_card, sb_cmd, sb_copiar, sb_copiar_h)
		lista_requerimientos.add_child(info["card"] as Control)
		_tarjetas_dia3[id_p] = info

	var cont_der: Control = lista_requerimientos.get_parent().get_parent().get_parent() as Control
	if cont_der != null:
		var fin3: Dictionary = _crear_banner_finalizar(
			"Análisis forense del Día 3 completado. Evidencia guardada en /home/operador/evidencia_dia3.txt.",
			"[ FINALIZAR DÍA 3 ]"
		)
		_banner_dia3_completo = fin3["banner"] as PanelContainer
		_btn_finalizar_dia3 = fin3["btn"] as Button
		cont_der.add_child(_banner_dia3_completo)
		cont_der.move_child(_banner_dia3_completo, mini(2, cont_der.get_child_count() - 1))


func _preparar_misiones_dia4_ui() -> void:
	if not is_instance_valid(lista_requerimientos) or _misiones_dia4 == null:
		return

	var sb_card: StyleBoxFlat = _crear_box(Color(0.067, 0.133, 0.184, 0.92), Color(0.220, 0.569, 0.725, 0.85), 1, 6, 10, 8)
	var sb_cmd: StyleBoxFlat = _crear_box(Color(0.031, 0.063, 0.090, 0.96), Color(0.145, 0.298, 0.384, 0.85), 1, 4, 8, 4)
	var sb_copiar: StyleBoxFlat = _crear_box(Color(0.067, 0.153, 0.204, 0.92), Color(0.220, 0.569, 0.725, 0.85), 1, 4, 8, 3)
	var sb_copiar_h: StyleBoxFlat = _crear_box(Color(0.094, 0.278, 0.290, 0.96), Color(0.133, 0.827, 0.651, 0.98), 1, 4, 8, 3)

	_tarjetas_dia4.clear()
	for paso: Dictionary in MisionesDia4Script.PASOS:
		var id_p: String = str(paso["id"])
		var info: Dictionary = _crear_tarjeta_mision(paso, sb_card, sb_cmd, sb_copiar, sb_copiar_h)
		lista_requerimientos.add_child(info["card"] as Control)
		_tarjetas_dia4[id_p] = info

	var cont_der: Control = lista_requerimientos.get_parent().get_parent().get_parent() as Control
	if cont_der != null:
		var fin4: Dictionary = _crear_banner_finalizar(
			"Criptografía y ofuscación del Día 4 completadas. Reporte cifrado en /home/operador/reporte_dia4.b64.",
			"[ FINALIZAR DÍA 4 ]"
		)
		_banner_dia4_completo = fin4["banner"] as PanelContainer
		_btn_finalizar_dia4 = fin4["btn"] as Button
		cont_der.add_child(_banner_dia4_completo)
		cont_der.move_child(_banner_dia4_completo, mini(2, cont_der.get_child_count() - 1))


func _preparar_misiones_dia5_ui() -> void:
	if not is_instance_valid(lista_requerimientos) or _misiones_dia5 == null:
		return

	var sb_card: StyleBoxFlat = _crear_box(Color(0.067, 0.133, 0.184, 0.92), Color(0.220, 0.569, 0.725, 0.85), 1, 6, 10, 8)
	var sb_cmd: StyleBoxFlat = _crear_box(Color(0.031, 0.063, 0.090, 0.96), Color(0.145, 0.298, 0.384, 0.85), 1, 4, 8, 4)
	var sb_copiar: StyleBoxFlat = _crear_box(Color(0.067, 0.153, 0.204, 0.92), Color(0.220, 0.569, 0.725, 0.85), 1, 4, 8, 3)
	var sb_copiar_h: StyleBoxFlat = _crear_box(Color(0.094, 0.278, 0.290, 0.96), Color(0.133, 0.827, 0.651, 0.98), 1, 4, 8, 3)

	_tarjetas_dia5.clear()
	for paso: Dictionary in MisionesDia5Script.PASOS:
		var id_p: String = str(paso["id"])
		var info: Dictionary = _crear_tarjeta_mision(paso, sb_card, sb_cmd, sb_copiar, sb_copiar_h)
		lista_requerimientos.add_child(info["card"] as Control)
		_tarjetas_dia5[id_p] = info

	var cont_der: Control = lista_requerimientos.get_parent().get_parent().get_parent() as Control
	if cont_der != null:
		var fin5: Dictionary = _crear_banner_finalizar(
			"Integridad verificada y expediente interno del Día 5 asegurado en /home/operador/reporte_dia5.txt.",
			"[ FINALIZAR DÍA 5 ]"
		)
		_banner_dia5_completo = fin5["banner"] as PanelContainer
		_btn_finalizar_dia5 = fin5["btn"] as Button
		cont_der.add_child(_banner_dia5_completo)
		cont_der.move_child(_banner_dia5_completo, mini(2, cont_der.get_child_count() - 1))


func _preparar_misiones_dia6_ui() -> void:
	if not is_instance_valid(lista_requerimientos) or _misiones_dia6 == null:
		return

	var sb_card: StyleBoxFlat = _crear_box(Color(0.067, 0.133, 0.184, 0.92), Color(0.220, 0.569, 0.725, 0.85), 1, 6, 10, 8)
	var sb_cmd: StyleBoxFlat = _crear_box(Color(0.031, 0.063, 0.090, 0.96), Color(0.145, 0.298, 0.384, 0.85), 1, 4, 8, 4)
	var sb_copiar: StyleBoxFlat = _crear_box(Color(0.067, 0.153, 0.204, 0.92), Color(0.220, 0.569, 0.725, 0.85), 1, 4, 8, 3)
	var sb_copiar_h: StyleBoxFlat = _crear_box(Color(0.094, 0.278, 0.290, 0.96), Color(0.133, 0.827, 0.651, 0.98), 1, 4, 8, 3)

	_tarjetas_dia6.clear()
	for paso: Dictionary in MisionesDia6Script.PASOS:
		var id_p: String = str(paso["id"])
		var info: Dictionary = _crear_tarjeta_mision(paso, sb_card, sb_cmd, sb_copiar, sb_copiar_h)
		lista_requerimientos.add_child(info["card"] as Control)
		_tarjetas_dia6[id_p] = info

	var cont_der: Control = lista_requerimientos.get_parent().get_parent().get_parent() as Control
	if cont_der != null:
		var fin6: Dictionary = _crear_banner_finalizar(
			"Purga nocturna detenida y evidencia protegida en /home/operador/boveda_d6 (modo 400).",
			"[ FINALIZAR DÍA 6 ]"
		)
		_banner_dia6_completo = fin6["banner"] as PanelContainer
		_btn_finalizar_dia6 = fin6["btn"] as Button
		cont_der.add_child(_banner_dia6_completo)
		cont_der.move_child(_banner_dia6_completo, mini(2, cont_der.get_child_count() - 1))


func _preparar_misiones_dia7_ui() -> void:
	if not is_instance_valid(lista_requerimientos) or _misiones_dia7 == null:
		return

	var sb_card: StyleBoxFlat = _crear_box(Color(0.067, 0.133, 0.184, 0.92), Color(0.220, 0.569, 0.725, 0.85), 1, 6, 10, 8)
	var sb_cmd: StyleBoxFlat = _crear_box(Color(0.031, 0.063, 0.090, 0.96), Color(0.145, 0.298, 0.384, 0.85), 1, 4, 8, 4)
	var sb_copiar: StyleBoxFlat = _crear_box(Color(0.067, 0.153, 0.204, 0.92), Color(0.220, 0.569, 0.725, 0.85), 1, 4, 8, 3)
	var sb_copiar_h: StyleBoxFlat = _crear_box(Color(0.094, 0.278, 0.290, 0.96), Color(0.133, 0.827, 0.651, 0.98), 1, 4, 8, 3)

	_tarjetas_dia7.clear()
	for paso: Dictionary in MisionesDia7Script.PASOS:
		var id_p: String = str(paso["id"])
		var info: Dictionary = _crear_tarjeta_mision(paso, sb_card, sb_cmd, sb_copiar, sb_copiar_h)
		lista_requerimientos.add_child(info["card"] as Control)
		_tarjetas_dia7[id_p] = info

	var cont_der: Control = lista_requerimientos.get_parent().get_parent().get_parent() as Control
	if cont_der != null:
		var fin7: Dictionary = _crear_banner_finalizar(
			"Reescritura de conciencia expuesta: expediente maestro de Proyecto Quimera sellado con SHA-256 en boveda_d6.",
			"[ FINALIZAR DÍA 7 ]"
		)
		_banner_dia7_completo = fin7["banner"] as PanelContainer
		_btn_finalizar_dia7 = fin7["btn"] as Button
		cont_der.add_child(_banner_dia7_completo)
		cont_der.move_child(_banner_dia7_completo, mini(2, cont_der.get_child_count() - 1))


func _procesar_resultado_dia(dia: int, mision: Object, linea: String, resultado: Dictionary, cwd_actual: String) -> void:
	var res: Dictionary = mision.call("evaluar_comando", linea, resultado, cwd_actual, shell_vfs) as Dictionary
	if not bool(res.get("cambio", false)):
		return
	var d_int: int = int(res.get("delta_integridad", 0))
	var d_ame: int = int(res.get("delta_amenaza", 0))
	if d_int != 0 or d_ame != 0:
		actualizar_barras_estado(clampi(integridad_actual + d_int, 0, 100), clampi(amenaza_actual + d_ame, 0, 100))
	aplicar_permisos_dia(dia)
	var cfg: Dictionary = CONFIG_DIAS.get(dia, {}) as Dictionary
	var tipo_default: String = str(cfg.get("tipo_msg_default", "pts"))
	var fmt_alerta: String = str(cfg.get("toast_alerta", "[!] Interrupción del intruso en NODE-S7 (Amenaza: %d%% | Integridad: %d%%)"))
	var msgs_raw: Variant = res.get("mensajes_hacker", [])
	var hubo_alerta: bool = false
	if msgs_raw is Array:
		for item_m: Variant in (msgs_raw as Array):
			if item_m is Dictionary:
				var md: Dictionary = item_m as Dictionary
				inyectar_mensaje_hacker(str(md.get("texto", "")), str(md.get("tipo", tipo_default)), false)
				if bool(md.get("alerta_audio", false)):
					_reproducir_audio_alerta_intruso()
				hubo_alerta = true
				if is_instance_valid(toast_alerta):
					toast_alerta.text = fmt_alerta % [amenaza_actual, integridad_actual]
	if bool(mision.call("esta_completo")) and is_instance_valid(toast_alerta):
		toast_alerta.text = str(cfg.get("toast_completo", "[OK] Día %d completado — Listo para finalizar" % dia))
	elif dia == 3 and not hubo_alerta and d_ame < 0 and is_instance_valid(toast_alerta):
		toast_alerta.text = "[OK] Amenaza mitigada parcialmente (%d%%) — Sigue el rastro" % amenaza_actual


func _actualizar_misiones_ui() -> void:
	var es_dia1: bool = (dia_actual == 1)
	var es_dia2: bool = (dia_actual == 2)
	var es_dia3: bool = (dia_actual == 3)
	var es_dia4: bool = (dia_actual == 4)
	var es_dia5: bool = (dia_actual == 5)
	var es_dia6: bool = (dia_actual == 6)
	var es_dia7: bool = (dia_actual == 7)
	var fase2_dia2: bool = (_misiones_dia2 != null and _misiones_dia2.fase2_desbloqueada)
	var en_auditor: bool = _es_modo_auditor()

	for ctrl: Control in _tarjetas_eventos_orig:
		if is_instance_valid(ctrl):
			ctrl.visible = (not es_dia1 and not es_dia2 and not es_dia3 and not es_dia4 and not es_dia5 and not es_dia6 and not es_dia7)

	if _estilo_badge_pend == null:
		_estilo_badge_pend = _crear_box(Color(0.286, 0.212, 0.075, 0.92), Color(0.941, 0.722, 0.286, 0.92), 1, 3, 6, 2)
	if _estilo_badge_hecho == null:
		_estilo_badge_hecho = _crear_box(Color(0.067, 0.255, 0.196, 0.95), Color(0.133, 0.827, 0.651, 0.98), 1, 3, 6, 2)
	var sb_pend: StyleBoxFlat = _estilo_badge_pend
	var sb_hecho: StyleBoxFlat = _estilo_badge_hecho

	for id_p: String in _tarjetas_dia1.keys():
		var info: Dictionary = _tarjetas_dia1[id_p] as Dictionary
		var card: Control = info.get("card") as Control
		var badge: PanelContainer = info.get("badge") as PanelContainer
		var lbl_est: Label = info.get("lbl_est") as Label
		if is_instance_valid(card):
			card.visible = es_dia1
		if _misiones_dia1 == null or not is_instance_valid(badge) or not is_instance_valid(lbl_est):
			continue
		var hecho: bool = bool(_misiones_dia1.estado.get(id_p, false))
		lbl_est.text = "[ HECHO ]" if hecho else "[ PENDIENTE ]"
		lbl_est.add_theme_color_override("font_color", Color(0.133, 0.827, 0.651, 1.0) if hecho else Color(0.969, 0.800, 0.427, 1.0))
		badge.add_theme_stylebox_override("panel", sb_hecho if hecho else sb_pend)
		_aplicar_modo_tarjeta(info, hecho, en_auditor)

	if is_instance_valid(_banner_alerta_dia2):
		_banner_alerta_dia2.visible = (es_dia2 and fase2_dia2)

	for id_p2: String in _tarjetas_dia2.keys():
		var info2: Dictionary = _tarjetas_dia2[id_p2] as Dictionary
		var card2: Control = info2.get("card") as Control
		var badge2: PanelContainer = info2.get("badge") as PanelContainer
		var lbl_est2: Label = info2.get("lbl_est") as Label
		var fase_p: int = int(info2.get("fase", 1))
		if is_instance_valid(card2):
			card2.visible = es_dia2 and (fase_p == 1 or fase2_dia2)
		if _misiones_dia2 == null or not is_instance_valid(badge2) or not is_instance_valid(lbl_est2):
			continue
		var hecho2: bool = bool(_misiones_dia2.estado.get(id_p2, false))
		lbl_est2.text = "[ HECHO ]" if hecho2 else "[ PENDIENTE ]"
		lbl_est2.add_theme_color_override("font_color", Color(0.133, 0.827, 0.651, 1.0) if hecho2 else Color(0.969, 0.800, 0.427, 1.0))
		badge2.add_theme_stylebox_override("panel", sb_hecho if hecho2 else sb_pend)
		_aplicar_modo_tarjeta(info2, hecho2, en_auditor)

	var completo_dia1: bool = es_dia1 and _misiones_dia1 != null and _misiones_dia1.esta_completo()
	if is_instance_valid(_banner_dia1_completo):
		_banner_dia1_completo.visible = completo_dia1
	if is_instance_valid(_btn_finalizar_dia1):
		_btn_finalizar_dia1.visible = completo_dia1
		_btn_finalizar_dia1.disabled = not completo_dia1

	var completo_dia2: bool = es_dia2 and _misiones_dia2 != null and _misiones_dia2.esta_completo()
	if is_instance_valid(_banner_dia2_completo):
		_banner_dia2_completo.visible = completo_dia2
	if is_instance_valid(_btn_finalizar_dia2):
		_btn_finalizar_dia2.visible = completo_dia2
		_btn_finalizar_dia2.disabled = not completo_dia2

	for id_p3: String in _tarjetas_dia3.keys():
		var info3: Dictionary = _tarjetas_dia3[id_p3] as Dictionary
		var card3: Control = info3.get("card") as Control
		var badge3: PanelContainer = info3.get("badge") as PanelContainer
		var lbl_est3: Label = info3.get("lbl_est") as Label
		if is_instance_valid(card3):
			card3.visible = es_dia3
		if _misiones_dia3 == null or not is_instance_valid(badge3) or not is_instance_valid(lbl_est3):
			continue
		var hecho3: bool = bool(_misiones_dia3.estado.get(id_p3, false))
		lbl_est3.text = "[ HECHO ]" if hecho3 else "[ PENDIENTE ]"
		lbl_est3.add_theme_color_override("font_color", Color(0.133, 0.827, 0.651, 1.0) if hecho3 else Color(0.969, 0.800, 0.427, 1.0))
		badge3.add_theme_stylebox_override("panel", sb_hecho if hecho3 else sb_pend)
		_aplicar_modo_tarjeta(info3, hecho3, en_auditor)

	var completo_dia3: bool = es_dia3 and _misiones_dia3 != null and _misiones_dia3.esta_completo()
	if is_instance_valid(_banner_dia3_completo):
		_banner_dia3_completo.visible = completo_dia3
	if is_instance_valid(_btn_finalizar_dia3):
		_btn_finalizar_dia3.visible = completo_dia3
		_btn_finalizar_dia3.disabled = not completo_dia3

	for id_p4: String in _tarjetas_dia4.keys():
		var info4: Dictionary = _tarjetas_dia4[id_p4] as Dictionary
		var card4: Control = info4.get("card") as Control
		var badge4: PanelContainer = info4.get("badge") as PanelContainer
		var lbl_est4: Label = info4.get("lbl_est") as Label
		if is_instance_valid(card4):
			card4.visible = es_dia4
		if _misiones_dia4 == null or not is_instance_valid(badge4) or not is_instance_valid(lbl_est4):
			continue
		var hecho4: bool = bool(_misiones_dia4.estado.get(id_p4, false))
		lbl_est4.text = "[ HECHO ]" if hecho4 else "[ PENDIENTE ]"
		lbl_est4.add_theme_color_override("font_color", Color(0.133, 0.827, 0.651, 1.0) if hecho4 else Color(0.969, 0.800, 0.427, 1.0))
		badge4.add_theme_stylebox_override("panel", sb_hecho if hecho4 else sb_pend)
		_aplicar_modo_tarjeta(info4, hecho4, en_auditor)

	var completo_dia4: bool = es_dia4 and _misiones_dia4 != null and _misiones_dia4.esta_completo()
	if is_instance_valid(_banner_dia4_completo):
		_banner_dia4_completo.visible = completo_dia4
	if is_instance_valid(_btn_finalizar_dia4):
		_btn_finalizar_dia4.visible = completo_dia4
		_btn_finalizar_dia4.disabled = not completo_dia4

	for id_p5: String in _tarjetas_dia5.keys():
		var info5: Dictionary = _tarjetas_dia5[id_p5] as Dictionary
		var card5: Control = info5.get("card") as Control
		var badge5: PanelContainer = info5.get("badge") as PanelContainer
		var lbl_est5: Label = info5.get("lbl_est") as Label
		if is_instance_valid(card5):
			card5.visible = es_dia5
		if _misiones_dia5 == null or not is_instance_valid(badge5) or not is_instance_valid(lbl_est5):
			continue
		var hecho5: bool = bool(_misiones_dia5.estado.get(id_p5, false))
		lbl_est5.text = "[ HECHO ]" if hecho5 else "[ PENDIENTE ]"
		lbl_est5.add_theme_color_override("font_color", Color(0.133, 0.827, 0.651, 1.0) if hecho5 else Color(0.969, 0.800, 0.427, 1.0))
		badge5.add_theme_stylebox_override("panel", sb_hecho if hecho5 else sb_pend)
		_aplicar_modo_tarjeta(info5, hecho5, en_auditor)

	var completo_dia5: bool = es_dia5 and _misiones_dia5 != null and _misiones_dia5.esta_completo()
	if is_instance_valid(_banner_dia5_completo):
		_banner_dia5_completo.visible = completo_dia5
	if is_instance_valid(_btn_finalizar_dia5):
		_btn_finalizar_dia5.visible = completo_dia5
		_btn_finalizar_dia5.disabled = not completo_dia5

	for id_p6: String in _tarjetas_dia6.keys():
		var info6: Dictionary = _tarjetas_dia6[id_p6] as Dictionary
		var card6: Control = info6.get("card") as Control
		var badge6: PanelContainer = info6.get("badge") as PanelContainer
		var lbl_est6: Label = info6.get("lbl_est") as Label
		if is_instance_valid(card6):
			card6.visible = es_dia6
		if _misiones_dia6 == null or not is_instance_valid(badge6) or not is_instance_valid(lbl_est6):
			continue
		var hecho6: bool = bool(_misiones_dia6.estado.get(id_p6, false))
		lbl_est6.text = "[ HECHO ]" if hecho6 else "[ PENDIENTE ]"
		lbl_est6.add_theme_color_override("font_color", Color(0.133, 0.827, 0.651, 1.0) if hecho6 else Color(0.969, 0.800, 0.427, 1.0))
		badge6.add_theme_stylebox_override("panel", sb_hecho if hecho6 else sb_pend)
		_aplicar_modo_tarjeta(info6, hecho6, en_auditor)

	var completo_dia6: bool = es_dia6 and _misiones_dia6 != null and _misiones_dia6.esta_completo()
	if is_instance_valid(_banner_dia6_completo):
		_banner_dia6_completo.visible = completo_dia6
	if is_instance_valid(_btn_finalizar_dia6):
		_btn_finalizar_dia6.visible = completo_dia6
		_btn_finalizar_dia6.disabled = not completo_dia6

	for id_p7: String in _tarjetas_dia7.keys():
		var info7: Dictionary = _tarjetas_dia7[id_p7] as Dictionary
		var card7: Control = info7.get("card") as Control
		var badge7: PanelContainer = info7.get("badge") as PanelContainer
		var lbl_est7: Label = info7.get("lbl_est") as Label
		if is_instance_valid(card7):
			card7.visible = es_dia7
		if _misiones_dia7 == null or not is_instance_valid(badge7) or not is_instance_valid(lbl_est7):
			continue
		var hecho7: bool = bool(_misiones_dia7.estado.get(id_p7, false))
		lbl_est7.text = "[ HECHO ]" if hecho7 else "[ PENDIENTE ]"
		lbl_est7.add_theme_color_override("font_color", Color(0.133, 0.827, 0.651, 1.0) if hecho7 else Color(0.969, 0.800, 0.427, 1.0))
		badge7.add_theme_stylebox_override("panel", sb_hecho if hecho7 else sb_pend)
		_aplicar_modo_tarjeta(info7, hecho7, en_auditor)

	var completo_dia7: bool = es_dia7 and _misiones_dia7 != null and _misiones_dia7.esta_completo()
	if is_instance_valid(_banner_dia7_completo):
		_banner_dia7_completo.visible = completo_dia7
	if is_instance_valid(_btn_finalizar_dia7):
		_btn_finalizar_dia7.visible = completo_dia7
		_btn_finalizar_dia7.disabled = not completo_dia7

	if is_instance_valid(lista_requerimientos):
		lista_requerimientos.queue_sort()


func _preparar_modal_intrusion_ui() -> void:
	if is_instance_valid(_overlay_modal_intrusion):
		return
	_overlay_modal_intrusion = ColorRect.new()
	_overlay_modal_intrusion.name = "OverlayModalIntrusion"
	_overlay_modal_intrusion.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay_modal_intrusion.color = Color(0.03, 0.01, 0.02, 0.78)
	_overlay_modal_intrusion.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay_modal_intrusion.visible = false
	_overlay_modal_intrusion.z_index = 100

	var centro: CenterContainer = CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay_modal_intrusion.add_child(centro)

	_estilo_borde_modal_intrusion = _crear_box(Color(0.110, 0.039, 0.055, 0.98), Color(0.937, 0.267, 0.267, 1.0), 2, 8, 26, 22)
	_panel_modal_intrusion = PanelContainer.new()
	_panel_modal_intrusion.custom_minimum_size = Vector2(560, 0)
	_panel_modal_intrusion.add_theme_stylebox_override("panel", _estilo_borde_modal_intrusion)
	centro.add_child(_panel_modal_intrusion)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	_panel_modal_intrusion.add_child(vbox)

	var banner_sup: PanelContainer = PanelContainer.new()
	banner_sup.add_theme_stylebox_override(
		"panel",
		_crear_box(Color(0.320, 0.070, 0.090, 0.95), Color(0.961, 0.620, 0.043, 0.95), 1, 5, 12, 8)
	)
	var lbl_tit: Label = Label.new()
	lbl_tit.text = "[!] ALERTA CRÍTICA — INTRUSIÓN DETECTADA"
	lbl_tit.add_theme_font_override("font", FUENTE_MONO)
	lbl_tit.add_theme_font_size_override("font_size", 14)
	lbl_tit.add_theme_color_override("font_color", Color(1.0, 0.88, 0.82, 1.0))
	lbl_tit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_tit.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	banner_sup.add_child(lbl_tit)
	vbox.add_child(banner_sup)

	var lbl_cuerpo: Label = Label.new()
	lbl_cuerpo.text = "Se ha detectado una conexión no autorizada desde la IP 10.7.0.15 hacia el puerto 2323/tcp en NODE-S7. El protocolo de contención ha sido activado. Revisa tus nuevos objetivos en MoviHistoria."
	lbl_cuerpo.add_theme_font_size_override("font_size", 13)
	lbl_cuerpo.add_theme_color_override("font_color", Color(0.95, 0.91, 0.92, 1.0))
	lbl_cuerpo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_cuerpo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(lbl_cuerpo)

	var fila_btn: HBoxContainer = HBoxContainer.new()
	fila_btn.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(fila_btn)

	_btn_iniciar_contencion = Button.new()
	_btn_iniciar_contencion.name = "BtnIniciarContencion"
	_btn_iniciar_contencion.text = "[ INICIAR CONTENCIÓN ]"
	_btn_iniciar_contencion.focus_mode = Control.FOCUS_NONE
	_btn_iniciar_contencion.add_theme_font_override("font", FUENTE_MONO)
	_btn_iniciar_contencion.add_theme_font_size_override("font_size", 12)
	_btn_iniciar_contencion.add_theme_color_override("font_color", Color(0.08, 0.02, 0.02, 1.0))
	_btn_iniciar_contencion.add_theme_color_override("font_hover_color", Color(0.05, 0.01, 0.01, 1.0))
	_btn_iniciar_contencion.add_theme_stylebox_override("normal", _crear_box(Color(0.937, 0.267, 0.267, 0.96), Color(0.961, 0.620, 0.043, 1.0), 1, 5, 18, 8))
	_btn_iniciar_contencion.add_theme_stylebox_override("hover", _crear_box(Color(0.961, 0.620, 0.043, 1.0), Color(1.0, 0.85, 0.45, 1.0), 1, 5, 18, 8))
	_btn_iniciar_contencion.add_theme_stylebox_override("pressed", _crear_box(Color(0.80, 0.20, 0.20, 1.0), Color(0.961, 0.620, 0.043, 1.0), 1, 5, 18, 8))
	_btn_iniciar_contencion.pressed.connect(confirmar_contencion_dia2)
	fila_btn.add_child(_btn_iniciar_contencion)

	add_child(_overlay_modal_intrusion)


func _reproducir_audio_alerta_intruso() -> void:
	if not is_instance_valid(audio_alerta_intruso):
		return
	var stream: AudioStream = null
	if ResourceLoader.exists(RUTA_AUDIO_ALERTA_INTRUSO):
		stream = load(RUTA_AUDIO_ALERTA_INTRUSO) as AudioStream
	if stream == null and FileAccess.file_exists(RUTA_AUDIO_ALERTA_INTRUSO):
		stream = AudioStreamWAV.load_from_file(RUTA_AUDIO_ALERTA_INTRUSO)
	if stream == null:
		return
	audio_alerta_intruso.stop()
	audio_alerta_intruso.stream = stream
	audio_alerta_intruso.play()


func mostrar_modal_intrusion_dia2() -> void:
	_preparar_modal_intrusion_ui()
	actualizar_barras_estado(92, 45)
	if is_instance_valid(toast_alerta):
		toast_alerta.text = "[!] ALERTA CRÍTICA: Acceso no autorizado detectado en NODE-S7"
	_reproducir_audio_alerta_intruso()
	if is_instance_valid(_overlay_modal_intrusion):
		_overlay_modal_intrusion.visible = true
		_overlay_modal_intrusion.move_to_front()
	if _tween_pulso_alerta != null and _tween_pulso_alerta.is_valid():
		_tween_pulso_alerta.kill()
	if _estilo_borde_modal_intrusion != null:
		var rojo: Color = Color(0.937, 0.267, 0.267, 1.0)
		var ambar: Color = Color(0.961, 0.620, 0.043, 1.0)
		_tween_pulso_alerta = create_tween()
		_tween_pulso_alerta.set_loops()
		_tween_pulso_alerta.tween_property(_estilo_borde_modal_intrusion, "border_color", ambar, 0.45)
		_tween_pulso_alerta.tween_property(_estilo_borde_modal_intrusion, "border_color", rojo, 0.45)


func confirmar_contencion_dia2() -> void:
	if _tween_pulso_alerta != null and _tween_pulso_alerta.is_valid():
		_tween_pulso_alerta.kill()
		_tween_pulso_alerta = null
	if is_instance_valid(_overlay_modal_intrusion):
		_overlay_modal_intrusion.visible = false
	if _misiones_dia2 != null:
		_misiones_dia2.confirmar_inicio_contencion()
	actualizar_barras_estado(92, 45)
	aplicar_permisos_dia(2)
	if is_instance_valid(toast_alerta):
		toast_alerta.text = "[!] Intrusión activa en NODE-S7 — Contención en curso"
	inyectar_mensaje_hacker(
		"\"Buen intento, operador. Creí que nadie miraba los logs en este turno.\"\n\"...¿Por qué creen que el puerto 2323 seguía abierto? Pregúntale a quien firmó el despliegue.\"",
		"broadcast",
		false
	)


func inyectar_mensaje_hacker(texto: String, tipo: String = "broadcast", aplicar_tension: bool = false) -> void:
	var registro: Dictionary = {"texto": texto, "tipo": tipo}
	_historial_mensajes_hacker.append(registro)
	if aplicar_tension and dia_actual == 2 and _misiones_dia2 != null and _misiones_dia2.fase2_desbloqueada and not _misiones_dia2.esta_completo():
		actualizar_barras_estado(maxi(20, integridad_actual - 2), mini(95, amenaza_actual + 4))
	if is_instance_valid(_app_terminal):
		_app_terminal.imprimir_mensaje_hacker(texto, tipo)
	else:
		_cola_mensajes_hacker.append(registro)


func _vaciar_cola_mensajes_hacker() -> void:
	if not is_instance_valid(_app_terminal) or _cola_mensajes_hacker.is_empty():
		return
	for item: Dictionary in _cola_mensajes_hacker:
		_app_terminal.imprimir_mensaje_hacker(str(item.get("texto", "")), str(item.get("tipo", "broadcast")))
	_cola_mensajes_hacker.clear()
