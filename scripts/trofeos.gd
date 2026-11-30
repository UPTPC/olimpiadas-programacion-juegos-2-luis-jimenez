extends Control

@onready var etiqueta_progreso: Label = %EtiquetaProgreso
@onready var lista_trofeos: VBoxContainer = %ListaTrofeos
@onready var etiqueta_especial: Label = %EtiquetaEspecial
@onready var boton_volver: Button = %BotonVolver

const ESCENA_MENU: String = "res://scenes/menu_principal.tscn"

func _ready() -> void:
	boton_volver.pressed.connect(_on_boton_volver_pressed)
	_cargar_trofeos()
	boton_volver.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var evento_tecla: InputEventKey = event as InputEventKey
		if evento_tecla.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_on_boton_volver_pressed()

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

		var item: Label = Label.new()
		item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var prefijo: String = "[DESBLOQUEADO]" if obtenido else "[BLOQUEADO]"
		item.text = "%s %s" % [prefijo, str(info["nombre"])]
		if obtenido:
			item.add_theme_color_override("font_color", Color(0.0, 1.0, 0.4, 1.0))
		else:
			item.add_theme_color_override("font_color", Color(0.45, 0.48, 0.5, 1.0))
		lista_trofeos.add_child(item)

	var id_esp: String = gestor_logros.ID_LOGRO_ESPECIAL
	var info_esp: Dictionary = gestor_logros.CATALOGO_LOGROS[id_esp]
	var esp_obtenido: bool = gestor_logros.esta_desbloqueado(id_esp)
	if esp_obtenido:
		etiqueta_especial.text = "[DESBLOQUEADO] %s" % str(info_esp["nombre"])
		etiqueta_especial.add_theme_color_override("font_color", Color(0.0, 1.0, 0.4, 1.0))
	else:
		etiqueta_especial.text = "[BLOQUEADO / CANDADO] TROFEO ESPECIAL"
		etiqueta_especial.add_theme_color_override("font_color", Color(0.45, 0.48, 0.5, 1.0))

func _on_boton_volver_pressed() -> void:
	get_tree().change_scene_to_file(ESCENA_MENU)
