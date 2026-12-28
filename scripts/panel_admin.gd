extends Control

const ESCENA_MENU: String = "res://scenes/menu_principal.tscn"
const ESCENA_ACCESO: String = "res://scenes/pantalla_acceso.tscn"
const PAGE_LIMIT: int = 50
const PLANES_VALIDOS: Array[String] = ["free", "pro", "institution"]

# Paleta Elysium OS
const COLOR_BG: Color = Color("#161b22")
const COLOR_PANEL: Color = Color("#1b212a")
const COLOR_PANEL_ALT: Color = Color("#222936")
const COLOR_BORDER: Color = Color("#2d3748")
const COLOR_ACCENT: Color = Color("#3daee9")
const COLOR_ACCENT_DARK: Color = Color("#1e4b66")
const COLOR_TEXT: Color = Color("#e6edf3")
const COLOR_TEXT_MUTED: Color = Color("#8b949e")
const COLOR_WARN: Color = Color("#f0b849")
const COLOR_ERROR: Color = Color("#f85149")
const COLOR_SUCCESS: Color = Color("#3fb950")

@onready var vbox_main: VBoxContainer = %VBoxMain

var _tab_actual: int = 0
var _btn_tab_resumen: Button = null
var _btn_tab_usuarios: Button = null
var _btn_tab_password: Button = null
var _btn_volver: Button = null
var _label_estado_global: Label = null
var _panel_acceso_denegado: PanelContainer = null
var _panel_aviso_password_header: PanelContainer = null

var _seccion_resumen: Control = null
var _seccion_usuarios: Control = null
var _seccion_password: Control = null

# Resumen
var _kpi_registrados: Label = null
var _kpi_activos_24h: Label = null
var _kpi_activos_7d: Label = null
var _kpi_envios_liga: Label = null
var _vbox_dist_dia: VBoxContainer = null
var _vbox_dist_plan: VBoxContainer = null

# Usuarios
var _input_buscar: LineEdit = null
var _vbox_filas_usuarios: VBoxContainer = null
var _label_paginacion: Label = null
var _btn_pag_anterior: Button = null
var _btn_pag_siguiente: Button = null
var _usuarios_search: String = ""
var _usuarios_offset: int = 0
var _usuarios_total: int = 0

# Cambiar contraseña
var _panel_alerta_must_change: PanelContainer = null
var _input_pwd_actual: LineEdit = null
var _input_pwd_nueva: LineEdit = null
var _input_pwd_confirmar: LineEdit = null
var _label_pwd_estado: Label = null
var _btn_guardar_pwd: Button = null


func _ready() -> void:
	var api: Node = get_node_or_null("/root/ApiClient")
	var autorizado: bool = (
		api != null
		and api.has_method("is_authenticated")
		and bool(api.is_authenticated())
		and api.has_method("is_superadmin")
		and bool(api.is_superadmin())
	)
	if not autorizado:
		call_deferred("_expulsar_a_acceso")
		return
	_construir_ui()
	_conectar_senales_api()
	_actualizar_acceso_y_datos(true)


func _expulsar_a_acceso() -> void:
	get_tree().change_scene_to_file(ESCENA_ACCESO)


func _exit_tree() -> void:
	_desconectar_senales_api()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_on_volver_pressed()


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


func _estilizar_boton(btn: Button, acento: bool = false) -> void:
	if acento:
		btn.add_theme_stylebox_override("normal", _crear_stylebox(COLOR_ACCENT_DARK, COLOR_ACCENT, 1, 5, 14, 7))
		btn.add_theme_stylebox_override("hover", _crear_stylebox(Color("#255f82"), COLOR_ACCENT, 1, 5, 14, 7))
		btn.add_theme_stylebox_override("pressed", _crear_stylebox(COLOR_ACCENT, COLOR_ACCENT, 1, 5, 14, 7))
		btn.add_theme_stylebox_override("focus", _crear_stylebox(COLOR_ACCENT_DARK, COLOR_ACCENT, 2, 5, 14, 7))
		btn.add_theme_stylebox_override("disabled", _crear_stylebox(COLOR_PANEL_ALT, COLOR_BORDER, 1, 5, 14, 7))
		btn.add_theme_color_override("font_color", COLOR_TEXT)
		btn.add_theme_color_override("font_hover_color", Color.WHITE)
		btn.add_theme_color_override("font_disabled_color", COLOR_TEXT_MUTED)
	else:
		btn.add_theme_stylebox_override("normal", _crear_stylebox(COLOR_PANEL_ALT, COLOR_BORDER, 1, 5, 12, 7))
		btn.add_theme_stylebox_override("hover", _crear_stylebox(Color("#2a3342"), COLOR_ACCENT, 1, 5, 12, 7))
		btn.add_theme_stylebox_override("pressed", _crear_stylebox(COLOR_ACCENT_DARK, COLOR_ACCENT, 1, 5, 12, 7))
		btn.add_theme_stylebox_override("focus", _crear_stylebox(COLOR_PANEL_ALT, COLOR_ACCENT, 2, 5, 12, 7))
		btn.add_theme_stylebox_override("disabled", _crear_stylebox(COLOR_PANEL, COLOR_BORDER, 1, 5, 12, 7))
		btn.add_theme_color_override("font_color", COLOR_TEXT)
		btn.add_theme_color_override("font_hover_color", Color.WHITE)
		btn.add_theme_color_override("font_disabled_color", COLOR_TEXT_MUTED)


func _estilizar_input(input: LineEdit) -> void:
	input.add_theme_stylebox_override("normal", _crear_stylebox(COLOR_BG, COLOR_BORDER, 1, 4, 10, 7))
	input.add_theme_stylebox_override("focus", _crear_stylebox(COLOR_BG, COLOR_ACCENT, 1, 4, 10, 7))
	input.add_theme_color_override("font_color", COLOR_TEXT)
	input.add_theme_color_override("font_placeholder_color", COLOR_TEXT_MUTED)


func _construir_ui() -> void:
	# Header
	var header: PanelContainer = PanelContainer.new()
	header.add_theme_stylebox_override("panel", _crear_stylebox(COLOR_PANEL, COLOR_BORDER, 1, 8, 18, 12))
	vbox_main.add_child(header)

	var h_row: HBoxContainer = HBoxContainer.new()
	h_row.add_theme_constant_override("separation", 14)
	header.add_child(h_row)

	var title_box: VBoxContainer = VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 2)
	h_row.add_child(title_box)

	var lbl_title: Label = Label.new()
	lbl_title.text = "ELYSIUM OS // PANEL SUPERADMIN"
	lbl_title.add_theme_color_override("font_color", COLOR_ACCENT)
	lbl_title.add_theme_font_size_override("font_size", 20)
	title_box.add_child(lbl_title)

	var lbl_sub: Label = Label.new()
	lbl_sub.text = "Administración de usuarios, planes y seguridad de cuenta"
	lbl_sub.add_theme_color_override("font_color", COLOR_TEXT_MUTED)
	lbl_sub.add_theme_font_size_override("font_size", 12)
	title_box.add_child(lbl_sub)

	_btn_volver = Button.new()
	_btn_volver.text = "[ VOLVER AL MENÚ ]"
	_btn_volver.pressed.connect(_on_volver_pressed)
	_estilizar_boton(_btn_volver)
	h_row.add_child(_btn_volver)

	# Aviso persistente en cabecera si must_change_password == true
	_panel_aviso_password_header = PanelContainer.new()
	_panel_aviso_password_header.visible = false
	_panel_aviso_password_header.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.24, 0.19, 0.08, 0.95), COLOR_WARN, 1, 6, 14, 8))
	vbox_main.add_child(_panel_aviso_password_header)

	var aviso_pwd_row: HBoxContainer = HBoxContainer.new()
	aviso_pwd_row.add_theme_constant_override("separation", 12)
	_panel_aviso_password_header.add_child(aviso_pwd_row)

	var aviso_pwd_lbl: Label = Label.new()
	aviso_pwd_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	aviso_pwd_lbl.text = "⚠ ACCIÓN REQUERIDA: Debes cambiar tu contraseña temporal antes de operar."
	aviso_pwd_lbl.add_theme_color_override("font_color", COLOR_WARN)
	aviso_pwd_lbl.add_theme_font_size_override("font_size", 13)
	aviso_pwd_row.add_child(aviso_pwd_lbl)

	var btn_ir_pwd: Button = Button.new()
	btn_ir_pwd.text = "CAMBIAR AHORA"
	btn_ir_pwd.pressed.connect(_seleccionar_tab.bind(2))
	_estilizar_boton(btn_ir_pwd)
	aviso_pwd_row.add_child(btn_ir_pwd)

	# Barra de pestañas
	var tab_bar: HBoxContainer = HBoxContainer.new()
	tab_bar.add_theme_constant_override("separation", 10)
	vbox_main.add_child(tab_bar)

	_btn_tab_resumen = Button.new()
	_btn_tab_resumen.text = "1. RESUMEN"
	_btn_tab_resumen.pressed.connect(_seleccionar_tab.bind(0))
	tab_bar.add_child(_btn_tab_resumen)

	_btn_tab_usuarios = Button.new()
	_btn_tab_usuarios.text = "2. USUARIOS"
	_btn_tab_usuarios.pressed.connect(_seleccionar_tab.bind(1))
	tab_bar.add_child(_btn_tab_usuarios)

	_btn_tab_password = Button.new()
	_btn_tab_password.text = "3. CAMBIAR CONTRASEÑA"
	_btn_tab_password.pressed.connect(_seleccionar_tab.bind(2))
	tab_bar.add_child(_btn_tab_password)

	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab_bar.add_child(spacer)

	_label_estado_global = Label.new()
	_label_estado_global.text = ""
	_label_estado_global.add_theme_color_override("font_color", COLOR_TEXT_MUTED)
	_label_estado_global.add_theme_font_size_override("font_size", 12)
	tab_bar.add_child(_label_estado_global)

	# Panel de acceso denegado
	_panel_acceso_denegado = PanelContainer.new()
	_panel_acceso_denegado.visible = false
	_panel_acceso_denegado.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.24, 0.10, 0.10, 0.95), COLOR_ERROR, 1, 8, 22, 20))
	vbox_main.add_child(_panel_acceso_denegado)

	var denied_vbox: VBoxContainer = VBoxContainer.new()
	denied_vbox.add_theme_constant_override("separation", 8)
	_panel_acceso_denegado.add_child(denied_vbox)

	var denied_title: Label = Label.new()
	denied_title.text = "[ ACCESO DENEGADO ]"
	denied_title.add_theme_color_override("font_color", COLOR_ERROR)
	denied_title.add_theme_font_size_override("font_size", 17)
	denied_vbox.add_child(denied_title)

	var denied_msg: Label = Label.new()
	denied_msg.text = "Esta sección requiere una sesión activa con privilegios de superadmin. Puedes volver al menú principal o iniciar sesión con una cuenta autorizada."
	denied_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	denied_msg.add_theme_color_override("font_color", COLOR_TEXT)
	denied_vbox.add_child(denied_msg)

	# Secciones
	_seccion_resumen = _construir_seccion_resumen()
	_seccion_resumen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox_main.add_child(_seccion_resumen)

	_seccion_usuarios = _construir_seccion_usuarios()
	_seccion_usuarios.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox_main.add_child(_seccion_usuarios)

	_seccion_password = _construir_seccion_password()
	_seccion_password.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox_main.add_child(_seccion_password)

	_actualizar_estilo_tabs()


func _construir_seccion_resumen() -> Control:
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 14)
	scroll.add_child(vbox)

	var top_row: HBoxContainer = HBoxContainer.new()
	vbox.add_child(top_row)

	var lbl_sec: Label = Label.new()
	lbl_sec.text = "MÉTRICAS GENERALES"
	lbl_sec.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_sec.add_theme_color_override("font_color", COLOR_TEXT)
	lbl_sec.add_theme_font_size_override("font_size", 15)
	top_row.add_child(lbl_sec)

	var btn_refrescar: Button = Button.new()
	btn_refrescar.text = "[ ACTUALIZAR ]"
	btn_refrescar.pressed.connect(_cargar_overview)
	_estilizar_boton(btn_refrescar, true)
	top_row.add_child(btn_refrescar)

	# KPI Cards
	var kpi_grid: HBoxContainer = HBoxContainer.new()
	kpi_grid.add_theme_constant_override("separation", 14)
	vbox.add_child(kpi_grid)

	_kpi_registrados = _crear_kpi_card(kpi_grid, "Registrados")
	_kpi_activos_24h = _crear_kpi_card(kpi_grid, "Activos 24h")
	_kpi_activos_7d = _crear_kpi_card(kpi_grid, "Activos 7d")
	_kpi_envios_liga = _crear_kpi_card(kpi_grid, "Envíos Liga")

	# Distribuciones
	var dist_row: HBoxContainer = HBoxContainer.new()
	dist_row.add_theme_constant_override("separation", 14)
	vbox.add_child(dist_row)

	var panel_dia: PanelContainer = PanelContainer.new()
	panel_dia.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_dia.add_theme_stylebox_override("panel", _crear_stylebox(COLOR_PANEL, COLOR_BORDER, 1, 8, 16, 14))
	dist_row.add_child(panel_dia)

	var wrap_dia: VBoxContainer = VBoxContainer.new()
	wrap_dia.add_theme_constant_override("separation", 8)
	panel_dia.add_child(wrap_dia)

	var lbl_dia: Label = Label.new()
	lbl_dia.text = "DISTRIBUCIÓN POR DÍA (current_day)"
	lbl_dia.add_theme_color_override("font_color", COLOR_ACCENT)
	lbl_dia.add_theme_font_size_override("font_size", 13)
	wrap_dia.add_child(lbl_dia)

	_vbox_dist_dia = VBoxContainer.new()
	_vbox_dist_dia.add_theme_constant_override("separation", 6)
	wrap_dia.add_child(_vbox_dist_dia)

	var panel_plan: PanelContainer = PanelContainer.new()
	panel_plan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_plan.add_theme_stylebox_override("panel", _crear_stylebox(COLOR_PANEL, COLOR_BORDER, 1, 8, 16, 14))
	dist_row.add_child(panel_plan)

	var wrap_plan: VBoxContainer = VBoxContainer.new()
	wrap_plan.add_theme_constant_override("separation", 8)
	panel_plan.add_child(wrap_plan)

	var lbl_plan: Label = Label.new()
	lbl_plan.text = "DISTRIBUCIÓN POR PLAN"
	lbl_plan.add_theme_color_override("font_color", COLOR_ACCENT)
	lbl_plan.add_theme_font_size_override("font_size", 13)
	wrap_plan.add_child(lbl_plan)

	_vbox_dist_plan = VBoxContainer.new()
	_vbox_dist_plan.add_theme_constant_override("separation", 6)
	wrap_plan.add_child(_vbox_dist_plan)

	return scroll


func _crear_kpi_card(parent: Node, titulo: String) -> Label:
	var panel: PanelContainer = PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _crear_stylebox(COLOR_PANEL, COLOR_BORDER, 1, 8, 16, 14))
	parent.add_child(panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	panel.add_child(vbox)

	var lbl_t: Label = Label.new()
	lbl_t.text = titulo
	lbl_t.add_theme_color_override("font_color", COLOR_TEXT_MUTED)
	lbl_t.add_theme_font_size_override("font_size", 12)
	vbox.add_child(lbl_t)

	var lbl_v: Label = Label.new()
	lbl_v.text = "—"
	lbl_v.add_theme_color_override("font_color", COLOR_ACCENT)
	lbl_v.add_theme_font_size_override("font_size", 28)
	vbox.add_child(lbl_v)
	return lbl_v


func _construir_seccion_usuarios() -> Control:
	var panel: PanelContainer = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _crear_stylebox(COLOR_PANEL, COLOR_BORDER, 1, 8, 16, 14))

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	# Barra de búsqueda
	var search_row: HBoxContainer = HBoxContainer.new()
	search_row.add_theme_constant_override("separation", 10)
	vbox.add_child(search_row)

	_input_buscar = LineEdit.new()
	_input_buscar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_input_buscar.placeholder_text = "Buscar por username..."
	_input_buscar.text_submitted.connect(_on_buscar_submitted)
	_estilizar_input(_input_buscar)
	search_row.add_child(_input_buscar)

	var btn_buscar: Button = Button.new()
	btn_buscar.text = "[ BUSCAR ]"
	btn_buscar.pressed.connect(_on_buscar_pressed)
	_estilizar_boton(btn_buscar, true)
	search_row.add_child(btn_buscar)

	var btn_recargar: Button = Button.new()
	btn_recargar.text = "[ RECARGAR ]"
	btn_recargar.pressed.connect(_cargar_usuarios)
	_estilizar_boton(btn_recargar)
	search_row.add_child(btn_recargar)

	# Cabecera de tabla
	var header_panel: PanelContainer = PanelContainer.new()
	header_panel.add_theme_stylebox_override("panel", _crear_stylebox(COLOR_PANEL_ALT, COLOR_BORDER, 1, 4, 10, 6))
	vbox.add_child(header_panel)

	var th: HBoxContainer = HBoxContainer.new()
	th.add_theme_constant_override("separation", 8)
	header_panel.add_child(th)

	_agregar_celda_header(th, "USERNAME", 170)
	_agregar_celda_header(th, "ROLE", 95)
	_agregar_celda_header(th, "PLAN", 95)
	_agregar_celda_header(th, "DÍA", 50)
	_agregar_celda_header(th, "SESIONES", 75)
	_agregar_celda_header(th, "ACCIONES", 320, true)

	# Lista con scroll
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	vbox.add_child(scroll)

	_vbox_filas_usuarios = VBoxContainer.new()
	_vbox_filas_usuarios.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_vbox_filas_usuarios.add_theme_constant_override("separation", 6)
	scroll.add_child(_vbox_filas_usuarios)

	# Paginación
	var pag_row: HBoxContainer = HBoxContainer.new()
	pag_row.add_theme_constant_override("separation", 12)
	pag_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(pag_row)

	_btn_pag_anterior = Button.new()
	_btn_pag_anterior.text = "[ ANTERIOR ]"
	_btn_pag_anterior.pressed.connect(_on_pag_anterior_pressed)
	_estilizar_boton(_btn_pag_anterior)
	pag_row.add_child(_btn_pag_anterior)

	_label_paginacion = Label.new()
	_label_paginacion.text = "Página 1 / 1 (0 usuarios)"
	_label_paginacion.add_theme_color_override("font_color", COLOR_TEXT_MUTED)
	_label_paginacion.add_theme_font_size_override("font_size", 12)
	pag_row.add_child(_label_paginacion)

	_btn_pag_siguiente = Button.new()
	_btn_pag_siguiente.text = "[ SIGUIENTE ]"
	_btn_pag_siguiente.pressed.connect(_on_pag_siguiente_pressed)
	_estilizar_boton(_btn_pag_siguiente)
	pag_row.add_child(_btn_pag_siguiente)

	return panel


func _agregar_celda_header(parent: Node, texto: String, min_w: float, expand: bool = false) -> void:
	var lbl: Label = Label.new()
	lbl.text = texto
	lbl.custom_minimum_size = Vector2(min_w, 0)
	if expand:
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_color_override("font_color", COLOR_ACCENT)
	lbl.add_theme_font_size_override("font_size", 12)
	parent.add_child(lbl)


func _construir_seccion_password() -> Control:
	var center: CenterContainer = CenterContainer.new()

	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(520, 0)
	panel.add_theme_stylebox_override("panel", _crear_stylebox(COLOR_PANEL, COLOR_BORDER, 1, 8, 24, 20))
	center.add_child(panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	var lbl_t: Label = Label.new()
	lbl_t.text = "CAMBIAR CONTRASEÑA"
	lbl_t.add_theme_color_override("font_color", COLOR_ACCENT)
	lbl_t.add_theme_font_size_override("font_size", 16)
	vbox.add_child(lbl_t)

	_panel_alerta_must_change = PanelContainer.new()
	_panel_alerta_must_change.visible = false
	_panel_alerta_must_change.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.24, 0.19, 0.08, 0.95), COLOR_WARN, 1, 6, 12, 10))
	vbox.add_child(_panel_alerta_must_change)

	var alerta_lbl: Label = Label.new()
	alerta_lbl.text = "Tu cuenta tiene activa la marca must_change_password. Establece una nueva contraseña segura (10–128 caracteres) para continuar operando con normalidad."
	alerta_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	alerta_lbl.add_theme_color_override("font_color", COLOR_WARN)
	alerta_lbl.add_theme_font_size_override("font_size", 12)
	_panel_alerta_must_change.add_child(alerta_lbl)

	var lbl_actual: Label = Label.new()
	lbl_actual.text = "Contraseña actual"
	lbl_actual.add_theme_color_override("font_color", COLOR_TEXT_MUTED)
	lbl_actual.add_theme_font_size_override("font_size", 12)
	vbox.add_child(lbl_actual)

	_input_pwd_actual = LineEdit.new()
	_input_pwd_actual.secret = true
	_input_pwd_actual.max_length = 128
	_input_pwd_actual.placeholder_text = "Contraseña actual"
	_estilizar_input(_input_pwd_actual)
	vbox.add_child(_input_pwd_actual)

	var lbl_nueva: Label = Label.new()
	lbl_nueva.text = "Nueva contraseña (10–128 caracteres)"
	lbl_nueva.add_theme_color_override("font_color", COLOR_TEXT_MUTED)
	lbl_nueva.add_theme_font_size_override("font_size", 12)
	vbox.add_child(lbl_nueva)

	_input_pwd_nueva = LineEdit.new()
	_input_pwd_nueva.secret = true
	_input_pwd_nueva.max_length = 128
	_input_pwd_nueva.placeholder_text = "Nueva contraseña (mínimo 10 caracteres)"
	_estilizar_input(_input_pwd_nueva)
	vbox.add_child(_input_pwd_nueva)

	var lbl_conf: Label = Label.new()
	lbl_conf.text = "Confirmar nueva contraseña"
	lbl_conf.add_theme_color_override("font_color", COLOR_TEXT_MUTED)
	lbl_conf.add_theme_font_size_override("font_size", 12)
	vbox.add_child(lbl_conf)

	_input_pwd_confirmar = LineEdit.new()
	_input_pwd_confirmar.secret = true
	_input_pwd_confirmar.max_length = 128
	_input_pwd_confirmar.placeholder_text = "Repite la nueva contraseña"
	_estilizar_input(_input_pwd_confirmar)
	vbox.add_child(_input_pwd_confirmar)

	_label_pwd_estado = Label.new()
	_label_pwd_estado.text = ""
	_label_pwd_estado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label_pwd_estado.add_theme_color_override("font_color", COLOR_TEXT_MUTED)
	_label_pwd_estado.add_theme_font_size_override("font_size", 12)
	vbox.add_child(_label_pwd_estado)

	_btn_guardar_pwd = Button.new()
	_btn_guardar_pwd.text = "[ ACTUALIZAR CONTRASEÑA ]"
	_btn_guardar_pwd.pressed.connect(_on_guardar_password_pressed)
	_estilizar_boton(_btn_guardar_pwd, true)
	vbox.add_child(_btn_guardar_pwd)

	return center


func _conectar_senales_api() -> void:
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null:
		return
	if api.has_signal("auth_state_changed") and not api.auth_state_changed.is_connected(_on_auth_state_changed):
		api.auth_state_changed.connect(_on_auth_state_changed)
	if api.has_signal("admin_overview_loaded") and not api.admin_overview_loaded.is_connected(_on_admin_overview_loaded):
		api.admin_overview_loaded.connect(_on_admin_overview_loaded)
	if api.has_signal("admin_users_loaded") and not api.admin_users_loaded.is_connected(_on_admin_users_loaded):
		api.admin_users_loaded.connect(_on_admin_users_loaded)
	if api.has_signal("admin_user_updated") and not api.admin_user_updated.is_connected(_on_admin_user_updated):
		api.admin_user_updated.connect(_on_admin_user_updated)
	if api.has_signal("password_changed") and not api.password_changed.is_connected(_on_password_changed):
		api.password_changed.connect(_on_password_changed)
	if api.has_signal("request_failed") and not api.request_failed.is_connected(_on_request_failed):
		api.request_failed.connect(_on_request_failed)


func _desconectar_senales_api() -> void:
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null:
		return
	if api.has_signal("auth_state_changed") and api.auth_state_changed.is_connected(_on_auth_state_changed):
		api.auth_state_changed.disconnect(_on_auth_state_changed)
	if api.has_signal("admin_overview_loaded") and api.admin_overview_loaded.is_connected(_on_admin_overview_loaded):
		api.admin_overview_loaded.disconnect(_on_admin_overview_loaded)
	if api.has_signal("admin_users_loaded") and api.admin_users_loaded.is_connected(_on_admin_users_loaded):
		api.admin_users_loaded.disconnect(_on_admin_users_loaded)
	if api.has_signal("admin_user_updated") and api.admin_user_updated.is_connected(_on_admin_user_updated):
		api.admin_user_updated.disconnect(_on_admin_user_updated)
	if api.has_signal("password_changed") and api.password_changed.is_connected(_on_password_changed):
		api.password_changed.disconnect(_on_password_changed)
	if api.has_signal("request_failed") and api.request_failed.is_connected(_on_request_failed):
		api.request_failed.disconnect(_on_request_failed)


func _es_superadmin() -> bool:
	var api: Node = get_node_or_null("/root/ApiClient")
	return api != null and api.has_method("is_superadmin") and bool(api.is_superadmin())


func _esta_autenticado() -> bool:
	var api: Node = get_node_or_null("/root/ApiClient")
	return api != null and api.has_method("is_authenticated") and bool(api.is_authenticated())


func _debe_cambiar_password() -> bool:
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null or not api.has_method("get_current_user"):
		return false
	var user: Dictionary = api.get_current_user()
	return bool(user.get("must_change_password", false))


func _actualizar_acceso_y_datos(inicial: bool = false) -> void:
	var superadmin: bool = _es_superadmin()
	var autenticado: bool = _esta_autenticado()
	var must_change: bool = _debe_cambiar_password()

	if is_instance_valid(_panel_aviso_password_header):
		_panel_aviso_password_header.visible = autenticado and must_change
	if is_instance_valid(_panel_alerta_must_change):
		_panel_alerta_must_change.visible = autenticado and must_change

	if inicial and must_change and autenticado:
		_tab_actual = 2
	elif not superadmin:
		if autenticado:
			_tab_actual = 2 if must_change else 0
		else:
			_tab_actual = 0

	if is_instance_valid(_btn_tab_resumen):
		_btn_tab_resumen.disabled = not superadmin
	if is_instance_valid(_btn_tab_usuarios):
		_btn_tab_usuarios.disabled = not superadmin
	if is_instance_valid(_btn_tab_password):
		_btn_tab_password.disabled = not autenticado

	if is_instance_valid(_panel_acceso_denegado):
		_panel_acceso_denegado.visible = not superadmin and _tab_actual != 2

	_aplicar_visibilidad_secciones()
	_actualizar_estilo_tabs()

	if superadmin and inicial:
		_cargar_overview()
		_cargar_usuarios()


func _aplicar_visibilidad_secciones() -> void:
	var superadmin: bool = _es_superadmin()
	var autenticado: bool = _esta_autenticado()
	if is_instance_valid(_seccion_resumen):
		_seccion_resumen.visible = superadmin and _tab_actual == 0
	if is_instance_valid(_seccion_usuarios):
		_seccion_usuarios.visible = superadmin and _tab_actual == 1
	if is_instance_valid(_seccion_password):
		_seccion_password.visible = autenticado and _tab_actual == 2
	if is_instance_valid(_panel_acceso_denegado):
		_panel_acceso_denegado.visible = not superadmin and not (autenticado and _tab_actual == 2)


func _actualizar_estilo_tabs() -> void:
	if is_instance_valid(_btn_tab_resumen):
		_estilizar_boton(_btn_tab_resumen, _tab_actual == 0)
	if is_instance_valid(_btn_tab_usuarios):
		_estilizar_boton(_btn_tab_usuarios, _tab_actual == 1)
	if is_instance_valid(_btn_tab_password):
		_estilizar_boton(_btn_tab_password, _tab_actual == 2)


func _seleccionar_tab(idx: int) -> void:
	_tab_actual = idx
	_aplicar_visibilidad_secciones()
	_actualizar_estilo_tabs()
	if _es_superadmin():
		if idx == 0:
			_cargar_overview()
		elif idx == 1:
			_cargar_usuarios()


func _set_estado_global(texto: String, color: Color = COLOR_TEXT_MUTED) -> void:
	if not is_instance_valid(_label_estado_global):
		return
	_label_estado_global.text = texto
	_label_estado_global.add_theme_color_override("font_color", color)


func _cargar_overview() -> void:
	if not _es_superadmin():
		return
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null:
		return
	_set_estado_global("Cargando resumen...", COLOR_ACCENT)
	api.fetch_admin_overview()


func _cargar_usuarios() -> void:
	if not _es_superadmin():
		return
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null:
		return
	_set_estado_global("Cargando usuarios...", COLOR_ACCENT)
	api.fetch_admin_users(_usuarios_search, PAGE_LIMIT, _usuarios_offset)


func _limpiar_hijos(contenedor: Node) -> void:
	if not is_instance_valid(contenedor):
		return
	for child: Node in contenedor.get_children():
		contenedor.remove_child(child)
		child.queue_free()


func _render_distribucion(contenedor: VBoxContainer, raw_data: Variant, prefijo_etiqueta: String = "") -> void:
	_limpiar_hijos(contenedor)
	var items: Array[Dictionary] = []

	if raw_data is Dictionary:
		var d: Dictionary = raw_data as Dictionary
		var keys: Array = d.keys()
		keys.sort_custom(func(a: Variant, b: Variant) -> bool:
			return str(a) < str(b)
		)
		for k: Variant in keys:
			items.append({"label": str(k), "count": int(d[k])})
	elif raw_data is Array:
		for entry: Variant in (raw_data as Array):
			if entry is Dictionary:
				var e: Dictionary = entry as Dictionary
				var label_val: String = str(e.get("plan", e.get("current_day", e.get("day", e.get("key", "?")))))
				var count_val: int = int(e.get("count", e.get("total", e.get("users", 0))))
				items.append({"label": label_val, "count": count_val})

	if items.is_empty():
		var empty_lbl: Label = Label.new()
		empty_lbl.text = "Sin datos registrados."
		empty_lbl.add_theme_color_override("font_color", COLOR_TEXT_MUTED)
		contenedor.add_child(empty_lbl)
		return

	var max_count: int = 1
	for it: Dictionary in items:
		if int(it["count"]) > max_count:
			max_count = int(it["count"])

	for it: Dictionary in items:
		var count: int = int(it["count"])
		var row: HBoxContainer = HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		contenedor.add_child(row)

		var lbl_name: Label = Label.new()
		lbl_name.text = "%s%s" % [prefijo_etiqueta, str(it["label"])]
		lbl_name.custom_minimum_size = Vector2(110, 0)
		lbl_name.add_theme_color_override("font_color", COLOR_TEXT)
		lbl_name.add_theme_font_size_override("font_size", 13)
		row.add_child(lbl_name)

		var bar: ProgressBar = ProgressBar.new()
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.max_value = float(max_count)
		bar.value = float(count)
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 16)
		bar.add_theme_stylebox_override("background", _crear_stylebox(COLOR_BG, COLOR_BORDER, 1, 3, 0, 0))
		bar.add_theme_stylebox_override("fill", _crear_stylebox(COLOR_ACCENT, COLOR_ACCENT, 0, 3, 0, 0))
		row.add_child(bar)

		var lbl_cnt: Label = Label.new()
		lbl_cnt.text = str(count)
		lbl_cnt.custom_minimum_size = Vector2(44, 0)
		lbl_cnt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		lbl_cnt.add_theme_color_override("font_color", COLOR_ACCENT)
		lbl_cnt.add_theme_font_size_override("font_size", 13)
		row.add_child(lbl_cnt)


func _on_admin_overview_loaded(data: Dictionary) -> void:
	if is_instance_valid(_kpi_registrados):
		_kpi_registrados.text = str(int(data.get("total_users", 0)))
	if is_instance_valid(_kpi_activos_24h):
		_kpi_activos_24h.text = str(int(data.get("active_users_24h", 0)))
	if is_instance_valid(_kpi_activos_7d):
		_kpi_activos_7d.text = str(int(data.get("active_users_7d", 0)))
	if is_instance_valid(_kpi_envios_liga):
		_kpi_envios_liga.text = str(int(data.get("total_liga_submissions", 0)))

	_render_distribucion(_vbox_dist_dia, data.get("by_day", {}), "Día ")
	_render_distribucion(_vbox_dist_plan, data.get("by_plan", {}), "")
	_set_estado_global("Resumen actualizado.", COLOR_SUCCESS)


func _on_admin_users_loaded(data: Dictionary) -> void:
	_usuarios_total = int(data.get("total", 0))
	var limit_val: int = maxi(1, int(data.get("limit", PAGE_LIMIT)))
	_usuarios_offset = maxi(0, int(data.get("offset", 0)))
	var users_raw: Variant = data.get("users", [])
	var users: Array = users_raw as Array if users_raw is Array else []

	_limpiar_hijos(_vbox_filas_usuarios)
	if users.is_empty():
		var empty_lbl: Label = Label.new()
		empty_lbl.text = "No se encontraron usuarios."
		empty_lbl.add_theme_color_override("font_color", COLOR_TEXT_MUTED)
		_vbox_filas_usuarios.add_child(empty_lbl)
	else:
		for u_raw: Variant in users:
			if u_raw is Dictionary:
				_agregar_fila_usuario(u_raw as Dictionary)

	var total_pages: int = maxi(1, int(ceil(float(_usuarios_total) / float(limit_val))))
	var current_page: int = int(floor(float(_usuarios_offset) / float(limit_val))) + 1
	if is_instance_valid(_label_paginacion):
		_label_paginacion.text = "Página %d / %d (%d usuarios)" % [current_page, total_pages, _usuarios_total]
	if is_instance_valid(_btn_pag_anterior):
		_btn_pag_anterior.disabled = _usuarios_offset <= 0
	if is_instance_valid(_btn_pag_siguiente):
		_btn_pag_siguiente.disabled = _usuarios_offset + limit_val >= _usuarios_total

	_set_estado_global("%d usuarios cargados." % users.size(), COLOR_SUCCESS)


func _agregar_fila_usuario(u: Dictionary) -> void:
	var user_id: String = str(u.get("id", ""))
	var username: String = str(u.get("username", ""))
	var role: String = str(u.get("role", "player"))
	var plan: String = str(u.get("plan", "free"))
	var current_day: int = int(u.get("current_day", 1))
	var sesiones: int = int(u.get("sesiones_activas", 0))

	var row_panel: PanelContainer = PanelContainer.new()
	row_panel.add_theme_stylebox_override("panel", _crear_stylebox(COLOR_BG, COLOR_BORDER, 1, 4, 10, 6))
	_vbox_filas_usuarios.add_child(row_panel)

	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row_panel.add_child(row)

	var lbl_user: Label = Label.new()
	lbl_user.text = username
	lbl_user.custom_minimum_size = Vector2(170, 0)
	lbl_user.add_theme_color_override("font_color", COLOR_TEXT)
	lbl_user.add_theme_font_size_override("font_size", 13)
	row.add_child(lbl_user)

	var lbl_role: Label = Label.new()
	lbl_role.text = role
	lbl_role.custom_minimum_size = Vector2(95, 0)
	lbl_role.add_theme_color_override("font_color", COLOR_ACCENT if role == "superadmin" else COLOR_TEXT_MUTED)
	lbl_role.add_theme_font_size_override("font_size", 12)
	row.add_child(lbl_role)

	var lbl_plan: Label = Label.new()
	lbl_plan.text = plan
	lbl_plan.custom_minimum_size = Vector2(95, 0)
	lbl_plan.add_theme_color_override("font_color", COLOR_SUCCESS if plan != "free" else COLOR_TEXT_MUTED)
	lbl_plan.add_theme_font_size_override("font_size", 12)
	row.add_child(lbl_plan)

	var lbl_dia: Label = Label.new()
	lbl_dia.text = str(current_day)
	lbl_dia.custom_minimum_size = Vector2(50, 0)
	lbl_dia.add_theme_color_override("font_color", COLOR_TEXT)
	lbl_dia.add_theme_font_size_override("font_size", 12)
	row.add_child(lbl_dia)

	var lbl_ses: Label = Label.new()
	lbl_ses.text = str(sesiones)
	lbl_ses.custom_minimum_size = Vector2(75, 0)
	lbl_ses.add_theme_color_override("font_color", COLOR_TEXT)
	lbl_ses.add_theme_font_size_override("font_size", 12)
	row.add_child(lbl_ses)

	var actions: HBoxContainer = HBoxContainer.new()
	actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_theme_constant_override("separation", 6)
	row.add_child(actions)

	var opt_plan: OptionButton = OptionButton.new()
	opt_plan.custom_minimum_size = Vector2(115, 0)
	var selected_idx: int = 0
	for i: int in range(PLANES_VALIDOS.size()):
		var p: String = PLANES_VALIDOS[i]
		opt_plan.add_item(p, i)
		if p == plan:
			selected_idx = i
	opt_plan.select(selected_idx)
	opt_plan.add_theme_stylebox_override("normal", _crear_stylebox(COLOR_PANEL_ALT, COLOR_BORDER, 1, 4, 8, 5))
	opt_plan.add_theme_color_override("font_color", COLOR_TEXT)
	actions.add_child(opt_plan)

	var btn_plan: Button = Button.new()
	btn_plan.text = "[ APLICAR PLAN ]"
	btn_plan.pressed.connect(func() -> void:
		var chosen_plan: String = PLANES_VALIDOS[clampi(opt_plan.selected, 0, PLANES_VALIDOS.size() - 1)]
		_aplicar_plan_usuario(user_id, username, chosen_plan)
	)
	_estilizar_boton(btn_plan, true)
	actions.add_child(btn_plan)

	var btn_revoke: Button = Button.new()
	btn_revoke.text = "[ REVOCAR SESIONES ]"
	btn_revoke.pressed.connect(_revocar_sesiones_usuario.bind(user_id, username))
	_estilizar_boton(btn_revoke)
	actions.add_child(btn_revoke)


func _aplicar_plan_usuario(user_id: String, username: String, plan: String) -> void:
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null:
		return
	_set_estado_global("Actualizando plan de %s -> %s..." % [username, plan], COLOR_ACCENT)
	api.update_admin_user(user_id, {"plan": plan})


func _revocar_sesiones_usuario(user_id: String, username: String) -> void:
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null:
		return
	_set_estado_global("Revocando sesiones de %s..." % username, COLOR_WARN)
	api.update_admin_user(user_id, {"revoke_sessions": true})


func _on_admin_user_updated(user_id: String, _result: Dictionary) -> void:
	_set_estado_global("Usuario %s actualizado." % user_id, COLOR_SUCCESS)
	_cargar_usuarios()
	_cargar_overview()


func _on_buscar_submitted(_text: String) -> void:
	_on_buscar_pressed()


func _on_buscar_pressed() -> void:
	_usuarios_search = _input_buscar.text.strip_edges() if is_instance_valid(_input_buscar) else ""
	_usuarios_offset = 0
	_cargar_usuarios()


func _on_pag_anterior_pressed() -> void:
	_usuarios_offset = maxi(0, _usuarios_offset - PAGE_LIMIT)
	_cargar_usuarios()


func _on_pag_siguiente_pressed() -> void:
	if _usuarios_offset + PAGE_LIMIT < _usuarios_total:
		_usuarios_offset += PAGE_LIMIT
		_cargar_usuarios()


func _on_guardar_password_pressed() -> void:
	var actual: String = _input_pwd_actual.text if is_instance_valid(_input_pwd_actual) else ""
	var nueva: String = _input_pwd_nueva.text if is_instance_valid(_input_pwd_nueva) else ""
	var confirmar: String = _input_pwd_confirmar.text if is_instance_valid(_input_pwd_confirmar) else ""

	if actual.is_empty():
		_set_pwd_estado("Ingresa tu contraseña actual.", COLOR_ERROR)
		return
	if nueva.length() < 10 or nueva.length() > 128:
		_set_pwd_estado("La nueva contraseña debe tener entre 10 y 128 caracteres.", COLOR_ERROR)
		return
	if nueva != confirmar:
		_set_pwd_estado("La nueva contraseña y su confirmación no coinciden.", COLOR_ERROR)
		return

	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null:
		_set_pwd_estado("ApiClient no disponible.", COLOR_ERROR)
		return

	_btn_guardar_pwd.disabled = true
	_set_pwd_estado("Actualizando contraseña...", COLOR_ACCENT)
	api.change_password(actual, nueva)


func _set_pwd_estado(msg: String, color: Color) -> void:
	if not is_instance_valid(_label_pwd_estado):
		return
	_label_pwd_estado.text = msg
	_label_pwd_estado.add_theme_color_override("font_color", color)


func _on_password_changed(_result: Dictionary) -> void:
	if is_instance_valid(_btn_guardar_pwd):
		_btn_guardar_pwd.disabled = false
	if is_instance_valid(_input_pwd_actual):
		_input_pwd_actual.text = ""
	if is_instance_valid(_input_pwd_nueva):
		_input_pwd_nueva.text = ""
	if is_instance_valid(_input_pwd_confirmar):
		_input_pwd_confirmar.text = ""
	_set_pwd_estado("Contraseña actualizada correctamente.", COLOR_SUCCESS)
	_set_estado_global("Contraseña actualizada.", COLOR_SUCCESS)
	_actualizar_acceso_y_datos(false)


func _on_auth_state_changed(_new_state: int, _user: Dictionary) -> void:
	_actualizar_acceso_y_datos(false)


func _on_request_failed(endpoint: String, _status_code: int, message: String, _is_network_error: bool) -> void:
	if endpoint.begins_with("/api/admin/"):
		_set_estado_global("Error: %s" % message, COLOR_ERROR)
	elif endpoint == "/api/auth/change-password":
		if is_instance_valid(_btn_guardar_pwd):
			_btn_guardar_pwd.disabled = false
		_set_pwd_estado(message, COLOR_ERROR)
		_set_estado_global("Error al cambiar contraseña.", COLOR_ERROR)


func _on_volver_pressed() -> void:
	get_tree().change_scene_to_file(ESCENA_MENU)
