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

	boton_reanudar.grab_focus()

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

