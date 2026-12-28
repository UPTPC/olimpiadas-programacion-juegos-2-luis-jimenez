class_name LigaAppArchivos
extends PanelContainer

## Explorador de archivos estilo Dolphin aislado para Elysium OS // Sector Siete.
## Mantiene su propio _cwd_local para no alterar el cwd de la terminal.

signal archivo_abierto(ruta: String, contenido: String)

const COL_BG: Color = Color("#141a22")
const COL_BAR: Color = Color("#1b212a")
const COL_ITEM: Color = Color("#161b22")
const COL_ITEM_HOVER: Color = Color("#1f2937")
const COL_ITEM_ACTIVE: Color = Color("#193044")
const COL_BORDER: Color = Color("#30363d")
const COL_ACCENT: Color = Color("#3daee9")
const COL_TEXT: Color = Color("#e6edf3")
const COL_MUTED: Color = Color("#8b949e")
const COL_ERR: Color = Color("#f85149")

const RUTA_ICO_BASE: String = "res://assets/icons/dolphin/"
const FUENTE_MONO: FontFile = preload("res://assets/fonts/JetBrainsMono-VariableFont_wght.ttf")

const LUGARES_SIDEBAR: Array[Dictionary] = [
	{"nombre": "Inicio (~)", "ruta": "/home/operador", "icono": RUTA_ICO_BASE + "folder_home.svg"},
	{"nombre": "Documentos", "ruta": "/home/operador/Documentos", "icono": RUTA_ICO_BASE + "folder_documents.svg"},
	{"nombre": "Descargas", "ruta": "/home/operador/Descargas", "icono": RUTA_ICO_BASE + "folder_downloads.svg"},
	{"nombre": "Capturas", "ruta": "/home/operador/capturas", "icono": RUTA_ICO_BASE + "folder_default.svg"},
	{"nombre": "Logs (/var/log)", "ruta": "/var/log", "icono": RUTA_ICO_BASE + "file_log.svg"},
	{"nombre": "Sistema (/etc)", "ruta": "/etc", "icono": RUTA_ICO_BASE + "folder_default.svg"},
	{"nombre": "Sector 7 (/opt/sector7)", "ruta": "/opt/sector7", "icono": RUTA_ICO_BASE + "file_ctf.svg"},
	{"nombre": "Raíz (/)", "ruta": "/", "icono": RUTA_ICO_BASE + "drive_root.svg"},
]

var _fs: RefCounted = null
var _cwd_local: String = "/home/operador"
var _historial_atras: Array[String] = []
var _mostrar_ocultos: bool = false
var _ruta_seleccionada: String = ""
var _ui_lista: bool = false

var _btn_back: Button = null
var _btn_up: Button = null
var _btn_refresh: Button = null
var _btn_hidden: Button = null
var _campo_ruta: LineEdit = null
var _vbox_items: VBoxContainer = null
var _lbl_estado_conteo: Label = null
var _lbl_estado_ruta: Label = null
var _botones_lugares: Dictionary = {}
var _cache_iconos: Dictionary = {}


func _ready() -> void:
	_construir_ui()
	if _fs != null:
		refrescar()


func configurar(fs: RefCounted) -> void:
	_fs = fs
	_historial_atras.clear()
	_ruta_seleccionada = ""
	_construir_ui()
	if _fs != null and _fs.has_method("get_home"):
		_cwd_local = str(_fs.call("get_home"))
	else:
		_cwd_local = "/home/operador"
	refrescar()


func refrescar() -> void:
	_construir_ui()
	if _vbox_items == null:
		return
	for hijo: Node in _vbox_items.get_children():
		hijo.queue_free()

	_actualizar_estado_lugares()

	if _fs == null:
		_campo_ruta.text = "(sin VFS)"
		_btn_back.disabled = true
		_btn_up.disabled = true
		_lbl_estado_conteo.text = "0 elementos"
		_lbl_estado_ruta.text = "Sistema de archivos no conectado."
		return

	_campo_ruta.text = _cwd_local
	_btn_back.disabled = _historial_atras.is_empty()
	_btn_up.disabled = (_cwd_local == "/")

	var res: Dictionary = _fs.call("listar_directorio", _cwd_local, _mostrar_ocultos, false) as Dictionary
	if not bool(res.get("ok", false)):
		var lbl_err: Label = Label.new()
		lbl_err.text = str(res.get("error", "No se pudo listar el directorio."))
		lbl_err.add_theme_color_override("font_color", COL_ERR)
		lbl_err.add_theme_font_size_override("font_size", 12)
		lbl_err.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_vbox_items.add_child(lbl_err)
		_lbl_estado_conteo.text = "0 elementos"
		_lbl_estado_ruta.text = _cwd_local
		return

	var entries: Array = res.get("entries", []) as Array
	var conteo: int = 0
	for item_v: Variant in entries:
		var item: Dictionary = item_v as Dictionary
		var nombre: String = str(item.get("name", ""))
		if nombre == "." or nombre == "..":
			continue
		var es_dir: bool = bool(item.get("is_dir", false))
		var ruta_abs: String = _combinar_ruta(_cwd_local, nombre)
		_vbox_items.add_child(_crear_fila_item(nombre, ruta_abs, es_dir))
		conteo += 1

	if conteo == 0:
		var lbl_vacio: Label = Label.new()
		lbl_vacio.text = "  (directorio vacío)"
		lbl_vacio.add_theme_color_override("font_color", COL_MUTED)
		lbl_vacio.add_theme_font_size_override("font_size", 12)
		_vbox_items.add_child(lbl_vacio)

	_lbl_estado_conteo.text = "1 elemento" if conteo == 1 else "%d elementos" % conteo
	if _ruta_seleccionada.is_empty():
		_lbl_estado_ruta.text = _formatear_ruta_display(_cwd_local)
	else:
		_lbl_estado_ruta.text = _ruta_seleccionada


func _construir_ui() -> void:
	if _ui_lista:
		return
	_ui_lista = true

	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL

	var sb_panel: StyleBoxFlat = _crear_estilo(COL_BG, COL_BORDER, 1, 4, 8, 8)
	add_theme_stylebox_override("panel", sb_panel)

	var root: VBoxContainer = VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 6)
	add_child(root)

	# 1. Barra superior (Toolbar estilo Dolphin)
	var bar_panel: PanelContainer = PanelContainer.new()
	bar_panel.add_theme_stylebox_override("panel", _crear_estilo(COL_BAR, COL_BORDER, 1, 4, 6, 4))
	root.add_child(bar_panel)

	var bar: HBoxContainer = HBoxContainer.new()
	bar.add_theme_constant_override("separation", 4)
	bar_panel.add_child(bar)

	_btn_back = _crear_boton_icono("go-previous.svg", "Atrás")
	_btn_back.disabled = true
	_btn_back.pressed.connect(_on_atras_pressed)
	bar.add_child(_btn_back)

	_btn_up = _crear_boton_icono("go-up.svg", "Subir al directorio padre")
	_btn_up.pressed.connect(_on_subir_pressed)
	bar.add_child(_btn_up)

	_btn_refresh = _crear_boton_icono("view-refresh.svg", "Actualizar listado")
	_btn_refresh.pressed.connect(refrescar)
	bar.add_child(_btn_refresh)

	_campo_ruta = LineEdit.new()
	_campo_ruta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_campo_ruta.text = _cwd_local
	_campo_ruta.placeholder_text = "/home/operador"
	_campo_ruta.add_theme_font_override("font", FUENTE_MONO)
	_campo_ruta.add_theme_font_size_override("font_size", 11)
	_campo_ruta.add_theme_color_override("font_color", COL_TEXT)
	_campo_ruta.add_theme_stylebox_override("normal", _crear_estilo(COL_ITEM, COL_BORDER, 1, 3, 8, 3))
	_campo_ruta.add_theme_stylebox_override("focus", _crear_estilo(COL_ITEM, COL_ACCENT, 1, 3, 8, 3))
	_campo_ruta.text_submitted.connect(_on_ruta_submitted)
	bar.add_child(_campo_ruta)

	_btn_hidden = Button.new()
	_btn_hidden.text = ".*"
	_btn_hidden.toggle_mode = true
	_btn_hidden.button_pressed = _mostrar_ocultos
	_btn_hidden.focus_mode = Control.FOCUS_NONE
	_btn_hidden.custom_minimum_size = Vector2(30, 26)
	_btn_hidden.tooltip_text = "Mostrar u ocultar archivos ocultos (.*)"
	_btn_hidden.add_theme_font_override("font", FUENTE_MONO)
	_btn_hidden.add_theme_font_size_override("font_size", 11)
	_btn_hidden.add_theme_color_override("font_color", COL_MUTED)
	_btn_hidden.add_theme_color_override("font_pressed_color", COL_ACCENT)
	_btn_hidden.add_theme_color_override("font_hover_color", COL_TEXT)
	_btn_hidden.add_theme_stylebox_override("normal", _crear_estilo(COL_ITEM, COL_BORDER, 1, 3, 6, 2))
	_btn_hidden.add_theme_stylebox_override("hover", _crear_estilo(COL_ITEM_HOVER, COL_ACCENT, 1, 3, 6, 2))
	_btn_hidden.add_theme_stylebox_override("pressed", _crear_estilo(COL_ITEM_ACTIVE, COL_ACCENT, 1, 3, 6, 2))
	_btn_hidden.toggled.connect(_on_ocultos_toggled)
	bar.add_child(_btn_hidden)

	# 2. Cuerpo principal: barra lateral "Lugares" + listado derecho
	var cuerpo: HBoxContainer = HBoxContainer.new()
	cuerpo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cuerpo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cuerpo.add_theme_constant_override("separation", 6)
	root.add_child(cuerpo)

	# Barra lateral izquierda "Lugares" (compacta ~148 px)
	var sidebar_panel: PanelContainer = PanelContainer.new()
	sidebar_panel.custom_minimum_size = Vector2(148, 0)
	sidebar_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sidebar_panel.add_theme_stylebox_override("panel", _crear_estilo(COL_BAR, COL_BORDER, 1, 4, 4, 6))
	cuerpo.add_child(sidebar_panel)

	var sidebar_scroll: ScrollContainer = ScrollContainer.new()
	sidebar_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sidebar_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sidebar_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sidebar_panel.add_child(sidebar_scroll)

	var sidebar_vbox: VBoxContainer = VBoxContainer.new()
	sidebar_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sidebar_vbox.add_theme_constant_override("separation", 2)
	sidebar_scroll.add_child(sidebar_vbox)

	var lbl_lugares: Label = Label.new()
	lbl_lugares.text = "Lugares"
	lbl_lugares.add_theme_color_override("font_color", COL_MUTED)
	lbl_lugares.add_theme_font_size_override("font_size", 10)
	var lbl_margin: MarginContainer = MarginContainer.new()
	lbl_margin.add_theme_constant_override("margin_left", 6)
	lbl_margin.add_theme_constant_override("margin_bottom", 2)
	lbl_margin.add_child(lbl_lugares)
	sidebar_vbox.add_child(lbl_margin)

	_botones_lugares.clear()
	for lugar: Dictionary in LUGARES_SIDEBAR:
		var ruta_lugar: String = str(lugar.get("ruta", "/"))
		var nombre_lugar: String = str(lugar.get("nombre", ruta_lugar))
		var ico_lugar: String = str(lugar.get("icono", RUTA_ICO_BASE + "folder_default.svg"))
		var btn_lugar: Button = _crear_boton_lugar(nombre_lugar, ico_lugar, ruta_lugar)
		sidebar_vbox.add_child(btn_lugar)
		_botones_lugares[ruta_lugar] = btn_lugar

	# Área derecha: encabezado + lista con scroll
	var lista_panel: PanelContainer = PanelContainer.new()
	lista_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lista_panel.add_theme_stylebox_override("panel", _crear_estilo(COL_ITEM, COL_BORDER, 1, 4, 4, 4))
	cuerpo.add_child(lista_panel)

	var lista_vbox: VBoxContainer = VBoxContainer.new()
	lista_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lista_vbox.add_theme_constant_override("separation", 3)
	lista_panel.add_child(lista_vbox)

	# Encabezado de columnas
	var header: HBoxContainer = HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	var header_margin: MarginContainer = MarginContainer.new()
	header_margin.add_theme_constant_override("margin_left", 10)
	header_margin.add_theme_constant_override("margin_right", 10)
	header_margin.add_theme_constant_override("margin_top", 2)
	header_margin.add_theme_constant_override("margin_bottom", 2)
	header_margin.add_child(header)
	lista_vbox.add_child(header_margin)

	var hdr_nom: Label = Label.new()
	hdr_nom.text = "Nombre"
	hdr_nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_nom.add_theme_color_override("font_color", COL_MUTED)
	hdr_nom.add_theme_font_size_override("font_size", 10)
	header.add_child(hdr_nom)

	var hdr_tipo: Label = Label.new()
	hdr_tipo.text = "Tipo"
	hdr_tipo.custom_minimum_size = Vector2(46, 0)
	hdr_tipo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr_tipo.add_theme_color_override("font_color", COL_MUTED)
	hdr_tipo.add_theme_font_size_override("font_size", 10)
	header.add_child(hdr_tipo)

	var hdr_tam: Label = Label.new()
	hdr_tam.text = "Tamaño"
	hdr_tam.custom_minimum_size = Vector2(62, 0)
	hdr_tam.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hdr_tam.add_theme_color_override("font_color", COL_MUTED)
	hdr_tam.add_theme_font_size_override("font_size", 10)
	header.add_child(hdr_tam)

	var sep: HSeparator = HSeparator.new()
	sep.add_theme_color_override("separator", COL_BORDER)
	lista_vbox.add_child(sep)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lista_vbox.add_child(scroll)

	_vbox_items = VBoxContainer.new()
	_vbox_items.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_vbox_items.add_theme_constant_override("separation", 2)
	scroll.add_child(_vbox_items)

	# 3. Barra de estado inferior
	var status_panel: PanelContainer = PanelContainer.new()
	status_panel.add_theme_stylebox_override("panel", _crear_estilo(COL_BAR, COL_BORDER, 1, 3, 8, 3))
	root.add_child(status_panel)

	var status_bar: HBoxContainer = HBoxContainer.new()
	status_bar.add_theme_constant_override("separation", 10)
	status_panel.add_child(status_bar)

	_lbl_estado_conteo = Label.new()
	_lbl_estado_conteo.text = "0 elementos"
	_lbl_estado_conteo.add_theme_color_override("font_color", COL_MUTED)
	_lbl_estado_conteo.add_theme_font_size_override("font_size", 11)
	status_bar.add_child(_lbl_estado_conteo)

	_lbl_estado_ruta = Label.new()
	_lbl_estado_ruta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_estado_ruta.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_lbl_estado_ruta.clip_text = true
	_lbl_estado_ruta.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_lbl_estado_ruta.text = _cwd_local
	_lbl_estado_ruta.add_theme_font_override("font", FUENTE_MONO)
	_lbl_estado_ruta.add_theme_color_override("font_color", COL_ACCENT)
	_lbl_estado_ruta.add_theme_font_size_override("font_size", 10)
	status_bar.add_child(_lbl_estado_ruta)


func _crear_boton_lugar(nombre: String, ruta_icono: String, ruta_destino: String) -> Button:
	var btn: Button = Button.new()
	btn.text = nombre
	btn.icon = _cargar_icono(ruta_icono)
	btn.expand_icon = true
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.focus_mode = Control.FOCUS_NONE
	btn.clip_text = true
	btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	btn.tooltip_text = ruta_destino
	btn.custom_minimum_size = Vector2(0, 26)
	btn.add_theme_constant_override("icon_max_width", 15)
	btn.add_theme_constant_override("h_separation", 6)
	btn.add_theme_font_size_override("font_size", 11)
	btn.add_theme_color_override("font_color", COL_TEXT)
	btn.add_theme_color_override("font_hover_color", COL_TEXT)
	btn.add_theme_stylebox_override("normal", _crear_estilo(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 4, 6, 3))
	btn.add_theme_stylebox_override("hover", _crear_estilo(COL_ITEM_HOVER, COL_BORDER, 1, 4, 6, 3))
	btn.add_theme_stylebox_override("pressed", _crear_estilo(COL_ITEM_ACTIVE, COL_ACCENT, 1, 4, 6, 3))
	btn.pressed.connect(_on_lugar_pressed.bind(ruta_destino))
	return btn


func _actualizar_estado_lugares() -> void:
	for ruta_v: Variant in _botones_lugares.keys():
		var ruta_lugar: String = str(ruta_v)
		var btn: Button = _botones_lugares[ruta_v] as Button
		if btn == null:
			continue
		var activo: bool = (_cwd_local == ruta_lugar)
		if activo:
			btn.add_theme_stylebox_override("normal", _crear_estilo(COL_ITEM_ACTIVE, COL_ACCENT, 1, 4, 6, 3))
			btn.add_theme_color_override("font_color", COL_ACCENT)
		else:
			btn.add_theme_stylebox_override("normal", _crear_estilo(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 4, 6, 3))
			btn.add_theme_color_override("font_color", COL_TEXT)


func _crear_fila_item(nombre: String, ruta_abs: String, es_dir: bool) -> Button:
	var btn: Button = Button.new()
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = Vector2(0, 28)

	var seleccionado: bool = (not es_dir and _ruta_seleccionada == ruta_abs)
	var bg_norm: Color = COL_ITEM_ACTIVE if seleccionado else Color(0, 0, 0, 0)
	var brd_norm: Color = COL_ACCENT if seleccionado else Color(0, 0, 0, 0)
	var brd_w: int = 1 if seleccionado else 0
	btn.add_theme_stylebox_override("normal", _crear_estilo(bg_norm, brd_norm, brd_w, 3, 6, 3))
	btn.add_theme_stylebox_override("hover", _crear_estilo(COL_ITEM_HOVER, COL_BORDER, 1, 3, 6, 3))
	btn.add_theme_stylebox_override("pressed", _crear_estilo(COL_ITEM_ACTIVE, COL_ACCENT, 1, 3, 6, 3))
	btn.add_theme_stylebox_override("focus", _crear_estilo(COL_ITEM_HOVER, COL_BORDER, 1, 3, 6, 3))

	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hbox.offset_left = 8
	hbox.offset_right = -8
	hbox.add_theme_constant_override("separation", 8)
	btn.add_child(hbox)

	var ico: TextureRect = TextureRect.new()
	ico.texture = _obtener_icono_item(nombre, es_dir)
	ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ico.custom_minimum_size = Vector2(16, 16)
	hbox.add_child(ico)

	var lbl_nom: Label = Label.new()
	lbl_nom.text = nombre
	lbl_nom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl_nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_nom.clip_text = true
	lbl_nom.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	lbl_nom.add_theme_color_override("font_color", COL_ACCENT if es_dir else COL_TEXT)
	lbl_nom.add_theme_font_size_override("font_size", 12)
	hbox.add_child(lbl_nom)

	var badge_txt: String = _obtener_badge_tipo(nombre, es_dir)
	var badge_panel: PanelContainer = PanelContainer.new()
	badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge_panel.custom_minimum_size = Vector2(46, 0)
	var badge_color: Color = COL_ACCENT if es_dir else COL_MUTED
	if not es_dir and (badge_txt == "RAW" or badge_txt == "CTF" or badge_txt == "PCAP"):
		badge_color = COL_ACCENT
	badge_panel.add_theme_stylebox_override("panel", _crear_estilo(COL_BAR, COL_BORDER, 1, 3, 4, 1))
	var lbl_tipo: Label = Label.new()
	lbl_tipo.text = badge_txt
	lbl_tipo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl_tipo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_tipo.add_theme_color_override("font_color", badge_color)
	lbl_tipo.add_theme_font_size_override("font_size", 9)
	badge_panel.add_child(lbl_tipo)
	hbox.add_child(badge_panel)

	var lbl_tam: Label = Label.new()
	lbl_tam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl_tam.custom_minimum_size = Vector2(62, 0)
	lbl_tam.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lbl_tam.add_theme_color_override("font_color", COL_MUTED)
	lbl_tam.add_theme_font_size_override("font_size", 11)
	if es_dir:
		lbl_tam.text = "—"
		btn.pressed.connect(_on_dir_pressed.bind(ruta_abs))
	else:
		var tam_txt: String = _obtener_texto_tamano(ruta_abs)
		lbl_tam.text = tam_txt if not tam_txt.is_empty() else "0 B"
		btn.pressed.connect(_on_archivo_pressed.bind(ruta_abs))
	hbox.add_child(lbl_tam)

	return btn


func _obtener_icono_item(nombre: String, es_dir: bool) -> Texture2D:
	if es_dir:
		return _cargar_icono(RUTA_ICO_BASE + "folder_default.svg")
	var ext: String = nombre.get_extension().to_lower()
	match ext:
		"log":
			return _cargar_icono(RUTA_ICO_BASE + "file_log.svg")
		"md":
			return _cargar_icono(RUTA_ICO_BASE + "file_md.svg")
		"raw", "ctf", "pcap":
			return _cargar_icono(RUTA_ICO_BASE + "file_ctf.svg")
		_:
			return _cargar_icono(RUTA_ICO_BASE + "file_txt.svg")


func _obtener_badge_tipo(nombre: String, es_dir: bool) -> String:
	if es_dir:
		return "DIR"
	var ext: String = nombre.get_extension().to_upper()
	if ext.is_empty():
		return "FILE"
	if ext.length() > 5:
		return ext.substr(0, 5)
	return ext


func _cargar_icono(ruta: String) -> Texture2D:
	if _cache_iconos.has(ruta):
		return _cache_iconos[ruta] as Texture2D
	var tex: Texture2D = load(ruta) as Texture2D
	_cache_iconos[ruta] = tex
	return tex


func _obtener_texto_tamano(ruta_abs: String) -> String:
	if _fs == null or not _fs.has_method("obtener_metadatos_archivo"):
		return ""
	var meta: Dictionary = _fs.call("obtener_metadatos_archivo", ruta_abs) as Dictionary
	if not bool(meta.get("ok", false)):
		return ""
	var size_bytes: int = int(meta.get("size", 0))
	return "%d B" % size_bytes


func _navegar_a(ruta_destino: String, registrar_historial: bool = true) -> void:
	if _fs == null:
		return
	var target: String = str(_fs.call("normalizar_ruta", ruta_destino))
	if not bool(_fs.call("es_directorio", target)):
		_lbl_estado_ruta.text = "No existe el directorio: %s" % ruta_destino
		_campo_ruta.text = _cwd_local
		return
	if registrar_historial and target != _cwd_local:
		_historial_atras.append(_cwd_local)
	_cwd_local = target
	_ruta_seleccionada = ""
	refrescar()


func _on_atras_pressed() -> void:
	if _historial_atras.is_empty():
		return
	var prev: String = _historial_atras.pop_back()
	_navegar_a(prev, false)


func _on_subir_pressed() -> void:
	if _cwd_local == "/":
		return
	var padre: String = _cwd_local.get_base_dir()
	var target: String = "/" if padre.is_empty() else padre
	_navegar_a(target, true)


func _on_lugar_pressed(ruta_destino: String) -> void:
	_navegar_a(ruta_destino, true)


func _on_ruta_submitted(texto: String) -> void:
	_navegar_a(texto, true)


func _on_ocultos_toggled(activo: bool) -> void:
	_mostrar_ocultos = activo
	refrescar()


func _on_dir_pressed(ruta_abs: String) -> void:
	_navegar_a(ruta_abs, true)


func _on_archivo_pressed(ruta_abs: String) -> void:
	if _fs == null:
		return
	var res: Dictionary = _fs.call("leer_archivo", ruta_abs) as Dictionary
	if not bool(res.get("ok", false)):
		_lbl_estado_ruta.text = str(res.get("error", "No se pudo leer el archivo."))
		return
	var contenido: String = str(res.get("content", ""))
	var path_final: String = str(res.get("path", ruta_abs))
	_ruta_seleccionada = path_final
	_lbl_estado_ruta.text = path_final
	archivo_abierto.emit(path_final, contenido)
	refrescar()


func _combinar_ruta(base: String, nombre: String) -> String:
	if base == "/":
		return "/" + nombre
	return base + "/" + nombre


func _formatear_ruta_display(ruta: String) -> String:
	if _fs != null and _fs.has_method("get_home"):
		var home: String = str(_fs.call("get_home"))
		if ruta == home:
			return "~"
		if ruta.begins_with(home + "/"):
			return "~" + ruta.substr(home.length())
	return ruta


func _crear_boton_icono(nombre_svg: String, tooltip: String) -> Button:
	var btn: Button = Button.new()
	btn.icon = _cargar_icono(RUTA_ICO_BASE + nombre_svg)
	btn.expand_icon = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = Vector2(28, 26)
	btn.tooltip_text = tooltip
	btn.add_theme_constant_override("icon_max_width", 14)
	btn.add_theme_stylebox_override("normal", _crear_estilo(COL_ITEM, COL_BORDER, 1, 3, 4, 2))
	btn.add_theme_stylebox_override("hover", _crear_estilo(COL_ITEM_HOVER, COL_ACCENT, 1, 3, 4, 2))
	btn.add_theme_stylebox_override("pressed", _crear_estilo(COL_ITEM_ACTIVE, COL_ACCENT, 1, 3, 4, 2))
	btn.add_theme_stylebox_override("disabled", _crear_estilo(COL_BG, COL_BORDER, 1, 3, 4, 2))
	return btn


func _crear_estilo(bg: Color, border: Color, border_w: int, radius: int, pad_h: int, pad_v: int) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	return sb
