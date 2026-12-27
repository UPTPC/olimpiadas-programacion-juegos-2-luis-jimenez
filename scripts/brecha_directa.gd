extends Control

@onready var panel_ficha: PanelContainer = %PanelFicha
@onready var panel_reglas: PanelContainer = %PanelReglas
@onready var boton_volver: Button = %BotonVolver

const ESCENA_CIBERARENA: String = "res://scenes/ciberarena.tscn"

var _saliendo: bool = false


func _ready() -> void:
	if is_instance_valid(boton_volver):
		boton_volver.pressed.connect(_on_boton_volver_pressed)
	_aplicar_estilo_visual()
	if is_instance_valid(boton_volver):
		boton_volver.grab_focus()


func _crear_stylebox(bg: Color, border: Color, borde_px: int = 1, radio: int = 6, pad_x: int = 16, pad_y: int = 10) -> StyleBoxFlat:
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


func _aplicar_estilo_visual() -> void:
	if is_instance_valid(panel_ficha):
		panel_ficha.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.085, 0.032, 0.034, 0.96), Color(0.95, 0.38, 0.24, 0.92), 2, 8, 22, 16))
	if is_instance_valid(panel_reglas):
		panel_reglas.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.058, 0.024, 0.028, 0.95), Color(0.88, 0.56, 0.18, 0.85), 1, 8, 22, 16))

	if is_instance_valid(boton_volver):
		boton_volver.add_theme_stylebox_override("normal", _crear_stylebox(Color(0.075, 0.028, 0.030, 0.96), Color(0.92, 0.42, 0.24, 0.85), 1, 6, 16, 8))
		boton_volver.add_theme_stylebox_override("hover", _crear_stylebox(Color(0.145, 0.048, 0.042, 0.98), Color(1.0, 0.58, 0.28, 0.95), 1, 6, 16, 8))
		boton_volver.add_theme_stylebox_override("pressed", _crear_stylebox(Color(0.20, 0.06, 0.05, 1.0), Color(1.0, 0.72, 0.34, 1.0), 2, 6, 16, 8))
		boton_volver.add_theme_stylebox_override("focus", _crear_stylebox(Color(0.12, 0.04, 0.038, 0.98), Color(1.0, 0.62, 0.30, 0.95), 2, 6, 16, 8))
		boton_volver.add_theme_color_override("font_color", Color(1.0, 0.86, 0.78, 1.0))
		boton_volver.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.92, 1.0))
		boton_volver.add_theme_color_override("font_focus_color", Color(1.0, 0.96, 0.92, 1.0))

	var filtro_crt: ColorRect = get_node_or_null("CapaCRT/FiltroCRT") as ColorRect
	if is_instance_valid(filtro_crt) and filtro_crt.material is ShaderMaterial:
		var mat_crt: ShaderMaterial = filtro_crt.material as ShaderMaterial
		mat_crt.set_shader_parameter("vignette_intensity", 0.14)
		mat_crt.set_shader_parameter("vignette_smoothness", 0.28)


func _unhandled_input(event: InputEvent) -> void:
	if _saliendo:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_on_boton_volver_pressed()


func _on_boton_volver_pressed() -> void:
	if _saliendo:
		return
	_saliendo = true
	if is_instance_valid(boton_volver):
		boton_volver.disabled = true
	get_tree().change_scene_to_file(ESCENA_CIBERARENA)
