extends Control

const LigaTelemetriaScript = preload("res://scripts/liga_telemetria.gd")
const CiberarenaUITheme = preload("res://scripts/ciberarena_ui_theme.gd")
const CiberarenaSessionHelper = preload("res://scripts/ciberarena_session_helper.gd")
const ESCENA_MENU: String = CiberarenaSessionHelper.ESCENA_MENU
const ESCENA_LIGA: String = CiberarenaSessionHelper.ESCENA_LIGA
const ESCENA_BRECHA: String = CiberarenaSessionHelper.ESCENA_BRECHA

# Paleta Elysium OS // Sector Siete con acento cian (Liga) y ámbar (Brecha Directa).
const COL_ESMERALDA: Color = CiberarenaUITheme.COL_LIGA
const COL_ESMERALDA_SUAVE: Color = CiberarenaUITheme.COL_LIGA_SOFT
const COL_AMBAR: Color = CiberarenaUITheme.COL_BRECHA
const COL_AMBAR_SUAVE: Color = CiberarenaUITheme.COL_BRECHA_SOFT
const COL_SLATE: Color = CiberarenaUITheme.COL_SLATE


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
		var col_marco: Color = Color(0.239, 0.682, 0.914, 0.45)
		var col_trazo: Color = Color(0.239, 0.682, 0.914, 0.22)
		var col_onda: Color = Color("3daee9")
		var col_onda_suave: Color = Color(0.239, 0.682, 0.914, 0.22)

		# Marco y líneas de circuito laterales.
		draw_rect(Rect2(0.0, 4.0, w, h - 8.0), Color(0.086, 0.106, 0.133, 0.75), true)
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
		var col_marco: Color = Color(0.941, 0.722, 0.286, 0.42)
		var col_trazo: Color = Color(0.941, 0.722, 0.286, 0.22)
		var col_mira: Color = Color("f0b849")
		var col_brillo: Color = Color(0.941, 0.722, 0.286, 0.22)

		# Marco y trazas laterales.
		draw_rect(Rect2(0.0, 4.0, w, h - 8.0), Color(0.086, 0.106, 0.133, 0.75), true)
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
@onready var estado_entorno: Label = %EstadoEntorno
@onready var etiqueta_operador: Label = %EtiquetaOperador
@onready var etiqueta_conexion: Label = %EtiquetaConexion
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
		boton_liga.mouse_entered.connect(_reproducir_hover)
	if is_instance_valid(boton_brecha):
		boton_brecha.pressed.connect(_navegar_a.bind(ESCENA_BRECHA))
		boton_brecha.mouse_entered.connect(_reproducir_hover)
	if is_instance_valid(boton_volver):
		boton_volver.pressed.connect(_navegar_a.bind(ESCENA_MENU))
		boton_volver.mouse_entered.connect(_reproducir_hover)

	_estado_local = LigaTelemetriaScript.cargar_estado_local()
	_aplicar_estilo_visual()
	_actualizar_estado_sesion()
	CiberarenaSessionHelper.conectar_auth_state(self, _on_auth_state_changed)

	if is_instance_valid(boton_liga):
		boton_liga.grab_focus()


func _exit_tree() -> void:
	CiberarenaSessionHelper.desconectar_auth_state(self, _on_auth_state_changed)


func _on_auth_state_changed(_new_state: int, _user: Dictionary) -> void:
	_actualizar_estado_sesion()


func _actualizar_estado_sesion() -> void:
	var fallback_alias: String = str(_estado_local.get("operador_alias", "USER_LOCAL"))
	if is_instance_valid(etiqueta_operador):
		etiqueta_operador.text = "OPERADOR: %s" % CiberarenaSessionHelper.obtener_alias(self, fallback_alias)

	var estado: int = CiberarenaSessionHelper.obtener_estado_auth(self)
	var info: Dictionary = CiberarenaSessionHelper.describir_estado(estado)
	var col_estado: Color = info.get("color", CiberarenaUITheme.COL_TEXT_MUTED)

	if is_instance_valid(estado_entorno):
		estado_entorno.text = str(info.get("entorno", "[ VERIFICANDO ENLACE ]"))
		estado_entorno.add_theme_color_override("font_color", col_estado)
	if is_instance_valid(etiqueta_conexion):
		etiqueta_conexion.text = str(info.get("conexion", "CONEXIÓN: COMPROBANDO"))
		etiqueta_conexion.add_theme_color_override("font_color", col_estado)
	if is_instance_valid(indicador_online):
		var sb_dot: StyleBoxFlat = StyleBoxFlat.new()
		sb_dot.bg_color = col_estado
		sb_dot.set_corner_radius_all(6)
		indicador_online.add_theme_stylebox_override("panel", sb_dot)


func _reproducir_hover() -> void:
	CiberarenaUITheme.reproducir_sfx(self, "tecleo", -18.0)


func _aplicar_estilo_visual() -> void:
	if is_instance_valid(barra_superior):
		var sb_sup: StyleBoxFlat = CiberarenaUITheme.crear_stylebox(CiberarenaUITheme.COL_BG_TOP, COL_SLATE, 0, 0, 22, 8)
		sb_sup.border_width_bottom = 1
		barra_superior.add_theme_stylebox_override("panel", sb_sup)

	CiberarenaUITheme.aplicar_panel_tarjeta(tarjeta_liga, COL_ESMERALDA_SUAVE)
	CiberarenaUITheme.aplicar_badge(pill_liga, COL_ESMERALDA, 0.12, 0.42, 6, 12, 3)
	CiberarenaUITheme.aplicar_badge(badge_liga_estado, COL_ESMERALDA, 0.12, 0.42, 5, 8, 2)
	if is_instance_valid(slot_grafico_liga):
		slot_grafico_liga.add_child(GraficoLigaHUD.new())

	CiberarenaUITheme.aplicar_panel_tarjeta(tarjeta_brecha, COL_AMBAR_SUAVE)
	CiberarenaUITheme.aplicar_badge(pill_brecha, COL_AMBAR, 0.10, 0.38, 6, 12, 3)
	CiberarenaUITheme.aplicar_badge(badge_brecha_estado, COL_AMBAR, 0.10, 0.38, 5, 8, 2)
	if is_instance_valid(slot_grafico_brecha):
		slot_grafico_brecha.add_child(GraficoBrechaHUD.new())

	CiberarenaUITheme.aplicar_boton_primario(boton_liga, COL_ESMERALDA, CiberarenaUITheme.COL_LIGA_HOVER, CiberarenaUITheme.COL_LIGA_PRESSED, CiberarenaUITheme.COL_BG_BOTTOM, 16, 12)
	CiberarenaUITheme.aplicar_boton_secundario(boton_brecha, Color(0.941, 0.722, 0.286, 0.65), COL_AMBAR, COL_AMBAR, CiberarenaUITheme.COL_BRECHA_HOVER, 16, 10)
	CiberarenaUITheme.aplicar_boton_secundario(boton_volver, COL_SLATE, COL_ESMERALDA, CiberarenaUITheme.COL_TEXT, Color("ffffff"), 18, 7)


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
	CiberarenaUITheme.reproducir_sfx(self, "tecleo", -10.0)
	for btn: Button in [boton_liga, boton_brecha, boton_volver]:
		if is_instance_valid(btn):
			btn.disabled = true
	CiberarenaSessionHelper.ir_a_escena(self, ruta_escena)
