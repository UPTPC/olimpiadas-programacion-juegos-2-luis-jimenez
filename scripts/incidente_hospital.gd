# Proyecto Quimera - Sistema de Analisis Forense
# Copyright (C) 2026 Luis Jimenez
# Licencia: GNU GPL v3.0 (ver LICENSE)

extends Control

const ESCENA_SELECTOR_INCIDENTES: String = "res://scenes/selector_incidentes.tscn"
const IncidenteHospitalFSScript = preload("res://scripts/incidente_hospital_fs.gd")
const FishInputHelperScript: GDScript = preload("res://scripts/fish_input_helper.gd")
const FUENTE_MONO: FontFile = preload("res://assets/fonts/JetBrainsMono-VariableFont_wght.ttf")
const COLOR_TERM_KONSOLE_BG: Color = Color(0.086, 0.098, 0.125, 1.0)

const COLOR_TOP_BAR: Color = Color(0.055, 0.118, 0.145, 0.96)
const COLOR_TOP_BORDE: Color = Color(0.20, 0.42, 0.50, 0.34)
const COLOR_VENTANA_BG: Color = Color(0.075, 0.138, 0.168, 0.96)
const COLOR_VENTANA_BORDE: Color = Color(0.26, 0.48, 0.56, 0.36)
const COLOR_CABECERA_BG: Color = Color(0.118, 0.212, 0.252, 0.98)
const COLOR_CONSOLA_BG: Color = Color(0.042, 0.082, 0.104, 0.98)
const COLOR_DOCK_BG: Color = Color(0.068, 0.128, 0.158, 0.92)
const COLOR_BTN_BG: Color = Color(0.14, 0.26, 0.33, 0.96)
const COLOR_TEXTO: Color = Color(0.90, 0.96, 0.98, 1.0)
const COLOR_TEXTO_SUAVE: Color = Color(0.60, 0.76, 0.82, 1.0)
const COLOR_CIAN: Color = Color(0.32, 0.86, 0.94, 1.0)
const COLOR_VERDE: Color = Color(0.26, 0.88, 0.62, 1.0)
const COLOR_ROJO: Color = Color(0.96, 0.38, 0.38, 1.0)
const COLOR_AMBAR: Color = Color(0.96, 0.74, 0.30, 1.0)

const MARGEN_RESERVA_DOCK: float = 74.0


class FondoHospitalOS extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 10.0 or h <= 10.0:
			return

		var c_trazo: Color = Color(0.26, 0.62, 0.68, 0.22)
		var c_nodo: Color = Color(0.34, 0.82, 0.86, 0.30)
		var c_cruz_fondo: Color = Color(0.36, 0.76, 0.80, 0.10)

		# Lineas sutiles de telemetria clinica y pulsos ECG en los bordes
		var rutas: Array[PackedVector2Array] = [
			PackedVector2Array([
				Vector2(w * 0.62, 0.0),
				Vector2(w * 0.62, h * 0.14),
				Vector2(w * 0.68, h * 0.14),
				Vector2(w * 0.70, h * 0.08),
				Vector2(w * 0.72, h * 0.19),
				Vector2(w * 0.74, h * 0.14),
				Vector2(w * 0.94, h * 0.14)
			]),
			PackedVector2Array([
				Vector2(w * 0.78, 0.0),
				Vector2(w * 0.78, h * 0.08),
				Vector2(w * 0.86, h * 0.22),
				Vector2(w, h * 0.22)
			]),
			PackedVector2Array([
				Vector2(w * 0.70, h),
				Vector2(w * 0.70, h * 0.82),
				Vector2(w * 0.78, h * 0.82),
				Vector2(w * 0.80, h * 0.75),
				Vector2(w * 0.82, h * 0.87),
				Vector2(w * 0.84, h * 0.82),
				Vector2(w, h * 0.82)
			]),
			PackedVector2Array([
				Vector2(0.0, h * 0.70),
				Vector2(w * 0.08, h * 0.70),
				Vector2(w * 0.14, h * 0.77),
				Vector2(w * 0.14, h)
			]),
			PackedVector2Array([
				Vector2(0.0, h * 0.84),
				Vector2(w * 0.05, h * 0.84),
				Vector2(w * 0.09, h * 0.90),
				Vector2(w * 0.09, h)
			]),
		]
		for ruta: PackedVector2Array in rutas:
			draw_polyline(ruta, c_trazo, 2.0, true)
			for p: Vector2 in ruta:
				if p.x > 4.0 and p.x < w - 4.0 and p.y > 4.0 and p.y < h - 4.0:
					draw_arc(p, 3.6, 0.0, TAU, 12, c_nodo, 1.5, true)

		# Cruces medicas tenues distribuidas en el escritorio
		var cruces: Array[Vector3] = [
			Vector3(w * 0.16, h * 0.62, 16.0),
			Vector3(w * 0.88, h * 0.34, 18.0),
			Vector3(w * 0.91, h * 0.72, 14.0),
			Vector3(w * 0.30, h * 0.18, 12.0),
		]
		for cr: Vector3 in cruces:
			var r: float = cr.z
			var gr: float = r * 0.42
			draw_rect(Rect2(cr.x - r, cr.y - gr * 0.5, r * 2.0, gr), c_cruz_fondo, true)
			draw_rect(Rect2(cr.x - gr * 0.5, cr.y - r, gr, r * 2.0), c_cruz_fondo, true)

		# Marca de agua clinica central: escudo + cruz + Hospital San Lucas
		var centro: Vector2 = Vector2(w * 0.52, h * 0.47)
		var escudo: PackedVector2Array = PackedVector2Array([
			centro + Vector2(-34.0, -56.0),
			centro + Vector2(34.0, -56.0),
			centro + Vector2(34.0, -8.0),
			centro + Vector2(0.0, 22.0),
			centro + Vector2(-34.0, -8.0),
		])
		draw_colored_polygon(escudo, Color(0.28, 0.72, 0.78, 0.14))
		draw_polyline(
			PackedVector2Array([escudo[0], escudo[1], escudo[2], escudo[3], escudo[4], escudo[0]]),
			Color(0.36, 0.84, 0.88, 0.22),
			1.8,
			true
		)
		draw_rect(Rect2(centro.x - 16.0, centro.y - 28.0, 32.0, 10.0), Color(0.36, 0.88, 0.84, 0.22), true)
		draw_rect(Rect2(centro.x - 5.0, centro.y - 39.0, 10.0, 32.0), Color(0.36, 0.88, 0.84, 0.22), true)

		var fuente: Font = ThemeDB.fallback_font
		if fuente != null:
			var ancho_txt: float = 340.0
			draw_string(
				fuente,
				Vector2(centro.x - ancho_txt * 0.5, centro.y + 46.0),
				"HOSPITAL SAN LUCAS",
				HORIZONTAL_ALIGNMENT_CENTER,
				ancho_txt,
				22,
				Color(0.68, 0.90, 0.94, 0.22)
			)
			draw_string(
				fuente,
				Vector2(centro.x - ancho_txt * 0.5, centro.y + 66.0),
				"MED-OS 4.2 · ESTACIÓN UCI-04",
				HORIZONTAL_ALIGNMENT_CENTER,
				ancho_txt,
				12,
				Color(0.54, 0.82, 0.88, 0.22)
			)


class IconoVectorHospitalOS extends Control:
	var tipo: String = "carpeta"

	func _init(p_tipo: String = "carpeta", p_tam: Vector2 = Vector2(44, 38)) -> void:
		tipo = p_tipo
		custom_minimum_size = p_tam
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var s: Vector2 = size if size.x > 2.0 and size.y > 2.0 else custom_minimum_size
		var w: float = s.x
		var h: float = s.y
		match tipo:
			"carpeta":
				var pestana: PackedVector2Array = PackedVector2Array([
					Vector2(w * 0.08, h * 0.20),
					Vector2(w * 0.42, h * 0.20),
					Vector2(w * 0.50, h * 0.30),
					Vector2(w * 0.92, h * 0.30),
					Vector2(w * 0.92, h * 0.86),
					Vector2(w * 0.08, h * 0.86),
				])
				draw_colored_polygon(pestana, Color(0.18, 0.52, 0.64, 1.0))
				draw_rect(Rect2(w * 0.08, h * 0.34, w * 0.84, h * 0.52), Color(0.30, 0.72, 0.82, 1.0), true)
				draw_line(Vector2(w * 0.08, h * 0.35), Vector2(w * 0.92, h * 0.35), Color(0.72, 0.95, 0.98, 0.78), 1.5)
			"papelera":
				draw_rect(Rect2(w * 0.24, h * 0.14, w * 0.52, h * 0.08), Color(0.68, 0.77, 0.82, 1.0), true)
				draw_rect(Rect2(w * 0.18, h * 0.22, w * 0.64, h * 0.09), Color(0.76, 0.85, 0.90, 1.0), true)
				var cuerpo: PackedVector2Array = PackedVector2Array([
					Vector2(w * 0.24, h * 0.33),
					Vector2(w * 0.76, h * 0.33),
					Vector2(w * 0.70, h * 0.90),
					Vector2(w * 0.30, h * 0.90),
				])
				draw_colored_polygon(cuerpo, Color(0.52, 0.63, 0.70, 1.0))
				for rx: float in [0.39, 0.50, 0.61]:
					draw_line(Vector2(w * rx, h * 0.42), Vector2(w * rx, h * 0.82), Color(0.20, 0.28, 0.34, 0.85), 2.0)
			"documento", "editor":
				var hoja: PackedVector2Array = PackedVector2Array([
					Vector2(w * 0.18, h * 0.10),
					Vector2(w * 0.66, h * 0.10),
					Vector2(w * 0.82, h * 0.28),
					Vector2(w * 0.82, h * 0.90),
					Vector2(w * 0.18, h * 0.90),
				])
				draw_colored_polygon(hoja, Color(0.92, 0.97, 0.99, 1.0))
				var doblez: PackedVector2Array = PackedVector2Array([
					Vector2(w * 0.66, h * 0.10),
					Vector2(w * 0.82, h * 0.28),
					Vector2(w * 0.66, h * 0.28),
				])
				draw_colored_polygon(doblez, Color(0.64, 0.78, 0.84, 1.0))
				for ly: float in [0.40, 0.54, 0.68, 0.80]:
					draw_line(Vector2(w * 0.28, h * ly), Vector2(w * 0.72, h * ly), Color(0.36, 0.56, 0.66, 0.78), 1.8)
				if tipo == "editor":
					draw_line(Vector2(w * 0.44, h * 0.74), Vector2(w * 0.86, h * 0.24), Color(0.26, 0.86, 0.62, 1.0), 4.0)
					draw_circle(Vector2(w * 0.42, h * 0.76), 2.2, Color(0.20, 0.30, 0.36, 1.0))
			"terminal":
				draw_rect(Rect2(w * 0.08, h * 0.14, w * 0.84, h * 0.72), Color(0.08, 0.15, 0.19, 1.0), true)
				draw_rect(Rect2(w * 0.08, h * 0.14, w * 0.84, h * 0.16), Color(0.18, 0.34, 0.42, 1.0), true)
				draw_rect(Rect2(w * 0.08, h * 0.14, w * 0.84, h * 0.72), Color(0.42, 0.78, 0.86, 0.85), false, 1.5)
				draw_polyline(PackedVector2Array([
					Vector2(w * 0.22, h * 0.42),
					Vector2(w * 0.38, h * 0.54),
					Vector2(w * 0.22, h * 0.66),
				]), Color(0.26, 0.88, 0.62, 1.0), 2.4, true)
				draw_line(Vector2(w * 0.45, h * 0.66), Vector2(w * 0.68, h * 0.66), Color(0.92, 0.98, 1.0, 1.0), 2.4)
			"validador":
				var escudo_v: PackedVector2Array = PackedVector2Array([
					Vector2(w * 0.18, h * 0.14),
					Vector2(w * 0.82, h * 0.14),
					Vector2(w * 0.82, h * 0.56),
					Vector2(w * 0.50, h * 0.88),
					Vector2(w * 0.18, h * 0.56),
				])
				draw_colored_polygon(escudo_v, Color(0.92, 0.97, 0.99, 1.0))
				draw_polyline(
					PackedVector2Array([escudo_v[0], escudo_v[1], escudo_v[2], escudo_v[3], escudo_v[4], escudo_v[0]]),
					Color(0.26, 0.68, 0.78, 1.0),
					1.6,
					true
				)
				draw_rect(Rect2(w * 0.32, h * 0.39, w * 0.36, h * 0.12), Color(0.90, 0.28, 0.26, 1.0), true)
				draw_rect(Rect2(w * 0.44, h * 0.25, w * 0.12, h * 0.40), Color(0.90, 0.28, 0.26, 1.0), true)
			"ajustes":
				var c: Vector2 = s * 0.5
				var r_ext: float = minf(w, h) * 0.38
				for i: int in range(8):
					var ang: float = i * TAU / 8.0
					var p1: Vector2 = c + Vector2(cos(ang), sin(ang)) * (r_ext * 0.72)
					var p2: Vector2 = c + Vector2(cos(ang), sin(ang)) * (r_ext * 1.04)
					draw_line(p1, p2, Color(0.70, 0.86, 0.92, 1.0), 4.5)
				draw_circle(c, r_ext * 0.75, Color(0.70, 0.86, 0.92, 1.0))
				draw_circle(c, r_ext * 0.34, Color(0.08, 0.15, 0.19, 1.0))
			"info":
				var ci: Vector2 = s * 0.5
				var ri: float = minf(w, h) * 0.40
				draw_circle(ci, ri, Color(0.20, 0.66, 0.76, 1.0))
				draw_circle(ci + Vector2(0.0, -ri * 0.42), 2.4, Color(1.0, 1.0, 1.0, 1.0))
				draw_line(ci + Vector2(0.0, -ri * 0.12), ci + Vector2(0.0, ri * 0.48), Color(1.0, 1.0, 1.0, 1.0), 3.2)
			"logo_hospital":
				draw_rect(Rect2(w * 0.14, h * 0.36, w * 0.72, h * 0.28), Color(0.28, 0.88, 0.76, 1.0), true)
				draw_rect(Rect2(w * 0.36, h * 0.14, w * 0.28, h * 0.72), Color(0.28, 0.88, 0.76, 1.0), true)


class TiradorEsquinaOS extends Control:
	func _init() -> void:
		mouse_default_cursor_shape = Control.CURSOR_FDIAGSIZE
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var col: Color = Color(0.45, 0.74, 0.82, 0.88)
		draw_line(Vector2(w - 4.0, h - 13.0), Vector2(w - 13.0, h - 4.0), col, 1.5)
		draw_line(Vector2(w - 4.0, h - 9.0), Vector2(w - 9.0, h - 4.0), col, 1.5)
		draw_line(Vector2(w - 4.0, h - 5.0), Vector2(w - 5.0, h - 4.0), col, 1.5)


@onready var audio_sfx: AudioStreamPlayer = %AudioSFX

var _fs: IncidenteHospitalFSScript = IncidenteHospitalFSScript.new()
var _sfx_tecleo: AudioStream = null
var _sfx_exito: AudioStream = null
var _sfx_error: AudioStream = null
var _sfx_correo: AudioStream = null

var _ventanas: Dictionary = {}
var _indicadores_dock: Dictionary = {}
var _historial_comandos: Array[String] = []
var _indice_historial: int = 0
var _ruta_explorador: String = IncidenteHospitalFSScript.RUTA_CORREO
var _mostrar_ocultos_explorador: bool = false
var _transicion_en_curso: bool = false
var _incidente_completado: bool = false
var _layout_personalizado: bool = false

var _ventana_arrastrada: String = ""
var _pos_inicio_mouse: Vector2 = Vector2.ZERO
var _pos_inicio_ventana: Vector2 = Vector2.ZERO
var _arrastre_movido: bool = false

var _ventana_redim: String = ""
var _modo_redim: String = ""
var _inicio_mouse_redim: Vector2 = Vector2.ZERO
var _tam_inicio_redim: Vector2 = Vector2.ZERO

var _capa_escritorio: Control = null
var _capa_ventanas: Control = null
var _panel_estado_barra: PanelContainer = null
var _ico_estado_barra: TextureRect = null
var _etiqueta_estado_barra: Label = null
var _lista_explorador: VBoxContainer = null
var _etiqueta_ruta_exp: Label = null
var _boton_ocultos_exp: Button = null
var _salida_terminal: RichTextLabel = null
var _prompt_box: VBoxContainer = null
var _lbl_prompt_top: RichTextLabel = null
var _lbl_prompt: RichTextLabel = null
var _overlay_fish: RichTextLabel = null
var _entrada_terminal: LineEdit = null
var _fish: FishInputHelperScript = null
var _sugerencia_actual: String = ""

var _ico_estado_bloqueo: TextureRect = null
var _lbl_estado_bloqueo: Label = null
var _entrada_token: LineEdit = null
var _caja_feedback_token: PanelContainer = null
var _ico_feedback_token: TextureRect = null
var _lbl_feedback_token: Label = null
var _boton_validar_token: Button = null

var _etiqueta_ruta_visor: Label = null
var _texto_visor: RichTextLabel = null
var _panel_intro: Control = null
var _panel_exito: Control = null


func _ready() -> void:
	_fish = FishInputHelperScript.new()
	_fish.registrar_comandos(IncidenteHospitalFSScript.COMANDOS_AUTOCOMPLETADO)
	_cargar_audio()
	_construir_interfaz()
	_actualizar_explorador()
	_abrir_archivo_en_visor(IncidenteHospitalFSScript.RUTA_LISTA_COMANDOS, false)
	_imprimir_bienvenida_terminal()
	_actualizar_prompt_terminal()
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


func _crear_stylebox(
	bg: Color,
	border: Color,
	borde_px: int = 1,
	radio: int = 6,
	pad_x: int = 10,
	pad_y: int = 5,
	sombra: bool = false
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(borde_px)
	sb.set_corner_radius_all(radio)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	if sombra:
		sb.shadow_color = Color(0.0, 0.0, 0.0, 0.48)
		sb.shadow_size = 12
		sb.shadow_offset = Vector2(0, 4)
	return sb


func _crear_stylebox_cabecera(expandida: bool) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = COLOR_CABECERA_BG
	sb.border_color = COLOR_VENTANA_BORDE
	sb.border_width_bottom = 1 if expandida else 0
	sb.corner_radius_top_left = 8
	sb.corner_radius_top_right = 8
	sb.corner_radius_bottom_left = 0 if expandida else 8
	sb.corner_radius_bottom_right = 0 if expandida else 8
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	return sb


func _estilizar_boton_sistema(boton: Button, borde: Color = COLOR_VENTANA_BORDE, tam_fuente: int = 11) -> void:
	boton.add_theme_stylebox_override("normal", _crear_stylebox(COLOR_BTN_BG, borde, 1, 4, 10, 4))
	boton.add_theme_stylebox_override("hover", _crear_stylebox(Color(0.20, 0.36, 0.44, 1.0), COLOR_CIAN, 1, 4, 10, 4))
	boton.add_theme_stylebox_override("pressed", _crear_stylebox(Color(0.12, 0.24, 0.30, 1.0), COLOR_VERDE, 1, 4, 10, 4))
	boton.add_theme_stylebox_override("focus", _crear_stylebox(Color(0.18, 0.34, 0.42, 1.0), COLOR_CIAN, 1, 4, 10, 4))
	boton.add_theme_stylebox_override("disabled", _crear_stylebox(Color(0.09, 0.14, 0.18, 0.75), Color(0.22, 0.32, 0.38, 0.5), 1, 4, 10, 4))
	boton.add_theme_font_size_override("font_size", tam_fuente)
	boton.add_theme_color_override("font_color", COLOR_TEXTO)
	boton.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
	boton.add_theme_color_override("font_disabled_color", Color(0.55, 0.68, 0.74, 0.85))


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


func _estilizar_boton_cabecera(boton: Button) -> void:
	boton.custom_minimum_size = Vector2(22, 20)
	boton.expand_icon = true
	boton.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boton.add_theme_stylebox_override("normal", _crear_stylebox(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 3, 2, 1))
	boton.add_theme_stylebox_override("hover", _crear_stylebox(Color(1.0, 1.0, 1.0, 0.16), Color(1.0, 1.0, 1.0, 0.25), 1, 3, 2, 1))
	boton.add_theme_stylebox_override("pressed", _crear_stylebox(Color(1.0, 1.0, 1.0, 0.26), Color(1.0, 1.0, 1.0, 0.38), 1, 3, 2, 1))
	boton.add_theme_font_size_override("font_size", 11)
	boton.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
	boton.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))


func _estilizar_line_edit(campo: LineEdit) -> void:
	campo.add_theme_stylebox_override("normal", _crear_stylebox(Color(0.04, 0.08, 0.11, 0.98), COLOR_VENTANA_BORDE, 1, 4, 8, 4))
	campo.add_theme_stylebox_override("focus", _crear_stylebox(Color(0.035, 0.075, 0.105, 1.0), COLOR_CIAN, 1, 4, 8, 4))
	campo.add_theme_font_size_override("font_size", 11)
	campo.add_theme_color_override("font_color", COLOR_TEXTO)
	campo.add_theme_color_override("font_placeholder_color", COLOR_TEXTO_SUAVE)


func _construir_interfaz() -> void:
	_construir_fondo_escritorio()

	var raiz_vbox: VBoxContainer = VBoxContainer.new()
	raiz_vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz_vbox.add_theme_constant_override("separation", 0)
	add_child(raiz_vbox)

	raiz_vbox.add_child(_construir_barra_superior())

	_capa_escritorio = Control.new()
	_capa_escritorio.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_capa_escritorio.clip_contents = true
	_capa_escritorio.resized.connect(_on_capa_escritorio_resized)
	raiz_vbox.add_child(_capa_escritorio)

	_capa_escritorio.add_child(FondoHospitalOS.new())
	_construir_iconos_escritorio()

	_capa_ventanas = Control.new()
	_capa_ventanas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_capa_ventanas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_capa_escritorio.add_child(_capa_ventanas)

	_construir_ventana_terminal()
	_construir_ventana_explorador()
	_construir_ventana_bloqueo()
	_construir_ventana_visor()
	_construir_dock_inferior()

	_construir_overlay_intro()
	_construir_overlay_exito()


func _construir_fondo_escritorio() -> void:
	var grad: Gradient = Gradient.new()
	grad.colors = PackedColorArray([
		Color(0.045, 0.115, 0.140, 1.0),
		Color(0.082, 0.185, 0.215, 1.0),
		Color(0.050, 0.125, 0.155, 1.0),
	])
	grad.offsets = PackedFloat32Array([0.0, 0.55, 1.0])

	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.gradient = grad
	tex.fill_from = Vector2(0.0, 0.0)
	tex.fill_to = Vector2(1.0, 1.0)
	tex.width = 256
	tex.height = 256

	var fondo: TextureRect = TextureRect.new()
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.texture = tex
	fondo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fondo.stretch_mode = TextureRect.STRETCH_SCALE
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fondo)


func _construir_barra_superior() -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(0, 34)
	var sb_top: StyleBoxFlat = _crear_stylebox(COLOR_TOP_BAR, COLOR_TOP_BORDE, 0, 0, 12, 4)
	sb_top.border_width_bottom = 1
	panel.add_theme_stylebox_override("panel", sb_top)

	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	panel.add_child(hbox)

	var logo: IconoVectorHospitalOS = IconoVectorHospitalOS.new("logo_hospital", Vector2(18, 16))
	logo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(logo)

	var info_izq: Label = Label.new()
	info_izq.text = "MED-OS 4.2  |  Estación UCI-04  |  Hospital San Lucas"
	info_izq.add_theme_font_size_override("font_size", 11)
	info_izq.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
	hbox.add_child(info_izq)

	var titulo_centro: Label = Label.new()
	titulo_centro.text = "INCIDENTE 1: BLOQUEO CLÍNICO POR PHISHING (HOSPITAL)"
	titulo_centro.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titulo_centro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo_centro.add_theme_font_size_override("font_size", 12)
	titulo_centro.add_theme_color_override("font_color", COLOR_TEXTO)
	hbox.add_child(titulo_centro)

	_panel_estado_barra = PanelContainer.new()
	_panel_estado_barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_panel_estado_barra.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.32, 0.11, 0.13, 0.94), COLOR_ROJO, 1, 4, 8, 2))
	hbox.add_child(_panel_estado_barra)

	var h_estado_barra: HBoxContainer = HBoxContainer.new()
	h_estado_barra.add_theme_constant_override("separation", 5)
	_panel_estado_barra.add_child(h_estado_barra)

	_ico_estado_barra = _crear_icono_estado("res://assets/icons/ui/status_alert.svg", Vector2(14, 14))
	h_estado_barra.add_child(_ico_estado_barra)

	_etiqueta_estado_barra = Label.new()
	_etiqueta_estado_barra.text = "RED BLOQUEADA"
	_etiqueta_estado_barra.add_theme_font_size_override("font_size", 11)
	_etiqueta_estado_barra.add_theme_color_override("font_color", Color(1.0, 0.56, 0.56, 1.0))
	h_estado_barra.add_child(_etiqueta_estado_barra)

	var reloj: Label = Label.new()
	reloj.text = "14:06"
	reloj.add_theme_font_size_override("font_size", 11)
	reloj.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
	hbox.add_child(reloj)

	var btn_volver: Button = Button.new()
	btn_volver.text = "VOLVER A INCIDENTES"
	_estilizar_boton_sistema(btn_volver, COLOR_VENTANA_BORDE, 11)
	btn_volver.pressed.connect(_on_volver_incidentes_pressed)
	hbox.add_child(btn_volver)
	return panel


func _construir_iconos_escritorio() -> void:
	var iconos: Array[Dictionary] = [
		{"pos": Vector2(18, 16), "tipo": "carpeta", "texto": "correo/", "accion": func() -> void: _abrir_carpeta_en_explorador(IncidenteHospitalFSScript.RUTA_CORREO)},
		{"pos": Vector2(114, 16), "tipo": "carpeta", "texto": "registros/", "accion": func() -> void: _abrir_carpeta_en_explorador(IncidenteHospitalFSScript.RUTA_REGISTROS)},
		{"pos": Vector2(18, 96), "tipo": "carpeta", "texto": "escritorio/", "accion": func() -> void: _abrir_carpeta_en_explorador(IncidenteHospitalFSScript.RUTA_ESCRITORIO)},
		{"pos": Vector2(114, 96), "tipo": "papelera", "texto": "papelera/", "accion": func() -> void: _abrir_carpeta_en_explorador(IncidenteHospitalFSScript.RUTA_PAPELERA)},
		{"pos": Vector2(18, 176), "tipo": "documento", "texto": "lista_comandos.txt", "accion": func() -> void: _abrir_documento_desde_escritorio(IncidenteHospitalFSScript.RUTA_LISTA_COMANDOS)},
		{"pos": Vector2(114, 176), "tipo": "documento", "texto": "aviso_bloqueo.txt", "accion": func() -> void: _abrir_documento_desde_escritorio(IncidenteHospitalFSScript.RUTA_ESCRITORIO + "/aviso_bloqueo.txt")},
		{"pos": Vector2(18, 256), "tipo": "terminal", "texto": "Terminal MED-OS", "accion": func() -> void: _enfocar_terminal_desde_escritorio()},
		{"pos": Vector2(114, 256), "tipo": "validador", "texto": "Validar Token", "accion": func() -> void: _enfocar_bloqueo_desde_escritorio()},
	]

	for item: Dictionary in iconos:
		var btn: Button = _crear_icono_escritorio(
			str(item["tipo"]),
			str(item["texto"]),
			item["accion"] as Callable
		)
		btn.position = item["pos"]
		_capa_escritorio.add_child(btn)


func _crear_icono_escritorio(tipo_icono: String, etiqueta: String, accion: Callable) -> Button:
	var btn: Button = Button.new()
	btn.custom_minimum_size = Vector2(92, 72)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_stylebox_override("normal", _crear_stylebox(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 8, 4, 4))
	btn.add_theme_stylebox_override("hover", _crear_stylebox(Color(1.0, 1.0, 1.0, 0.12), Color(0.55, 0.85, 0.92, 0.35), 1, 8, 4, 4))
	btn.add_theme_stylebox_override("pressed", _crear_stylebox(Color(1.0, 1.0, 1.0, 0.22), COLOR_CIAN, 1, 8, 4, 4))
	btn.add_theme_stylebox_override("focus", _crear_stylebox(Color(1.0, 1.0, 1.0, 0.14), COLOR_CIAN, 1, 8, 4, 4))
	btn.pressed.connect(accion)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 4)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(vbox)

	var contenedor_ico: CenterContainer = CenterContainer.new()
	contenedor_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	contenedor_ico.add_child(IconoVectorHospitalOS.new(tipo_icono, Vector2(44, 38)))
	vbox.add_child(contenedor_ico)

	var lbl: Label = Label.new()
	lbl.text = etiqueta
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", Color(0.95, 0.98, 1.0, 1.0))
	lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.05, 0.08, 0.92))
	lbl.add_theme_constant_override("outline_size", 3)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(lbl)

	return btn


func _abrir_carpeta_en_explorador(ruta: String) -> void:
	_reproducir_sfx("tecleo")
	_ruta_explorador = ruta
	_actualizar_explorador()
	_mostrar_ventana("explorador", true)


func _abrir_documento_desde_escritorio(ruta: String) -> void:
	_reproducir_sfx("tecleo")
	_abrir_archivo_en_visor(ruta, true)


func _enfocar_terminal_desde_escritorio() -> void:
	_reproducir_sfx("tecleo")
	_mostrar_ventana("terminal", true)
	_enfocar_entrada_terminal()


func _enfocar_bloqueo_desde_escritorio() -> void:
	_reproducir_sfx("tecleo")
	_mostrar_ventana("bloqueo", true)
	if is_instance_valid(_entrada_token):
		_entrada_token.call_deferred("grab_focus")


func _construir_dock_inferior() -> void:
	var zona_dock: CenterContainer = CenterContainer.new()
	zona_dock.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	zona_dock.offset_top = -66.0
	zona_dock.offset_bottom = -8.0
	zona_dock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_capa_escritorio.add_child(zona_dock)

	var dock: PanelContainer = PanelContainer.new()
	dock.add_theme_stylebox_override("panel", _crear_stylebox(COLOR_DOCK_BG, Color(0.38, 0.66, 0.74, 0.48), 1, 14, 14, 6, true))
	zona_dock.add_child(dock)

	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	dock.add_child(hbox)

	_agregar_icono_dock(hbox, "terminal", "terminal", "Terminal MED-OS", func() -> void:
		_reproducir_sfx("tecleo")
		_mostrar_ventana("terminal", true)
		_enfocar_entrada_terminal()
	)
	_agregar_icono_dock(hbox, "explorador", "carpeta", "Explorador de Archivos", func() -> void:
		_reproducir_sfx("tecleo")
		_mostrar_ventana("explorador", true)
	)
	_agregar_icono_dock(hbox, "papelera", "papelera", "Abrir Papelera", func() -> void:
		_abrir_carpeta_en_explorador(IncidenteHospitalFSScript.RUTA_PAPELERA)
	)
	_agregar_icono_dock(hbox, "visor", "documento", "Visor de Texto", func() -> void:
		_reproducir_sfx("tecleo")
		_mostrar_ventana("visor", true)
	)
	_agregar_icono_dock(hbox, "bloqueo", "validador", "Desbloqueo Clínico (Token)", func() -> void:
		_enfocar_bloqueo_desde_escritorio()
	)
	_agregar_icono_dock(hbox, "ordenar", "ajustes", "Ordenar ventanas en escritorio", func() -> void:
		_reproducir_sfx("tecleo")
		_ordenar_ventanas(true)
	)
	_agregar_icono_dock(hbox, "info", "info", "Resumen del incidente", func() -> void:
		_reproducir_sfx("tecleo")
		if is_instance_valid(_panel_intro):
			_panel_intro.visible = true
			_panel_intro.move_to_front()
	)
	_actualizar_indicadores_dock()


func _agregar_icono_dock(hbox: HBoxContainer, id: String, tipo_icono: String, tip: String, accion: Callable) -> void:
	var btn: Button = Button.new()
	btn.custom_minimum_size = Vector2(46, 44)
	btn.focus_mode = Control.FOCUS_NONE
	btn.tooltip_text = tip
	btn.add_theme_stylebox_override("normal", _crear_stylebox(Color(1.0, 1.0, 1.0, 0.04), Color(1.0, 1.0, 1.0, 0.08), 1, 9, 4, 3))
	btn.add_theme_stylebox_override("hover", _crear_stylebox(Color(1.0, 1.0, 1.0, 0.16), COLOR_CIAN, 1, 9, 4, 3))
	btn.add_theme_stylebox_override("pressed", _crear_stylebox(Color(1.0, 1.0, 1.0, 0.25), COLOR_VERDE, 1, 9, 4, 3))
	btn.add_theme_stylebox_override("focus", _crear_stylebox(Color(1.0, 1.0, 1.0, 0.16), COLOR_CIAN, 1, 9, 4, 3))
	btn.pressed.connect(accion)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 2)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(vbox)

	var cen: CenterContainer = CenterContainer.new()
	cen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cen.add_child(IconoVectorHospitalOS.new(tipo_icono, Vector2(30, 26)))
	vbox.add_child(cen)

	var punto: ColorRect = ColorRect.new()
	punto.custom_minimum_size = Vector2(14, 2)
	punto.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	punto.color = Color(0, 0, 0, 0)
	punto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(punto)

	hbox.add_child(btn)
	_indicadores_dock[id] = punto


func _actualizar_indicadores_dock() -> void:
	for id_v: Variant in ["terminal", "explorador", "visor", "bloqueo"]:
		var id: String = str(id_v)
		if not _indicadores_dock.has(id) or not _ventanas.has(id):
			continue
		var punto: ColorRect = _indicadores_dock[id]
		var info: Dictionary = _ventanas[id]
		var root_v: Control = info["root"]
		if not root_v.visible:
			punto.color = Color(0.5, 0.65, 0.72, 0.28)
		elif bool(info["expandida"]):
			punto.color = COLOR_CIAN
		else:
			punto.color = COLOR_AMBAR


func _levantar_ventana_bajo_cursor(pos_global: Vector2) -> void:
	if not is_instance_valid(_capa_ventanas):
		return
	if is_instance_valid(_panel_intro) and _panel_intro.visible:
		return
	if is_instance_valid(_panel_exito) and _panel_exito.visible:
		return
	var total: int = _capa_ventanas.get_child_count()
	for i: int in range(total - 1, -1, -1):
		var hijo: Control = _capa_ventanas.get_child(i) as Control
		if hijo == null or not hijo.visible:
			continue
		if hijo.get_global_rect().has_point(pos_global):
			hijo.move_to_front()
			return


func _crear_ventana_os(
	id: String,
	titulo_texto: String,
	rect_inicial: Rect2,
	tam_min: Vector2,
	visible_inicial: bool = true
) -> VBoxContainer:
	var root_v: Control = Control.new()
	root_v.visible = visible_inicial
	root_v.position = rect_inicial.position
	root_v.size = rect_inicial.size
	root_v.custom_minimum_size = tam_min
	root_v.mouse_filter = Control.MOUSE_FILTER_PASS
	_capa_ventanas.add_child(root_v)

	var panel: PanelContainer = PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", _crear_stylebox(COLOR_VENTANA_BG, COLOR_VENTANA_BORDE, 1, 8, 0, 0, true))
	root_v.add_child(panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 0)
	panel.add_child(vbox)

	var barra_panel: PanelContainer = PanelContainer.new()
	barra_panel.custom_minimum_size = Vector2(0, 30)
	barra_panel.tooltip_text = "Arrastra para mover · Clic para colapsar o abrir"
	barra_panel.gui_input.connect(_on_cabecera_gui_input.bind(id))
	vbox.add_child(barra_panel)

	var h_barra: HBoxContainer = HBoxContainer.new()
	h_barra.add_theme_constant_override("separation", 4)
	h_barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	barra_panel.add_child(h_barra)

	var btn_col: Button = Button.new()
	btn_col.text = ""
	btn_col.icon = _cargar_icono("res://assets/icons/ui/win_minimize.svg")
	btn_col.focus_mode = Control.FOCUS_NONE
	btn_col.tooltip_text = "Encoger o expandir ventana"
	_estilizar_boton_cabecera(btn_col)
	btn_col.pressed.connect(func() -> void: _alternar_colapso_ventana(id))
	h_barra.add_child(btn_col)

	var btn_max: Button = Button.new()
	btn_max.text = ""
	btn_max.icon = _cargar_icono("res://assets/icons/ui/win_maximize.svg")
	btn_max.focus_mode = Control.FOCUS_NONE
	btn_max.tooltip_text = "Maximizar o restaurar ventana"
	_estilizar_boton_cabecera(btn_max)
	btn_max.pressed.connect(func() -> void: _alternar_maximizar_ventana(id))
	h_barra.add_child(btn_max)

	var btn_cerrar: Button = Button.new()
	btn_cerrar.text = ""
	btn_cerrar.icon = _cargar_icono("res://assets/icons/ui/win_close.svg")
	btn_cerrar.focus_mode = Control.FOCUS_NONE
	btn_cerrar.tooltip_text = "Minimizar ventana al dock"
	_estilizar_boton_cabecera(btn_cerrar)
	btn_cerrar.pressed.connect(func() -> void: _cerrar_ventana(id))
	h_barra.add_child(btn_cerrar)

	var lbl_titulo: Label = Label.new()
	lbl_titulo.text = titulo_texto
	lbl_titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_titulo.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	lbl_titulo.add_theme_font_size_override("font_size", 12)
	lbl_titulo.add_theme_color_override("font_color", COLOR_TEXTO)
	lbl_titulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h_barra.add_child(lbl_titulo)

	var cuerpo_margen: MarginContainer = MarginContainer.new()
	cuerpo_margen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cuerpo_margen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cuerpo_margen.add_theme_constant_override("margin_left", 10)
	cuerpo_margen.add_theme_constant_override("margin_top", 8)
	cuerpo_margen.add_theme_constant_override("margin_right", 10)
	cuerpo_margen.add_theme_constant_override("margin_bottom", 10)
	vbox.add_child(cuerpo_margen)

	var contenido: VBoxContainer = VBoxContainer.new()
	contenido.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	contenido.size_flags_vertical = Control.SIZE_EXPAND_FILL
	contenido.add_theme_constant_override("separation", 6)
	cuerpo_margen.add_child(contenido)

	# Tiradores de redimensionamiento en bordes y esquina inferior derecha
	var borde_der: Control = Control.new()
	borde_der.anchor_left = 1.0
	borde_der.anchor_right = 1.0
	borde_der.anchor_top = 0.0
	borde_der.anchor_bottom = 1.0
	borde_der.offset_left = -7.0
	borde_der.offset_right = 2.0
	borde_der.offset_top = 32.0
	borde_der.offset_bottom = -16.0
	borde_der.mouse_default_cursor_shape = Control.CURSOR_HSIZE
	borde_der.gui_input.connect(_on_borde_redim_gui_input.bind(id, "right"))
	root_v.add_child(borde_der)

	var borde_abajo: Control = Control.new()
	borde_abajo.anchor_left = 0.0
	borde_abajo.anchor_right = 1.0
	borde_abajo.anchor_top = 1.0
	borde_abajo.anchor_bottom = 1.0
	borde_abajo.offset_left = 6.0
	borde_abajo.offset_right = -16.0
	borde_abajo.offset_top = -7.0
	borde_abajo.offset_bottom = 2.0
	borde_abajo.mouse_default_cursor_shape = Control.CURSOR_VSIZE
	borde_abajo.gui_input.connect(_on_borde_redim_gui_input.bind(id, "bottom"))
	root_v.add_child(borde_abajo)

	var esquina: TiradorEsquinaOS = TiradorEsquinaOS.new()
	esquina.anchor_left = 1.0
	esquina.anchor_right = 1.0
	esquina.anchor_top = 1.0
	esquina.anchor_bottom = 1.0
	esquina.offset_left = -16.0
	esquina.offset_right = 0.0
	esquina.offset_top = -16.0
	esquina.offset_bottom = 0.0
	esquina.gui_input.connect(_on_borde_redim_gui_input.bind(id, "corner"))
	root_v.add_child(esquina)

	_ventanas[id] = {
		"root": root_v,
		"panel": panel,
		"barra_panel": barra_panel,
		"lbl_titulo": lbl_titulo,
		"btn_col": btn_col,
		"btn_max": btn_max,
		"cuerpo": cuerpo_margen,
		"borde_der": borde_der,
		"borde_abajo": borde_abajo,
		"esquina": esquina,
		"titulo": titulo_texto,
		"expandida": true,
		"maximizada": false,
		"altura_abierta": rect_inicial.size.y,
		"tam_min": tam_min,
		"rect_normal": rect_inicial,
	}
	_refrescar_cabecera_ventana(id)
	return contenido


func _refrescar_cabecera_ventana(id: String) -> void:
	if not _ventanas.has(id):
		return
	var info: Dictionary = _ventanas[id]
	var expandida: bool = bool(info["expandida"])
	var maximizada: bool = bool(info["maximizada"])
	var barra_panel: PanelContainer = info["barra_panel"]
	var lbl_titulo: Label = info["lbl_titulo"]
	var btn_col: Button = info["btn_col"]
	var btn_max: Button = info["btn_max"]
	barra_panel.add_theme_stylebox_override("panel", _crear_stylebox_cabecera(expandida))
	lbl_titulo.text = str(info["titulo"])
	btn_col.icon = _cargar_icono("res://assets/icons/ui/win_minimize.svg" if expandida else "res://assets/icons/ui/win_restore.svg")
	btn_max.icon = _cargar_icono("res://assets/icons/ui/win_restore.svg" if maximizada else "res://assets/icons/ui/win_maximize.svg")


func _actualizar_tiradores_redim(id: String) -> void:
	if not _ventanas.has(id):
		return
	var info: Dictionary = _ventanas[id]
	var activos: bool = bool(info["expandida"]) and not bool(info["maximizada"])
	(info["borde_der"] as Control).visible = activos
	(info["borde_abajo"] as Control).visible = activos
	(info["esquina"] as Control).visible = activos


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
				var fue_arrastre: bool = _arrastre_movido
				_ventana_arrastrada = ""
				if not fue_arrastre:
					_alternar_colapso_ventana(id)
	elif event is InputEventMouseMotion and _ventana_arrastrada == id:
		var delta_mouse: Vector2 = get_global_mouse_position() - _pos_inicio_mouse
		if delta_mouse.length() > 6.0:
			_arrastre_movido = true
			_layout_personalizado = true
		if _arrastre_movido:
			root_v.position = _limitar_posicion_ventana(_pos_inicio_ventana + delta_mouse, root_v.size)
			info["rect_normal"] = Rect2(root_v.position, root_v.size)


func _on_borde_redim_gui_input(event: InputEvent, id: String, modo: String) -> void:
	if not _ventanas.has(id) or not is_instance_valid(_capa_escritorio):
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
		var min_tam: Vector2 = info["tam_min"]
		var area: Vector2 = _capa_escritorio.size
		var nuevo_tam: Vector2 = _tam_inicio_redim
		if _modo_redim == "right" or _modo_redim == "corner":
			var max_w: float = maxf(min_tam.x, area.x - root_v.position.x - 4.0)
			nuevo_tam.x = clampf(_tam_inicio_redim.x + delta.x, min_tam.x, max_w)
		if _modo_redim == "bottom" or _modo_redim == "corner":
			var max_h: float = maxf(min_tam.y, area.y - MARGEN_RESERVA_DOCK - root_v.position.y)
			nuevo_tam.y = clampf(_tam_inicio_redim.y + delta.y, min_tam.y, max_h)
		_layout_personalizado = true
		root_v.size = nuevo_tam
		info["altura_abierta"] = nuevo_tam.y
		info["rect_normal"] = Rect2(root_v.position, nuevo_tam)


func _limitar_posicion_ventana(pos: Vector2, tam: Vector2) -> Vector2:
	if not is_instance_valid(_capa_escritorio):
		return pos
	var area: Vector2 = _capa_escritorio.size
	var max_x: float = maxf(0.0, area.x - tam.x)
	var max_y: float = maxf(0.0, area.y - MARGEN_RESERVA_DOCK - 32.0)
	return Vector2(clampf(pos.x, 0.0, max_x), clampf(pos.y, 0.0, max_y))


func _alternar_colapso_ventana(id: String) -> void:
	if not _ventanas.has(id):
		return
	var info: Dictionary = _ventanas[id]
	_establecer_ventana_expandida(id, not bool(info["expandida"]))
	_reproducir_sfx("tecleo")


func _establecer_ventana_expandida(id: String, expandida: bool) -> void:
	if not _ventanas.has(id):
		return
	var info: Dictionary = _ventanas[id]
	var root_v: Control = info["root"]
	var cuerpo: Control = info["cuerpo"]
	var min_tam: Vector2 = info["tam_min"]
	var estaba_expandida: bool = bool(info["expandida"])
	if estaba_expandida and not expandida:
		info["altura_abierta"] = maxf(root_v.size.y, min_tam.y)
	info["expandida"] = expandida
	cuerpo.visible = expandida
	if expandida:
		root_v.custom_minimum_size = min_tam
		root_v.size = Vector2(maxf(root_v.size.x, min_tam.x), maxf(float(info["altura_abierta"]), min_tam.y))
	else:
		if bool(info["maximizada"]):
			var r_prev: Rect2 = info["rect_normal"]
			info["maximizada"] = false
			root_v.position = r_prev.position
			root_v.size = Vector2(r_prev.size.x, 32.0)
		root_v.custom_minimum_size = Vector2(min_tam.x, 32.0)
		root_v.size = Vector2(root_v.size.x, 32.0)
	_actualizar_tiradores_redim(id)
	_refrescar_cabecera_ventana(id)
	_actualizar_indicadores_dock()


func _alternar_maximizar_ventana(id: String) -> void:
	if not _ventanas.has(id) or not is_instance_valid(_capa_escritorio):
		return
	var info: Dictionary = _ventanas[id]
	var root_v: Control = info["root"]
	var ya_max: bool = bool(info["maximizada"])
	_layout_personalizado = true
	if ya_max:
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
		var area: Vector2 = _capa_escritorio.size
		root_v.custom_minimum_size = info["tam_min"]
		root_v.position = Vector2(6.0, 6.0)
		root_v.size = Vector2(maxf(380.0, area.x - 12.0), maxf(240.0, area.y - MARGEN_RESERVA_DOCK - 6.0))
		info["maximizada"] = true
	root_v.move_to_front()
	_actualizar_tiradores_redim(id)
	_refrescar_cabecera_ventana(id)
	_actualizar_indicadores_dock()
	_reproducir_sfx("tecleo")


func _cerrar_ventana(id: String) -> void:
	if not _ventanas.has(id):
		return
	var root_v: Control = _ventanas[id]["root"]
	root_v.visible = false
	_reproducir_sfx("tecleo")
	_actualizar_indicadores_dock()


func _mostrar_ventana(id: String, expandir: bool = true) -> void:
	if not _ventanas.has(id):
		return
	var root_v: Control = _ventanas[id]["root"]
	root_v.visible = true
	root_v.move_to_front()
	if expandir:
		_establecer_ventana_expandida(id, true)
	_actualizar_indicadores_dock()


func _on_capa_escritorio_resized() -> void:
	if _layout_personalizado:
		var area: Vector2 = _capa_escritorio.size
		for id_v: Variant in _ventanas.keys():
			var info: Dictionary = _ventanas[str(id_v)]
			var root_v: Control = info["root"]
			if bool(info["maximizada"]):
				root_v.position = Vector2(6.0, 6.0)
				root_v.size = Vector2(maxf(380.0, area.x - 12.0), maxf(240.0, area.y - MARGEN_RESERVA_DOCK - 6.0))
			else:
				root_v.position = _limitar_posicion_ventana(root_v.position, root_v.size)
	else:
		_ordenar_ventanas(false)


func _ordenar_ventanas(restaurar_visibles: bool) -> void:
	if not is_instance_valid(_capa_escritorio):
		return
	var area: Vector2 = _capa_escritorio.size
	if area.x < 600.0 or area.y < 360.0:
		return

	_layout_personalizado = false
	var sx: float = area.x / 1152.0
	var sy: float = maxf(0.84, (area.y - 68.0) / 546.0)

	var rects: Dictionary = {
		"terminal": Rect2(roundf(224.0 * sx), roundf(16.0 * sy), roundf(512.0 * sx), roundf(306.0 * sy)),
		"explorador": Rect2(roundf(224.0 * sx), roundf(334.0 * sy), roundf(512.0 * sx), roundf(204.0 * sy)),
		"bloqueo": Rect2(roundf(750.0 * sx), roundf(56.0 * sy), roundf(386.0 * sx), roundf(360.0 * sy)),
		"visor": Rect2(roundf(500.0 * sx), roundf(32.0 * sy), roundf(560.0 * sx), roundf(400.0 * sy)),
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
		if restaurar_visibles and id != "visor":
			root_v.visible = true
			_establecer_ventana_expandida(id, true)
		else:
			var min_tam: Vector2 = info["tam_min"]
			root_v.custom_minimum_size = min_tam if bool(info["expandida"]) else Vector2(min_tam.x, 32.0)
			var alt: float = r.size.y if bool(info["expandida"]) else 32.0
			root_v.size = Vector2(r.size.x, alt)
			_actualizar_tiradores_redim(id)
			_refrescar_cabecera_ventana(id)

	if _ventanas.has("bloqueo"):
		(_ventanas["bloqueo"]["root"] as Control).move_to_front()
	if _ventanas.has("terminal"):
		(_ventanas["terminal"]["root"] as Control).move_to_front()
	if _ventanas.has("explorador"):
		(_ventanas["explorador"]["root"] as Control).move_to_front()
	_actualizar_indicadores_dock()


func _construir_ventana_terminal() -> void:
	var cont: VBoxContainer = _crear_ventana_os(
		"terminal",
		"Terminal MED-OS — Estación UCI-04",
		Rect2(224, 16, 512, 306),
		Vector2(380, 220),
		true
	)

	var panel_term: PanelContainer = PanelContainer.new()
	panel_term.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_term.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var sb_term: StyleBoxFlat = StyleBoxFlat.new()
	sb_term.bg_color = COLOR_TERM_KONSOLE_BG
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

	_salida_terminal = RichTextLabel.new()
	_salida_terminal.bbcode_enabled = true
	_salida_terminal.scroll_following = true
	_salida_terminal.selection_enabled = true
	_salida_terminal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_salida_terminal.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_salida_terminal.add_theme_font_override("normal_font", FUENTE_MONO)
	_salida_terminal.add_theme_font_override("bold_font", FUENTE_MONO)
	_salida_terminal.add_theme_font_size_override("normal_font_size", 12)
	_salida_terminal.add_theme_font_size_override("bold_font_size", 12)
	_salida_terminal.add_theme_color_override("default_color", Color(0.918, 0.941, 0.961, 1.0))
	_salida_terminal.add_theme_constant_override("line_separation", 2)
	_salida_terminal.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed:
			_enfocar_entrada_terminal()
	)
	vbox_term.add_child(_salida_terminal)

	_prompt_box = VBoxContainer.new()
	_prompt_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_prompt_box.add_theme_constant_override("separation", 0)
	vbox_term.add_child(_prompt_box)

	_lbl_prompt_top = RichTextLabel.new()
	_lbl_prompt_top.bbcode_enabled = true
	_lbl_prompt_top.fit_content = true
	_lbl_prompt_top.scroll_active = false
	_lbl_prompt_top.autowrap_mode = TextServer.AUTOWRAP_OFF
	_lbl_prompt_top.selection_enabled = false
	_lbl_prompt_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lbl_prompt_top.add_theme_font_override("normal_font", FUENTE_MONO)
	_lbl_prompt_top.add_theme_font_size_override("normal_font_size", 12)
	_prompt_box.add_child(_lbl_prompt_top)

	var fila_input: HBoxContainer = HBoxContainer.new()
	fila_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila_input.add_theme_constant_override("separation", 0)
	_prompt_box.add_child(fila_input)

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
	fila_input.add_child(_lbl_prompt)

	var input_stack: Control = Control.new()
	input_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	input_stack.custom_minimum_size = Vector2(0, 20)
	input_stack.clip_contents = true
	fila_input.add_child(input_stack)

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
	_entrada_terminal = LineEdit.new()
	_entrada_terminal.set_anchors_preset(Control.PRESET_FULL_RECT)
	_entrada_terminal.flat = true
	_entrada_terminal.caret_blink = true
	_entrada_terminal.placeholder_text = ""
	_entrada_terminal.add_theme_stylebox_override("normal", sb_vacio)
	_entrada_terminal.add_theme_stylebox_override("focus", sb_vacio)
	_entrada_terminal.add_theme_stylebox_override("read_only", sb_vacio)
	_entrada_terminal.add_theme_font_override("font", FUENTE_MONO)
	_entrada_terminal.add_theme_font_size_override("font_size", 12)
	_entrada_terminal.add_theme_color_override("font_color", Color(0.0, 0.0, 0.0, 0.0))
	_entrada_terminal.add_theme_color_override("font_selected_color", Color(0.0, 0.0, 0.0, 0.0))
	_entrada_terminal.add_theme_color_override("caret_color", Color(0.239, 0.682, 0.914, 1.0))
	_entrada_terminal.add_theme_color_override("selection_color", Color(0.239, 0.682, 0.914, 0.30))
	_entrada_terminal.text_submitted.connect(_on_terminal_text_submitted)
	_entrada_terminal.text_changed.connect(_on_terminal_text_changed)
	_entrada_terminal.gui_input.connect(_on_terminal_gui_input)
	input_stack.add_child(_entrada_terminal)


func _construir_ventana_explorador() -> void:
	var cont: VBoxContainer = _crear_ventana_os(
		"explorador",
		"Explorador de Archivos - ~/correo/",
		Rect2(224, 334, 512, 204),
		Vector2(340, 180),
		true
	)

	var cabecera_tabla: HBoxContainer = HBoxContainer.new()
	cabecera_tabla.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cabecera_tabla.add_theme_constant_override("separation", 8)
	cont.add_child(cabecera_tabla)

	var col_nom: Label = Label.new()
	col_nom.text = "Nombre"
	col_nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col_nom.add_theme_font_size_override("font_size", 11)
	col_nom.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
	cabecera_tabla.add_child(col_nom)

	var col_tam: Label = Label.new()
	col_tam.text = "Tamaño"
	col_tam.custom_minimum_size = Vector2(64, 0)
	col_tam.add_theme_font_size_override("font_size", 11)
	col_tam.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
	cabecera_tabla.add_child(col_tam)

	var col_est: Label = Label.new()
	col_est.text = "Estado"
	col_est.custom_minimum_size = Vector2(96, 0)
	col_est.add_theme_font_size_override("font_size", 11)
	col_est.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
	cabecera_tabla.add_child(col_est)

	cont.add_child(HSeparator.new())

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cont.add_child(scroll)

	_lista_explorador = VBoxContainer.new()
	_lista_explorador.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista_explorador.add_theme_constant_override("separation", 3)
	scroll.add_child(_lista_explorador)

	var pie: HBoxContainer = HBoxContainer.new()
	pie.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pie.add_theme_constant_override("separation", 6)
	cont.add_child(pie)

	_etiqueta_ruta_exp = Label.new()
	_etiqueta_ruta_exp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_etiqueta_ruta_exp.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_etiqueta_ruta_exp.add_theme_font_size_override("font_size", 11)
	_etiqueta_ruta_exp.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
	pie.add_child(_etiqueta_ruta_exp)

	var btn_home: Button = Button.new()
	btn_home.text = "Home"
	btn_home.icon = _cargar_icono("res://assets/icons/dolphin/folder_home.svg")
	btn_home.expand_icon = true
	_estilizar_boton_sistema(btn_home, COLOR_VENTANA_BORDE, 11)
	btn_home.pressed.connect(func() -> void: _abrir_carpeta_en_explorador(IncidenteHospitalFSScript.RUTA_HOME))
	pie.add_child(btn_home)

	var btn_subir: Button = Button.new()
	btn_subir.text = "Subir"
	btn_subir.icon = _cargar_icono("res://assets/icons/dolphin/go-up.svg")
	btn_subir.expand_icon = true
	_estilizar_boton_sistema(btn_subir, COLOR_VENTANA_BORDE, 11)
	btn_subir.pressed.connect(_on_subir_explorador_pressed)
	pie.add_child(btn_subir)

	var btn_pap: Button = Button.new()
	btn_pap.text = "Papelera"
	btn_pap.icon = _cargar_icono("res://assets/icons/papelera.svg")
	btn_pap.expand_icon = true
	_estilizar_boton_sistema(btn_pap, COLOR_VENTANA_BORDE, 11)
	btn_pap.pressed.connect(func() -> void: _abrir_carpeta_en_explorador(IncidenteHospitalFSScript.RUTA_PAPELERA))
	pie.add_child(btn_pap)

	_boton_ocultos_exp = Button.new()
	_boton_ocultos_exp.text = "Ocultos"
	_estilizar_boton_sistema(_boton_ocultos_exp, COLOR_VENTANA_BORDE, 11)
	_boton_ocultos_exp.pressed.connect(_on_alternar_ocultos_pressed)
	pie.add_child(_boton_ocultos_exp)


func _on_subir_explorador_pressed() -> void:
	if _ruta_explorador != IncidenteHospitalFSScript.RUTA_HOME:
		var padre: String = _ruta_explorador.get_base_dir()
		if not padre.begins_with(IncidenteHospitalFSScript.RUTA_HOME):
			padre = IncidenteHospitalFSScript.RUTA_HOME
		_abrir_carpeta_en_explorador(padre)


func _on_alternar_ocultos_pressed() -> void:
	_mostrar_ocultos_explorador = not _mostrar_ocultos_explorador
	_boton_ocultos_exp.text = "Ocultos *" if _mostrar_ocultos_explorador else "Ocultos"
	_actualizar_explorador()
	_reproducir_sfx("tecleo")


func _construir_ventana_bloqueo() -> void:
	var cont: VBoxContainer = _crear_ventana_os(
		"bloqueo",
		"Desbloqueo Clínico // Validación de Token",
		Rect2(750, 56, 386, 360),
		Vector2(320, 280),
		true
	)

	var tarjeta_alerta: PanelContainer = PanelContainer.new()
	tarjeta_alerta.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.28, 0.09, 0.11, 0.94), COLOR_ROJO, 1, 6, 10, 7))
	cont.add_child(tarjeta_alerta)

	var h_estado_bloqueo: HBoxContainer = HBoxContainer.new()
	h_estado_bloqueo.add_theme_constant_override("separation", 6)
	tarjeta_alerta.add_child(h_estado_bloqueo)

	_ico_estado_bloqueo = _crear_icono_estado("res://assets/icons/ui/status_alert.svg", Vector2(16, 16))
	h_estado_bloqueo.add_child(_ico_estado_bloqueo)

	_lbl_estado_bloqueo = Label.new()
	_lbl_estado_bloqueo.text = "BLOQUEO ACTIVO — PHISHING EN ESTACIÓN UCI-04"
	_lbl_estado_bloqueo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_estado_bloqueo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_estado_bloqueo.add_theme_font_size_override("font_size", 11)
	_lbl_estado_bloqueo.add_theme_color_override("font_color", Color(1.0, 0.72, 0.72, 1.0))
	h_estado_bloqueo.add_child(_lbl_estado_bloqueo)

	var tarjeta_pista: PanelContainer = PanelContainer.new()
	tarjeta_pista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tarjeta_pista.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.055, 0.108, 0.135, 0.96), COLOR_VENTANA_BORDE, 1, 6, 10, 8))
	cont.add_child(tarjeta_pista)

	var lbl_pista: Label = Label.new()
	lbl_pista.text = "El phishing bloqueó la red médica.\nRevisa ~/correo/, ~/registros/ (incluidos ocultos) y ~/papelera/, decodifica el respaldo Base64 e ingresa el token recuperado."
	lbl_pista.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_pista.add_theme_font_size_override("font_size", 11)
	lbl_pista.add_theme_color_override("font_color", COLOR_TEXTO)
	tarjeta_pista.add_child(lbl_pista)

	_entrada_token = LineEdit.new()
	_entrada_token.placeholder_text = "[ Token de recuperación (ej. SL-UCI-...) ]"
	_estilizar_line_edit(_entrada_token)
	_entrada_token.text_submitted.connect(_al_validar_token_panel)
	cont.add_child(_entrada_token)

	_boton_validar_token = Button.new()
	_boton_validar_token.text = "Validar token y liberar hospital"
	_boton_validar_token.custom_minimum_size = Vector2(0, 32)
	_estilizar_boton_sistema(_boton_validar_token, COLOR_CIAN, 11)
	_boton_validar_token.pressed.connect(func() -> void: _al_validar_token_panel(_entrada_token.text))
	cont.add_child(_boton_validar_token)

	_caja_feedback_token = PanelContainer.new()
	_caja_feedback_token.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.055, 0.110, 0.135, 0.94), COLOR_VENTANA_BORDE, 1, 5, 10, 6))
	cont.add_child(_caja_feedback_token)

	var h_feedback: HBoxContainer = HBoxContainer.new()
	h_feedback.add_theme_constant_override("separation", 6)
	_caja_feedback_token.add_child(h_feedback)

	_ico_feedback_token = _crear_icono_estado("res://assets/icons/ui/status_info.svg", Vector2(14, 14))
	h_feedback.add_child(_ico_feedback_token)

	_lbl_feedback_token = Label.new()
	_lbl_feedback_token.text = "Pista: Usa base64 -d o decodificar sobre token_respaldo.b64."
	_lbl_feedback_token.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_feedback_token.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_feedback_token.add_theme_font_size_override("font_size", 11)
	_lbl_feedback_token.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
	h_feedback.add_child(_lbl_feedback_token)

	var nota: Label = Label.new()
	nota.text = "Validación local de token de recuperación"
	nota.add_theme_font_size_override("font_size", 11)
	nota.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
	cont.add_child(nota)


func _construir_ventana_visor() -> void:
	var cont: VBoxContainer = _crear_ventana_os(
		"visor",
		"Visor de Texto - lista_comandos.txt",
		Rect2(500, 32, 560, 400),
		Vector2(340, 220),
		false
	)

	_etiqueta_ruta_visor = Label.new()
	_etiqueta_ruta_visor.text = "~/escritorio/lista_comandos.txt"
	_etiqueta_ruta_visor.add_theme_font_size_override("font_size", 11)
	_etiqueta_ruta_visor.add_theme_color_override("font_color", COLOR_CIAN)
	cont.add_child(_etiqueta_ruta_visor)

	_texto_visor = RichTextLabel.new()
	_texto_visor.bbcode_enabled = false
	_texto_visor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_texto_visor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_texto_visor.selection_enabled = true
	_texto_visor.scroll_active = true
	_texto_visor.add_theme_stylebox_override("normal", _crear_stylebox(COLOR_CONSOLA_BG, COLOR_VENTANA_BORDE, 1, 5, 10, 8))
	_texto_visor.add_theme_font_size_override("normal_font_size", 11)
	_texto_visor.add_theme_color_override("default_color", COLOR_TEXTO)
	_texto_visor.add_theme_constant_override("line_separation", 3)
	cont.add_child(_texto_visor)


func _construir_overlay_intro() -> void:
	_panel_intro = Control.new()
	_panel_intro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panel_intro)

	var velo: ColorRect = ColorRect.new()
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.color = Color(0.02, 0.06, 0.08, 0.84)
	_panel_intro.add_child(velo)

	var centro: CenterContainer = CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel_intro.add_child(centro)

	var tarjeta: PanelContainer = PanelContainer.new()
	tarjeta.custom_minimum_size = Vector2(580, 0)
	tarjeta.add_theme_stylebox_override("panel", _crear_stylebox(COLOR_VENTANA_BG, COLOR_CIAN, 1, 10, 24, 20, true))
	centro.add_child(tarjeta)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	tarjeta.add_child(vbox)

	var tag: Label = Label.new()
	tag.text = "MED-OS 4.2 :: RESPUESTA CLÍNICA"
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_font_size_override("font_size", 11)
	tag.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
	vbox.add_child(tag)

	var titulo: Label = Label.new()
	titulo.text = "HOSPITAL SAN LUCAS — BLOQUEO POR PHISHING"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 17)
	titulo.add_theme_color_override("font_color", COLOR_CIAN)
	vbox.add_child(titulo)

	vbox.add_child(HSeparator.new())

	var cuerpo: Label = Label.new()
	cuerpo.text = "Tras abrir un correo de proveedor fraudulento, la estación UCI-04 quedó bloqueada.\n\nExplora ~/correo/, ~/registros/ (incluidos archivos ocultos) y ~/papelera/, abre lista_comandos.txt en el escritorio, decodifica el token oculto en Base64 (codificación reversible, no cifrado real) y valídalo para liberar la red clínica."
	cuerpo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cuerpo.add_theme_font_size_override("font_size", 12)
	cuerpo.add_theme_color_override("font_color", COLOR_TEXTO)
	vbox.add_child(cuerpo)

	var fila_botones: HBoxContainer = HBoxContainer.new()
	fila_botones.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_botones.add_theme_constant_override("separation", 14)
	vbox.add_child(fila_botones)

	var btn_iniciar: Button = Button.new()
	btn_iniciar.custom_minimum_size = Vector2(210, 38)
	btn_iniciar.text = "INICIAR RECUPERACIÓN"
	_estilizar_boton_sistema(btn_iniciar, COLOR_VERDE, 12)
	btn_iniciar.pressed.connect(_al_iniciar_incidente)
	fila_botones.add_child(btn_iniciar)

	var btn_salir: Button = Button.new()
	btn_salir.custom_minimum_size = Vector2(180, 38)
	btn_salir.text = "VOLVER A INCIDENTES"
	_estilizar_boton_sistema(btn_salir, COLOR_VENTANA_BORDE, 12)
	btn_salir.pressed.connect(_on_volver_incidentes_pressed)
	fila_botones.add_child(btn_salir)

	btn_iniciar.grab_focus()


func _construir_overlay_exito() -> void:
	_panel_exito = Control.new()
	_panel_exito.visible = false
	_panel_exito.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panel_exito)

	var velo: ColorRect = ColorRect.new()
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.color = Color(0.02, 0.07, 0.08, 0.84)
	_panel_exito.add_child(velo)

	var centro: CenterContainer = CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel_exito.add_child(centro)

	var tarjeta: PanelContainer = PanelContainer.new()
	tarjeta.custom_minimum_size = Vector2(520, 0)
	tarjeta.add_theme_stylebox_override("panel", _crear_stylebox(COLOR_VENTANA_BG, COLOR_VERDE, 2, 10, 24, 20, true))
	centro.add_child(tarjeta)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	tarjeta.add_child(vbox)

	var tag_exito: Label = Label.new()
	tag_exito.text = "INCIDENTE RESUELTO // MED-OS 4.2"
	tag_exito.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag_exito.add_theme_font_size_override("font_size", 11)
	tag_exito.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
	vbox.add_child(tag_exito)

	var titulo: Label = Label.new()
	titulo.text = "RED HOSPITALARIA SAN LUCAS RESTAURADA"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 17)
	titulo.add_theme_color_override("font_color", COLOR_VERDE)
	vbox.add_child(titulo)

	vbox.add_child(HSeparator.new())

	var desc: Label = Label.new()
	desc.text = "El token clínico fue verificado correctamente. Las estaciones de UCI, farmacia y monitoreo regresan a operación normal en Hospital San Lucas.\n\n[Nota de inteligencia] Los encabezados del señuelo comparten patrón de infraestructura observado en incidentes de Corporación Elysium / Proyecto Quimera."
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", 12)
	desc.add_theme_color_override("font_color", COLOR_TEXTO)
	vbox.add_child(desc)

	var fila: HBoxContainer = HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 14)
	vbox.add_child(fila)

	var btn_seguir: Button = Button.new()
	btn_seguir.custom_minimum_size = Vector2(180, 38)
	btn_seguir.text = "SEGUIR EN ESCRITORIO"
	_estilizar_boton_sistema(btn_seguir, COLOR_CIAN, 12)
	btn_seguir.pressed.connect(func() -> void:
		_panel_exito.visible = false
		_reproducir_sfx("tecleo")
		_enfocar_entrada_terminal()
	)
	fila.add_child(btn_seguir)

	var btn_volver: Button = Button.new()
	btn_volver.custom_minimum_size = Vector2(168, 38)
	btn_volver.text = "VOLVER A INCIDENTES"
	_estilizar_boton_sistema(btn_volver, COLOR_TEXTO_SUAVE, 11)
	btn_volver.pressed.connect(_on_volver_incidentes_pressed)
	fila.add_child(btn_volver)

	var btn_sig: Button = Button.new()
	btn_sig.custom_minimum_size = Vector2(176, 38)
	btn_sig.text = "SIGUIENTE INCIDENTE"
	_estilizar_boton_sistema(btn_sig, COLOR_VERDE, 11)
	btn_sig.pressed.connect(func() -> void:
		if _transicion_en_curso:
			return
		_transicion_en_curso = true
		_reproducir_sfx("tecleo")
		get_tree().change_scene_to_file("res://scenes/incidente_empresa.tscn")
	)
	fila.add_child(btn_sig)


func _unhandled_input(event: InputEvent) -> void:
	if _transicion_en_curso:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if is_instance_valid(_panel_exito) and _panel_exito.visible:
			_panel_exito.visible = false
			_enfocar_entrada_terminal()
		elif is_instance_valid(_panel_intro) and _panel_intro.visible:
			_on_volver_incidentes_pressed()
		else:
			_on_volver_incidentes_pressed()


func _al_iniciar_incidente() -> void:
	if is_instance_valid(_panel_intro):
		_panel_intro.visible = false
	_reproducir_sfx("correo")
	_enfocar_entrada_terminal()


func _imprimir_bienvenida_terminal() -> void:
	if not is_instance_valid(_salida_terminal):
		return
	_salida_terminal.clear()
	_salida_terminal.append_text("[color=#67d9ea]MED-OS 4.2 Terminal Clínica - Estación UCI-04 (Hospital San Lucas)[/color]\n")
	_salida_terminal.append_text("[color=#8bb4be]Usa [b]help[/b], [b]ls[/b], [b]grep[/b], [b]base64 -d[/b] y [b]validar <token>[/b]. Consulta [b]lista_comandos.txt[/b] en el escritorio.[/color]\n\n")


func _abrir_archivo_en_visor(ruta_raw: String, expandir_visor: bool) -> void:
	var lectura: Dictionary = _fs.leer_archivo(ruta_raw)
	if not bool(lectura.get("ok", false)):
		return
	var ruta_corta: String = _fs.obtener_ruta_corta(str(lectura["ruta"]))
	if is_instance_valid(_etiqueta_ruta_visor):
		_etiqueta_ruta_visor.text = ruta_corta
	if is_instance_valid(_texto_visor):
		_texto_visor.text = str(lectura["contenido"])
	if _ventanas.has("visor"):
		_ventanas["visor"]["titulo"] = "Visor de Texto - " + ruta_corta.get_file()
		_refrescar_cabecera_ventana("visor")
	if expandir_visor:
		_mostrar_ventana("visor", true)


func _actualizar_explorador() -> void:
	if not is_instance_valid(_lista_explorador):
		return
	var ruta_corta: String = _fs.obtener_ruta_corta(_ruta_explorador)
	if is_instance_valid(_etiqueta_ruta_exp):
		_etiqueta_ruta_exp.text = "Carpeta: %s/" % ruta_corta if ruta_corta != "~" else "Carpeta: ~/"
	if _ventanas.has("explorador"):
		_ventanas["explorador"]["titulo"] = "Explorador de Archivos - %s/" % ruta_corta
		_refrescar_cabecera_ventana("explorador")

	for hijo: Node in _lista_explorador.get_children():
		hijo.queue_free()

	var listado: Dictionary = _fs.listar_directorio(_ruta_explorador, _mostrar_ocultos_explorador)
	if not bool(listado.get("ok", false)):
		_ruta_explorador = IncidenteHospitalFSScript.RUTA_HOME
		listado = _fs.listar_directorio(_ruta_explorador, _mostrar_ocultos_explorador)

	var raw_dirs: Variant = listado.get("directorios", [])
	var raw_files: Variant = listado.get("archivos", [])
	var hay_elementos: bool = false

	if raw_dirs is Array:
		for d_var: Variant in raw_dirs:
			hay_elementos = true
			var d: String = str(d_var)
			var ruta_sub: String = _ruta_explorador + "/" + d
			var icono_d: String = "papelera" if d == "papelera" else "carpeta"
			_agregar_fila_explorador(icono_d, "[DIR] " + d + "/", "-", "CARPETA", COLOR_CIAN, func() -> void:
				_abrir_carpeta_en_explorador(ruta_sub)
			)

	if raw_files is Array:
		for f_var: Variant in raw_files:
			hay_elementos = true
			var f: String = str(f_var)
			var ruta_f: String = _ruta_explorador + "/" + f
			var lectura: Dictionary = _fs.leer_archivo(ruta_f)
			var bytes_len: int = str(lectura.get("contenido", "")).length()
			var tam_txt: String = "%d B" % bytes_len
			var estado_txt: String = "TEXTO"
			var estado_col: Color = COLOR_TEXTO_SUAVE

			if f == "factura_proveedor.eml":
				estado_txt = "CORREO"
				estado_col = COLOR_TEXTO_SUAVE
			elif f.ends_with(".b64"):
				estado_txt = "DATOS"
				estado_col = COLOR_TEXTO_SUAVE
			elif f.begins_with("."):
				estado_txt = "OCULTO"
				estado_col = COLOR_CIAN

			_agregar_fila_explorador("documento", "[ARCH] " + f, tam_txt, estado_txt, estado_col, func() -> void:
				_reproducir_sfx("tecleo")
				_abrir_archivo_en_visor(ruta_f, true)
			)

	if not hay_elementos:
		var vacio: Label = Label.new()
		vacio.text = "(Carpeta vacía)"
		vacio.add_theme_font_size_override("font_size", 11)
		vacio.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
		_lista_explorador.add_child(vacio)


func _agregar_fila_explorador(
	tipo_ico: String,
	nombre_txt: String,
	tam_txt: String,
	estado_txt: String,
	estado_col: Color,
	accion: Callable
) -> void:
	var btn: Button = Button.new()
	btn.custom_minimum_size = Vector2(0, 26)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_stylebox_override("normal", _crear_stylebox(Color(0.055, 0.105, 0.132, 0.72), Color(0, 0, 0, 0), 0, 4, 6, 2))
	btn.add_theme_stylebox_override("hover", _crear_stylebox(Color(0.14, 0.27, 0.34, 0.92), Color(0.32, 0.78, 0.86, 0.6), 1, 4, 6, 2))
	btn.add_theme_stylebox_override("pressed", _crear_stylebox(Color(0.18, 0.34, 0.42, 1.0), COLOR_CIAN, 1, 4, 6, 2))
	btn.pressed.connect(accion)

	var fila: HBoxContainer = HBoxContainer.new()
	fila.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fila.add_theme_constant_override("separation", 6)
	fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(fila)

	var cen: CenterContainer = CenterContainer.new()
	cen.custom_minimum_size = Vector2(20, 20)
	cen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cen.add_child(IconoVectorHospitalOS.new(tipo_ico, Vector2(16, 15)))
	fila.add_child(cen)

	var lbl_n: Label = Label.new()
	lbl_n.text = nombre_txt
	lbl_n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_n.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	lbl_n.add_theme_font_size_override("font_size", 11)
	lbl_n.add_theme_color_override("font_color", COLOR_CIAN if tipo_ico != "documento" else COLOR_TEXTO)
	lbl_n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_child(lbl_n)

	var lbl_t: Label = Label.new()
	lbl_t.text = tam_txt
	lbl_t.custom_minimum_size = Vector2(56, 0)
	lbl_t.add_theme_font_size_override("font_size", 11)
	lbl_t.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
	lbl_t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_child(lbl_t)

	var lbl_e: Label = Label.new()
	lbl_e.text = estado_txt
	lbl_e.custom_minimum_size = Vector2(90, 0)
	lbl_e.add_theme_font_size_override("font_size", 11)
	lbl_e.add_theme_color_override("font_color", estado_col)
	lbl_e.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_child(lbl_e)

	_lista_explorador.add_child(btn)


func _formatear_prompt_fish_top_bbcode() -> String:
	var ruta_p: String = _fs.obtener_ruta_corta()
	return "[color=#3daee9]╭─[/color] [color=#22d3a6]%s[/color][color=#64748b]@[/color][color=#8aa6b8]%s[/color] [color=#64748b]in[/color] [color=#f5b971]%s[/color]" % [
		"medico",
		"sanlucas",
		ruta_p.replace("[", "[lb]")
	]


func _formatear_prompt_fish_bbcode() -> String:
	return "[color=#3daee9]╰─[/color] [color=#22d3a6]λ[/color] "


func _actualizar_prompt_terminal() -> void:
	if is_instance_valid(_lbl_prompt_top):
		_lbl_prompt_top.text = _formatear_prompt_fish_top_bbcode()
	if is_instance_valid(_lbl_prompt):
		_lbl_prompt.text = _formatear_prompt_fish_bbcode()


func _on_terminal_text_changed(_nuevo: String) -> void:
	_actualizar_overlay_fish()


func _actualizar_overlay_fish() -> void:
	if not is_instance_valid(_entrada_terminal) or not is_instance_valid(_overlay_fish) or _fish == null:
		return
	var txt: String = _entrada_terminal.text
	if txt.is_empty():
		_sugerencia_actual = ""
		_overlay_fish.text = ""
		return
	_sugerencia_actual = _fish.buscar_sugerencia(txt, _historial_comandos)
	_overlay_fish.text = _fish.formatear_bbcode_linea(txt, _sugerencia_actual)


func _on_terminal_text_submitted(texto: String) -> void:
	var limpio: String = texto.strip_edges()
	if is_instance_valid(_entrada_terminal):
		_entrada_terminal.clear()
	_sugerencia_actual = ""
	if is_instance_valid(_overlay_fish):
		_overlay_fish.text = ""
	if limpio.is_empty():
		_enfocar_entrada_terminal()
		return
	if _historial_comandos.is_empty() or _historial_comandos[_historial_comandos.size() - 1] != limpio:
		_historial_comandos.append(limpio)
	_indice_historial = _historial_comandos.size()
	_ejecutar_linea_terminal(limpio)
	_enfocar_entrada_terminal()


func _enfocar_entrada_terminal() -> void:
	if not is_instance_valid(_entrada_terminal) or not _entrada_terminal.editable or not _entrada_terminal.is_visible_in_tree():
		return
	if get_tree() != null and get_tree().paused:
		return
	if is_instance_valid(_panel_intro) and _panel_intro.visible:
		return
	if is_instance_valid(_panel_exito) and _panel_exito.visible:
		return
	if _ventanas.has("terminal"):
		var info: Dictionary = _ventanas["terminal"]
		var root_v: Control = info["root"]
		if not root_v.visible or not bool(info["expandida"]):
			return
	_entrada_terminal.call_deferred("grab_focus")


func _on_terminal_gui_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event: InputEventKey = event as InputEventKey
	if not key_event.pressed:
		return
	if key_event.keycode == KEY_TAB:
		var comp: Dictionary = _fs.autocompletar(_entrada_terminal.text, _entrada_terminal.caret_column)
		if bool(comp.get("modificado", false)):
			_entrada_terminal.text = str(comp["nuevo_texto"])
			_entrada_terminal.caret_column = int(comp["nuevo_caret"])
		elif bool(comp.get("mostrar_sugerencias", false)) and is_instance_valid(_salida_terminal):
			var sugs: Array = comp.get("sugerencias", [])
			if not sugs.is_empty():
				_salida_terminal.append_text("[color=#7ee7ff]%s[/color]\n" % "  ".join(PackedStringArray(sugs)))
		_actualizar_overlay_fish()
		get_viewport().set_input_as_handled()
		return
	if (key_event.keycode == KEY_RIGHT or key_event.keycode == KEY_END) and not _sugerencia_actual.is_empty():
		if _entrada_terminal.caret_column >= _entrada_terminal.text.length() and not key_event.shift_pressed:
			_entrada_terminal.text += _sugerencia_actual
			_entrada_terminal.caret_column = _entrada_terminal.text.length()
			_sugerencia_actual = ""
			_actualizar_overlay_fish()
			_fs.reiniciar_autocompletado()
			get_viewport().set_input_as_handled()
			return
	if key_event.keycode != KEY_UP and key_event.keycode != KEY_DOWN:
		_fs.reiniciar_autocompletado()
		return
	if _historial_comandos.is_empty():
		return
	if key_event.keycode == KEY_UP:
		_indice_historial = maxi(_indice_historial - 1, 0)
		_entrada_terminal.text = _historial_comandos[_indice_historial]
		_entrada_terminal.caret_column = _entrada_terminal.text.length()
		_actualizar_overlay_fish()
		get_viewport().set_input_as_handled()
	elif key_event.keycode == KEY_DOWN:
		_indice_historial = mini(_indice_historial + 1, _historial_comandos.size())
		_entrada_terminal.text = "" if _indice_historial >= _historial_comandos.size() else _historial_comandos[_indice_historial]
		_entrada_terminal.caret_column = _entrada_terminal.text.length()
		_actualizar_overlay_fish()
		get_viewport().set_input_as_handled()


func _ejecutar_linea_terminal(linea: String) -> void:
	if is_instance_valid(_salida_terminal):
		var cmd_echo: String = _fish.formatear_bbcode_linea(linea, "") if (_fish != null and not linea.is_empty()) else linea.replace("[", "[lb]")
		_salida_terminal.append_text("%s\n%s%s\n" % [
			_formatear_prompt_fish_top_bbcode(),
			_formatear_prompt_fish_bbcode(),
			cmd_echo
		])

	var res: Dictionary = _fs.ejecutar_comando(linea)
	if bool(res.get("limpiar", false)) and is_instance_valid(_salida_terminal):
		_salida_terminal.clear()
	else:
		var salida: String = str(res.get("salida", ""))
		if not salida.is_empty() and is_instance_valid(_salida_terminal):
			_salida_terminal.append_text(salida + "\n")

	_actualizar_prompt_terminal()

	var audio: String = str(res.get("audio", ""))
	if not audio.is_empty():
		_reproducir_sfx(audio)

	var abrir_ruta: String = str(res.get("abrir_archivo", ""))
	if not abrir_ruta.is_empty():
		_abrir_archivo_en_visor(abrir_ruta, true)

	if bool(res.get("fs_cambiado", false)):
		var limpio_lower: String = linea.strip_edges().to_lower()
		if limpio_lower == "cd" or limpio_lower.begins_with("cd "):
			_ruta_explorador = _fs.ruta_actual
		_actualizar_explorador()

	if bool(res.get("token_valido", false)):
		_mostrar_feedback_token("Token válido. Red hospitalaria restaurada.", true)
		_marcar_incidente_completado()


func _limpiar_bbcode(texto: String) -> String:
	var re: RegEx = RegEx.new()
	re.compile("\\[/?(color|b|i|u|code|url)[^\\]]*\\]")
	return re.sub(texto, "", true).replace("[lb]", "[").strip_edges()


func _al_validar_token_panel(token_raw: String) -> void:
	if _incidente_completado:
		return
	var token: String = token_raw.strip_edges()
	if token.is_empty():
		_mostrar_feedback_token("Ingresa un token de recuperación antes de validar.", false)
		_reproducir_sfx("error")
		return

	var res: Dictionary = _fs.ejecutar_comando("validar " + token)
	var audio_tag: String = str(res.get("audio", "tecleo"))
	if not audio_tag.is_empty():
		_reproducir_sfx(audio_tag)

	if bool(res.get("token_valido", false)):
		_mostrar_feedback_token("Token válido. Red hospitalaria restaurada.", true)
		_marcar_incidente_completado()
	else:
		var msg_real: String = _limpiar_bbcode(str(res.get("salida", "")))
		if msg_real.is_empty():
			msg_real = "Error: Token inválido o incompleto. Revisa los archivos y papelera."
		_mostrar_feedback_token(msg_real, false)


func _mostrar_feedback_token(texto: String, es_exito: bool) -> void:
	if not is_instance_valid(_lbl_feedback_token) or not is_instance_valid(_caja_feedback_token):
		return
	_lbl_feedback_token.text = texto
	if is_instance_valid(_ico_feedback_token):
		_ico_feedback_token.texture = _cargar_icono("res://assets/icons/ui/status_ok.svg" if es_exito else "res://assets/icons/ui/status_alert.svg")
	if es_exito:
		_caja_feedback_token.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.06, 0.22, 0.16, 0.95), COLOR_VERDE, 1, 5, 10, 6))
		_lbl_feedback_token.add_theme_color_override("font_color", COLOR_VERDE)
	else:
		_caja_feedback_token.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.30, 0.10, 0.12, 0.95), COLOR_ROJO, 1, 5, 10, 6))
		_lbl_feedback_token.add_theme_color_override("font_color", Color(1.0, 0.72, 0.72, 1.0))


func _marcar_incidente_completado() -> void:
	if _incidente_completado:
		return
	_incidente_completado = true
	if is_instance_valid(_panel_estado_barra):
		_panel_estado_barra.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.08, 0.25, 0.16, 0.95), COLOR_VERDE, 1, 4, 8, 2))
	if is_instance_valid(_ico_estado_barra):
		_ico_estado_barra.texture = _cargar_icono("res://assets/icons/ui/status_ok.svg")
	if is_instance_valid(_etiqueta_estado_barra):
		_etiqueta_estado_barra.text = "HOSPITAL RESTAURADO"
		_etiqueta_estado_barra.add_theme_color_override("font_color", COLOR_VERDE)
	if is_instance_valid(_ico_estado_bloqueo):
		_ico_estado_bloqueo.texture = _cargar_icono("res://assets/icons/ui/status_ok.svg")
	if is_instance_valid(_lbl_estado_bloqueo):
		_lbl_estado_bloqueo.text = "RED HOSPITALARIA EN LÍNEA · UCI RESTAURADA"
		_lbl_estado_bloqueo.add_theme_color_override("font_color", COLOR_VERDE)
	if is_instance_valid(_entrada_token):
		_entrada_token.editable = false
	if is_instance_valid(_boton_validar_token):
		_boton_validar_token.disabled = true
		_boton_validar_token.text = "Red restaurada"

	var gestor: Node = get_node_or_null("/root/GestorProgreso")
	if gestor != null and gestor.has_method("completar_incidente"):
		gestor.completar_incidente("incidente_01")

	if is_instance_valid(_panel_exito):
		_panel_exito.visible = true
		_panel_exito.move_to_front()


func _on_volver_incidentes_pressed() -> void:
	if _transicion_en_curso:
		return
	_transicion_en_curso = true
	_reproducir_sfx("tecleo")
	get_tree().change_scene_to_file(ESCENA_SELECTOR_INCIDENTES)
