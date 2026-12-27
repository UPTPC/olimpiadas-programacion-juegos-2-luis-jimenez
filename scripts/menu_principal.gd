extends Control

# Referencias a nodos mediante Nombres Únicos (%)
@onready var logo_ascii: RichTextLabel = %LogoASCII
@onready var boton_nueva_partida: Button = %BotonNuevaPartida
@onready var boton_continuar: Button = %BotonContinuar
@onready var boton_opciones: Button = %BotonOpciones
@onready var boton_trofeos: Button = %BotonTrofeos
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
const ESCENA_CIBERARENA: String = "res://scenes/ciberarena.tscn"
const ESCENA_SELECTOR_INCIDENTES: String = "res://scenes/selector_incidentes.tscn"
const DatosIncidentesScript = preload("res://scripts/datos_incidentes.gd")
const RUTA_CONFIG: String = "user://configuracion.cfg"

var boton_incidentes: Button = null
var etiqueta_aviso_incidentes: Label = null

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
	boton_ciberarena.pressed.connect(_on_boton_ciberarena_pressed)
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

	# 4. Habilitar botón Continuar si existe partida guardada
	if FileAccess.file_exists("user://quimera.save"):
		boton_continuar.disabled = false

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


func _estilizar_boton_menu(boton: Button) -> void:
	if not is_instance_valid(boton):
		return
	boton.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	boton.add_theme_stylebox_override("normal", _crear_stylebox_menu(Color(0.025, 0.050, 0.040, 0.95), Color(0.16, 0.62, 0.42, 0.78), 1, 6, 16, 5))
	boton.add_theme_stylebox_override("hover", _crear_stylebox_menu(Color(0.050, 0.120, 0.088, 0.98), Color(0.24, 0.90, 0.56, 0.92), 1, 6, 16, 5))
	boton.add_theme_stylebox_override("pressed", _crear_stylebox_menu(Color(0.075, 0.190, 0.135, 1.0), Color(0.35, 1.0, 0.65, 1.0), 2, 6, 16, 5))
	boton.add_theme_stylebox_override("focus", _crear_stylebox_menu(Color(0.045, 0.105, 0.078, 0.98), Color(0.32, 0.96, 0.60, 0.95), 2, 6, 16, 5))
	boton.add_theme_stylebox_override("disabled", _crear_stylebox_menu(Color(0.022, 0.032, 0.028, 0.65), Color(0.16, 0.30, 0.24, 0.40), 1, 6, 16, 5))
	boton.add_theme_color_override("font_color", Color(0.84, 0.97, 0.89, 1.0))
	boton.add_theme_color_override("font_hover_color", Color(0.95, 1.0, 0.97, 1.0))
	boton.add_theme_color_override("font_focus_color", Color(0.95, 1.0, 0.97, 1.0))
	boton.add_theme_color_override("font_disabled_color", Color(0.45, 0.56, 0.50, 0.75))


func _aplicar_estilo_visual_menu() -> void:
	for btn: Button in [boton_nueva_partida, boton_continuar, boton_incidentes, boton_ciberarena, boton_opciones, boton_trofeos, boton_salir, boton_modo_operador, boton_modo_auditor, boton_volver_modo]:
		_estilizar_boton_menu(btn)
	var marco_modo: PanelContainer = get_node_or_null("PanelModo/CentradorModo/MarcoModo") as PanelContainer
	if is_instance_valid(marco_modo):
		marco_modo.add_theme_stylebox_override("panel", _crear_stylebox_menu(Color(0.020, 0.038, 0.032, 0.97), Color(0.18, 0.78, 0.45, 0.92), 2, 8, 22, 18))
	var filtro_crt: ColorRect = get_node_or_null("CapaCRT/FiltroCRT") as ColorRect
	if is_instance_valid(filtro_crt) and filtro_crt.material is ShaderMaterial:
		var mat_crt: ShaderMaterial = filtro_crt.material as ShaderMaterial
		mat_crt.set_shader_parameter("vignette_intensity", 0.12)
		mat_crt.set_shader_parameter("vignette_smoothness", 0.28)

func _unhandled_input(event: InputEvent) -> void:
	if transicion_en_curso:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		var evento_tecla: InputEventKey = event as InputEventKey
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
				if not boton_salir.disabled:
					get_viewport().set_input_as_handled()
					_on_boton_salir_pressed()

func _bloquear_botones() -> void:
	boton_nueva_partida.disabled = true
	boton_continuar.disabled = true
	boton_opciones.disabled = true
	boton_trofeos.disabled = true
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


func _on_boton_ciberarena_pressed() -> void:
	if transicion_en_curso:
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

	get_tree().quit()
