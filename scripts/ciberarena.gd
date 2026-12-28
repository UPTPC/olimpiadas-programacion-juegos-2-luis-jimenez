extends Control

const LigaTelemetriaScript = preload("res://scripts/liga_telemetria.gd")
const ESCENA_MENU: String = "res://scenes/menu_principal.tscn"
const ESCENA_LIGA: String = "res://scenes/liga_sector7.tscn"
const ESCENA_BRECHA: String = "res://scenes/brecha_directa.tscn"

# Paleta carbón / obsidiana + pizarra con acentos esmeralda/cian (Liga) y ámbar/naranja (Brecha).
const COL_ESMERALDA: Color = Color(0.16, 0.90, 0.62, 1.0)
const COL_ESMERALDA_SUAVE: Color = Color(0.12, 0.56, 0.44, 0.85)
const COL_AMBAR: Color = Color(1.0, 0.48, 0.23, 1.0)
const COL_AMBAR_SUAVE: Color = Color(0.62, 0.30, 0.18, 0.85)
const COL_SLATE: Color = Color(0.22, 0.30, 0.35, 0.88)


class MarcoEsquinerosHUD extends Control:
	var color_esquina: Color = Color(0.16, 0.90, 0.62, 1.0)
	var largo: float = 18.0
	var grosor: float = 2.6

	func _init(p_color: Color, p_largo: float = 18.0, p_grosor: float = 2.6) -> void:
		color_esquina = p_color
		largo = p_largo
		grosor = p_grosor
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w < 30.0 or h < 30.0:
			return
		draw_polyline(PackedVector2Array([Vector2(0.0, largo), Vector2.ZERO, Vector2(largo, 0.0)]), color_esquina, grosor)
		draw_polyline(PackedVector2Array([Vector2(w - largo, 0.0), Vector2(w, 0.0), Vector2(w, largo)]), color_esquina, grosor)
		draw_polyline(PackedVector2Array([Vector2(0.0, h - largo), Vector2(0.0, h), Vector2(largo, h)]), color_esquina, grosor)
		draw_polyline(PackedVector2Array([Vector2(w - largo, h), Vector2(w, h), Vector2(w, h - largo)]), color_esquina, grosor)


class ReglaDecorativa extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(0, 9)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 20.0:
			return
		var col_linea: Color = Color(0.20, 0.29, 0.34, 0.72)
		var col_tick: Color = Color(0.28, 0.40, 0.45, 0.62)
		draw_line(Vector2(0.0, 1.0), Vector2(w, 1.0), col_linea, 1.0)
		var x: float = 0.0
		var i: int = 0
		while x <= 96.0 and x < w * 0.25:
			var tl: float = 6.0 if i % 4 == 0 else 3.0
			draw_line(Vector2(x, 1.0), Vector2(x, 1.0 + tl), col_tick, 1.0)
			draw_line(Vector2(w - x, 1.0), Vector2(w - x, 1.0 + tl), col_tick, 1.0)
			x += 8.0
			i += 1


class GraficoLigaHUD extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(0, 82)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w < 120.0 or h < 40.0:
			return
		var cy: float = h * 0.5
		var cx: float = w * 0.5
		var col_marco: Color = Color(0.14, 0.48, 0.38, 0.58)
		var col_trazo: Color = Color(0.14, 0.58, 0.44, 0.42)
		var col_onda: Color = Color(0.18, 0.94, 0.66, 0.96)
		var col_onda_suave: Color = Color(0.18, 0.94, 0.66, 0.24)

		# Marco y líneas de circuito laterales.
		draw_rect(Rect2(0.0, 4.0, w, h - 8.0), Color(0.02, 0.07, 0.07, 0.55), true)
		draw_rect(Rect2(0.0, 4.0, w, h - 8.0), col_marco, false, 1.0)
		for off_y: float in [-20.0, -7.0, 7.0, 20.0]:
			var y: float = cy + off_y
			var fin_l: float = cx - 64.0
			var ini_r: float = cx + 64.0
			draw_line(Vector2(8.0, y), Vector2(fin_l, y), col_trazo, 1.0)
			draw_line(Vector2(ini_r, y), Vector2(w - 8.0, y), col_trazo, 1.0)
			draw_circle(Vector2(fin_l, y), 2.0, col_marco)
			draw_circle(Vector2(ini_r, y), 2.0, col_marco)

		# Radar circular central sutil.
		var r: float = minf(h * 0.42, 34.0)
		draw_arc(Vector2(cx, cy), r, 0.0, TAU, 36, col_trazo, 1.0)
		draw_arc(Vector2(cx, cy), r * 0.62, 0.0, TAU, 28, col_trazo, 1.0)
		draw_line(Vector2(cx, cy), Vector2(cx + r * 0.72, cy - r * 0.66), col_marco, 1.2)

		# Onda de telemetría principal.
		var pts: PackedVector2Array = PackedVector2Array()
		var pasos: int = 36
		var x0: float = cx - 54.0
		var ancho_onda: float = 108.0
		for i: int in range(pasos + 1):
			var t: float = float(i) / float(pasos)
			var px: float = x0 + t * ancho_onda
			var env: float = sin(t * PI)
			var py: float = cy - sin(t * TAU * 1.85) * 19.0 * env - cos(t * TAU * 0.9) * 4.0 * env
			pts.append(Vector2(px, py))
		draw_polyline(pts, col_onda_suave, 5.0)
		draw_polyline(pts, col_onda, 1.9)


class GraficoBrechaHUD extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(0, 82)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w < 120.0 or h < 40.0:
			return
		var cy: float = h * 0.5
		var cx: float = w * 0.5
		var col_marco: Color = Color(0.58, 0.28, 0.17, 0.58)
		var col_trazo: Color = Color(0.58, 0.28, 0.17, 0.38)
		var col_mira: Color = Color(1.0, 0.48, 0.23, 0.95)
		var col_brillo: Color = Color(1.0, 0.58, 0.30, 0.26)

		# Marco y trazas laterales.
		draw_rect(Rect2(0.0, 4.0, w, h - 8.0), Color(0.09, 0.03, 0.02, 0.52), true)
		draw_rect(Rect2(0.0, 4.0, w, h - 8.0), col_marco, false, 1.0)
		for off_y: float in [-20.0, 0.0, 20.0]:
			var y: float = cy + off_y
			draw_line(Vector2(8.0, y), Vector2(cx - 58.0, y), col_trazo, 1.0)
			draw_line(Vector2(cx + 58.0, y), Vector2(w - 8.0, y), col_trazo, 1.0)

		# Dos retículas opuestas (duelo 1 vs 1).
		var c1: Vector2 = Vector2(cx - 26.0, cy - 8.0)
		var c2: Vector2 = Vector2(cx + 26.0, cy + 8.0)
		for centro: Vector2 in [c1, c2]:
			draw_arc(centro, 16.0, 0.0, TAU, 28, col_brillo, 4.0)
			draw_arc(centro, 15.0, 0.0, TAU, 28, col_mira, 1.6)
			draw_arc(centro, 6.0, 0.0, TAU, 20, col_mira, 1.2)
			draw_line(centro + Vector2(-21.0, 0.0), centro + Vector2(-9.0, 0.0), col_mira, 1.3)
			draw_line(centro + Vector2(9.0, 0.0), centro + Vector2(21.0, 0.0), col_mira, 1.3)
			draw_line(centro + Vector2(0.0, -21.0), centro + Vector2(0.0, -9.0), col_mira, 1.3)
			draw_line(centro + Vector2(0.0, 9.0), centro + Vector2(0.0, 21.0), col_mira, 1.3)

		# Vectores de colisión entre nodos.
		draw_line(Vector2(cx - 8.0, cy + 12.0), Vector2(cx + 10.0, cy - 12.0), col_mira, 1.8)
		draw_line(Vector2(cx - 4.0, cy - 2.0), Vector2(cx + 6.0, cy - 16.0), col_brillo, 3.0)
		draw_circle(Vector2(cx, cy), 3.0, Color(1.0, 0.78, 0.42, 0.95))


@onready var barra_superior: PanelContainer = %BarraSuperior
@onready var contenedor_regla: Control = %ContenedorRegla
@onready var indicador_online: Panel = %IndicadorOnline
@onready var etiqueta_operador: Label = %EtiquetaOperador
@onready var tarjeta_liga: PanelContainer = %TarjetaLiga
@onready var pill_liga: PanelContainer = %PillLiga
@onready var badge_liga_estado: PanelContainer = %BadgeLigaEstado
@onready var slot_grafico_liga: Control = %SlotGraficoLiga
@onready var boton_liga: Button = %BotonLigaSector7
@onready var tarjeta_brecha: PanelContainer = %TarjetaBrecha
@onready var pill_brecha: PanelContainer = %PillBrecha
@onready var badge_brecha_estado: PanelContainer = %BadgeBrechaEstado
@onready var slot_grafico_brecha: Control = %SlotGraficoBrecha
@onready var boton_brecha: Button = %BotonBrechaDirecta
@onready var boton_volver: Button = %BotonVolver

var _saliendo: bool = false
var _estado_local: Dictionary = {}


func _ready() -> void:
	if is_instance_valid(boton_liga):
		boton_liga.pressed.connect(_navegar_a.bind(ESCENA_LIGA))
	if is_instance_valid(boton_brecha):
		boton_brecha.pressed.connect(_navegar_a.bind(ESCENA_BRECHA))
	if is_instance_valid(boton_volver):
		boton_volver.pressed.connect(_navegar_a.bind(ESCENA_MENU))

	_estado_local = LigaTelemetriaScript.cargar_estado_local()
	_actualizar_etiqueta_operador()

	var api: Node = get_node_or_null("/root/ApiClient")
	if is_instance_valid(api) and api.has_signal("auth_state_changed"):
		if not api.is_connected("auth_state_changed", _on_auth_state_changed):
			api.connect("auth_state_changed", _on_auth_state_changed)

	_aplicar_estilo_visual()
	if is_instance_valid(boton_liga):
		boton_liga.grab_focus()


func _exit_tree() -> void:
	var api: Node = get_node_or_null("/root/ApiClient")
	if is_instance_valid(api) and api.has_signal("auth_state_changed"):
		if api.is_connected("auth_state_changed", _on_auth_state_changed):
			api.disconnect("auth_state_changed", _on_auth_state_changed)


func _on_auth_state_changed(_new_state: int, _user: Dictionary) -> void:
	_actualizar_etiqueta_operador()


func _obtener_alias_operador() -> String:
	var api: Node = get_node_or_null("/root/ApiClient")
	if is_instance_valid(api) and api.has_method("is_authenticated") and bool(api.call("is_authenticated")):
		var user_raw: Variant = api.call("get_current_user")
		if user_raw is Dictionary:
			var uname: String = str((user_raw as Dictionary).get("username", "")).strip_edges()
			if not uname.is_empty():
				return uname
	return str(_estado_local.get("operador_alias", "USER_LOCAL"))


func _actualizar_etiqueta_operador() -> void:
	if is_instance_valid(etiqueta_operador):
		etiqueta_operador.text = "OPERADOR: %s" % _obtener_alias_operador()


func _crear_stylebox(bg: Color, border: Color, borde_px: int = 1, radio: int = 4, pad_x: int = 14, pad_y: int = 8) -> StyleBoxFlat:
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


func _aplicar_estilo_visual() -> void:
	if is_instance_valid(barra_superior):
		var sb_sup: StyleBoxFlat = _crear_stylebox(Color(0.044, 0.064, 0.080, 0.98), COL_SLATE, 0, 0, 22, 8)
		sb_sup.border_width_bottom = 1
		barra_superior.add_theme_stylebox_override("panel", sb_sup)

	if is_instance_valid(contenedor_regla):
		contenedor_regla.add_child(ReglaDecorativa.new())

	if is_instance_valid(indicador_online):
		var sb_dot: StyleBoxFlat = StyleBoxFlat.new()
		sb_dot.bg_color = COL_ESMERALDA
		sb_dot.set_corner_radius_all(6)
		indicador_online.add_theme_stylebox_override("panel", sb_dot)

	if is_instance_valid(tarjeta_liga):
		tarjeta_liga.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.043, 0.095, 0.092, 0.95), COL_ESMERALDA_SUAVE, 1, 3, 24, 20))
		tarjeta_liga.add_child(MarcoEsquinerosHUD.new(COL_ESMERALDA, 20.0, 2.6))
	if is_instance_valid(pill_liga):
		pill_liga.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.04, 0.14, 0.12, 0.92), Color(0.16, 0.56, 0.44, 0.80), 1, 3, 12, 3))
	if is_instance_valid(badge_liga_estado):
		badge_liga_estado.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.04, 0.16, 0.13, 0.95), COL_ESMERALDA_SUAVE, 1, 3, 8, 1))
	if is_instance_valid(slot_grafico_liga):
		slot_grafico_liga.add_child(GraficoLigaHUD.new())

	if is_instance_valid(tarjeta_brecha):
		tarjeta_brecha.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.102, 0.062, 0.052, 0.95), COL_AMBAR_SUAVE, 1, 3, 24, 20))
		tarjeta_brecha.add_child(MarcoEsquinerosHUD.new(COL_AMBAR, 20.0, 2.6))
	if is_instance_valid(pill_brecha):
		pill_brecha.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.15, 0.075, 0.05, 0.92), Color(0.60, 0.30, 0.18, 0.80), 1, 3, 12, 3))
	if is_instance_valid(badge_brecha_estado):
		badge_brecha_estado.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.18, 0.08, 0.05, 0.95), COL_AMBAR_SUAVE, 1, 3, 8, 1))
	if is_instance_valid(slot_grafico_brecha):
		slot_grafico_brecha.add_child(GraficoBrechaHUD.new())

	if is_instance_valid(boton_liga):
		boton_liga.add_theme_stylebox_override("normal", _crear_stylebox(Color(0.055, 0.175, 0.138, 0.96), COL_ESMERALDA, 1, 3, 16, 12))
		boton_liga.add_theme_stylebox_override("hover", _crear_stylebox(Color(0.085, 0.255, 0.195, 0.98), Color(0.32, 1.0, 0.72, 1.0), 2, 3, 16, 12))
		boton_liga.add_theme_stylebox_override("pressed", _crear_stylebox(Color(0.11, 0.31, 0.24, 1.0), Color(0.55, 1.0, 0.80, 1.0), 2, 3, 16, 12))
		boton_liga.add_theme_stylebox_override("focus", _crear_stylebox(Color(0.075, 0.225, 0.175, 0.98), COL_ESMERALDA, 2, 3, 16, 12))
		boton_liga.add_theme_color_override("font_color", Color(0.84, 1.0, 0.93, 1.0))
		boton_liga.add_theme_color_override("font_hover_color", Color(0.96, 1.0, 0.98, 1.0))
		boton_liga.add_theme_color_override("font_focus_color", Color(0.96, 1.0, 0.98, 1.0))

	if is_instance_valid(boton_brecha):
		boton_brecha.add_theme_stylebox_override("normal", _crear_stylebox(Color(0.165, 0.082, 0.048, 0.96), COL_AMBAR, 1, 3, 16, 10))
		boton_brecha.add_theme_stylebox_override("hover", _crear_stylebox(Color(0.24, 0.115, 0.062, 0.98), Color(1.0, 0.64, 0.36, 1.0), 2, 3, 16, 10))
		boton_brecha.add_theme_stylebox_override("pressed", _crear_stylebox(Color(0.30, 0.14, 0.07, 1.0), Color(1.0, 0.76, 0.48, 1.0), 2, 3, 16, 10))
		boton_brecha.add_theme_stylebox_override("focus", _crear_stylebox(Color(0.21, 0.10, 0.056, 0.98), COL_AMBAR, 2, 3, 16, 10))
		boton_brecha.add_theme_color_override("font_color", Color(1.0, 0.88, 0.78, 1.0))
		boton_brecha.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.92, 1.0))
		boton_brecha.add_theme_color_override("font_focus_color", Color(1.0, 0.96, 0.92, 1.0))

	if is_instance_valid(boton_volver):
		boton_volver.add_theme_stylebox_override("normal", _crear_stylebox(Color(0.055, 0.080, 0.098, 0.95), COL_SLATE, 1, 3, 18, 7))
		boton_volver.add_theme_stylebox_override("hover", _crear_stylebox(Color(0.085, 0.125, 0.150, 0.98), Color(0.32, 0.84, 0.84, 0.90), 1, 3, 18, 7))
		boton_volver.add_theme_stylebox_override("focus", _crear_stylebox(Color(0.075, 0.115, 0.138, 0.98), Color(0.32, 0.84, 0.84, 0.90), 1, 3, 18, 7))
		boton_volver.add_theme_stylebox_override("pressed", _crear_stylebox(Color(0.11, 0.16, 0.19, 1.0), COL_ESMERALDA, 1, 3, 18, 7))
		boton_volver.add_theme_color_override("font_color", Color(0.84, 0.90, 0.93, 1.0))
		boton_volver.add_theme_color_override("font_hover_color", Color(0.96, 0.99, 1.0, 1.0))
		boton_volver.add_theme_color_override("font_focus_color", Color(0.96, 0.99, 1.0, 1.0))

	var filtro_crt: ColorRect = get_node_or_null("CapaCRT/FiltroCRT") as ColorRect
	if is_instance_valid(filtro_crt) and filtro_crt.material is ShaderMaterial:
		var mat_crt: ShaderMaterial = filtro_crt.material as ShaderMaterial
		mat_crt.set_shader_parameter("vignette_intensity", 0.10)
		mat_crt.set_shader_parameter("vignette_smoothness", 0.26)


func _unhandled_input(event: InputEvent) -> void:
	if _saliendo:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_navegar_a(ESCENA_MENU)


func _navegar_a(ruta_escena: String) -> void:
	if _saliendo:
		return
	_saliendo = true
	for btn: Button in [boton_liga, boton_brecha, boton_volver]:
		if is_instance_valid(btn):
			btn.disabled = true
	get_tree().change_scene_to_file(ruta_escena)
