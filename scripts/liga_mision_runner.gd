extends Control

const LigaTelemetriaScript = preload("res://scripts/liga_telemetria.gd")
const LigaCtfFsScript = preload("res://scripts/liga_ctf_fs.gd")
const ESCENA_LIGA: String = "res://scenes/liga_sector7.tscn"
const OLEADA_ID_DEFAULT: String = "ctf_forense_01"

const RUTA_APP_ARCHIVOS: String = "res://scripts/liga_app_archivos.gd"
const RUTA_APP_EVIDENCIAS: String = "res://scripts/liga_app_evidencias.gd"
const RUTA_APP_NOTAS: String = "res://scripts/liga_app_notas.gd"

# Paleta Elysium OS // Sector Siete (alineada a escritorio_os.tscn, aislada de campaña).
const TEX_STATUS_OK: Texture2D = preload("res://assets/icons/ui/status_ok.svg")
const TEX_STATUS_PENDING: Texture2D = preload("res://assets/icons/ui/status_pending.svg")
const TEX_WIN_MAX: Texture2D = preload("res://assets/icons/ui/win_maximize.svg")
const TEX_WIN_RESTORE: Texture2D = preload("res://assets/icons/ui/win_restore.svg")

const TAMANO_MIN_VENTANA: Vector2 = Vector2(320.0, 220.0)
const TAMANO_GRIP_ESQUINA: float = 18.0


class GripEsquina extends Control:
	func _init() -> void:
		mouse_default_cursor_shape = Control.CURSOR_FDIAGSIZE
		mouse_filter = Control.MOUSE_FILTER_STOP
		tooltip_text = "Redimensionar ventana"

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var col: Color = Color(0.239, 0.682, 0.914, 0.68)
		draw_line(Vector2(w - 3.0, h - 13.0), Vector2(w - 13.0, h - 3.0), col, 1.5, true)
		draw_line(Vector2(w - 3.0, h - 8.5), Vector2(w - 8.5, h - 3.0), col, 1.5, true)
		draw_line(Vector2(w - 3.0, h - 4.0), Vector2(w - 4.0, h - 3.0), col, 1.5, true)

const COL_PANEL_BG: Color = Color(0.106, 0.129, 0.165, 0.92)
const COL_TERMINAL_BG: Color = Color(0.055, 0.075, 0.102, 0.95)
const COL_TITLEBAR_BG: Color = Color(0.086, 0.106, 0.133, 0.96)
const COL_TITLEBAR_FOCUS: Color = Color(0.102, 0.153, 0.212, 0.98)
const COL_BARRA_BG: Color = Color(0.086, 0.106, 0.133, 0.92)
const COL_SURFACE_SEC: Color = Color(0.086, 0.106, 0.133, 0.96)
const COL_HOVER_SEC: Color = Color(0.118, 0.161, 0.220, 1.0)
const COL_BORDE_SEC: Color = Color(0.188, 0.212, 0.239, 1.0)
const COL_ACENTO: Color = Color(0.239, 0.682, 0.914, 1.0)
const COL_ACENTO_HOVER: Color = Color(0.345, 0.753, 0.961, 1.0)
const COL_ACENTO_SOFT: Color = Color(0.239, 0.682, 0.914, 0.18)
const COL_AMBAR: Color = Color(0.92, 0.67, 0.28, 1.0)
const COL_VERDE: Color = Color(0.32, 0.82, 0.54, 1.0)
const COL_VERDE_HOVER: Color = Color(0.40, 0.88, 0.60, 1.0)
const COL_ROJO: Color = Color(0.95, 0.42, 0.40, 1.0)
const COL_TEXTO_PRI: Color = Color(0.902, 0.929, 0.953, 1.0)
const COL_TEXTO_SEC: Color = Color(0.545, 0.580, 0.620, 1.0)
const COL_TEXTO_OSCURO: Color = Color(0.051, 0.067, 0.090, 1.0)

const HISTORIAL_MAX: int = 80

# TopBar OS
@onready var barra_superior: PanelContainer = %BarraSuperior
@onready var etiqueta_titulo_sup: Label = %EtiquetaTituloSup
@onready var chip_reto: PanelContainer = %ChipReto
@onready var etiqueta_chip_reto: Label = %EtiquetaChipReto
@onready var etiqueta_sesion_sup: Label = %EtiquetaSesionSup
@onready var etiqueta_cronometro: Label = %EtiquetaCronometro
@onready var etiqueta_reintentos: Label = %EtiquetaReintentos
@onready var etiqueta_nonce: Label = %EtiquetaNonce
@onready var boton_volver: Button = %BotonVolver

# Desktop & iconos
@onready var desktop_area: Control = %DesktopArea
@onready var icono_terminal: Button = %IconoTerminal
@onready var icono_archivos: Button = %IconoArchivos
@onready var icono_evidencias: Button = %IconoEvidencias
@onready var icono_notas: Button = %IconoNotas
@onready var icono_validador: Button = %IconoValidador

# Ventanas y barras de título
@onready var ventana_terminal: PanelContainer = %VentanaTerminal
@onready var barra_titulo_terminal: PanelContainer = %BarraTituloTerminal
@onready var titulo_ventana_terminal: Label = %TituloVentanaTerminal
@onready var btn_min_terminal: Button = %BtnMinTerminal
@onready var btn_max_terminal: Button = %BtnMaxTerminal
@onready var btn_cerrar_terminal: Button = %BtnCerrarTerminal

@onready var ventana_archivos: PanelContainer = %VentanaArchivos
@onready var barra_titulo_archivos: PanelContainer = %BarraTituloArchivos
@onready var btn_min_archivos: Button = %BtnMinArchivos
@onready var btn_max_archivos: Button = %BtnMaxArchivos
@onready var btn_cerrar_archivos: Button = %BtnCerrarArchivos
@onready var contenedor_archivos: MarginContainer = %ContenedorArchivos

@onready var ventana_evidencias: PanelContainer = %VentanaEvidencias
@onready var barra_titulo_evidencias: PanelContainer = %BarraTituloEvidencias
@onready var btn_min_evidencias: Button = %BtnMinEvidencias
@onready var btn_max_evidencias: Button = %BtnMaxEvidencias
@onready var btn_cerrar_evidencias: Button = %BtnCerrarEvidencias
@onready var contenedor_evidencias: MarginContainer = %ContenedorEvidencias

@onready var ventana_notas: PanelContainer = %VentanaNotas
@onready var barra_titulo_notas: PanelContainer = %BarraTituloNotas
@onready var btn_min_notas: Button = %BtnMinNotas
@onready var btn_max_notas: Button = %BtnMaxNotas
@onready var btn_cerrar_notas: Button = %BtnCerrarNotas
@onready var contenedor_notas: MarginContainer = %ContenedorNotas

@onready var ventana_validador: PanelContainer = %VentanaValidador
@onready var barra_titulo_validador: PanelContainer = %BarraTituloValidador
@onready var btn_min_validador: Button = %BtnMinValidador
@onready var btn_max_validador: Button = %BtnMaxValidador
@onready var btn_cerrar_validador: Button = %BtnCerrarValidador

# Terminal
@onready var salida_terminal: RichTextLabel = %SalidaTerminal
@onready var prompt_terminal: Label = %PromptTerminal
@onready var input_terminal: LineEdit = %InputTerminal

# Validador CTF
@onready var titulo_oleada: Label = %TituloOleada
@onready var subtitulo_oleada: Label = %SubtituloOleada
@onready var lista_checks: VBoxContainer = %ListaChecks
@onready var input_bandera: LineEdit = %InputBandera
@onready var boton_validar: Button = %BotonValidar
@onready var boton_enviar: Button = %BotonEnviar
@onready var etiqueta_estado: Label = %EtiquetaEstado

# Dock inferior
@onready var barra_inferior: PanelContainer = %BarraInferior
@onready var dock_terminal: Button = %DockTerminal
@onready var dock_archivos: Button = %DockArchivos
@onready var dock_evidencias: Button = %DockEvidencias
@onready var dock_notas: Button = %DockNotas
@onready var dock_validador: Button = %DockValidador

var _oleada_id: String = OLEADA_ID_DEFAULT
var _oleada: Dictionary = {}
var _checks_ordenados: Array[Dictionary] = []
var _checks_completados: Array[String] = []
var _tiempo_seg: float = 0.0
var _reintentos: int = 0
var _cronometro_activo: bool = true
var _attempt_nonce: String = ""
var _bandera_validada: String = ""
var _enviando: bool = false
var _saliendo: bool = false
var _flag_regex: RegEx = RegEx.new()

var _fs: RefCounted = null
var _historial: Array[String] = []
var _historial_idx: int = 0

# Apps dinámicas (Subagente 2)
var _app_archivos: Control = null
var _app_evidencias: Control = null
var _app_notas: Control = null

# Estado del gestor de ventanas
var _ventanas: Dictionary = {}
var _ventana_activa: String = "terminal"
var _arrastrando_id: String = ""
var _drag_offset: Vector2 = Vector2.ZERO
var _redimensionando_id: String = ""
var _resize_inicio_mouse: Vector2 = Vector2.ZERO
var _resize_inicio_rect: Rect2 = Rect2()


func _ready() -> void:
	_flag_regex.compile("^S7\\{[A-Za-z0-9_-]{4,64}\\}$")
	_resolver_oleada_objetivo()
	_checks_ordenados = LigaTelemetriaScript.obtener_checks_ordenados(_oleada)

	_fs = LigaCtfFsScript.new()
	_fs.call("cargar_oleada", _oleada_id)

	_registrar_ventanas()
	_instanciar_apps_dinamicas()
	_conectar_ui_signals()
	_conectar_api_signals()
	_aplicar_estilo()
	_poblar_ui()
	_mostrar_banner_terminal()
	_actualizar_estado_ventanas_ui()
	_iniciar_intento_remoto_si_corresponde()

	if is_instance_valid(desktop_area):
		desktop_area.resized.connect(_reclampear_todas_las_ventanas)

	if is_instance_valid(input_terminal):
		input_terminal.call_deferred("grab_focus")


func _exit_tree() -> void:
	_desconectar_api_signals()


func _process(delta: float) -> void:
	if not _cronometro_activo:
		return
	_tiempo_seg += delta
	_actualizar_cronometro()


func _reproducir_sfx_ui(tipo: String) -> void:
	var gestor: Node = get_node_or_null("/root/GestorMusica")
	if is_instance_valid(gestor) and gestor.has_method("reproducir_sfx"):
		gestor.call("reproducir_sfx", tipo)


func _obtener_api_client() -> Node:
	return get_node_or_null("/root/ApiClient")


func _conectar_api_signals() -> void:
	var api: Node = _obtener_api_client()
	if not is_instance_valid(api):
		return
	if api.has_signal("liga_attempt_started") and not api.is_connected("liga_attempt_started", _on_liga_attempt_started):
		api.connect("liga_attempt_started", _on_liga_attempt_started)
	if api.has_signal("liga_submission_accepted") and not api.is_connected("liga_submission_accepted", _on_liga_submission_accepted):
		api.connect("liga_submission_accepted", _on_liga_submission_accepted)
	if api.has_signal("request_failed") and not api.is_connected("request_failed", _on_api_request_failed):
		api.connect("request_failed", _on_api_request_failed)


func _desconectar_api_signals() -> void:
	var api: Node = _obtener_api_client()
	if not is_instance_valid(api):
		return
	if api.has_signal("liga_attempt_started") and api.is_connected("liga_attempt_started", _on_liga_attempt_started):
		api.disconnect("liga_attempt_started", _on_liga_attempt_started)
	if api.has_signal("liga_submission_accepted") and api.is_connected("liga_submission_accepted", _on_liga_submission_accepted):
		api.disconnect("liga_submission_accepted", _on_liga_submission_accepted)
	if api.has_signal("request_failed") and api.is_connected("request_failed", _on_api_request_failed):
		api.disconnect("request_failed", _on_api_request_failed)


func _resolver_oleada_objetivo() -> void:
	var solicitado: String = ""
	if get_tree().has_meta("liga_oleada_id"):
		solicitado = str(get_tree().get_meta("liga_oleada_id")).strip_edges()
	var oleadas: Array[Dictionary] = LigaTelemetriaScript.cargar_oleadas()
	if not solicitado.is_empty():
		for item: Dictionary in oleadas:
			if str(item.get("id", "")).strip_edges() == solicitado:
				_oleada = item
				_oleada_id = solicitado
				return
	for item: Dictionary in oleadas:
		var estado: Dictionary = LigaTelemetriaScript.evaluar_estado_ventana(item)
		if bool(estado.get("activa", false)):
			_oleada = item
			_oleada_id = str(item.get("id", OLEADA_ID_DEFAULT)).strip_edges()
			return
	if not oleadas.is_empty():
		_oleada = oleadas[0]
		_oleada_id = str(_oleada.get("id", OLEADA_ID_DEFAULT)).strip_edges()
	else:
		_oleada = {}
		_oleada_id = OLEADA_ID_DEFAULT


func _iniciar_intento_remoto_si_corresponde() -> void:
	var api: Node = _obtener_api_client()
	if is_instance_valid(api) and api.has_method("is_authenticated") and bool(api.call("is_authenticated")):
		if is_instance_valid(etiqueta_sesion_sup):
			etiqueta_sesion_sup.text = "[ ONLINE ]"
			etiqueta_sesion_sup.add_theme_color_override("font_color", COL_VERDE)
		if is_instance_valid(etiqueta_nonce):
			etiqueta_nonce.text = "NONCE: ..."
			etiqueta_nonce.add_theme_color_override("font_color", COL_ACENTO)
		if api.has_method("start_liga_attempt"):
			api.call("start_liga_attempt", _oleada_id)
	else:
		if is_instance_valid(etiqueta_sesion_sup):
			etiqueta_sesion_sup.text = "[ OFFLINE ]"
			etiqueta_sesion_sup.add_theme_color_override("font_color", COL_AMBAR)
		if is_instance_valid(etiqueta_nonce):
			etiqueta_nonce.text = "NONCE: LOCAL"
			etiqueta_nonce.add_theme_color_override("font_color", COL_TEXTO_SEC)


# ==============================================================================
# GESTOR DE VENTANAS Y APPS DINÁMICAS (Elysium OS // Sector 7)
# ==============================================================================

func _registrar_ventanas() -> void:
	_ventanas = {
		"terminal": {
			"panel": ventana_terminal,
			"titlebar": barra_titulo_terminal,
			"btn_min": btn_min_terminal,
			"btn_max": btn_max_terminal,
			"btn_close": btn_cerrar_terminal,
			"icon": icono_terminal,
			"dock": dock_terminal,
			"titulo_base": "Terminal",
			"abierta": true,
			"minimizada": false,
			"maximizada": false,
			"rect_previo": Rect2(),
			"grip": null,
			"bg": COL_TERMINAL_BG,
		},
		"archivos": {
			"panel": ventana_archivos,
			"titlebar": barra_titulo_archivos,
			"btn_min": btn_min_archivos,
			"btn_max": btn_max_archivos,
			"btn_close": btn_cerrar_archivos,
			"icon": icono_archivos,
			"dock": dock_archivos,
			"titulo_base": "Archivos",
			"abierta": false,
			"minimizada": false,
			"maximizada": false,
			"rect_previo": Rect2(),
			"grip": null,
			"bg": COL_PANEL_BG,
		},
		"evidencias": {
			"panel": ventana_evidencias,
			"titlebar": barra_titulo_evidencias,
			"btn_min": btn_min_evidencias,
			"btn_max": btn_max_evidencias,
			"btn_close": btn_cerrar_evidencias,
			"icon": icono_evidencias,
			"dock": dock_evidencias,
			"titulo_base": "Evidencias",
			"abierta": false,
			"minimizada": false,
			"maximizada": false,
			"rect_previo": Rect2(),
			"grip": null,
			"bg": COL_PANEL_BG,
		},
		"notas": {
			"panel": ventana_notas,
			"titlebar": barra_titulo_notas,
			"btn_min": btn_min_notas,
			"btn_max": btn_max_notas,
			"btn_close": btn_cerrar_notas,
			"icon": icono_notas,
			"dock": dock_notas,
			"titulo_base": "Notas / B64",
			"abierta": false,
			"minimizada": false,
			"maximizada": false,
			"rect_previo": Rect2(),
			"grip": null,
			"bg": COL_PANEL_BG,
		},
		"validador": {
			"panel": ventana_validador,
			"titlebar": barra_titulo_validador,
			"btn_min": btn_min_validador,
			"btn_max": btn_max_validador,
			"btn_close": btn_cerrar_validador,
			"icon": icono_validador,
			"dock": dock_validador,
			"titulo_base": "Validador",
			"abierta": true,
			"minimizada": false,
			"maximizada": false,
			"rect_previo": Rect2(),
			"grip": null,
			"bg": COL_PANEL_BG,
		},
	}

	for wid: String in _ventanas.keys():
		var panel: PanelContainer = _ventanas[wid].get("panel") as PanelContainer
		if is_instance_valid(panel):
			panel.custom_minimum_size = TAMANO_MIN_VENTANA
			_ventanas[wid]["rect_previo"] = Rect2(panel.position, panel.size)
			_ventanas[wid]["grip"] = _crear_grip_resize(wid, panel)

	if is_instance_valid(ventana_terminal):
		ventana_terminal.move_to_front()
	_ventana_activa = "terminal"


func _crear_grip_resize(wid: String, panel: PanelContainer) -> Control:
	var capa: Control = Control.new()
	capa.name = "CapaResizeHandles"
	capa.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	capa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(capa)

	var grip: GripEsquina = GripEsquina.new()
	grip.name = "HandleEsquina"
	grip.anchor_left = 1.0
	grip.anchor_right = 1.0
	grip.anchor_top = 1.0
	grip.anchor_bottom = 1.0
	grip.offset_left = -TAMANO_GRIP_ESQUINA
	grip.offset_top = -TAMANO_GRIP_ESQUINA
	grip.gui_input.connect(_on_grip_gui_input.bind(wid))
	capa.add_child(grip)
	return grip


func _instanciar_apps_dinamicas() -> void:
	_app_archivos = _cargar_app_en_contenedor(RUTA_APP_ARCHIVOS, contenedor_archivos)
	if is_instance_valid(_app_archivos):
		if _app_archivos.has_method("configurar"):
			_app_archivos.call("configurar", _fs)
		if _app_archivos.has_signal("archivo_abierto") and not _app_archivos.is_connected("archivo_abierto", _on_app_archivo_abierto):
			_app_archivos.connect("archivo_abierto", _on_app_archivo_abierto)

	_app_evidencias = _cargar_app_en_contenedor(RUTA_APP_EVIDENCIAS, contenedor_evidencias)
	if is_instance_valid(_app_evidencias):
		if _app_evidencias.has_method("configurar"):
			_app_evidencias.call("configurar", _fs)
		if _app_evidencias.has_signal("evidencia_mostrada") and not _app_evidencias.is_connected("evidencia_mostrada", _on_app_evidencia_mostrada):
			_app_evidencias.connect("evidencia_mostrada", _on_app_evidencia_mostrada)

	_app_notas = _cargar_app_en_contenedor(RUTA_APP_NOTAS, contenedor_notas)
	if is_instance_valid(_app_notas):
		if _app_notas.has_method("configurar"):
			_app_notas.call("configurar")
		if _app_notas.has_signal("payload_decodificado") and not _app_notas.is_connected("payload_decodificado", _on_app_payload_decodificado):
			_app_notas.connect("payload_decodificado", _on_app_payload_decodificado)


func _cargar_app_en_contenedor(ruta_script: String, contenedor: Control) -> Control:
	if not is_instance_valid(contenedor):
		return null
	if not ResourceLoader.exists(ruta_script):
		var placeholder: Label = Label.new()
		placeholder.text = "Módulo no disponible: %s" % ruta_script.get_file()
		placeholder.add_theme_color_override("font_color", COL_TEXTO_SEC)
		placeholder.add_theme_font_size_override("font_size", 11)
		placeholder.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		contenedor.add_child(placeholder)
		return null
	var script_res: Variant = load(ruta_script)
	if script_res == null or not (script_res is GDScript):
		return null
	var instancia: Variant = (script_res as GDScript).new()
	if not (instancia is Control):
		return null
	var ctrl: Control = instancia as Control
	ctrl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ctrl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	contenedor.add_child(ctrl)
	return ctrl


func _conectar_ui_signals() -> void:
	if is_instance_valid(boton_validar):
		boton_validar.pressed.connect(_on_validar_bandera_pressed)
	if is_instance_valid(boton_enviar):
		boton_enviar.pressed.connect(_on_enviar_resultado_pressed)
	if is_instance_valid(boton_volver):
		boton_volver.pressed.connect(_on_volver_pressed)
	if is_instance_valid(input_bandera):
		input_bandera.text_submitted.connect(func(_t: String) -> void: _on_validar_bandera_pressed())
		input_bandera.focus_entered.connect(func() -> void: _enfocar_ventana("validador", false))
	if is_instance_valid(input_terminal):
		input_terminal.text_submitted.connect(_on_terminal_command_submitted)
		input_terminal.gui_input.connect(_on_terminal_gui_input)
		input_terminal.focus_entered.connect(func() -> void: _enfocar_ventana("terminal", false))

	for wid: String in _ventanas.keys():
		var info: Dictionary = _ventanas[wid]
		var panel: PanelContainer = info.get("panel") as PanelContainer
		var titlebar: PanelContainer = info.get("titlebar") as PanelContainer
		var btn_min: Button = info.get("btn_min") as Button
		var btn_max: Button = info.get("btn_max") as Button
		var btn_close: Button = info.get("btn_close") as Button
		var icon: Button = info.get("icon") as Button
		var dock: Button = info.get("dock") as Button

		if is_instance_valid(panel):
			panel.gui_input.connect(_on_window_gui_input.bind(wid))
		if is_instance_valid(titlebar):
			titlebar.gui_input.connect(_on_titlebar_gui_input.bind(wid))
		if is_instance_valid(btn_min):
			btn_min.pressed.connect(_minimizar_ventana.bind(wid))
		if is_instance_valid(btn_max):
			btn_max.pressed.connect(_alternar_maximizar_ventana.bind(wid))
		if is_instance_valid(btn_close):
			btn_close.pressed.connect(_cerrar_ventana.bind(wid))
		if is_instance_valid(icon):
			icon.pressed.connect(_abrir_y_enfocar_ventana.bind(wid))
		if is_instance_valid(dock):
			dock.pressed.connect(_on_dock_button_pressed.bind(wid))


func _on_window_gui_input(event: InputEvent, wid: String) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			_enfocar_ventana(wid, false)


func _on_titlebar_gui_input(event: InputEvent, wid: String) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_enfocar_ventana(wid, false)
				if mb.double_click:
					_alternar_maximizar_ventana(wid)
					get_viewport().set_input_as_handled()
					return
				var info: Dictionary = _ventanas.get(wid, {})
				if bool(info.get("maximizada", false)):
					get_viewport().set_input_as_handled()
					return
				var panel: Control = info.get("panel") as Control
				if is_instance_valid(panel):
					_arrastrando_id = wid
					_drag_offset = panel.get_global_mouse_position() - panel.global_position
					get_viewport().set_input_as_handled()
			else:
				if _arrastrando_id == wid:
					_arrastrando_id = ""
	elif event is InputEventMouseMotion and _arrastrando_id == wid:
		_mover_ventana_arrastrada(wid)


func _on_grip_gui_input(event: InputEvent, wid: String) -> void:
	var info: Dictionary = _ventanas.get(wid, {})
	if bool(info.get("maximizada", false)):
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_enfocar_ventana(wid, false)
				var panel: Control = info.get("panel") as Control
				if is_instance_valid(panel):
					_redimensionando_id = wid
					_resize_inicio_mouse = panel.get_global_mouse_position()
					_resize_inicio_rect = Rect2(panel.position, panel.size)
					get_viewport().set_input_as_handled()
			else:
				if _redimensionando_id == wid:
					_redimensionando_id = ""
	elif event is InputEventMouseMotion and _redimensionando_id == wid:
		_redimensionar_ventana_activa(wid)


func _input(event: InputEvent) -> void:
	if _arrastrando_id.is_empty() and _redimensionando_id.is_empty():
		return
	if event is InputEventMouseMotion:
		if not _arrastrando_id.is_empty():
			_mover_ventana_arrastrada(_arrastrando_id)
		elif not _redimensionando_id.is_empty():
			_redimensionar_ventana_activa(_redimensionando_id)
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if not mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			_arrastrando_id = ""
			_redimensionando_id = ""


func _mover_ventana_arrastrada(wid: String) -> void:
	if not _ventanas.has(wid) or not is_instance_valid(desktop_area):
		return
	if bool(_ventanas[wid].get("maximizada", false)):
		return
	var panel: Control = _ventanas[wid].get("panel") as Control
	if not is_instance_valid(panel):
		return
	var destino_global: Vector2 = panel.get_global_mouse_position() - _drag_offset
	var destino_local: Vector2 = destino_global - desktop_area.global_position
	panel.position = _clampear_posicion_ventana(destino_local, panel.size)


func _redimensionar_ventana_activa(wid: String) -> void:
	if not _ventanas.has(wid) or not is_instance_valid(desktop_area):
		return
	if bool(_ventanas[wid].get("maximizada", false)):
		return
	var panel: Control = _ventanas[wid].get("panel") as Control
	if not is_instance_valid(panel):
		return
	var delta: Vector2 = panel.get_global_mouse_position() - _resize_inicio_mouse
	var area: Vector2 = desktop_area.size
	var max_w: float = maxf(TAMANO_MIN_VENTANA.x, area.x - _resize_inicio_rect.position.x)
	var max_h: float = maxf(TAMANO_MIN_VENTANA.y, area.y - _resize_inicio_rect.position.y)
	var nuevo_w: float = clampf(_resize_inicio_rect.size.x + delta.x, TAMANO_MIN_VENTANA.x, max_w)
	var nuevo_h: float = clampf(_resize_inicio_rect.size.y + delta.y, TAMANO_MIN_VENTANA.y, max_h)
	panel.size = Vector2(nuevo_w, nuevo_h)


func _clampear_tamano_ventana(win_size: Vector2) -> Vector2:
	if not is_instance_valid(desktop_area):
		return win_size.max(TAMANO_MIN_VENTANA)
	var area: Vector2 = desktop_area.size
	if area.x < TAMANO_MIN_VENTANA.x or area.y < TAMANO_MIN_VENTANA.y:
		return win_size
	return Vector2(
		clampf(win_size.x, TAMANO_MIN_VENTANA.x, area.x),
		clampf(win_size.y, TAMANO_MIN_VENTANA.y, area.y)
	)


func _clampear_posicion_ventana(pos: Vector2, win_size: Vector2) -> Vector2:
	if not is_instance_valid(desktop_area):
		return pos
	var area: Vector2 = desktop_area.size
	var max_x: float = maxf(0.0, area.x - win_size.x)
	var max_y: float = maxf(0.0, area.y - win_size.y)
	return Vector2(clampf(pos.x, 0.0, max_x), clampf(pos.y, 0.0, max_y))


func _reclampear_todas_las_ventanas() -> void:
	if not is_instance_valid(desktop_area):
		return
	var area: Vector2 = desktop_area.size
	for wid: String in _ventanas.keys():
		var info: Dictionary = _ventanas[wid]
		var panel: Control = info.get("panel") as Control
		if not is_instance_valid(panel):
			continue
		if bool(info.get("maximizada", false)):
			panel.position = Vector2.ZERO
			panel.size = area.max(TAMANO_MIN_VENTANA)
		else:
			panel.size = _clampear_tamano_ventana(panel.size)
			panel.position = _clampear_posicion_ventana(panel.position, panel.size)


func _alternar_maximizar_ventana(wid: String) -> void:
	if not _ventanas.has(wid) or not is_instance_valid(desktop_area):
		return
	var panel: Control = _ventanas[wid].get("panel") as Control
	if not is_instance_valid(panel):
		return
	_reproducir_sfx_ui("click")
	if _arrastrando_id == wid:
		_arrastrando_id = ""
	if _redimensionando_id == wid:
		_redimensionando_id = ""
	var area: Vector2 = desktop_area.size
	var esta_max: bool = bool(_ventanas[wid].get("maximizada", false))
	if not esta_max:
		_ventanas[wid]["rect_previo"] = Rect2(panel.position, panel.size)
		_ventanas[wid]["maximizada"] = true
		panel.position = Vector2.ZERO
		panel.size = area.max(TAMANO_MIN_VENTANA)
	else:
		_ventanas[wid]["maximizada"] = false
		var previo: Rect2 = _ventanas[wid].get("rect_previo", Rect2())
		if previo.size.x >= TAMANO_MIN_VENTANA.x and previo.size.y >= TAMANO_MIN_VENTANA.y:
			panel.size = _clampear_tamano_ventana(previo.size)
			panel.position = _clampear_posicion_ventana(previo.position, panel.size)
		else:
			panel.size = _clampear_tamano_ventana(panel.size)
			panel.position = _clampear_posicion_ventana(panel.position, panel.size)
	_enfocar_ventana(wid, false)


func _abrir_y_enfocar_ventana(wid: String) -> void:
	if not _ventanas.has(wid):
		return
	_reproducir_sfx_ui("click")
	_ventanas[wid]["abierta"] = true
	_ventanas[wid]["minimizada"] = false
	var panel: Control = _ventanas[wid].get("panel") as Control
	if is_instance_valid(panel):
		panel.visible = true
		panel.position = _clampear_posicion_ventana(panel.position, panel.size)
		panel.move_to_front()
	if wid == "archivos" and is_instance_valid(_app_archivos) and _app_archivos.has_method("refrescar"):
		_app_archivos.call("refrescar")
	_enfocar_ventana(wid, true)


func _enfocar_ventana(wid: String, enfocar_input: bool) -> void:
	if not _ventanas.has(wid):
		return
	_ventana_activa = wid
	var panel: Control = _ventanas[wid].get("panel") as Control
	if is_instance_valid(panel) and panel.visible:
		panel.move_to_front()
	_actualizar_estado_ventanas_ui()
	if enfocar_input:
		if wid == "terminal" and is_instance_valid(input_terminal):
			input_terminal.call_deferred("grab_focus")
		elif wid == "validador" and is_instance_valid(input_bandera):
			input_bandera.call_deferred("grab_focus")


func _minimizar_ventana(wid: String) -> void:
	if not _ventanas.has(wid):
		return
	_reproducir_sfx_ui("click")
	_ventanas[wid]["minimizada"] = true
	var panel: Control = _ventanas[wid].get("panel") as Control
	if is_instance_valid(panel):
		panel.visible = false
	if _ventana_activa == wid:
		_ventana_activa = _buscar_siguiente_ventana_visible()
	_actualizar_estado_ventanas_ui()


func _cerrar_ventana(wid: String) -> void:
	if not _ventanas.has(wid):
		return
	_reproducir_sfx_ui("click")
	if _arrastrando_id == wid:
		_arrastrando_id = ""
	if _redimensionando_id == wid:
		_redimensionando_id = ""
	_ventanas[wid]["abierta"] = false
	_ventanas[wid]["minimizada"] = false
	var era_max: bool = bool(_ventanas[wid].get("maximizada", false))
	_ventanas[wid]["maximizada"] = false
	var panel: Control = _ventanas[wid].get("panel") as Control
	if is_instance_valid(panel):
		if era_max:
			var previo: Rect2 = _ventanas[wid].get("rect_previo", Rect2())
			if previo.size.x >= TAMANO_MIN_VENTANA.x and previo.size.y >= TAMANO_MIN_VENTANA.y:
				panel.size = _clampear_tamano_ventana(previo.size)
				panel.position = _clampear_posicion_ventana(previo.position, panel.size)
		panel.visible = false
	if _ventana_activa == wid:
		_ventana_activa = _buscar_siguiente_ventana_visible()
	_actualizar_estado_ventanas_ui()


func _on_dock_button_pressed(wid: String) -> void:
	if not _ventanas.has(wid):
		return
	var abierta: bool = bool(_ventanas[wid].get("abierta", false))
	var minimizada: bool = bool(_ventanas[wid].get("minimizada", false))
	if not abierta or minimizada:
		_abrir_y_enfocar_ventana(wid)
	elif _ventana_activa != wid:
		_reproducir_sfx_ui("click")
		_enfocar_ventana(wid, true)
	else:
		_minimizar_ventana(wid)


func _buscar_siguiente_ventana_visible() -> String:
	for wid: String in ["terminal", "validador", "evidencias", "archivos", "notas"]:
		var info: Dictionary = _ventanas.get(wid, {})
		if bool(info.get("abierta", false)) and not bool(info.get("minimizada", false)):
			return wid
	return ""


func _actualizar_estado_ventanas_ui() -> void:
	for wid: String in _ventanas.keys():
		var info: Dictionary = _ventanas[wid]
		var panel: PanelContainer = info.get("panel") as PanelContainer
		var titlebar: PanelContainer = info.get("titlebar") as PanelContainer
		var btn_max: Button = info.get("btn_max") as Button
		var grip: Control = info.get("grip") as Control
		var dock: Button = info.get("dock") as Button
		var abierta: bool = bool(info.get("abierta", false))
		var minimizada: bool = bool(info.get("minimizada", false))
		var maximizada: bool = bool(info.get("maximizada", false))
		var activa: bool = abierta and not minimizada and wid == _ventana_activa
		var bg: Color = info.get("bg", COL_PANEL_BG)

		if is_instance_valid(btn_max):
			btn_max.icon = TEX_WIN_RESTORE if maximizada else TEX_WIN_MAX
			btn_max.tooltip_text = "Restaurar" if maximizada else "Maximizar"
		if is_instance_valid(grip):
			grip.visible = not maximizada

		if is_instance_valid(panel):
			panel.visible = abierta and not minimizada
			var bd: Color = Color(0.239, 0.682, 0.914, 0.72) if activa else Color(0.188, 0.212, 0.239, 0.72)
			var sb_win: StyleBoxFlat = _crear_stylebox(bg, bd, 1, 10, 0, 0)
			sb_win.shadow_color = Color(0.0, 0.0, 0.0, 0.52)
			sb_win.shadow_size = 22
			sb_win.shadow_offset = Vector2(0, 8)
			panel.add_theme_stylebox_override("panel", sb_win)

		if is_instance_valid(titlebar):
			var sb_tb: StyleBoxFlat = _crear_stylebox(
				COL_TITLEBAR_FOCUS if activa else COL_TITLEBAR_BG,
				Color(0.239, 0.682, 0.914, 0.36) if activa else Color(0.239, 0.682, 0.914, 0.18),
				0,
				0,
				10,
				4
			)
			sb_tb.border_width_bottom = 1
			sb_tb.corner_radius_top_left = 10
			sb_tb.corner_radius_top_right = 10
			titlebar.add_theme_stylebox_override("panel", sb_tb)

		if is_instance_valid(dock):
			var base: String = str(info.get("titulo_base", wid))
			if activa:
				dock.tooltip_text = "%s (activa)" % base
				dock.modulate = Color(1.0, 1.0, 1.0, 1.0)
				var sb_act: StyleBoxFlat = _crear_stylebox(Color(0.137, 0.278, 0.396, 0.85), Color(0.239, 0.682, 0.914, 0.92), 1, 8, 6, 4)
				sb_act.border_width_bottom = 2
				dock.add_theme_stylebox_override("normal", sb_act)
				dock.add_theme_stylebox_override("hover", _crear_stylebox(Color(0.137, 0.300, 0.420, 0.92), COL_ACENTO, 1, 8, 6, 4))
			elif abierta and not minimizada:
				dock.tooltip_text = "%s (abierta)" % base
				dock.modulate = Color(0.95, 0.98, 1.0, 0.95)
				var sb_open: StyleBoxFlat = _crear_stylebox(Color(0.098, 0.145, 0.196, 0.72), Color(0.239, 0.682, 0.914, 0.42), 1, 8, 6, 4)
				sb_open.border_width_bottom = 2
				dock.add_theme_stylebox_override("normal", sb_open)
				dock.add_theme_stylebox_override("hover", _crear_stylebox(Color(0.137, 0.212, 0.290, 0.78), COL_ACENTO, 1, 8, 6, 4))
			elif minimizada:
				dock.tooltip_text = "%s (minimizada)" % base
				dock.modulate = Color(1.0, 0.94, 0.82, 0.90)
				var sb_min: StyleBoxFlat = _crear_stylebox(Color(0.180, 0.145, 0.082, 0.70), Color(0.92, 0.67, 0.28, 0.78), 1, 8, 6, 4)
				sb_min.border_width_bottom = 2
				dock.add_theme_stylebox_override("normal", sb_min)
				dock.add_theme_stylebox_override("hover", _crear_stylebox(Color(0.137, 0.212, 0.290, 0.78), COL_ACENTO, 1, 8, 6, 4))
			else:
				dock.tooltip_text = base
				dock.modulate = Color(0.84, 0.90, 0.96, 0.78)
				var sb_off: StyleBoxFlat = _crear_stylebox(Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), 0, 8, 6, 4)
				dock.add_theme_stylebox_override("normal", sb_off)
				dock.add_theme_stylebox_override("hover", _crear_stylebox(Color(0.137, 0.212, 0.290, 0.72), Color(0.239, 0.682, 0.914, 0.52), 1, 8, 6, 4))


# ==============================================================================
# CONEXIÓN ENTRE APPS Y AUDITORÍA AUTOMÁTICA
# ==============================================================================

func _on_app_archivo_abierto(ruta: String, contenido: String) -> void:
	_abrir_y_enfocar_ventana("evidencias")
	if is_instance_valid(_app_evidencias) and _app_evidencias.has_method("mostrar_archivo"):
		_app_evidencias.call("mostrar_archivo", ruta, contenido)
	_evaluar_evidencia_en_texto(contenido)


func _on_app_evidencia_mostrada(_ruta: String, contenido: String) -> void:
	_evaluar_evidencia_en_texto(contenido)


func _on_app_payload_decodificado(resultado: String) -> void:
	_evaluar_decodificacion_b64(resultado)


func _evaluar_evidencia_en_texto(texto: String) -> void:
	if _fs == null or texto.is_empty():
		return
	var tokens: Array = _fs.call("get_evidence_tokens") as Array
	for tok_v: Variant in tokens:
		var tok: String = str(tok_v)
		if not tok.is_empty() and texto.contains(tok):
			_marcar_check_por_indice(0)
			break


func _evaluar_decodificacion_b64(resultado: String) -> void:
	if _fs == null:
		return
	var esperada: String = str(_fs.call("get_expected_flag")).strip_edges()
	var limpio: String = resultado.strip_edges()
	if not esperada.is_empty():
		if limpio.contains(esperada):
			_marcar_check_por_indice(1)
	elif _flag_regex.search(limpio) != null:
		_marcar_check_por_indice(1)


# ==============================================================================
# ESTILOS Y POBLADO DE UI
# ==============================================================================

func _crear_stylebox(bg: Color, border: Color, borde_px: int = 1, radio: int = 6, pad_x: int = 14, pad_y: int = 10) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(borde_px)
	sb.set_corner_radius_all(radio)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


func _aplicar_estilo() -> void:
	# Preservar el StyleBox_barra_sup y StyleBox_dock_pill definidos en liga_mision_runner.tscn
	# (alineados a escritorio_os.tscn). Solo estilizamos chips/inputs/controles dinámicos.
	if is_instance_valid(chip_reto):
		chip_reto.add_theme_stylebox_override("panel", _crear_stylebox(COL_ACENTO_SOFT, Color(0.239, 0.682, 0.914, 0.65), 1, 4, 6, 1))

	if is_instance_valid(input_terminal):
		var sb_in: StyleBoxFlat = _crear_stylebox(Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), 0, 0, 2, 2)
		input_terminal.add_theme_stylebox_override("normal", sb_in)
		input_terminal.add_theme_stylebox_override("focus", sb_in)

	if is_instance_valid(input_bandera):
		input_bandera.add_theme_stylebox_override("normal", _crear_stylebox(COL_TERMINAL_BG, Color(0.239, 0.682, 0.914, 0.28), 1, 6, 10, 6))
		input_bandera.add_theme_stylebox_override("focus", _crear_stylebox(COL_TERMINAL_BG, COL_ACENTO, 1, 6, 10, 6))

	_aplicar_estilo_boton_enviar(false)

	if is_instance_valid(boton_validar):
		boton_validar.add_theme_stylebox_override("normal", _crear_stylebox(Color(0.098, 0.125, 0.161, 0.92), Color(0.239, 0.682, 0.914, 0.34), 1, 6, 12, 5))
		boton_validar.add_theme_stylebox_override("hover", _crear_stylebox(Color(0.137, 0.212, 0.290, 0.85), COL_ACENTO, 1, 6, 12, 5))
		boton_validar.add_theme_color_override("font_color", COL_TEXTO_PRI)
		boton_validar.add_theme_color_override("font_hover_color", COL_ACENTO)

	for btn_win: Button in [
		btn_min_terminal, btn_max_terminal, btn_cerrar_terminal,
		btn_min_archivos, btn_max_archivos, btn_cerrar_archivos,
		btn_min_evidencias, btn_max_evidencias, btn_cerrar_evidencias,
		btn_min_notas, btn_max_notas, btn_cerrar_notas,
		btn_min_validador, btn_max_validador, btn_cerrar_validador,
	]:
		if is_instance_valid(btn_win):
			btn_win.add_theme_stylebox_override("normal", _crear_stylebox(Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), 0, 5, 4, 2))
			btn_win.add_theme_stylebox_override("hover", _crear_stylebox(Color(0.137, 0.212, 0.290, 0.72), Color(0.239, 0.682, 0.914, 0.55), 1, 5, 4, 2))


func _aplicar_estilo_boton_enviar(destacado: bool) -> void:
	if not is_instance_valid(boton_enviar):
		return
	var bg: Color = COL_VERDE if destacado else COL_ACENTO
	var bg_h: Color = COL_VERDE_HOVER if destacado else COL_ACENTO_HOVER
	boton_enviar.add_theme_stylebox_override("normal", _crear_stylebox(bg, bg, 1, 5, 12, 7))
	boton_enviar.add_theme_stylebox_override("hover", _crear_stylebox(bg_h, bg_h, 1, 5, 12, 7))
	boton_enviar.add_theme_stylebox_override("disabled", _crear_stylebox(COL_SURFACE_SEC, COL_BORDE_SEC, 1, 5, 12, 7))
	boton_enviar.add_theme_color_override("font_color", COL_TEXTO_OSCURO)
	boton_enviar.add_theme_color_override("font_hover_color", COL_TEXTO_OSCURO)
	boton_enviar.add_theme_color_override("font_disabled_color", COL_TEXTO_SEC)


func _poblar_ui() -> void:
	var codigo: String = str(_oleada.get("codigo", _oleada_id)).to_upper()
	var titulo: String = str(_oleada.get("titulo", _oleada_id))
	if is_instance_valid(etiqueta_titulo_sup):
		etiqueta_titulo_sup.text = "CORPORACIÓN ELYSIUM"
	if is_instance_valid(etiqueta_chip_reto):
		etiqueta_chip_reto.text = codigo
	if is_instance_valid(titulo_oleada):
		titulo_oleada.text = titulo
	if is_instance_valid(subtitulo_oleada):
		subtitulo_oleada.text = "%s // %s" % [codigo, _oleada_id]
	if is_instance_valid(titulo_ventana_terminal):
		titulo_ventana_terminal.text = "Terminal — %s@sector7 — bash" % str(_fs.call("get_user"))

	_actualizar_prompt()
	_actualizar_cronometro()
	_actualizar_reintentos()
	_reconstruir_lista_checks()


func _actualizar_prompt() -> void:
	if is_instance_valid(prompt_terminal) and _fs != null:
		var user: String = str(_fs.call("get_user"))
		var cwd_disp: String = str(_fs.call("get_cwd_display"))
		prompt_terminal.text = "%s@sector7:%s$" % [user, cwd_disp]


func _reconstruir_lista_checks() -> void:
	if not is_instance_valid(lista_checks):
		return
	for hijo: Node in lista_checks.get_children():
		hijo.queue_free()

	for i: int in range(_checks_ordenados.size()):
		var check: Dictionary = _checks_ordenados[i]
		var cid: String = str(check.get("id", ""))
		var ctitulo: String = str(check.get("titulo", cid))
		var cdetalle: String = str(check.get("detalle", ""))
		var marcado: bool = _checks_completados.has(cid)

		var fila: PanelContainer = PanelContainer.new()
		var bg: Color = Color(0.067, 0.255, 0.196, 0.40) if marcado else Color(0.086, 0.106, 0.133, 0.86)
		var bd: Color = Color(0.133, 0.827, 0.651, 0.82) if marcado else Color(0.239, 0.682, 0.914, 0.22)
		fila.add_theme_stylebox_override("panel", _crear_stylebox(bg, bd, 1, 7, 9, 7))

		var hbox: HBoxContainer = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 8)

		var ico: TextureRect = TextureRect.new()
		ico.custom_minimum_size = Vector2(16, 16)
		ico.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ico.texture = TEX_STATUS_OK if marcado else TEX_STATUS_PENDING

		var vbox: VBoxContainer = VBoxContainer.new()
		vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vbox.add_theme_constant_override("separation", 2)

		var lbl_tit: Label = Label.new()
		lbl_tit.text = "%d. %s" % [i + 1, ctitulo]
		lbl_tit.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_tit.add_theme_font_size_override("font_size", 11)
		lbl_tit.add_theme_color_override("font_color", COL_VERDE if marcado else COL_TEXTO_PRI)

		var lbl_det: Label = Label.new()
		lbl_det.text = cdetalle
		lbl_det.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl_det.add_theme_font_size_override("font_size", 10)
		lbl_det.add_theme_color_override("font_color", COL_TEXTO_SEC)

		vbox.add_child(lbl_tit)
		vbox.add_child(lbl_det)
		hbox.add_child(ico)
		hbox.add_child(vbox)
		fila.add_child(hbox)
		lista_checks.add_child(fila)


func _marcar_check_por_indice(idx: int) -> void:
	if idx < 0 or idx >= _checks_ordenados.size():
		return
	var cid: String = str(_checks_ordenados[idx].get("id", ""))
	if cid.is_empty() or _checks_completados.has(cid):
		return
	_checks_completados.append(cid)
	_reconstruir_lista_checks()
	_reproducir_sfx_ui("check_ok")
	_append_terminal_bbcode("[color=#52d18a][AUDITORÍA] Check %d completado: %s[/color]" % [idx + 1, _bb_escape(str(_checks_ordenados[idx].get("titulo", cid)))])


func _actualizar_cronometro() -> void:
	if not is_instance_valid(etiqueta_cronometro):
		return
	var mins: int = int(_tiempo_seg) / 60
	var segs: float = fmod(_tiempo_seg, 60.0)
	etiqueta_cronometro.text = "TIEMPO: %02d:%04.1f" % [mins, segs]


func _actualizar_reintentos() -> void:
	if is_instance_valid(etiqueta_reintentos):
		etiqueta_reintentos.text = "REINTENTOS: %d" % _reintentos


func _mostrar_estado(texto: String, color: Color) -> void:
	if not is_instance_valid(etiqueta_estado):
		return
	etiqueta_estado.text = texto
	etiqueta_estado.add_theme_color_override("font_color", color)
	etiqueta_estado.visible = true


# ==============================================================================
# TERMINAL AISLADA (Elysium OS // Sector 7)
# ==============================================================================

func _bb_escape(texto: String) -> String:
	return texto.replace("[", "[lb]")


func _append_terminal_bbcode(linea: String) -> void:
	if not is_instance_valid(salida_terminal):
		return
	salida_terminal.append_text(linea + "\n")


func _mostrar_banner_terminal() -> void:
	if not is_instance_valid(salida_terminal):
		return
	salida_terminal.clear()
	_append_terminal_bbcode("[color=#3daee9]Elysium OS // Sector 7 — Terminal CTF Aislada (%s)[/color]" % _bb_escape(str(_oleada.get("codigo", _oleada_id)).to_upper()))
	_append_terminal_bbcode("[color=#8b949e]Nodo: %s | Usuario: %s | Usa Archivos, Evidencias o Notas / B64 desde el escritorio[/color]" % [_bb_escape(str(_fs.call("get_hostname"))), _bb_escape(str(_fs.call("get_user")))])
	_append_terminal_bbcode("[color=#8b949e]Escribe [color=#e6edf3]help[/color] para listar comandos o [color=#e6edf3]cat README.txt[/color] para iniciar.[/color]\n")


func _on_terminal_gui_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var ke: InputEventKey = event as InputEventKey
	if not ke.pressed or ke.echo:
		return
	if ke.keycode == KEY_UP:
		if _historial.is_empty():
			return
		_historial_idx = maxi(0, _historial_idx - 1)
		input_terminal.text = _historial[_historial_idx]
		input_terminal.caret_column = input_terminal.text.length()
		input_terminal.accept_event()
	elif ke.keycode == KEY_DOWN:
		if _historial.is_empty():
			return
		_historial_idx = mini(_historial.size(), _historial_idx + 1)
		if _historial_idx >= _historial.size():
			input_terminal.text = ""
		else:
			input_terminal.text = _historial[_historial_idx]
			input_terminal.caret_column = input_terminal.text.length()
		input_terminal.accept_event()


func _on_terminal_command_submitted(linea_raw: String) -> void:
	if not is_instance_valid(input_terminal):
		return
	var linea: String = linea_raw.strip_edges()
	var prompt_txt: String = prompt_terminal.text if is_instance_valid(prompt_terminal) else "operador@sector7:~$"
	input_terminal.clear()

	if linea.is_empty():
		_append_terminal_bbcode("[color=#52d18a]%s[/color]" % _bb_escape(prompt_txt))
		return

	if _historial.is_empty() or _historial[_historial.size() - 1] != linea:
		_historial.append(linea)
		if _historial.size() > HISTORIAL_MAX:
			_historial.pop_front()
	_historial_idx = _historial.size()

	_append_terminal_bbcode("[color=#52d18a]%s[/color] [color=#e6edf3]%s[/color]" % [_bb_escape(prompt_txt), _bb_escape(linea)])
	_ejecutar_pipeline(linea)
	_actualizar_prompt()


func _dividir_pipes(linea: String) -> Array[String]:
	var segmentos: Array[String] = []
	var actual: String = ""
	var en_comilla: String = ""
	for i: int in range(linea.length()):
		var ch: String = linea[i]
		if not en_comilla.is_empty():
			if ch == en_comilla:
				en_comilla = ""
			actual += ch
		elif ch == "\"" or ch == "'":
			en_comilla = ch
			actual += ch
		elif ch == "|":
			segmentos.append(actual.strip_edges())
			actual = ""
		else:
			actual += ch
	segmentos.append(actual.strip_edges())
	return segmentos


func _tokenizar(segmento: String) -> Array[String]:
	var tokens: Array[String] = []
	var actual: String = ""
	var en_comilla: String = ""
	var hay_token: bool = false
	for i: int in range(segmento.length()):
		var ch: String = segmento[i]
		if not en_comilla.is_empty():
			if ch == en_comilla:
				en_comilla = ""
			else:
				actual += ch
				hay_token = true
		elif ch == "\"" or ch == "'":
			en_comilla = ch
			hay_token = true
		elif ch == " " or ch == "\t":
			if hay_token:
				tokens.append(actual)
				actual = ""
				hay_token = false
		else:
			actual += ch
			hay_token = true
	if hay_token:
		tokens.append(actual)
	return tokens


func _ejecutar_pipeline(linea: String) -> void:
	var segmentos: Array[String] = _dividir_pipes(linea)
	var buffer_in: String = ""
	var ultimo_error: bool = false
	var se_ejecuto_base64_d: bool = false

	for seg: String in segmentos:
		if seg.is_empty():
			continue
		var tokens: Array[String] = _tokenizar(seg)
		if tokens.is_empty():
			continue
		var cmd: String = tokens[0]
		var args: Array[String] = tokens.slice(1)

		if cmd == "clear":
			if is_instance_valid(salida_terminal):
				salida_terminal.clear()
			return

		var res: Dictionary = _ejecutar_comando(cmd, args, buffer_in)
		if bool(res.get("decoded_base64", false)):
			se_ejecuto_base64_d = true
		if not bool(res.get("ok", false)):
			var err: String = str(res.get("error", "Error ejecutando %s" % cmd))
			_append_terminal_bbcode("[color=#f26b66]%s[/color]" % _bb_escape(err))
			ultimo_error = true
			break
		buffer_in = str(res.get("output", ""))

	if not ultimo_error and not buffer_in.is_empty():
		var salida_mostrar: String = buffer_in
		if salida_mostrar.ends_with("\n"):
			salida_mostrar = salida_mostrar.substr(0, salida_mostrar.length() - 1)
		_append_terminal_bbcode(_bb_escape(salida_mostrar))
		_evaluar_progreso_automatico(buffer_in, se_ejecuto_base64_d)


func _evaluar_progreso_automatico(output: String, decoded_base64: bool) -> void:
	_evaluar_evidencia_en_texto(output)
	if decoded_base64:
		_evaluar_decodificacion_b64(output)


func _ejecutar_comando(cmd: String, args: Array[String], stdin_data: String) -> Dictionary:
	match cmd:
		"help":
			return {
				"ok": true,
				"output": "Comandos disponibles en este entorno aislado:\n  help         Muestra esta ayuda\n  clear        Limpia la terminal\n  pwd          Muestra el directorio actual\n  ls [-la]     Lista archivos y directorios\n  cd <dir>     Cambia de directorio\n  cat <arch>   Muestra el contenido de un archivo\n  grep [opt]   Busca texto (-i, -n, -r)\n  find [ruta]  Localiza archivos (-name patron)\n  echo [-n]    Imprime texto (soporta pipes |)\n  base64 -d    Decodifica Base64 (desde pipe o archivo)\n  whoami       Muestra el usuario activo\n  uname [-a]   Información del kernel aislado",
			}
		"pwd":
			return {"ok": true, "output": str(_fs.call("get_cwd"))}
		"whoami":
			return {"ok": true, "output": str(_fs.call("get_user"))}
		"uname":
			if args.has("-a"):
				var host: String = str(_fs.call("get_hostname"))
				return {"ok": true, "output": "Linux %s 6.12.6-sector7-lts #1 SMP x86_64 ElysiumOS" % host}
			return {"ok": true, "output": "Linux"}
		"echo":
			var sin_salto: bool = false
			var partes: Array[String] = []
			for a: String in args:
				if a == "-n" and partes.is_empty():
					sin_salto = true
				else:
					partes.append(a)
			var txt: String = " ".join(partes)
			return {"ok": true, "output": txt if sin_salto else (txt + "\n")}
		"cd":
			var dest: String = args[0] if not args.is_empty() else "~"
			var r_cd: Dictionary = _fs.call("cambiar_directorio", dest) as Dictionary
			if not bool(r_cd.get("ok", false)):
				return {"ok": false, "error": str(r_cd.get("error", "cd: error"))}
			return {"ok": true, "output": ""}
		"ls":
			return _cmd_ls(args)
		"cat":
			return _cmd_cat(args, stdin_data)
		"grep":
			return _cmd_grep(args, stdin_data)
		"find":
			return _cmd_find(args)
		"base64":
			return _cmd_base64(args, stdin_data)
		_:
			return {"ok": false, "error": "bash: %s: orden no encontrada (usa 'help')" % cmd}


func _cmd_ls(args: Array[String]) -> Dictionary:
	var ocultos: bool = false
	var largo: bool = false
	var rutas: Array[String] = []
	for a: String in args:
		if a.begins_with("-") and a.length() > 1:
			if a.contains("a"):
				ocultos = true
			if a.contains("l"):
				largo = true
		else:
			rutas.append(a)
	var objetivo: String = rutas[0] if not rutas.is_empty() else ""
	var r: Dictionary = _fs.call("listar_directorio", objetivo, ocultos, largo) as Dictionary
	if not bool(r.get("ok", false)):
		return {"ok": false, "error": str(r.get("error", "ls: error"))}
	var entries: Array = r.get("entries", []) as Array
	if largo:
		var lineas: Array[String] = []
		for e_v: Variant in entries:
			var e: Dictionary = e_v as Dictionary
			lineas.append(str(e.get("line", "")))
		return {"ok": true, "output": "\n".join(lineas)}
	var nombres: Array[String] = []
	for e_v: Variant in entries:
		var e: Dictionary = e_v as Dictionary
		var nom: String = str(e.get("name", ""))
		if bool(e.get("is_dir", false)) and nom != "." and nom != "..":
			nom += "/"
		nombres.append(nom)
	return {"ok": true, "output": "  ".join(nombres)}


func _cmd_cat(args: Array[String], stdin_data: String) -> Dictionary:
	if args.is_empty():
		return {"ok": true, "output": stdin_data}
	var salida: String = ""
	for ruta: String in args:
		var r: Dictionary = _fs.call("leer_archivo", ruta) as Dictionary
		if not bool(r.get("ok", false)):
			return {"ok": false, "error": str(r.get("error", "cat: error"))}
		salida += str(r.get("content", ""))
	return {"ok": true, "output": salida}


func _cmd_grep(args: Array[String], stdin_data: String) -> Dictionary:
	var ignorar_mayus: bool = false
	var numerar: bool = false
	var recursivo: bool = false
	var posicionales: Array[String] = []
	for a: String in args:
		if a.begins_with("-") and a.length() > 1:
			if a.contains("i"):
				ignorar_mayus = true
			if a.contains("n"):
				numerar = true
			if a.contains("r") or a.contains("R"):
				recursivo = true
		else:
			posicionales.append(a)
	if posicionales.is_empty():
		return {"ok": false, "error": "Uso: grep [-inr] <patrón> [archivo]"}
	var patron: String = posicionales[0]
	var needle: String = patron.to_lower() if ignorar_mayus else patron
	var coincidencias: Array[String] = []

	if posicionales.size() == 1 and not recursivo:
		var lineas_in: PackedStringArray = stdin_data.split("\n", false)
		for i: int in range(lineas_in.size()):
			var ln: String = lineas_in[i]
			var hay: String = ln.to_lower() if ignorar_mayus else ln
			if hay.contains(needle):
				coincidencias.append("%d:%s" % [i + 1, ln] if numerar else ln)
		return {"ok": true, "output": "\n".join(coincidencias)}

	var archivos_buscar: Array[String] = []
	var mostrar_archivo: bool = false
	if posicionales.size() >= 2:
		var target_raw: String = posicionales[1]
		var target_abs: String = str(_fs.call("normalizar_ruta", target_raw))
		if bool(_fs.call("es_directorio", target_abs)):
			if not recursivo:
				return {"ok": false, "error": "grep: %s: Es un directorio (usa -r)" % target_raw}
			mostrar_archivo = true
			var pref: String = "/" if target_abs == "/" else target_abs + "/"
			for f_abs: String in _fs.call("listar_todos_archivos") as Array[String]:
				if f_abs.begins_with(pref):
					archivos_buscar.append(f_abs)
		else:
			archivos_buscar.append(target_raw)
	else:
		mostrar_archivo = true
		archivos_buscar = _fs.call("listar_todos_archivos") as Array[String]

	for ruta: String in archivos_buscar:
		var r: Dictionary = _fs.call("leer_archivo", ruta) as Dictionary
		if not bool(r.get("ok", false)):
			return {"ok": false, "error": str(r.get("error", "grep: error"))}
		var contenido: String = str(r.get("content", ""))
		var lineas_f: PackedStringArray = contenido.split("\n", false)
		for i: int in range(lineas_f.size()):
			var ln: String = lineas_f[i]
			var hay: String = ln.to_lower() if ignorar_mayus else ln
			if hay.contains(needle):
				var prefijo: String = ""
				if mostrar_archivo:
					prefijo += ruta + ":"
				if numerar:
					prefijo += "%d:" % (i + 1)
				coincidencias.append(prefijo + ln)
	return {"ok": true, "output": "\n".join(coincidencias)}


func _cmd_find(args: Array[String]) -> Dictionary:
	var ruta: String = ""
	var patron: String = ""
	var i: int = 0
	while i < args.size():
		var a: String = args[i]
		if a == "-name" and i + 1 < args.size():
			patron = args[i + 1]
			i += 2
		else:
			if ruta.is_empty():
				ruta = a
			i += 1
	var r: Dictionary = _fs.call("buscar_find", ruta, patron) as Dictionary
	if not bool(r.get("ok", false)):
		return {"ok": false, "error": str(r.get("error", "find: error"))}
	var paths: Array = r.get("paths", []) as Array
	var out: Array[String] = []
	for p_v: Variant in paths:
		out.append(str(p_v))
	return {"ok": true, "output": "\n".join(out)}


func _cmd_base64(args: Array[String], stdin_data: String) -> Dictionary:
	var decode: bool = false
	var archivo: String = ""
	for a: String in args:
		if a == "-d" or a == "--decode":
			decode = true
		elif not a.begins_with("-"):
			archivo = a

	var raw_input: String = stdin_data
	if not archivo.is_empty():
		var r: Dictionary = _fs.call("leer_archivo", archivo) as Dictionary
		if not bool(r.get("ok", false)):
			return {"ok": false, "error": str(r.get("error", "base64: error"))}
		raw_input = str(r.get("content", ""))

	if decode:
		var limpio: String = raw_input.replace("\n", "").replace("\r", "").replace(" ", "").replace("\t", "").strip_edges()
		if limpio.is_empty():
			return {"ok": false, "error": "base64: entrada vacía"}
		var bytes: PackedByteArray = Marshalls.base64_to_raw(limpio)
		if bytes.is_empty():
			return {"ok": false, "error": "base64: entrada inválida"}
		var decodificado: String = bytes.get_string_from_utf8()
		if decodificado.is_empty():
			return {"ok": false, "error": "base64: no se pudo decodificar UTF-8"}
		return {"ok": true, "output": decodificado, "decoded_base64": true}

	var encoded: String = Marshalls.utf8_to_base64(raw_input.strip_edges())
	return {"ok": true, "output": encoded}


# ==============================================================================
# VALIDACIÓN Y ENVÍO (Contratos API intactos)
# ==============================================================================

func _on_validar_bandera_pressed() -> void:
	if not is_instance_valid(input_bandera):
		return
	var valor: String = input_bandera.text.strip_edges()
	if valor.is_empty():
		_mostrar_estado("> Ingresa una bandera con formato S7{...}.", COL_AMBAR)
		return
	if _flag_regex.search(valor) == null:
		_reintentos += 1
		_actualizar_reintentos()
		_reproducir_sfx_ui("error")
		_mostrar_estado("> Formato inválido. Se requiere S7{...} (+1 reintento).", COL_ROJO)
		return

	var esperada: String = str(_fs.call("get_expected_flag")).strip_edges()
	if not esperada.is_empty() and valor != esperada:
		_reintentos += 1
		_actualizar_reintentos()
		_reproducir_sfx_ui("error")
		_mostrar_estado("> Bandera incorrecta. Revisa el vector decodificado (+1 reintento).", COL_ROJO)
		return

	_bandera_validada = valor
	if not _checks_ordenados.is_empty():
		_marcar_check_por_indice(_checks_ordenados.size() - 1)
	_aplicar_estilo_boton_enviar(true)
	_reproducir_sfx_ui("ok")
	_mostrar_estado("> Bandera válida confirmada: %s — listo para enviar." % valor, COL_VERDE)


func _on_enviar_resultado_pressed() -> void:
	if _enviando or _saliendo:
		return
	_cronometro_activo = false

	# Respaldo local garantizado siempre en user://liga_sector7_local.json
	var estado_local: Dictionary = LigaTelemetriaScript.cargar_estado_local()
	var calculo: Dictionary = {}
	if not _oleada.is_empty():
		calculo = LigaTelemetriaScript.registrar_progreso_oleada(
			estado_local,
			_oleada,
			_checks_completados.size(),
			_tiempo_seg,
			_reintentos
		)
		LigaTelemetriaScript.guardar_estado_local(estado_local)

	var api: Node = _obtener_api_client()
	if not is_instance_valid(api) or not api.has_method("is_authenticated") or not bool(api.call("is_authenticated")):
		var pts_local: int = int(calculo.get("puntaje_total", 0))
		_mostrar_estado("> Guardado en local (%d PTS simulados). Inicia sesión para enviar al ranking global." % pts_local, COL_AMBAR)
		return

	_enviando = true
	if is_instance_valid(boton_enviar):
		boton_enviar.disabled = true

	var payload: Dictionary = {
		"checks": _checks_completados.duplicate(),
		"tiempo_seg": maxf(0.0, snappedf(_tiempo_seg, 0.1)),
		"reintentos": maxi(0, _reintentos),
	}
	if not _attempt_nonce.is_empty():
		payload["attempt_nonce"] = _attempt_nonce
	if not _bandera_validada.is_empty():
		payload["flag"] = _bandera_validada

	_mostrar_estado("> Enviando resultado a /api/liga/submit...", COL_ACENTO)
	api.call("submit_liga_attempt", _oleada_id, payload)


func _on_liga_attempt_started(payload: Dictionary) -> void:
	var oid: String = str(payload.get("oleada_id", ""))
	if not oid.is_empty() and oid != _oleada_id:
		return
	_attempt_nonce = str(payload.get("attempt_nonce", "")).strip_edges()
	if is_instance_valid(etiqueta_nonce):
		if not _attempt_nonce.is_empty():
			var preview: String = _attempt_nonce.substr(0, mini(8, _attempt_nonce.length()))
			etiqueta_nonce.text = "NONCE: %s" % preview
			etiqueta_nonce.add_theme_color_override("font_color", COL_VERDE)
		else:
			etiqueta_nonce.text = "NONCE: SIN ID"
			etiqueta_nonce.add_theme_color_override("font_color", COL_AMBAR)


func _on_liga_submission_accepted(oleada_id: String, result: Dictionary) -> void:
	if not oleada_id.is_empty() and oleada_id != _oleada_id:
		return
	_enviando = false
	if is_instance_valid(boton_enviar):
		boton_enviar.disabled = false
	_reproducir_sfx_ui("ok")
	_mostrar_estado(
		"> ¡Resultado verificado! Puntaje: %d PTS | Puesto: #%d (respaldo local actualizado)" % [
			int(result.get("puntaje_total", 0)),
			int(result.get("rank_actual", 0)),
		],
		COL_VERDE
	)


func _on_api_request_failed(endpoint: String, status_code: int, message: String, is_network_error: bool) -> void:
	if endpoint.begins_with("/api/liga/start"):
		if is_instance_valid(etiqueta_nonce):
			etiqueta_nonce.text = "NONCE: ERR %d" % status_code
			etiqueta_nonce.add_theme_color_override("font_color", COL_AMBAR)
		if is_instance_valid(etiqueta_sesion_sup) and is_network_error:
			etiqueta_sesion_sup.text = "[ OFFLINE ]"
			etiqueta_sesion_sup.add_theme_color_override("font_color", COL_AMBAR)
		return
	if endpoint.begins_with("/api/liga/submit"):
		_enviando = false
		if is_instance_valid(boton_enviar):
			boton_enviar.disabled = false
		var detalle: String = message if not message.is_empty() else "Error de envío"
		_reproducir_sfx_ui("error")
		_mostrar_estado(
			"> [ERROR %d] %s — respaldo local conservado en user://liga_sector7_local.json" % [status_code, detalle],
			COL_ROJO
		)


func _unhandled_input(event: InputEvent) -> void:
	if _saliendo:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_on_volver_pressed()


func _on_volver_pressed() -> void:
	if _saliendo:
		return
	_saliendo = true
	if is_instance_valid(boton_volver):
		boton_volver.disabled = true
	if is_instance_valid(boton_enviar):
		boton_enviar.disabled = true
	get_tree().change_scene_to_file(ESCENA_LIGA)
