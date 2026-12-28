extends VBoxContainer

signal archivo_abierto(ruta: String)
signal ruta_cambiada(nueva_ruta: String)

const ShellLinuxScript = preload("res://scripts/shell_linux.gd")
const FUENTE_MONO: FontFile = preload("res://assets/fonts/JetBrainsMono-VariableFont_wght.ttf")

const RUTA_ICO_BASE: String = "res://assets/icons/dolphin/"
const ICONOS_CARPETA: Dictionary = {
	"Escritorio": RUTA_ICO_BASE + "folder_desktop.svg",
	"Documentos": RUTA_ICO_BASE + "folder_documents.svg",
	"Descargas": RUTA_ICO_BASE + "folder_downloads.svg",
	"Música": RUTA_ICO_BASE + "folder_music.svg",
	"Imágenes": RUTA_ICO_BASE + "folder_pictures.svg",
	"Vídeos": RUTA_ICO_BASE + "folder_videos.svg",
}

const SECCIONES_LUGARES: Array[Dictionary] = [
	{
		"titulo": "Lugares",
		"items": [
			{"nombre": "Carpeta personal", "ruta": "/home/soporte", "icono": RUTA_ICO_BASE + "folder_home.svg"},
			{"nombre": "Escritorio", "ruta": "/home/soporte/Escritorio", "icono": RUTA_ICO_BASE + "folder_desktop.svg"},
			{"nombre": "Documentos", "ruta": "/home/soporte/Documentos", "icono": RUTA_ICO_BASE + "folder_documents.svg"},
			{"nombre": "Descargas", "ruta": "/home/soporte/Descargas", "icono": RUTA_ICO_BASE + "folder_downloads.svg"},
			{"nombre": "Música", "ruta": "/home/soporte/Música", "icono": RUTA_ICO_BASE + "folder_music.svg"},
			{"nombre": "Imágenes", "ruta": "/home/soporte/Imágenes", "icono": RUTA_ICO_BASE + "folder_pictures.svg"},
			{"nombre": "Vídeos", "ruta": "/home/soporte/Vídeos", "icono": RUTA_ICO_BASE + "folder_videos.svg"},
			{"nombre": "Papelera", "ruta": "/home/soporte/.papelera", "icono": "res://assets/icons/papelera.svg"},
		],
	},
	{
		"titulo": "Remotos",
		"items": [
			{"nombre": "Red", "ruta": "/srv", "icono": "res://assets/icons/escaner_red.svg"},
		],
	},
	{
		"titulo": "Dispositivos",
		"items": [
			{"nombre": "root (/)", "ruta": "/", "icono": RUTA_ICO_BASE + "drive_root.svg"},
		],
	},
]

var _shell: ShellLinuxScript = null
var _ruta_actual: String = "/home/soporte"
var _entradas_actuales: Array[Dictionary] = []
var _historial_atras: Array[String] = []
var _historial_adelante: Array[String] = []
var _vista_cuadricula: bool = true
var _filtro_actual: String = ""

var _btn_atras: Button = null
var _btn_adelante: Button = null
var _btn_subir: Button = null
var _campo_ruta: LineEdit = null
var _btn_vista: Button = null
var _btn_actualizar: Button = null
var _lista: ItemList = null
var _panel_visor: VBoxContainer = null
var _lbl_visor_titulo: Label = null
var _texto_visor: TextEdit = null
var _lbl_estado: Label = null
var _campo_filtro: LineEdit = null

var _botones_lugares: Dictionary = {}
var _cache_iconos: Dictionary = {}
var _estilo_lugar_normal: StyleBoxFlat = null
var _estilo_lugar_activo: StyleBoxFlat = null
var _estilo_lugar_hover: StyleBoxFlat = null


func _init(p_shell: ShellLinuxScript = null, ruta_inicial: String = "/home/soporte") -> void:
	_shell = p_shell
	_ruta_actual = ruta_inicial
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 6)


func _ready() -> void:
	_estilo_lugar_normal = _crear_estilo(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0, 6, 10, 5)
	_estilo_lugar_hover = _crear_estilo(Color(0.137, 0.200, 0.275, 0.56), Color(0.239, 0.682, 0.914, 0.42), 1, 6, 10, 5)
	_estilo_lugar_activo = _crear_estilo(Color(0.137, 0.255, 0.365, 0.72), Color(0.239, 0.682, 0.914, 0.78), 1, 6, 10, 5)
	_construir_ui()
	navegar_a(_ruta_actual, false)


func _crear_estilo(bg: Color, borde: Color, ancho: int = 1, radio: int = 4, pad_x: int = 8, pad_y: int = 4) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = borde
	sb.set_border_width_all(ancho)
	sb.set_corner_radius_all(radio)
	sb.content_margin_left = float(pad_x)
	sb.content_margin_right = float(pad_x)
	sb.content_margin_top = float(pad_y)
	sb.content_margin_bottom = float(pad_y)
	return sb


func _cargar_icono(ruta: String) -> Texture2D:
	if _cache_iconos.has(ruta):
		return _cache_iconos[ruta] as Texture2D
	var tex: Texture2D = load(ruta) as Texture2D
	_cache_iconos[ruta] = tex
	return tex


func _construir_ui() -> void:
	# 1. Barra superior de navegación estilo Dolphin
	var barra: HBoxContainer = HBoxContainer.new()
	barra.add_theme_constant_override("separation", 5)
	add_child(barra)

	_btn_atras = _crear_boton_toolbar("", "Atrás")
	_btn_atras.icon = load(RUTA_ICO_BASE + "go-previous.svg")
	_btn_atras.expand_icon = false
	_btn_atras.custom_minimum_size = Vector2(28, 24)
	_btn_atras.pressed.connect(_ir_atras)
	barra.add_child(_btn_atras)

	_btn_adelante = _crear_boton_toolbar("", "Adelante")
	_btn_adelante.icon = load(RUTA_ICO_BASE + "go-next.svg")
	_btn_adelante.expand_icon = false
	_btn_adelante.custom_minimum_size = Vector2(28, 24)
	_btn_adelante.pressed.connect(_ir_adelante)
	barra.add_child(_btn_adelante)

	_btn_subir = _crear_boton_toolbar("", "Subir nivel")
	_btn_subir.icon = load(RUTA_ICO_BASE + "go-up.svg")
	_btn_subir.expand_icon = false
	_btn_subir.custom_minimum_size = Vector2(28, 24)
	_btn_subir.pressed.connect(_subir_directorio)
	barra.add_child(_btn_subir)

	_campo_ruta = LineEdit.new()
	_campo_ruta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_campo_ruta.add_theme_font_override("font", FUENTE_MONO)
	_campo_ruta.add_theme_font_size_override("font_size", 11)
	_campo_ruta.add_theme_color_override("font_color", Color(0.898, 0.961, 0.992, 1.0))
	_campo_ruta.add_theme_stylebox_override("normal", _crear_estilo(Color(0.031, 0.067, 0.094, 0.96), Color(0.145, 0.290, 0.369, 0.85), 1, 4, 8, 4))
	_campo_ruta.add_theme_stylebox_override("focus", _crear_estilo(Color(0.043, 0.094, 0.133, 0.98), Color(0.133, 0.827, 0.651, 0.95), 1, 4, 8, 4))
	_campo_ruta.text_submitted.connect(func(txt: String) -> void: navegar_a(txt.strip_edges()))
	barra.add_child(_campo_ruta)

	_btn_vista = _crear_boton_toolbar("Lista", "Alternar vista Cuadrícula / Lista")
	_btn_vista.icon = load(RUTA_ICO_BASE + "view-list-details.svg")
	_btn_vista.expand_icon = false
	_btn_vista.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_btn_vista.pressed.connect(_alternar_vista)
	barra.add_child(_btn_vista)

	_btn_actualizar = _crear_boton_toolbar("", "Actualizar carpeta")
	_btn_actualizar.icon = load(RUTA_ICO_BASE + "view-refresh.svg")
	_btn_actualizar.expand_icon = false
	_btn_actualizar.custom_minimum_size = Vector2(28, 24)
	_btn_actualizar.pressed.connect(actualizar_vista)
	barra.add_child(_btn_actualizar)

	# 2. Cuerpo principal: Panel izquierdo "Lugares" + Área de iconos/visor
	var cuerpo: HBoxContainer = HBoxContainer.new()
	cuerpo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cuerpo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cuerpo.add_theme_constant_override("separation", 6)
	add_child(cuerpo)

	var panel_izq: PanelContainer = PanelContainer.new()
	panel_izq.custom_minimum_size = Vector2(162, 0)
	panel_izq.add_theme_stylebox_override("panel", _crear_estilo(Color(0.082, 0.102, 0.129, 0.92), Color(0.239, 0.682, 0.914, 0.24), 1, 7, 8, 10))
	cuerpo.add_child(panel_izq)

	var scroll_lugares: ScrollContainer = ScrollContainer.new()
	scroll_lugares.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel_izq.add_child(scroll_lugares)

	var vbox_lugares: VBoxContainer = VBoxContainer.new()
	vbox_lugares.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox_lugares.add_theme_constant_override("separation", 3)
	scroll_lugares.add_child(vbox_lugares)

	for seccion: Dictionary in SECCIONES_LUGARES:
		var lbl_sec: Label = Label.new()
		lbl_sec.text = str(seccion["titulo"])
		lbl_sec.add_theme_font_size_override("font_size", 11)
		lbl_sec.add_theme_color_override("font_color", Color(0.620, 0.740, 0.830, 0.90))
		vbox_lugares.add_child(lbl_sec)

		var items: Array = seccion["items"] as Array
		for it: Variant in items:
			var d: Dictionary = it as Dictionary
			var ruta_dest: String = str(d["ruta"])
			var btn_l: Button = Button.new()
			btn_l.text = str(d["nombre"])
			btn_l.alignment = HORIZONTAL_ALIGNMENT_LEFT
			btn_l.focus_mode = Control.FOCUS_NONE
			btn_l.expand_icon = true
			btn_l.custom_minimum_size = Vector2(0, 26)
			btn_l.icon = _cargar_icono(str(d["icono"]))
			btn_l.add_theme_constant_override("h_separation", 8)
			btn_l.add_theme_font_size_override("font_size", 11)
			btn_l.add_theme_color_override("font_color", Color(0.847, 0.925, 0.965, 1.0))
			btn_l.add_theme_stylebox_override("normal", _estilo_lugar_normal)
			btn_l.add_theme_stylebox_override("hover", _estilo_lugar_hover)
			btn_l.add_theme_stylebox_override("pressed", _estilo_lugar_activo)
			btn_l.pressed.connect(func() -> void: navegar_a(ruta_dest))
			vbox_lugares.add_child(btn_l)
			_botones_lugares[ruta_dest] = btn_l

		var esp: Control = Control.new()
		esp.custom_minimum_size = Vector2(0, 4)
		vbox_lugares.add_child(esp)

	var panel_der: VBoxContainer = VBoxContainer.new()
	panel_der.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_der.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel_der.add_theme_constant_override("separation", 6)
	cuerpo.add_child(panel_der)

	_lista = ItemList.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lista.allow_reselect = true
	_lista.add_theme_font_size_override("font_size", 11)
	_lista.add_theme_color_override("font_color", Color(0.937, 0.941, 0.945, 1.0))
	_lista.add_theme_color_override("font_selected_color", Color(0.960, 0.985, 1.0, 1.0))
	_lista.add_theme_stylebox_override("panel", _crear_estilo(Color(0.094, 0.118, 0.153, 0.95), Color(0.239, 0.682, 0.914, 0.26), 1, 7, 12, 12))
	_lista.add_theme_stylebox_override("selected", _crear_estilo(Color(0.137, 0.255, 0.365, 0.78), Color(0.239, 0.682, 0.914, 0.85), 1, 6, 6, 5))
	_lista.item_activated.connect(_on_item_activado)
	panel_der.add_child(_lista)
	_aplicar_modo_vista()

	_panel_visor = VBoxContainer.new()
	_panel_visor.visible = false
	_panel_visor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_panel_visor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_panel_visor.add_theme_constant_override("separation", 6)
	panel_der.add_child(_panel_visor)

	var barra_visor: HBoxContainer = HBoxContainer.new()
	barra_visor.add_theme_constant_override("separation", 8)
	_panel_visor.add_child(barra_visor)

	var btn_volver: Button = _crear_boton_toolbar("[ Volver ]", "Volver a la carpeta")
	btn_volver.pressed.connect(_cerrar_visor)
	barra_visor.add_child(btn_volver)

	_lbl_visor_titulo = Label.new()
	_lbl_visor_titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_visor_titulo.add_theme_font_override("font", FUENTE_MONO)
	_lbl_visor_titulo.add_theme_font_size_override("font_size", 11)
	_lbl_visor_titulo.add_theme_color_override("font_color", Color(0.490, 0.835, 1.0, 1.0))
	_lbl_visor_titulo.clip_text = true
	barra_visor.add_child(_lbl_visor_titulo)

	_texto_visor = TextEdit.new()
	_texto_visor.editable = false
	_texto_visor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_texto_visor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_texto_visor.add_theme_font_override("font", FUENTE_MONO)
	_texto_visor.add_theme_font_size_override("font_size", 12)
	_texto_visor.add_theme_color_override("font_readonly_color", Color(0.937, 0.941, 0.945, 1.0))
	_texto_visor.add_theme_stylebox_override("normal", _crear_estilo(Color(0.078, 0.098, 0.125, 0.96), Color(0.239, 0.682, 0.914, 0.26), 1, 7, 12, 10))
	_panel_visor.add_child(_texto_visor)

	# 3. Barra de estado inferior + Filtrar en tiempo real
	var panel_estado: PanelContainer = PanelContainer.new()
	panel_estado.add_theme_stylebox_override("panel", _crear_estilo(Color(0.082, 0.102, 0.129, 0.94), Color(0.239, 0.682, 0.914, 0.24), 1, 6, 10, 5))
	add_child(panel_estado)

	var fila_estado: HBoxContainer = HBoxContainer.new()
	fila_estado.add_theme_constant_override("separation", 8)
	panel_estado.add_child(fila_estado)

	_lbl_estado = Label.new()
	_lbl_estado.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_estado.add_theme_font_size_override("font_size", 11)
	_lbl_estado.add_theme_color_override("font_color", Color(0.608, 0.776, 0.855, 0.94))
	_lbl_estado.clip_text = true
	fila_estado.add_child(_lbl_estado)

	_campo_filtro = LineEdit.new()
	_campo_filtro.custom_minimum_size = Vector2(180, 24)
	_campo_filtro.placeholder_text = "Filtrar..."
	_campo_filtro.clear_button_enabled = true
	_campo_filtro.add_theme_font_size_override("font_size", 11)
	_campo_filtro.add_theme_color_override("font_color", Color(0.937, 0.941, 0.945, 1.0))
	_campo_filtro.add_theme_color_override("font_placeholder_color", Color(0.600, 0.710, 0.800, 0.82))
	_campo_filtro.add_theme_stylebox_override("normal", _crear_estilo(Color(0.071, 0.086, 0.114, 0.96), Color(0.239, 0.682, 0.914, 0.28), 1, 6, 8, 3))
	_campo_filtro.add_theme_stylebox_override("focus", _crear_estilo(Color(0.086, 0.118, 0.161, 0.98), Color(0.239, 0.682, 0.914, 0.85), 1, 6, 8, 3))
	_campo_filtro.text_changed.connect(func(txt: String) -> void:
		_filtro_actual = txt.strip_edges().to_lower()
		actualizar_vista()
	)
	fila_estado.add_child(_campo_filtro)


func _crear_boton_toolbar(texto: String, tip: String) -> Button:
	var b: Button = Button.new()
	b.text = texto
	b.tooltip_text = tip
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 11)
	b.add_theme_color_override("font_color", Color(0.937, 0.941, 0.945, 1.0))
	b.add_theme_stylebox_override("normal", _crear_estilo(Color(0.106, 0.129, 0.165, 0.94), Color(0.239, 0.682, 0.914, 0.30), 1, 6, 9, 4))
	b.add_theme_stylebox_override("hover", _crear_estilo(Color(0.137, 0.255, 0.365, 0.88), Color(0.239, 0.682, 0.914, 0.82), 1, 6, 9, 4))
	return b


func _aplicar_modo_vista() -> void:
	if not is_instance_valid(_lista):
		return
	if _vista_cuadricula:
		_lista.icon_mode = ItemList.ICON_MODE_TOP
		_lista.max_columns = 0
		_lista.same_column_width = true
		_lista.fixed_column_width = 104
		_lista.fixed_icon_size = Vector2i(48, 48)
		_lista.max_text_lines = 2
		_lista.remove_theme_font_override("font")
		if is_instance_valid(_btn_vista):
			_btn_vista.text = "Lista"
			_btn_vista.icon = load(RUTA_ICO_BASE + "view-list-details.svg")
	else:
		_lista.icon_mode = ItemList.ICON_MODE_LEFT
		_lista.max_columns = 1
		_lista.same_column_width = false
		_lista.fixed_column_width = 0
		_lista.fixed_icon_size = Vector2i(20, 20)
		_lista.max_text_lines = 1
		_lista.add_theme_font_override("font", FUENTE_MONO)
		if is_instance_valid(_btn_vista):
			_btn_vista.text = "Iconos"
			_btn_vista.icon = load(RUTA_ICO_BASE + "view-grid.svg")


func _alternar_vista() -> void:
	_vista_cuadricula = not _vista_cuadricula
	_aplicar_modo_vista()
	actualizar_vista()


func obtener_ruta_actual() -> String:
	return _ruta_actual


func obtener_entradas_actuales() -> Array[Dictionary]:
	return _entradas_actuales


func navegar_a(ruta: String, registrar_historial: bool = true) -> bool:
	if _shell == null:
		return false
	var norm: String = _shell.normalizar_ruta(ruta, _ruta_actual)
	if not _shell._nodos.has(norm):
		_mostrar_estado("No existe el directorio: %s" % norm, true)
		return false
	var nodo: Dictionary = _shell._nodos[norm] as Dictionary
	var es_dir_dest: bool = str(nodo.get("tipo", "")) == "dir"
	if not _shell.tiene_permiso_ruta(norm, "x" if es_dir_dest else "r"):
		_mostrar_estado("Permiso denegado: no tienes acceso con el usuario actual (%s)" % _shell.usuario_actual, true)
		return false
	if not es_dir_dest:
		return abrir_archivo(norm)

	if registrar_historial and norm != _ruta_actual:
		_historial_atras.append(_ruta_actual)
		_historial_adelante.clear()
	_ruta_actual = norm
	_cerrar_visor()
	actualizar_vista()
	ruta_cambiada.emit(_ruta_actual)
	return true


func _ir_atras() -> void:
	if _historial_atras.is_empty():
		return
	var prev: String = _historial_atras.pop_back()
	_historial_adelante.append(_ruta_actual)
	navegar_a(prev, false)


func _ir_adelante() -> void:
	if _historial_adelante.is_empty():
		return
	var sig: String = _historial_adelante.pop_back()
	_historial_atras.append(_ruta_actual)
	navegar_a(sig, false)


func _subir_directorio() -> void:
	if _ruta_actual == "/":
		return
	var padre: String = _ruta_actual.get_base_dir()
	if padre.is_empty():
		padre = "/"
	navegar_a(padre)


func _icono_para_entrada(nombre: String, es_dir: bool) -> Texture2D:
	if es_dir:
		var ruta_dir_ico: String = str(ICONOS_CARPETA.get(nombre, RUTA_ICO_BASE + "folder_default.svg"))
		return _cargar_icono(ruta_dir_ico)
	var bajo: String = nombre.to_lower()
	if bajo.ends_with(".log"):
		return _cargar_icono(RUTA_ICO_BASE + "file_log.svg")
	if bajo.ends_with(".ctf") or bajo.ends_with(".enc"):
		return _cargar_icono(RUTA_ICO_BASE + "file_ctf.svg")
	if bajo.ends_with(".md") or bajo.ends_with(".zip") or bajo.ends_with(".json"):
		return _cargar_icono(RUTA_ICO_BASE + "file_md.svg")
	return _cargar_icono(RUTA_ICO_BASE + "file_txt.svg")


func actualizar_vista() -> void:
	if _shell == null or not is_instance_valid(_lista):
		return
	if is_instance_valid(_campo_ruta):
		_campo_ruta.text = _ruta_actual
	if is_instance_valid(_btn_subir):
		_btn_subir.disabled = (_ruta_actual == "/")
	if is_instance_valid(_btn_atras):
		_btn_atras.disabled = _historial_atras.is_empty()
	if is_instance_valid(_btn_adelante):
		_btn_adelante.disabled = _historial_adelante.is_empty()

	for ruta_l: String in _botones_lugares.keys():
		var btn_l: Button = _botones_lugares[ruta_l] as Button
		if is_instance_valid(btn_l):
			btn_l.add_theme_stylebox_override("normal", _estilo_lugar_activo if ruta_l == _ruta_actual else _estilo_lugar_normal)

	_lista.clear()
	_entradas_actuales.clear()
	if not _shell.tiene_permiso_ruta(_ruta_actual, "r"):
		_mostrar_estado("Permiso denegado: no tienes acceso con el usuario actual (%s)" % _shell.usuario_actual, true)
		return

	var raw_hijos: Array[Dictionary] = _shell._listar_hijos(_ruta_actual, false)
	var dirs: Array[Dictionary] = []
	var archivos: Array[Dictionary] = []
	for h: Dictionary in raw_hijos:
		var nombre: String = str(h.get("nombre", ""))
		if not _filtro_actual.is_empty() and not nombre.to_lower().contains(_filtro_actual):
			continue
		if str(h.get("tipo", "")) == "dir":
			dirs.append(h)
		else:
			archivos.append(h)

	var ordenados: Array[Dictionary] = []
	ordenados.append_array(dirs)
	ordenados.append_array(archivos)

	for h: Dictionary in ordenados:
		var nombre: String = str(h.get("nombre", ""))
		var es_dir: bool = str(h.get("tipo", "")) == "dir"
		var perms: String = str(h.get("permisos", "drwxr-xr-x" if es_dir else "-rw-r--r--"))
		var owner: String = str(h.get("owner", "root"))
		var group: String = str(h.get("group", "root"))
		var tam: int = int(h.get("size", 0))
		var fecha: String = str(h.get("mtime", ""))
		var tex: Texture2D = _icono_para_entrada(nombre, es_dir)
		var ruta_item: String = ("/" + nombre) if _ruta_actual == "/" else (_ruta_actual + "/" + nombre)
		var sin_permiso: bool = (not _shell.modo_prueba_sin_restricciones) and (not _shell.tiene_permiso_ruta(ruta_item, "x" if es_dir else "r"))
		var nombre_vis: String = ("🔒 " + nombre) if sin_permiso else nombre
		var etiqueta: String = (
			nombre_vis
			if _vista_cuadricula
			else "%-24s  %s  %-8s  %5d B  %s" % [nombre_vis + ("/" if es_dir else ""), perms, owner, tam, fecha]
		)
		var idx: int = _lista.add_item(etiqueta, tex)
		var tip: String = "%s\n%s  %s:%s  %d B  %s" % [nombre, perms, owner, group, tam, fecha]
		if sin_permiso:
			tip += "\n[Permiso denegado para %s]" % _shell.usuario_actual
		_lista.set_item_tooltip(idx, tip)
		var color_item: Color = (
			Color(0.545, 0.620, 0.678, 0.65)
			if sin_permiso
			else (Color(0.835, 0.976, 0.937, 1.0) if es_dir else Color(0.867, 0.945, 0.988, 1.0))
		)
		_lista.set_item_custom_fg_color(idx, color_item)
		_entradas_actuales.append(h)

	var txt_c: String = "1 carpeta" if dirs.size() == 1 else "%d carpetas" % dirs.size()
	var txt_a: String = "1 archivo" if archivos.size() == 1 else "%d archivos" % archivos.size()
	_mostrar_estado("%s, %s" % [txt_c, txt_a], false)


func _on_item_activado(index: int) -> void:
	if index < 0 or index >= _entradas_actuales.size():
		return
	var item: Dictionary = _entradas_actuales[index]
	var nombre: String = str(item.get("nombre", ""))
	var destino: String = ("/" + nombre) if _ruta_actual == "/" else (_ruta_actual + "/" + nombre)
	if str(item.get("tipo", "")) == "dir":
		navegar_a(destino)
	else:
		abrir_archivo(destino)


func abrir_archivo(ruta_abs: String) -> bool:
	if _shell == null:
		return false
	var res: Dictionary = _shell._leer_contenido_archivo(ruta_abs)
	if not bool(res.get("ok", false)):
		var err_msg: String = str(res.get("error", "Error al leer archivo"))
		if err_msg.contains("Permission denied"):
			_mostrar_estado("Permiso denegado: no tienes acceso con el usuario actual (%s)" % _shell.usuario_actual, true)
		else:
			_mostrar_estado(err_msg, true)
		return false
	var nodo: Dictionary = res.get("nodo", {}) as Dictionary
	var nombre: String = ruta_abs.get_file()
	if is_instance_valid(_lbl_visor_titulo):
		_lbl_visor_titulo.text = "%s  (%s)" % [ruta_abs, str(nodo.get("permisos", "-rw-r--r--"))]
	if is_instance_valid(_texto_visor):
		if _es_archivo_multimedia(nombre):
			_texto_visor.text = _construir_ficha_multimedia(ruta_abs, nodo)
		else:
			_texto_visor.text = str(res.get("contenido", ""))
	if is_instance_valid(_lista):
		_lista.visible = false
	if is_instance_valid(_panel_visor):
		_panel_visor.visible = true
	_mostrar_estado(
		("Ficha multimedia: %s" if _es_archivo_multimedia(nombre) else "Visor solo lectura: %s") % ruta_abs,
		false
	)
	archivo_abierto.emit(ruta_abs)
	return true


func _es_archivo_multimedia(nombre: String) -> bool:
	var ext: String = nombre.get_extension().to_lower()
	return ext in ["png", "jpg", "jpeg", "mp3", "ogg", "wav", "mp4", "webm", "zip"]


func _formatear_bytes(bytes: int) -> String:
	if bytes >= 1048576:
		return "%.2f MB (%d B)" % [float(bytes) / 1048576.0, bytes]
	if bytes >= 1024:
		return "%.1f KB (%d B)" % [float(bytes) / 1024.0, bytes]
	return "%d B" % bytes


func _construir_ficha_multimedia(ruta_abs: String, nodo: Dictionary) -> String:
	var nombre: String = ruta_abs.get_file()
	var ext: String = nombre.get_extension().to_lower()
	var categoria: String = "Multimedia"
	if ext in ["png", "jpg", "jpeg"]:
		categoria = "Imagen"
	elif ext in ["mp3", "ogg", "wav"]:
		categoria = "Audio"
	elif ext in ["mp4", "webm"]:
		categoria = "Vídeo"
	elif ext == "zip":
		categoria = "Archivo comprimido"
	var tam: int = int(nodo.get("size_real", nodo.get("size", str(nodo.get("contenido", "")).length())))
	var tipo_mime: String = str(nodo.get("tipo_mime", "%s (%s)" % [categoria, ext.to_upper()]))
	var desc: String = str(nodo.get("descripcion", str(nodo.get("contenido", "")).strip_edges()))
	var salida: String = (
		"══════════════════════════════════════════════════\n"
		+ "  FICHA DE ARCHIVO MULTIMEDIA — ELYSIUM OS\n"
		+ "══════════════════════════════════════════════════\n\n"
		+ "  Nombre       : %s\n" % nombre
		+ "  Ruta         : %s\n" % ruta_abs
		+ "  Tipo         : %s\n" % tipo_mime
		+ "  Tamaño       : %s\n" % _formatear_bytes(tam)
		+ "  Permisos     : %s\n" % str(nodo.get("permisos", "-rw-r--r--"))
		+ "  Propietario  : %s:%s\n" % [str(nodo.get("owner", "soporte")), str(nodo.get("group", "soporte"))]
		+ "  Modificado   : %s\n\n" % str(nodo.get("mtime", "dic 21 08:00"))
		+ "  Descripción:\n  %s\n" % desc
	)
	var meta_raw: Variant = nodo.get("metadata", {})
	if meta_raw is Dictionary and not (meta_raw as Dictionary).is_empty():
		var meta: Dictionary = meta_raw as Dictionary
		salida += "\n──────────────────────────────────────────────────\n"
		salida += "  METADATOS EXIF / PROPIEDADES\n"
		salida += "──────────────────────────────────────────────────\n"
		for clave: Variant in meta.keys():
			salida += "  %-22s : %s\n" % [str(clave), str(meta[clave])]
	salida += "\n──────────────────────────────────────────────────\n"
	salida += "  [Vista previa binaria simulada — solo lectura]\n"
	return salida


func _cerrar_visor() -> void:
	if is_instance_valid(_panel_visor):
		_panel_visor.visible = false
	if is_instance_valid(_lista):
		_lista.visible = true


func _mostrar_estado(msg: String, es_error: bool) -> void:
	if not is_instance_valid(_lbl_estado):
		return
	_lbl_estado.text = msg
	_lbl_estado.add_theme_color_override(
		"font_color",
		Color(0.984, 0.561, 0.584, 1.0) if es_error else Color(0.608, 0.776, 0.855, 0.94)
	)
