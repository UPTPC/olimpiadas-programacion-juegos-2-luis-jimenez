# Proyecto Quimera - Sistema de Analisis Forense
# Copyright (C) 2026 Luis Jimenez
# Licencia: GNU GPL v3.0 (ver LICENSE)

extends Control

const ESCENA_SELECTOR_INCIDENTES: String = "res://scenes/selector_incidentes.tscn"
const IncidenteAeroespacialFSScript = preload("res://scripts/incidente_aeroespacial_fs.gd")
const FishInputHelperScript: GDScript = preload("res://scripts/fish_input_helper.gd")
const FUENTE_MONO: FontFile = preload("res://assets/fonts/JetBrainsMono-VariableFont_wght.ttf")

const COLOR_COSMOS: Color = Color(0.035, 0.043, 0.086, 1.0)
const COLOR_PANEL: Color = Color(0.067, 0.082, 0.157, 0.96)
const COLOR_PANEL_INT: Color = Color(0.027, 0.035, 0.071, 0.98)
const COLOR_CABECERA: Color = Color(0.102, 0.125, 0.231, 0.98)
const COLOR_BORDE: Color = Color(0.26, 0.34, 0.56, 0.36)
const COLOR_CIAN: Color = Color(0.400, 0.890, 1.000, 1.0)
const COLOR_VIOLETA: Color = Color(0.655, 0.545, 0.980, 1.0)
const COLOR_VERDE: Color = Color(0.204, 0.827, 0.600, 1.0)
const COLOR_AMBAR: Color = Color(0.984, 0.749, 0.141, 1.0)
const COLOR_CORAL: Color = Color(0.984, 0.443, 0.522, 1.0)
const COLOR_TEXTO: Color = Color(0.918, 0.945, 0.992, 1.0)
const COLOR_TEXTO_SUAVE: Color = Color(0.588, 0.655, 0.812, 1.0)
const COLOR_BTN_BG: Color = Color(0.114, 0.145, 0.263, 0.98)


class FondoAeroespacialOS extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 10.0 or h <= 10.0:
			return

		# Estrellas tenues deterministicas
		var estrellas: Array[Vector3] = [
			Vector3(0.06, 0.12, 1.2), Vector3(0.14, 0.28, 1.0), Vector3(0.22, 0.08, 1.5),
			Vector3(0.31, 0.42, 1.0), Vector3(0.39, 0.18, 1.2), Vector3(0.48, 0.09, 1.0),
			Vector3(0.57, 0.26, 1.4), Vector3(0.66, 0.11, 1.0), Vector3(0.74, 0.31, 1.3),
			Vector3(0.83, 0.14, 1.2), Vector3(0.92, 0.24, 1.5), Vector3(0.09, 0.62, 1.1),
			Vector3(0.19, 0.84, 1.4), Vector3(0.28, 0.72, 1.0), Vector3(0.41, 0.90, 1.2),
			Vector3(0.55, 0.78, 1.0), Vector3(0.69, 0.86, 1.3), Vector3(0.79, 0.66, 1.0),
			Vector3(0.89, 0.80, 1.4), Vector3(0.95, 0.54, 1.1),
		]
		for e: Vector3 in estrellas:
			draw_circle(Vector2(w * e.x, h * e.y), e.z, Color(0.75, 0.88, 1.0, 0.24))

		# Anillos polares de azimut y arcos orbitales
		var c: Vector2 = Vector2(w * 0.5, h * 0.5)
		draw_arc(c, minf(w, h) * 0.40, 0.0, TAU, 64, Color(0.40, 0.89, 1.0, 0.08), 1.2, true)
		draw_arc(c, minf(w, h) * 0.27, 0.0, TAU, 48, Color(0.65, 0.55, 0.98, 0.09), 1.0, true)
		draw_arc(c + Vector2(0.0, 90.0), w * 0.52, PI * 1.10, PI * 1.90, 64, Color(0.40, 0.89, 1.0, 0.11), 1.5, true)
		draw_arc(c + Vector2(0.0, -90.0), w * 0.46, PI * 0.12, PI * 0.88, 64, Color(0.65, 0.55, 0.98, 0.10), 1.3, true)

		var fuente: Font = ThemeDB.fallback_font
		if fuente != null:
			draw_string(
				fuente,
				Vector2(c.x - 240.0, c.y + 6.0),
				"CONTROL DE MISIÓN ORBITAL — SAT-ANDES 4",
				HORIZONTAL_ALIGNMENT_CENTER,
				480.0,
				15,
				Color(0.55, 0.85, 1.0, 0.16)
			)
			draw_string(
				fuente,
				Vector2(c.x - 220.0, c.y + 24.0),
				"ORBIT-CTRL 6.0 · ESTACIÓN TERRENA T-09",
				HORIZONTAL_ALIGNMENT_CENTER,
				440.0,
				11,
				Color(0.65, 0.55, 0.98, 0.18)
			)


class RadarAzimutOrbital extends Control:
	var estado: Dictionary = {}

	func actualizar(nuevo: Dictionary) -> void:
		estado = nuevo
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 24.0 or h <= 24.0:
			return

		draw_rect(Rect2(0.0, 0.0, w, h), Color(0.025, 0.032, 0.068, 1.0), true)
		draw_rect(Rect2(0.0, 0.0, w, h), Color(0.26, 0.34, 0.56, 0.85), false, 1.0)

		var az_act: float = float(estado.get("azimut_actual", 214.0))
		var az_obj: float = float(estado.get("azimut_objetivo", 142.5))
		var az_ok: bool = bool(estado.get("azimut_alineado", false))
		var sync_ok: bool = bool(estado.get("enlace_resincronizado", false))
		var senal: int = int(estado.get("senal_pct", 0))

		var r: float = minf(w * 0.34, h * 0.41)
		var c: Vector2 = Vector2(r + 34.0, h * 0.5)

		# Anillos concentricos y ejes cardinales
		for f: float in [0.35, 0.68, 1.0]:
			draw_arc(c, r * f, 0.0, TAU, 48, Color(0.32, 0.52, 0.78, 0.35), 1.0, true)
		draw_line(c + Vector2(-r, 0.0), c + Vector2(r, 0.0), Color(0.32, 0.52, 0.78, 0.25), 1.0)
		draw_line(c + Vector2(0.0, -r), c + Vector2(0.0, r), Color(0.32, 0.52, 0.78, 0.25), 1.0)

		var fuente: Font = ThemeDB.fallback_font
		if fuente != null:
			draw_string(fuente, c + Vector2(-6.0, -r - 4.0), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.60, 0.78, 0.96, 0.85))
			draw_string(fuente, c + Vector2(-5.0, r + 11.0), "S", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.60, 0.78, 0.96, 0.85))
			draw_string(fuente, c + Vector2(r + 4.0, 3.0), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.60, 0.78, 0.96, 0.85))
			draw_string(fuente, c + Vector2(-r - 12.0, 3.0), "W", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.60, 0.78, 0.96, 0.85))

		# Vector objetivo (verde)
		var rad_obj: float = deg_to_rad(az_obj - 90.0)
		var p_obj: Vector2 = c + Vector2(cos(rad_obj), sin(rad_obj)) * r
		draw_line(c, p_obj, Color(0.20, 0.83, 0.60, 0.65), 1.8)
		draw_circle(p_obj, 4.0, Color(0.20, 0.83, 0.60, 1.0))

		# Vector antena actual
		var col_ant: Color = Color(0.20, 0.83, 0.60, 1.0) if sync_ok else (Color(0.98, 0.75, 0.14, 1.0) if az_ok else Color(0.98, 0.44, 0.52, 1.0))
		var rad_act: float = deg_to_rad(az_act - 90.0)
		var p_act: Vector2 = c + Vector2(cos(rad_act), sin(rad_act)) * (r * 0.92)
		draw_line(c, p_act, col_ant, 2.8)
		draw_circle(p_act, 4.5, col_ant)
		draw_circle(c, 3.0, Color(0.40, 0.89, 1.0, 1.0))

		# Panel lateral derecho: barra de potencia RF y leyenda
		var x_info: float = c.x + r + 32.0
		var w_info: float = maxf(80.0, w - x_info - 16.0)
		if fuente != null:
			draw_string(fuente, Vector2(x_info, 22.0), "POTENCIA DE PORTADORA RF", HORIZONTAL_ALIGNMENT_LEFT, w_info, 11, Color(0.65, 0.76, 0.94, 1.0))
			var col_rf: Color = Color(0.20, 0.83, 0.60, 1.0) if senal >= 85 else (Color(0.98, 0.75, 0.14, 1.0) if senal >= 55 else Color(0.98, 0.44, 0.52, 1.0))
			draw_rect(Rect2(x_info, 30.0, w_info, 16.0), Color(0.08, 0.10, 0.20, 1.0), true)
			draw_rect(Rect2(x_info, 30.0, w_info * clampf(float(senal) / 100.0, 0.0, 1.0), 16.0), col_rf, true)
			draw_rect(Rect2(x_info, 30.0, w_info, 16.0), Color(0.32, 0.42, 0.66, 0.8), false, 1.0)
			var snr_db: float = float(estado.get("snr_db", (float(senal) / 100.0) * 30.0 - 6.0))
			draw_string(fuente, Vector2(x_info + 4.0, 42.0), "%+.1f dB SNR" % snr_db, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.04, 0.06, 0.12, 1.0) if senal > 45 else Color(0.95, 0.97, 1.0, 1.0))

			draw_string(fuente, Vector2(x_info, 66.0), "Objetivo SAT-ANDES 4: %.1f°" % az_obj, HORIZONTAL_ALIGNMENT_LEFT, w_info, 11, Color(0.20, 0.83, 0.60, 1.0))
			draw_string(fuente, Vector2(x_info, 84.0), "Antena T-09 actual:   %.1f°" % az_act, HORIZONTAL_ALIGNMENT_LEFT, w_info, 11, col_ant)
			var txt_sync: String = "ENLACE: ENGANCHADO" if sync_ok else ("ENLACE: LISTO PARA RESINC" if az_ok else "ENLACE: FUERA DE VENTANA")
			draw_string(fuente, Vector2(x_info, 104.0), txt_sync, HORIZONTAL_ALIGNMENT_LEFT, w_info, 11, col_ant)


class TiradorEsquinaOrbital extends Control:
	func _init() -> void:
		mouse_default_cursor_shape = Control.CURSOR_FDIAGSIZE
		queue_redraw()

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var col: Color = Color(0.40, 0.89, 1.0, 0.85)
		draw_line(Vector2(w - 4.0, h - 13.0), Vector2(w - 13.0, h - 4.0), col, 1.5)
		draw_line(Vector2(w - 4.0, h - 9.0), Vector2(w - 9.0, h - 4.0), col, 1.5)
		draw_line(Vector2(w - 4.0, h - 5.0), Vector2(w - 5.0, h - 4.0), col, 1.5)


@onready var audio_sfx: AudioStreamPlayer = %AudioSFX

var _fs: IncidenteAeroespacialFSScript = IncidenteAeroespacialFSScript.new()
var _sfx_tecleo: AudioStream = null
var _sfx_exito: AudioStream = null
var _sfx_error: AudioStream = null
var _sfx_correo: AudioStream = null

var _ventanas: Dictionary = {}
var _indicadores_barra: Dictionary = {}
var _historial_comandos: Array[String] = []
var _indice_historial: int = 0
var _ruta_explorador: String = IncidenteAeroespacialFSScript.RUTA_ORBITA
var _ruta_archivo_visor: String = IncidenteAeroespacialFSScript.RUTA_LOG_DERIVA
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

var _radar: RadarAzimutOrbital = null
var _lbl_metricas_az: Label = null
var _btn_resinc: Button = null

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

var _ico_check_spoof: TextureRect = null
var _lbl_check_spoof: Label = null
var _ico_check_efem: TextureRect = null
var _lbl_check_efem: Label = null
var _ico_check_sync: TextureRect = null
var _lbl_check_sync: Label = null
var _btn_verificar: Button = null
var _lbl_feedback_aud: Label = null

var _panel_intro: Control = null
var _panel_exito: Control = null


func _ready() -> void:
	_fish = FishInputHelperScript.new()
	_fish.registrar_comandos(IncidenteAeroespacialFSScript.COMANDOS_AUTOCOMPLETADO)
	_cargar_audio()
	_construir_interfaz()
	_actualizar_explorador()
	_abrir_archivo_en_visor(IncidenteAeroespacialFSScript.RUTA_LOG_DERIVA)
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
	radio: int = 5,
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
		sb.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
		sb.shadow_size = 12
		sb.shadow_offset = Vector2(0, 4)
	return sb


func _crear_sb_cabecera(expandida: bool) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = COLOR_CABECERA
	sb.border_color = COLOR_CIAN
	sb.border_width_bottom = 1 if expandida else 0
	sb.corner_radius_top_left = 5
	sb.corner_radius_top_right = 5
	sb.corner_radius_bottom_left = 0 if expandida else 5
	sb.corner_radius_bottom_right = 0 if expandida else 5
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	return sb


func _estilizar_boton(btn: Button, borde: Color = COLOR_BORDE, tam_f: int = 11, pad_x: int = 8, pad_y: int = 3) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_stylebox_override("normal", _crear_sb(COLOR_BTN_BG, borde, 1, 4, pad_x, pad_y))
	btn.add_theme_stylebox_override("hover", _crear_sb(Color(0.16, 0.21, 0.37, 1.0), COLOR_CIAN, 1, 4, pad_x, pad_y))
	btn.add_theme_stylebox_override("pressed", _crear_sb(Color(0.10, 0.25, 0.24, 1.0), COLOR_VERDE, 1, 4, pad_x, pad_y))
	btn.add_theme_stylebox_override("disabled", _crear_sb(Color(0.07, 0.09, 0.14, 0.72), Color(0.20, 0.25, 0.38, 0.45), 1, 4, pad_x, pad_y))
	btn.add_theme_font_size_override("font_size", tam_f)
	btn.add_theme_color_override("font_color", COLOR_TEXTO)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_disabled_color", Color(0.52, 0.58, 0.72, 0.8))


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
	btn.add_theme_stylebox_override("hover", _crear_sb(Color(1.0, 1.0, 1.0, 0.14), COLOR_CIAN, 1, 2, 2, 1))
	btn.add_theme_stylebox_override("pressed", _crear_sb(Color(1.0, 1.0, 1.0, 0.24), COLOR_VERDE, 1, 2, 2, 1))
	btn.add_theme_font_size_override("font_size", 11)
	btn.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)


func _construir_interfaz() -> void:
	var bg: ColorRect = ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = COLOR_COSMOS
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var raiz: VBoxContainer = VBoxContainer.new()
	raiz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	raiz.add_theme_constant_override("separation", 0)
	add_child(raiz)

	raiz.add_child(_construir_barra_superior())
	raiz.add_child(_construir_subbarra_paneles())

	_capa_trabajo = Control.new()
	_capa_trabajo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_capa_trabajo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_capa_trabajo.clip_contents = true
	_capa_trabajo.resized.connect(_on_capa_trabajo_resized)
	raiz.add_child(_capa_trabajo)

	_capa_trabajo.add_child(FondoAeroespacialOS.new())

	_construir_ventana_consola()
	_construir_ventana_explorador()
	_construir_ventana_azimut()
	_construir_ventana_auditoria()

	_construir_overlay_intro()
	_construir_overlay_exito()


func _construir_barra_superior() -> PanelContainer:
	var barra: PanelContainer = PanelContainer.new()
	barra.custom_minimum_size = Vector2(0, 36)
	var sb: StyleBoxFlat = _crear_sb(Color(0.055, 0.067, 0.133, 0.98), COLOR_VIOLETA, 0, 0, 12, 4)
	sb.border_width_bottom = 1
	barra.add_theme_stylebox_override("panel", sb)

	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	barra.add_child(h)

	var ico_sector: TextureRect = _crear_icono_estado("res://assets/icons/sectors/aeroespacial.svg", Vector2(22, 22))
	h.add_child(ico_sector)

	var marca: Label = Label.new()
	marca.text = "ORBIT-CTRL 6.0 | ESTACIÓN TERRENA T-09"
	marca.add_theme_font_size_override("font_size", 12)
	marca.add_theme_color_override("font_color", COLOR_CIAN)
	h.add_child(marca)

	_lbl_telemetria_sup = Label.new()
	_lbl_telemetria_sup.text = "AZIMUT: 214.0° (OBJ 142.5°) · SNR: +1.2 dB · DERIVA: ±71.5°"
	_lbl_telemetria_sup.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_telemetria_sup.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_telemetria_sup.add_theme_font_size_override("font_size", 11)
	_lbl_telemetria_sup.add_theme_color_override("font_color", COLOR_TEXTO)
	h.add_child(_lbl_telemetria_sup)

	_panel_estado_sup = PanelContainer.new()
	_panel_estado_sup.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_panel_estado_sup.add_theme_stylebox_override("panel", _crear_sb(Color(0.24, 0.08, 0.12, 0.95), COLOR_CORAL, 1, 3, 8, 2))
	h.add_child(_panel_estado_sup)

	var h_estado_sup: HBoxContainer = HBoxContainer.new()
	h_estado_sup.add_theme_constant_override("separation", 5)
	_panel_estado_sup.add_child(h_estado_sup)

	_ico_estado_sup = _crear_icono_estado("res://assets/icons/ui/status_alert.svg", Vector2(14, 14))
	h_estado_sup.add_child(_ico_estado_sup)

	_lbl_estado_sup = Label.new()
	_lbl_estado_sup.text = "SEÑAL COMPROMETIDA"
	_lbl_estado_sup.add_theme_font_size_override("font_size", 11)
	_lbl_estado_sup.add_theme_color_override("font_color", COLOR_CORAL)
	h_estado_sup.add_child(_lbl_estado_sup)

	var reloj: Label = Label.new()
	reloj.text = "UTC 02:14"
	reloj.add_theme_font_size_override("font_size", 11)
	reloj.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
	h.add_child(reloj)

	var btn_volver: Button = Button.new()
	btn_volver.text = "VOLVER A INCIDENTES"
	_estilizar_boton(btn_volver, COLOR_BORDE, 11, 10, 3)
	btn_volver.pressed.connect(_on_volver_incidentes_pressed)
	h.add_child(btn_volver)
	return barra


func _construir_subbarra_paneles() -> PanelContainer:
	var sub: PanelContainer = PanelContainer.new()
	sub.custom_minimum_size = Vector2(0, 28)
	var sb: StyleBoxFlat = _crear_sb(Color(0.043, 0.051, 0.102, 0.98), COLOR_BORDE, 0, 0, 10, 2)
	sb.border_width_bottom = 1
	sub.add_theme_stylebox_override("panel", sb)

	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	sub.add_child(h)

	_agregar_boton_subbarra(h, "consola", "[1] CONSOLA RF", func() -> void: _mostrar_ventana("consola", true); _enfocar_entrada_consola())
	_agregar_boton_subbarra(h, "explorador", "[2] EXPLORADOR / VISOR RF", func() -> void: _mostrar_ventana("explorador", true))
	_agregar_boton_subbarra(h, "azimut", "[3] PANEL AZIMUT / SEÑAL", func() -> void: _mostrar_ventana("azimut", true))
	_agregar_boton_subbarra(h, "auditoria", "[4] AUDITORÍA ORBITAL", func() -> void: _mostrar_ventana("auditoria", true))

	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(spacer)

	var btn_reorg: Button = Button.new()
	btn_reorg.text = "Reorganizar"
	_estilizar_boton(btn_reorg, COLOR_BORDE, 11, 8, 2)
	btn_reorg.pressed.connect(func() -> void: _reproducir_sfx("tecleo"); _ordenar_ventanas(true))
	h.add_child(btn_reorg)

	var btn_brief: Button = Button.new()
	btn_brief.text = "Briefing"
	_estilizar_boton(btn_brief, COLOR_VIOLETA, 11, 8, 2)
	btn_brief.pressed.connect(_on_abrir_briefing_pressed)
	h.add_child(btn_brief)
	return sub


func _agregar_boton_subbarra(contenedor: HBoxContainer, id: String, texto: String, accion: Callable) -> void:
	var btn: Button = Button.new()
	btn.text = texto
	_estilizar_boton(btn, COLOR_BORDE, 11, 10, 2)
	btn.pressed.connect(accion)
	contenedor.add_child(btn)

	var led: ColorRect = ColorRect.new()
	led.custom_minimum_size = Vector2(6, 14)
	led.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	led.color = COLOR_CIAN
	contenedor.add_child(led)
	_indicadores_barra[id] = led


func _on_abrir_briefing_pressed() -> void:
	_reproducir_sfx("tecleo")
	if is_instance_valid(_panel_intro):
		_panel_intro.visible = true
		_panel_intro.move_to_front()


func _actualizar_indicadores_barra() -> void:
	for id_v: Variant in ["consola", "explorador", "azimut", "auditoria"]:
		var id: String = str(id_v)
		if not _indicadores_barra.has(id) or not _ventanas.has(id):
			continue
		var led: ColorRect = _indicadores_barra[id]
		var info: Dictionary = _ventanas[id]
		var root_v: Control = info["root"]
		if not root_v.visible:
			led.color = Color(0.32, 0.38, 0.52, 0.35)
		elif bool(info["expandida"]):
			led.color = COLOR_CIAN
		else:
			led.color = COLOR_AMBAR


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
		if hijo is Control and not (hijo is FondoAeroespacialOS):
			var ctrl: Control = hijo as Control
			if ctrl.visible and ctrl.get_global_rect().has_point(pos_global):
				ctrl.move_to_front()
				return


func _crear_ventana_orbital(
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
	panel.add_theme_stylebox_override("panel", _crear_sb(COLOR_PANEL, COLOR_BORDE, 1, 5, 0, 0, true))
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
	lbl_tit.add_theme_color_override("font_color", COLOR_CIAN)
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

	var esq: TiradorEsquinaOrbital = TiradorEsquinaOrbital.new()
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
	_actualizar_indicadores_barra()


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
	_actualizar_indicadores_barra()
	_reproducir_sfx("tecleo")


func _cerrar_ventana(id: String) -> void:
	if not _ventanas.has(id):
		return
	(_ventanas[id]["root"] as Control).visible = false
	_reproducir_sfx("tecleo")
	_actualizar_indicadores_barra()


func _mostrar_ventana(id: String, expandir: bool = true) -> void:
	if not _ventanas.has(id):
		return
	var root_v: Control = _ventanas[id]["root"]
	root_v.visible = true
	root_v.move_to_front()
	if expandir:
		_establecer_expandida(id, true)
	_actualizar_indicadores_barra()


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
	var sx: float = area.x / 1152.0
	var sy: float = area.y / 584.0

	var rects: Dictionary = {
		"consola": Rect2(roundf(10.0 * sx), roundf(8.0 * sy), roundf(560.0 * sx), roundf(286.0 * sy)),
		"explorador": Rect2(roundf(10.0 * sx), roundf(304.0 * sy), roundf(560.0 * sx), roundf(270.0 * sy)),
		"azimut": Rect2(roundf(580.0 * sx), roundf(8.0 * sy), roundf(562.0 * sx), roundf(316.0 * sy)),
		"auditoria": Rect2(roundf(580.0 * sx), roundf(334.0 * sy), roundf(562.0 * sx), roundf(240.0 * sy)),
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
	_actualizar_indicadores_barra()


func _construir_ventana_consola() -> void:
	var cont: VBoxContainer = _crear_ventana_orbital(
		"consola",
		"Consola RF — vuelo@orbit-t09",
		Rect2(10, 8, 560, 286),
		Vector2(380, 210)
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
	var cont: VBoxContainer = _crear_ventana_orbital(
		"explorador",
		"Explorador y Visor RF — ~/orbita/",
		Rect2(10, 304, 560, 270),
		Vector2(380, 210)
	)

	var nav: HBoxContainer = HBoxContainer.new()
	nav.add_theme_constant_override("separation", 4)
	cont.add_child(nav)

	var accesos: Array[Dictionary] = [
		{"txt": "~", "ruta": IncidenteAeroespacialFSScript.RUTA_HOME},
		{"txt": "orbita", "ruta": IncidenteAeroespacialFSScript.RUTA_ORBITA},
		{"txt": "efemerides", "ruta": IncidenteAeroespacialFSScript.RUTA_EFEMERIDES},
		{"txt": "telemetria_rf", "ruta": IncidenteAeroespacialFSScript.RUTA_TELEMETRIA_RF},
		{"txt": "respaldos", "ruta": IncidenteAeroespacialFSScript.RUTA_RESPALDOS},
		{"txt": "papelera", "ruta": IncidenteAeroespacialFSScript.RUTA_PAPELERA},
	]
	for acc: Dictionary in accesos:
		var b: Button = Button.new()
		b.text = str(acc["txt"])
		_estilizar_boton(b, COLOR_BORDE, 11, 6, 2)
		var ruta_acc: String = str(acc["ruta"])
		b.pressed.connect(func() -> void: _abrir_carpeta_en_explorador(ruta_acc))
		nav.add_child(b)

	_btn_ocultos = Button.new()
	_btn_ocultos.text = "Ocultos"
	_estilizar_boton(_btn_ocultos, COLOR_BORDE, 11, 6, 2)
	_btn_ocultos.pressed.connect(_on_toggle_ocultos)
	nav.add_child(_btn_ocultos)

	_lbl_ruta_exp = Label.new()
	_lbl_ruta_exp.text = "Ruta: ~/orbita/"
	_lbl_ruta_exp.add_theme_font_size_override("font_size", 11)
	_lbl_ruta_exp.add_theme_color_override("font_color", COLOR_VIOLETA)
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

	var v_visor: VBoxContainer = VBoxContainer.new()
	v_visor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v_visor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v_visor.add_theme_constant_override("separation", 3)
	split.add_child(v_visor)

	_lbl_archivo_visor = Label.new()
	_lbl_archivo_visor.text = "~/telemetria_rf/deriva_orbital.log"
	_lbl_archivo_visor.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_lbl_archivo_visor.add_theme_font_size_override("font_size", 11)
	_lbl_archivo_visor.add_theme_color_override("font_color", COLOR_CIAN)
	v_visor.add_child(_lbl_archivo_visor)

	_texto_visor = RichTextLabel.new()
	_texto_visor.bbcode_enabled = false
	_texto_visor.selection_enabled = true
	_texto_visor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_texto_visor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_texto_visor.add_theme_stylebox_override("normal", _crear_sb(COLOR_PANEL_INT, COLOR_BORDE, 1, 4, 7, 5))
	_texto_visor.add_theme_font_size_override("normal_font_size", 11)
	_texto_visor.add_theme_color_override("default_color", COLOR_TEXTO)
	_texto_visor.add_theme_constant_override("line_separation", 2)
	v_visor.add_child(_texto_visor)


func _construir_ventana_azimut() -> void:
	var cont: VBoxContainer = _crear_ventana_orbital(
		"azimut",
		"Panel de Azimut, Señal y Resincronización",
		Rect2(580, 8, 562, 316),
		Vector2(380, 240)
	)

	_radar = RadarAzimutOrbital.new()
	_radar.custom_minimum_size = Vector2(0, 148)
	_radar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_radar.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cont.add_child(_radar)

	_lbl_metricas_az = Label.new()
	_lbl_metricas_az.text = "Azimut: 214.0° | Objetivo: 142.5° | Deriva: 71.5° | SNR: +1.2 dB"
	_lbl_metricas_az.add_theme_font_size_override("font_size", 11)
	_lbl_metricas_az.add_theme_color_override("font_color", COLOR_CIAN)
	cont.add_child(_lbl_metricas_az)

	var fila_deg: HBoxContainer = HBoxContainer.new()
	fila_deg.add_theme_constant_override("separation", 5)
	cont.add_child(fila_deg)

	for delta: float in [-10.0, -1.0, -0.5, 0.5, 1.0, 10.0]:
		var btn_d: Button = Button.new()
		btn_d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var signo: String = "+" if delta > 0.0 else ""
		btn_d.text = "%s%s°" % [signo, str(delta).trim_suffix(".0")]
		_estilizar_boton(btn_d, COLOR_BORDE, 11, 4, 4)
		btn_d.pressed.connect(_on_ajustar_azimut_pressed.bind(delta))
		fila_deg.add_child(btn_d)

	var fila_acc: HBoxContainer = HBoxContainer.new()
	fila_acc.add_theme_constant_override("separation", 8)
	cont.add_child(fila_acc)

	var btn_alinear: Button = Button.new()
	btn_alinear.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_alinear.text = "Alinear a efemérides"
	_estilizar_boton(btn_alinear, COLOR_VIOLETA, 11, 8, 5)
	btn_alinear.pressed.connect(_on_alinear_efemerides_pressed)
	fila_acc.add_child(btn_alinear)

	_btn_resinc = Button.new()
	_btn_resinc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_resinc.text = "Resincronizar enlace RF"
	_estilizar_boton(_btn_resinc, COLOR_CIAN, 11, 8, 5)
	_btn_resinc.pressed.connect(_on_resincronizar_pressed)
	fila_acc.add_child(_btn_resinc)


func _construir_ventana_auditoria() -> void:
	var cont: VBoxContainer = _crear_ventana_orbital(
		"auditoria",
		"Auditoría Orbital // Verificación de Enlace",
		Rect2(580, 334, 562, 240),
		Vector2(360, 200)
	)

	var par_spoof: Array = _crear_fila_auditoria(cont)
	_ico_check_spoof = par_spoof[0] as TextureRect
	_lbl_check_spoof = par_spoof[1] as Label

	var par_efem: Array = _crear_fila_auditoria(cont)
	_ico_check_efem = par_efem[0] as TextureRect
	_lbl_check_efem = par_efem[1] as Label

	var par_sync: Array = _crear_fila_auditoria(cont)
	_ico_check_sync = par_sync[0] as TextureRect
	_lbl_check_sync = par_sync[1] as Label

	_btn_verificar = Button.new()
	_btn_verificar.text = "Verificar enlace"
	_btn_verificar.custom_minimum_size = Vector2(0, 30)
	_estilizar_boton(_btn_verificar, COLOR_CIAN, 11, 10, 4)
	_btn_verificar.pressed.connect(func() -> void: _mostrar_ventana("consola", true); _ejecutar_linea_consola("verificar_enlace"); _enfocar_entrada_consola())
	cont.add_child(_btn_verificar)

	_lbl_feedback_aud = Label.new()
	_lbl_feedback_aud.text = "Estación T-09 · Verificación orbital directa"
	_lbl_feedback_aud.add_theme_font_size_override("font_size", 11)
	_lbl_feedback_aud.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
	cont.add_child(_lbl_feedback_aud)


func _crear_fila_auditoria(contenedor: VBoxContainer) -> Array:
	var card: PanelContainer = PanelContainer.new()
	card.add_theme_stylebox_override("panel", _crear_sb(COLOR_PANEL_INT, COLOR_BORDE, 1, 4, 8, 5))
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
	velo.color = Color(0.02, 0.03, 0.06, 0.86)
	_panel_intro.add_child(velo)

	var centro: CenterContainer = CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel_intro.add_child(centro)

	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(590, 0)
	card.add_theme_stylebox_override("panel", _crear_sb(COLOR_PANEL, COLOR_CIAN, 2, 6, 22, 18, true))
	centro.add_child(card)

	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	card.add_child(v)

	var tag: Label = Label.new()
	tag.text = "ORBIT-CTRL 6.0 :: CENTRO DE CONTROL AEROESPACIAL (T-09)"
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_font_size_override("font_size", 11)
	tag.add_theme_color_override("font_color", COLOR_VIOLETA)
	v.add_child(tag)

	var tit: Label = Label.new()
	tit.text = "INCIDENTE 4: TELEMETRÍA ORBITAL Y RESINCRONIZACIÓN"
	tit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tit.add_theme_font_size_override("font_size", 17)
	tit.add_theme_color_override("font_color", COLOR_CIAN)
	v.add_child(tit)

	v.add_child(HSeparator.new())

	var desc: Label = Label.new()
	desc.text = "La estación terrena T-09 perdió el enganche con el satélite SAT-ANDES 4 tras la ejecución de un script de suplantación y la alteración de las efemérides activas.\n\n• Audita ~/orbita/, ~/efemerides/, ~/telemetria_rf/, ~/respaldos/ y ~/papelera/.\n• Elimina o aísla spoof_portadora.sh y restaura el bloque oficial (verifica integridad con sha256sum contra el manifiesto confiable).\n• Orienta la antena hacia 142.5° (±1.5°) en el Panel de Azimut/Señal, resincroniza el enlace RF y ejecuta verificar_enlace."
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", 12)
	desc.add_theme_color_override("font_color", COLOR_TEXTO)
	v.add_child(desc)

	var fila_b: HBoxContainer = HBoxContainer.new()
	fila_b.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_b.add_theme_constant_override("separation", 14)
	v.add_child(fila_b)

	var btn_ini: Button = Button.new()
	btn_ini.custom_minimum_size = Vector2(220, 36)
	btn_ini.text = "TOMAR CONTROL ORBITAL"
	_estilizar_boton(btn_ini, COLOR_CIAN, 11, 12, 6)
	btn_ini.pressed.connect(func() -> void: _panel_intro.visible = false; _reproducir_sfx("correo"); _enfocar_entrada_consola())
	fila_b.add_child(btn_ini)
	btn_ini.focus_mode = Control.FOCUS_ALL
	btn_ini.call_deferred("grab_focus")

	var btn_vol: Button = Button.new()
	btn_vol.custom_minimum_size = Vector2(170, 36)
	btn_vol.text = "VOLVER A INCIDENTES"
	_estilizar_boton(btn_vol, COLOR_BORDE, 11, 12, 6)
	btn_vol.pressed.connect(_on_volver_incidentes_pressed)
	fila_b.add_child(btn_vol)


func _construir_overlay_exito() -> void:
	_panel_exito = Control.new()
	_panel_exito.visible = false
	_panel_exito.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panel_exito)

	var velo: ColorRect = ColorRect.new()
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.color = Color(0.02, 0.04, 0.06, 0.86)
	_panel_exito.add_child(velo)

	var centro: CenterContainer = CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel_exito.add_child(centro)

	var card: PanelContainer = PanelContainer.new()
	card.custom_minimum_size = Vector2(520, 0)
	card.add_theme_stylebox_override("panel", _crear_sb(COLOR_PANEL, COLOR_VERDE, 2, 6, 22, 18, true))
	centro.add_child(card)

	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	card.add_child(v)

	var tag: Label = Label.new()
	tag.text = "TELEMETRÍA ESTABLE // ORBIT-CTRL 6.0"
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_font_size_override("font_size", 11)
	tag.add_theme_color_override("font_color", COLOR_TEXTO_SUAVE)
	v.add_child(tag)

	var tit: Label = Label.new()
	tit.text = "ENLACE SATELITAL SAT-ANDES 4 RESTABLECIDO"
	tit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tit.add_theme_font_size_override("font_size", 17)
	tit.add_theme_color_override("font_color", COLOR_VERDE)
	v.add_child(tit)

	v.add_child(HSeparator.new())

	var desc: Label = Label.new()
	desc.text = "Script de suplantación neutralizado, efemérides 2026-Q4 verificadas por SHA-256 y portadora RF resincronizada en 142.5°.\n\n[Nota de inteligencia] Los paquetes de telemetría suplantada apuntaban a un repetidor vinculado con la red de Corporación Elysium / Proyecto Quimera. Caso final completado."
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
	btn_seg.text = "SEGUIR EN ORBIT-CTRL"
	_estilizar_boton(btn_seg, COLOR_CIAN, 11, 12, 6)
	btn_seg.pressed.connect(func() -> void: _panel_exito.visible = false; _reproducir_sfx("tecleo"); _enfocar_entrada_consola())
	fila_b.add_child(btn_seg)

	var btn_vol: Button = Button.new()
	btn_vol.custom_minimum_size = Vector2(180, 36)
	btn_vol.text = "VOLVER A INCIDENTES"
	_estilizar_boton(btn_vol, COLOR_VERDE, 11, 12, 6)
	btn_vol.pressed.connect(_on_volver_incidentes_pressed)
	fila_b.add_child(btn_vol)


func _imprimir_bienvenida_consola() -> void:
	if not is_instance_valid(_salida_consola):
		return
	_salida_consola.clear()
	_salida_consola.append_text("[color=#66e3ff]ORBIT-CTRL 6.0 — Estación Terrena T-09 (SAT-ANDES 4)[/color]\n")
	_salida_consola.append_text("[color=#96a7cf]Usa [b]help[/b], [b]estado[/b], [b]sha256sum[/b], [b]diff[/b], [b]azimut[/b], [b]resincronizar[/b] y [b]verificar_enlace[/b].[/color]\n\n")


func _on_ajustar_azimut_pressed(delta: float) -> void:
	var res: Dictionary = _fs.ajustar_azimut(delta)
	_reproducir_sfx(str(res.get("audio", "tecleo")))
	if is_instance_valid(_salida_consola):
		_salida_consola.append_text("[color=#a78bfa][ANTENA][/color] %s\n" % str(res.get("mensaje", "")))
	_actualizar_todo_estado()


func _on_alinear_efemerides_pressed() -> void:
	var res: Dictionary = _fs.alinear_con_efemerides()
	_reproducir_sfx(str(res.get("audio", "tecleo")))
	var col: String = "#34d399" if bool(res.get("ok", false)) else "#fbbf24"
	if is_instance_valid(_salida_consola):
		_salida_consola.append_text("[color=%s][EFEMÉRIDES][/color] %s\n" % [col, str(res.get("mensaje", ""))])
	_actualizar_todo_estado()


func _on_resincronizar_pressed() -> void:
	var res: Dictionary = _fs.resincronizar_enlace()
	_reproducir_sfx(str(res.get("audio", "tecleo")))
	var col: String = "#34d399" if bool(res.get("ok", false)) else "#fbbf24"
	if is_instance_valid(_salida_consola):
		_salida_consola.append_text("[color=%s][RESINC RF][/color] %s\n" % [col, str(res.get("mensaje", ""))])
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
		_ventanas["explorador"]["titulo"] = "Explorador y Visor RF — %s/" % ruta_corta
		_refrescar_cabecera("explorador")

	for hijo: Node in _lista_explorador.get_children():
		hijo.queue_free()

	var listado: Dictionary = _fs.listar_directorio(_ruta_explorador, _mostrar_ocultos)
	if not bool(listado.get("ok", false)):
		_ruta_explorador = IncidenteAeroespacialFSScript.RUTA_HOME
		listado = _fs.listar_directorio(_ruta_explorador, _mostrar_ocultos)

	var est: Dictionary = _fs.obtener_estado_orbital()
	var dirs: Array[String] = listado["directorios"]
	var files: Array[String] = listado["archivos"]

	for d: String in dirs:
		var ruta_d: String = _ruta_explorador + "/" + d
		_agregar_fila_explorador("[DIR] " + d + "/", "", COLOR_CIAN, func() -> void: _abrir_carpeta_en_explorador(ruta_d))

	for f: String in files:
		var ruta_f: String = _ruta_explorador + "/" + f
		var badge: String = ""
		var col_b: Color = COLOR_TEXTO_SUAVE
		if f == IncidenteAeroespacialFSScript.NOMBRE_SPOOF:
			badge = "SCRIPT"
			col_b = COLOR_TEXTO_SUAVE
		elif ruta_f == IncidenteAeroespacialFSScript.RUTA_EFEMERIDE_ACTIVA:
			if bool(est["efemerides_integras"]):
				badge = "SHA-256 OK"
				col_b = COLOR_VERDE
			else:
				badge = "DATOS"
				col_b = COLOR_TEXTO_SUAVE
		elif f == IncidenteAeroespacialFSScript.NOMBRE_BLOQUE_DESFASADO:
			badge = "DATOS"
			col_b = COLOR_TEXTO_SUAVE
		elif f == IncidenteAeroespacialFSScript.NOMBRE_BLOQUE_FIRMADO_BAK:
			badge = "RESPALDO"
			col_b = COLOR_TEXTO_SUAVE
		elif f.ends_with(".log"):
			badge = "LOG RF"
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
	_estilizar_boton(btn, Color(0.22, 0.28, 0.48, 0.55), 11, 6, 2)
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
	var est: Dictionary = _fs.obtener_estado_orbital()
	var az: float = float(est["azimut_actual"])
	var obj: float = float(est["azimut_objetivo"])
	var drv: float = float(est["deriva_deg"])
	var snr: int = int(est["senal_pct"])
	var snr_db: float = float(est.get("snr_db", (float(snr) / 100.0) * 30.0 - 6.0))
	var spoof_ok: bool = bool(est["spoof_neutralizado"])
	var efem_ok: bool = bool(est["efemerides_integras"])
	var efem_desf: bool = bool(est["efemerides_desfasadas"])
	var sync_ok: bool = bool(est["enlace_resincronizado"])

	if is_instance_valid(_lbl_telemetria_sup):
		_lbl_telemetria_sup.text = "AZIMUT: %.1f° (OBJ %.1f°) · SNR: %+.1f dB · DERIVA: ±%.1f°" % [az, obj, snr_db, drv]
	if is_instance_valid(_lbl_metricas_az):
		_lbl_metricas_az.text = "Azimut: %.1f° | Objetivo: %.1f° | Deriva: %.1f° | SNR RF: %+.1f dB" % [az, obj, drv, snr_db]
		_lbl_metricas_az.add_theme_color_override("font_color", COLOR_VERDE if sync_ok else (COLOR_AMBAR if bool(est["azimut_alineado"]) else COLOR_CIAN))
	if is_instance_valid(_radar):
		_radar.actualizar(est)
	if is_instance_valid(_btn_resinc):
		_btn_resinc.disabled = sync_ok
		_btn_resinc.text = "Enlace resincronizado" if sync_ok else "Resincronizar enlace RF"

	_pintar_check(
		_ico_check_spoof,
		_lbl_check_spoof,
		spoof_ok,
		false,
		"1. Script de suplantación spoof_portadora.sh neutralizado.",
		"1. Eliminar o aislar ~/orbita/spoof_portadora.sh."
	)
	if efem_desf:
		_pintar_check(
			_ico_check_efem,
			_lbl_check_efem,
			false,
			true,
			"",
			"2. Bloque desfasado 2025-Q2 activo: deriva registrada en deriva_orbital.log."
		)
	else:
		_pintar_check(
			_ico_check_efem,
			_lbl_check_efem,
			efem_ok,
			false,
			"2. Efemérides 2026-Q4 restauradas (integridad SHA-256 verificada).",
			"2. Restaurar bloque_orbital_firmado_2026.eph.bak en ~/efemerides/."
		)
	_pintar_check(
		_ico_check_sync,
		_lbl_check_sync,
		sync_ok,
		false,
		"3. Enlace RF resincronizado en %.1f° (SNR %+.1f dB)." % [az, snr_db],
		"3. Alinear antena a %.1f° (±1.5°) y resincronizar el enlace RF." % obj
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
		"vuelo",
		"orbit-t09",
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
				_salida_consola.append_text("[color=#66e3ff]%s[/color]\n" % "  ".join(PackedStringArray(sugs)))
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
		_panel_estado_sup.add_theme_stylebox_override("panel", _crear_sb(Color(0.06, 0.22, 0.16, 0.96), COLOR_VERDE, 1, 3, 8, 2))
	if is_instance_valid(_ico_estado_sup):
		_ico_estado_sup.texture = _cargar_icono("res://assets/icons/ui/status_ok.svg")
	if is_instance_valid(_lbl_estado_sup):
		_lbl_estado_sup.text = "TELEMETRÍA ENLAZADA"
		_lbl_estado_sup.add_theme_color_override("font_color", COLOR_VERDE)
	if is_instance_valid(_btn_verificar):
		_btn_verificar.disabled = true
		_btn_verificar.text = "Enlace verificado"
	if is_instance_valid(_lbl_feedback_aud):
		_lbl_feedback_aud.text = "Enlace Band-X estabilizado y verificado."
		_lbl_feedback_aud.add_theme_color_override("font_color", COLOR_VERDE)

	var gestor: Node = get_node_or_null("/root/GestorProgreso")
	if gestor != null and gestor.has_method("completar_incidente"):
		gestor.completar_incidente("incidente_04")

	if is_instance_valid(_panel_exito):
		_panel_exito.visible = true
		_panel_exito.move_to_front()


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


func _on_volver_incidentes_pressed() -> void:
	if _transicion_en_curso:
		return
	_transicion_en_curso = true
	_reproducir_sfx("tecleo")
	get_tree().change_scene_to_file(ESCENA_SELECTOR_INCIDENTES)
