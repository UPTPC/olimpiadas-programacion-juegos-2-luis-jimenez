extends VBoxContainer

signal vfs_modificado
signal comando_ejecutado(linea: String, resultado: Dictionary, cwd_actual: String)

const AutocompletadoTerminalScript = preload("res://scripts/autocompletado_terminal.gd")
const DispositivoHelper = preload("res://scripts/dispositivo_helper.gd")
const FishInputHelperScript = preload("res://scripts/fish_input_helper.gd")
const ShellLinuxScript = preload("res://scripts/shell_linux.gd")
const FUENTE_MONO: FontFile = preload("res://assets/fonts/JetBrainsMono-VariableFont_wght.ttf")
const FONT_SIZE_MOVIL: int = 15

var _shell: ShellLinuxScript = null
var _autocompletado: AutocompletadoTerminalScript = null
var _fish: FishInputHelperScript = null
var _salida: RichTextLabel = null
var _prompt_box: VBoxContainer = null
var _lbl_prompt_top: RichTextLabel = null
var _lbl_prompt: RichTextLabel = null
var _overlay_fish: RichTextLabel = null
var _entrada: LineEdit = null
var _sugerencia_actual: String = ""
var _streaming_activo: bool = false
var _stream_lineas: PackedStringArray = PackedStringArray()
var _stream_indice: int = 0
var _timer_stream: Timer = null
var _historial: Array[String] = []
var _indice_historial: int = -1
var _borrador_historial: String = ""


func _init(p_shell: ShellLinuxScript = null) -> void:
	_shell = p_shell
	_autocompletado = AutocompletadoTerminalScript.new()
	_fish = FishInputHelperScript.new()
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 6)


func _ready() -> void:
	_construir_ui()
	_imprimir_bienvenida()
	actualizar_prompt()
	call_deferred("enfocar_entrada")


func _construir_ui() -> void:
	var es_movil: bool = DispositivoHelper.es_movil()
	var font_sz: int = FONT_SIZE_MOVIL if es_movil else 12
	add_theme_constant_override("separation", 0)

	var panel_term: PanelContainer = PanelContainer.new()
	panel_term.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_term.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var sb_term: StyleBoxFlat = StyleBoxFlat.new()
	sb_term.bg_color = Color(0.086, 0.098, 0.125, 0.98)
	sb_term.border_color = Color(0.239, 0.682, 0.914, 0.18)
	sb_term.set_border_width_all(1)
	sb_term.set_corner_radius_all(6)
	sb_term.content_margin_left = 14.0
	sb_term.content_margin_right = 14.0
	sb_term.content_margin_top = 12.0
	sb_term.content_margin_bottom = 12.0
	panel_term.add_theme_stylebox_override("panel", sb_term)
	add_child(panel_term)

	var vbox_term: VBoxContainer = VBoxContainer.new()
	vbox_term.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox_term.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox_term.add_theme_constant_override("separation", 4)
	panel_term.add_child(vbox_term)

	_salida = RichTextLabel.new()
	_salida.bbcode_enabled = true
	_salida.scroll_following = true
	_salida.selection_enabled = true
	_salida.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_salida.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_salida.add_theme_font_override("normal_font", FUENTE_MONO)
	_salida.add_theme_font_size_override("normal_font_size", font_sz)
	_salida.add_theme_color_override("default_color", Color(0.918, 0.941, 0.961, 1.0))
	_salida.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed:
			enfocar_entrada()
	)
	vbox_term.add_child(_salida)

	_prompt_box = VBoxContainer.new()
	_prompt_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_prompt_box.add_theme_constant_override("separation", 0)
	vbox_term.add_child(_prompt_box)

	_lbl_prompt_top = RichTextLabel.new()
	_lbl_prompt_top.bbcode_enabled = true
	_lbl_prompt_top.fit_content = true
	_lbl_prompt_top.scroll_active = false
	_lbl_prompt_top.autowrap_mode = TextServer.AUTOWRAP_OFF
	_lbl_prompt_top.selection_enabled = false
	_lbl_prompt_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lbl_prompt_top.add_theme_font_override("normal_font", FUENTE_MONO)
	_lbl_prompt_top.add_theme_font_size_override("normal_font_size", font_sz)
	_prompt_box.add_child(_lbl_prompt_top)

	var fila_in: HBoxContainer = HBoxContainer.new()
	fila_in.add_theme_constant_override("separation", 0)
	_prompt_box.add_child(fila_in)

	_lbl_prompt = RichTextLabel.new()
	_lbl_prompt.bbcode_enabled = true
	_lbl_prompt.fit_content = true
	_lbl_prompt.scroll_active = false
	_lbl_prompt.autowrap_mode = TextServer.AUTOWRAP_OFF
	_lbl_prompt.selection_enabled = false
	_lbl_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lbl_prompt.add_theme_font_override("normal_font", FUENTE_MONO)
	_lbl_prompt.add_theme_font_size_override("normal_font_size", font_sz)
	_lbl_prompt.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fila_in.add_child(_lbl_prompt)

	var input_stack: Control = Control.new()
	input_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	input_stack.custom_minimum_size = Vector2(0, 44 if es_movil else 20)
	input_stack.clip_contents = true
	fila_in.add_child(input_stack)

	_overlay_fish = RichTextLabel.new()
	_overlay_fish.bbcode_enabled = true
	_overlay_fish.scroll_active = false
	_overlay_fish.fit_content = false
	_overlay_fish.autowrap_mode = TextServer.AUTOWRAP_OFF
	_overlay_fish.selection_enabled = false
	_overlay_fish.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_fish.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay_fish.offset_top = 0.0 if es_movil else 1.0
	if es_movil:
		_overlay_fish.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_overlay_fish.add_theme_font_override("normal_font", FUENTE_MONO)
	_overlay_fish.add_theme_font_size_override("normal_font_size", font_sz)
	_overlay_fish.add_theme_color_override("default_color", Color(0.937, 0.941, 0.945, 1.0))
	input_stack.add_child(_overlay_fish)

	var sb_vacio: StyleBoxEmpty = StyleBoxEmpty.new()
	_entrada = LineEdit.new()
	_entrada.set_anchors_preset(Control.PRESET_FULL_RECT)
	_entrada.flat = true
	_entrada.caret_blink = true
	_entrada.placeholder_text = ""
	_entrada.add_theme_stylebox_override("normal", sb_vacio)
	_entrada.add_theme_stylebox_override("focus", sb_vacio)
	_entrada.add_theme_stylebox_override("read_only", sb_vacio)
	_entrada.add_theme_font_override("font", FUENTE_MONO)
	_entrada.add_theme_font_size_override("font_size", font_sz)
	_entrada.add_theme_color_override("font_color", Color(0.0, 0.0, 0.0, 0.0))
	_entrada.add_theme_color_override("font_selected_color", Color(0.0, 0.0, 0.0, 0.0))
	_entrada.add_theme_color_override("caret_color", Color(0.239, 0.682, 0.914, 1.0))
	_entrada.add_theme_color_override("selection_color", Color(0.239, 0.682, 0.914, 0.30))
	_entrada.text_submitted.connect(_on_comando_enviado)
	_entrada.text_changed.connect(_on_texto_cambiado)
	_entrada.gui_input.connect(_on_input_gui_input)
	if es_movil:
		_entrada.virtual_keyboard_enabled = true
		_entrada.focus_entered.connect(func() -> void:
			call_deferred("_bajar_scroll_salida")
		)
	input_stack.add_child(_entrada)

	if es_movil:
		vbox_term.add_child(_crear_barra_tactil_auxiliar())

	_timer_stream = Timer.new()
	_timer_stream.one_shot = true
	_timer_stream.timeout.connect(_avanzar_stream_linea)
	add_child(_timer_stream)


func _bajar_scroll_salida() -> void:
	if not is_instance_valid(_salida):
		return
	var vbar: VScrollBar = _salida.get_v_scroll_bar()
	if is_instance_valid(vbar):
		vbar.value = vbar.max_value
	var total_lineas: int = _salida.get_line_count()
	if total_lineas > 0:
		_salida.scroll_to_line(total_lineas - 1)


func _crear_barra_tactil_auxiliar() -> Control:
	var scroll_barra: ScrollContainer = ScrollContainer.new()
	scroll_barra.name = "BarraTactilTerminal"
	scroll_barra.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll_barra.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll_barra.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_barra.custom_minimum_size = Vector2(0, 44)
	scroll_barra.focus_mode = Control.FOCUS_NONE

	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_theme_constant_override("separation", 6)
	hbox.focus_mode = Control.FOCUS_NONE
	scroll_barra.add_child(hbox)

	hbox.add_child(_crear_boton_tactil("TAB", func() -> void:
		if not is_instance_valid(_entrada):
			return
		_manejar_autocompletado_tab()
		_actualizar_overlay_fish()
	))
	hbox.add_child(_crear_boton_tactil("↑", func() -> void:
		if not is_instance_valid(_entrada):
			return
		_navegar_historial(-1)
		_actualizar_overlay_fish()
	))
	hbox.add_child(_crear_boton_tactil("↓", func() -> void:
		if not is_instance_valid(_entrada):
			return
		_navegar_historial(1)
		_actualizar_overlay_fish()
	))
	hbox.add_child(_crear_boton_tactil("→", _aceptar_sugerencia_o_mover_fin))
	hbox.add_child(_crear_boton_tactil("Ctrl+C", _manejar_ctrl_c_tactil, Color(0.973, 0.443, 0.443, 1.0)))
	hbox.add_child(_crear_boton_tactil("ENTER", func() -> void:
		if is_instance_valid(_entrada):
			_on_comando_enviado(_entrada.text)
	, Color(0.133, 0.827, 0.651, 1.0)))
	hbox.add_child(_crear_boton_tactil("ESC", _enviar_tecla_escape))

	return scroll_barra


func _crear_boton_tactil(texto: String, accion: Callable, color_texto: Color = Color(0.918, 0.941, 0.961, 1.0)) -> Button:
	var btn: Button = Button.new()
	btn.text = texto
	btn.custom_minimum_size = Vector2(52 if texto.length() > 3 else 44, 40)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_override("font", FUENTE_MONO)
	btn.add_theme_font_size_override("font_size", 13)
	btn.add_theme_color_override("font_color", color_texto)
	var sb_norm: StyleBoxFlat = StyleBoxFlat.new()
	sb_norm.bg_color = Color(0.145, 0.165, 0.212, 0.95)
	sb_norm.border_color = Color(0.239, 0.682, 0.914, 0.30)
	sb_norm.set_border_width_all(1)
	sb_norm.set_corner_radius_all(6)
	sb_norm.content_margin_left = 10.0
	sb_norm.content_margin_right = 10.0
	sb_norm.content_margin_top = 4.0
	sb_norm.content_margin_bottom = 4.0
	var sb_press: StyleBoxFlat = sb_norm.duplicate() as StyleBoxFlat
	sb_press.bg_color = Color(0.239, 0.682, 0.914, 0.28)
	btn.add_theme_stylebox_override("normal", sb_norm)
	btn.add_theme_stylebox_override("hover", sb_press)
	btn.add_theme_stylebox_override("pressed", sb_press)
	btn.pressed.connect(accion)
	return btn


func _aceptar_sugerencia_o_mover_fin() -> void:
	if not is_instance_valid(_entrada):
		return
	if not _sugerencia_actual.is_empty() and _entrada.caret_column >= _entrada.text.length():
		_entrada.text += _sugerencia_actual
		_entrada.caret_column = _entrada.text.length()
		_sugerencia_actual = ""
		_actualizar_overlay_fish()
		_autocompletado.reiniciar_estado()
	else:
		_entrada.caret_column = _entrada.text.length()


func _manejar_ctrl_c_tactil() -> void:
	if _streaming_activo:
		_cancelar_streaming()
		return
	if is_instance_valid(_entrada):
		if not _entrada.text.is_empty() and is_instance_valid(_salida):
			_salida.append_text("%s\n%s%s[color=#ff5f56]^C[/color]\n" % [
				_formatear_prompt_fish_top_bbcode(),
				_formatear_prompt_fish_bbcode(),
				_escapar_bbcode(_entrada.text),
			])
		_entrada.clear()
	_sugerencia_actual = ""
	if is_instance_valid(_overlay_fish):
		_overlay_fish.text = ""
	_autocompletado.reiniciar_estado()
	_indice_historial = -1
	_borrador_historial = ""


func _enviar_tecla_escape() -> void:
	var ev: InputEventKey = InputEventKey.new()
	ev.keycode = KEY_ESCAPE
	ev.physical_keycode = KEY_ESCAPE
	ev.pressed = true
	Input.parse_input_event(ev)


var _glosa_broadcast_mostrada: bool = false


func _imprimir_bienvenida() -> void:
	if not is_instance_valid(_salida):
		return
	var host_txt: String = _shell.host if _shell != null else "elysium-s7-node01"
	_salida.append_text("[color=#64748b]Elysium OS 2.4 LTS — %s[/color]\n\n" % _escapar_bbcode(host_txt))


func imprimir_mensaje_hacker(texto: String, tipo: String = "broadcast") -> void:
	if not is_instance_valid(_salida):
		return
	var color_hex: String = "#f59e0b"
	var cabecera: String = "Broadcast message from ???@10.7.0.15 (pts/2):"
	if tipo == "pts" or tipo == "whisper":
		color_hex = "#38bdf8"
		cabecera = "[pts/2 — ???@10.7.0.15]"
	elif tipo == "critico":
		color_hex = "#ef4444"
		cabecera = "Broadcast message from ???@10.7.0.15 (pts/2) [CRÍTICO]:"
	var limpio: String = _escapar_bbcode(texto)
	_salida.append_text("\n[color=%s][b]%s[/b][/color]\n" % [color_hex, cabecera])
	if not _glosa_broadcast_mostrada:
		_glosa_broadcast_mostrada = true
		_salida.append_text("[color=#7da1b5][i](Aviso: otro usuario envió este mensaje en vivo a tu terminal.)[/i][/color]\n")
	_salida.append_text("[color=%s]%s[/color]\n\n" % [color_hex, limpio])


func _formatear_prompt() -> String:
	if _shell == null:
		return "soporte@elysium-s7:~$ "
	var ruta: String = _acortar_ruta(_shell.cwd)
	var sufijo_prompt: String = "#" if _shell.usuario == "root" else "$"
	return "%s@elysium-s7:%s%s " % [_shell.usuario, ruta, sufijo_prompt]


func _acortar_ruta(ruta_raw: String) -> String:
	if _shell == null:
		return "~"
	if ruta_raw == _shell.home_dir:
		return "~"
	if ruta_raw.begins_with(_shell.home_dir + "/"):
		return "~" + ruta_raw.substr(_shell.home_dir.length())
	return ruta_raw


func _formatear_prompt_fish_top_bbcode() -> String:
	var usuario_p: String = _shell.usuario if _shell != null else "soporte"
	var host_p: String = _shell.host if _shell != null else "elysium-s7-node01"
	var ruta_p: String = _acortar_ruta(_shell.cwd) if _shell != null else "~"
	var col_user: String = "#ff5f56" if usuario_p == "root" else "#22d3a6"
	return "[color=#3daee9]╭─[/color] [color=%s]%s[/color][color=#64748b]@[/color][color=#8aa6b8]%s[/color] [color=#64748b]in[/color] [color=#f5b971]%s[/color]" % [
		col_user,
		_escapar_bbcode(usuario_p),
		_escapar_bbcode(host_p),
		_escapar_bbcode(ruta_p),
	]


func _formatear_prompt_fish_bbcode() -> String:
	var usuario_p: String = _shell.usuario if _shell != null else "soporte"
	var col_sym: String = "#ff5f56" if usuario_p == "root" else "#22d3a6"
	return "[color=#3daee9]╰─[/color] [color=%s]λ[/color] " % col_sym


func actualizar_prompt() -> void:
	if is_instance_valid(_lbl_prompt_top):
		_lbl_prompt_top.text = _formatear_prompt_fish_top_bbcode()
	if is_instance_valid(_lbl_prompt):
		_lbl_prompt.text = _formatear_prompt_fish_bbcode()


func _on_texto_cambiado(_nuevo: String) -> void:
	_actualizar_overlay_fish()


func _actualizar_overlay_fish() -> void:
	if not is_instance_valid(_entrada) or not is_instance_valid(_overlay_fish) or _fish == null:
		return
	var txt: String = _entrada.text
	if txt.is_empty():
		_sugerencia_actual = ""
		_overlay_fish.text = ""
		return
	_sugerencia_actual = _fish.buscar_sugerencia(txt, _historial)
	_overlay_fish.text = _fish.formatear_bbcode_linea(txt, _sugerencia_actual)


func enfocar_entrada() -> void:
	if is_instance_valid(_entrada) and is_visible_in_tree():
		_entrada.grab_focus()


func ejecutar_comando_externo(linea: String) -> Dictionary:
	return _ejecutar_linea(linea)


func _input(event: InputEvent) -> void:
	if not _streaming_activo or not is_visible_in_tree():
		return
	if event is InputEventKey:
		var ek: InputEventKey = event as InputEventKey
		if ek.pressed and not ek.echo and ek.ctrl_pressed and ek.keycode == KEY_C:
			get_viewport().set_input_as_handled()
			_cancelar_streaming()


func _on_comando_enviado(linea: String) -> void:
	if _streaming_activo:
		return
	if is_instance_valid(_entrada):
		_entrada.clear()
	_sugerencia_actual = ""
	if is_instance_valid(_overlay_fish):
		_overlay_fish.text = ""
	_autocompletado.reiniciar_estado()
	_ejecutar_linea(linea, true)
	if not _streaming_activo:
		call_deferred("enfocar_entrada")


func _ejecutar_linea(linea_raw: String, permitir_streaming: bool = false) -> Dictionary:
	var linea: String = linea_raw.strip_edges()
	if is_instance_valid(_salida):
		var cmd_echo: String = _fish.formatear_bbcode_linea(linea_raw, "") if (_fish != null and not linea_raw.is_empty()) else _escapar_bbcode(linea_raw)
		_salida.append_text("%s\n%s%s\n" % [
			_formatear_prompt_fish_top_bbcode(),
			_formatear_prompt_fish_bbcode(),
			cmd_echo,
		])

	if linea.is_empty():
		return {"ok": true, "stdout": "", "stderr": ""}

	if _historial.is_empty() or _historial[_historial.size() - 1] != linea:
		_historial.append(linea)
	_indice_historial = -1
	_borrador_historial = ""

	if _shell == null:
		return {"ok": false, "stdout": "", "stderr": "ShellLinux no inicializado"}

	var res: Dictionary = _shell.ejecutar_linea(linea)
	if bool(res.get("clear", false)) and is_instance_valid(_salida):
		_salida.clear()
	else:
		var out_txt: String = str(res.get("stdout", ""))
		var err_txt: String = str(res.get("stderr", ""))
		if not out_txt.is_empty() and is_instance_valid(_salida):
			var cmd0: String = linea.split(" ", false)[0] if not linea.is_empty() else ""
			if (cmd0 == "fastfetch" or cmd0 == "neofetch") and bool(res.get("ok", false)):
				_salida.append_text(_formatear_fastfetch_bbcode(out_txt))
			elif permitir_streaming and bool(res.get("ok", false)) and is_inside_tree() and _es_comando_streaming(linea):
				_iniciar_streaming(out_txt)
			else:
				_salida.append_text(_escapar_bbcode(out_txt))
		elif bool(res.get("ok", false)) and err_txt.is_empty() and is_instance_valid(_salida):
			for ev_raw: Variant in res.get("eventos", []):
				if ev_raw is Dictionary and str((ev_raw as Dictionary).get("tipo", "")) == "archivo_escrito":
					var ruta_w: String = str((ev_raw as Dictionary).get("ruta", ""))
					if not ruta_w.is_empty():
						_salida.append_text("[color=#64748b][guardado en %s — usa cat %s para verlo][/color]\n" % [_escapar_bbcode(ruta_w), _escapar_bbcode(ruta_w)])
		if not err_txt.is_empty() and is_instance_valid(_salida):
			_salida.append_text("[color=#f87171]%s[/color]" % _escapar_bbcode(err_txt))

	actualizar_prompt()
	if _respuesta_modifico_vfs(linea, res):
		vfs_modificado.emit()
	comando_ejecutado.emit(linea, res, _shell.cwd)
	return res


func _es_comando_streaming(linea: String) -> bool:
	var toks: PackedStringArray = linea.strip_edges().split(" ", false)
	if toks.is_empty():
		return false
	var idx: int = 0
	if toks[0] == "sudo":
		idx = 1
	if idx >= toks.size():
		return false
	if toks.has("--help") or toks.has("-h"):
		return false
	var cmd: String = toks[idx]
	if cmd == "elysium-update":
		return true
	if cmd == "elysium" and idx + 1 < toks.size() and toks[idx + 1] == "update":
		return true
	if cmd == "pacman" and idx + 1 < toks.size() and toks[idx + 1] in ["-Syu", "-Syyu", "-Su", "-Sy"]:
		return true
	if cmd == "yay" or cmd == "paru":
		return idx + 1 >= toks.size() or toks.has("-Syu") or toks.has("-Su")
	if cmd == "nmap":
		return true
	return false


func _calcular_delay_linea(linea: String) -> float:
	var low: String = linea.strip_edges().to_lower()
	if low.is_empty():
		return 0.08
	if low.begins_with(":: [elysium os]") or low.begins_with(":: sincronizando") or low.begins_with(":: iniciando") or low.begins_with(":: buscando"):
		return 0.30
	if low.begins_with("core ") or low.begins_with("extra ") or low.begins_with("multilib "):
		return 0.36
	if low.contains("descargando") or low.contains("instalando") or low.begins_with("paquetes (") or low.begins_with("resolviendo") or low.begins_with("buscando conflictos"):
		return 0.24
	if low.begins_with(":: actualización") or low.begins_with(":: no hay") or low.begins_with("no hay nada"):
		return 0.20
	return 0.16


func _iniciar_streaming(texto: String) -> void:
	var limpio: String = texto.trim_suffix("\n")
	if limpio.is_empty():
		return
	_stream_lineas = limpio.split("\n", true)
	_stream_indice = 0
	_streaming_activo = true
	if is_instance_valid(_prompt_box):
		_prompt_box.visible = false
	if is_instance_valid(_entrada):
		_entrada.editable = false
	_avanzar_stream_linea()


func _avanzar_stream_linea() -> void:
	if not _streaming_activo:
		return
	if _stream_indice >= _stream_lineas.size():
		_finalizar_streaming()
		return
	var linea_act: String = _stream_lineas[_stream_indice]
	_stream_indice += 1
	if is_instance_valid(_salida):
		_salida.append_text(_escapar_bbcode(linea_act) + "\n")
	if _stream_indice >= _stream_lineas.size():
		_finalizar_streaming()
		return
	if is_instance_valid(_timer_stream):
		_timer_stream.start(_calcular_delay_linea(linea_act))


func _cancelar_streaming() -> void:
	if is_instance_valid(_timer_stream):
		_timer_stream.stop()
	if is_instance_valid(_salida):
		_salida.append_text("[color=#ff5f56]^C[/color]\n")
	_finalizar_streaming()


func _finalizar_streaming() -> void:
	_streaming_activo = false
	_stream_lineas = PackedStringArray()
	_stream_indice = 0
	if is_instance_valid(_prompt_box):
		_prompt_box.visible = true
	if is_instance_valid(_entrada):
		_entrada.editable = true
	actualizar_prompt()
	call_deferred("enfocar_entrada")


func _respuesta_modifico_vfs(linea: String, res: Dictionary) -> bool:
	for ev_raw: Variant in res.get("eventos", []):
		if ev_raw is Dictionary:
			var tipo_ev: String = str((ev_raw as Dictionary).get("tipo", ""))
			if tipo_ev in ["archivo_escrito", "archivo_copiado", "archivo_movido"]:
				return true
	if not bool(res.get("ok", false)):
		return false
	for seg: String in linea.split("&&", false):
		var toks: PackedStringArray = seg.strip_edges().split(" ", false)
		if not toks.is_empty():
			var cmd0: String = toks[0].to_lower()
			if cmd0 in ["mkdir", "touch", "rm", "rmdir", "cp", "mv", "chmod", "chown"]:
				return true
	return false


func _on_input_gui_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not is_instance_valid(_entrada):
		return
	var ek: InputEventKey = event as InputEventKey
	if not ek.pressed or ek.echo:
		return

	if ek.keycode == KEY_TAB:
		_manejar_autocompletado_tab()
		_actualizar_overlay_fish()
		_entrada.accept_event()
		return
	if (ek.keycode == KEY_RIGHT or ek.keycode == KEY_END) and not _sugerencia_actual.is_empty():
		if _entrada.caret_column >= _entrada.text.length() and not ek.shift_pressed:
			_entrada.text += _sugerencia_actual
			_entrada.caret_column = _entrada.text.length()
			_sugerencia_actual = ""
			_actualizar_overlay_fish()
			_autocompletado.reiniciar_estado()
			_entrada.accept_event()
			return
	if ek.keycode == KEY_UP:
		_navegar_historial(-1)
		_actualizar_overlay_fish()
		_entrada.accept_event()
		return
	if ek.keycode == KEY_DOWN:
		_navegar_historial(1)
		_actualizar_overlay_fish()
		_entrada.accept_event()
		return
	_autocompletado.reiniciar_estado()


func _manejar_autocompletado_tab() -> void:
	if _shell == null:
		return
	var comandos: Array[String] = ShellLinuxScript.listar_comandos_linux()
	var res: Dictionary = _autocompletado.completar(
		_entrada.text,
		_entrada.caret_column,
		comandos,
		Callable(_shell, "listar_hijos"),
		_shell.cwd,
		_shell.home_dir
	)
	if bool(res.get("modificado", false)):
		_entrada.text = str(res.get("nuevo_texto", _entrada.text))
		_entrada.caret_column = int(res.get("nuevo_caret", _entrada.text.length()))
	elif bool(res.get("mostrar_sugerencias", false)) and is_instance_valid(_salida):
		var sugs: Array = res.get("sugerencias", []) as Array
		if not sugs.is_empty():
			var partes: PackedStringArray = PackedStringArray()
			for s: Variant in sugs:
				partes.append(str(s))
			_salida.append_text("[color=#22d3a6]%s[/color][color=#eef8fc]%s[/color]\n" % [_escapar_bbcode(_formatear_prompt()), _escapar_bbcode(_entrada.text)])
			_salida.append_text("[color=#94c8e0]%s[/color]\n" % _escapar_bbcode("  ".join(partes)))


func _navegar_historial(delta: int) -> void:
	if _historial.is_empty():
		return
	if delta < 0:
		if _indice_historial == -1:
			_borrador_historial = _entrada.text
			_indice_historial = _historial.size() - 1
		elif _indice_historial > 0:
			_indice_historial -= 1
		_entrada.text = _historial[_indice_historial]
	else:
		if _indice_historial == -1:
			return
		if _indice_historial < _historial.size() - 1:
			_indice_historial += 1
			_entrada.text = _historial[_indice_historial]
		else:
			_indice_historial = -1
			_entrada.text = _borrador_historial
	_entrada.caret_column = _entrada.text.length()


func _formatear_fastfetch_bbcode(raw: String) -> String:
	var datos: Dictionary = {}
	var encabezado: String = "%s@%s" % [
		_shell.usuario if _shell != null else "soporte",
		_shell.host if _shell != null else "elysium-s7-node01",
	]
	for linea: String in raw.split("\n", false):
		var limpia: String = linea.strip_edges()
		if limpia.contains("@") and not limpia.contains(":"):
			var partes_enc: PackedStringArray = limpia.split(" ", false)
			encabezado = partes_enc[partes_enc.size() - 1]
		elif limpia.contains(":"):
			var idx: int = limpia.find(":")
			var k: String = limpia.substr(0, idx).strip_edges()
			var v: String = limpia.substr(idx + 1).strip_edges()
			# Quitar posible fragmento ASCII a la izquierda de la clave
			for clave: String in ["OS", "Host", "Kernel", "Packages", "Shell", "DE", "WM", "Terminal", "CPU", "Memory", "RAM", "Disk (/)"]:
				if k.ends_with(clave):
					datos[clave] = v
					break

	var os_val: String = str(datos.get("OS", "Elysium OS (Sector Siete) 2.4 LTS (Arch Linux x86_64)"))
	var kernel_val: String = str(datos.get("Kernel", "Linux 6.12.6-arch1-1"))
	var pkgs_val: String = str(datos.get("Packages", "842 (pacman)"))
	var shell_val: String = str(datos.get("Shell", "fish / bash 5.2.37"))
	var de_val: String = str(datos.get("DE", "KDE Plasma 6.2.4"))
	var wm_val: String = str(datos.get("WM", "KWin (Wayland)"))
	var term_val: String = str(datos.get("Terminal", "Konsole (Elysium OS)"))
	var cpu_val: String = str(datos.get("CPU", "Intel Core i5-10400"))
	var ram_val: String = str(datos.get("Memory", datos.get("RAM", "3.2 GiB / 8.0 GiB (40%)")))
	var disp_val: String = str(datos.get("Display", "1152x648"))

	var filas: PackedStringArray = PackedStringArray([
		"[color=#3daee9]       /\\         [/color][color=#22d3a6][b]%s[/b][/color]" % _escapar_bbcode(encabezado),
		"[color=#3daee9]      /  \\        [/color][color=#334155]──────────────────────────[/color]",
		"[color=#3daee9]     /\\   \\       [/color][color=#3daee9]╭─ OS[/color]",
		"[color=#3daee9]    /      \\      [/color][color=#64748b]│  [/color][color=#94a3b8]OS:       [/color][color=#eff0f1]%s[/color]" % _escapar_bbcode(os_val),
		"[color=#3daee9]   /   ,,   \\     [/color][color=#64748b]│  [/color][color=#94a3b8]Kernel:   [/color][color=#eff0f1]%s[/color]" % _escapar_bbcode(kernel_val),
		"[color=#3daee9]  /   |  |  -\\    [/color][color=#64748b]│  [/color][color=#94a3b8]Packages: [/color][color=#eff0f1]%s[/color]" % _escapar_bbcode(pkgs_val),
		"[color=#3daee9] /_-''    ''-_\\   [/color][color=#64748b]╰  [/color][color=#94a3b8]Shell:    [/color][color=#eff0f1]%s[/color]" % _escapar_bbcode(shell_val),
		"                  [color=#22d3a6]╭─ DE[/color]",
		"                  [color=#64748b]│  [/color][color=#94a3b8]DE:       [/color][color=#eff0f1]%s[/color]" % _escapar_bbcode(de_val),
		"                  [color=#64748b]│  [/color][color=#94a3b8]WM:       [/color][color=#eff0f1]%s[/color]" % _escapar_bbcode(wm_val),
		"                  [color=#64748b]╰  [/color][color=#94a3b8]Terminal: [/color][color=#eff0f1]%s[/color]" % _escapar_bbcode(term_val),
		"                  [color=#f5b971]╭─ PC[/color]",
		"                  [color=#64748b]│  [/color][color=#94a3b8]CPU:      [/color][color=#eff0f1]%s[/color]" % _escapar_bbcode(cpu_val),
		"                  [color=#64748b]│  [/color][color=#94a3b8]RAM:      [/color][color=#eff0f1]%s[/color]" % _escapar_bbcode(ram_val),
		"                  [color=#64748b]╰  [/color][color=#94a3b8]Display:  [/color][color=#eff0f1]%s[/color]" % _escapar_bbcode(disp_val),
	])
	return "\n".join(filas) + "\n\n"


func _escapar_bbcode(txt: String) -> String:
	return txt.replace("[", "[lb]")
