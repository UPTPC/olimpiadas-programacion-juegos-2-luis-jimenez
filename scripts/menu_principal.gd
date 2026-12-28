extends Control

# Referencias a nodos mediante Nombres Únicos (%)
@onready var logo_ascii: RichTextLabel = %LogoASCII
@onready var boton_nueva_partida: Button = %BotonNuevaPartida
@onready var boton_continuar: Button = %BotonContinuar
@onready var boton_opciones: Button = %BotonOpciones
@onready var boton_trofeos: Button = %BotonTrofeos
@onready var boton_creditos: Button = %BotonCreditos
@onready var boton_ciberarena: Button = %BotonCiberarena
@onready var boton_salir: Button = %BotonSalir
@onready var capa_transicion: ColorRect = %CapaTransicion
@onready var audio_ui: AudioStreamPlayer = %AudioUI
@onready var panel_modo: Control = %PanelModo
@onready var boton_modo_operador: Button = %BotonModoOperador
@onready var boton_modo_auditor: Button = %BotonModoAuditor
@onready var boton_volver_modo: Button = %BotonVolverModo

const ESCENA_TERMINAL: String = "res://scenes/escritorio_os.tscn"
const ESCENA_INTRO_DIA: String = "res://scenes/intro_dia.tscn"
const ESCENA_OPCIONES: PackedScene = preload("res://scenes/opciones.tscn")
const ESCENA_TROFEOS: String = "res://scenes/trofeos.tscn"
const ESCENA_CREDITOS: String = "res://scenes/creditos.tscn"
const ESCENA_CIBERARENA: String = "res://scenes/ciberarena.tscn"
const CIBERARENA_ENABLED: bool = false
const ESCENA_SELECTOR_INCIDENTES: String = "res://scenes/selector_incidentes.tscn"
const ESCENA_PANEL_ADMIN: String = "res://scenes/panel_admin.tscn"
const ESCENA_PANTALLA_ACCESO: String = "res://scenes/pantalla_acceso.tscn"
const DatosIncidentesScript = preload("res://scripts/datos_incidentes.gd")
const RUTA_CONFIG: String = "user://configuracion.cfg"
const RUTA_GUARDADO_V2: String = "user://progreso_quimera_v2.cfg"
const RUTA_GUARDADO_LEGACY: String = "user://quimera.save"

var boton_incidentes: Button = null
var etiqueta_aviso_incidentes: Label = null

# UI programática de cuenta / sync / conflicto
var barra_cuenta: PanelContainer = null
var label_cuenta: Label = null
var label_sync_chip: Label = null
var boton_cuenta: Button = null
var boton_panel_admin: Button = null
var aviso_cambiar_password: PanelContainer = null
var modal_auth: Control = null
var auth_input_usuario: LineEdit = null
var auth_input_password: LineEdit = null
var auth_label_estado: Label = null
var auth_boton_login: Button = null
var auth_boton_registro: Button = null
var auth_boton_logout: Button = null
var auth_boton_offline: Button = null
var modal_conflicto: Control = null
var conflicto_label_detalle: Label = null
var conflicto_snapshot_servidor: Dictionary = {}

const ARTE_LOGO_ASCII: String = """[center][color=#e6edf3] ██████╗ ██████╗  ██████╗ ██╗   ██╗███████╗ ██████╗████████╗ ██████╗ 
 ██╔══██╗██╔══██╗██╔═══██╗╚██╗ ██╔╝██╔════╝██╔════╝╚══██╔══╝██╔═══██╗
 ██████╔╝██████╔╝██║   ██║ ╚████╔╝ █████╗  ██║        ██║   ██║   ██║
 ██╔═══╝ ██╔══██╗██║   ██║  ╚██╔╝  ██╔══╝  ██║        ██║   ██║   ██║
 ██║     ██║  ██║╚██████╔╝   ██║   ███████╗╚██████╗   ██║   ╚██████╔╝
 ╚═╝     ╚═╝  ╚═╝ ╚═════╝    ╚═╝   ╚══════╝ ╚═════╝   ╚═╝    ╚═════╝ [/color]
[color=#3daee9]  ██████╗ ██╗   ██╗██╗███╗   ███╗███████╗██████╗  █████╗ 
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



	# 1. Renderizar el arte ASCII recoloreado en paleta Elysium OS (#e6edf3 / #3daee9)
	if is_instance_valid(logo_ascii):
		logo_ascii.visible = true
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
	boton_creditos.pressed.connect(_on_boton_creditos_pressed)
	boton_ciberarena.pressed.connect(_on_boton_ciberarena_pressed)
	if not CIBERARENA_ENABLED and is_instance_valid(boton_ciberarena):
		boton_ciberarena.disabled = true
		boton_ciberarena.text = "Ciberarena [ EN DESARROLLO ]"
		boton_ciberarena.tooltip_text = "Ciberarena está en desarrollo y se habilitará próximamente."
		boton_ciberarena.modulate = Color(0.65, 0.72, 0.68, 0.85)
	boton_salir.pressed.connect(_on_boton_salir_pressed)
	boton_modo_operador.pressed.connect(_iniciar_nueva_partida.bind(false))
	boton_modo_auditor.pressed.connect(_iniciar_nueva_partida.bind(true))
	boton_volver_modo.pressed.connect(_cerrar_selector_modo)

	boton_incidentes = get_node_or_null("%BotonIncidentes") as Button
	if boton_incidentes == null and is_instance_valid(boton_nueva_partida):
		var contenedor_botones: Node = boton_nueva_partida.get_parent()
		if contenedor_botones != null:
			boton_incidentes = Button.new()
			boton_incidentes.name = "BotonIncidentes"
			boton_incidentes.text = "[ MODO INCIDENTES ]"
			boton_incidentes.flat = boton_nueva_partida.flat
			boton_incidentes.custom_minimum_size = boton_nueva_partida.custom_minimum_size
			contenedor_botones.add_child(boton_incidentes)
			var indice_continuar: int = boton_continuar.get_index() if is_instance_valid(boton_continuar) else 1
			contenedor_botones.move_child(boton_incidentes, mini(indice_continuar + 1, contenedor_botones.get_child_count() - 1))
	if is_instance_valid(boton_incidentes):
		boton_incidentes.pressed.connect(_on_boton_incidentes_pressed)
		if not DatosIncidentesScript.MODO_INCIDENTES_HABILITADO:
			boton_incidentes.text = "[ 3. MODO INCIDENTES ] (NO DISPONIBLE)"
			boton_incidentes.tooltip_text = DatosIncidentesScript.AVISO_MODO_INCIDENTES_NO_DISPONIBLE
			boton_incidentes.modulate = Color(0.65, 0.72, 0.68, 0.85)

	if is_instance_valid(panel_modo):
		panel_modo.visible = false

	# 4. Habilitar botón Continuar si existe partida guardada (v2 o legacy)
	if FileAccess.file_exists(RUTA_GUARDADO_V2) or FileAccess.file_exists(RUTA_GUARDADO_LEGACY):
		boton_continuar.disabled = false

	_construir_ui_cuenta_sync()
	_conectar_senales_cuenta_sync()
	_actualizar_ui_cuenta_sync()

	_aplicar_estilo_visual_menu()

	# 5. Foco inicial en el botón principal
	boton_nueva_partida.grab_focus()


func _crear_stylebox_menu(bg: Color, border: Color, borde_px: int = 1, radio: int = 6, pad_x: int = 16, pad_y: int = 5) -> StyleBoxFlat:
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


func _estilizar_boton_menu(boton: Button, variante: String = "normal") -> void:
	if not is_instance_valid(boton):
		return
	boton.add_theme_font_size_override("font_size", 13)
	if variante == "primary":
		var sb_p_norm: StyleBoxFlat = _crear_stylebox_menu(Color("3daee9"), Color("3daee9"), 0, 6, 16, 8)
		sb_p_norm.shadow_color = Color(0.24, 0.68, 0.91, 0.25)
		sb_p_norm.shadow_size = 8
		var sb_p_hov: StyleBoxFlat = _crear_stylebox_menu(Color("5fc2f4"), Color("5fc2f4"), 0, 6, 16, 8)
		sb_p_hov.shadow_color = Color(0.24, 0.68, 0.91, 0.35)
		sb_p_hov.shadow_size = 10
		boton.add_theme_stylebox_override("normal", sb_p_norm)
		boton.add_theme_stylebox_override("hover", sb_p_hov)
		boton.add_theme_stylebox_override("pressed", _crear_stylebox_menu(Color("2b95cf"), Color("5fc2f4"), 0, 6, 16, 8))
		boton.add_theme_stylebox_override("focus", sb_p_hov)
		boton.add_theme_stylebox_override("disabled", _crear_stylebox_menu(Color("2d3748"), Color("2d3748"), 0, 6, 16, 8))
		boton.add_theme_color_override("font_color", Color("0d1117"))
		boton.add_theme_color_override("font_hover_color", Color("0d1117"))
		boton.add_theme_color_override("font_focus_color", Color("0d1117"))
		boton.add_theme_color_override("font_disabled_color", Color("8b949e"))
	elif variante == "danger":
		boton.add_theme_stylebox_override("normal", _crear_stylebox_menu(Color("161b22"), Color(0.973, 0.318, 0.286, 0.65), 1, 6, 16, 6))
		boton.add_theme_stylebox_override("hover", _crear_stylebox_menu(Color(0.973, 0.318, 0.286, 0.14), Color("f85149"), 1, 6, 16, 6))
		boton.add_theme_stylebox_override("pressed", _crear_stylebox_menu(Color(0.973, 0.318, 0.286, 0.24), Color("f85149"), 1, 6, 16, 6))
		boton.add_theme_stylebox_override("focus", _crear_stylebox_menu(Color(0.973, 0.318, 0.286, 0.14), Color("f85149"), 1, 6, 16, 6))
		boton.add_theme_stylebox_override("disabled", _crear_stylebox_menu(Color("161b22"), Color("30363d"), 1, 6, 16, 6))
		boton.add_theme_color_override("font_color", Color("f85149"))
		boton.add_theme_color_override("font_hover_color", Color("ff8079"))
		boton.add_theme_color_override("font_focus_color", Color("ff8079"))
		boton.add_theme_color_override("font_disabled_color", Color("6e7681"))
	elif variante == "admin":
		boton.add_theme_font_size_override("font_size", 11)
		boton.add_theme_stylebox_override("normal", _crear_stylebox_menu(Color(0.239, 0.682, 0.914, 0.12), Color("3daee9"), 1, 5, 10, 4))
		boton.add_theme_stylebox_override("hover", _crear_stylebox_menu(Color(0.239, 0.682, 0.914, 0.24), Color("5fc2f4"), 1, 5, 10, 4))
		boton.add_theme_stylebox_override("pressed", _crear_stylebox_menu(Color(0.239, 0.682, 0.914, 0.32), Color("5fc2f4"), 1, 5, 10, 4))
		boton.add_theme_stylebox_override("focus", _crear_stylebox_menu(Color(0.239, 0.682, 0.914, 0.24), Color("5fc2f4"), 1, 5, 10, 4))
		boton.add_theme_stylebox_override("disabled", _crear_stylebox_menu(Color("161b22"), Color("30363d"), 1, 5, 10, 4))
		boton.add_theme_color_override("font_color", Color("3daee9"))
		boton.add_theme_color_override("font_hover_color", Color("7fd1f8"))
		boton.add_theme_color_override("font_focus_color", Color("7fd1f8"))
		boton.add_theme_color_override("font_disabled_color", Color("6e7681"))
	elif variante == "compact":
		boton.add_theme_font_size_override("font_size", 11)
		boton.add_theme_stylebox_override("normal", _crear_stylebox_menu(Color("161b22"), Color("30363d"), 1, 5, 10, 4))
		boton.add_theme_stylebox_override("hover", _crear_stylebox_menu(Color("1e2938"), Color("3daee9"), 1, 5, 10, 4))
		boton.add_theme_stylebox_override("pressed", _crear_stylebox_menu(Color("1e2938"), Color("3daee9"), 1, 5, 10, 4))
		boton.add_theme_stylebox_override("focus", _crear_stylebox_menu(Color("1e2938"), Color("3daee9"), 1, 5, 10, 4))
		boton.add_theme_stylebox_override("disabled", _crear_stylebox_menu(Color("161b22"), Color("30363d"), 1, 5, 10, 4))
		boton.add_theme_color_override("font_color", Color("d0d7de"))
		boton.add_theme_color_override("font_hover_color", Color("ffffff"))
		boton.add_theme_color_override("font_focus_color", Color("ffffff"))
		boton.add_theme_color_override("font_disabled_color", Color("6e7681"))
	else:
		boton.add_theme_stylebox_override("normal", _crear_stylebox_menu(Color("161b22"), Color("30363d"), 1, 6, 16, 6))
		boton.add_theme_stylebox_override("hover", _crear_stylebox_menu(Color("1e2938"), Color("3daee9"), 1, 6, 16, 6))
		boton.add_theme_stylebox_override("pressed", _crear_stylebox_menu(Color("1e2938"), Color("5fc2f4"), 1, 6, 16, 6))
		boton.add_theme_stylebox_override("focus", _crear_stylebox_menu(Color("1e2938"), Color("3daee9"), 1, 6, 16, 6))
		boton.add_theme_stylebox_override("disabled", _crear_stylebox_menu(Color("161b22"), Color(0.188, 0.212, 0.239, 0.5), 1, 6, 16, 6))
		boton.add_theme_color_override("font_color", Color("e6edf3"))
		boton.add_theme_color_override("font_hover_color", Color("ffffff"))
		boton.add_theme_color_override("font_focus_color", Color("ffffff"))
		boton.add_theme_color_override("font_disabled_color", Color("6e7681"))


func _aplicar_estilo_visual_menu() -> void:
	_estilizar_boton_menu(boton_nueva_partida, "primary")
	for btn: Button in [boton_continuar, boton_incidentes, boton_ciberarena, boton_opciones, boton_trofeos, boton_creditos, boton_modo_operador, boton_modo_auditor, boton_volver_modo]:
		_estilizar_boton_menu(btn, "normal")
	_estilizar_boton_menu(boton_salir, "danger")
	var marco_menu: PanelContainer = get_node_or_null("MargenPrincipal/VBoxPrincipal/MarcoMenu") as PanelContainer
	if is_instance_valid(marco_menu):
		var sb_menu: StyleBoxFlat = _crear_stylebox_menu(Color(0.106, 0.129, 0.165, 0.94), Color(0.239, 0.682, 0.914, 0.40), 1, 12, 24, 20)
		sb_menu.shadow_color = Color(0.24, 0.68, 0.91, 0.08)
		sb_menu.shadow_size = 12
		marco_menu.add_theme_stylebox_override("panel", sb_menu)
	var marco_modo: PanelContainer = get_node_or_null("PanelModo/CentradorModo/MarcoModo") as PanelContainer
	if is_instance_valid(marco_modo):
		var sb_modo: StyleBoxFlat = _crear_stylebox_menu(Color("1b212a"), Color(0.239, 0.682, 0.914, 0.40), 1, 12, 24, 20)
		sb_modo.shadow_color = Color(0.24, 0.68, 0.91, 0.08)
		sb_modo.shadow_size = 12
		marco_modo.add_theme_stylebox_override("panel", sb_modo)

func _unhandled_input(event: InputEvent) -> void:
	if transicion_en_curso:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		var evento_tecla: InputEventKey = event as InputEventKey
		if is_instance_valid(modal_conflicto) and modal_conflicto.visible:
			return
		if is_instance_valid(modal_auth) and modal_auth.visible:
			if evento_tecla.keycode == KEY_ESCAPE:
				get_viewport().set_input_as_handled()
				_cerrar_modal_auth()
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
				if is_instance_valid(boton_incidentes) and not boton_incidentes.disabled:
					get_viewport().set_input_as_handled()
					_on_boton_incidentes_pressed()
			KEY_4, KEY_KP_4:
				if is_instance_valid(boton_ciberarena) and not boton_ciberarena.disabled:
					get_viewport().set_input_as_handled()
					_on_boton_ciberarena_pressed()
			KEY_5, KEY_KP_5:
				if not boton_opciones.disabled:
					get_viewport().set_input_as_handled()
					_on_boton_opciones_pressed()
			KEY_6, KEY_KP_6:
				if not boton_trofeos.disabled:
					get_viewport().set_input_as_handled()
					_on_boton_trofeos_pressed()
			KEY_7, KEY_KP_7:
				if is_instance_valid(boton_creditos) and not boton_creditos.disabled:
					get_viewport().set_input_as_handled()
					_on_boton_creditos_pressed()
			KEY_8, KEY_KP_8:
				if not boton_salir.disabled:
					get_viewport().set_input_as_handled()
					_on_boton_salir_pressed()

func _bloquear_botones() -> void:
	boton_nueva_partida.disabled = true
	boton_continuar.disabled = true
	boton_opciones.disabled = true
	boton_trofeos.disabled = true
	if is_instance_valid(boton_creditos):
		boton_creditos.disabled = true
	boton_ciberarena.disabled = true
	boton_salir.disabled = true
	if is_instance_valid(boton_incidentes):
		boton_incidentes.disabled = true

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
		if gestor_progreso.has_method("reiniciar_estado_heredado"):
			gestor_progreso.reiniciar_estado_heredado()

	get_tree().set_meta("modo_auditor", modo_auditor)
	get_tree().set_meta("modo_incidente", false)
	get_tree().set_meta("incidente_id", "")
	get_tree().set_meta("cargar_partida", false)
	get_tree().set_meta("dia_campana", 1)
	get_tree().change_scene_to_file(ESCENA_INTRO_DIA)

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
	get_tree().change_scene_to_file(ESCENA_TERMINAL)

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


func _on_boton_creditos_pressed() -> void:
	if transicion_en_curso:
		return
	_reproducir_audio_ui()
	get_tree().set_meta("creditos_tipo_final", "general")
	get_tree().change_scene_to_file(ESCENA_CREDITOS)


func _on_boton_ciberarena_pressed() -> void:
	if not CIBERARENA_ENABLED or transicion_en_curso:
		return
	transicion_en_curso = true
	_bloquear_botones()
	_reproducir_audio_ui()
	get_tree().change_scene_to_file(ESCENA_CIBERARENA)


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

	if is_instance_valid(capa_transicion):
		var tween: Tween = create_tween()
		tween.tween_property(capa_transicion, "modulate:a", 1.0, 0.4).set_trans(Tween.TRANS_SINE)
		await tween.finished

	if OS.has_feature("web"):
		var api: Node = get_node_or_null("/root/ApiClient")
		if api != null and api.has_method("is_authenticated") and bool(api.is_authenticated()):
			if api.has_method("logout"):
				api.logout()
		if get_tree() != null:
			get_tree().set_meta("skip_auto_login_once", true)
			get_tree().change_scene_to_file(ESCENA_PANTALLA_ACCESO)
		return

	get_tree().quit()


func _construir_ui_cuenta_sync() -> void:
	# Barra compacta superior derecha
	barra_cuenta = PanelContainer.new()
	barra_cuenta.name = "BarraCuentaSync"
	barra_cuenta.anchor_left = 1.0
	barra_cuenta.anchor_right = 1.0
	barra_cuenta.anchor_top = 0.0
	barra_cuenta.anchor_bottom = 0.0
	barra_cuenta.offset_left = -460.0
	barra_cuenta.offset_right = -24.0
	barra_cuenta.offset_top = 18.0
	barra_cuenta.offset_bottom = 50.0
	barra_cuenta.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	barra_cuenta.add_theme_stylebox_override("panel", _crear_stylebox_menu(Color(0.106, 0.129, 0.165, 0.92), Color(0.239, 0.682, 0.914, 0.35), 1, 6, 12, 5))
	add_child(barra_cuenta)

	var fila: HBoxContainer = HBoxContainer.new()
	fila.add_theme_constant_override("separation", 8)
	fila.alignment = BoxContainer.ALIGNMENT_END
	barra_cuenta.add_child(fila)

	label_cuenta = Label.new()
	label_cuenta.text = "MODO LOCAL"
	label_cuenta.size_flags_horizontal = Control.SIZE_SHRINK_END
	label_cuenta.add_theme_color_override("font_color", Color("e6edf3"))
	label_cuenta.add_theme_font_size_override("font_size", 12)
	fila.add_child(label_cuenta)

	label_sync_chip = Label.new()
	label_sync_chip.text = "[OFFLINE]"
	label_sync_chip.add_theme_color_override("font_color", Color("8b949e"))
	label_sync_chip.add_theme_font_size_override("font_size", 11)
	fila.add_child(label_sync_chip)

	boton_panel_admin = Button.new()
	boton_panel_admin.name = "BotonPanelAdmin"
	boton_panel_admin.text = "[ PANEL ADMIN ]"
	boton_panel_admin.visible = false
	boton_panel_admin.pressed.connect(_on_boton_panel_admin_pressed)
	_estilizar_boton_menu(boton_panel_admin, "admin")
	fila.add_child(boton_panel_admin)

	boton_cuenta = Button.new()
	boton_cuenta.text = "INICIAR SESIÓN"
	boton_cuenta.pressed.connect(_abrir_modal_auth)
	_estilizar_boton_menu(boton_cuenta, "compact")
	fila.add_child(boton_cuenta)

	# Aviso compacto no intrusivo si must_change_password == true
	aviso_cambiar_password = PanelContainer.new()
	aviso_cambiar_password.name = "AvisoCambiarPassword"
	aviso_cambiar_password.visible = false
	aviso_cambiar_password.anchor_left = 1.0
	aviso_cambiar_password.anchor_right = 1.0
	aviso_cambiar_password.anchor_top = 0.0
	aviso_cambiar_password.anchor_bottom = 0.0
	aviso_cambiar_password.offset_left = -330.0
	aviso_cambiar_password.offset_right = -18.0
	aviso_cambiar_password.offset_top = 60.0
	aviso_cambiar_password.offset_bottom = 96.0
	aviso_cambiar_password.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	aviso_cambiar_password.add_theme_stylebox_override("panel", _crear_stylebox_menu(Color(0.14, 0.11, 0.04, 0.94), Color(0.94, 0.72, 0.29, 0.85), 1, 6, 10, 4))
	add_child(aviso_cambiar_password)

	var fila_aviso_pwd: HBoxContainer = HBoxContainer.new()
	fila_aviso_pwd.add_theme_constant_override("separation", 8)
	fila_aviso_pwd.alignment = BoxContainer.ALIGNMENT_END
	aviso_cambiar_password.add_child(fila_aviso_pwd)

	var lbl_aviso_pwd: Label = Label.new()
	lbl_aviso_pwd.text = "⚠ Cambia tu contraseña temporal"
	lbl_aviso_pwd.add_theme_color_override("font_color", Color(0.94, 0.72, 0.29, 1.0))
	lbl_aviso_pwd.add_theme_font_size_override("font_size", 12)
	fila_aviso_pwd.add_child(lbl_aviso_pwd)

	var btn_cambiar_pwd: Button = Button.new()
	btn_cambiar_pwd.text = "CAMBIAR"
	btn_cambiar_pwd.pressed.connect(_on_boton_panel_admin_pressed)
	_estilizar_boton_menu(btn_cambiar_pwd, "compact")
	fila_aviso_pwd.add_child(btn_cambiar_pwd)

	# Modal Auth (Login / Registro / Continuar sin cuenta / Cerrar sesión)
	modal_auth = ColorRect.new()
	modal_auth.name = "ModalAuth"
	modal_auth.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal_auth.color = Color(0.051, 0.067, 0.090, 0.84)
	modal_auth.visible = false
	add_child(modal_auth)

	var centro_auth: CenterContainer = CenterContainer.new()
	centro_auth.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal_auth.add_child(centro_auth)

	var panel_auth: PanelContainer = PanelContainer.new()
	panel_auth.custom_minimum_size = Vector2(440, 0)
	panel_auth.add_theme_stylebox_override("panel", _crear_stylebox_menu(Color("1b212a"), Color(0.239, 0.682, 0.914, 0.45), 1, 8, 22, 18))
	centro_auth.add_child(panel_auth)

	var vbox_auth: VBoxContainer = VBoxContainer.new()
	vbox_auth.add_theme_constant_override("separation", 10)
	panel_auth.add_child(vbox_auth)

	var titulo_auth: Label = Label.new()
	titulo_auth.text = "CUENTA QUIMERA // SINCRONIZACIÓN"
	titulo_auth.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo_auth.add_theme_color_override("font_color", Color("3daee9"))
	vbox_auth.add_child(titulo_auth)

	var sub_auth: Label = Label.new()
	sub_auth.text = "Opcional: puedes jugar 100% local sin cuenta."
	sub_auth.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_auth.add_theme_color_override("font_color", Color("8b949e"))
	sub_auth.add_theme_font_size_override("font_size", 12)
	vbox_auth.add_child(sub_auth)

	auth_input_usuario = LineEdit.new()
	auth_input_usuario.placeholder_text = "Usuario (3-24: A-Z, 0-9, _, ., -)"
	auth_input_usuario.max_length = 24
	vbox_auth.add_child(auth_input_usuario)

	auth_input_password = LineEdit.new()
	auth_input_password.placeholder_text = "Contraseña (10-128 caracteres)"
	auth_input_password.secret = true
	auth_input_password.max_length = 128
	vbox_auth.add_child(auth_input_password)

	auth_label_estado = Label.new()
	auth_label_estado.text = ""
	auth_label_estado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	auth_label_estado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	auth_label_estado.add_theme_color_override("font_color", Color(1.0, 0.78, 0.30, 1.0))
	auth_label_estado.add_theme_font_size_override("font_size", 12)
	vbox_auth.add_child(auth_label_estado)

	var fila_auth_btns: HBoxContainer = HBoxContainer.new()
	fila_auth_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_auth_btns.add_theme_constant_override("separation", 10)
	vbox_auth.add_child(fila_auth_btns)

	auth_boton_login = Button.new()
	auth_boton_login.text = "INICIAR SESIÓN"
	auth_boton_login.pressed.connect(_on_auth_login_pressed)
	_estilizar_boton_menu(auth_boton_login)
	fila_auth_btns.add_child(auth_boton_login)

	auth_boton_registro = Button.new()
	auth_boton_registro.text = "REGISTRARSE"
	auth_boton_registro.pressed.connect(_on_auth_register_pressed)
	_estilizar_boton_menu(auth_boton_registro)
	fila_auth_btns.add_child(auth_boton_registro)

	auth_boton_logout = Button.new()
	auth_boton_logout.text = "CERRAR SESIÓN"
	auth_boton_logout.visible = false
	auth_boton_logout.pressed.connect(_on_auth_logout_pressed)
	_estilizar_boton_menu(auth_boton_logout)
	vbox_auth.add_child(auth_boton_logout)

	auth_boton_offline = Button.new()
	auth_boton_offline.text = "CONTINUAR SIN CUENTA (OFFLINE)"
	auth_boton_offline.pressed.connect(_cerrar_modal_auth)
	_estilizar_boton_menu(auth_boton_offline)
	vbox_auth.add_child(auth_boton_offline)

	# Modal Conflicto 409
	modal_conflicto = ColorRect.new()
	modal_conflicto.name = "ModalConflictoSync"
	modal_conflicto.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal_conflicto.color = Color(0.051, 0.067, 0.090, 0.84)
	modal_conflicto.visible = false
	add_child(modal_conflicto)

	var centro_conf: CenterContainer = CenterContainer.new()
	centro_conf.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal_conflicto.add_child(centro_conf)

	var panel_conf: PanelContainer = PanelContainer.new()
	panel_conf.custom_minimum_size = Vector2(460, 0)
	panel_conf.add_theme_stylebox_override("panel", _crear_stylebox_menu(Color("1b212a"), Color(0.239, 0.682, 0.914, 0.55), 1, 8, 24, 20))
	centro_conf.add_child(panel_conf)

	var vbox_conf: VBoxContainer = VBoxContainer.new()
	vbox_conf.add_theme_constant_override("separation", 12)
	panel_conf.add_child(vbox_conf)

	var titulo_conf: Label = Label.new()
	titulo_conf.text = "CONFLICTO DE SINCRONIZACIÓN (409)"
	titulo_conf.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo_conf.add_theme_color_override("font_color", Color("3daee9"))
	vbox_conf.add_child(titulo_conf)

	conflicto_label_detalle = Label.new()
	conflicto_label_detalle.text = "Se detectó progreso distinto en la nube. Tu copia local está respaldada."
	conflicto_label_detalle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	conflicto_label_detalle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	conflicto_label_detalle.add_theme_color_override("font_color", Color("e6edf3"))
	vbox_conf.add_child(conflicto_label_detalle)

	var fila_conf_btns: HBoxContainer = HBoxContainer.new()
	fila_conf_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_conf_btns.add_theme_constant_override("separation", 12)
	vbox_conf.add_child(fila_conf_btns)

	var btn_local: Button = Button.new()
	btn_local.text = "MANTENER LOCAL Y SUBIR"
	btn_local.pressed.connect(_on_conflicto_mantener_local_pressed)
	_estilizar_boton_menu(btn_local, "primary")
	fila_conf_btns.add_child(btn_local)

	var btn_nube: Button = Button.new()
	btn_nube.text = "USAR NUBE"
	btn_nube.pressed.connect(_on_conflicto_usar_nube_pressed)
	_estilizar_boton_menu(btn_nube, "normal")
	fila_conf_btns.add_child(btn_nube)


func _conectar_senales_cuenta_sync() -> void:
	var api: Node = get_node_or_null("/root/ApiClient")
	if api != null:
		if api.has_signal("auth_state_changed"):
			api.auth_state_changed.connect(_on_menu_auth_state_changed)
		if api.has_signal("sync_state_changed"):
			api.sync_state_changed.connect(_on_menu_sync_state_changed)
		if api.has_signal("request_failed"):
			api.request_failed.connect(_on_menu_request_failed)
		if api.has_signal("session_loaded"):
			api.session_loaded.connect(_on_menu_session_loaded)

	var gestor_progreso: Node = get_node_or_null("/root/GestorProgreso")
	if gestor_progreso != null and gestor_progreso.has_signal("conflicto_sync_detectado"):
		gestor_progreso.conflicto_sync_detectado.connect(_on_conflicto_sync_detectado)


func _actualizar_ui_cuenta_sync() -> void:
	if not is_instance_valid(label_cuenta) or not is_instance_valid(label_sync_chip):
		return

	var api: Node = get_node_or_null("/root/ApiClient")
	var autenticado: bool = api != null and api.has_method("is_authenticated") and bool(api.is_authenticated())
	var usuario: Dictionary = api.get_current_user() if (api != null and api.has_method("get_current_user")) else {}
	var username: String = str(usuario.get("username", ""))

	var es_superadmin: bool = api != null and api.has_method("is_superadmin") and bool(api.is_superadmin())

	if autenticado and not username.is_empty():
		var username_visible: String = username
		if username_visible.length() > 16:
			username_visible = username_visible.left(15) + "…"
		if es_superadmin:
			label_cuenta.text = "CUENTA: %s [ADMIN]" % username_visible
		else:
			label_cuenta.text = "CUENTA: %s" % username_visible
		label_cuenta.tooltip_text = username + (" (superadmin)" if es_superadmin else "")
		if is_instance_valid(auth_boton_logout):
			auth_boton_logout.visible = true
		if is_instance_valid(boton_cuenta):
			boton_cuenta.text = "[ CERRAR SESIÓN ]"
	else:
		label_cuenta.text = "MODO LOCAL"
		label_cuenta.tooltip_text = ""
		if is_instance_valid(auth_boton_logout):
			auth_boton_logout.visible = false
		if is_instance_valid(boton_cuenta):
			boton_cuenta.text = "[ INICIAR SESIÓN ]"

	if is_instance_valid(boton_panel_admin):
		boton_panel_admin.visible = es_superadmin
	if is_instance_valid(aviso_cambiar_password):
		aviso_cambiar_password.visible = autenticado and bool(usuario.get("must_change_password", false))

	var sync_state: int = int(api.get_sync_state()) if (api != null and api.has_method("get_sync_state")) else 0
	var auth_state: int = int(api.get_auth_state()) if (api != null and api.has_method("get_auth_state")) else 0
	var gestor_progreso: Node = get_node_or_null("/root/GestorProgreso")
	var tiene_pendientes: bool = gestor_progreso != null and gestor_progreso.has_method("tiene_cambios_pendientes_sync") and bool(gestor_progreso.tiene_cambios_pendientes_sync())

	# SyncState: 0=IDLE, 1=SYNCING, 2=SYNCED, 3=PENDING, 4=CONFLICT, 5=ERROR
	# AuthState: 0=UNKNOWN, 1=UNAUTHENTICATED, 2=AUTHENTICATED, 3=OFFLINE
	if sync_state == 4:
		label_sync_chip.text = "[CONFLICTO]"
		label_sync_chip.add_theme_color_override("font_color", Color(1.0, 0.72, 0.25, 1.0))
	elif sync_state == 2 and not tiene_pendientes and autenticado:
		label_sync_chip.text = "[SINCRONIZADO]"
		label_sync_chip.add_theme_color_override("font_color", Color("3daee9"))
	elif sync_state == 1:
		label_sync_chip.text = "[SINCRONIZANDO]"
		label_sync_chip.add_theme_color_override("font_color", Color("5fc2f4"))
	elif sync_state == 3 or (autenticado and tiene_pendientes):
		label_sync_chip.text = "[PENDIENTE]"
		label_sync_chip.add_theme_color_override("font_color", Color("f0b849"))
	elif auth_state == 3 or not autenticado:
		label_sync_chip.text = "[OFFLINE]"
		label_sync_chip.add_theme_color_override("font_color", Color("8b949e"))
	else:
		label_sync_chip.text = "[ERROR]"
		label_sync_chip.add_theme_color_override("font_color", Color("f85149"))


func _on_boton_panel_admin_pressed() -> void:
	if transicion_en_curso:
		return
	_reproducir_audio_ui()
	get_tree().change_scene_to_file(ESCENA_PANEL_ADMIN)


func _abrir_modal_auth() -> void:
	if transicion_en_curso:
		return
	transicion_en_curso = true
	_bloquear_botones()
	_reproducir_audio_ui()
	var api: Node = get_node_or_null("/root/ApiClient")
	if api != null and api.has_method("is_authenticated") and bool(api.is_authenticated()):
		if api.has_method("logout"):
			api.logout()
	if get_tree() != null:
		get_tree().set_meta("skip_auto_login_once", true)
		var err: Error = get_tree().change_scene_to_file(ESCENA_PANTALLA_ACCESO)
		if err != OK:
			transicion_en_curso = false
			push_error("No se pudo abrir %s (err=%d)" % [ESCENA_PANTALLA_ACCESO, err])


func _cerrar_modal_auth() -> void:
	if not is_instance_valid(modal_auth):
		return
	_reproducir_audio_ui()
	modal_auth.visible = false
	if is_instance_valid(boton_nueva_partida):
		boton_nueva_partida.grab_focus()


func _validar_credenciales_ui(usuario: String, password: String) -> String:
	var regex: RegEx = RegEx.new()
	if regex.compile("^[A-Za-z0-9_.-]{3,24}$") != OK or regex.search(usuario) == null:
		return "Usuario inválido: 3 a 24 caracteres (A-Z, a-z, 0-9, _, ., -)."
	if password.length() < 10 or password.length() > 128:
		return "Contraseña inválida: debe tener entre 10 y 128 caracteres."
	return ""


func _on_auth_login_pressed() -> void:
	var usuario: String = auth_input_usuario.text.strip_edges()
	var password: String = auth_input_password.text
	var err_msg: String = _validar_credenciales_ui(usuario, password)
	if not err_msg.is_empty():
		auth_label_estado.text = err_msg
		return
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null:
		auth_label_estado.text = "Cliente de API no disponible."
		return
	auth_label_estado.text = "Iniciando sesión..."
	api.login(usuario, password)


func _on_auth_register_pressed() -> void:
	var usuario: String = auth_input_usuario.text.strip_edges()
	var password: String = auth_input_password.text
	var err_msg: String = _validar_credenciales_ui(usuario, password)
	if not err_msg.is_empty():
		auth_label_estado.text = err_msg
		return
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null:
		auth_label_estado.text = "Cliente de API no disponible."
		return
	auth_label_estado.text = "Creando cuenta..."
	api.register(usuario, password)


func _on_auth_logout_pressed() -> void:
	if transicion_en_curso:
		return
	transicion_en_curso = true
	var api: Node = get_node_or_null("/root/ApiClient")
	if api != null and api.has_method("logout"):
		api.logout()
	if is_instance_valid(auth_input_password):
		auth_input_password.text = ""
	if get_tree() != null:
		get_tree().set_meta("skip_auto_login_once", true)
		var err: Error = get_tree().change_scene_to_file(ESCENA_PANTALLA_ACCESO)
		if err != OK:
			transicion_en_curso = false
			push_error("No se pudo abrir %s (err=%d)" % [ESCENA_PANTALLA_ACCESO, err])


func _on_menu_auth_state_changed(_new_state: int, _user: Dictionary) -> void:
	_actualizar_ui_cuenta_sync()


func _on_menu_sync_state_changed(_new_state: int, _detalle: String) -> void:
	_actualizar_ui_cuenta_sync()


func _on_menu_session_loaded(_snapshot: Dictionary) -> void:
	if is_instance_valid(auth_input_password):
		auth_input_password.text = ""
	if is_instance_valid(auth_label_estado):
		auth_label_estado.text = "Sesión iniciada correctamente."
	_actualizar_ui_cuenta_sync()
	if is_instance_valid(modal_auth) and modal_auth.visible:
		modal_auth.visible = false


func _on_menu_request_failed(endpoint: String, _status_code: int, message: String, _is_network_error: bool) -> void:
	if endpoint.begins_with("/api/auth/") and is_instance_valid(auth_label_estado):
		auth_label_estado.text = message
	_actualizar_ui_cuenta_sync()


func _on_conflicto_sync_detectado(server_snapshot: Dictionary, local_snapshot: Dictionary) -> void:
	conflicto_snapshot_servidor = server_snapshot.duplicate(true)
	if not is_instance_valid(modal_conflicto):
		return
	var srv_day: int = 1
	var loc_day: int = 1
	if server_snapshot.get("story") is Dictionary:
		srv_day = int((server_snapshot["story"] as Dictionary).get("current_day", 1))
	if local_snapshot.get("story") is Dictionary:
		loc_day = int((local_snapshot["story"] as Dictionary).get("current_day", 1))
	if is_instance_valid(conflicto_label_detalle):
		conflicto_label_detalle.text = "Local: Día %d  |  Nube: Día %d\nSe guardó un respaldo local antes de sincronizar." % [loc_day, srv_day]
	modal_conflicto.visible = true
	_actualizar_ui_cuenta_sync()


func _on_conflicto_mantener_local_pressed() -> void:
	if is_instance_valid(modal_conflicto):
		modal_conflicto.visible = false
	var gestor_progreso: Node = get_node_or_null("/root/GestorProgreso")
	if gestor_progreso != null and gestor_progreso.has_method("resolver_conflicto_mantener_local"):
		gestor_progreso.resolver_conflicto_mantener_local()
	_actualizar_ui_cuenta_sync()


func _on_conflicto_usar_nube_pressed() -> void:
	if is_instance_valid(modal_conflicto):
		modal_conflicto.visible = false
	var gestor_progreso: Node = get_node_or_null("/root/GestorProgreso")
	if gestor_progreso != null and gestor_progreso.has_method("resolver_conflicto_usar_nube"):
		gestor_progreso.resolver_conflicto_usar_nube(conflicto_snapshot_servidor)
	conflicto_snapshot_servidor = {}
	_actualizar_ui_cuenta_sync()
