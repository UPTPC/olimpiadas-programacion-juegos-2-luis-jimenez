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
@export var modo_prueba_sin_restricciones: bool = true

const VentanaBaseScript = preload("res://scripts/ventana_base.gd")
const ShellLinuxScript = preload("res://scripts/shell_linux.gd")
const AppTerminalScript = preload("res://scripts/app_terminal.gd")
const AppArchivosScript = preload("res://scripts/app_archivos.gd")
const ESCENA_VENTANA_BASE: PackedScene = preload("res://scenes/ventana_base.tscn")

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
	4: "Contención de Amenazas",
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
@onready var barra_integridad: ProgressBar = %BarraIntegridad
@onready var barra_amenaza: ProgressBar = %BarraAmenaza
@onready var boton_inicio_e: Button = %BotonInicioE
@onready var barra_tareas: HBoxContainer = %BarraTareas
@onready var toast_alerta: Label = %TextoAlertaToast
@onready var timer_reloj: Timer = %TimerReloj

@onready var panel_lanzador: PanelContainer = %PanelLanzador
@onready var campo_buscar_apps: LineEdit = %CampoBuscarApps
@onready var lista_apps_lanzador: VBoxContainer = %ListaAppsLanzador

@onready var icono_terminal: Button = %IconoTerminal
@onready var icono_archivos: Button = %IconoArchivos
@onready var icono_papelera: Button = %IconoPapelera

@onready var btn_dia_1: Button = %BtnDia1
@onready var btn_dia_2: Button = %BtnDia2
@onready var btn_dia_3: Button = %BtnDia3
@onready var btn_dia_4: Button = %BtnDia4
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
var _estilo_lanzador_hover: StyleBoxFlat = null
var _estilo_badge_restringido: StyleBoxFlat = null

var shell_vfs: ShellLinuxScript = null
var _app_terminal: AppTerminalScript = null
var _app_archivos: AppArchivosScript = null
var _ventanas_apps: Dictionary = {}
var _estado_ventanas: Dictionary = {"movihistoria": "activa"}
var _indicadores_dock: Dictionary = {}
var _apps_filtradas: Array[Dictionary] = []
var _offset_cascada: int = 0


func _ready() -> void:
	shell_vfs = ShellLinuxScript.new("soporte", "elysium-s7-node01", "/home/soporte")
	shell_vfs.configurar_permisos_dia(dia_actual, modo_prueba_sin_restricciones)
	_preparar_estilos_dinamicos()
	_preparar_indicadores_dock()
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
	_refrescar_dock_estados()
	if is_instance_valid(timer_reloj):
		timer_reloj.timeout.connect(_actualizar_reloj)
		timer_reloj.start()
	_actualizar_reloj()
	if get_tree() != null and get_tree().has_meta("dia_campana"):
		dia_actual = maxi(1, int(get_tree().get_meta("dia_campana")))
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
	var dias_btns: Array[Button] = [btn_dia_1, btn_dia_2, btn_dia_3, btn_dia_4]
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
	_poblar_lanzador("")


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
	panel_lanzador.visible = true
	panel_lanzador.move_to_front()
	if is_instance_valid(campo_buscar_apps):
		campo_buscar_apps.text = ""
		_poblar_lanzador("")
		campo_buscar_apps.grab_focus()


func cerrar_lanzador() -> void:
	if is_instance_valid(panel_lanzador):
		panel_lanzador.visible = false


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
	lbl_desc.add_theme_font_size_override("font_size", 10)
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
		lbl_b.add_theme_font_size_override("font_size", 10)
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

	var ventana: VentanaBaseScript = _obtener_o_crear_ventana(id_app, datos)
	if is_instance_valid(ventana):
		if ventana.visible:
			ventana.traer_al_frente()
		else:
			ventana.abrir_o_restaurar()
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
				cuerpo.add_child(term)
				_app_terminal = term
			"archivos":
				var arch: AppArchivosScript = AppArchivosScript.new(shell_vfs, "/home/soporte")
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
	win.position = Vector2(180.0 + paso, 36.0 + paso)
	if id_app == "archivos":
		win.size = Vector2(760.0, 448.0)
	elif id_app == "terminal":
		win.size = Vector2(640.0, 400.0)
	else:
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
	if is_instance_valid(pager_1):
		pager_1.add_theme_stylebox_override("normal", _estilo_dia_activo if escritorio == 1 else _estilo_dia_normal)
	if is_instance_valid(pager_2):
		pager_2.add_theme_stylebox_override("normal", _estilo_dia_activo if escritorio == 2 else _estilo_dia_normal)


func _on_ventana_enfocada(id_win: String) -> void:
	for k: String in _estado_ventanas.keys():
		if str(_estado_ventanas[k]) == "activa" and k != id_win:
			_estado_ventanas[k] = "abierta"
	_estado_ventanas[id_win] = "activa"
	_refrescar_dock_estados()
	if id_win == "terminal" and is_instance_valid(_app_terminal):
		_app_terminal.call_deferred("enfocar_entrada")


func _on_ventana_minimizada(id_win: String) -> void:
	_estado_ventanas[id_win] = "minimizada"
	_refrescar_dock_estados()


func _on_ventana_cerrada(id_win: String) -> void:
	_estado_ventanas[id_win] = "cerrada"
	_refrescar_dock_estados()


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
	dia_cambiado.emit(dia_seguro)


func _on_dia_cambiado(nuevo_dia: int) -> void:
	aplicar_permisos_dia(nuevo_dia)


func aplicar_permisos_dia(dia: int) -> void:
	var dia_seguro: int = maxi(1, dia)
	dia_actual = dia_seguro
	if shell_vfs != null:
		shell_vfs.configurar_permisos_dia(dia_seguro, modo_prueba_sin_restricciones)
	var mostrar_estado: bool = modo_prueba_sin_restricciones or dia_seguro >= 2
	if is_instance_valid(panel_estado_barras):
		panel_estado_barras.visible = mostrar_estado
	if is_instance_valid(barra_integridad):
		barra_integridad.visible = mostrar_estado
	if is_instance_valid(barra_amenaza):
		barra_amenaza.visible = mostrar_estado

	var desc_dia: String = str(DESCRIPCIONES_DIA.get(dia_seguro, "Operación Activa"))
	if is_instance_valid(titulo_requerimientos):
		titulo_requerimientos.text = "SECUENCIA DE EVENTOS — DÍA %d · %s" % [dia_seguro, desc_dia.to_upper()]
	if is_instance_valid(estado_operaciones):
		var modo: String = "CONTENCIÓN DE INTRUSIÓN ACTIVA" if mostrar_estado else "AUDITORÍA DE SEGURIDAD EN CURSO"
		estado_operaciones.text = "ESTADO DE OPERACIONES: %s  |  EVENTOS: 4" % modo
	if is_instance_valid(usuario_nivel):
		usuario_nivel.text = "OPERADOR: %s\n[Nivel %d · %s]" % [usuario_actual, nivel_actual, rol_actual]
	if is_instance_valid(telemetria_barra):
		var cpu: int = clampi(14 + (dia_seguro - 1) * 16, 10, 95)
		var ram: float = clampf(3.2 + float(dia_seguro - 1) * 0.9, 1.8, 7.6)
		telemetria_barra.text = "CPU: %d%%  |  RAM: %.1f GB / 8.0 GB  |  RED: SEC7-LAN (CIFRADO)" % [cpu, ram]
	if is_instance_valid(toast_alerta):
		toast_alerta.text = (
			"[!] Alerta: Amenaza activa detectada — Día %d" % dia_seguro
			if mostrar_estado
			else "[!] Alerta: Sector Siete en modo auditoría"
		)
	var dias_btns: Array[Button] = [btn_dia_1, btn_dia_2, btn_dia_3, btn_dia_4]
	for idx: int in range(dias_btns.size()):
		var btn: Button = dias_btns[idx]
		if is_instance_valid(btn):
			btn.add_theme_stylebox_override("normal", _estilo_dia_activo if (idx + 1) == dia_seguro else _estilo_dia_normal)
	_refrescar_dock_estados()
	if is_instance_valid(campo_buscar_apps):
		_poblar_lanzador(campo_buscar_apps.text)


func actualizar_integridad(valor: float) -> void:
	if is_instance_valid(barra_integridad):
		barra_integridad.value = clampf(valor, 0.0, 100.0)


func actualizar_amenaza(valor: float) -> void:
	if is_instance_valid(barra_amenaza):
		barra_amenaza.value = clampf(valor, 0.0, 100.0)
