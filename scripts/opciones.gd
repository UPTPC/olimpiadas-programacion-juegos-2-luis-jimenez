extends CanvasLayer

const RUTA_CONFIG: String = "user://configuracion.cfg"

@onready var slider_sfx: HSlider = %SliderSFX
@onready var slider_music: HSlider = %SliderMusic
@onready var boton_volver: Button = %BotonVolver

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

	if is_instance_valid(boton_volver):
		var sb_norm: StyleBoxFlat = StyleBoxFlat.new()
		sb_norm.bg_color = Color(0.08627451, 0.105882354, 0.13333334, 1.0)
		sb_norm.border_color = Color(0.54509807, 0.5803922, 0.61960787, 0.5)
		sb_norm.set_border_width_all(1)
		sb_norm.set_corner_radius_all(6)
		sb_norm.content_margin_left = 18
		sb_norm.content_margin_right = 18
		sb_norm.content_margin_top = 10
		sb_norm.content_margin_bottom = 10
		var sb_focus: StyleBoxFlat = sb_norm.duplicate() as StyleBoxFlat
		sb_focus.bg_color = Color(0.11764706, 0.16078432, 0.21960784, 1.0)
		sb_focus.border_color = Color(0.23921569, 0.68235296, 0.9137255, 1.0)
		boton_volver.add_theme_stylebox_override("normal", sb_norm)
		boton_volver.add_theme_stylebox_override("hover", sb_focus)
		boton_volver.add_theme_stylebox_override("pressed", sb_focus)
		boton_volver.add_theme_stylebox_override("focus", sb_focus)
		boton_volver.add_theme_color_override("font_color", Color(0.9019608, 0.92941177, 0.9529412, 1.0))
		boton_volver.add_theme_color_override("font_hover_color", Color(0.9019608, 0.92941177, 0.9529412, 1.0))
		boton_volver.add_theme_color_override("font_focus_color", Color(0.9019608, 0.92941177, 0.9529412, 1.0))

	slider_sfx.grab_focus()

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
	queue_free()
