extends Control

const ESCENA_MENU: String = "res://scenes/menu_principal.tscn"
const ESCENA_TERMINAL: String = "res://scenes/escritorio_os.tscn"
const DatosIncidentesScript = preload("res://scripts/datos_incidentes.gd")

@onready var etiqueta_resumen: Label = %EstadoResumen
@onready var lista_incidentes: VBoxContainer = %ListaIncidentes
@onready var boton_volver: Button = %BotonVolver

var _transicion_en_curso: bool = false


func _ready() -> void:
	_limpiar_meta_incidente()
	var gestor: Node = _obtener_gestor_progreso()
	if gestor != null and gestor.has_method("cargar_progreso_incidentes"):
		gestor.cargar_progreso_incidentes()
	if is_instance_valid(boton_volver):
		boton_volver.pressed.connect(_on_boton_volver_pressed)
		_estilizar_boton(boton_volver)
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
	var desbloqueados: int = 0
	var completados: int = 0
	var primer_boton: Button = null
	var indice_slot: int = 0

	for item: Dictionary in catalogo:
		indice_slot += 1
		var id_incidente: String = str(item.get("id", ""))
		var desbloqueable: bool = bool(item.get("desbloqueable", false))
		var desbloqueado: bool = desbloqueable and gestor != null and bool(gestor.esta_incidente_desbloqueado(id_incidente))
		var completado: bool = desbloqueado and gestor != null and bool(gestor.esta_incidente_completado(id_incidente))
		if desbloqueado:
			desbloqueados += 1
		if completado:
			completados += 1

		var tarjeta: PanelContainer = _crear_tarjeta_incidente(item, indice_slot, desbloqueado, completado)
		lista_incidentes.add_child(tarjeta)

		if primer_boton == null and desbloqueado:
			var btn: Button = tarjeta.find_child("BotonIniciar", true, false) as Button
			if btn != null:
				primer_boton = btn

	if is_instance_valid(etiqueta_resumen):
		etiqueta_resumen.text = "Incidentes disponibles: %d / %d  |  Completados: %d / %d" % [desbloqueados, total, completados, total]

	if primer_boton != null:
		primer_boton.grab_focus()
	elif is_instance_valid(boton_volver):
		boton_volver.grab_focus()


func _crear_stylebox(bg: Color, border: Color, borde_px: int = 1, radio: int = 6) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(borde_px)
	sb.set_corner_radius_all(radio)
	return sb


func _estilizar_boton(boton: Button) -> void:
	if not is_instance_valid(boton):
		return
	boton.add_theme_stylebox_override("normal", _crear_stylebox(Color(0.025, 0.050, 0.040, 0.95), Color(0.16, 0.62, 0.42, 0.78)))
	boton.add_theme_stylebox_override("hover", _crear_stylebox(Color(0.050, 0.120, 0.088, 0.98), Color(0.24, 0.90, 0.56, 0.92)))
	boton.add_theme_stylebox_override("pressed", _crear_stylebox(Color(0.075, 0.190, 0.135, 1.0), Color(0.35, 1.0, 0.65, 1.0), 2))
	boton.add_theme_stylebox_override("focus", _crear_stylebox(Color(0.045, 0.105, 0.078, 0.98), Color(0.32, 0.96, 0.60, 0.95), 2))
	boton.add_theme_stylebox_override("disabled", _crear_stylebox(Color(0.022, 0.032, 0.028, 0.65), Color(0.16, 0.30, 0.24, 0.40)))
	boton.add_theme_color_override("font_color", Color(0.84, 0.97, 0.89, 1.0))
	boton.add_theme_color_override("font_disabled_color", Color(0.45, 0.56, 0.50, 0.75))


func _crear_tarjeta_incidente(item: Dictionary, indice_slot: int, desbloqueado: bool, completado: bool) -> PanelContainer:
	var id_incidente: String = str(item.get("id", ""))

	var estado_texto: String = "BLOQUEADO"
	var color_estado: Color = Color(0.58, 0.64, 0.60)
	if completado:
		estado_texto = "COMPLETADO"
		color_estado = Color(0.3, 1.0, 0.5)
	elif desbloqueado:
		estado_texto = "DISPONIBLE"
		color_estado = Color(0.2, 0.9, 1.0)

	var panel: PanelContainer = PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var color_borde: Color = Color(0.16, 0.58, 0.38, 0.72) if desbloqueado else Color(0.18, 0.28, 0.24, 0.55)
	panel.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.022, 0.042, 0.034, 0.94), color_borde, 1, 6))

	var margen: MarginContainer = MarginContainer.new()
	margen.add_theme_constant_override("margin_left", 14)
	margen.add_theme_constant_override("margin_top", 12)
	margen.add_theme_constant_override("margin_right", 14)
	margen.add_theme_constant_override("margin_bottom", 12)
	panel.add_child(margen)

	var fila: HBoxContainer = HBoxContainer.new()
	fila.add_theme_constant_override("separation", 12)
	margen.add_child(fila)

	var info: VBoxContainer = VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 4)
	fila.add_child(info)

	var lbl_titulo: Label = Label.new()
	if desbloqueado:
		var titulo: String = str(item.get("titulo", id_incidente))
		lbl_titulo.text = "%s  [%s]" % [titulo, estado_texto]
	else:
		lbl_titulo.text = "INCIDENTE #%02d  [%s]" % [indice_slot, estado_texto]
	lbl_titulo.self_modulate = color_estado
	info.add_child(lbl_titulo)

	var lbl_meta: Label = Label.new()
	if desbloqueado:
		var sector: String = str(item.get("sector", "General"))
		var dificultad: String = str(item.get("dificultad", "Media"))
		lbl_meta.text = "Sector: %s | Dificultad: %s" % [sector, dificultad]
	else:
		var es_desbloqueable: bool = bool(item.get("desbloqueable", false))
		lbl_meta.text = "Completa el incidente anterior para desbloquear." if es_desbloqueable else "Acceso restringido — Pendiente de habilitación"
		lbl_meta.self_modulate = Color(0.55, 0.62, 0.58)
	info.add_child(lbl_meta)

	if desbloqueado:
		var resumen: String = str(item.get("resumen", ""))
		if not resumen.is_empty():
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
	_estilizar_boton(boton_iniciar)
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
	var datos: Dictionary = DatosIncidentesScript.obtener_incidente(id_incidente)
	var escena_destino: String = str(datos.get("escena", ""))
	if escena_destino.is_empty():
		escena_destino = ESCENA_TERMINAL
	_transicion_en_curso = true
	get_tree().set_meta("modo_incidente", true)
	get_tree().set_meta("incidente_id", id_incidente)
	get_tree().set_meta("cargar_partida", false)
	get_tree().change_scene_to_file(escena_destino)


func _on_boton_volver_pressed() -> void:
	if _transicion_en_curso:
		return
	_transicion_en_curso = true
	_limpiar_meta_incidente()
	get_tree().change_scene_to_file(ESCENA_MENU)


func _limpiar_meta_incidente() -> void:
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	if tree.has_meta("modo_incidente"):
		tree.remove_meta("modo_incidente")
	if tree.has_meta("incidente_id"):
		tree.remove_meta("incidente_id")
