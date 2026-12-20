extends Control

# Referencias a nodos mediante Nombres Únicos (%)
@onready var logo_ascii: RichTextLabel = %LogoASCII
@onready var margen_principal: MarginContainer = $MargenPrincipal
@onready var scroll_principal: ScrollContainer = get_node_or_null("%ScrollPrincipal") as ScrollContainer
@onready var vbox_principal: VBoxContainer = %VBoxPrincipal
@onready var subtitulo: Label = %Subtitulo
@onready var etiqueta_version: Label = get_node_or_null("%EtiquetaVersion") as Label
@onready var espaciador_teclado: Control = get_node_or_null("%EspaciadorTeclado") as Control
@onready var boton_nueva_partida: Button = %BotonNuevaPartida
@onready var boton_continuar: Button = %BotonContinuar
@onready var boton_opciones: Button = %BotonOpciones
@onready var boton_trofeos: Button = %BotonTrofeos
@onready var boton_salir: Button = %BotonSalir
@onready var capa_transicion: ColorRect = %CapaTransicion
@onready var audio_ui: AudioStreamPlayer = %AudioUI
@onready var panel_modo: Control = %PanelModo
@onready var boton_modo_operador: Button = %BotonModoOperador
@onready var boton_modo_auditor: Button = %BotonModoAuditor
@onready var boton_volver_modo: Button = %BotonVolverModo
@onready var barra_cuenta: PanelContainer = %BarraCuenta
@onready var etiqueta_estado_cuenta: Label = %EtiquetaEstadoCuenta
@onready var boton_consola_admin: Button = %BotonConsolaAdmin
@onready var boton_cerrar_sesion: Button = %BotonCerrarSesion
@onready var contenedor_puerta: CenterContainer = %ContenedorPuerta
@onready var marco_puerta: PanelContainer = %MarcoPuerta
@onready var titulo_auth: Label = %TituloAuth
@onready var hbox_modo_auth: HBoxContainer = get_node_or_null("%HBoxModoAuth") as HBoxContainer
@onready var boton_modo_login: Button = get_node_or_null("%BotonModoLogin") as Button
@onready var boton_modo_registro: Button = get_node_or_null("%BotonModoRegistro") as Button
@onready var contenedor_campos_login: VBoxContainer = %ContenedorCamposLogin
@onready var input_usuario: LineEdit = %InputUsuario
@onready var input_contrasena: LineEdit = %InputContrasena
@onready var label_confirmar_contrasena: Label = get_node_or_null("%LabelConfirmarContrasena") as Label
@onready var input_confirmar_contrasena: LineEdit = get_node_or_null("%InputConfirmarContrasena") as LineEdit
@onready var nota_portal_web: Label = get_node_or_null("%NotaPortalWeb") as Label
@onready var etiqueta_feedback_auth: Label = %EtiquetaFeedbackAuth
@onready var boton_enviar_auth: Button = %BotonEnviarAuth
@onready var boton_entrar_juego: Button = %BotonEntrarJuego
@onready var contenedor_botones: VBoxContainer = %ContenedorBotones

const ESCENA_TERMINAL: String = "res://scenes/main_terminal.tscn"
const ESCENA_OPCIONES: PackedScene = preload("res://scenes/opciones.tscn")
const ESCENA_TROFEOS: String = "res://scenes/trofeos.tscn"
const ESCENA_SELECTOR_INCIDENTES: String = "res://scenes/selector_incidentes.tscn"
const DatosIncidentesScript = preload("res://scripts/datos_incidentes.gd")
const RUTA_CONFIG: String = "user://configuracion.cfg"
const PATRON_USUARIO: String = "^[A-Za-z0-9_.-]{3,24}$"
const META_ENTRADA_CONFIRMADA: String = "sesion_entrada_confirmada"

var boton_incidentes: Button = null
var etiqueta_aviso_incidentes: Label = null
var _auth_en_curso: bool = false
var _verificando_sesion_inicial: bool = false
var _en_menu_juego: bool = false
var _saliendo_a_login: bool = false
var _modo_registro: bool = false
var _regex_usuario: RegEx = RegEx.new()
var _altura_teclado_vp: float = 0.0
var _timer_teclado: Timer = null

const ARTE_LOGO_ASCII: String = """[center][color=#00ff66]
 ██████╗ ██████╗  ██████╗ ██╗   ██╗███████╗ ██████╗████████╗ ██████╗ 
 ██╔══██╗██╔══██╗██╔═══██╗╚██╗ ██╔╝██╔════╝██╔════╝╚══██╔══╝██╔═══██╗
 ██████╔╝██████╔╝██║   ██║ ╚████╔╝ █████╗  ██║        ██║   ██║   ██║
 ██╔═══╝ ██╔══██╗██║   ██║  ╚██╔╝  ██╔══╝  ██║        ██║   ██║   ██║
 ██║     ██║  ██║╚██████╔╝   ██║   ███████╗╚██████╗   ██║   ╚██████╔╝
 ╚═╝     ╚═╝  ╚═╝ ╚═════╝    ╚═╝   ╚══════╝ ╚═════╝   ╚═╝    ╚═════╝ 
  ██████╗ ██╗   ██╗██╗███╗   ███╗███████╗██████╗  █████╗ 
 ██╔═══██╗██║   ██║██║████╗ ████║██╔════╝██╔══██╗██╔══██╗
 ██║   ██║██║   ██║██║██╔████╔██║█████╗  ██████╔╝███████║
 ██║▄▄ ██║██║   ██║██║██║╚██╔╝██║██╔══╝  ██╔══██╗██╔══██║
 ╚██████╔╝╚██████╔╝██║██║ ╚═╝ ██║███████╗██║  ██║██║  ██║
  ╚══▀▀═╝  ╚═════╝ ╚═╝╚═╝     ╚═╝╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝[/color][/center]"""

var transicion_en_curso: bool = false

func _ready() -> void:
	# 0. Cargar preferencias de audio guardadas e iniciar música del menú
	_cargar_configuracion_audio()
	var gestor_musica: Node = get_node_or_null("/root/GestorMusica")
	if gestor_musica != null:
		gestor_musica.reproducir_musica("menu")



	# 1. Renderizar el arte ASCII corporativo
	if is_instance_valid(logo_ascii):
		logo_ascii.clear()
		logo_ascii.append_text(ARTE_LOGO_ASCII)

	# 2. Asegurar estado inicial transparente de la capa de transición
	if is_instance_valid(capa_transicion):
		capa_transicion.visible = true
		capa_transicion.modulate.a = 0.0

	# 3. Conectar señales de los botones
	boton_nueva_partida.pressed.connect(_on_boton_nueva_partida_pressed)
	boton_continuar.pressed.connect(_on_boton_continuar_pressed)
	boton_opciones.pressed.connect(_on_boton_opciones_pressed)
	boton_trofeos.pressed.connect(_on_boton_trofeos_pressed)
	boton_salir.pressed.connect(_on_boton_salir_pressed)
	boton_modo_operador.pressed.connect(_iniciar_nueva_partida.bind(false))
	boton_modo_auditor.pressed.connect(_iniciar_nueva_partida.bind(true))
	boton_volver_modo.pressed.connect(_cerrar_selector_modo)

	boton_incidentes = get_node_or_null("%BotonIncidentes") as Button
	if boton_incidentes == null and is_instance_valid(boton_nueva_partida):
		var contenedor_acciones: Node = boton_nueva_partida.get_parent()
		if contenedor_acciones != null:
			boton_incidentes = Button.new()
			boton_incidentes.name = "BotonIncidentes"
			boton_incidentes.text = "[ MODO INCIDENTES ]"
			boton_incidentes.flat = boton_nueva_partida.flat
			boton_incidentes.custom_minimum_size = boton_nueva_partida.custom_minimum_size
			contenedor_acciones.add_child(boton_incidentes)
			var indice_continuar: int = boton_continuar.get_index() if is_instance_valid(boton_continuar) else 1
			contenedor_acciones.move_child(boton_incidentes, mini(indice_continuar + 1, contenedor_acciones.get_child_count() - 1))
	if is_instance_valid(boton_incidentes):
		boton_incidentes.pressed.connect(_on_boton_incidentes_pressed)
		if not DatosIncidentesScript.MODO_INCIDENTES_HABILITADO:
			boton_incidentes.text = "MODO INCIDENTES (NO DISPONIBLE)"
			boton_incidentes.tooltip_text = DatosIncidentesScript.AVISO_MODO_INCIDENTES_NO_DISPONIBLE
			boton_incidentes.modulate = Color(0.65, 0.72, 0.68, 0.85)

	if is_instance_valid(panel_modo):
		panel_modo.visible = false

	_regex_usuario.compile(PATRON_USUARIO)
	_conectar_ui_auth()
	_conectar_api_cliente()

	# 4. Habilitar botón Continuar si existe partida guardada
	if FileAccess.file_exists("user://quimera.save"):
		boton_continuar.disabled = false

	_aplicar_estilo_visual_menu()
	_configurar_monitor_teclado()
	_ajustar_layout_responsivo()
	if not get_viewport().size_changed.is_connected(_ajustar_layout_responsivo):
		get_viewport().size_changed.connect(_ajustar_layout_responsivo)
	_iniciar_estado_puerta()


func _exit_tree() -> void:
	_desconectar_api_cliente()
	if is_instance_valid(_timer_teclado):
		_timer_teclado.stop()
	if get_viewport() != null and get_viewport().size_changed.is_connected(_ajustar_layout_responsivo):
		get_viewport().size_changed.disconnect(_ajustar_layout_responsivo)


func _configurar_monitor_teclado() -> void:
	_timer_teclado = Timer.new()
	_timer_teclado.wait_time = 0.15
	_timer_teclado.one_shot = false
	_timer_teclado.timeout.connect(_on_timer_teclado_timeout)
	add_child(_timer_teclado)


func _obtener_altura_teclado_viewport() -> float:
	if DisplayServer.get_name() == "headless":
		return 0.0
	if not DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):
		return 0.0
	var kb_px: int = DisplayServer.virtual_keyboard_get_height()
	if kb_px <= 0:
		return 0.0
	var win_h: float = float(DisplayServer.window_get_size().y)
	var vp_h: float = get_viewport_rect().size.y
	if win_h <= 0.0 or vp_h <= 0.0:
		return 0.0
	return clampf(float(kb_px) * (vp_h / win_h), 0.0, vp_h * 0.75)


func _on_timer_teclado_timeout() -> void:
	var nueva_alt: float = _obtener_altura_teclado_viewport()
	if not is_equal_approx(nueva_alt, _altura_teclado_vp):
		_ajustar_layout_responsivo()
		var foco: Control = get_viewport().gui_get_focus_owner()
		if foco is LineEdit:
			call_deferred("_asegurar_control_visible", foco)


func _asegurar_control_visible(ctrl: Control) -> void:
	if not is_instance_valid(scroll_principal) or not is_instance_valid(ctrl):
		return
	scroll_principal.ensure_control_visible(ctrl)


func _on_campo_login_focus_entered(campo: LineEdit) -> void:
	if is_instance_valid(_timer_teclado):
		_timer_teclado.start()
	_ajustar_layout_responsivo()
	call_deferred("_asegurar_control_visible", campo)


func _on_campo_login_focus_exited() -> void:
	call_deferred("_evaluar_cierre_teclado")


func _evaluar_cierre_teclado() -> void:
	var foco: Control = get_viewport().gui_get_focus_owner() if get_viewport() != null else null
	if foco is LineEdit:
		return
	if is_instance_valid(_timer_teclado):
		_timer_teclado.stop()
	_ajustar_layout_responsivo()


func _ajustar_layout_responsivo() -> void:
	var tam: Vector2 = get_viewport_rect().size
	if tam.x <= 0.0 or tam.y <= 0.0:
		return

	_altura_teclado_vp = _obtener_altura_teclado_viewport()
	var h: float = maxf(140.0, tam.y - _altura_teclado_vp)
	var kb_abierto: bool = _altura_teclado_vp > 0.0
	var modo_compacto: bool = h < 420.0 or (kb_abierto and tam.x > tam.y)

	if is_instance_valid(espaciador_teclado):
		espaciador_teclado.custom_minimum_size.y = _altura_teclado_vp

	var pad_x: int = clampi(int(tam.x * 0.025), 10, 36)
	var pad_y: int = 2 if modo_compacto else clampi(int(h * 0.015), 4, 14)
	if is_instance_valid(margen_principal):
		margen_principal.add_theme_constant_override("margin_left", pad_x)
		margen_principal.add_theme_constant_override("margin_right", pad_x)
		margen_principal.add_theme_constant_override("margin_top", pad_y)
		margen_principal.add_theme_constant_override("margin_bottom", 2 if kb_abierto else pad_y)

	if is_instance_valid(vbox_principal):
		vbox_principal.add_theme_constant_override("separation", 2 if (modo_compacto or h < 480.0) else (4 if h < 600.0 else 5))
		vbox_principal.alignment = BoxContainer.ALIGNMENT_BEGIN if (kb_abierto or modo_compacto) else BoxContainer.ALIGNMENT_CENTER

	if is_instance_valid(logo_ascii):
		logo_ascii.visible = not modo_compacto
		var tam_logo: int = 7 if h < 400.0 else (9 if h < 500.0 else (10 if h < 580.0 else (11 if h < 700.0 else 12)))
		logo_ascii.add_theme_font_size_override("normal_font_size", tam_logo)
		logo_ascii.add_theme_constant_override("line_separation", -3 if h < 500.0 else -2)

	if is_instance_valid(subtitulo):
		subtitulo.visible = not modo_compacto
		subtitulo.add_theme_font_size_override("font_size", 10 if h < 460.0 else 13)

	if is_instance_valid(etiqueta_version):
		etiqueta_version.visible = not modo_compacto

	if is_instance_valid(marco_puerta):
		var ancho_puerta: float = minf(480.0, maxf(240.0, tam.x - float(pad_x * 2 + 12)))
		marco_puerta.custom_minimum_size.x = ancho_puerta


func _crear_stylebox_menu(bg: Color, border: Color, borde_px: int = 1, radio: int = 6, pad_x: int = 14, pad_y: int = 9) -> StyleBoxFlat:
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


func _estilizar_boton_menu(boton: Button) -> void:
	if not is_instance_valid(boton):
		return
	boton.add_theme_stylebox_override("normal", _crear_stylebox_menu(Color(0.025, 0.050, 0.040, 0.95), Color(0.16, 0.62, 0.42, 0.78), 1, 6, 14, 5))
	boton.add_theme_stylebox_override("hover", _crear_stylebox_menu(Color(0.050, 0.120, 0.088, 0.98), Color(0.24, 0.90, 0.56, 0.92), 1, 6, 14, 5))
	boton.add_theme_stylebox_override("pressed", _crear_stylebox_menu(Color(0.075, 0.190, 0.135, 1.0), Color(0.35, 1.0, 0.65, 1.0), 2, 6, 14, 5))
	boton.add_theme_stylebox_override("focus", _crear_stylebox_menu(Color(0.045, 0.105, 0.078, 0.98), Color(0.32, 0.96, 0.60, 0.95), 2, 6, 14, 5))
	boton.add_theme_stylebox_override("disabled", _crear_stylebox_menu(Color(0.022, 0.032, 0.028, 0.65), Color(0.16, 0.30, 0.24, 0.40), 1, 6, 14, 5))
	boton.add_theme_color_override("font_color", Color(0.84, 0.97, 0.89, 1.0))
	boton.add_theme_color_override("font_hover_color", Color(0.95, 1.0, 0.97, 1.0))
	boton.add_theme_color_override("font_focus_color", Color(0.95, 1.0, 0.97, 1.0))
	boton.add_theme_color_override("font_disabled_color", Color(0.45, 0.56, 0.50, 0.75))


func _aplicar_estilo_visual_menu() -> void:
	for btn: Button in [
		boton_nueva_partida,
		boton_continuar,
		boton_incidentes,
		boton_opciones,
		boton_trofeos,
		boton_salir,
		boton_modo_operador,
		boton_modo_auditor,
		boton_volver_modo,
		boton_consola_admin,
		boton_cerrar_sesion,
		boton_enviar_auth,
		boton_entrar_juego,
		boton_modo_login,
		boton_modo_registro,
	]:
		_estilizar_boton_menu(btn)
	_actualizar_estilo_tabs_auth()
	if is_instance_valid(boton_entrar_juego):
		boton_entrar_juego.add_theme_stylebox_override("normal", _crear_stylebox_menu(Color(0.04, 0.14, 0.095, 0.98), Color(0.28, 1.0, 0.62, 0.95), 2, 6, 16, 12))
		boton_entrar_juego.add_theme_color_override("font_color", Color(0.92, 1.0, 0.95, 1.0))
	if is_instance_valid(boton_consola_admin):
		boton_consola_admin.add_theme_stylebox_override("normal", _crear_stylebox_menu(Color(0.08, 0.06, 0.02, 0.96), Color(0.96, 0.65, 0.14, 0.88), 1, 6))
		boton_consola_admin.add_theme_color_override("font_color", Color(0.98, 0.78, 0.34, 1.0))
	if is_instance_valid(barra_cuenta):
		barra_cuenta.add_theme_stylebox_override("panel", _crear_stylebox_menu(Color(0.020, 0.042, 0.034, 0.94), Color(0.14, 0.50, 0.36, 0.75), 1, 6, 12, 5))
	var marco_modo: PanelContainer = get_node_or_null("PanelModo/CentradorModo/MarcoModo") as PanelContainer
	if is_instance_valid(marco_modo):
		marco_modo.add_theme_stylebox_override("panel", _crear_stylebox_menu(Color(0.020, 0.038, 0.032, 0.97), Color(0.18, 0.78, 0.45, 0.92), 2, 8, 22, 18))
	if is_instance_valid(marco_puerta):
		marco_puerta.add_theme_stylebox_override("panel", _crear_stylebox_menu(Color(0.018, 0.036, 0.030, 0.98), Color(0.18, 0.82, 0.48, 0.92), 2, 8, 22, 18))
	for campo: LineEdit in [input_usuario, input_contrasena, input_confirmar_contrasena]:
		if is_instance_valid(campo):
			campo.add_theme_stylebox_override("normal", _crear_stylebox_menu(Color(0.014, 0.026, 0.022, 0.98), Color(0.16, 0.52, 0.38, 0.82), 1, 5, 10, 7))
			campo.add_theme_stylebox_override("focus", _crear_stylebox_menu(Color(0.018, 0.036, 0.030, 1.0), Color(0.32, 0.98, 0.60, 0.98), 2, 5, 10, 7))
			campo.add_theme_color_override("font_color", Color(0.90, 0.99, 0.94, 1.0))
			campo.add_theme_color_override("font_placeholder_color", Color(0.45, 0.60, 0.53, 0.82))
	var filtro_crt: ColorRect = get_node_or_null("CapaCRT/FiltroCRT") as ColorRect
	if is_instance_valid(filtro_crt) and filtro_crt.material is ShaderMaterial:
		var mat_crt: ShaderMaterial = filtro_crt.material as ShaderMaterial
		mat_crt.set_shader_parameter("vignette_intensity", 0.12)
		mat_crt.set_shader_parameter("vignette_smoothness", 0.28)
		if OS.has_feature("web"):
			mat_crt.set_shader_parameter("chromatic_aberration", 0.0)
			mat_crt.set_shader_parameter("flicker_intensity", 0.0)
			mat_crt.set_shader_parameter("noise_intensity", 0.0)


func _actualizar_estilo_tabs_auth() -> void:
	if is_instance_valid(boton_modo_login):
		var activo_l: bool = not _modo_registro
		boton_modo_login.add_theme_stylebox_override(
			"normal",
			_crear_stylebox_menu(
				Color(0.055, 0.145, 0.102, 0.98) if activo_l else Color(0.018, 0.032, 0.028, 0.85),
				Color(0.30, 0.98, 0.62, 0.95) if activo_l else Color(0.14, 0.42, 0.34, 0.60),
				2 if activo_l else 1,
				6,
				10,
				5
			)
		)
	if is_instance_valid(boton_modo_registro):
		var activo_r: bool = _modo_registro
		boton_modo_registro.add_theme_stylebox_override(
			"normal",
			_crear_stylebox_menu(
				Color(0.055, 0.145, 0.102, 0.98) if activo_r else Color(0.018, 0.032, 0.028, 0.85),
				Color(0.30, 0.98, 0.62, 0.95) if activo_r else Color(0.14, 0.42, 0.34, 0.60),
				2 if activo_r else 1,
				6,
				10,
				5
			)
		)


func _establecer_modo_auth(es_registro: bool, limpiar_feedback: bool = true) -> void:
	_modo_registro = es_registro
	if is_instance_valid(titulo_auth):
		titulo_auth.text = "ACCESO AL NODO // REGISTRAR CUENTA" if _modo_registro else "ACCESO AL NODO // INICIAR SESIÓN"
	if is_instance_valid(label_confirmar_contrasena):
		label_confirmar_contrasena.visible = _modo_registro
	if is_instance_valid(input_confirmar_contrasena):
		input_confirmar_contrasena.visible = _modo_registro
		if not _modo_registro:
			input_confirmar_contrasena.text = ""
	if is_instance_valid(boton_enviar_auth) and not _auth_en_curso:
		boton_enviar_auth.text = "[ CREAR CUENTA ]" if _modo_registro else "[ INICIAR SESIÓN ]"
	if is_instance_valid(nota_portal_web):
		nota_portal_web.text = "¿Ya tienes cuenta? Pulsa [ INICIAR SESIÓN ]." if _modo_registro else "¿No tienes cuenta? Pulsa [ REGISTRARSE ] para crear tu operador."
	_actualizar_estilo_tabs_auth()
	if limpiar_feedback:
		_mostrar_feedback_auth(
			"Crea una cuenta nueva de operador (usuario y contraseña)." if _modo_registro else "Inicia sesión para entrar a Proyecto Quimera.",
			false
		)


func _conectar_ui_auth() -> void:
	if is_instance_valid(boton_consola_admin):
		boton_consola_admin.pressed.connect(_on_boton_consola_admin_pressed)
	if is_instance_valid(boton_cerrar_sesion):
		boton_cerrar_sesion.pressed.connect(_on_boton_cerrar_sesion_pressed)
	if is_instance_valid(boton_modo_login):
		boton_modo_login.pressed.connect(_establecer_modo_auth.bind(false))
	if is_instance_valid(boton_modo_registro):
		boton_modo_registro.pressed.connect(_establecer_modo_auth.bind(true))
	if is_instance_valid(boton_enviar_auth):
		boton_enviar_auth.pressed.connect(_on_boton_enviar_auth_pressed)
	if is_instance_valid(boton_entrar_juego):
		boton_entrar_juego.pressed.connect(_on_boton_entrar_juego_pressed)
	if is_instance_valid(input_usuario):
		input_usuario.focus_entered.connect(_on_campo_login_focus_entered.bind(input_usuario))
		input_usuario.focus_exited.connect(_on_campo_login_focus_exited)
		input_usuario.text_submitted.connect(func(_t: String) -> void:
			if is_instance_valid(input_contrasena):
				input_contrasena.grab_focus()
		)
	if is_instance_valid(input_contrasena):
		input_contrasena.focus_entered.connect(_on_campo_login_focus_entered.bind(input_contrasena))
		input_contrasena.focus_exited.connect(_on_campo_login_focus_exited)
		input_contrasena.text_submitted.connect(func(_t: String) -> void:
			if _modo_registro and is_instance_valid(input_confirmar_contrasena):
				input_confirmar_contrasena.grab_focus()
			else:
				_on_boton_enviar_auth_pressed()
		)
	if is_instance_valid(input_confirmar_contrasena):
		input_confirmar_contrasena.focus_entered.connect(_on_campo_login_focus_entered.bind(input_confirmar_contrasena))
		input_confirmar_contrasena.focus_exited.connect(_on_campo_login_focus_exited)
		input_confirmar_contrasena.text_submitted.connect(func(_t: String) -> void:
			_on_boton_enviar_auth_pressed()
		)


func _conectar_api_cliente() -> void:
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null:
		return
	if api.has_signal("sesion_actualizada") and not api.is_connected("sesion_actualizada", _on_api_sesion_actualizada):
		api.connect("sesion_actualizada", _on_api_sesion_actualizada)
	if api.has_signal("sesion_cerrada") and not api.is_connected("sesion_cerrada", _on_api_sesion_cerrada):
		api.connect("sesion_cerrada", _on_api_sesion_cerrada)
	if api.has_signal("autenticacion_requerida") and not api.is_connected("autenticacion_requerida", _on_api_autenticacion_requerida):
		api.connect("autenticacion_requerida", _on_api_autenticacion_requerida)
	if api.has_signal("error_api") and not api.is_connected("error_api", _on_api_error):
		api.connect("error_api", _on_api_error)


func _desconectar_api_cliente() -> void:
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null:
		return
	if api.has_signal("sesion_actualizada") and api.is_connected("sesion_actualizada", _on_api_sesion_actualizada):
		api.disconnect("sesion_actualizada", _on_api_sesion_actualizada)
	if api.has_signal("sesion_cerrada") and api.is_connected("sesion_cerrada", _on_api_sesion_cerrada):
		api.disconnect("sesion_cerrada", _on_api_sesion_cerrada)
	if api.has_signal("autenticacion_requerida") and api.is_connected("autenticacion_requerida", _on_api_autenticacion_requerida):
		api.disconnect("autenticacion_requerida", _on_api_autenticacion_requerida)
	if api.has_signal("error_api") and api.is_connected("error_api", _on_api_error):
		api.disconnect("error_api", _on_api_error)


func _iniciar_estado_puerta() -> void:
	var api: Node = get_node_or_null("/root/ApiClient")
	var autenticado: bool = api != null and bool(api.call("esta_autenticado"))
	var entrada_previa: bool = get_tree().has_meta(META_ENTRADA_CONFIRMADA) and bool(get_tree().get_meta(META_ENTRADA_CONFIRMADA))

	_actualizar_barra_cuenta()
	if autenticado:
		get_tree().set_meta(META_ENTRADA_CONFIRMADA, true)
		_mostrar_menu_juego()
		return

	_en_menu_juego = false
	_mostrar_puerta_login("Inicia sesión para entrar a Proyecto Quimera.", false)

	if DisplayServer.get_name() != "headless" and api != null:
		_verificando_sesion_inicial = true
		var cache_ux: Dictionary = api.call("obtener_cache_sesion_visual") as Dictionary if api.has_method("obtener_cache_sesion_visual") else {}
		var nombre_cache: String = str(cache_ux.get("username", ""))
		print("[Auth] Verificando sesión activa...")
		_mostrar_feedback_auth(
			"Verificando sesión (%s)..." % nombre_cache if not nombre_cache.is_empty() else "Verificando sesión activa...",
			false
		)
		if api.has_method("esta_ocupado") and not bool(api.call("esta_ocupado")):
			api.call("rehidratar_sesion")


func _mostrar_puerta_login(mensaje: String, es_error: bool) -> void:
	_en_menu_juego = false
	if is_instance_valid(panel_modo):
		panel_modo.visible = false
	if is_instance_valid(contenedor_botones):
		contenedor_botones.visible = false
	if is_instance_valid(contenedor_puerta):
		contenedor_puerta.visible = true
	if is_instance_valid(hbox_modo_auth):
		hbox_modo_auth.visible = true
	if is_instance_valid(titulo_auth):
		titulo_auth.text = "ACCESO AL NODO // REGISTRAR CUENTA" if _modo_registro else "ACCESO AL NODO // INICIAR SESIÓN"
	if is_instance_valid(contenedor_campos_login):
		contenedor_campos_login.visible = true
	_establecer_modo_auth(_modo_registro, false)
	if is_instance_valid(boton_entrar_juego):
		boton_entrar_juego.visible = false
		boton_entrar_juego.disabled = true
	_mostrar_feedback_auth(mensaje, es_error)
	if is_instance_valid(input_usuario) and input_usuario.has_focus():
		input_usuario.release_focus()


func _mostrar_puerta_listo() -> void:
	_en_menu_juego = false
	var api: Node = get_node_or_null("/root/ApiClient")
	var nombre: String = "operador"
	var rol_texto: String = ""
	if api != null:
		var u: Dictionary = api.call("obtener_usuario") as Dictionary
		nombre = str(u.get("username", "operador"))
		if bool(api.call("es_superadmin")):
			rol_texto = " [SUPERADMIN]"
	if is_instance_valid(contenedor_botones):
		contenedor_botones.visible = false
	if is_instance_valid(contenedor_puerta):
		contenedor_puerta.visible = true
	if is_instance_valid(hbox_modo_auth):
		hbox_modo_auth.visible = false
	if is_instance_valid(titulo_auth):
		titulo_auth.text = "SESIÓN ACTIVA // LISTO PARA INGRESAR"
	if is_instance_valid(contenedor_campos_login):
		contenedor_campos_login.visible = false
	if is_instance_valid(boton_entrar_juego):
		boton_entrar_juego.visible = true
		boton_entrar_juego.disabled = false
		boton_entrar_juego.grab_focus()
	_mostrar_feedback_auth("Acceso verificado: %s%s." % [nombre, rol_texto], false)


func _mostrar_menu_juego() -> void:
	_en_menu_juego = true
	if is_instance_valid(contenedor_puerta):
		contenedor_puerta.visible = false
	if is_instance_valid(contenedor_botones):
		contenedor_botones.visible = true
	if is_instance_valid(boton_nueva_partida):
		boton_nueva_partida.grab_focus()


func _on_boton_entrar_juego_pressed() -> void:
	if transicion_en_curso:
		return
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null or not bool(api.call("esta_autenticado")):
		_mostrar_puerta_login("Inicia sesión para entrar a Proyecto Quimera.", true)
		return
	_reproducir_audio_ui()
	get_tree().set_meta(META_ENTRADA_CONFIRMADA, true)
	_mostrar_menu_juego()


func _limpiar_campos_contrasena() -> void:
	if is_instance_valid(input_contrasena):
		input_contrasena.text = ""
	if is_instance_valid(input_confirmar_contrasena):
		input_confirmar_contrasena.text = ""


func _establecer_carga_auth(en_curso: bool, mensaje: String = "") -> void:
	_auth_en_curso = en_curso
	for btn: Button in [boton_enviar_auth, boton_cerrar_sesion, boton_modo_login, boton_modo_registro]:
		if is_instance_valid(btn):
			btn.disabled = en_curso
	for campo: LineEdit in [input_usuario, input_contrasena, input_confirmar_contrasena]:
		if is_instance_valid(campo):
			campo.editable = not en_curso
	if is_instance_valid(boton_enviar_auth):
		if en_curso:
			boton_enviar_auth.text = "[ REGISTRANDO... ]" if _modo_registro else "[ VERIFICANDO... ]"
		else:
			boton_enviar_auth.text = "[ CREAR CUENTA ]" if _modo_registro else "[ INICIAR SESIÓN ]"
	if not mensaje.is_empty():
		_mostrar_feedback_auth(mensaje, false)


func _mostrar_feedback_auth(texto: String, es_error: bool) -> void:
	if not is_instance_valid(etiqueta_feedback_auth):
		return
	etiqueta_feedback_auth.text = texto
	etiqueta_feedback_auth.add_theme_color_override(
		"font_color",
		Color(1.0, 0.48, 0.44, 1.0) if es_error else Color(0.45, 0.96, 0.68, 1.0)
	)


func validar_formulario_login(usuario: String, contrasena: String, confirmacion: String = "", es_registro: bool = false) -> String:
	var usuario_limpio: String = usuario.strip_edges()
	if _regex_usuario.get_pattern().is_empty():
		_regex_usuario.compile(PATRON_USUARIO)
	if _regex_usuario.search(usuario_limpio) == null:
		return "El usuario debe tener entre 3 y 24 caracteres válidos (letras, números, _ . -)."
	if contrasena.length() < 6 or contrasena.length() > 128:
		return "La contraseña debe tener entre 6 y 128 caracteres."
	if es_registro and contrasena != confirmacion:
		return "Las contraseñas no coinciden."
	return ""


func _on_boton_enviar_auth_pressed() -> void:
	if _auth_en_curso:
		return
	var usuario: String = input_usuario.text if is_instance_valid(input_usuario) else ""
	var contrasena: String = input_contrasena.text if is_instance_valid(input_contrasena) else ""
	var confirmacion: String = input_confirmar_contrasena.text if is_instance_valid(input_confirmar_contrasena) else ""

	var error_validacion: String = validar_formulario_login(usuario, contrasena, confirmacion, _modo_registro)
	if not error_validacion.is_empty():
		_mostrar_feedback_auth(error_validacion, true)
		return

	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null:
		_mostrar_feedback_auth("Cliente API no disponible en este entorno.", true)
		return

	_verificando_sesion_inicial = false
	_reproducir_audio_ui()
	if _modo_registro:
		_establecer_carga_auth(true, "Creando cuenta de operador en el nodo...")
		api.call("register", usuario.strip_edges(), contrasena)
	else:
		_establecer_carga_auth(true, "Validando credenciales con el nodo...")
		api.call("login", usuario.strip_edges(), contrasena)


func _on_boton_cerrar_sesion_pressed() -> void:
	if _auth_en_curso:
		return
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null:
		return
	_reproducir_audio_ui()
	_establecer_carga_auth(true)
	print("[Auth] Cerrando sesión...")
	api.call("logout")


func _on_boton_consola_admin_pressed() -> void:
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null or not bool(api.call("es_superadmin")):
		return
	_reproducir_audio_ui()
	var url_admin: String = str(api.call("obtener_url_panel_admin"))
	if OS.has_feature("web") and ClassDB.class_exists("JavaScriptBridge"):
		var url_js: String = JSON.stringify(url_admin)
		JavaScriptBridge.eval("window.open(" + url_js + ", '_blank', 'noopener,noreferrer');", true)
	else:
		OS.shell_open(url_admin)


func _actualizar_barra_cuenta() -> void:
	var api: Node = get_node_or_null("/root/ApiClient")
	var autenticado: bool = api != null and bool(api.call("esta_autenticado"))
	var es_admin: bool = api != null and bool(api.call("es_superadmin"))

	if autenticado:
		var usuario_dict: Dictionary = api.call("obtener_usuario") as Dictionary
		var nombre: String = str(usuario_dict.get("username", "operador"))
		var rol: String = str(api.get("user_role"))
		if is_instance_valid(barra_cuenta):
			barra_cuenta.visible = true
		if is_instance_valid(etiqueta_estado_cuenta):
			var etiqueta_rol: String = " [SUPERADMIN]" if es_admin else ""
			etiqueta_estado_cuenta.text = "%s%s" % [nombre, etiqueta_rol]
			etiqueta_estado_cuenta.add_theme_color_override(
				"font_color",
				Color(0.98, 0.78, 0.34, 1.0) if es_admin else Color(0.45, 0.98, 0.68, 1.0)
			)
		if is_instance_valid(boton_cerrar_sesion):
			boton_cerrar_sesion.visible = true
		if is_instance_valid(boton_consola_admin):
			boton_consola_admin.visible = es_admin and rol == "superadmin"
			boton_consola_admin.disabled = not (es_admin and rol == "superadmin")
	else:
		if is_instance_valid(barra_cuenta):
			barra_cuenta.visible = false
		if is_instance_valid(etiqueta_estado_cuenta):
			etiqueta_estado_cuenta.text = ""
		if is_instance_valid(boton_cerrar_sesion):
			boton_cerrar_sesion.visible = false
		if is_instance_valid(boton_consola_admin):
			boton_consola_admin.visible = false
			boton_consola_admin.disabled = true


func _traducir_error_auth(codigo_http: int, mensaje_servidor: String) -> String:
	match codigo_http:
		0:
			return "Sin conexión con el servidor. Verifica tu red e intenta de nuevo."
		400:
			return "Datos inválidos: %s" % (mensaje_servidor if not mensaje_servidor.is_empty() else "revisa usuario y contraseña.")
		401:
			return "Credenciales inválidas. Verifica usuario y contraseña."
		409:
			return "Ese nombre de usuario ya está registrado. Elige otro."
		429:
			return "Demasiados intentos. %s" % (mensaje_servidor if not mensaje_servidor.is_empty() else "Espera un momento e intenta de nuevo.")
		_:
			return mensaje_servidor if not mensaje_servidor.is_empty() else "Error HTTP %d." % codigo_http


func _on_api_sesion_actualizada(_snapshot: Dictionary) -> void:
	_verificando_sesion_inicial = false
	_establecer_carga_auth(false)
	_modo_registro = false
	_limpiar_campos_contrasena()
	_actualizar_barra_cuenta()
	get_tree().set_meta(META_ENTRADA_CONFIRMADA, true)
	if not _en_menu_juego:
		_mostrar_menu_juego()


func _on_api_sesion_cerrada() -> void:
	_verificando_sesion_inicial = false
	_saliendo_a_login = false
	transicion_en_curso = false
	if is_instance_valid(capa_transicion):
		capa_transicion.modulate.a = 0.0
	_desbloquear_botones()
	get_tree().set_meta(META_ENTRADA_CONFIRMADA, false)
	_establecer_carga_auth(false)
	_modo_registro = false
	_limpiar_campos_contrasena()
	_actualizar_barra_cuenta()
	_mostrar_puerta_login("Sesión cerrada correctamente.", false)


func _on_api_autenticacion_requerida(_motivo: String) -> void:
	var fue_verificacion: bool = _verificando_sesion_inicial
	_verificando_sesion_inicial = false
	_saliendo_a_login = false
	transicion_en_curso = false
	if is_instance_valid(capa_transicion):
		capa_transicion.modulate.a = 0.0
	_desbloquear_botones()
	get_tree().set_meta(META_ENTRADA_CONFIRMADA, false)
	_establecer_carga_auth(false)
	_actualizar_barra_cuenta()
	if fue_verificacion:
		_mostrar_puerta_login("Inicia sesión con tu cuenta para entrar a Proyecto Quimera.", false)
	else:
		_mostrar_puerta_login("Sesión no válida o expirada. Inicia sesión nuevamente.", true)


func _on_api_error(operacion: String, codigo_http: int, mensaje: String) -> void:
	if operacion in ["login", "register", "logout", "me"]:
		_verificando_sesion_inicial = false
		_establecer_carga_auth(false)
		_limpiar_campos_contrasena()
		if operacion in ["login", "register", "me"]:
			if operacion == "register":
				_modo_registro = true
			_mostrar_puerta_login(_traducir_error_auth(codigo_http, mensaje), true)
		else:
			if _saliendo_a_login:
				_saliendo_a_login = false
				transicion_en_curso = false
				if is_instance_valid(capa_transicion):
					capa_transicion.modulate.a = 0.0
				_desbloquear_botones()
				get_tree().set_meta(META_ENTRADA_CONFIRMADA, false)
				_actualizar_barra_cuenta()
				_mostrar_puerta_login("Inicia sesión para continuar.", false)
			else:
				_actualizar_barra_cuenta()

func _unhandled_input(event: InputEvent) -> void:
	if transicion_en_curso:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		var evento_tecla: InputEventKey = event as InputEventKey
		var foco_actual: Control = get_viewport().gui_get_focus_owner()
		if foco_actual is LineEdit:
			return

		if not _en_menu_juego:
			return

		if is_instance_valid(panel_modo) and panel_modo.visible:
			match evento_tecla.keycode:
				KEY_1, KEY_KP_1:
					get_viewport().set_input_as_handled()
					_iniciar_nueva_partida(false)
				KEY_2, KEY_KP_2:
					get_viewport().set_input_as_handled()
					_iniciar_nueva_partida(true)
				KEY_ESCAPE:
					get_viewport().set_input_as_handled()
					_cerrar_selector_modo()
			return

		match evento_tecla.keycode:
			KEY_1, KEY_KP_1:
				if not boton_nueva_partida.disabled:
					get_viewport().set_input_as_handled()
					_on_boton_nueva_partida_pressed()
			KEY_2, KEY_KP_2:
				if not boton_continuar.disabled:
					get_viewport().set_input_as_handled()
					_on_boton_continuar_pressed()
			KEY_3, KEY_KP_3:
				if not boton_opciones.disabled:
					get_viewport().set_input_as_handled()
					_on_boton_opciones_pressed()
			KEY_4, KEY_KP_4:
				if not boton_trofeos.disabled:
					get_viewport().set_input_as_handled()
					_on_boton_trofeos_pressed()
			KEY_5, KEY_KP_5:
				if not boton_salir.disabled:
					get_viewport().set_input_as_handled()
					_on_boton_salir_pressed()

func _bloquear_botones() -> void:
	boton_nueva_partida.disabled = true
	boton_continuar.disabled = true
	boton_opciones.disabled = true
	boton_trofeos.disabled = true
	boton_salir.disabled = true
	if is_instance_valid(boton_incidentes):
		boton_incidentes.disabled = true


func _desbloquear_botones() -> void:
	boton_nueva_partida.disabled = false
	boton_continuar.disabled = not FileAccess.file_exists("user://quimera.save")
	boton_opciones.disabled = false
	boton_trofeos.disabled = false
	boton_salir.disabled = false
	if is_instance_valid(boton_incidentes):
		boton_incidentes.disabled = false

func _reproducir_audio_ui() -> void:
	if is_instance_valid(audio_ui) and audio_ui.stream != null:
		audio_ui.play()

func _on_boton_nueva_partida_pressed() -> void:
	if transicion_en_curso:
		return
	_reproducir_audio_ui()
	if is_instance_valid(panel_modo):
		panel_modo.visible = true
		boton_modo_operador.grab_focus()

func _cerrar_selector_modo() -> void:
	if transicion_en_curso:
		return
	_reproducir_audio_ui()
	if is_instance_valid(panel_modo):
		panel_modo.visible = false
	boton_nueva_partida.grab_focus()

func _iniciar_nueva_partida(modo_auditor: bool) -> void:
	if transicion_en_curso:
		return
	transicion_en_curso = true

	if is_instance_valid(panel_modo):
		panel_modo.visible = false
	_bloquear_botones()
	boton_modo_operador.disabled = true
	boton_modo_auditor.disabled = true
	boton_volver_modo.disabled = true
	_reproducir_audio_ui()

	boton_nueva_partida.text = "> [ ESTABLECIENDO TÚNEL SSH... ]"

	if is_instance_valid(capa_transicion):
		var tween: Tween = create_tween()
		tween.tween_property(capa_transicion, "modulate:a", 1.0, 0.6).set_trans(Tween.TRANS_SINE)
		await tween.finished

	var gestor_progreso: Node = get_node_or_null("/root/GestorProgreso")
	if gestor_progreso != null:
		if gestor_progreso.has_method("establecer_dia"):
			gestor_progreso.establecer_dia(1)
		if gestor_progreso.has_method("establecer_modo_instructor"):
			gestor_progreso.establecer_modo_instructor(not modo_auditor)
		if gestor_progreso.has_method("reiniciar_intrusion"):
			gestor_progreso.reiniciar_intrusion()

	get_tree().set_meta("modo_auditor", modo_auditor)
	get_tree().set_meta("modo_incidente", false)
	get_tree().set_meta("incidente_id", "")
	get_tree().set_meta("cargar_partida", false)
	get_tree().change_scene_to_file(ESCENA_TERMINAL)

func _on_boton_continuar_pressed() -> void:
	if transicion_en_curso or boton_continuar.disabled:
		return
	_reproducir_audio_ui()
	var gestor_progreso: Node = get_node_or_null("/root/GestorProgreso")
	if gestor_progreso != null and gestor_progreso.has_method("cargar_progreso"):
		gestor_progreso.cargar_progreso()
	get_tree().set_meta("modo_incidente", false)
	get_tree().set_meta("incidente_id", "")
	get_tree().set_meta("cargar_partida", true)
	get_tree().change_scene_to_file("res://scenes/main_terminal.tscn")

func _cargar_configuracion_audio() -> void:
	var config: ConfigFile = ConfigFile.new()
	var sfx_val: float = 1.0
	var music_val: float = 1.0

	if config.load(RUTA_CONFIG) == OK:
		sfx_val = float(config.get_value("audio", "sfx", 1.0))
		music_val = float(config.get_value("audio", "music", 1.0))

	_aplicar_volumen_bus("SFX", sfx_val)
	_aplicar_volumen_bus("Music", music_val)

func _aplicar_volumen_bus(nombre_bus: String, valor_lineal: float) -> void:
	var idx: int = AudioServer.get_bus_index(nombre_bus)
	if idx == -1:
		return
	if valor_lineal <= 0.0:
		AudioServer.set_bus_mute(idx, true)
		AudioServer.set_bus_volume_db(idx, -80.0)
	else:
		AudioServer.set_bus_mute(idx, false)
		AudioServer.set_bus_volume_db(idx, linear_to_db(valor_lineal))

func _on_boton_opciones_pressed() -> void:
	if transicion_en_curso or has_node("Opciones"):
		return
	_reproducir_audio_ui()
	var menu_opciones: CanvasLayer = ESCENA_OPCIONES.instantiate()
	add_child(menu_opciones)
	menu_opciones.tree_exited.connect(func() -> void:
		if is_instance_valid(boton_opciones):
			boton_opciones.call_deferred("grab_focus")
	)

func _on_boton_trofeos_pressed() -> void:
	if transicion_en_curso:
		return
	_reproducir_audio_ui()
	get_tree().change_scene_to_file(ESCENA_TROFEOS)


func _on_boton_incidentes_pressed() -> void:
	if transicion_en_curso:
		return
	_reproducir_audio_ui()
	if not DatosIncidentesScript.MODO_INCIDENTES_HABILITADO:
		_mostrar_aviso_incidentes_no_disponible()
		return
	transicion_en_curso = true
	_bloquear_botones()
	get_tree().change_scene_to_file(ESCENA_SELECTOR_INCIDENTES)

func _mostrar_aviso_incidentes_no_disponible() -> void:
	if not is_instance_valid(boton_incidentes):
		return
	if not is_instance_valid(etiqueta_aviso_incidentes):
		var contenedor: Node = boton_incidentes.get_parent()
		if contenedor == null:
			return
		etiqueta_aviso_incidentes = Label.new()
		etiqueta_aviso_incidentes.name = "AvisoIncidentesNoDisponible"
		etiqueta_aviso_incidentes.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		etiqueta_aviso_incidentes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		etiqueta_aviso_incidentes.self_modulate = Color(1.0, 0.72, 0.25, 1.0)
		contenedor.add_child(etiqueta_aviso_incidentes)
		contenedor.move_child(etiqueta_aviso_incidentes, mini(boton_incidentes.get_index() + 1, contenedor.get_child_count() - 1))
	etiqueta_aviso_incidentes.text = DatosIncidentesScript.AVISO_MODO_INCIDENTES_NO_DISPONIBLE
	etiqueta_aviso_incidentes.visible = true

func _on_boton_salir_pressed() -> void:
	if transicion_en_curso:
		return
	transicion_en_curso = true

	_bloquear_botones()
	_reproducir_audio_ui()

	if OS.has_feature("web"):
		_saliendo_a_login = true
		if is_instance_valid(capa_transicion):
			var tween_web: Tween = create_tween()
			tween_web.tween_property(capa_transicion, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_SINE)
			await tween_web.finished
		get_tree().set_meta(META_ENTRADA_CONFIRMADA, false)
		var api: Node = get_node_or_null("/root/ApiClient")
		if api != null and api.has_method("esta_autenticado") and bool(api.call("esta_autenticado")):
			_establecer_carga_auth(true, "Cerrando sesión...")
			api.call("logout")
			return
		_saliendo_a_login = false
		transicion_en_curso = false
		if is_instance_valid(capa_transicion):
			capa_transicion.modulate.a = 0.0
		_desbloquear_botones()
		_actualizar_barra_cuenta()
		_mostrar_puerta_login("Inicia sesión para continuar.", false)
		return

	if is_instance_valid(capa_transicion):
		var tween: Tween = create_tween()
		tween.tween_property(capa_transicion, "modulate:a", 1.0, 0.4).set_trans(Tween.TRANS_SINE)
		await tween.finished

	get_tree().quit()
