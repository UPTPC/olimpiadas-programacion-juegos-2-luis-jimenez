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
	var c_azul: Color = Color(0.23921569, 0.68235296, 0.9137255, 1.0)
	var c_azul_hover: Color = Color(0.34509805, 0.7529412, 0.9607843, 1.0)
	var c_oscuro: Color = Color(0.050980393, 0.06666667, 0.09019608, 1.0)
	var c_sec_bg: Color = Color(0.08627451, 0.105882354, 0.13333334, 1.0)
	var c_sec_hover: Color = Color(0.11764706, 0.16078432, 0.21960784, 1.0)
	var c_borde: Color = Color(0.1882353, 0.21176471, 0.23921569, 1.0)
	var c_texto: Color = Color(0.9019608, 0.92941177, 0.9529412, 1.0)
	var c_peligro: Color = Color(0.972549, 0.31764707, 0.28627452, 1.0)

	# Primario: Reanudar
	if is_instance_valid(boton_reanudar):
		var sb_pri: StyleBoxFlat = StyleBoxFlat.new()
		sb_pri.bg_color = c_azul
		sb_pri.border_color = c_azul
		sb_pri.set_border_width_all(1)
		sb_pri.set_corner_radius_all(6)
		sb_pri.content_margin_left = 18
		sb_pri.content_margin_right = 18
		sb_pri.content_margin_top = 10
		sb_pri.content_margin_bottom = 10
		var sb_pri_hl: StyleBoxFlat = sb_pri.duplicate() as StyleBoxFlat
		sb_pri_hl.bg_color = c_azul_hover
		sb_pri_hl.border_color = c_azul_hover
		boton_reanudar.add_theme_stylebox_override("normal", sb_pri)
		boton_reanudar.add_theme_stylebox_override("hover", sb_pri_hl)
		boton_reanudar.add_theme_stylebox_override("pressed", sb_pri_hl)
		boton_reanudar.add_theme_stylebox_override("focus", sb_pri_hl)
		boton_reanudar.add_theme_color_override("font_color", c_oscuro)
		boton_reanudar.add_theme_color_override("font_hover_color", c_oscuro)
		boton_reanudar.add_theme_color_override("font_pressed_color", c_oscuro)
		boton_reanudar.add_theme_color_override("font_focus_color", c_oscuro)

	# Secundario: Guardar partida
	if is_instance_valid(boton_guardar):
		var sb_sec: StyleBoxFlat = StyleBoxFlat.new()
		sb_sec.bg_color = c_sec_bg
		sb_sec.border_color = c_borde
		sb_sec.set_border_width_all(1)
		sb_sec.set_corner_radius_all(6)
		sb_sec.content_margin_left = 18
		sb_sec.content_margin_right = 18
		sb_sec.content_margin_top = 10
		sb_sec.content_margin_bottom = 10
		var sb_sec_hl: StyleBoxFlat = sb_sec.duplicate() as StyleBoxFlat
		sb_sec_hl.bg_color = c_sec_hover
		sb_sec_hl.border_color = c_azul
		boton_guardar.add_theme_stylebox_override("normal", sb_sec)
		boton_guardar.add_theme_stylebox_override("hover", sb_sec_hl)
		boton_guardar.add_theme_stylebox_override("pressed", sb_sec_hl)
		boton_guardar.add_theme_stylebox_override("focus", sb_sec_hl)
		boton_guardar.add_theme_color_override("font_color", c_texto)
		boton_guardar.add_theme_color_override("font_hover_color", c_texto)
		boton_guardar.add_theme_color_override("font_focus_color", c_texto)

	# Salir / peligro discreto: Salir al menú principal
	if is_instance_valid(boton_salir):
		var sb_sal: StyleBoxFlat = StyleBoxFlat.new()
		sb_sal.bg_color = c_sec_bg
		sb_sal.border_color = c_borde
		sb_sal.set_border_width_all(1)
		sb_sal.set_corner_radius_all(6)
		sb_sal.content_margin_left = 18
		sb_sal.content_margin_right = 18
		sb_sal.content_margin_top = 10
		sb_sal.content_margin_bottom = 10
		var sb_sal_hl: StyleBoxFlat = sb_sal.duplicate() as StyleBoxFlat
		sb_sal_hl.bg_color = Color(0.972549, 0.31764707, 0.28627452, 0.14)
		sb_sal_hl.border_color = c_peligro
		boton_salir.add_theme_stylebox_override("normal", sb_sal)
		boton_salir.add_theme_stylebox_override("hover", sb_sal_hl)
		boton_salir.add_theme_stylebox_override("pressed", sb_sal_hl)
		boton_salir.add_theme_stylebox_override("focus", sb_sal_hl)
		boton_salir.add_theme_color_override("font_color", c_texto)
		boton_salir.add_theme_color_override("font_hover_color", c_peligro)
		boton_salir.add_theme_color_override("font_focus_color", c_peligro)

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

