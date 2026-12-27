extends VBoxContainer

signal vfs_modificado
signal comando_ejecutado(linea: String, resultado: Dictionary, cwd_actual: String)

const AutocompletadoTerminalScript = preload("res://scripts/autocompletado_terminal.gd")
const ShellLinuxScript = preload("res://scripts/shell_linux.gd")
const FUENTE_MONO: FontFile = preload("res://assets/fonts/JetBrainsMono-VariableFont_wght.ttf")

var _shell: ShellLinuxScript = null
var _autocompletado: AutocompletadoTerminalScript = null
var _salida: RichTextLabel = null
var _lbl_prompt: Label = null
var _entrada: LineEdit = null
var _historial: Array[String] = []
var _indice_historial: int = -1
var _borrador_historial: String = ""


func _init(p_shell: ShellLinuxScript = null) -> void:
	_shell = p_shell
	_autocompletado = AutocompletadoTerminalScript.new()
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 6)


func _ready() -> void:
	_construir_ui()
	_imprimir_bienvenida()
	actualizar_prompt()
	call_deferred("enfocar_entrada")


func _construir_ui() -> void:
	var panel_salida: PanelContainer = PanelContainer.new()
	panel_salida.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_salida.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var sb_out: StyleBoxFlat = StyleBoxFlat.new()
	sb_out.bg_color = Color(0.027, 0.055, 0.078, 0.96)
	sb_out.border_color = Color(0.145, 0.290, 0.369, 0.85)
	sb_out.set_border_width_all(1)
	sb_out.set_corner_radius_all(4)
	sb_out.content_margin_left = 10.0
	sb_out.content_margin_right = 10.0
	sb_out.content_margin_top = 8.0
	sb_out.content_margin_bottom = 8.0
	panel_salida.add_theme_stylebox_override("panel", sb_out)
	add_child(panel_salida)

	_salida = RichTextLabel.new()
	_salida.bbcode_enabled = true
	_salida.scroll_following = true
	_salida.selection_enabled = true
	_salida.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_salida.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_salida.add_theme_font_override("normal_font", FUENTE_MONO)
	_salida.add_theme_font_size_override("normal_font_size", 12)
	_salida.add_theme_color_override("default_color", Color(0.855, 0.933, 0.969, 1.0))
	_salida.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed:
			enfocar_entrada()
	)
	panel_salida.add_child(_salida)

	var panel_in: PanelContainer = PanelContainer.new()
	panel_in.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb_in: StyleBoxFlat = StyleBoxFlat.new()
	sb_in.bg_color = Color(0.039, 0.078, 0.110, 0.98)
	sb_in.border_color = Color(0.133, 0.827, 0.651, 0.55)
	sb_in.set_border_width_all(1)
	sb_in.set_corner_radius_all(4)
	sb_in.content_margin_left = 8.0
	sb_in.content_margin_right = 8.0
	sb_in.content_margin_top = 4.0
	sb_in.content_margin_bottom = 4.0
	panel_in.add_theme_stylebox_override("panel", sb_in)
	add_child(panel_in)

	var fila_in: HBoxContainer = HBoxContainer.new()
	fila_in.add_theme_constant_override("separation", 6)
	panel_in.add_child(fila_in)

	_lbl_prompt = Label.new()
	_lbl_prompt.add_theme_font_override("font", FUENTE_MONO)
	_lbl_prompt.add_theme_font_size_override("font_size", 12)
	_lbl_prompt.add_theme_color_override("font_color", Color(0.133, 0.827, 0.651, 1.0))
	fila_in.add_child(_lbl_prompt)

	_entrada = LineEdit.new()
	_entrada.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_entrada.flat = true
	_entrada.caret_blink = true
	_entrada.placeholder_text = "Escribe un comando (ls -la, cd, cat, grep, Tab)..."
	_entrada.add_theme_font_override("font", FUENTE_MONO)
	_entrada.add_theme_font_size_override("font_size", 12)
	_entrada.add_theme_color_override("font_color", Color(0.933, 0.976, 1.0, 1.0))
	_entrada.add_theme_color_override("font_placeholder_color", Color(0.451, 0.592, 0.675, 0.72))
	_entrada.text_submitted.connect(_on_comando_enviado)
	_entrada.gui_input.connect(_on_input_gui_input)
	fila_in.add_child(_entrada)


var _glosa_broadcast_mostrada: bool = false


func _imprimir_bienvenida() -> void:
	if not is_instance_valid(_salida):
		return
	var host_txt: String = _shell.host if _shell != null else "elysium-s7-node01"
	_salida.append_text("[color=#22d3a6]Elysium OS (Sector Siete) 2.4 LTS[/color] — [color=#7fb6d4]%s[/color]\n" % host_txt)
	_salida.append_text("[color=#7da1b5]Terminal Konsole conectada al VFS (sistema de archivos simulado). Usa [b]Tab[/b] para autocompletar y [b]↑/↓[/b] para historial.[/color]\n\n")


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
	var ruta: String = _shell.cwd
	if ruta == _shell.home_dir:
		ruta = "~"
	elif ruta.begins_with(_shell.home_dir + "/"):
		ruta = "~" + ruta.substr(_shell.home_dir.length())
	var sufijo_prompt: String = "#" if _shell.usuario == "root" else "$"
	return "%s@elysium-s7:%s%s " % [_shell.usuario, ruta, sufijo_prompt]


func actualizar_prompt() -> void:
	if is_instance_valid(_lbl_prompt):
		_lbl_prompt.text = _formatear_prompt()


func enfocar_entrada() -> void:
	if is_instance_valid(_entrada) and is_visible_in_tree():
		_entrada.grab_focus()


func ejecutar_comando_externo(linea: String) -> Dictionary:
	return _ejecutar_linea(linea)


func _on_comando_enviado(linea: String) -> void:
	if is_instance_valid(_entrada):
		_entrada.clear()
	_autocompletado.reiniciar_estado()
	_ejecutar_linea(linea)
	call_deferred("enfocar_entrada")


func _ejecutar_linea(linea_raw: String) -> Dictionary:
	var linea: String = linea_raw.strip_edges()
	var prompt_actual: String = _formatear_prompt()
	if is_instance_valid(_salida):
		_salida.append_text("[color=#22d3a6]%s[/color][color=#eef8fc]%s[/color]\n" % [_escapar_bbcode(prompt_actual), _escapar_bbcode(linea_raw)])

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
		_entrada.accept_event()
		return
	if ek.keycode == KEY_UP:
		_navegar_historial(-1)
		_entrada.accept_event()
		return
	if ek.keycode == KEY_DOWN:
		_navegar_historial(1)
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


func _escapar_bbcode(txt: String) -> String:
	return txt.replace("[", "[lb]")
