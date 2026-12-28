class_name LigaAppNotas
extends PanelContainer

## Bloc de notas de sesión + utilidad Base64 Decode en vivo para Elysium OS // Sector Siete.

signal payload_decodificado(resultado: String)

const COL_BG: Color = Color("#141a22")
const COL_BAR: Color = Color("#1b212a")
const COL_ITEM: Color = Color("#161b22")
const COL_VIEWER_BG: Color = Color("#0e1218")
const COL_BORDER: Color = Color("#30363d")
const COL_ACCENT: Color = Color("#3daee9")
const COL_TEXT: Color = Color("#e6edf3")
const COL_MUTED: Color = Color("#8b949e")
const COL_OK: Color = Color("#52d18a")
const COL_ERR: Color = Color("#f85149")

var _ui_lista: bool = false
var _copy_seq: int = 0
var _ultimo_resultado: String = ""

var _notas: TextEdit = null
var _input_b64: LineEdit = null
var _btn_decodificar: Button = null
var _out_b64: LineEdit = null
var _btn_copiar: Button = null
var _lbl_feedback: Label = null


func _ready() -> void:
	_construir_ui()


func configurar() -> void:
	_construir_ui()


func insertar_nota(texto: String) -> void:
	_construir_ui()
	if texto.is_empty():
		return
	if _notas.text.is_empty():
		_notas.text = texto
	else:
		if not _notas.text.ends_with("\n"):
			_notas.text += "\n"
		_notas.text += texto
	_notas.set_caret_line(_notas.get_line_count() - 1)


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
	root.add_theme_constant_override("separation", 8)
	add_child(root)

	# Sección 1: Bloc de notas de sesión
	var lbl_notas: Label = Label.new()
	lbl_notas.text = "BLOC DE NOTAS DE SESIÓN"
	lbl_notas.add_theme_color_override("font_color", COL_ACCENT)
	lbl_notas.add_theme_font_size_override("font_size", 11)
	root.add_child(lbl_notas)

	_notas = TextEdit.new()
	_notas.editable = true
	_notas.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_notas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_notas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_notas.placeholder_text = "Anota pistas, rutas, cabeceras o tokens hallados durante la inspección..."

	var mono_font: SystemFont = SystemFont.new()
	mono_font.font_names = PackedStringArray(["DejaVu Sans Mono", "Liberation Mono", "Monospace", "Courier New"])
	_notas.add_theme_font_override("font", mono_font)
	_notas.add_theme_font_size_override("font_size", 12)
	_notas.add_theme_color_override("font_color", COL_TEXT)
	_notas.add_theme_color_override("font_placeholder_color", COL_MUTED)
	_notas.add_theme_color_override("background_color", COL_VIEWER_BG)
	_notas.add_theme_stylebox_override("normal", _crear_estilo(COL_VIEWER_BG, COL_BORDER, 1, 3, 8, 6))
	_notas.add_theme_stylebox_override("focus", _crear_estilo(COL_VIEWER_BG, COL_ACCENT, 1, 3, 8, 6))
	root.add_child(_notas)

	# Sección 2: Utilidad Base64 Decode en vivo
	var b64_panel: PanelContainer = PanelContainer.new()
	b64_panel.add_theme_stylebox_override("panel", _crear_estilo(COL_BAR, COL_BORDER, 1, 3, 8, 8))
	root.add_child(b64_panel)

	var b64_box: VBoxContainer = VBoxContainer.new()
	b64_box.add_theme_constant_override("separation", 6)
	b64_panel.add_child(b64_box)

	var lbl_b64: Label = Label.new()
	lbl_b64.text = "BASE64 DECODE EN VIVO"
	lbl_b64.add_theme_color_override("font_color", COL_ACCENT)
	lbl_b64.add_theme_font_size_override("font_size", 11)
	b64_box.add_child(lbl_b64)

	var fila_in: HBoxContainer = HBoxContainer.new()
	fila_in.add_theme_constant_override("separation", 6)
	b64_box.add_child(fila_in)

	_input_b64 = LineEdit.new()
	_input_b64.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_input_b64.placeholder_text = "Pega aquí la cadena Base64..."
	_input_b64.add_theme_font_override("font", mono_font)
	_input_b64.add_theme_font_size_override("font_size", 12)
	_input_b64.add_theme_color_override("font_color", COL_TEXT)
	_input_b64.add_theme_color_override("font_placeholder_color", COL_MUTED)
	_input_b64.add_theme_stylebox_override("normal", _crear_estilo(COL_ITEM, COL_BORDER, 1, 3, 8, 4))
	_input_b64.add_theme_stylebox_override("focus", _crear_estilo(COL_ITEM, COL_ACCENT, 1, 3, 8, 4))
	_input_b64.text_submitted.connect(_on_decodificar_submitted)
	fila_in.add_child(_input_b64)

	_btn_decodificar = _crear_boton("DECODIFICAR")
	_btn_decodificar.pressed.connect(_on_decodificar_pressed)
	fila_in.add_child(_btn_decodificar)

	var fila_out: HBoxContainer = HBoxContainer.new()
	fila_out.add_theme_constant_override("separation", 6)
	b64_box.add_child(fila_out)

	_out_b64 = LineEdit.new()
	_out_b64.editable = false
	_out_b64.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_out_b64.placeholder_text = "Resultado decodificado (UTF-8)"
	_out_b64.add_theme_font_override("font", mono_font)
	_out_b64.add_theme_font_size_override("font_size", 12)
	_out_b64.add_theme_color_override("font_color", COL_OK)
	_out_b64.add_theme_color_override("font_uneditable_color", COL_OK)
	_out_b64.add_theme_color_override("font_placeholder_color", COL_MUTED)
	_out_b64.add_theme_stylebox_override("normal", _crear_estilo(COL_VIEWER_BG, COL_BORDER, 1, 3, 8, 4))
	_out_b64.add_theme_stylebox_override("read_only", _crear_estilo(COL_VIEWER_BG, COL_BORDER, 1, 3, 8, 4))
	fila_out.add_child(_out_b64)

	_btn_copiar = _crear_boton("COPIAR")
	_btn_copiar.disabled = true
	_btn_copiar.pressed.connect(_on_copiar_pressed)
	fila_out.add_child(_btn_copiar)

	_lbl_feedback = Label.new()
	_lbl_feedback.text = "Introduce un token Base64 válido y pulsa DECODIFICAR."
	_lbl_feedback.add_theme_color_override("font_color", COL_MUTED)
	_lbl_feedback.add_theme_font_size_override("font_size", 11)
	b64_box.add_child(_lbl_feedback)


func _on_decodificar_submitted(_texto: String) -> void:
	_on_decodificar_pressed()


func _on_decodificar_pressed() -> void:
	var entrada: String = _input_b64.text.strip_edges().replace("\n", "").replace("\r", "").replace(" ", "")
	if entrada.is_empty():
		_marcar_error("Ingresa una cadena Base64 antes de decodificar.")
		return

	if not _es_base64_valido(entrada):
		_marcar_error("Base64 inválido: verifica caracteres y padding '='.")
		return

	var raw: PackedByteArray = Marshalls.base64_to_raw(entrada)
	if raw.is_empty():
		_marcar_error("Base64 inválido o sin bytes decodificables.")
		return

	var decodificado: String = raw.get_string_from_utf8()
	if decodificado.is_empty():
		_marcar_error("El resultado decodificado está vacío o no es UTF-8 válido.")
		return

	_ultimo_resultado = decodificado
	_out_b64.text = decodificado
	_out_b64.add_theme_color_override("font_color", COL_OK)
	_out_b64.add_theme_color_override("font_uneditable_color", COL_OK)
	_btn_copiar.disabled = false
	_lbl_feedback.text = "Decodificación UTF-8 completada (%d bytes)." % raw.size()
	_lbl_feedback.add_theme_color_override("font_color", COL_OK)
	payload_decodificado.emit(decodificado)


func _marcar_error(mensaje: String) -> void:
	_ultimo_resultado = ""
	_out_b64.text = ""
	_btn_copiar.disabled = true
	_lbl_feedback.text = mensaje
	_lbl_feedback.add_theme_color_override("font_color", COL_ERR)


func _es_base64_valido(s: String) -> bool:
	if s.length() % 4 != 0:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[A-Za-z0-9+/]*={0,2}$")
	return regex.search(s) != null


func _on_copiar_pressed() -> void:
	if _ultimo_resultado.is_empty():
		return
	DisplayServer.clipboard_set(_ultimo_resultado)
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


func _crear_boton(texto: String) -> Button:
	var btn: Button = Button.new()
	btn.text = texto
	btn.focus_mode = Control.FOCUS_NONE
	btn.custom_minimum_size = Vector2(0, 26)
	btn.add_theme_font_size_override("font_size", 11)
	btn.add_theme_color_override("font_color", COL_TEXT)
	btn.add_theme_color_override("font_hover_color", COL_ACCENT)
	btn.add_theme_stylebox_override("normal", _crear_estilo(COL_ITEM, COL_BORDER, 1, 3, 10, 3))
	btn.add_theme_stylebox_override("hover", _crear_estilo(COL_BG, COL_ACCENT, 1, 3, 10, 3))
	btn.add_theme_stylebox_override("pressed", _crear_estilo(COL_VIEWER_BG, COL_ACCENT, 1, 3, 10, 3))
	btn.add_theme_stylebox_override("disabled", _crear_estilo(COL_BG, COL_BORDER, 1, 3, 10, 3))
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
