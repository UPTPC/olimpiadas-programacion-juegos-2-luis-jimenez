extends Control

@onready var etiqueta_progreso: Label = %EtiquetaProgreso
@onready var lista_trofeos: VBoxContainer = %ListaTrofeos
@onready var etiqueta_especial: Label = %EtiquetaEspecial
@onready var boton_volver: Button = %BotonVolver

const ESCENA_MENU: String = "res://scenes/menu_principal.tscn"


func _ready() -> void:
	boton_volver.pressed.connect(_on_boton_volver_pressed)
	_estilizar_boton_volver()
	_cargar_trofeos()
	boton_volver.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var evento_tecla: InputEventKey = event as InputEventKey
		if evento_tecla.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_on_boton_volver_pressed()


func _crear_stylebox(bg: Color, border: Color, radio: int = 8, pad_x: int = 14, pad_y: int = 9) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(radio)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


func _estilizar_boton_volver() -> void:
	if not is_instance_valid(boton_volver):
		return
	boton_volver.add_theme_font_size_override("font_size", 12)
	boton_volver.add_theme_stylebox_override("normal", _crear_stylebox(Color("161b22"), Color("30363d"), 6, 16, 7))
	boton_volver.add_theme_stylebox_override("hover", _crear_stylebox(Color("1e2938"), Color("3daee9"), 6, 16, 7))
	boton_volver.add_theme_stylebox_override("pressed", _crear_stylebox(Color("1e2938"), Color("5fc2f4"), 6, 16, 7))
	boton_volver.add_theme_stylebox_override("focus", _crear_stylebox(Color("1e2938"), Color("3daee9"), 6, 16, 7))
	boton_volver.add_theme_color_override("font_color", Color("e6edf3"))
	boton_volver.add_theme_color_override("font_hover_color", Color("ffffff"))
	boton_volver.add_theme_color_override("font_focus_color", Color("ffffff"))


func _cargar_trofeos() -> void:
	var gestor_logros: Node = get_node_or_null("/root/GestorLogros")
	if gestor_logros == null:
		return

	var total: int = gestor_logros.obtener_total_logros()
	var desbloqueados: int = gestor_logros.obtener_conteo_desbloqueados()
	var porcentaje: int = roundi((float(desbloqueados) / float(max(1, total))) * 100.0)
	etiqueta_progreso.text = "%d/%d Trofeos (%d%%)" % [desbloqueados, total, porcentaje]

	for hijo in lista_trofeos.get_children():
		hijo.queue_free()

	for id_logro in gestor_logros.ORDEN_LOGROS_BASE:
		var info: Dictionary = gestor_logros.CATALOGO_LOGROS[id_logro]
		var obtenido: bool = gestor_logros.esta_desbloqueado(id_logro)

		var card: PanelContainer = PanelContainer.new()
		if obtenido:
			card.add_theme_stylebox_override("panel", _crear_stylebox(Color("1e2938"), Color(0.239, 0.682, 0.914, 0.48), 8, 14, 9))
		else:
			card.add_theme_stylebox_override("panel", _crear_stylebox(Color("161b22"), Color("30363d"), 8, 14, 9))

		var fila: HBoxContainer = HBoxContainer.new()
		fila.add_theme_constant_override("separation", 12)
		card.add_child(fila)

		var badge: Label = Label.new()
		badge.text = "[DESBLOQUEADO]" if obtenido else "[BLOQUEADO]"
		badge.custom_minimum_size = Vector2(128, 0)
		badge.add_theme_font_size_override("font_size", 11)
		badge.add_theme_color_override("font_color", Color("3daee9") if obtenido else Color("6e7681"))
		fila.add_child(badge)

		var nombre: Label = Label.new()
		nombre.text = str(info["nombre"])
		nombre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nombre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nombre.add_theme_font_size_override("font_size", 13)
		nombre.add_theme_color_override("font_color", Color("e6edf3") if obtenido else Color("8b949e"))
		fila.add_child(nombre)

		lista_trofeos.add_child(card)

	var id_esp: String = gestor_logros.ID_LOGRO_ESPECIAL
	var info_esp: Dictionary = gestor_logros.CATALOGO_LOGROS[id_esp]
	var esp_obtenido: bool = gestor_logros.esta_desbloqueado(id_esp)
	if esp_obtenido:
		etiqueta_especial.text = "[DESBLOQUEADO] %s" % str(info_esp["nombre"])
		etiqueta_especial.add_theme_color_override("font_color", Color("3daee9"))
	else:
		etiqueta_especial.text = "[BLOQUEADO] TROFEO ESPECIAL"
		etiqueta_especial.add_theme_color_override("font_color", Color("8b949e"))


func _on_boton_volver_pressed() -> void:
	get_tree().change_scene_to_file(ESCENA_MENU)
