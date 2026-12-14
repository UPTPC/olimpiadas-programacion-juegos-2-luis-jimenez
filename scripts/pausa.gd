extends CanvasLayer

# Menú de pausa modular. Se instancia desde main_terminal.gd al pulsar Esc.
# El nodo raíz usa Process Mode = Always, así que sigue recibiendo input
# aunque el árbol esté pausado (get_tree().paused = true).

## Se emite justo antes de cerrarse al reanudar, para que la terminal recupere el foco.
signal reanudado

const ESCENA_MENU_PRINCIPAL: String = "res://scenes/menu_principal.tscn"

@onready var boton_reanudar: Button = %BotonReanudar
@onready var boton_guardar: Button = %BotonGuardar
@onready var boton_salir: Button = %BotonSalir

var cerrando: bool = false

func _ready() -> void:
	# Garantiza que el menú procese aunque el árbol esté pausado
	process_mode = Node.PROCESS_MODE_ALWAYS

	boton_reanudar.disabled = false
	boton_guardar.disabled = false
	boton_salir.disabled = false

	boton_reanudar.pressed.connect(_on_boton_reanudar_pressed)
	boton_guardar.pressed.connect(_on_boton_guardar_pressed)
	boton_salir.pressed.connect(_on_boton_salir_pressed)

	_aplicar_estilo_botones()
	boton_reanudar.grab_focus()


func _aplicar_estilo_botones() -> void:
	var sb_norm: StyleBoxFlat = StyleBoxFlat.new()
	sb_norm.bg_color = Color(0.025, 0.050, 0.040, 0.95)
	sb_norm.border_color = Color(0.16, 0.62, 0.42, 0.78)
	sb_norm.set_border_width_all(1)
	sb_norm.set_corner_radius_all(6)
	sb_norm.content_margin_left = 14
	sb_norm.content_margin_right = 14
	sb_norm.content_margin_top = 8
	sb_norm.content_margin_bottom = 8
	var sb_focus: StyleBoxFlat = sb_norm.duplicate() as StyleBoxFlat
	sb_focus.bg_color = Color(0.045, 0.110, 0.082, 0.98)
	sb_focus.border_color = Color(0.30, 0.95, 0.58, 0.95)
	sb_focus.set_border_width_all(2)
	for btn: Button in [boton_reanudar, boton_guardar, boton_salir]:
		if is_instance_valid(btn):
			btn.add_theme_stylebox_override("normal", sb_norm)
			btn.add_theme_stylebox_override("hover", sb_focus)
			btn.add_theme_stylebox_override("focus", sb_focus)
			btn.add_theme_color_override("font_color", Color(0.84, 0.97, 0.89, 1.0))

func _unhandled_input(event: InputEvent) -> void:
	if cerrando:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_on_boton_reanudar_pressed()

func _on_boton_reanudar_pressed() -> void:
	if cerrando:
		return
	cerrando = true

	get_tree().paused = false
	reanudado.emit()
	queue_free()

func _on_boton_guardar_pressed() -> void:
	var main: Node = get_parent()
	if main == null:
		main = get_tree().current_scene
	if main != null and main.has_method("guardar_partida"):
		main.guardar_partida()
	_on_boton_reanudar_pressed()

func _on_boton_salir_pressed() -> void:
	if cerrando:
		return
	cerrando = true

	get_tree().paused = false
	get_tree().change_scene_to_file(ESCENA_MENU_PRINCIPAL)

