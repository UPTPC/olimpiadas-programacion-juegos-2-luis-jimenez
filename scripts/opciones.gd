extends CanvasLayer

const RUTA_CONFIG: String = "user://configuracion.cfg"
const ESCENA_MENU: String = "res://scenes/menu_principal.tscn"
const META_ENTRADA_CONFIRMADA: String = "sesion_entrada_confirmada"

@onready var slider_sfx: HSlider = %SliderSFX
@onready var slider_music: HSlider = %SliderMusic
@onready var etiqueta_estado_sesion: Label = %EtiquetaEstadoSesionOpciones
@onready var boton_cerrar_sesion: Button = %BotonCerrarSesion
@onready var boton_volver: Button = %BotonVolver

var _cerrando_sesion: bool = false

func _ready() -> void:
	var config: ConfigFile = ConfigFile.new()
	var sfx_val: float = 1.0
	var music_val: float = 1.0

	if config.load(RUTA_CONFIG) == OK:
		sfx_val = float(config.get_value("audio", "sfx", 1.0))
		music_val = float(config.get_value("audio", "music", 1.0))

	slider_sfx.value = sfx_val
	slider_music.value = music_val

	_aplicar_volumen_bus("SFX", sfx_val)
	_aplicar_volumen_bus("Music", music_val)

	slider_sfx.value_changed.connect(_on_slider_sfx_value_changed)
	slider_music.value_changed.connect(_on_slider_music_value_changed)
	boton_volver.pressed.connect(_on_boton_volver_pressed)
	if is_instance_valid(boton_cerrar_sesion):
		boton_cerrar_sesion.pressed.connect(_on_boton_cerrar_sesion_pressed)

	_estilizar_boton(boton_volver, Color(0.16, 0.62, 0.42, 0.78), Color(0.30, 0.95, 0.58, 0.95), Color(0.84, 0.97, 0.89, 1.0))
	_estilizar_boton(boton_cerrar_sesion, Color(0.72, 0.30, 0.30, 0.85), Color(0.96, 0.42, 0.42, 0.95), Color(1.0, 0.78, 0.76, 1.0))

	_conectar_api_cliente()
	_actualizar_estado_sesion_ui()

	slider_sfx.grab_focus()


func _exit_tree() -> void:
	_desconectar_api_cliente()


func _estilizar_boton(boton: Button, borde_norm: Color, borde_focus: Color, color_texto: Color) -> void:
	if not is_instance_valid(boton):
		return
	var sb_norm: StyleBoxFlat = StyleBoxFlat.new()
	sb_norm.bg_color = Color(0.025, 0.050, 0.040, 0.95)
	sb_norm.border_color = borde_norm
	sb_norm.set_border_width_all(1)
	sb_norm.set_corner_radius_all(6)
	sb_norm.content_margin_left = 14
	sb_norm.content_margin_right = 14
	sb_norm.content_margin_top = 8
	sb_norm.content_margin_bottom = 8
	var sb_focus: StyleBoxFlat = sb_norm.duplicate() as StyleBoxFlat
	sb_focus.bg_color = Color(0.045, 0.110, 0.082, 0.98)
	sb_focus.border_color = borde_focus
	sb_focus.set_border_width_all(2)
	boton.add_theme_stylebox_override("normal", sb_norm)
	boton.add_theme_stylebox_override("hover", sb_focus)
	boton.add_theme_stylebox_override("focus", sb_focus)
	boton.add_theme_color_override("font_color", color_texto)


func _conectar_api_cliente() -> void:
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null:
		return
	if api.has_signal("sesion_cerrada") and not api.is_connected("sesion_cerrada", _on_sesion_finalizada):
		api.connect("sesion_cerrada", _on_sesion_finalizada)
	if api.has_signal("autenticacion_requerida") and not api.is_connected("autenticacion_requerida", _on_auth_requerida):
		api.connect("autenticacion_requerida", _on_auth_requerida)
	if api.has_signal("error_api") and not api.is_connected("error_api", _on_api_error):
		api.connect("error_api", _on_api_error)


func _desconectar_api_cliente() -> void:
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null:
		return
	if api.has_signal("sesion_cerrada") and api.is_connected("sesion_cerrada", _on_sesion_finalizada):
		api.disconnect("sesion_cerrada", _on_sesion_finalizada)
	if api.has_signal("autenticacion_requerida") and api.is_connected("autenticacion_requerida", _on_auth_requerida):
		api.disconnect("autenticacion_requerida", _on_auth_requerida)
	if api.has_signal("error_api") and api.is_connected("error_api", _on_api_error):
		api.disconnect("error_api", _on_api_error)


func _actualizar_estado_sesion_ui() -> void:
	var api: Node = get_node_or_null("/root/ApiClient")
	var autenticado: bool = api != null and bool(api.call("esta_autenticado"))
	if is_instance_valid(boton_cerrar_sesion):
		boton_cerrar_sesion.visible = autenticado
		boton_cerrar_sesion.disabled = not autenticado or _cerrando_sesion
	if is_instance_valid(etiqueta_estado_sesion):
		if autenticado:
			var user_dict: Dictionary = api.call("obtener_usuario") as Dictionary
			var nombre: String = str(user_dict.get("username", "operador"))
			etiqueta_estado_sesion.text = "Sesión activa: %s" % nombre
			etiqueta_estado_sesion.visible = true
		else:
			etiqueta_estado_sesion.text = ""
			etiqueta_estado_sesion.visible = false


func _on_boton_cerrar_sesion_pressed() -> void:
	if _cerrando_sesion:
		return
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null:
		_regresar_a_login()
		return
	_cerrando_sesion = true
	if is_instance_valid(boton_cerrar_sesion):
		boton_cerrar_sesion.disabled = true
		boton_cerrar_sesion.text = "[ CERRANDO SESIÓN... ]"
	if is_instance_valid(boton_volver):
		boton_volver.disabled = true
	if is_instance_valid(etiqueta_estado_sesion):
		etiqueta_estado_sesion.text = "Cerrando sesión..."
		etiqueta_estado_sesion.visible = true
	api.call("logout")


func _on_sesion_finalizada() -> void:
	if not _cerrando_sesion:
		return
	_cerrando_sesion = false
	_regresar_a_login()


func _on_auth_requerida(_motivo: String) -> void:
	if not _cerrando_sesion:
		return
	_cerrando_sesion = false
	_regresar_a_login()


func _on_api_error(operacion: String, _codigo: int, _mensaje: String) -> void:
	if operacion == "logout" and _cerrando_sesion:
		_cerrando_sesion = false
		var api: Node = get_node_or_null("/root/ApiClient")
		if api != null and api.has_method("_limpiar_estado_sesion"):
			api.call("_limpiar_estado_sesion")
		_regresar_a_login()


func _regresar_a_login() -> void:
	get_tree().set_meta(META_ENTRADA_CONFIRMADA, false)
	var escena_actual: Node = get_tree().current_scene
	if escena_actual != null and escena_actual.name == "MenuPrincipal":
		queue_free()
		return
	get_tree().change_scene_to_file(ESCENA_MENU)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_on_boton_volver_pressed()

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

func _guardar_configuracion() -> void:
	var config: ConfigFile = ConfigFile.new()
	config.set_value("audio", "sfx", slider_sfx.value)
	config.set_value("audio", "music", slider_music.value)
	config.save(RUTA_CONFIG)

func _on_slider_sfx_value_changed(valor: float) -> void:
	_aplicar_volumen_bus("SFX", valor)
	_guardar_configuracion()

func _on_slider_music_value_changed(valor: float) -> void:
	_aplicar_volumen_bus("Music", valor)
	_guardar_configuracion()

func _on_boton_volver_pressed() -> void:
	if _cerrando_sesion:
		return
	queue_free()
