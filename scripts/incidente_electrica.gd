# Proyecto Quimera - Sistema de Analisis Forense
# Copyright (C) 2026 Luis Jimenez
# Licencia: GNU GPL v3.0 (ver LICENSE)

extends Control

const ESCENA_SELECTOR_INCIDENTES: String = "res://scenes/selector_incidentes.tscn"
const IncidenteElectricaFSScript = preload("res://scripts/incidente_electrica_fs.gd")
const FishInputHelperScript: GDScript = preload("res://scripts/fish_input_helper.gd")
const FUENTE_MONO: FontFile = preload("res://assets/fonts/JetBrainsMono-VariableFont_wght.ttf")

const COLOR_FONDO: Color = Color(0.063, 0.071, 0.086, 1.0)
const COLOR_PANEL: Color = Color(0.094, 0.110, 0.133, 0.96)
const COLOR_PANEL_INTERNO: Color = Color(0.055, 0.067, 0.082, 0.98)
const COLOR_CABECERA: Color = Color(0.137, 0.161, 0.196, 0.98)
const COLOR_RIEL: Color = Color(0.075, 0.086, 0.106, 0.98)
const COLOR_ACERO: Color = Color(0.298, 0.345, 0.408, 0.36)
const COLOR_AMBAR: Color = Color(0.961, 0.651, 0.137, 1.0)
const COLOR_AMBAR_BORDE: Color = Color(0.898, 0.608, 0.157, 0.40)
const COLOR_VERDE: Color = Color(0.204, 0.827, 0.600, 1.0)
const COLOR_ROJO: Color = Color(0.937, 0.267, 0.267, 1.0)
const COLOR_CIAN: Color = Color(0.220, 0.741, 0.973, 1.0)
const COLOR_TEXTO: Color = Color(0.910, 0.937, 0.965, 1.0)
const COLOR_TEXTO_SUAVE: Color = Color(0.600, 0.659, 0.733, 1.0)
const COLOR_BTN_BG: Color = Color(0.149, 0.176, 0.216, 0.98)


class FondoSCADAElectricaOS extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 10.0 or h <= 10.0:
			return

		# Rejilla milimetrica sutil de ingenieria electrica
		var paso: float = 36.0
		var col_grid: Color = Color(0.32, 0.40, 0.48, 0.08)
		var x: float = 0.0
		while x < w:
			draw_line(Vector2(x, 0.0), Vector2(x, h), col_grid, 1.0)
			x += paso
		var y: float = 0.0
		while y < h:
			draw_line(Vector2(0.0, y), Vector2(w, y), col_grid, 1.0)
			y += paso

		# Lineas de alta tension y nodos en esquinas
		var c_linea: Color = Color(0.90, 0.61, 0.16, 0.12)
		var trazos: Array[PackedVector2Array] = [
			PackedVector2Array([Vector2(0.0, h * 0.14), Vector2(w * 0.18, h * 0.14), Vector2(w * 0.24, h * 0.22)]),
			PackedVector2Array([Vector2(w, h * 0.18), Vector2(w * 0.80, h * 0.18), Vector2(w * 0.74, h * 0.28)]),
			PackedVector2Array([Vector2(0.0, h * 0.86), Vector2(w * 0.16, h * 0.86), Vector2(w * 0.22, h * 0.78)]),
			PackedVector2Array([Vector2(w, h * 0.82), Vector2(w * 0.84, h * 0.82), Vector2(w * 0.76, h * 0.72)]),
		]
		for trazo: PackedVector2Array in trazos:
			draw_polyline(trazo, c_linea, 2.0, true)
			var ult: Vector2 = trazo[trazo.size() - 1]
			draw_circle(ult, 3.5, Color(0.96, 0.65, 0.14, 0.22))

		# Marca de agua central: barra colectora + rayo + Centro de Despacho Nacional
		var cx: float = w * 0.5
		var cy: float = h * 0.5
		draw_line(Vector2(cx - 120.0, cy - 34.0), Vector2(cx + 120.0, cy - 34.0), Color(0.90, 0.61, 0.16, 0.12), 4.0)
		var rayo: PackedVector2Array = PackedVector2Array([
			Vector2(cx + 6.0, cy - 62.0),
			Vector2(cx - 16.0, cy - 18.0),
			Vector2(cx + 2.0, cy - 18.0),
			Vector2(cx - 8.0, cy + 16.0),
			Vector2(cx + 18.0, cy - 28.0),
			Vector2(cx + 1.0, cy - 28.0),
		])
		draw_colored_polygon(rayo, Color(0.96, 0.65, 0.14, 0.10))

		var fuente: Font = ThemeDB.fallback_font
		if fuente != null:
			draw_string(
				fuente,
				Vector2(cx - 190.0, cy + 40.0),
				"CENTRO DE DESPACHO NACIONAL",
				HORIZONTAL_ALIGNMENT_CENTER,
				380.0,
				18,
				Color(0.86, 0.72, 0.44, 0.14)
			)
			draw_string(
				fuente,
				Vector2(cx - 190.0, cy + 58.0),
				"SCADA-RED 9.1 · SIN-01",
				HORIZONTAL_ALIGNMENT_CENTER,
				380.0,
				11,
				Color(0.62, 0.72, 0.80, 0.16)
			)


class DiagramaRedElectrica extends Control:
	var estado_red: Dictionary = {}

	func actualizar_estado(nuevo_estado: Dictionary) -> void:
		estado_red = nuevo_estado
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 20.0 or h <= 20.0:
			return

		draw_rect(Rect2(0.0, 0.0, w, h), Color(0.047, 0.055, 0.067, 1.0), true)
		draw_rect(Rect2(0.0, 0.0, w, h), Color(0.28, 0.34, 0.41, 0.85), false, 1.0)

		var frec: float = float(estado_red.get("frecuencia_hz", 60.0))
		var frec_ok: bool = bool(estado_red.get("frecuencia_estable", false))
		var desvio_on: bool = bool(estado_red.get("desvio_fisico_activo", true))
		var col_barra: Color = Color(0.20, 0.83, 0.60, 1.0) if frec_ok else Color(0.96, 0.65, 0.14, 1.0)
		if frec < 58.8 or frec > 61.0:
			col_barra = Color(0.94, 0.27, 0.27, 1.0)

		# Barra Nacional horizontal
		var y_bus: float = 20.0
		draw_line(Vector2(24.0, y_bus), Vector2(w - 24.0, y_bus), col_barra, 4.0)
		var fuente: Font = ThemeDB.fallback_font
		if fuente != null:
			draw_string(
				fuente,
				Vector2(10.0, 13.0),
				"BARRA NACIONAL SIN-01 · %.2f Hz" % frec,
				HORIZONTAL_ALIGNMENT_CENTER,
				w - 20.0,
				10,
				col_barra
			)

		var raw_subs: Variant = estado_red.get("subestaciones", [])
		if not (raw_subs is Array):
			return
		var subs: Array = raw_subs as Array
		if subs.is_empty():
			return

		var n: int = subs.size()
		var tramo: float = (w - 48.0) / float(n)
		for i: int in range(n):
			var info: Dictionary = subs[i] as Dictionary
			var id_s: String = str(info.get("id", ""))
			var activa: bool = bool(info.get("activa", false))
			var sobrecarga: bool = bool(info.get("sobrecarga", false))
			var carga: int = int(info.get("carga_real_mw", 0))
			var cap: int = int(info.get("capacidad_mw", 0))

			var nx: float = 24.0 + tramo * (float(i) + 0.5)
			var col_n: Color = Color(0.42, 0.48, 0.55, 1.0)
			if activa and sobrecarga:
				col_n = Color(0.94, 0.27, 0.27, 1.0)
			elif activa:
				col_n = Color(0.20, 0.83, 0.60, 1.0)

			draw_line(Vector2(nx, y_bus), Vector2(nx, 36.0), col_n, 2.2)
			var caja: Rect2 = Rect2(nx - 42.0, 36.0, 84.0, 26.0)
			draw_rect(caja, Color(0.11, 0.13, 0.16, 1.0), true)
			draw_rect(caja, col_n, false, 1.6)
			if fuente != null:
				draw_string(fuente, Vector2(caja.position.x, caja.position.y + 11.0), id_s.to_upper(), HORIZONTAL_ALIGNMENT_CENTER, caja.size.x, 11, Color(0.92, 0.95, 0.98, 1.0))
				draw_string(fuente, Vector2(caja.position.x, caja.position.y + 22.0), "%d/%d MW" % [carga, cap], HORIZONTAL_ALIGNMENT_CENTER, caja.size.x, 11, col_n)

			# Ramal DESVIO-AUX saliendo de Occidente
			if id_s == "occidente":
				var col_d: Color = Color(0.94, 0.27, 0.27, 1.0) if desvio_on else Color(0.32, 0.40, 0.46, 0.6)
				draw_line(Vector2(nx + 42.0, 49.0), Vector2(nx + 58.0, 49.0), col_d, 2.0)
				draw_circle(Vector2(nx + 60.0, 49.0), 3.0, col_d)
				if fuente != null:
					var tag_d: String = "+240" if desvio_on else "OFF"
					draw_string(fuente, Vector2(nx + 42.0, 68.0), tag_d, HORIZONTAL_ALIGNMENT_CENTER, 36.0, 11, col_d)


class TiradorEsquinaSCADA extends Control:
	func _init() -> void:
		mouse_default_cursor_shape = Control.CURSOR_FDIAGSIZE
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var col: Color = Color(0.90, 0.61, 0.16, 0.85)
		draw_line(Vector2(w - 4.0, h - 13.0), Vector2(w - 13.0, h - 4.0), col, 1.5)
		draw_line(Vector2(w - 4.0, h - 9.0), Vector2(w - 9.0, h - 4.0), col, 1.5)
		draw_line(Vector2(w - 4.0, h - 5.0), Vector2(w - 5.0, h - 4.0), col, 1.5)


@onready var audio_sfx: AudioStreamPlayer = %AudioSFX

var _fs: IncidenteElectricaFSScript = IncidenteElectricaFSScript.new()
var _sfx_tecleo: AudioStream = null
var _sfx_exito: AudioStream = null
var _sfx_error: AudioStream = null
var _sfx_correo: AudioStream = null

var _ventanas: Dictionary = {}
var _indicadores_riel: Dictionary = {}
var _historial_comandos: Array[String] = []
var _indice_historial: int = 0
var _ruta_explorador: String = IncidenteElectricaFSScript.RUTA_DESPACHO
var _ruta_archivo_visor: String = IncidenteElectricaFSScript.RUTA_LOG_ALERTA
var _mostrar_ocultos: bool = false
var _layout_personalizado: bool = false
var _transicion_en_curso: bool = false

var _ventana_arrastrada: String = ""
var _pos_inicio_mouse: Vector2 = Vector2.ZERO
var _pos_inicio_ventana: Vector2 = Vector2.ZERO
var _arrastre_movido: bool = false

var _ventana_redim: String = ""
var _modo_redim: String = ""
var _inicio_mouse_redim: Vector2 = Vector2.ZERO
var _tam_inicio_redim: Vector2 = Vector2.ZERO

var _capa_trabajo: Control = null
var _lbl_telemetria_sup: Label = null
var _panel_estado_sup: PanelContainer = null
var _ico_estado_sup: TextureRect = null
var _lbl_estado_sup: Label = null

var _diagrama_red: DiagramaRedElectrica = null
var _lbl_resumen_sim: Label = null
var _tarjetas_nodos: Dictionary = {}
var _lbl_desvio_sim: Label = null
var _btn_aislar_desvio: Button = null

var _fish: FishInputHelperScript = null
var _salida_consola: RichTextLabel = null
var _lbl_prompt_top: RichTextLabel = null
var _lbl_prompt: RichTextLabel = null
var _overlay_fish: RichTextLabel = null
var _entrada_consola: LineEdit = null
var _sugerencia_actual: String = ""

var _lista_explorador: VBoxContainer = null
var _lbl_ruta_exp: Label = null
var _btn_ocultos: Button = null
var _lbl_archivo_visor: Label = null
var _texto_visor: RichTextLabel = null

var _ico_check_desvio: TextureRect = null
var _lbl_check_desvio: Label = null
var _ico_check_perfil: TextureRect = null
var _lbl_check_perfil: Label = null
var _ico_check_estab: TextureRect = null
var _lbl_check_estab: Label = null
var _btn_verificar: Button = null
var _lbl_feedback_aud: Label = null

var _panel_intro: Control = null
var _panel_exito: Control = null


func _ready() -> void:
	_fish = FishInputHelperScript.new()
	_fish.registrar_comandos(IncidenteElectricaFSScript.COMANDOS_AUTOCOMPLETADO)
	_cargar_audio()
	_construir_interfaz()
	_actualizar_explorador()
	_abrir_archivo_en_visor(IncidenteElectricaFSScript.RUTA_LOG_ALERTA)
	_actualizar_todo_estado()
	_actualizar_prompt_consola()
	_imprimir_bienvenida_consola()
	call_deferred("_ordenar_ventanas", false)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			_levantar_ventana_bajo_cursor(mb.global_position)


func _cargar_audio() -> void:
	var gestor_musica: Node = get_node_or_null("/root/GestorMusica")
	if gestor_musica != null and gestor_musica.has_method("reproducir_musica"):
		gestor_musica.reproducir_musica("terminal")
	_sfx_tecleo = load("res://assets/audio/sfx/tecleo.wav") as AudioStream
	_sfx_exito = load("res://assets/audio/sfx/exito.wav") as AudioStream
	_sfx_error = load("res://assets/audio/sfx/error.wav") as AudioStream
	_sfx_correo = load("res://assets/audio/sfx/correo.wav") as AudioStream


func _reproducir_sfx(tipo: String) -> void:
	if not is_instance_valid(audio_sfx):
		return
	var stream: AudioStream = null
	match tipo:
		"tecleo":
			stream = _sfx_tecleo
		"exito":
			stream = _sfx_exito
		"error":
			stream = _sfx_error
		"correo":
			stream = _sfx_correo
	if stream != null:
		audio_sfx.stream = stream
		audio_sfx.play()


func _crear_sb(
	bg: Color,
	borde: Color,
	grosor: int = 1,
	radio: int = 4,
	pad_x: int = 8,
	pad_y: int = 5,
	sombra: bool = false
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = borde
	sb.set_border_width_all(grosor)
	sb.set_corner_radius_all(radio)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	if sombra:
		sb.shadow_color = Color(0.0, 0.0, 0.0, 0.50)
		sb.shadow_size = 10
		sb.shadow_offset = Vector2(0, 3)
	return sb


func _crear_sb_cabecera(expandida: bool) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = COLOR_CABECERA
	sb.border_color = COLOR_AMBAR_BORDE
	sb.border_width_bottom = 1 if expandida else 0
	sb.corner_radius_top_left = 4
	sb.corner_radius_top_right = 4
	sb.corner_radius_bottom_left = 0 if expandida else 4
	sb.corner_radius_bottom_right = 0 if expandida else 4
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	return sb


func _estilizar_boton(btn: Button, borde: Color = COLOR_ACERO, tam_f: int = 11, pad_x: int = 8, pad_y: int = 3) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_stylebox_override("normal", _crear_sb(COLOR_BTN_BG, borde, 1, 4, pad_x, pad_y))
	btn.add_theme_stylebox_override("hover", _crear_sb(Color(0.22, 0.26, 0.32, 1.0), COLOR_AMBAR, 1, 4, pad_x, pad_y))
	btn.add_theme_stylebox_override("pressed", _crear_sb(Color(0.12, 0.22, 0.19, 1.0), COLOR_VERDE, 1, 4, pad_x, pad_y))
	btn.add_theme_stylebox_override("disabled", _crear_sb(Color(0.09, 0.11, 0.13, 0.72), Color(0.24, 0.28, 0.33, 0.45), 1, 4, pad_x, pad_y))
	btn.add_theme_font_size_override("font_size", tam_f)
	btn.add_theme_color_override("font_color", COLOR_TEXTO)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_disabled_color", Color(0.55, 0.62, 0.68, 0.8))


func _cargar_icono(ruta: String) -> Texture2D:
	if ResourceLoader.exists(ruta):
		return load(ruta) as Texture2D
	return null


func _crear_icono_estado(ruta: String, tam: Vector2 = Vector2(14, 14)) -> TextureRect:
	var tr: TextureRect = TextureRect.new()
	tr.texture = _cargar_icono(ruta)
	tr.custom_minimum_size = tam
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


func _estilizar_boton_cabecera(btn: Button) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = Vector2(22, 20)
	btn.expand_icon = true
	btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	btn.add_theme_stylebox_override("normal", _crear_sb(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 2, 2, 1))
	btn.add_theme_stylebox_override("hover", _crear_sb(Color(1.0, 1.0, 1.0, 0.14), COLOR_AMBAR, 1, 2, 2, 1))
	btn.add_theme_stylebox_override("pressed", _crear_sb(Color(1.0, 1.0, 1.0, 0.24), COLOR_VERDE, 1, 2, 2, 1))
	btn.add_theme_font_size_override("font_size", 11)
	btn.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)


func _construir_interfaz() -> void:
	var bg: ColorRect = ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = COLOR_FONDO
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var raiz: VBoxContainer = VBoxContainer.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.add_theme_constant_override("separation", 0)
	add_child(raiz)

	raiz.add_child(_construir_barra_superior())

	var cuerpo_h: HBoxContainer = HBoxContainer.new()
	cuerpo_h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cuerpo_h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cuerpo_h.add_theme_constant_override("separation", 0)
	raiz.add_child(cuerpo_h)

	cuerpo_h.add_child(_construir_riel_izquierdo())

	_capa_trabajo = Control.new()
	_capa_trabajo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_capa_trabajo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_capa_trabajo.clip_contents = true
	_capa_trabajo.resized.connect(_on_capa_trabajo_resized)
	cuerpo_h.add_child(_capa_trabajo)

	_capa_trabajo.add_child(FondoSCADAElectricaOS.new())

	_construir_ventana_simulador()
	_construir_ventana_consola()
	_construir_ventana_explorador()
	_construir_ventana_auditoria()

	_construir_overlay_intro()
	_construir_overlay_exito()


func _construir_barra_superior() -> PanelContainer:
	var barra: PanelContainer = PanelContainer.new()
	barra.custom_minimum_size = Vector2(0, 38)
	var sb: StyleBoxFlat = _crear_sb(Color(0.075, 0.086, 0.106, 0.98), COLOR_AMBAR_BORDE, 0, 0, 12, 4)
	sb.border_width_bottom = 2
	barra.add_theme_stylebox_override("panel", sb)

	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	barra.add_child(h)

	var ico_sector: TextureRect = _crear_icono_estado("res://assets/icons/sectors/electrica.svg", Vector2(22, 22))
	h.add_child(ico_sector)

	var marca: Label = Label.new()
	marca.text = "SCADA-RED 9.1 | CENTRO DE DESPACHO NACIONAL"
	marca.add_theme_font_size_override("font_size", 12)
	marca.add_theme_color_override("font_color", COLOR_AMBAR)
	h.add_child(marca)

	_lbl_telemetria_sup = Label.new()
	_lbl_telemetria_sup.text = "CARGA: 0 / 0 MW · FREC: 60.00 Hz · DESVÍO: ACTIVO"
	_lbl_telemetria_sup.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_telemetria_sup.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_telemetria_sup.add_theme_font_size_override("font_size", 11)
	_lbl_telemetria_sup.add_theme_color_override("font_color", COLOR_TEXTO)
	h.add_child(_lbl_telemetria_sup)

	_panel_estado_sup = PanelContainer.new()
	_panel_estado_sup.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_panel_estado_sup.add_theme_stylebox_override("panel", _crear_sb(Color(0.28, 0.09, 0.10, 0.95), COLOR_ROJO, 1, 3, 8, 2))
	h.add_child(_panel_estado_sup)

	var h_estado_sup: HBoxContainer = HBoxContainer.new()
	h_estado_sup.add_theme_constant_override("separation", 5)
	_panel_estado_sup.add_child(h_estado_sup)

	_ico_estado_sup = _crear_icono_estado("res://assets/icons/ui/status_alert.svg", Vector2(14, 14))
	h_estado_sup.add_child(_ico_estado_sup)

	_lbl_estado_sup = Label.new()
	_lbl_estado_sup.text = "ALERTA DE FRECUENCIA"
	_lbl_estado_sup.add_theme_font_size_override("font_size", 11)
	_lbl_estado_sup.add_theme_color_override("font_color", Color(1.0, 0.65, 0.65, 1.0))
	h_estado_sup.add_child(_lbl_estado_sup)

	var hora: Label = Label.new()
	hora.text = "19:30 PICO"
	hora.add_theme_font_size_override("font_size", 11)
	hora.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
	h.add_child(hora)

	var btn_volver: Button = Button.new()
	btn_volver.text = "VOLVER A INCIDENTES"
	_estilizar_boton(btn_volver, COLOR_ACERO, 11, 10, 3)
	btn_volver.pressed.connect(_on_volver_incidentes_pressed)
	h.add_child(btn_volver)
	return barra


func _construir_riel_izquierdo() -> PanelContainer:
	var riel: PanelContainer = PanelContainer.new()
	riel.custom_minimum_size = Vector2(56, 0)
	var sb: StyleBoxFlat = _crear_sb(COLOR_RIEL, COLOR_ACERO, 0, 0, 4, 8)
	sb.border_width_right = 1
	riel.add_theme_stylebox_override("panel", sb)

	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	v.alignment = BoxContainer.ALIGNMENT_BEGIN
	riel.add_child(v)

	_agregar_boton_riel(v, "simulador", "SUB", "Simulador de Subestaciones", func() -> void: _mostrar_ventana("simulador", true))
	_agregar_boton_riel(v, "consola", "CON", "Consola SCADA", func() -> void: _mostrar_ventana("consola", true); _enfocar_entrada_consola())
	_agregar_boton_riel(v, "explorador", "LOG", "Explorador y Visor de Logs", func() -> void: _mostrar_ventana("explorador", true))
	_agregar_boton_riel(v, "auditoria", "AUD", "Auditoría de Despacho", func() -> void: _mostrar_ventana("auditoria", true))

	var sep: HSeparator = HSeparator.new()
	v.add_child(sep)

	_agregar_boton_riel(v, "ordenar", "ORD", "Reordenar ventanas", func() -> void: _reproducir_sfx("tecleo"); _ordenar_ventanas(true))
	_agregar_boton_riel(v, "info", "INF", "Resumen del incidente", _on_abrir_info_pressed)
	return riel


func _agregar_boton_riel(contenedor: VBoxContainer, id: String, sigla: String, tip: String, accion: Callable) -> void:
	var btn: Button = Button.new()
	btn.custom_minimum_size = Vector2(46, 42)
	btn.tooltip_text = tip
	_estilizar_boton(btn, COLOR_ACERO, 11, 2, 2)
	btn.pressed.connect(accion)

	var v: VBoxContainer = VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 3)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(v)

	var lbl: Label = Label.new()
	lbl.text = sigla
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", COLOR_TEXTO)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(lbl)

	var ind: ColorRect = ColorRect.new()
	ind.custom_minimum_size = Vector2(22, 2)
	ind.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ind.color = Color(0.35, 0.42, 0.50, 0.4)
	ind.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(ind)

	contenedor.add_child(btn)
	_indicadores_riel[id] = ind


func _on_abrir_info_pressed() -> void:
	_reproducir_sfx("tecleo")
	if is_instance_valid(_panel_intro):
		_panel_intro.visible = true
		_panel_intro.move_to_front()


func _actualizar_indicadores_riel() -> void:
	for id_v: Variant in ["simulador", "consola", "explorador", "auditoria"]:
		var id: String = str(id_v)
		if not _indicadores_riel.has(id) or not _ventanas.has(id):
			continue
		var ind: ColorRect = _indicadores_riel[id]
		var info: Dictionary = _ventanas[id]
		var root_v: Control = info["root"]
		if not root_v.visible:
			ind.color = Color(0.38, 0.44, 0.50, 0.30)
		elif bool(info["expandida"]):
			ind.color = COLOR_AMBAR
		else:
			ind.color = COLOR_CIAN


func _levantar_ventana_bajo_cursor(pos_global: Vector2) -> void:
	if not is_instance_valid(_capa_trabajo):
		return
	if is_instance_valid(_panel_intro) and _panel_intro.visible:
		return
	if is_instance_valid(_panel_exito) and _panel_exito.visible:
		return
	var total: int = _capa_trabajo.get_child_count()
	for i: int in range(total - 1, -1, -1):
		var hijo: Node = _capa_trabajo.get_child(i)
		if hijo is Control and not (hijo is FondoSCADAElectricaOS):
			var ctrl: Control = hijo as Control
			if ctrl.visible and ctrl.get_global_rect().has_point(pos_global):
				ctrl.move_to_front()
				return


func _crear_ventana_scada(
	id: String,
	titulo_txt: String,
	rect_inicial: Rect2,
	tam_min: Vector2
) -> VBoxContainer:
	var root_v: Control = Control.new()
	root_v.position = rect_inicial.position
	root_v.size = rect_inicial.size
	root_v.custom_minimum_size = tam_min
	root_v.mouse_filter = Control.MOUSE_FILTER_PASS
	_capa_trabajo.add_child(root_v)

	var panel: PanelContainer = PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", _crear_sb(COLOR_PANEL, COLOR_ACERO, 1, 4, 0, 0, true))
	root_v.add_child(panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 0)
	panel.add_child(vbox)

	var barra: PanelContainer = PanelContainer.new()
	barra.custom_minimum_size = Vector2(0, 28)
	barra.tooltip_text = "Arrastra para mover · Clic para colapsar o expandir"
	barra.gui_input.connect(_on_cabecera_gui_input.bind(id))
	vbox.add_child(barra)

	var h_bar: HBoxContainer = HBoxContainer.new()
	h_bar.add_theme_constant_override("separation", 4)
	h_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	barra.add_child(h_bar)

	var lbl_tit: Label = Label.new()
	lbl_tit.text = titulo_txt
	lbl_tit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_tit.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	lbl_tit.add_theme_font_size_override("font_size", 11)
	lbl_tit.add_theme_color_override("font_color", COLOR_AMBAR)
	lbl_tit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h_bar.add_child(lbl_tit)

	var btn_col: Button = Button.new()
	btn_col.text = ""
	btn_col.icon = _cargar_icono("res://assets/icons/ui/win_minimize.svg")
	_estilizar_boton_cabecera(btn_col)
	btn_col.pressed.connect(func() -> void: _alternar_colapso(id))
	h_bar.add_child(btn_col)

	var btn_max: Button = Button.new()
	btn_max.text = ""
	btn_max.icon = _cargar_icono("res://assets/icons/ui/win_maximize.svg")
	_estilizar_boton_cabecera(btn_max)
	btn_max.pressed.connect(func() -> void: _alternar_maximizar(id))
	h_bar.add_child(btn_max)

	var btn_x: Button = Button.new()
	btn_x.text = ""
	btn_x.icon = _cargar_icono("res://assets/icons/ui/win_close.svg")
	_estilizar_boton_cabecera(btn_x)
	btn_x.pressed.connect(func() -> void: _cerrar_ventana(id))
	h_bar.add_child(btn_x)

	var margen: MarginContainer = MarginContainer.new()
	margen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margen.add_theme_constant_override("margin_left", 8)
	margen.add_theme_constant_override("margin_top", 6)
	margen.add_theme_constant_override("margin_right", 8)
	margen.add_theme_constant_override("margin_bottom", 8)
	vbox.add_child(margen)

	var contenido: VBoxContainer = VBoxContainer.new()
	contenido.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	contenido.size_flags_vertical = Control.SIZE_EXPAND_FILL
	contenido.add_theme_constant_override("separation", 5)
	margen.add_child(contenido)

	# Tiradores de redimensionamiento
	var b_der: Control = Control.new()
	b_der.anchor_left = 1.0
	b_der.anchor_right = 1.0
	b_der.anchor_top = 0.0
	b_der.anchor_bottom = 1.0
	b_der.offset_left = -6.0
	b_der.offset_right = 2.0
	b_der.offset_top = 30.0
	b_der.offset_bottom = -16.0
	b_der.mouse_default_cursor_shape = Control.CURSOR_HSIZE
	b_der.gui_input.connect(_on_borde_redim_input.bind(id, "right"))
	root_v.add_child(b_der)

	var b_abajo: Control = Control.new()
	b_abajo.anchor_left = 0.0
	b_abajo.anchor_right = 1.0
	b_abajo.anchor_top = 1.0
	b_abajo.anchor_bottom = 1.0
	b_abajo.offset_left = 6.0
	b_abajo.offset_right = -16.0
	b_abajo.offset_top = -6.0
	b_abajo.offset_bottom = 2.0
	b_abajo.mouse_default_cursor_shape = Control.CURSOR_VSIZE
	b_abajo.gui_input.connect(_on_borde_redim_input.bind(id, "bottom"))
	root_v.add_child(b_abajo)

	var esq: TiradorEsquinaSCADA = TiradorEsquinaSCADA.new()
	esq.anchor_left = 1.0
	esq.anchor_right = 1.0
	esq.anchor_top = 1.0
	esq.anchor_bottom = 1.0
	esq.offset_left = -16.0
	esq.offset_right = 0.0
	esq.offset_top = -16.0
	esq.offset_bottom = 0.0
	esq.gui_input.connect(_on_borde_redim_input.bind(id, "corner"))
	root_v.add_child(esq)

	_ventanas[id] = {
		"root": root_v,
		"barra": barra,
		"lbl_tit": lbl_tit,
		"btn_col": btn_col,
		"btn_max": btn_max,
		"cuerpo": margen,
		"b_der": b_der,
		"b_abajo": b_abajo,
		"esq": esq,
		"titulo": titulo_txt,
		"expandida": true,
		"maximizada": false,
		"tam_min": tam_min,
		"altura_abierta": rect_inicial.size.y,
		"rect_normal": rect_inicial,
	}
	_refrescar_cabecera(id)
	return contenido


func _refrescar_cabecera(id: String) -> void:
	if not _ventanas.has(id):
		return
	var info: Dictionary = _ventanas[id]
	var exp_on: bool = bool(info["expandida"])
	var max_on: bool = bool(info["maximizada"])
	(info["barra"] as PanelContainer).add_theme_stylebox_override("panel", _crear_sb_cabecera(exp_on))
	(info["lbl_tit"] as Label).text = str(info["titulo"])
	(info["btn_col"] as Button).icon = _cargar_icono("res://assets/icons/ui/win_minimize.svg" if exp_on else "res://assets/icons/ui/win_restore.svg")
	(info["btn_max"] as Button).icon = _cargar_icono("res://assets/icons/ui/win_restore.svg" if max_on else "res://assets/icons/ui/win_maximize.svg")
	var tir_on: bool = exp_on and not max_on
	(info["b_der"] as Control).visible = tir_on
	(info["b_abajo"] as Control).visible = tir_on
	(info["esq"] as Control).visible = tir_on


func _on_cabecera_gui_input(event: InputEvent, id: String) -> void:
	if not _ventanas.has(id):
		return
	var info: Dictionary = _ventanas[id]
	var root_v: Control = info["root"]
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				root_v.move_to_front()
				if bool(info["maximizada"]):
					return
				_ventana_arrastrada = id
				_pos_inicio_mouse = get_global_mouse_position()
				_pos_inicio_ventana = root_v.position
				_arrastre_movido = false
			elif _ventana_arrastrada == id:
				var movio: bool = _arrastre_movido
				_ventana_arrastrada = ""
				if not movio:
					_alternar_colapso(id)
	elif event is InputEventMouseMotion and _ventana_arrastrada == id:
		var delta: Vector2 = get_global_mouse_position() - _pos_inicio_mouse
		if delta.length() > 6.0:
			_arrastre_movido = true
			_layout_personalizado = true
		if _arrastre_movido:
			var area: Vector2 = _capa_trabajo.size
			root_v.position = Vector2(
				clampf(_pos_inicio_ventana.x + delta.x, 0.0, maxf(0.0, area.x - 120.0)),
				clampf(_pos_inicio_ventana.y + delta.y, 0.0, maxf(0.0, area.y - 36.0))
			)
			info["rect_normal"] = Rect2(root_v.position, root_v.size)


func _on_borde_redim_input(event: InputEvent, id: String, modo: String) -> void:
	if not _ventanas.has(id) or not is_instance_valid(_capa_trabajo):
		return
	var info: Dictionary = _ventanas[id]
	var root_v: Control = info["root"]
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				root_v.move_to_front()
				if bool(info["maximizada"]) or not bool(info["expandida"]):
					return
				_ventana_redim = id
				_modo_redim = modo
				_inicio_mouse_redim = get_global_mouse_position()
				_tam_inicio_redim = root_v.size
			elif _ventana_redim == id:
				_ventana_redim = ""
				_modo_redim = ""
	elif event is InputEventMouseMotion and _ventana_redim == id:
		var delta: Vector2 = get_global_mouse_position() - _inicio_mouse_redim
		var min_t: Vector2 = info["tam_min"]
		var area: Vector2 = _capa_trabajo.size
		var nuevo: Vector2 = _tam_inicio_redim
		if _modo_redim == "right" or _modo_redim == "corner":
			nuevo.x = clampf(_tam_inicio_redim.x + delta.x, min_t.x, maxf(min_t.x, area.x - root_v.position.x - 4.0))
		if _modo_redim == "bottom" or _modo_redim == "corner":
			nuevo.y = clampf(_tam_inicio_redim.y + delta.y, min_t.y, maxf(min_t.y, area.y - root_v.position.y - 4.0))
		_layout_personalizado = true
		root_v.size = nuevo
		info["altura_abierta"] = nuevo.y
		info["rect_normal"] = Rect2(root_v.position, nuevo)


func _alternar_colapso(id: String) -> void:
	if not _ventanas.has(id):
		return
	_establecer_expandida(id, not bool(_ventanas[id]["expandida"]))
	_reproducir_sfx("tecleo")


func _establecer_expandida(id: String, expandida: bool) -> void:
	if not _ventanas.has(id):
		return
	var info: Dictionary = _ventanas[id]
	var root_v: Control = info["root"]
	var min_t: Vector2 = info["tam_min"]
	if bool(info["expandida"]) and not expandida:
		info["altura_abierta"] = maxf(root_v.size.y, min_t.y)
	info["expandida"] = expandida
	(info["cuerpo"] as Control).visible = expandida
	if expandida:
		root_v.custom_minimum_size = min_t
		root_v.size = Vector2(maxf(root_v.size.x, min_t.x), maxf(float(info["altura_abierta"]), min_t.y))
	else:
		if bool(info["maximizada"]):
			var r_prev: Rect2 = info["rect_normal"]
			info["maximizada"] = false
			root_v.position = r_prev.position
			root_v.size = Vector2(r_prev.size.x, 30.0)
		root_v.custom_minimum_size = Vector2(min_t.x, 30.0)
		root_v.size = Vector2(root_v.size.x, 30.0)
	_refrescar_cabecera(id)
	_actualizar_indicadores_riel()


func _alternar_maximizar(id: String) -> void:
	if not _ventanas.has(id) or not is_instance_valid(_capa_trabajo):
		return
	var info: Dictionary = _ventanas[id]
	var root_v: Control = info["root"]
	_layout_personalizado = true
	if bool(info["maximizada"]):
		var r_prev: Rect2 = info["rect_normal"]
		info["maximizada"] = false
		info["expandida"] = true
		(info["cuerpo"] as Control).visible = true
		root_v.custom_minimum_size = info["tam_min"]
		root_v.position = r_prev.position
		root_v.size = r_prev.size
		info["altura_abierta"] = r_prev.size.y
	else:
		if bool(info["expandida"]):
			info["rect_normal"] = Rect2(root_v.position, root_v.size)
			info["altura_abierta"] = root_v.size.y
		else:
			info["rect_normal"] = Rect2(root_v.position, Vector2(root_v.size.x, float(info["altura_abierta"])))
			info["expandida"] = true
			(info["cuerpo"] as Control).visible = true
		var area: Vector2 = _capa_trabajo.size
		root_v.custom_minimum_size = info["tam_min"]
		root_v.position = Vector2(6.0, 6.0)
		root_v.size = Vector2(maxf(380.0, area.x - 12.0), maxf(240.0, area.y - 12.0))
		info["maximizada"] = true
	root_v.move_to_front()
	_refrescar_cabecera(id)
	_actualizar_indicadores_riel()
	_reproducir_sfx("tecleo")


func _cerrar_ventana(id: String) -> void:
	if not _ventanas.has(id):
		return
	(_ventanas[id]["root"] as Control).visible = false
	_reproducir_sfx("tecleo")
	_actualizar_indicadores_riel()


func _mostrar_ventana(id: String, expandir: bool = true) -> void:
	if not _ventanas.has(id):
		return
	var root_v: Control = _ventanas[id]["root"]
	root_v.visible = true
	root_v.move_to_front()
	if expandir:
		_establecer_expandida(id, true)
	_actualizar_indicadores_riel()


func _on_capa_trabajo_resized() -> void:
	if _layout_personalizado:
		var area: Vector2 = _capa_trabajo.size
		for id_v: Variant in _ventanas.keys():
			var info: Dictionary = _ventanas[str(id_v)]
			var root_v: Control = info["root"]
			if bool(info["maximizada"]):
				root_v.position = Vector2(6.0, 6.0)
				root_v.size = Vector2(maxf(380.0, area.x - 12.0), maxf(240.0, area.y - 12.0))
	else:
		_ordenar_ventanas(false)


func _ordenar_ventanas(restaurar_visibles: bool) -> void:
	if not is_instance_valid(_capa_trabajo):
		return
	var area: Vector2 = _capa_trabajo.size
	if area.x < 600.0 or area.y < 360.0:
		return

	_layout_personalizado = false
	var sx: float = area.x / 1096.0
	var sy: float = area.y / 610.0

	var rects: Dictionary = {
		"simulador": Rect2(roundf(10.0 * sx), roundf(10.0 * sy), roundf(520.0 * sx), roundf(290.0 * sy)),
		"consola": Rect2(roundf(10.0 * sx), roundf(310.0 * sy), roundf(520.0 * sx), roundf(290.0 * sy)),
		"explorador": Rect2(roundf(540.0 * sx), roundf(10.0 * sy), roundf(546.0 * sx), roundf(326.0 * sy)),
		"auditoria": Rect2(roundf(540.0 * sx), roundf(346.0 * sy), roundf(546.0 * sx), roundf(254.0 * sy)),
	}

	for id_v: Variant in rects.keys():
		var id: String = str(id_v)
		if not _ventanas.has(id):
			continue
		var r: Rect2 = rects[id]
		var info: Dictionary = _ventanas[id]
		var root_v: Control = info["root"]
		info["maximizada"] = false
		info["rect_normal"] = r
		info["altura_abierta"] = r.size.y
		root_v.position = r.position
		if restaurar_visibles:
			root_v.visible = true
			_establecer_expandida(id, true)
		else:
			var min_t: Vector2 = info["tam_min"]
			root_v.custom_minimum_size = min_t if bool(info["expandida"]) else Vector2(min_t.x, 30.0)
			root_v.size = Vector2(r.size.x, r.size.y if bool(info["expandida"]) else 30.0)
			_refrescar_cabecera(id)
	_actualizar_indicadores_riel()


func _construir_ventana_simulador() -> void:
	var cont: VBoxContainer = _crear_ventana_scada(
		"simulador",
		"Simulador de Subestaciones — Red Nacional",
		Rect2(10, 10, 520, 290),
		Vector2(380, 230)
	)

	_diagrama_red = DiagramaRedElectrica.new()
	_diagrama_red.custom_minimum_size = Vector2(0, 74)
	_diagrama_red.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cont.add_child(_diagrama_red)

	_lbl_resumen_sim = Label.new()
	_lbl_resumen_sim.text = "Demanda: 0 MW | Gen: 0 MW | Frec: 60.00 Hz"
	_lbl_resumen_sim.add_theme_font_size_override("font_size", 11)
	_lbl_resumen_sim.add_theme_color_override("font_color", COLOR_CIAN)
	cont.add_child(_lbl_resumen_sim)

	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 5)
	cont.add_child(grid)

	for id_nodo: String in IncidenteElectricaFSScript.ORDEN_NODOS:
		var card: PanelContainer = PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _crear_sb(COLOR_PANEL_INTERNO, COLOR_ACERO, 1, 3, 6, 4))
		grid.add_child(card)

		var h: HBoxContainer = HBoxContainer.new()
		h.add_theme_constant_override("separation", 6)
		card.add_child(h)

		var v_txt: VBoxContainer = VBoxContainer.new()
		v_txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v_txt.add_theme_constant_override("separation", 1)
		h.add_child(v_txt)

		var lbl_nom: Label = Label.new()
		lbl_nom.text = id_nodo.to_upper()
		lbl_nom.add_theme_font_size_override("font_size", 11)
		lbl_nom.add_theme_color_override("font_color", COLOR_TEXTO)
		v_txt.add_child(lbl_nom)

		var lbl_met: Label = Label.new()
		lbl_met.text = "0/0 MW · ACTIVA"
		lbl_met.add_theme_font_size_override("font_size", 11)
		lbl_met.add_theme_color_override("font_color", COLOR_VERDE)
		v_txt.add_child(lbl_met)

		var btn_tog: Button = Button.new()
		btn_tog.text = "AISLAR"
		btn_tog.custom_minimum_size = Vector2(76, 24)
		_estilizar_boton(btn_tog, COLOR_ACERO, 11, 6, 2)
		btn_tog.pressed.connect(_on_toggle_subestacion.bind(id_nodo))
		h.add_child(btn_tog)

		_tarjetas_nodos[id_nodo] = {
			"card": card,
			"lbl_nom": lbl_nom,
			"lbl_met": lbl_met,
			"btn": btn_tog,
		}

	var barra_desvio: PanelContainer = PanelContainer.new()
	barra_desvio.add_theme_stylebox_override("panel", _crear_sb(Color(0.18, 0.08, 0.09, 0.92), COLOR_ROJO, 1, 3, 8, 4))
	cont.add_child(barra_desvio)

	var h_d: HBoxContainer = HBoxContainer.new()
	h_d.add_theme_constant_override("separation", 8)
	barra_desvio.add_child(h_d)

	_lbl_desvio_sim = Label.new()
	_lbl_desvio_sim.text = "RAMAL DESVÍO-AUX (Occidente +240 MW): CONECTADO"
	_lbl_desvio_sim.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_desvio_sim.add_theme_font_size_override("font_size", 11)
	_lbl_desvio_sim.add_theme_color_override("font_color", Color(1.0, 0.68, 0.68, 1.0))
	h_d.add_child(_lbl_desvio_sim)

	_btn_aislar_desvio = Button.new()
	_btn_aislar_desvio.text = "Aislar desvío"
	_estilizar_boton(_btn_aislar_desvio, COLOR_ROJO, 11, 8, 2)
	_btn_aislar_desvio.pressed.connect(_on_aislar_desvio_pressed)
	h_d.add_child(_btn_aislar_desvio)


func _construir_ventana_consola() -> void:
	var cont: VBoxContainer = _crear_ventana_scada(
		"consola",
		"Consola SCADA — despachador@sin-01",
		Rect2(10, 310, 520, 290),
		Vector2(360, 200)
	)

	var panel_term: PanelContainer = PanelContainer.new()
	panel_term.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_term.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var sb_term: StyleBoxFlat = StyleBoxFlat.new()
	sb_term.bg_color = Color(0.086, 0.098, 0.125, 1.0)
	sb_term.border_color = Color(0.239, 0.682, 0.914, 0.18)
	sb_term.set_border_width_all(1)
	sb_term.set_corner_radius_all(6)
	sb_term.content_margin_left = 12.0
	sb_term.content_margin_right = 12.0
	sb_term.content_margin_top = 10.0
	sb_term.content_margin_bottom = 10.0
	panel_term.add_theme_stylebox_override("panel", sb_term)
	cont.add_child(panel_term)

	var vbox_term: VBoxContainer = VBoxContainer.new()
	vbox_term.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox_term.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox_term.add_theme_constant_override("separation", 4)
	panel_term.add_child(vbox_term)

	_salida_consola = RichTextLabel.new()
	_salida_consola.bbcode_enabled = true
	_salida_consola.scroll_following = true
	_salida_consola.selection_enabled = true
	_salida_consola.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_salida_consola.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_salida_consola.add_theme_font_override("normal_font", FUENTE_MONO)
	_salida_consola.add_theme_font_override("bold_font", FUENTE_MONO)
	_salida_consola.add_theme_font_size_override("normal_font_size", 12)
	_salida_consola.add_theme_font_size_override("bold_font_size", 12)
	_salida_consola.add_theme_color_override("default_color", Color(0.918, 0.941, 0.961, 1.0))
	_salida_consola.add_theme_constant_override("line_separation", 2)
	_salida_consola.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed:
			_enfocar_entrada_consola()
	)
	vbox_term.add_child(_salida_consola)

	var prompt_box: VBoxContainer = VBoxContainer.new()
	prompt_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prompt_box.add_theme_constant_override("separation", 0)
	vbox_term.add_child(prompt_box)

	_lbl_prompt_top = RichTextLabel.new()
	_lbl_prompt_top.bbcode_enabled = true
	_lbl_prompt_top.fit_content = true
	_lbl_prompt_top.scroll_active = false
	_lbl_prompt_top.autowrap_mode = TextServer.AUTOWRAP_OFF
	_lbl_prompt_top.selection_enabled = false
	_lbl_prompt_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lbl_prompt_top.add_theme_font_override("normal_font", FUENTE_MONO)
	_lbl_prompt_top.add_theme_font_size_override("normal_font_size", 12)
	prompt_box.add_child(_lbl_prompt_top)

	var fila_in: HBoxContainer = HBoxContainer.new()
	fila_in.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila_in.add_theme_constant_override("separation", 0)
	prompt_box.add_child(fila_in)

	_lbl_prompt = RichTextLabel.new()
	_lbl_prompt.bbcode_enabled = true
	_lbl_prompt.fit_content = true
	_lbl_prompt.scroll_active = false
	_lbl_prompt.autowrap_mode = TextServer.AUTOWRAP_OFF
	_lbl_prompt.selection_enabled = false
	_lbl_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lbl_prompt.add_theme_font_override("normal_font", FUENTE_MONO)
	_lbl_prompt.add_theme_font_size_override("normal_font_size", 12)
	_lbl_prompt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fila_in.add_child(_lbl_prompt)

	var input_stack: Control = Control.new()
	input_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	input_stack.custom_minimum_size = Vector2(0, 20)
	input_stack.clip_contents = true
	fila_in.add_child(input_stack)

	_overlay_fish = RichTextLabel.new()
	_overlay_fish.bbcode_enabled = true
	_overlay_fish.scroll_active = false
	_overlay_fish.fit_content = false
	_overlay_fish.autowrap_mode = TextServer.AUTOWRAP_OFF
	_overlay_fish.selection_enabled = false
	_overlay_fish.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_fish.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay_fish.offset_top = 1.0
	_overlay_fish.add_theme_font_override("normal_font", FUENTE_MONO)
	_overlay_fish.add_theme_font_size_override("normal_font_size", 12)
	_overlay_fish.add_theme_color_override("default_color", Color(0.937, 0.941, 0.945, 1.0))
	input_stack.add_child(_overlay_fish)

	var sb_vacio: StyleBoxEmpty = StyleBoxEmpty.new()
	_entrada_consola = LineEdit.new()
	_entrada_consola.set_anchors_preset(Control.PRESET_FULL_RECT)
	_entrada_consola.flat = true
	_entrada_consola.caret_blink = true
	_entrada_consola.placeholder_text = ""
	_entrada_consola.add_theme_stylebox_override("normal", sb_vacio)
	_entrada_consola.add_theme_stylebox_override("focus", sb_vacio)
	_entrada_consola.add_theme_stylebox_override("read_only", sb_vacio)
	_entrada_consola.add_theme_font_override("font", FUENTE_MONO)
	_entrada_consola.add_theme_font_size_override("font_size", 12)
	_entrada_consola.add_theme_color_override("font_color", Color(0.0, 0.0, 0.0, 0.0))
	_entrada_consola.add_theme_color_override("font_selected_color", Color(0.0, 0.0, 0.0, 0.0))
	_entrada_consola.add_theme_color_override("caret_color", Color(0.239, 0.682, 0.914, 1.0))
	_entrada_consola.add_theme_color_override("selection_color", Color(0.239, 0.682, 0.914, 0.30))
	_entrada_consola.text_submitted.connect(_on_consola_text_submitted)
	_entrada_consola.text_changed.connect(_on_consola_text_changed)
	_entrada_consola.gui_input.connect(_on_consola_gui_input)
	input_stack.add_child(_entrada_consola)


func _construir_ventana_explorador() -> void:
	var cont: VBoxContainer = _crear_ventana_scada(
		"explorador",
		"Explorador y Visor de Logs — ~/despacho/",
		Rect2(540, 10, 546, 326),
		Vector2(360, 220)
	)

	var nav: HBoxContainer = HBoxContainer.new()
	nav.add_theme_constant_override("separation", 4)
	cont.add_child(nav)

	var accesos: Array[Dictionary] = [
		{"txt": "~", "ruta": IncidenteElectricaFSScript.RUTA_HOME},
		{"txt": "despacho", "ruta": IncidenteElectricaFSScript.RUTA_DESPACHO},
		{"txt": "subestaciones", "ruta": IncidenteElectricaFSScript.RUTA_SUBESTACIONES},
		{"txt": "telemetria", "ruta": IncidenteElectricaFSScript.RUTA_TELEMETRIA},
		{"txt": "respaldos", "ruta": IncidenteElectricaFSScript.RUTA_RESPALDOS},
		{"txt": "papelera", "ruta": IncidenteElectricaFSScript.RUTA_PAPELERA},
	]
	for acc: Dictionary in accesos:
		var b: Button = Button.new()
		b.text = str(acc["txt"])
		_estilizar_boton(b, COLOR_ACERO, 11, 6, 2)
		var ruta_acc: String = str(acc["ruta"])
		b.pressed.connect(func() -> void: _abrir_carpeta_en_explorador(ruta_acc))
		nav.add_child(b)

	_btn_ocultos = Button.new()
	_btn_ocultos.text = "Ocultos"
	_estilizar_boton(_btn_ocultos, COLOR_ACERO, 11, 6, 2)
	_btn_ocultos.pressed.connect(_on_toggle_ocultos)
	nav.add_child(_btn_ocultos)

	_lbl_ruta_exp = Label.new()
	_lbl_ruta_exp.text = "Ruta: ~/despacho/"
	_lbl_ruta_exp.add_theme_font_size_override("font_size", 11)
	_lbl_ruta_exp.add_theme_color_override("font_color", COLOR_CIAN)
	cont.add_child(_lbl_ruta_exp)

	var split: HBoxContainer = HBoxContainer.new()
	split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 6)
	cont.add_child(split)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(215, 0)
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	split.add_child(scroll)

	_lista_explorador = VBoxContainer.new()
	_lista_explorador.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista_explorador.add_theme_constant_override("separation", 3)
	scroll.add_child(_lista_explorador)

	var panel_visor: VBoxContainer = VBoxContainer.new()
	panel_visor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_visor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel_visor.add_theme_constant_override("separation", 3)
	split.add_child(panel_visor)

	_lbl_archivo_visor = Label.new()
	_lbl_archivo_visor.text = "~/telemetria/alerta_desvio.log"
	_lbl_archivo_visor.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_lbl_archivo_visor.add_theme_font_size_override("font_size", 11)
	_lbl_archivo_visor.add_theme_color_override("font_color", COLOR_AMBAR)
	panel_visor.add_child(_lbl_archivo_visor)

	_texto_visor = RichTextLabel.new()
	_texto_visor.bbcode_enabled = false
	_texto_visor.selection_enabled = true
	_texto_visor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_texto_visor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_texto_visor.add_theme_stylebox_override("normal", _crear_sb(COLOR_PANEL_INTERNO, COLOR_ACERO, 1, 4, 7, 5))
	_texto_visor.add_theme_font_size_override("normal_font_size", 11)
	_texto_visor.add_theme_color_override("default_color", COLOR_TEXTO)
	_texto_visor.add_theme_constant_override("line_separation", 2)
	panel_visor.add_child(_texto_visor)


func _construir_ventana_auditoria() -> void:
	var cont: VBoxContainer = _crear_ventana_scada(
		"auditoria",
		"Auditoría de Despacho // Cierre de Incidente",
		Rect2(540, 346, 546, 254),
		Vector2(340, 210)
	)

	var par_desvio: Array = _crear_fila_auditoria(cont)
	_ico_check_desvio = par_desvio[0] as TextureRect
	_lbl_check_desvio = par_desvio[1] as Label

	var par_perfil: Array = _crear_fila_auditoria(cont)
	_ico_check_perfil = par_perfil[0] as TextureRect
	_lbl_check_perfil = par_perfil[1] as Label

	var par_estab: Array = _crear_fila_auditoria(cont)
	_ico_check_estab = par_estab[0] as TextureRect
	_lbl_check_estab = par_estab[1] as Label

	_btn_verificar = Button.new()
	_btn_verificar.text = "Verificar despacho"
	_btn_verificar.custom_minimum_size = Vector2(0, 30)
	_estilizar_boton(_btn_verificar, COLOR_AMBAR, 11, 10, 4)
	_btn_verificar.pressed.connect(func() -> void: _mostrar_ventana("consola", true); _ejecutar_linea_consola("verificar_despacho"); _enfocar_entrada_consola())
	cont.add_child(_btn_verificar)

	var pie_h: HBoxContainer = HBoxContainer.new()
	pie_h.add_theme_constant_override("separation", 8)
	cont.add_child(pie_h)

	_lbl_feedback_aud = Label.new()
	_lbl_feedback_aud.text = "Auditoría de despacho nacional · Verificación directa"
	_lbl_feedback_aud.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_feedback_aud.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_lbl_feedback_aud.add_theme_font_size_override("font_size", 11)
	_lbl_feedback_aud.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
	pie_h.add_child(_lbl_feedback_aud)


func _crear_fila_auditoria(contenedor: VBoxContainer) -> Array:
	var card: PanelContainer = PanelContainer.new()
	card.add_theme_stylebox_override("panel", _crear_sb(COLOR_PANEL_INTERNO, COLOR_ACERO, 1, 4, 8, 5))
	contenedor.add_child(card)

	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	card.add_child(h)

	var ico: TextureRect = _crear_icono_estado("res://assets/icons/ui/status_pending.svg", Vector2(16, 16))
	h.add_child(ico)

	var lbl: Label = Label.new()
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", COLOR_TEXTO)
	h.add_child(lbl)

	return [ico, lbl]


func _construir_overlay_intro() -> void:
	_panel_intro = Control.new()
	_panel_intro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panel_intro)

	var velo: ColorRect = ColorRect.new()
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.color = Color(0.03, 0.04, 0.05, 0.86)
	_panel_intro.add_child(velo)

	var centro: CenterContainer = CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel_intro.add_child(centro)

	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(590, 0)
	card.add_theme_stylebox_override("panel", _crear_sb(COLOR_PANEL, COLOR_AMBAR, 2, 6, 22, 18, true))
	centro.add_child(card)

	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 11)
	card.add_child(v)

	var tag: Label = Label.new()
	tag.text = "SCADA-RED 9.1 :: CENTRO DE DESPACHO NACIONAL (SIN-01)"
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_font_size_override("font_size", 11)
	tag.add_theme_color_override("font_color", COLOR_AMBAR)
	v.add_child(tag)

	var tit: Label = Label.new()
	tit.text = "INCIDENTE 3: DESVÍO DE CARGA Y DESPACHO ELÉCTRICO"
	tit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tit.add_theme_font_size_override("font_size", 17)
	tit.add_theme_color_override("font_color", COLOR_TEXTO)
	v.add_child(tit)

	v.add_child(HSeparator.new())

	var desc: Label = Label.new()
	desc.text = "En hora pico (19:30), una regla no autorizada desvía +240 MW hacia Subestación Occidente, el perfil de balanceo fue alterado y Subestación Sur disparó por baja frecuencia.\n\n• Capa de archivos: audita ~/despacho/, ~/subestaciones/, ~/telemetria/, ~/respaldos/ y ~/papelera/, elimina o aísla regla_desvio_nocturno.cfg y restaura el perfil íntegro de hora pico (verifica con sha256sum).\n• Capa de simulador: aísla el ramal DESVÍO-AUX, reconecta Subestación Sur y estabiliza MW y frecuencia (59.85–60.15 Hz)."
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", 12)
	desc.add_theme_color_override("font_color", COLOR_TEXTO)
	v.add_child(desc)

	var fila_b: HBoxContainer = HBoxContainer.new()
	fila_b.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_b.add_theme_constant_override("separation", 14)
	v.add_child(fila_b)

	var btn_ini: Button = Button.new()
	btn_ini.custom_minimum_size = Vector2(210, 36)
	btn_ini.text = "TOMAR CONTROL DEL DESPACHO"
	_estilizar_boton(btn_ini, COLOR_AMBAR, 11, 12, 6)
	btn_ini.pressed.connect(func() -> void: _panel_intro.visible = false; _reproducir_sfx("correo"); _enfocar_entrada_consola())
	fila_b.add_child(btn_ini)
	btn_ini.focus_mode = Control.FOCUS_ALL
	btn_ini.call_deferred("grab_focus")

	var btn_vol: Button = Button.new()
	btn_vol.custom_minimum_size = Vector2(170, 36)
	btn_vol.text = "VOLVER A INCIDENTES"
	_estilizar_boton(btn_vol, COLOR_ACERO, 11, 12, 6)
	btn_vol.pressed.connect(_on_volver_incidentes_pressed)
	fila_b.add_child(btn_vol)


func _construir_overlay_exito() -> void:
	_panel_exito = Control.new()
	_panel_exito.visible = false
	_panel_exito.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panel_exito)

	var velo: ColorRect = ColorRect.new()
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.color = Color(0.03, 0.05, 0.05, 0.86)
	_panel_exito.add_child(velo)

	var centro: CenterContainer = CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel_exito.add_child(centro)

	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(520, 0)
	card.add_theme_stylebox_override("panel", _crear_sb(COLOR_PANEL, COLOR_VERDE, 2, 6, 22, 18, true))
	centro.add_child(card)

	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 11)
	card.add_child(v)

	var tag: Label = Label.new()
	tag.text = "DESPACHO CONTENIDO // SCADA-RED 9.1"
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_font_size_override("font_size", 11)
	tag.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
	v.add_child(tag)

	var tit: Label = Label.new()
	tit.text = "RED ELÉCTRICA NACIONAL ESTABILIZADA"
	tit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tit.add_theme_font_size_override("font_size", 17)
	tit.add_theme_color_override("font_color", COLOR_VERDE)
	v.add_child(tit)

	v.add_child(HSeparator.new())

	var desc: Label = Label.new()
	desc.text = "Desvío DESVÍO-AUX neutralizado, perfil de balanceo hora pico restaurado (SHA-256 verificado) y las 4 subestaciones operando en frecuencia nominal sin sobrecargas.\n\n[Nota de inteligencia] La regla nocturna inyectada reutiliza la misma lógica de persistencia programada hallada en Corporación Elysium / Proyecto Quimera."
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", 12)
	desc.add_theme_color_override("font_color", COLOR_TEXTO)
	v.add_child(desc)

	var fila_b: HBoxContainer = HBoxContainer.new()
	fila_b.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_b.add_theme_constant_override("separation", 14)
	v.add_child(fila_b)

	var btn_seg: Button = Button.new()
	btn_seg.custom_minimum_size = Vector2(180, 36)
	btn_seg.text = "SEGUIR EN SCADA"
	_estilizar_boton(btn_seg, COLOR_CIAN, 11, 12, 6)
	btn_seg.pressed.connect(func() -> void: _panel_exito.visible = false; _reproducir_sfx("tecleo"); _enfocar_entrada_consola())
	fila_b.add_child(btn_seg)

	var btn_vol: Button = Button.new()
	btn_vol.custom_minimum_size = Vector2(168, 36)
	btn_vol.text = "VOLVER A INCIDENTES"
	_estilizar_boton(btn_vol, COLOR_ACERO, 11, 12, 6)
	btn_vol.pressed.connect(_on_volver_incidentes_pressed)
	fila_b.add_child(btn_vol)

	var btn_sig: Button = Button.new()
	btn_sig.custom_minimum_size = Vector2(174, 36)
	btn_sig.text = "SIGUIENTE INCIDENTE"
	_estilizar_boton(btn_sig, COLOR_VERDE, 11, 12, 6)
	btn_sig.pressed.connect(func() -> void:
		if _transicion_en_curso:
			return
		_transicion_en_curso = true
		_reproducir_sfx("tecleo")
		get_tree().change_scene_to_file("res://scenes/incidente_aeroespacial.tscn")
	)
	fila_b.add_child(btn_sig)


func _unhandled_input(event: InputEvent) -> void:
	if _transicion_en_curso:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if is_instance_valid(_panel_exito) and _panel_exito.visible:
			_panel_exito.visible = false
			_enfocar_entrada_consola()
		else:
			_on_volver_incidentes_pressed()


func _imprimir_bienvenida_consola() -> void:
	if not is_instance_valid(_salida_consola):
		return
	_salida_consola.clear()
	_salida_consola.append_text("[color=#f5a623]SCADA-RED 9.1 — Centro de Despacho Nacional (SIN-01)[/color]\n")
	_salida_consola.append_text("[color=#94a3b8]Usa [b]help[/b], [b]estado[/b], [b]sha256sum[/b], [b]diff[/b], [b]aislar[/b] y [b]verificar_despacho[/b].[/color]\n\n")


func _on_toggle_subestacion(id_nodo: String) -> void:
	var est: Dictionary = _fs.obtener_estado_despacho()
	var activar: bool = true
	var raw_subs: Variant = est.get("subestaciones", [])
	if raw_subs is Array:
		for item: Variant in raw_subs:
			var d: Dictionary = item as Dictionary
			if str(d.get("id", "")) == id_nodo:
				activar = not bool(d.get("activa", false))
				break
	var res: Dictionary = _fs.cambiar_estado_subestacion(id_nodo, activar)
	_reproducir_sfx(str(res.get("audio", "tecleo")))
	if is_instance_valid(_salida_consola):
		_salida_consola.append_text("[color=#38bdf8][SCADA][/color] %s\n" % str(res.get("mensaje", "")))
	_actualizar_todo_estado()


func _on_aislar_desvio_pressed() -> void:
	var res: Dictionary = _fs.aislar_desvio_fisico()
	_reproducir_sfx(str(res.get("audio", "tecleo")))
	var col: String = "#34d399" if bool(res.get("ok", false)) else "#f5a623"
	if is_instance_valid(_salida_consola):
		_salida_consola.append_text("[color=%s][DESVÍO][/color] %s\n" % [col, str(res.get("mensaje", ""))])
	_actualizar_todo_estado()


func _on_toggle_ocultos() -> void:
	_mostrar_ocultos = not _mostrar_ocultos
	_btn_ocultos.text = "Ocultos*" if _mostrar_ocultos else "Ocultos"
	_actualizar_explorador()
	_reproducir_sfx("tecleo")


func _abrir_carpeta_en_explorador(ruta: String) -> void:
	_reproducir_sfx("tecleo")
	_ruta_explorador = ruta
	_actualizar_explorador()
	_mostrar_ventana("explorador", true)


func _abrir_archivo_en_visor(ruta_raw: String) -> void:
	var lectura: Dictionary = _fs.leer_archivo(ruta_raw)
	if not bool(lectura.get("ok", false)):
		return
	var nueva_ruta: String = str(lectura["ruta"])
	var nuevo_txt: String = str(lectura["contenido"])
	if is_instance_valid(_lbl_archivo_visor):
		_lbl_archivo_visor.text = _fs.obtener_ruta_corta(nueva_ruta)
	if is_instance_valid(_texto_visor):
		if _ruta_archivo_visor == nueva_ruta and _texto_visor.text == nuevo_txt:
			return
		var vbar: VScrollBar = _texto_visor.get_v_scroll_bar()
		var scroll_prev: float = vbar.value if vbar != null else 0.0
		var misma_ruta: bool = _ruta_archivo_visor == nueva_ruta
		_texto_visor.text = nuevo_txt
		if misma_ruta and vbar != null:
			vbar.set_deferred("value", scroll_prev)
	_ruta_archivo_visor = nueva_ruta


func _actualizar_explorador() -> void:
	if not is_instance_valid(_lista_explorador):
		return
	var ruta_corta: String = _fs.obtener_ruta_corta(_ruta_explorador)
	if is_instance_valid(_lbl_ruta_exp):
		_lbl_ruta_exp.text = "Ruta: %s/" % ruta_corta
	if _ventanas.has("explorador"):
		_ventanas["explorador"]["titulo"] = "Explorador y Visor de Logs — %s/" % ruta_corta
		_refrescar_cabecera("explorador")

	for hijo: Node in _lista_explorador.get_children():
		hijo.queue_free()

	var listado: Dictionary = _fs.listar_directorio(_ruta_explorador, _mostrar_ocultos)
	if not bool(listado.get("ok", false)):
		_ruta_explorador = IncidenteElectricaFSScript.RUTA_HOME
		listado = _fs.listar_directorio(_ruta_explorador, _mostrar_ocultos)

	var est: Dictionary = _fs.obtener_estado_despacho()
	var dirs: Array[String] = listado["directorios"]
	var files: Array[String] = listado["archivos"]

	for d: String in dirs:
		var ruta_d: String = _ruta_explorador + "/" + d
		_agregar_fila_explorador("[DIR] " + d + "/", "", COLOR_CIAN, func() -> void: _abrir_carpeta_en_explorador(ruta_d))

	for f: String in files:
		var ruta_f: String = _ruta_explorador + "/" + f
		var badge: String = ""
		var col_b: Color = COLOR_TEXTO_SUAVE
		if f == IncidenteElectricaFSScript.NOMBRE_REGLA_DESVIO:
			badge = "DESVÍO!"
			col_b = COLOR_ROJO
		elif ruta_f == IncidenteElectricaFSScript.RUTA_PERFIL_ACTIVO:
			if bool(est["perfil_pico_integro"]):
				badge = "PICO OK"
				col_b = COLOR_VERDE
			elif bool(est["perfil_temporada_baja_activo"]):
				badge = "DÉFICIT!"
				col_b = COLOR_AMBAR
			else:
				badge = "CFG"
				col_b = COLOR_TEXTO_SUAVE
		elif f == IncidenteElectricaFSScript.NOMBRE_PERFIL_BAJA:
			badge = "TEMP. BAJA"
			col_b = COLOR_AMBAR
		elif f == IncidenteElectricaFSScript.NOMBRE_PERFIL_PICO_BAK:
			badge = "PICO BAK"
			col_b = COLOR_VERDE
		elif f.ends_with(".log"):
			badge = "LOG VIVO"
			col_b = COLOR_CIAN
		_agregar_fila_explorador(f, badge, col_b, func() -> void: _reproducir_sfx("tecleo"); _abrir_archivo_en_visor(ruta_f))

	if dirs.is_empty() and files.is_empty():
		var vac: Label = Label.new()
		vac.text = "(carpeta vacía)"
		vac.add_theme_font_size_override("font_size", 11)
		vac.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
		_lista_explorador.add_child(vac)


func _agregar_fila_explorador(nombre: String, badge: String, col_badge: Color, accion: Callable) -> void:
	var btn: Button = Button.new()
	btn.custom_minimum_size = Vector2(0, 24)
	_estilizar_boton(btn, Color(0.22, 0.27, 0.33, 0.5), 11, 6, 2)
	btn.pressed.connect(accion)

	var h: HBoxContainer = HBoxContainer.new()
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.add_theme_constant_override("separation", 4)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(h)

	var lbl_n: Label = Label.new()
	lbl_n.text = nombre
	lbl_n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_n.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	lbl_n.add_theme_font_size_override("font_size", 11)
	lbl_n.add_theme_color_override("font_color", COLOR_CIAN if nombre.begins_with("[DIR]") else COLOR_TEXTO)
	lbl_n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(lbl_n)

	if not badge.is_empty():
		var lbl_b: Label = Label.new()
		lbl_b.text = badge
		lbl_b.add_theme_font_size_override("font_size", 11)
		lbl_b.add_theme_color_override("font_color", col_badge)
		lbl_b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(lbl_b)

	_lista_explorador.add_child(btn)


func _actualizar_todo_estado() -> void:
	var est: Dictionary = _fs.obtener_estado_despacho()
	var dem: int = int(est["demanda_total_mw"])
	var gen: int = int(est["generacion_total_mw"])
	var frec: float = float(est["frecuencia_hz"])
	var desvio_on: bool = bool(est["desvio_fisico_activo"])

	if is_instance_valid(_lbl_telemetria_sup):
		_lbl_telemetria_sup.text = "CARGA: %d / %d MW · FREC: %.2f Hz · DESVÍO: %s" % [
			dem,
			gen,
			frec,
			"ACTIVO" if desvio_on else "AISLADO",
		]
	if is_instance_valid(_lbl_resumen_sim):
		_lbl_resumen_sim.text = "Demanda: %d MW | Generación: %d MW | Frecuencia: %.2f Hz (meta 59.85–60.15)" % [dem, gen, frec]
		_lbl_resumen_sim.add_theme_color_override("font_color", COLOR_VERDE if bool(est["frecuencia_estable"]) else COLOR_AMBAR)

	if is_instance_valid(_diagrama_red):
		_diagrama_red.actualizar_estado(est)

	var raw_subs: Variant = est.get("subestaciones", [])
	if raw_subs is Array:
		for item: Variant in raw_subs:
			var n: Dictionary = item as Dictionary
			var id_n: String = str(n.get("id", ""))
			if not _tarjetas_nodos.has(id_n):
				continue
			var ui: Dictionary = _tarjetas_nodos[id_n]
			var activa: bool = bool(n.get("activa", false))
			var sobrecarga: bool = bool(n.get("sobrecarga", false))
			var carga: int = int(n.get("carga_real_mw", 0))
			var cap: int = int(n.get("capacidad_mw", 0))
			var card: PanelContainer = ui["card"]
			var lbl_m: Label = ui["lbl_met"]
			var btn_t: Button = ui["btn"]
			if activa and sobrecarga:
				card.add_theme_stylebox_override("panel", _crear_sb(Color(0.20, 0.08, 0.09, 0.96), COLOR_ROJO, 1, 3, 6, 4))
				lbl_m.text = "%d/%d MW · SOBRECARGA" % [carga, cap]
				lbl_m.add_theme_color_override("font_color", COLOR_ROJO)
				btn_t.text = "AISLAR"
			elif activa:
				card.add_theme_stylebox_override("panel", _crear_sb(COLOR_PANEL_INTERNO, COLOR_VERDE, 1, 3, 6, 4))
				lbl_m.text = "%d/%d MW · ACTIVA" % [carga, cap]
				lbl_m.add_theme_color_override("font_color", COLOR_VERDE)
				btn_t.text = "AISLAR"
			else:
				card.add_theme_stylebox_override("panel", _crear_sb(COLOR_PANEL_INTERNO, COLOR_ACERO, 1, 3, 6, 4))
				lbl_m.text = "0/%d MW · AISLADA" % cap
				lbl_m.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
				btn_t.text = "RECONECTAR"

	if is_instance_valid(_lbl_desvio_sim) and is_instance_valid(_btn_aislar_desvio):
		if desvio_on:
			_lbl_desvio_sim.text = "RAMAL DESVÍO-AUX (Occidente +240 MW): CONECTADO"
			_lbl_desvio_sim.add_theme_color_override("font_color", Color(1.0, 0.68, 0.68, 1.0))
			_btn_aislar_desvio.disabled = false
			_btn_aislar_desvio.text = "Aislar desvío"
		else:
			_lbl_desvio_sim.text = "RAMAL DESVÍO-AUX: AISLADO PERMANENTEMENTE"
			_lbl_desvio_sim.add_theme_color_override("font_color", COLOR_VERDE)
			_btn_aislar_desvio.disabled = true
			_btn_aislar_desvio.text = "Desvío aislado"

	# Actualizar checks de Auditoria
	var ok_desvio: bool = bool(est["desvio_neutralizado"])
	var ok_perfil: bool = bool(est["perfil_pico_integro"])
	var es_baja: bool = bool(est["perfil_temporada_baja_activo"])
	var ok_estab: bool = bool(est["carga_y_frecuencia_estables"])

	_pintar_check(
		_ico_check_desvio,
		_lbl_check_desvio,
		ok_desvio,
		false,
		"1. Desvío neutralizado (regla eliminada y DESVÍO-AUX aislado).",
		"1. Eliminar/aislar regla_desvio_nocturno.cfg y aislar DESVÍO-AUX."
	)
	if es_baja:
		_pintar_check(
			_ico_check_perfil,
			_lbl_check_perfil,
			false,
			true,
			"",
			"2. Perfil temporada baja activo en hora pico: déficit registrado en alerta_desvio.log."
		)
	else:
		_pintar_check(
			_ico_check_perfil,
			_lbl_check_perfil,
			ok_perfil,
			false,
			"2. Perfil de balanceo hora pico íntegro (SHA-256 oficial).",
			"2. Restaurar perfil_balanceo_pico.cfg.bak en ~/despacho/perfil_balanceo.cfg."
		)
	_pintar_check(
		_ico_check_estab,
		_lbl_check_estab,
		ok_estab,
		false,
		"3. 4 subestaciones activas, sin sobrecargas y %.2f Hz estables." % frec,
		"3. Estabilizar red: 4 nodos activos, sin sobrecarga y 59.85–60.15 Hz (actual %.2f Hz)." % frec
	)

	if not _ruta_archivo_visor.is_empty():
		_abrir_archivo_en_visor(_ruta_archivo_visor)
	_actualizar_explorador()


func _pintar_check(ico: TextureRect, lbl: Label, ok: bool, alerta: bool, txt_ok: String, txt_pend: String) -> void:
	if not is_instance_valid(ico) or not is_instance_valid(lbl):
		return
	if ok:
		ico.texture = _cargar_icono("res://assets/icons/ui/status_ok.svg")
		lbl.text = txt_ok
		lbl.add_theme_color_override("font_color", COLOR_VERDE)
	elif alerta:
		ico.texture = _cargar_icono("res://assets/icons/ui/status_alert.svg")
		lbl.text = txt_pend
		lbl.add_theme_color_override("font_color", COLOR_AMBAR)
	else:
		ico.texture = _cargar_icono("res://assets/icons/ui/status_pending.svg")
		lbl.text = txt_pend
		lbl.add_theme_color_override("font_color", COLOR_TEXTO)


func _formatear_prompt_fish_top_bbcode() -> String:
	var ruta_p: String = _fs.obtener_ruta_corta().replace("[", "[lb]")
	return "[color=#3daee9]╭─[/color] [color=#22d3a6]%s[/color][color=#64748b]@[/color][color=#8aa6b8]%s[/color] [color=#64748b]in[/color] [color=#f5b971]%s[/color]" % [
		"despachador",
		"sin-01",
		ruta_p,
	]


func _formatear_prompt_fish_bbcode() -> String:
	return "[color=#3daee9]╰─[/color] [color=#22d3a6]λ[/color] "


func _actualizar_prompt_consola() -> void:
	if is_instance_valid(_lbl_prompt_top):
		_lbl_prompt_top.text = _formatear_prompt_fish_top_bbcode()
	if is_instance_valid(_lbl_prompt):
		_lbl_prompt.text = _formatear_prompt_fish_bbcode()


func _on_consola_text_changed(_nuevo: String) -> void:
	_actualizar_overlay_fish()


func _actualizar_overlay_fish() -> void:
	if not is_instance_valid(_entrada_consola) or not is_instance_valid(_overlay_fish) or _fish == null:
		return
	var txt: String = _entrada_consola.text
	if txt.is_empty():
		_sugerencia_actual = ""
		_overlay_fish.text = ""
		return
	_sugerencia_actual = _fish.buscar_sugerencia(txt, _historial_comandos)
	_overlay_fish.text = _fish.formatear_bbcode_linea(txt, _sugerencia_actual)


func _on_consola_text_submitted(texto: String) -> void:
	var limpio: String = texto.strip_edges()
	if is_instance_valid(_entrada_consola):
		_entrada_consola.clear()
	_sugerencia_actual = ""
	if is_instance_valid(_overlay_fish):
		_overlay_fish.text = ""
	if limpio.is_empty():
		_enfocar_entrada_consola()
		return
	if _historial_comandos.is_empty() or _historial_comandos[_historial_comandos.size() - 1] != limpio:
		_historial_comandos.append(limpio)
	_indice_historial = _historial_comandos.size()
	_ejecutar_linea_consola(limpio)
	_enfocar_entrada_consola()


func _enfocar_entrada_consola() -> void:
	if not is_instance_valid(_entrada_consola) or not _entrada_consola.editable or not _entrada_consola.is_visible_in_tree():
		return
	if get_tree() != null and get_tree().paused:
		return
	if is_instance_valid(_panel_intro) and _panel_intro.visible:
		return
	if is_instance_valid(_panel_exito) and _panel_exito.visible:
		return
	if _ventanas.has("consola"):
		var info: Dictionary = _ventanas["consola"]
		var root_v: Control = info["root"]
		if not root_v.visible or not bool(info["expandida"]):
			return
	_entrada_consola.call_deferred("grab_focus")


func _on_consola_gui_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var k: InputEventKey = event as InputEventKey
	if not k.pressed:
		return
	if (k.keycode == KEY_RIGHT or k.keycode == KEY_END) and not _sugerencia_actual.is_empty() and _entrada_consola.caret_column == _entrada_consola.text.length():
		_entrada_consola.text += _sugerencia_actual
		_entrada_consola.caret_column = _entrada_consola.text.length()
		_actualizar_overlay_fish()
		get_viewport().set_input_as_handled()
		return
	if k.keycode == KEY_TAB:
		var comp: Dictionary = _fs.autocompletar(_entrada_consola.text, _entrada_consola.caret_column)
		if bool(comp.get("modificado", false)):
			_entrada_consola.text = str(comp["nuevo_texto"])
			_entrada_consola.caret_column = int(comp["nuevo_caret"])
			_actualizar_overlay_fish()
		elif bool(comp.get("mostrar_sugerencias", false)) and is_instance_valid(_salida_consola):
			var sugs: Array = comp.get("sugerencias", [])
			if not sugs.is_empty():
				_salida_consola.append_text("[color=#38bdf8]%s[/color]\n" % "  ".join(PackedStringArray(sugs)))
		get_viewport().set_input_as_handled()
		return
	if k.keycode != KEY_UP and k.keycode != KEY_DOWN:
		_fs.reiniciar_autocompletado()
		return
	if _historial_comandos.is_empty():
		return
	if k.keycode == KEY_UP:
		_indice_historial = maxi(_indice_historial - 1, 0)
		_entrada_consola.text = _historial_comandos[_indice_historial]
		_entrada_consola.caret_column = _entrada_consola.text.length()
		_actualizar_overlay_fish()
		get_viewport().set_input_as_handled()
	elif k.keycode == KEY_DOWN:
		_indice_historial = mini(_indice_historial + 1, _historial_comandos.size())
		_entrada_consola.text = "" if _indice_historial >= _historial_comandos.size() else _historial_comandos[_indice_historial]
		_entrada_consola.caret_column = _entrada_consola.text.length()
		_actualizar_overlay_fish()
		get_viewport().set_input_as_handled()


func _ejecutar_linea_consola(linea: String) -> void:
	if is_instance_valid(_salida_consola):
		var cmd_echo: String = _fish.formatear_bbcode_linea(linea, "") if (_fish != null and not linea.is_empty()) else linea.replace("[", "[lb]")
		_salida_consola.append_text("%s\n%s%s\n" % [
			_formatear_prompt_fish_top_bbcode(),
			_formatear_prompt_fish_bbcode(),
			cmd_echo,
		])

	var res: Dictionary = _fs.ejecutar_comando(linea)
	if bool(res.get("limpiar", false)) and is_instance_valid(_salida_consola):
		_salida_consola.clear()
	else:
		var salida: String = str(res.get("salida", ""))
		if not salida.is_empty() and is_instance_valid(_salida_consola):
			_salida_consola.append_text(salida + "\n")

	_actualizar_prompt_consola()

	var audio: String = str(res.get("audio", ""))
	if not audio.is_empty():
		_reproducir_sfx(audio)

	var abrir_ruta: String = str(res.get("abrir_archivo", ""))
	if not abrir_ruta.is_empty():
		_abrir_archivo_en_visor(abrir_ruta)
		_mostrar_ventana("explorador", true)

	if bool(res.get("fs_cambiado", false)):
		var low: String = linea.strip_edges().to_lower()
		if low == "cd" or low.begins_with("cd "):
			_ruta_explorador = _fs.ruta_actual
		_actualizar_todo_estado()

	if bool(res.get("incidente_resuelto", false)):
		_marcar_incidente_completado()


func _marcar_incidente_completado() -> void:
	_actualizar_todo_estado()
	if is_instance_valid(_panel_estado_sup):
		_panel_estado_sup.add_theme_stylebox_override("panel", _crear_sb(Color(0.08, 0.24, 0.16, 0.96), COLOR_VERDE, 1, 3, 8, 2))
	if is_instance_valid(_ico_estado_sup):
		_ico_estado_sup.texture = _cargar_icono("res://assets/icons/ui/status_ok.svg")
	if is_instance_valid(_lbl_estado_sup):
		_lbl_estado_sup.text = "RED ESTABILIZADA"
		_lbl_estado_sup.add_theme_color_override("font_color", COLOR_VERDE)
	if is_instance_valid(_btn_verificar):
		_btn_verificar.disabled = true
		_btn_verificar.text = "Despacho verificado"
	if is_instance_valid(_lbl_feedback_aud):
		_lbl_feedback_aud.text = "Cierre completado: 60.00 Hz nominal y sin desvíos."
		_lbl_feedback_aud.add_theme_color_override("font_color", COLOR_VERDE)

	var gestor: Node = get_node_or_null("/root/GestorProgreso")
	if gestor != null and gestor.has_method("completar_incidente"):
		gestor.completar_incidente("incidente_03")

	if is_instance_valid(_panel_exito):
		_panel_exito.visible = true
		_panel_exito.move_to_front()


func _on_volver_incidentes_pressed() -> void:
	if _transicion_en_curso:
		return
	_transicion_en_curso = true
	_reproducir_sfx("tecleo")
	get_tree().change_scene_to_file(ESCENA_SELECTOR_INCIDENTES)
