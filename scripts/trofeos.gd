extends Control

const ESCENA_MENU: String = "res://scenes/menu_principal.tscn"
const ICONO_LOCK: String = "res://assets/icons/ui/status_lock.svg"
const ICONO_OK: String = "res://assets/icons/ui/status_ok.svg"

const COLOR_FONDO_CARD_LOCK: Color = Color("141a22")
const COLOR_FONDO_CARD_UNLOCK: Color = Color("1b2533")
const COLOR_BORDE_LOCK: Color = Color("262f3b")
const COLOR_BORDE_ACENTO: Color = Color("3daee9")
const COLOR_TEXTO_PRI: Color = Color("e6edf3")
const COLOR_TEXTO_SEC: Color = Color("b6c2cf")
const COLOR_TEXTO_MUTED: Color = Color("8b949e")
const COLOR_TEXTO_DIM: Color = Color("6e7681")

@onready var etiqueta_usuario: Label = %EtiquetaUsuario
@onready var etiqueta_progreso: Label = %EtiquetaProgreso
@onready var barra_progreso: ProgressBar = %BarraProgreso
@onready var tab_todos: Button = %TabTodos
@onready var tab_historia: Button = %TabHistoria
@onready var tab_incidentes: Button = %TabIncidentes
@onready var grid_trofeos: GridContainer = %GridTrofeos
@onready var boton_volver: Button = %BotonVolver

var _filtro_actual: String = "todos"
var _tex_lock: Texture2D = null
var _tex_ok: Texture2D = null
var _gestor: Node = null


func _ready() -> void:
	if ResourceLoader.exists(ICONO_LOCK):
		_tex_lock = load(ICONO_LOCK) as Texture2D
	if ResourceLoader.exists(ICONO_OK):
		_tex_ok = load(ICONO_OK) as Texture2D

	_gestor = get_node_or_null("/root/GestorLogros")
	if _gestor != null:
		if _gestor.has_method("sincronizar_con_sesion_activa"):
			_gestor.sincronizar_con_sesion_activa()
		if _gestor.has_signal("trofeos_recargados") and not _gestor.trofeos_recargados.is_connected(_on_trofeos_actualizados):
			_gestor.trofeos_recargados.connect(_on_trofeos_actualizados)
		if _gestor.has_signal("trofeo_desbloqueado") and not _gestor.trofeo_desbloqueado.is_connected(_on_trofeo_desbloqueado):
			_gestor.trofeo_desbloqueado.connect(_on_trofeo_desbloqueado)

	tab_todos.pressed.connect(func() -> void: _cambiar_filtro("todos"))
	tab_historia.pressed.connect(func() -> void: _cambiar_filtro("historia"))
	tab_incidentes.pressed.connect(func() -> void: _cambiar_filtro("incidentes"))
	boton_volver.pressed.connect(_on_boton_volver_pressed)

	_estilizar_boton_volver()
	_actualizar_estilos_tabs()
	_cargar_trofeos()
	boton_volver.grab_focus()


func _exit_tree() -> void:
	if _gestor != null:
		if _gestor.has_signal("trofeos_recargados") and _gestor.trofeos_recargados.is_connected(_on_trofeos_actualizados):
			_gestor.trofeos_recargados.disconnect(_on_trofeos_actualizados)
		if _gestor.has_signal("trofeo_desbloqueado") and _gestor.trofeo_desbloqueado.is_connected(_on_trofeo_desbloqueado):
			_gestor.trofeo_desbloqueado.disconnect(_on_trofeo_desbloqueado)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var evento_tecla: InputEventKey = event as InputEventKey
		if evento_tecla.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_on_boton_volver_pressed()
		elif evento_tecla.keycode == KEY_1:
			_cambiar_filtro("todos")
		elif evento_tecla.keycode == KEY_2:
			_cambiar_filtro("historia")
		elif evento_tecla.keycode == KEY_3:
			_cambiar_filtro("incidentes")


func _on_trofeos_actualizados(_espacio_id: String) -> void:
	_cargar_trofeos()


func _on_trofeo_desbloqueado(_id_trofeo: String, _registro: Dictionary) -> void:
	_cargar_trofeos()


func _cambiar_filtro(nuevo_filtro: String) -> void:
	if _filtro_actual == nuevo_filtro:
		return
	_filtro_actual = nuevo_filtro
	_actualizar_estilos_tabs()
	_cargar_trofeos()


func _crear_stylebox(bg: Color, border: Color, radio: int = 8, pad_x: int = 14, pad_y: int = 10, ancho_borde: int = 1) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(ancho_borde)
	sb.set_corner_radius_all(radio)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


func _estilizar_boton_volver() -> void:
	if not is_instance_valid(boton_volver):
		return
	boton_volver.add_theme_font_size_override("font_size", 12)
	boton_volver.add_theme_stylebox_override("normal", _crear_stylebox(Color("141a22"), Color("30363d"), 6, 16, 7))
	boton_volver.add_theme_stylebox_override("hover", _crear_stylebox(Color("1e2938"), COLOR_BORDE_ACENTO, 6, 16, 7))
	boton_volver.add_theme_stylebox_override("pressed", _crear_stylebox(Color("1e2938"), Color("5fc2f4"), 6, 16, 7))
	boton_volver.add_theme_stylebox_override("focus", _crear_stylebox(Color("1e2938"), COLOR_BORDE_ACENTO, 6, 16, 7))
	boton_volver.add_theme_color_override("font_color", COLOR_TEXTO_PRI)
	boton_volver.add_theme_color_override("font_hover_color", Color("ffffff"))
	boton_volver.add_theme_color_override("font_focus_color", Color("ffffff"))


func _estilizar_tab(btn: Button, activo: bool) -> void:
	if not is_instance_valid(btn):
		return
	btn.add_theme_font_size_override("font_size", 12)
	if activo:
		var sb_act: StyleBoxFlat = _crear_stylebox(Color(0.239, 0.682, 0.914, 0.14), COLOR_BORDE_ACENTO, 6, 14, 6)
		btn.add_theme_stylebox_override("normal", sb_act)
		btn.add_theme_stylebox_override("hover", sb_act)
		btn.add_theme_stylebox_override("pressed", sb_act)
		btn.add_theme_stylebox_override("focus", sb_act)
		btn.add_theme_color_override("font_color", Color("ffffff"))
		btn.add_theme_color_override("font_hover_color", Color("ffffff"))
		btn.add_theme_color_override("font_focus_color", Color("ffffff"))
	else:
		var sb_inact: StyleBoxFlat = _crear_stylebox(Color("141a22"), Color("30363d"), 6, 14, 6)
		var sb_hov: StyleBoxFlat = _crear_stylebox(Color("1b212a"), Color(0.239, 0.682, 0.914, 0.55), 6, 14, 6)
		btn.add_theme_stylebox_override("normal", sb_inact)
		btn.add_theme_stylebox_override("hover", sb_hov)
		btn.add_theme_stylebox_override("pressed", sb_hov)
		btn.add_theme_stylebox_override("focus", sb_hov)
		btn.add_theme_color_override("font_color", COLOR_TEXTO_MUTED)
		btn.add_theme_color_override("font_hover_color", COLOR_TEXTO_PRI)
		btn.add_theme_color_override("font_focus_color", COLOR_TEXTO_PRI)


func _actualizar_estilos_tabs() -> void:
	_estilizar_tab(tab_todos, _filtro_actual == "todos")
	_estilizar_tab(tab_historia, _filtro_actual == "historia")
	_estilizar_tab(tab_incidentes, _filtro_actual == "incidentes")


func _cargar_trofeos() -> void:
	if _gestor == null:
		return

	if is_instance_valid(etiqueta_usuario):
		etiqueta_usuario.text = str(_gestor.obtener_etiqueta_usuario_actual())

	var total_all: int = int(_gestor.obtener_total_trofeos("todos"))
	var desb_all: int = int(_gestor.obtener_conteo_desbloqueados("todos"))
	var total_hist: int = int(_gestor.obtener_total_trofeos("historia"))
	var desb_hist: int = int(_gestor.obtener_conteo_desbloqueados("historia"))
	var total_inc: int = int(_gestor.obtener_total_trofeos("incidentes"))
	var desb_inc: int = int(_gestor.obtener_conteo_desbloqueados("incidentes"))

	tab_todos.text = "Todos (%d/%d)" % [desb_all, total_all]
	tab_historia.text = "Historia (%d/%d)" % [desb_hist, total_hist]
	tab_incidentes.text = "Incidentes (%d/%d)" % [desb_inc, total_inc]

	var total_cat: int = int(_gestor.obtener_total_trofeos(_filtro_actual))
	var desb_cat: int = int(_gestor.obtener_conteo_desbloqueados(_filtro_actual))
	var pts_desb: int = int(_gestor.obtener_puntos_desbloqueados(_filtro_actual))
	var pts_tot: int = int(_gestor.obtener_puntos_totales(_filtro_actual))
	var pct: int = roundi((float(desb_cat) / float(maxi(1, total_cat))) * 100.0)

	etiqueta_progreso.text = "%d / %d desbloqueados (%d%%)  ·  %d / %d pts" % [desb_cat, total_cat, pct, pts_desb, pts_tot]
	barra_progreso.max_value = float(maxi(1, total_cat))
	barra_progreso.value = float(desb_cat)

	for hijo in grid_trofeos.get_children():
		hijo.queue_free()

	var ids: Array[String] = _gestor.obtener_ids_por_categoria(_filtro_actual)
	for id_trofeo: String in ids:
		var info: Dictionary = _gestor.CATALOGO_TROFEOS[id_trofeo] as Dictionary
		var obtenido: bool = bool(_gestor.esta_desbloqueado(id_trofeo))
		var reg: Dictionary = _gestor.obtener_registro_desbloqueo(id_trofeo)
		grid_trofeos.add_child(_crear_tarjeta_trofeo(info, obtenido, reg))


func _crear_tarjeta_trofeo(info: Dictionary, obtenido: bool, reg: Dictionary) -> PanelContainer:
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.custom_minimum_size = Vector2(0, 108)

	var sb: StyleBoxFlat
	if obtenido:
		sb = _crear_stylebox(COLOR_FONDO_CARD_UNLOCK, Color(COLOR_BORDE_ACENTO.r, COLOR_BORDE_ACENTO.g, COLOR_BORDE_ACENTO.b, 0.85), 8, 14, 11, 1)
		sb.shadow_color = Color(0.239, 0.682, 0.914, 0.14)
		sb.shadow_size = 8
	else:
		sb = _crear_stylebox(COLOR_FONDO_CARD_LOCK, COLOR_BORDE_LOCK, 8, 14, 11, 1)
	card.add_theme_stylebox_override("panel", sb)

	var fila: HBoxContainer = HBoxContainer.new()
	fila.add_theme_constant_override("separation", 12)
	card.add_child(fila)

	# Badge de icono (candado si bloqueado, check iluminado si desbloqueado)
	var icon_box: PanelContainer = PanelContainer.new()
	icon_box.custom_minimum_size = Vector2(40, 40)
	icon_box.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var sb_icon: StyleBoxFlat = _crear_stylebox(
		Color(0.239, 0.682, 0.914, 0.14) if obtenido else Color("1b212a"),
		COLOR_BORDE_ACENTO if obtenido else COLOR_BORDE_LOCK,
		8, 6, 6, 1
	)
	icon_box.add_theme_stylebox_override("panel", sb_icon)
	var center_icon: CenterContainer = CenterContainer.new()
	icon_box.add_child(center_icon)
	var tex_rect: TextureRect = TextureRect.new()
	tex_rect.custom_minimum_size = Vector2(20, 20)
	tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if obtenido and _tex_ok != null:
		tex_rect.texture = _tex_ok
		tex_rect.modulate = COLOR_BORDE_ACENTO
	elif _tex_lock != null:
		tex_rect.texture = _tex_lock
		tex_rect.modulate = Color(0.545, 0.58, 0.62, 0.55)
	center_icon.add_child(tex_rect)
	fila.add_child(icon_box)

	# Columna de contenido
	var col: VBoxContainer = VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 4)
	fila.add_child(col)

	var cabecera: HBoxContainer = HBoxContainer.new()
	cabecera.add_theme_constant_override("separation", 8)
	col.add_child(cabecera)

	var titulo: Label = Label.new()
	titulo.text = str(info.get("titulo", ""))
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titulo.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	titulo.add_theme_font_size_override("font_size", 14)
	titulo.add_theme_color_override("font_color", COLOR_TEXTO_PRI if obtenido else COLOR_TEXTO_MUTED)
	cabecera.add_child(titulo)

	var rareza_key: String = str(info.get("rareza", "comun"))
	var rareza_txt: String = str(_gestor.ETIQUETAS_RAREZA.get(rareza_key, "Común"))
	var rareza_col: Color = _gestor.COLORES_RAREZA.get(rareza_key, COLOR_TEXTO_MUTED) as Color
	var puntos: int = int(info.get("puntos", 0))

	var pill_pts: PanelContainer = PanelContainer.new()
	pill_pts.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pill_pts.add_theme_stylebox_override("panel", _crear_stylebox(
		Color(rareza_col.r, rareza_col.g, rareza_col.b, 0.14 if obtenido else 0.06),
		Color(rareza_col.r, rareza_col.g, rareza_col.b, 0.65 if obtenido else 0.25),
		4, 7, 2, 1
	))
	var lbl_pts: Label = Label.new()
	lbl_pts.text = "%s · %d pts" % [rareza_txt, puntos]
	lbl_pts.add_theme_font_size_override("font_size", 10)
	lbl_pts.add_theme_color_override("font_color", rareza_col if obtenido else COLOR_TEXTO_DIM)
	pill_pts.add_child(lbl_pts)
	cabecera.add_child(pill_pts)

	var desc: Label = Label.new()
	desc.text = str(info.get("descripcion", ""))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", 11)
	desc.add_theme_color_override("font_color", COLOR_TEXTO_SEC if obtenido else COLOR_TEXTO_DIM)
	col.add_child(desc)

	var pie: HBoxContainer = HBoxContainer.new()
	pie.add_theme_constant_override("separation", 8)
	col.add_child(pie)

	var cat_key: String = str(info.get("categoria", "historia"))
	var cat_txt: String = str(_gestor.ETIQUETAS_CATEGORIA.get(cat_key, "Historia")).to_upper()
	var lbl_criterio: Label = Label.new()
	lbl_criterio.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_criterio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_criterio.text = "[%s] %s" % [cat_txt, str(info.get("criterio", ""))]
	lbl_criterio.add_theme_font_size_override("font_size", 10)
	lbl_criterio.add_theme_color_override("font_color", COLOR_TEXTO_MUTED if obtenido else COLOR_TEXTO_DIM)
	pie.add_child(lbl_criterio)

	var lbl_estado: Label = Label.new()
	lbl_estado.add_theme_font_size_override("font_size", 10)
	if obtenido:
		var fecha: String = str(reg.get("fecha", ""))
		lbl_estado.text = "Desbloqueado · %s" % fecha if not fecha.is_empty() else "Desbloqueado"
		lbl_estado.add_theme_color_override("font_color", COLOR_BORDE_ACENTO)
	else:
		lbl_estado.text = "Bloqueado"
		lbl_estado.add_theme_color_override("font_color", COLOR_TEXTO_DIM)
	pie.add_child(lbl_estado)

	return card


func _on_boton_volver_pressed() -> void:
	get_tree().change_scene_to_file(ESCENA_MENU)
