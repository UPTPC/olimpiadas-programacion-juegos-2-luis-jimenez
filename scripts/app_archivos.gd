extends VBoxContainer

signal archivo_abierto(ruta: String)

const ShellLinuxScript = preload("res://scripts/shell_linux.gd")
const FUENTE_MONO: FontFile = preload("res://assets/fonts/JetBrainsMono-VariableFont_wght.ttf")

var _shell: ShellLinuxScript = null
var _ruta_actual: String = "/home/soporte"
var _entradas_actuales: Array[Dictionary] = []

var _btn_subir: Button = null
var _lbl_ruta: Label = null
var _btn_actualizar: Button = null
var _lista: ItemList = null
var _panel_visor: VBoxContainer = null
var _lbl_visor_titulo: Label = null
var _texto_visor: TextEdit = null
var _lbl_estado: Label = null


func _init(p_shell: ShellLinuxScript = null, ruta_inicial: String = "/home/soporte") -> void:
	_shell = p_shell
	_ruta_actual = ruta_inicial
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 6)


func _ready() -> void:
	_construir_ui()
	navegar_a(_ruta_actual)


func _crear_estilo(bg: Color, borde: Color, radio: int = 4, pad_x: int = 8, pad_y: int = 4) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = borde
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(radio)
	sb.content_margin_left = float(pad_x)
	sb.content_margin_right = float(pad_x)
	sb.content_margin_top = float(pad_y)
	sb.content_margin_bottom = float(pad_y)
	return sb


func _construir_ui() -> void:
	var barra: HBoxContainer = HBoxContainer.new()
	barra.add_theme_constant_override("separation", 6)
	add_child(barra)

	_btn_subir = Button.new()
	_btn_subir.text = "[ Subir ]"
	_btn_subir.focus_mode = Control.FOCUS_NONE
	_btn_subir.add_theme_font_size_override("font_size", 11)
	_btn_subir.add_theme_stylebox_override("normal", _crear_estilo(Color(0.067, 0.129, 0.180, 0.92), Color(0.220, 0.447, 0.576, 0.90)))
	_btn_subir.add_theme_stylebox_override("hover", _crear_estilo(Color(0.098, 0.275, 0.298, 0.92), Color(0.133, 0.827, 0.651, 0.96)))
	_btn_subir.pressed.connect(_subir_directorio)
	barra.add_child(_btn_subir)

	var panel_ruta: PanelContainer = PanelContainer.new()
	panel_ruta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_ruta.add_theme_stylebox_override("panel", _crear_estilo(Color(0.031, 0.063, 0.090, 0.96), Color(0.165, 0.310, 0.400, 0.85)))
	barra.add_child(panel_ruta)

	_lbl_ruta = Label.new()
	_lbl_ruta.add_theme_font_override("font", FUENTE_MONO)
	_lbl_ruta.add_theme_font_size_override("font_size", 11)
	_lbl_ruta.add_theme_color_override("font_color", Color(0.867, 0.945, 0.988, 1.0))
	_lbl_ruta.clip_text = true
	panel_ruta.add_child(_lbl_ruta)

	_btn_actualizar = Button.new()
	_btn_actualizar.text = "[ Actualizar ]"
	_btn_actualizar.focus_mode = Control.FOCUS_NONE
	_btn_actualizar.add_theme_font_size_override("font_size", 11)
	_btn_actualizar.add_theme_stylebox_override("normal", _crear_estilo(Color(0.067, 0.129, 0.180, 0.92), Color(0.220, 0.447, 0.576, 0.90)))
	_btn_actualizar.add_theme_stylebox_override("hover", _crear_estilo(Color(0.098, 0.275, 0.298, 0.92), Color(0.133, 0.827, 0.651, 0.96)))
	_btn_actualizar.pressed.connect(actualizar_vista)
	barra.add_child(_btn_actualizar)

	_lista = ItemList.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lista.allow_reselect = true
	_lista.add_theme_font_override("font", FUENTE_MONO)
	_lista.add_theme_font_size_override("font_size", 11)
	_lista.add_theme_color_override("font_color", Color(0.867, 0.945, 0.988, 1.0))
	_lista.add_theme_color_override("font_selected_color", Color(0.878, 1.0, 0.961, 1.0))
	_lista.add_theme_stylebox_override("panel", _crear_estilo(Color(0.027, 0.055, 0.078, 0.95), Color(0.145, 0.290, 0.369, 0.85)))
	_lista.add_theme_stylebox_override("selected", _crear_estilo(Color(0.086, 0.267, 0.282, 0.88), Color(0.133, 0.827, 0.651, 0.92)))
	_lista.item_activated.connect(_on_item_activado)
	add_child(_lista)

	_panel_visor = VBoxContainer.new()
	_panel_visor.visible = false
	_panel_visor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_panel_visor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_panel_visor.add_theme_constant_override("separation", 6)
	add_child(_panel_visor)

	var barra_visor: HBoxContainer = HBoxContainer.new()
	barra_visor.add_theme_constant_override("separation", 8)
	_panel_visor.add_child(barra_visor)

	var btn_volver: Button = Button.new()
	btn_volver.text = "[ Volver ]"
	btn_volver.focus_mode = Control.FOCUS_NONE
	btn_volver.add_theme_font_size_override("font_size", 11)
	btn_volver.add_theme_stylebox_override("normal", _crear_estilo(Color(0.067, 0.129, 0.180, 0.92), Color(0.220, 0.447, 0.576, 0.90)))
	btn_volver.add_theme_stylebox_override("hover", _crear_estilo(Color(0.098, 0.275, 0.298, 0.92), Color(0.133, 0.827, 0.651, 0.96)))
	btn_volver.pressed.connect(_cerrar_visor)
	barra_visor.add_child(btn_volver)

	_lbl_visor_titulo = Label.new()
	_lbl_visor_titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_visor_titulo.add_theme_font_override("font", FUENTE_MONO)
	_lbl_visor_titulo.add_theme_font_size_override("font_size", 11)
	_lbl_visor_titulo.add_theme_color_override("font_color", Color(0.133, 0.827, 0.651, 1.0))
	_lbl_visor_titulo.clip_text = true
	barra_visor.add_child(_lbl_visor_titulo)

	_texto_visor = TextEdit.new()
	_texto_visor.editable = false
	_texto_visor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_texto_visor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_texto_visor.add_theme_font_override("font", FUENTE_MONO)
	_texto_visor.add_theme_font_size_override("font_size", 11)
	_texto_visor.add_theme_color_override("font_readonly_color", Color(0.882, 0.949, 0.988, 1.0))
	_texto_visor.add_theme_stylebox_override("normal", _crear_estilo(Color(0.027, 0.055, 0.078, 0.96), Color(0.145, 0.290, 0.369, 0.85)))
	_panel_visor.add_child(_texto_visor)

	_lbl_estado = Label.new()
	_lbl_estado.add_theme_font_size_override("font_size", 11)
	_lbl_estado.add_theme_color_override("font_color", Color(0.569, 0.745, 0.835, 0.92))
	_lbl_estado.clip_text = true
	add_child(_lbl_estado)


func obtener_ruta_actual() -> String:
	return _ruta_actual


func obtener_entradas_actuales() -> Array[Dictionary]:
	return _entradas_actuales


func navegar_a(ruta: String) -> bool:
	if _shell == null:
		return false
	var norm: String = _shell.normalizar_ruta(ruta, _ruta_actual)
	if not _shell._nodos.has(norm):
		_mostrar_estado("No existe el directorio: %s" % norm, true)
		return false
	if not _shell._tiene_permiso_acceso(norm):
		_mostrar_estado("Permission denied: %s (requiere Día 2+)" % norm, true)
		return false
	var nodo: Dictionary = _shell._nodos[norm] as Dictionary
	if str(nodo.get("tipo", "")) != "dir":
		return abrir_archivo(norm)
	_ruta_actual = norm
	_cerrar_visor()
	actualizar_vista()
	return true


func actualizar_vista() -> void:
	if _shell == null or not is_instance_valid(_lista):
		return
	if is_instance_valid(_lbl_ruta):
		_lbl_ruta.text = _ruta_actual
	if is_instance_valid(_btn_subir):
		_btn_subir.disabled = (_ruta_actual == "/")

	_lista.clear()
	_entradas_actuales.clear()
	if not _shell._tiene_permiso_acceso(_ruta_actual):
		_mostrar_estado("Permission denied: %s" % _ruta_actual, true)
		return

	var raw_hijos: Array[Dictionary] = _shell._listar_hijos(_ruta_actual, true)
	for h: Dictionary in raw_hijos:
		var nombre: String = str(h.get("nombre", ""))
		if nombre == "." or nombre == "..":
			continue
		var es_dir: bool = str(h.get("tipo", "")) == "dir"
		var perms: String = str(h.get("permisos", "drwxr-xr-x" if es_dir else "-rw-r--r--"))
		var owner: String = str(h.get("owner", "root"))
		var group: String = str(h.get("group", "root"))
		var tam: int = int(h.get("size", 0))
		var fecha: String = str(h.get("mtime", ""))
		var pref: String = "[DIR] " if es_dir else "[ARC] "
		var etiqueta: String = "%s%-24s  %s  %-8s  %5d" % [pref, nombre + ("/" if es_dir else ""), perms, owner, tam]
		var idx: int = _lista.add_item(etiqueta)
		_lista.set_item_tooltip(idx, "%s  %s:%s  %d B  %s" % [perms, owner, group, tam, fecha])
		_lista.set_item_custom_fg_color(idx, Color(0.220, 0.741, 0.973, 1.0) if es_dir else Color(0.867, 0.945, 0.988, 1.0))
		_entradas_actuales.append(h)

	_mostrar_estado("%d elementos en %s  (doble clic para abrir)" % [_entradas_actuales.size(), _ruta_actual], false)


func _subir_directorio() -> void:
	if _ruta_actual == "/":
		return
	var padre: String = _ruta_actual.get_base_dir()
	if padre.is_empty():
		padre = "/"
	navegar_a(padre)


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
		_mostrar_estado(str(res.get("error", "Error al leer archivo")), true)
		return false
	var nodo: Dictionary = res.get("nodo", {}) as Dictionary
	if is_instance_valid(_lbl_visor_titulo):
		_lbl_visor_titulo.text = "%s  (%s)" % [ruta_abs, str(nodo.get("permisos", "-rw-r--r--"))]
	if is_instance_valid(_texto_visor):
		_texto_visor.text = str(res.get("contenido", ""))
	if is_instance_valid(_lista):
		_lista.visible = false
	if is_instance_valid(_panel_visor):
		_panel_visor.visible = true
	_mostrar_estado("Solo lectura: %s" % ruta_abs, false)
	archivo_abierto.emit(ruta_abs)
	return true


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
		Color(0.984, 0.561, 0.584, 1.0) if es_error else Color(0.569, 0.745, 0.835, 0.92)
	)
