class_name LigaAppEvidencias
extends PanelContainer

## Visor de evidencias en solo lectura para Elysium OS // Sector Siete.

signal evidencia_mostrada(ruta: String, contenido: String)

const COL_BG: Color = Color("#141a22")
const COL_BAR: Color = Color("#1b212a")
const COL_ITEM: Color = Color("#161b22")
const COL_VIEWER_BG: Color = Color("#0e1218")
const COL_BORDER: Color = Color("#30363d")
const COL_ACCENT: Color = Color("#3daee9")
const COL_TEXT: Color = Color("#e6edf3")
const COL_MUTED: Color = Color("#8b949e")
const COL_OK: Color = Color("#52d18a")

const RUTA_README: String = "/home/operador/README.txt"

var _fs: RefCounted = null
var _ruta_actual: String = ""
var _contenido_actual: String = ""
var _ui_lista: bool = false
var _copy_seq: int = 0

var _lbl_ruta: Label = null
var _lbl_meta: Label = null
var _btn_readme: Button = null
var _btn_copiar: Button = null
var _visor: TextEdit = null


func _ready() -> void:
	_construir_ui()


func configurar(fs: RefCounted) -> void:
	_fs = fs
	_construir_ui()


func mostrar_archivo(ruta: String, contenido: String) -> void:
	_construir_ui()
	_ruta_actual = ruta
	_contenido_actual = contenido

	_lbl_ruta.text = ruta if not ruta.is_empty() else "Sin archivo abierto"
	_lbl_ruta.add_theme_color_override("font_color", COL_TEXT if not ruta.is_empty() else COL_MUTED)
	_visor.text = contenido
	_visor.set_caret_line(0)
	_visor.set_caret_column(0)
	_btn_copiar.disabled = contenido.is_empty()

	_actualizar_metadatos(ruta)
	evidencia_mostrada.emit(ruta, contenido)


func limpiar() -> void:
	_construir_ui()
	_ruta_actual = ""
	_contenido_actual = ""
	_lbl_ruta.text = "Sin archivo abierto"
	_lbl_ruta.add_theme_color_override("font_color", COL_MUTED)
	_lbl_meta.text = "size: -  |  mode: -  |  owner: -  |  mtime: -"
	_visor.text = ""
	_btn_copiar.disabled = true
	_btn_copiar.text = "COPIAR"


func _construir_ui() -> void:
	if _ui_lista:
		return
	_ui_lista = true

	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_stylebox_override("panel", _crear_estilo(COL_BG, COL_BORDER, 1, 4, 8, 8))

	var root: VBoxContainer = VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 6)
	add_child(root)

	# Barra superior
	var bar_panel: PanelContainer = PanelContainer.new()
	bar_panel.add_theme_stylebox_override("panel", _crear_estilo(COL_BAR, COL_BORDER, 1, 3, 6, 4))
	root.add_child(bar_panel)

	var bar: HBoxContainer = HBoxContainer.new()
	bar.add_theme_constant_override("separation", 6)
	bar_panel.add_child(bar)

	_lbl_ruta = Label.new()
	_lbl_ruta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_ruta.clip_text = true
	_lbl_ruta.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_lbl_ruta.text = "Sin archivo abierto"
	_lbl_ruta.add_theme_color_override("font_color", COL_MUTED)
	_lbl_ruta.add_theme_font_size_override("font_size", 12)
	bar.add_child(_lbl_ruta)

	_btn_readme = _crear_boton_barra("README.txt")
	_btn_readme.tooltip_text = "Abrir /home/operador/README.txt"
	_btn_readme.pressed.connect(_on_readme_pressed)
	bar.add_child(_btn_readme)

	_btn_copiar = _crear_boton_barra("COPIAR")
	_btn_copiar.tooltip_text = "Copiar contenido al portapapeles"
	_btn_copiar.disabled = true
	_btn_copiar.pressed.connect(_on_copiar_pressed)
	bar.add_child(_btn_copiar)

	# Fila de metadatos
	_lbl_meta = Label.new()
	_lbl_meta.text = "size: -  |  mode: -  |  owner: -  |  mtime: -"
	_lbl_meta.clip_text = true
	_lbl_meta.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_lbl_meta.add_theme_color_override("font_color", COL_MUTED)
	_lbl_meta.add_theme_font_size_override("font_size", 11)
	root.add_child(_lbl_meta)

	# Visor monospace solo lectura
	_visor = TextEdit.new()
	_visor.editable = false
	_visor.wrap_mode = TextEdit.LINE_WRAPPING_NONE
	_visor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_visor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_visor.placeholder_text = "Selecciona un archivo en el explorador o pulsa [ README.txt ]..."
	_visor.scroll_smooth = true

	var mono_font: SystemFont = SystemFont.new()
	mono_font.font_names = PackedStringArray(["DejaVu Sans Mono", "Liberation Mono", "Monospace", "Courier New"])
	_visor.add_theme_font_override("font", mono_font)
	_visor.add_theme_font_size_override("font_size", 12)
	_visor.add_theme_color_override("font_color", COL_TEXT)
	_visor.add_theme_color_override("font_readonly_color", COL_TEXT)
	_visor.add_theme_color_override("font_placeholder_color", COL_MUTED)
	_visor.add_theme_color_override("background_color", COL_VIEWER_BG)
	_visor.add_theme_stylebox_override("normal", _crear_estilo(COL_VIEWER_BG, COL_BORDER, 1, 3, 8, 8))
	_visor.add_theme_stylebox_override("read_only", _crear_estilo(COL_VIEWER_BG, COL_BORDER, 1, 3, 8, 8))
	_visor.add_theme_stylebox_override("focus", _crear_estilo(COL_VIEWER_BG, COL_ACCENT, 1, 3, 8, 8))
	root.add_child(_visor)


func _actualizar_metadatos(ruta: String) -> void:
	if _fs == null or ruta.is_empty() or not _fs.has_method("obtener_metadatos_archivo"):
		_lbl_meta.text = "size: %d B  |  mode: -  |  owner: -  |  mtime: -" % _contenido_actual.to_utf8_buffer().size()
		return
	var meta: Dictionary = _fs.call("obtener_metadatos_archivo", ruta) as Dictionary
	if not bool(meta.get("ok", false)):
		_lbl_meta.text = "size: %d B  |  metadatos no disponibles" % _contenido_actual.to_utf8_buffer().size()
		return
	_lbl_meta.text = "size: %d B  |  mode: %s  |  owner: %s  |  mtime: %s" % [
		int(meta.get("size", 0)),
		str(meta.get("mode", "-")),
		str(meta.get("owner", "-")),
		str(meta.get("mtime", "-")),
	]


func _on_readme_pressed() -> void:
	if _fs == null:
		return
	var res: Dictionary = _fs.call("leer_archivo", RUTA_README) as Dictionary
	if not bool(res.get("ok", false)):
		return
	mostrar_archivo(str(res.get("path", RUTA_README)), str(res.get("content", "")))


func _on_copiar_pressed() -> void:
	if _contenido_actual.is_empty():
		return
	DisplayServer.clipboard_set(_contenido_actual)
	_copy_seq += 1
	var token: int = _copy_seq
	_btn_copiar.text = "COPIADO"
	_btn_copiar.add_theme_color_override("font_color", COL_OK)
	var timer: SceneTreeTimer = get_tree().create_timer(1.2)
	timer.timeout.connect(func() -> void:
		if token == _copy_seq and is_instance_valid(_btn_copiar):
			_btn_copiar.text = "COPIAR"
			_btn_copiar.add_theme_color_override("font_color", COL_TEXT)
	)


func _crear_boton_barra(texto: String) -> Button:
	var btn: Button = Button.new()
	btn.text = texto
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = Vector2(0, 24)
	btn.add_theme_font_size_override("font_size", 11)
	btn.add_theme_color_override("font_color", COL_TEXT)
	btn.add_theme_color_override("font_hover_color", COL_ACCENT)
	btn.add_theme_stylebox_override("normal", _crear_estilo(COL_ITEM, COL_BORDER, 1, 3, 8, 2))
	btn.add_theme_stylebox_override("hover", _crear_estilo(COL_BAR, COL_ACCENT, 1, 3, 8, 2))
	btn.add_theme_stylebox_override("pressed", _crear_estilo(COL_BG, COL_ACCENT, 1, 3, 8, 2))
	btn.add_theme_stylebox_override("disabled", _crear_estilo(COL_BG, COL_BORDER, 1, 3, 8, 2))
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
