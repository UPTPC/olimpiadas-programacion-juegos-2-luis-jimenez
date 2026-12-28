extends PanelContainer
class_name TecladoTactil

signal tecla_texto(texto: String)
signal tecla_especial(accion: String)
signal visibilidad_cambiada(visible_ahora: bool)

const COLOR_FONDO := Color(0.035, 0.051, 0.086, 0.90) # #090d16 ~90%
const COLOR_BORDE := Color(0.133, 0.827, 0.933, 0.35) # #22d3ee ~35%
const COLOR_BORDE_ACTIVO := Color(0.133, 0.827, 0.933, 0.85)
const COLOR_BARRA := Color(0.055, 0.082, 0.137, 0.95)
const COLOR_TECLA_NORMAL := Color(0.075, 0.110, 0.176, 0.92)
const COLOR_TECLA_HOVER := Color(0.110, 0.180, 0.275, 0.96)
const COLOR_TECLA_PRESSED := Color(0.133, 0.827, 0.933, 0.32)
const COLOR_TECLA_ESPECIAL := Color(0.058, 0.133, 0.196, 0.94)
const COLOR_TECLA_ENTER := Color(0.055, 0.212, 0.267, 0.95)
const COLOR_TECLA_DANGER := Color(0.220, 0.078, 0.110, 0.92)
const COLOR_TEXTO := Color(0.886, 0.937, 0.976, 1.0)
const COLOR_TEXTO_CIAN := Color(0.388, 0.898, 0.965, 1.0)
const COLOR_TEXTO_TENUE := Color(0.580, 0.686, 0.784, 0.90)

const MARGEN_FLOTANTE := 16.0
const MARGEN_INICIAL_INFERIOR := 12.0
const ALTO_TECLA := 34.0
const SEPARACION_TECLAS := 4

var _ui_construida := false
var _mayusculas := false
var _arrastrando := false
var _touch_index := -1
var _boton_flotante: Button = null
var _barra_superior: PanelContainer = null
var _boton_shift: Button = null
var _botones_letras: Array[Button] = []

var _estilo_tecla_normal: StyleBoxFlat
var _estilo_tecla_hover: StyleBoxFlat
var _estilo_tecla_pressed: StyleBoxFlat
var _estilo_tecla_especial: StyleBoxFlat
var _estilo_tecla_shift_activo: StyleBoxFlat
var _estilo_tecla_enter: StyleBoxFlat
var _estilo_tecla_danger: StyleBoxFlat


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	_construir_ui()


func establecer_visible_teclado(mostrar: bool) -> void:
	if not _ui_construida and is_node_ready():
		_construir_ui()
	visible = mostrar
	if is_instance_valid(_boton_flotante):
		_boton_flotante.visible = not mostrar
	if mostrar and is_inside_tree():
		position = _limitar_posicion(position)
	visibilidad_cambiada.emit(mostrar)


func crear_boton_flotante(padre: Control) -> Button:
	var btn := Button.new()
	btn.name = "BotonTecladoFlotante"
	btn.text = "⌨"
	btn.tooltip_text = "Mostrar teclado táctil"
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = Vector2(44.0, 44.0)
	btn.size = Vector2(44.0, 44.0)
	btn.add_theme_font_size_override("font_size", 20)
	btn.add_theme_color_override("font_color", COLOR_TEXTO_CIAN)
	btn.add_theme_color_override("font_hover_color", COLOR_TEXTO)
	btn.add_theme_color_override("font_pressed_color", COLOR_TEXTO)

	var normal := _crear_stylebox(COLOR_FONDO, Color(0.133, 0.827, 0.933, 0.50), 1, 10)
	normal.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	normal.shadow_size = 6
	var hover := _crear_stylebox(COLOR_TECLA_HOVER, COLOR_BORDE_ACTIVO, 1, 10)
	var pressed := _crear_stylebox(COLOR_TECLA_PRESSED, COLOR_BORDE_ACTIVO, 1, 10)
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("focus", hover)

	btn.anchor_left = 1.0
	btn.anchor_right = 1.0
	btn.anchor_top = 1.0
	btn.anchor_bottom = 1.0
	btn.offset_left = -(44.0 + MARGEN_FLOTANTE)
	btn.offset_right = -MARGEN_FLOTANTE
	btn.offset_top = -(44.0 + MARGEN_FLOTANTE)
	btn.offset_bottom = -MARGEN_FLOTANTE

	btn.pressed.connect(func() -> void: establecer_visible_teclado(true))
	btn.visible = not visible

	_boton_flotante = btn
	padre.add_child(btn)
	return btn


func posicionar_inicial(area: Vector2) -> void:
	var limites := area
	if (limites.x <= 0.0 or limites.y <= 0.0) and is_inside_tree():
		limites = get_viewport_rect().size
	if limites.x <= 0.0 or limites.y <= 0.0:
		return

	var tam := _obtener_tamano_efectivo()
	var pos_x := (limites.x - tam.x) * 0.5
	var pos_y := limites.y - tam.y - MARGEN_INICIAL_INFERIOR
	position = _limitar_posicion_en_area(Vector2(pos_x, pos_y), limites)


func _construir_ui() -> void:
	if _ui_construida:
		return
	_ui_construida = true

	_inicializar_estilos()

	var panel_style := _crear_stylebox(COLOR_FONDO, COLOR_BORDE, 1, 8)
	panel_style.content_margin_left = 8
	panel_style.content_margin_right = 8
	panel_style.content_margin_top = 6
	panel_style.content_margin_bottom = 8
	panel_style.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
	panel_style.shadow_size = 10
	add_theme_stylebox_override("panel", panel_style)

	var raiz := VBoxContainer.new()
	raiz.add_theme_constant_override("separation", SEPARACION_TECLAS)
	add_child(raiz)

	_barra_superior = _crear_barra_superior()
	raiz.add_child(_barra_superior)

	# 1. Fila de control de terminal
	var fila_ctrl := _crear_fila()
	raiz.add_child(fila_ctrl)
	_agregar_tecla_especial(fila_ctrl, "TAB", "TAB", _estilo_tecla_especial, COLOR_TEXTO_CIAN, 48.0, true)
	_agregar_tecla_especial(fila_ctrl, "↑", "UP", _estilo_tecla_especial, COLOR_TEXTO, 42.0, true)
	_agregar_tecla_especial(fila_ctrl, "↓", "DOWN", _estilo_tecla_especial, COLOR_TEXTO, 42.0, true)
	_agregar_tecla_especial(fila_ctrl, "→", "RIGHT", _estilo_tecla_especial, COLOR_TEXTO, 42.0, true)
	_agregar_tecla_especial(fila_ctrl, "Ctrl+C", "CTRL_C", _estilo_tecla_danger, Color(0.98, 0.65, 0.70, 1.0), 66.0, true)
	_agregar_tecla_especial(fila_ctrl, "ESC", "ESC", _estilo_tecla_especial, COLOR_TEXTO_CIAN, 48.0, true)

	# 2. Fila numérica y símbolos esenciales
	var fila_num := _crear_fila()
	raiz.add_child(fila_num)
	var simbolos_num: Array[String] = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "/", ".", "-", "_"]
	for ch: String in simbolos_num:
		_agregar_tecla_texto(fila_num, ch, 38.0, true)

	# 3. Filas QWERTY compactas
	var fila_q := _crear_fila()
	raiz.add_child(fila_q)
	for letra: String in ["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"]:
		_agregar_tecla_letra(fila_q, letra)

	var fila_a := _crear_fila()
	raiz.add_child(fila_a)
	var pad_izq := Control.new()
	pad_izq.custom_minimum_size = Vector2(12.0, 0.0)
	fila_a.add_child(pad_izq)
	for letra: String in ["a", "s", "d", "f", "g", "h", "j", "k", "l"]:
		_agregar_tecla_letra(fila_a, letra)
	var pad_der := Control.new()
	pad_der.custom_minimum_size = Vector2(12.0, 0.0)
	fila_a.add_child(pad_der)

	var fila_z := _crear_fila()
	raiz.add_child(fila_z)
	_boton_shift = _crear_boton_base("⇧", 52.0, _estilo_tecla_especial, COLOR_TEXTO_CIAN)
	_boton_shift.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_boton_shift.size_flags_stretch_ratio = 1.35
	_boton_shift.pressed.connect(_alternar_mayusculas)
	fila_z.add_child(_boton_shift)
	for letra: String in ["z", "x", "c", "v", "b", "n", "m"]:
		_agregar_tecla_letra(fila_z, letra)
	var btn_pipe := _agregar_tecla_texto(fila_z, "|", 48.0, true)
	btn_pipe.size_flags_stretch_ratio = 1.25
	btn_pipe.add_theme_color_override("font_color", COLOR_TEXTO_CIAN)

	# 4. Fila inferior: ESPACIO, BACKSPACE, ENTER
	var fila_inf := _crear_fila()
	raiz.add_child(fila_inf)
	var btn_espacio := _crear_boton_base("ESPACIO", 220.0, _estilo_tecla_normal, COLOR_TEXTO_TENUE)
	btn_espacio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_espacio.size_flags_stretch_ratio = 4.2
	btn_espacio.pressed.connect(func() -> void: tecla_texto.emit(" "))
	fila_inf.add_child(btn_espacio)

	var btn_bs := _agregar_tecla_especial(fila_inf, "⌫", "BACKSPACE", _estilo_tecla_especial, COLOR_TEXTO, 72.0, true)
	btn_bs.size_flags_stretch_ratio = 1.25

	var btn_enter := _agregar_tecla_especial(fila_inf, "ENTER", "ENTER", _estilo_tecla_enter, COLOR_TEXTO_CIAN, 92.0, true)
	btn_enter.size_flags_stretch_ratio = 1.6

	reset_size()


func _crear_barra_superior() -> PanelContainer:
	var barra := PanelContainer.new()
	barra.mouse_filter = Control.MOUSE_FILTER_STOP
	barra.mouse_default_cursor_shape = Control.CURSOR_MOVE
	var estilo_barra := _crear_stylebox(COLOR_BARRA, Color(0.133, 0.827, 0.933, 0.22), 1, 5)
	estilo_barra.content_margin_left = 8
	estilo_barra.content_margin_right = 4
	estilo_barra.content_margin_top = 2
	estilo_barra.content_margin_bottom = 2
	barra.add_theme_stylebox_override("panel", estilo_barra)
	barra.gui_input.connect(_on_barra_gui_input)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 6)
	barra.add_child(hbox)

	var titulo := Label.new()
	titulo.text = "⌨ ELYSIUM KEYBOARD"
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	titulo.add_theme_font_size_override("font_size", 11)
	titulo.add_theme_color_override("font_color", COLOR_TEXTO_CIAN)
	hbox.add_child(titulo)

	var btn_cerrar := Button.new()
	btn_cerrar.text = "✕"
	btn_cerrar.focus_mode = Control.FOCUS_NONE
	btn_cerrar.custom_minimum_size = Vector2(26.0, 22.0)
	btn_cerrar.add_theme_font_size_override("font_size", 12)
	btn_cerrar.add_theme_color_override("font_color", COLOR_TEXTO_TENUE)
	btn_cerrar.add_theme_color_override("font_hover_color", COLOR_TEXTO)
	var cerrar_normal := _crear_stylebox(Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), 0, 4)
	var cerrar_hover := _crear_stylebox(COLOR_TECLA_DANGER, Color(0.95, 0.38, 0.48, 0.65), 1, 4)
	btn_cerrar.add_theme_stylebox_override("normal", cerrar_normal)
	btn_cerrar.add_theme_stylebox_override("hover", cerrar_hover)
	btn_cerrar.add_theme_stylebox_override("pressed", cerrar_hover)
	btn_cerrar.add_theme_stylebox_override("focus", cerrar_normal)
	btn_cerrar.pressed.connect(func() -> void: establecer_visible_teclado(false))
	hbox.add_child(btn_cerrar)

	return barra


func _crear_fila() -> HBoxContainer:
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", SEPARACION_TECLAS)
	return fila


func _agregar_tecla_texto(fila: HBoxContainer, caracter: String, ancho_min: float, expandir: bool) -> Button:
	var btn := _crear_boton_base(caracter, ancho_min, _estilo_tecla_normal, COLOR_TEXTO)
	if expandir:
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.pressed.connect(func() -> void: tecla_texto.emit(caracter))
	fila.add_child(btn)
	return btn


func _agregar_tecla_letra(fila: HBoxContainer, letra_min: String) -> Button:
	var btn := _crear_boton_base(letra_min, 38.0, _estilo_tecla_normal, COLOR_TEXTO)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.set_meta("letra_base", letra_min)
	btn.pressed.connect(func() -> void:
		var salida := letra_min.to_upper() if _mayusculas else letra_min
		tecla_texto.emit(salida)
	)
	_botones_letras.append(btn)
	fila.add_child(btn)
	return btn


func _agregar_tecla_especial(
	fila: HBoxContainer,
	etiqueta: String,
	accion: String,
	estilo: StyleBoxFlat,
	color_texto: Color,
	ancho_min: float,
	expandir: bool
) -> Button:
	var btn := _crear_boton_base(etiqueta, ancho_min, estilo, color_texto)
	if expandir:
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.pressed.connect(func() -> void: tecla_especial.emit(accion))
	fila.add_child(btn)
	return btn


func _crear_boton_base(etiqueta: String, ancho_min: float, estilo_normal: StyleBoxFlat, color_texto: Color) -> Button:
	var btn := Button.new()
	btn.text = etiqueta
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = Vector2(ancho_min, ALTO_TECLA)
	btn.add_theme_font_size_override("font_size", 13)
	btn.add_theme_color_override("font_color", color_texto)
	btn.add_theme_color_override("font_hover_color", COLOR_TEXTO)
	btn.add_theme_color_override("font_pressed_color", COLOR_TEXTO)
	btn.add_theme_stylebox_override("normal", estilo_normal)
	btn.add_theme_stylebox_override("hover", _estilo_tecla_hover)
	btn.add_theme_stylebox_override("pressed", _estilo_tecla_pressed)
	btn.add_theme_stylebox_override("focus", estilo_normal)
	return btn


func _alternar_mayusculas() -> void:
	_mayusculas = not _mayusculas
	for btn: Button in _botones_letras:
		var base := str(btn.get_meta("letra_base", ""))
		btn.text = base.to_upper() if _mayusculas else base
	if is_instance_valid(_boton_shift):
		var estilo := _estilo_tecla_shift_activo if _mayusculas else _estilo_tecla_especial
		_boton_shift.add_theme_stylebox_override("normal", estilo)
		_boton_shift.add_theme_stylebox_override("focus", estilo)
		_boton_shift.add_theme_color_override("font_color", COLOR_TEXTO if _mayusculas else COLOR_TEXTO_CIAN)


func _on_barra_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_arrastrando = mb.pressed
			accept_event()
	elif event is InputEventMouseMotion and _arrastrando:
		var mm := event as InputEventMouseMotion
		position = _limitar_posicion(position + mm.relative)
		accept_event()
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed and _touch_index == -1:
			_touch_index = st.index
			_arrastrando = true
			accept_event()
		elif not st.pressed and st.index == _touch_index:
			_touch_index = -1
			_arrastrando = false
			accept_event()
	elif event is InputEventScreenDrag and _arrastrando:
		var sd := event as InputEventScreenDrag
		if sd.index == _touch_index:
			position = _limitar_posicion(position + sd.relative)
			accept_event()


func _limitar_posicion(pos: Vector2) -> Vector2:
	return _limitar_posicion_en_area(pos, _obtener_area_limites())


func _limitar_posicion_en_area(pos: Vector2, limites: Vector2) -> Vector2:
	var tam := _obtener_tamano_efectivo()
	var max_x := maxf(0.0, limites.x - tam.x)
	var max_y := maxf(0.0, limites.y - tam.y)
	return Vector2(clampf(pos.x, 0.0, max_x), clampf(pos.y, 0.0, max_y))


func _obtener_area_limites() -> Vector2:
	var padre := get_parent()
	if padre is Control:
		var tam_padre := (padre as Control).size
		if tam_padre.x > 0.0 and tam_padre.y > 0.0:
			return tam_padre
	if is_inside_tree():
		return get_viewport_rect().size
	return Vector2.ZERO


func _obtener_tamano_efectivo() -> Vector2:
	var min_tam := get_combined_minimum_size()
	return Vector2(maxf(size.x, min_tam.x), maxf(size.y, min_tam.y))


func _inicializar_estilos() -> void:
	_estilo_tecla_normal = _crear_stylebox(COLOR_TECLA_NORMAL, COLOR_BORDE, 1, 5)
	_estilo_tecla_hover = _crear_stylebox(COLOR_TECLA_HOVER, COLOR_BORDE_ACTIVO, 1, 5)
	_estilo_tecla_pressed = _crear_stylebox(COLOR_TECLA_PRESSED, COLOR_BORDE_ACTIVO, 1, 5)
	_estilo_tecla_especial = _crear_stylebox(COLOR_TECLA_ESPECIAL, Color(0.133, 0.827, 0.933, 0.40), 1, 5)
	_estilo_tecla_shift_activo = _crear_stylebox(COLOR_TECLA_PRESSED, COLOR_BORDE_ACTIVO, 1, 5)
	_estilo_tecla_enter = _crear_stylebox(COLOR_TECLA_ENTER, Color(0.133, 0.827, 0.933, 0.65), 1, 5)
	_estilo_tecla_danger = _crear_stylebox(COLOR_TECLA_DANGER, Color(0.95, 0.38, 0.48, 0.45), 1, 5)


func _crear_stylebox(fondo: Color, borde: Color, ancho_borde: int, radio: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fondo
	sb.border_color = borde
	sb.border_width_left = ancho_borde
	sb.border_width_right = ancho_borde
	sb.border_width_top = ancho_borde
	sb.border_width_bottom = ancho_borde
	sb.corner_radius_top_left = radio
	sb.corner_radius_top_right = radio
	sb.corner_radius_bottom_left = radio
	sb.corner_radius_bottom_right = radio
	return sb
