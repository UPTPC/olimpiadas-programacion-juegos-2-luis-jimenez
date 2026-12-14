extends Control

const ESCENA_MENU: String = "res://scenes/menu_principal.tscn"
const ESCENA_TERMINAL: String = "res://scenes/main_terminal.tscn"
const DatosIncidentesScript = preload("res://scripts/datos_incidentes.gd")

@onready var etiqueta_resumen: Label = %EstadoResumen
@onready var lista_incidentes: VBoxContainer = %ListaIncidentes
@onready var boton_volver: Button = %BotonVolver

var _transicion_en_curso: bool = false


func _ready() -> void:
	if is_instance_valid(boton_volver):
		boton_volver.pressed.connect(_on_boton_volver_pressed)
	_construir_lista_incidentes()


func _unhandled_input(event: InputEvent) -> void:
	if _transicion_en_curso:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_boton_volver_pressed()


func _obtener_gestor_progreso() -> Node:
	return get_node_or_null("/root/GestorProgreso")


func _construir_lista_incidentes() -> void:
	if not is_instance_valid(lista_incidentes):
		return

	for hijo: Node in lista_incidentes.get_children():
		hijo.queue_free()

	if not DatosIncidentesScript.MODO_INCIDENTES_HABILITADO:
		if is_instance_valid(etiqueta_resumen):
			etiqueta_resumen.text = DatosIncidentesScript.AVISO_MODO_INCIDENTES_NO_DISPONIBLE
		if is_instance_valid(boton_volver):
			boton_volver.grab_focus()
		return

	var gestor: Node = _obtener_gestor_progreso()
	var catalogo: Array[Dictionary] = (
		gestor.obtener_catalogo_incidentes()
		if gestor != null and gestor.has_method("obtener_catalogo_incidentes")
		else DatosIncidentesScript.listar_ordenados()
	)

	var total: int = catalogo.size()
	var completados: int = 0
	var primer_boton: Button = null

	for item: Dictionary in catalogo:
		var id_incidente: String = str(item.get("id", ""))
		var desbloqueado: bool = gestor == null or bool(gestor.esta_incidente_desbloqueado(id_incidente))
		var completado: bool = gestor != null and bool(gestor.esta_incidente_completado(id_incidente))
		if completado:
			completados += 1

		var tarjeta: PanelContainer = _crear_tarjeta_incidente(item, desbloqueado, completado)
		lista_incidentes.add_child(tarjeta)

		if primer_boton == null and desbloqueado:
			var btn: Button = tarjeta.find_child("BotonIniciar", true, false) as Button
			if btn != null:
				primer_boton = btn

	if is_instance_valid(etiqueta_resumen):
		etiqueta_resumen.text = "Incidentes completados: %d / %d" % [completados, total]

	if primer_boton != null:
		primer_boton.grab_focus()
	elif is_instance_valid(boton_volver):
		boton_volver.grab_focus()


func _crear_tarjeta_incidente(item: Dictionary, desbloqueado: bool, completado: bool) -> PanelContainer:
	var id_incidente: String = str(item.get("id", ""))
	var titulo: String = str(item.get("titulo", id_incidente))
	var sector: String = str(item.get("sector", "General"))
	var dificultad: String = str(item.get("dificultad", "Media"))
	var vidas: int = int(item.get("vidas_iniciales", 3))
	var resumen: String = str(item.get("resumen", ""))

	var estado_texto: String = "BLOQUEADO"
	var color_estado: Color = Color(0.6, 0.6, 0.6)
	if completado:
		estado_texto = "COMPLETADO"
		color_estado = Color(0.3, 1.0, 0.5)
	elif desbloqueado:
		estado_texto = "DISPONIBLE"
		color_estado = Color(0.2, 0.9, 1.0)

	var panel: PanelContainer = PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var margen: MarginContainer = MarginContainer.new()
	margen.add_theme_constant_override("margin_left", 12)
	margen.add_theme_constant_override("margin_top", 10)
	margen.add_theme_constant_override("margin_right", 12)
	margen.add_theme_constant_override("margin_bottom", 10)
	panel.add_child(margen)

	var fila: HBoxContainer = HBoxContainer.new()
	fila.add_theme_constant_override("separation", 12)
	margen.add_child(fila)

	var info: VBoxContainer = VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 4)
	fila.add_child(info)

	var lbl_titulo: Label = Label.new()
	lbl_titulo.text = "%s  [%s]" % [titulo, estado_texto]
	lbl_titulo.self_modulate = color_estado
	info.add_child(lbl_titulo)

	var lbl_meta: Label = Label.new()
	lbl_meta.text = "Sector: %s | Dificultad: %s | Vidas: %d" % [sector, dificultad, vidas]
	info.add_child(lbl_meta)

	var lbl_resumen: Label = Label.new()
	lbl_resumen.text = resumen
	lbl_resumen.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_resumen.self_modulate = Color(0.82, 0.88, 0.84)
	info.add_child(lbl_resumen)

	var boton_iniciar: Button = Button.new()
	boton_iniciar.name = "BotonIniciar"
	boton_iniciar.custom_minimum_size = Vector2(130, 44)
	boton_iniciar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	boton_iniciar.disabled = not desbloqueado
	boton_iniciar.text = "REJUGAR" if completado else ("INICIAR" if desbloqueado else "BLOQUEADO")
	boton_iniciar.pressed.connect(_on_iniciar_incidente_pressed.bind(id_incidente))
	fila.add_child(boton_iniciar)

	return panel


func _on_iniciar_incidente_pressed(id_incidente: String) -> void:
	if _transicion_en_curso or not DatosIncidentesScript.MODO_INCIDENTES_HABILITADO:
		if not DatosIncidentesScript.MODO_INCIDENTES_HABILITADO and is_instance_valid(etiqueta_resumen):
			etiqueta_resumen.text = DatosIncidentesScript.AVISO_MODO_INCIDENTES_NO_DISPONIBLE
		return
	var gestor: Node = _obtener_gestor_progreso()
	if gestor != null and gestor.has_method("iniciar_incidente"):
		if not bool(gestor.iniciar_incidente(id_incidente)):
			return
	_transicion_en_curso = true
	get_tree().set_meta("modo_incidente", true)
	get_tree().set_meta("incidente_id", id_incidente)
	get_tree().set_meta("cargar_partida", false)
	get_tree().change_scene_to_file(ESCENA_TERMINAL)


func _on_boton_volver_pressed() -> void:
	if _transicion_en_curso:
		return
	_transicion_en_curso = true
	get_tree().change_scene_to_file(ESCENA_MENU)
