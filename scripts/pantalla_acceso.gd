extends Control

const ESCENA_MENU_PRINCIPAL: String = "res://scenes/menu_principal.tscn"

const COLOR_BG_TOP := Color("161b22")
const COLOR_BG_BOTTOM := Color("0d1117")
const COLOR_CARD := Color("1b212a")
const COLOR_BORDER := Color(0.239, 0.682, 0.914, 0.42) # #3daee9 @ 0.42
const COLOR_ACCENT := Color("3daee9")
const COLOR_ACCENT_HOVER := Color("5fc2f4")
const COLOR_TEXT := Color("e6edf3")
const COLOR_TEXT_MUTED := Color("8b949e")
const COLOR_ERROR := Color("ff6b6b")
const COLOR_OK := Color("52f599")
const COLOR_INPUT_BG := Color("0d1117")

enum ModoAcceso {
	LOGIN,
	REGISTER,
}

var _modo: ModoAcceso = ModoAcceso.LOGIN
var _enviando: bool = false
var _envio_manual: bool = false
var _redireccionando: bool = false

var _lbl_titulo: Label = null
var _lbl_subtitulo: Label = null
var _lbl_modo: Label = null
var _input_usuario: LineEdit = null
var _input_password: LineEdit = null
var _grupo_confirmar: VBoxContainer = null
var _input_confirmar: LineEdit = null
var _lbl_estado: Label = null
var _btn_principal: Button = null
var _btn_cambiar_modo: Button = null
var _btn_local: Button = null


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_construir_ui()
	_conectar_api()
	_aplicar_modo(ModoAcceso.LOGIN)

	if get_tree() != null and get_tree().has_meta("skip_auto_login_once"):
		get_tree().remove_meta("skip_auto_login_once")
		return

	# En debug/pruebas no hacemos auto-login con session_cache.dat para pedir siempre credenciales.
	if OS.is_debug_build():
		return

	var api: Node = get_node_or_null("/root/ApiClient")
	if api != null:
		if api.has_method("is_authenticated") and bool(api.is_authenticated()):
			_ir_al_menu()
			return
		# Solo intentar fetch_me si hay URL configurada o estamos en Web; bloquear formulario mientras valida.
		if api.has_method("get_base_url"):
			var base_url: String = str(api.get_base_url())
			if OS.has_feature("web") or not base_url.is_empty():
				_set_enviando(true)
				_set_estado("Restaurando sesión...", true)
				api.fetch_me()


func _exit_tree() -> void:
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null:
		return
	if api.has_signal("session_loaded") and api.session_loaded.is_connected(_on_session_loaded):
		api.session_loaded.disconnect(_on_session_loaded)
	if api.has_signal("auth_state_changed") and api.auth_state_changed.is_connected(_on_auth_state_changed):
		api.auth_state_changed.disconnect(_on_auth_state_changed)
	if api.has_signal("request_failed") and api.request_failed.is_connected(_on_request_failed):
		api.request_failed.disconnect(_on_request_failed)


func _conectar_api() -> void:
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null:
		return
	if api.has_signal("session_loaded") and not api.session_loaded.is_connected(_on_session_loaded):
		api.session_loaded.connect(_on_session_loaded)
	if api.has_signal("auth_state_changed") and not api.auth_state_changed.is_connected(_on_auth_state_changed):
		api.auth_state_changed.connect(_on_auth_state_changed)
	if api.has_signal("request_failed") and not api.request_failed.is_connected(_on_request_failed):
		api.request_failed.connect(_on_request_failed)


func _construir_ui() -> void:
	# Fondo con gradiente vertical #161b22 -> #0d1117
	var grad := Gradient.new()
	grad.set_color(0, COLOR_BG_TOP)
	grad.set_color(1, COLOR_BG_BOTTOM)
	var grad_tex := GradientTexture2D.new()
	grad_tex.gradient = grad
	grad_tex.fill = GradientTexture2D.FILL_LINEAR
	grad_tex.fill_from = Vector2(0.0, 0.0)
	grad_tex.fill_to = Vector2(0.0, 1.0)
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.texture = grad_tex
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(bg)

	# Contenedor centrado
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var col_raiz := VBoxContainer.new()
	col_raiz.custom_minimum_size = Vector2(430, 0)
	col_raiz.add_theme_constant_override("separation", 14)
	center.add_child(col_raiz)

	# Cabecera / Logo de Proyecto Quimera / Elysium OS
	var header := VBoxContainer.new()
	header.alignment = BoxContainer.ALIGNMENT_CENTER
	header.add_theme_constant_override("separation", 4)
	col_raiz.add_child(header)

	_lbl_titulo = Label.new()
	_lbl_titulo.text = "PROYECTO QUIMERA"
	_lbl_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_titulo.add_theme_font_size_override("font_size", 26)
	_lbl_titulo.add_theme_color_override("font_color", COLOR_TEXT)
	header.add_child(_lbl_titulo)

	_lbl_subtitulo = Label.new()
	_lbl_subtitulo.text = "ELYSIUM OS  //  SECTOR SIETE"
	_lbl_subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_subtitulo.add_theme_font_size_override("font_size", 12)
	_lbl_subtitulo.add_theme_color_override("font_color", COLOR_ACCENT)
	header.add_child(_lbl_subtitulo)

	# Tarjeta central
	var card := PanelContainer.new()
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = COLOR_CARD
	card_style.border_color = COLOR_BORDER
	card_style.set_border_width_all(1)
	card_style.set_corner_radius_all(8)
	card_style.content_margin_left = 28
	card_style.content_margin_right = 28
	card_style.content_margin_top = 24
	card_style.content_margin_bottom = 24
	card_style.shadow_color = Color(0, 0, 0, 0.45)
	card_style.shadow_size = 18
	card.add_theme_stylebox_override("panel", card_style)
	col_raiz.add_child(card)

	var form := VBoxContainer.new()
	form.add_theme_constant_override("separation", 12)
	card.add_child(form)

	_lbl_modo = Label.new()
	_lbl_modo.text = "INICIAR SESIÓN"
	_lbl_modo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_modo.add_theme_font_size_override("font_size", 15)
	_lbl_modo.add_theme_color_override("font_color", COLOR_TEXT)
	form.add_child(_lbl_modo)

	# Campo Usuario
	var grp_usuario := VBoxContainer.new()
	grp_usuario.add_theme_constant_override("separation", 5)
	form.add_child(grp_usuario)
	var lbl_usuario := Label.new()
	lbl_usuario.text = "Usuario"
	lbl_usuario.add_theme_font_size_override("font_size", 12)
	lbl_usuario.add_theme_color_override("font_color", COLOR_TEXT_MUTED)
	grp_usuario.add_child(lbl_usuario)
	_input_usuario = _crear_input("Ej. operador_s7", false)
	_input_usuario.text_submitted.connect(func(_t: String) -> void: _on_enviar_pressed())
	grp_usuario.add_child(_input_usuario)

	# Campo Contraseña
	var grp_password := VBoxContainer.new()
	grp_password.add_theme_constant_override("separation", 5)
	form.add_child(grp_password)
	var lbl_password := Label.new()
	lbl_password.text = "Contraseña"
	lbl_password.add_theme_font_size_override("font_size", 12)
	lbl_password.add_theme_color_override("font_color", COLOR_TEXT_MUTED)
	grp_password.add_child(lbl_password)
	_input_password = _crear_input("Mínimo 10 caracteres", true)
	_input_password.text_submitted.connect(func(_t: String) -> void: _on_enviar_pressed())
	grp_password.add_child(_input_password)

	# Campo Confirmar Contraseña (solo en Registro)
	_grupo_confirmar = VBoxContainer.new()
	_grupo_confirmar.add_theme_constant_override("separation", 5)
	form.add_child(_grupo_confirmar)
	var lbl_confirmar := Label.new()
	lbl_confirmar.text = "Confirmar contraseña"
	lbl_confirmar.add_theme_font_size_override("font_size", 12)
	lbl_confirmar.add_theme_color_override("font_color", COLOR_TEXT_MUTED)
	_grupo_confirmar.add_child(lbl_confirmar)
	_input_confirmar = _crear_input("Repite tu contraseña", true)
	_input_confirmar.text_submitted.connect(func(_t: String) -> void: _on_enviar_pressed())
	_grupo_confirmar.add_child(_input_confirmar)

	# Mensaje de estado / error en línea
	_lbl_estado = Label.new()
	_lbl_estado.text = ""
	_lbl_estado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_estado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_estado.add_theme_font_size_override("font_size", 12)
	_lbl_estado.add_theme_color_override("font_color", COLOR_ERROR)
	_lbl_estado.custom_minimum_size = Vector2(0, 18)
	form.add_child(_lbl_estado)

	# Botón principal
	_btn_principal = Button.new()
	_btn_principal.custom_minimum_size = Vector2(0, 40)
	_btn_principal.add_theme_font_size_override("font_size", 13)
	_btn_principal.add_theme_color_override("font_color", Color("0d1117"))
	_btn_principal.add_theme_color_override("font_hover_color", Color("0d1117"))
	_btn_principal.add_theme_color_override("font_disabled_color", COLOR_TEXT_MUTED)
	var btn_normal := StyleBoxFlat.new()
	btn_normal.bg_color = COLOR_ACCENT
	btn_normal.set_corner_radius_all(5)
	var btn_hover := StyleBoxFlat.new()
	btn_hover.bg_color = COLOR_ACCENT_HOVER
	btn_hover.set_corner_radius_all(5)
	var btn_disabled := StyleBoxFlat.new()
	btn_disabled.bg_color = Color("2d3748")
	btn_disabled.set_corner_radius_all(5)
	_btn_principal.add_theme_stylebox_override("normal", btn_normal)
	_btn_principal.add_theme_stylebox_override("hover", btn_hover)
	_btn_principal.add_theme_stylebox_override("pressed", btn_hover)
	_btn_principal.add_theme_stylebox_override("disabled", btn_disabled)
	_btn_principal.pressed.connect(_on_enviar_pressed)
	form.add_child(_btn_principal)

	# Enlace para cambiar de modo (Login <-> Registro)
	_btn_cambiar_modo = Button.new()
	_btn_cambiar_modo.flat = true
	_btn_cambiar_modo.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_btn_cambiar_modo.add_theme_font_size_override("font_size", 12)
	_btn_cambiar_modo.add_theme_color_override("font_color", COLOR_ACCENT)
	_btn_cambiar_modo.add_theme_color_override("font_hover_color", COLOR_ACCENT_HOVER)
	_btn_cambiar_modo.pressed.connect(_on_cambiar_modo_pressed)
	form.add_child(_btn_cambiar_modo)

	# Botón secundario discreto: Continuar sin cuenta (Modo Local)
	_btn_local = Button.new()
	_btn_local.text = "Continuar sin cuenta (Modo Local)"
	_btn_local.flat = true
	_btn_local.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_btn_local.add_theme_font_size_override("font_size", 12)
	_btn_local.add_theme_color_override("font_color", COLOR_TEXT_MUTED)
	_btn_local.add_theme_color_override("font_hover_color", COLOR_TEXT)
	_btn_local.pressed.connect(_on_continuar_local_pressed)
	col_raiz.add_child(_btn_local)

	_input_usuario.grab_focus()


func _crear_input(placeholder: String, es_secreto: bool) -> LineEdit:
	var edit := LineEdit.new()
	edit.placeholder_text = placeholder
	edit.secret = es_secreto
	edit.custom_minimum_size = Vector2(0, 36)
	edit.add_theme_font_size_override("font_size", 13)
	edit.add_theme_color_override("font_color", COLOR_TEXT)
	edit.add_theme_color_override("font_placeholder_color", Color("6e7681"))
	var normal := StyleBoxFlat.new()
	normal.bg_color = COLOR_INPUT_BG
	normal.border_color = Color("30363d")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(5)
	normal.content_margin_left = 10
	normal.content_margin_right = 10
	var focus := normal.duplicate() as StyleBoxFlat
	focus.border_color = COLOR_ACCENT
	edit.add_theme_stylebox_override("normal", normal)
	edit.add_theme_stylebox_override("focus", focus)
	return edit


func _aplicar_modo(nuevo_modo: ModoAcceso) -> void:
	_modo = nuevo_modo
	_set_estado("", false)
	if _modo == ModoAcceso.LOGIN:
		_lbl_modo.text = "INICIAR SESIÓN"
		_btn_principal.text = "INICIAR SESIÓN"
		_btn_cambiar_modo.text = "¿No tienes cuenta? Regístrate"
		_grupo_confirmar.visible = false
	else:
		_lbl_modo.text = "REGISTRAR CUENTA"
		_btn_principal.text = "CREAR CUENTA"
		_btn_cambiar_modo.text = "¿Ya tienes cuenta? Inicia sesión"
		_grupo_confirmar.visible = true
		_input_confirmar.text = ""


func _set_enviando(activo: bool) -> void:
	_enviando = activo
	_btn_principal.disabled = activo
	_btn_cambiar_modo.disabled = activo
	_input_usuario.editable = not activo
	_input_password.editable = not activo
	_input_confirmar.editable = not activo


func _set_estado(mensaje: String, es_ok: bool) -> void:
	if not is_instance_valid(_lbl_estado):
		return
	_lbl_estado.text = mensaje
	_lbl_estado.add_theme_color_override("font_color", COLOR_OK if es_ok else COLOR_ERROR)


func _validar_usuario(usuario: String) -> bool:
	var regex := RegEx.new()
	if regex.compile("^[A-Za-z0-9_.-]{3,24}$") != OK:
		return false
	return regex.search(usuario) != null


func _on_cambiar_modo_pressed() -> void:
	if _enviando:
		return
	if _modo == ModoAcceso.LOGIN:
		_aplicar_modo(ModoAcceso.REGISTER)
	else:
		_aplicar_modo(ModoAcceso.LOGIN)


func _on_enviar_pressed() -> void:
	if _enviando or _redireccionando:
		return

	var usuario: String = _input_usuario.text.strip_edges()
	var password: String = _input_password.text

	if not _validar_usuario(usuario):
		_set_estado("Usuario inválido: 3 a 24 caracteres (A-Z, a-z, 0-9, _, ., -).", false)
		return
	if password.length() < 10 or password.length() > 128:
		_set_estado("La contraseña debe tener entre 10 y 128 caracteres.", false)
		return
	if _modo == ModoAcceso.REGISTER and password != _input_confirmar.text:
		_set_estado("Las contraseñas no coinciden.", false)
		return

	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null:
		_set_estado("Cliente de red no disponible. Usa Modo Local.", false)
		return

	_envio_manual = true
	_set_enviando(true)
	if _modo == ModoAcceso.LOGIN:
		_set_estado("Conectando...", true)
		api.login(usuario, password)
	else:
		_set_estado("Creando cuenta...", true)
		api.register(usuario, password)


func _on_continuar_local_pressed() -> void:
	_ir_al_menu()


func _on_session_loaded(_snapshot: Dictionary) -> void:
	_set_enviando(false)
	if not _envio_manual and (OS.is_debug_build() or _usuario_esta_escribiendo()):
		return
	_set_estado("Acceso concedido.", true)
	_ir_al_menu()


func _on_auth_state_changed(new_state: int, user: Dictionary) -> void:
	# AuthState.AUTHENTICATED == 2
	if new_state == 2 and not user.is_empty():
		_set_enviando(false)
		if not _envio_manual and (OS.is_debug_build() or _usuario_esta_escribiendo()):
			return
		_ir_al_menu()
	elif new_state != 2 and _enviando and not _envio_manual:
		# Terminó el intento de restaurar sesión sin sesión válida: desbloquear formulario.
		_set_enviando(false)
		_set_estado("", false)


func _usuario_esta_escribiendo() -> bool:
	return not _input_usuario.text.is_empty() or not _input_password.text.is_empty() or not _input_confirmar.text.is_empty()


func _on_request_failed(endpoint: String, status_code: int, message: String, is_network_error: bool) -> void:
	if endpoint == "/api/session/me":
		if not _envio_manual:
			_set_enviando(false)
			_set_estado("", false)
		return
	if not endpoint.begins_with("/api/auth/"):
		return
	_envio_manual = false
	_set_enviando(false)
	if is_network_error:
		_set_estado("Sin conexión con el servidor. Puedes continuar en Modo Local.", false)
		return
	if status_code == 401:
		_set_estado("Usuario o contraseña incorrectos.", false)
		return
	if status_code == 409:
		_set_estado("El nombre de usuario no está disponible.", false)
		return
	var texto: String = message.strip_edges()
	if texto.is_empty():
		texto = "No se pudo completar la operación (HTTP %d)." % status_code
	_set_estado(texto, false)


func _ir_al_menu() -> void:
	if _redireccionando:
		return
	_redireccionando = true
	get_tree().change_scene_to_file(ESCENA_MENU_PRINCIPAL)
