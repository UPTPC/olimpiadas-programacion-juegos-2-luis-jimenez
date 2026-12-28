extends Control

const ESCENA_MENU: String = "res://scenes/menu_principal.tscn"
const ESCENA_TERMINAL: String = "res://scenes/escritorio_os.tscn"
const DatosIncidentesScript = preload("res://scripts/datos_incidentes.gd")

const COLOR_TEXTO_PRINCIPAL: Color = Color(0.902, 0.929, 0.953, 1.0) # #e6edf3
const COLOR_TEXTO_SECUNDARIO: Color = Color(0.545, 0.580, 0.620, 1.0) # #8b949e
const COLOR_TEXTO_ATENCION: Color = Color(0.84, 0.88, 0.92, 0.92)
const COLOR_TEXTO_MUTED: Color = Color(0.545, 0.580, 0.620, 0.85) # #8b949e

const COLOR_BORDE_ACENTO: Color = Color(0.239, 0.682, 0.914, 1.0) # #3daee9
const COLOR_BORDE_SEC: Color = Color(0.188, 0.212, 0.239, 1.0) # #30363d
const COLOR_CARD_BG: Color = Color(0.106, 0.129, 0.165, 0.96) # #1b212a
const COLOR_BTN_PRIMARIO: Color = Color(0.239, 0.682, 0.914, 1.0) # #3daee9
const COLOR_BTN_PRIMARIO_HOVER: Color = Color(0.345, 0.753, 0.961, 1.0) # #58c0f5
const COLOR_BTN_PRIMARIO_PRESSED: Color = Color(0.180, 0.560, 0.780, 1.0)
const COLOR_TEXTO_OSCURO: Color = Color(0.051, 0.067, 0.090, 1.0) # #0d1117

const COLOR_ESTADO_OK: Color = Color(0.133, 0.827, 0.651, 1.0) # #22d3a6
const COLOR_ESTADO_INFO: Color = Color(0.239, 0.682, 0.914, 1.0) # #3daee9
const COLOR_ESTADO_LOCK: Color = Color(0.545, 0.580, 0.620, 1.0) # #8b949e

const ICONOS_SECTOR: Dictionary = {
	"incidente_01": "res://assets/icons/sectors/hospital.svg",
	"incidente_02": "res://assets/icons/sectors/empresa.svg",
	"incidente_03": "res://assets/icons/sectors/electrica.svg",
	"incidente_04": "res://assets/icons/sectors/aeroespacial.svg",
}

const ICONO_STATUS_OK: String = "res://assets/icons/ui/status_ok.svg"
const ICONO_STATUS_INFO: String = "res://assets/icons/ui/status_info.svg"
const ICONO_STATUS_LOCK: String = "res://assets/icons/ui/status_lock.svg"

@onready var etiqueta_resumen: Label = %EstadoResumen
@onready var lista_incidentes: VBoxContainer = %ListaIncidentes
@onready var boton_volver: Button = %BotonVolver

var _transicion_en_curso: bool = false
var _cache_texturas: Dictionary = {}


func _ready() -> void:
	_limpiar_meta_incidente()
	var gestor: Node = _obtener_gestor_progreso()
	if gestor != null and gestor.has_method("cargar_progreso_incidentes"):
		gestor.cargar_progreso_incidentes()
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


func _cargar_icono(ruta: String) -> Texture2D:
	if ruta.is_empty():
		return null
	if _cache_texturas.has(ruta):
		return _cache_texturas[ruta] as Texture2D
	if not ResourceLoader.exists(ruta):
		return null
	var tex: Texture2D = load(ruta) as Texture2D
	if tex != null:
		_cache_texturas[ruta] = tex
	return tex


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
		etiqueta_resumen.text = "Disponibles: %d / %d · Completados: %d / %d" % [desbloqueados, total, completados, total]

	if primer_boton != null:
		primer_boton.grab_focus()
	elif is_instance_valid(boton_volver):
		boton_volver.grab_focus()


func _crear_stylebox_card(borde_alpha: float) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = COLOR_CARD_BG
	sb.border_color = Color(COLOR_BORDE_ACENTO.r, COLOR_BORDE_ACENTO.g, COLOR_BORDE_ACENTO.b, borde_alpha)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 18.0
	sb.content_margin_top = 14.0
	sb.content_margin_right = 18.0
	sb.content_margin_bottom = 14.0
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.34)
	sb.shadow_size = 12
	sb.shadow_offset = Vector2(0, 4)
	return sb


func _crear_stylebox_pill(color_acento: Color) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(color_acento.r, color_acento.g, color_acento.b, 0.14)
	sb.border_color = Color(color_acento.r, color_acento.g, color_acento.b, 0.48)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(999)
	sb.content_margin_left = 10.0
	sb.content_margin_top = 4.0
	sb.content_margin_right = 10.0
	sb.content_margin_bottom = 4.0
	return sb


func _crear_stylebox_boton(bg: Color, border: Color, borde_px: int = 1, radio: int = 8) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(borde_px)
	sb.set_corner_radius_all(radio)
	sb.content_margin_left = 18.0
	sb.content_margin_top = 9.0
	sb.content_margin_right = 18.0
	sb.content_margin_bottom = 9.0
	return sb


func _estilizar_boton_primario(boton: Button) -> void:
	if not is_instance_valid(boton):
		return
	var sb_normal: StyleBoxFlat = _crear_stylebox_boton(COLOR_BTN_PRIMARIO, COLOR_BTN_PRIMARIO)
	sb_normal.shadow_color = Color(0.05, 0.18, 0.30, 0.28)
	sb_normal.shadow_size = 8
	sb_normal.shadow_offset = Vector2(0, 2)

	var sb_hover: StyleBoxFlat = _crear_stylebox_boton(COLOR_BTN_PRIMARIO_HOVER, COLOR_BTN_PRIMARIO_HOVER)
	sb_hover.shadow_color = Color(0.239, 0.682, 0.914, 0.30)
	sb_hover.shadow_size = 10
	sb_hover.shadow_offset = Vector2(0, 2)

	var sb_pressed: StyleBoxFlat = _crear_stylebox_boton(COLOR_BTN_PRIMARIO_PRESSED, COLOR_BTN_PRIMARIO_PRESSED)
	var sb_focus: StyleBoxFlat = _crear_stylebox_boton(COLOR_BTN_PRIMARIO, Color(0.902, 0.929, 0.953, 0.85), 2, 8)
	var sb_disabled: StyleBoxFlat = _crear_stylebox_boton(Color(0.086, 0.106, 0.133, 0.88), COLOR_BORDE_SEC)

	boton.add_theme_stylebox_override("normal", sb_normal)
	boton.add_theme_stylebox_override("hover", sb_hover)
	boton.add_theme_stylebox_override("pressed", sb_pressed)
	boton.add_theme_stylebox_override("focus", sb_focus)
	boton.add_theme_stylebox_override("disabled", sb_disabled)
	boton.add_theme_color_override("font_color", COLOR_TEXTO_OSCURO)
	boton.add_theme_color_override("font_hover_color", COLOR_TEXTO_OSCURO)
	boton.add_theme_color_override("font_pressed_color", COLOR_TEXTO_OSCURO)
	boton.add_theme_color_override("font_focus_color", COLOR_TEXTO_OSCURO)
	boton.add_theme_color_override("font_disabled_color", COLOR_TEXTO_MUTED)
	var fuente_bold: FontVariation = FontVariation.new()
	fuente_bold.variation_embolden = 0.55
	boton.add_theme_font_override("font", fuente_bold)
	boton.add_theme_font_size_override("font_size", 13)


func _crear_badge_estado(texto: String, color_acento: Color, ruta_icono: String) -> PanelContainer:
	var pill: PanelContainer = PanelContainer.new()
	pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pill.add_theme_stylebox_override("panel", _crear_stylebox_pill(color_acento))

	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 6)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	pill.add_child(hbox)

	var tex_estado: Texture2D = _cargar_icono(ruta_icono)
	if tex_estado != null:
		var icono: TextureRect = TextureRect.new()
		icono.custom_minimum_size = Vector2(14, 14)
		icono.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icono.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icono.texture = tex_estado
		icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hbox.add_child(icono)

	var lbl: Label = Label.new()
	lbl.text = texto
	lbl.add_theme_color_override("font_color", color_acento)
	lbl.add_theme_font_size_override("font_size", 11)
	hbox.add_child(lbl)

	return pill


func _crear_icono_sector(id_incidente: String, desbloqueado: bool) -> PanelContainer:
	var contenedor: PanelContainer = PanelContainer.new()
	contenedor.custom_minimum_size = Vector2(46, 46)
	contenedor.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.086, 0.125, 0.173, 0.90) if desbloqueado else Color(0.075, 0.098, 0.129, 0.70)
	sb.border_color = Color(COLOR_BORDE_ACENTO.r, COLOR_BORDE_ACENTO.g, COLOR_BORDE_ACENTO.b, 0.42 if desbloqueado else 0.22)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(10)
	contenedor.add_theme_stylebox_override("panel", sb)

	var center: CenterContainer = CenterContainer.new()
	contenedor.add_child(center)

	var ruta_icono: String = str(ICONOS_SECTOR.get(id_incidente, ""))
	var tex: Texture2D = _cargar_icono(ruta_icono)
	if tex != null:
		var icono: TextureRect = TextureRect.new()
		icono.custom_minimum_size = Vector2(24, 24)
		icono.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icono.texture = tex
		icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if not desbloqueado:
			icono.modulate = Color(1.0, 1.0, 1.0, 0.45)
		center.add_child(icono)

	return contenedor


func _crear_tarjeta_incidente(item: Dictionary, indice_slot: int, desbloqueado: bool, completado: bool) -> PanelContainer:
	var id_incidente: String = str(item.get("id", ""))

	var estado_texto: String = "Bloqueado"
	var color_estado: Color = COLOR_ESTADO_LOCK
	var ruta_status: String = ICONO_STATUS_LOCK
	if completado:
		estado_texto = "Completado"
		color_estado = COLOR_ESTADO_OK
		ruta_status = ICONO_STATUS_OK
	elif desbloqueado:
		estado_texto = "Disponible"
		color_estado = COLOR_ESTADO_INFO
		ruta_status = ICONO_STATUS_INFO

	var sb_reposo: StyleBoxFlat = _crear_stylebox_card(0.40 if desbloqueado else 0.22)
	var sb_hover: StyleBoxFlat = _crear_stylebox_card(0.42)

	var panel: PanelContainer = PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", sb_reposo)
	if not desbloqueado:
		panel.mouse_entered.connect(func() -> void: panel.add_theme_stylebox_override("panel", sb_hover))
		panel.mouse_exited.connect(func() -> void: panel.add_theme_stylebox_override("panel", sb_reposo))

	var fila: HBoxContainer = HBoxContainer.new()
	fila.add_theme_constant_override("separation", 16)
	panel.add_child(fila)

	var badge_sector: PanelContainer = _crear_icono_sector(id_incidente, desbloqueado)
	fila.add_child(badge_sector)

	var info: VBoxContainer = VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info.add_theme_constant_override("separation", 5)
	fila.add_child(info)

	var cabecera: HBoxContainer = HBoxContainer.new()
	cabecera.add_theme_constant_override("separation", 10)
	info.add_child(cabecera)

	var lbl_titulo: Label = Label.new()
	if desbloqueado:
		lbl_titulo.text = str(item.get("titulo", id_incidente))
		lbl_titulo.add_theme_color_override("font_color", COLOR_TEXTO_PRINCIPAL)
	else:
		lbl_titulo.text = "Incidente #%02d" % indice_slot
		lbl_titulo.add_theme_color_override("font_color", COLOR_TEXTO_MUTED)
	lbl_titulo.add_theme_font_size_override("font_size", 15)
	cabecera.add_child(lbl_titulo)

	cabecera.add_child(_crear_badge_estado(estado_texto, color_estado, ruta_status))

	var lbl_meta: Label = Label.new()
	if desbloqueado:
		var sector: String = str(item.get("sector", "General"))
		var dificultad: String = str(item.get("dificultad", "Media"))
		lbl_meta.text = "Sector: %s · Dificultad: %s" % [sector, dificultad]
		lbl_meta.add_theme_color_override("font_color", COLOR_TEXTO_SECUNDARIO)
	else:
		var es_desbloqueable: bool = bool(item.get("desbloqueable", false))
		lbl_meta.text = "Completa el incidente anterior para desbloquear." if es_desbloqueable else "Acceso restringido · Pendiente de habilitación"
		lbl_meta.add_theme_color_override("font_color", COLOR_TEXTO_MUTED)
	lbl_meta.add_theme_font_size_override("font_size", 12)
	info.add_child(lbl_meta)

	if desbloqueado:
		var resumen: String = str(item.get("resumen", ""))
		if not resumen.is_empty():
			var lbl_resumen: Label = Label.new()
			lbl_resumen.text = resumen
			lbl_resumen.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lbl_resumen.add_theme_color_override("font_color", COLOR_TEXTO_ATENCION)
			lbl_resumen.add_theme_font_size_override("font_size", 12)
			info.add_child(lbl_resumen)

	var boton_iniciar: Button = Button.new()
	boton_iniciar.name = "BotonIniciar"
	boton_iniciar.custom_minimum_size = Vector2(132, 40)
	boton_iniciar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	boton_iniciar.disabled = not desbloqueado
	boton_iniciar.text = "Rejugar" if completado else ("Iniciar" if desbloqueado else "Bloqueado")
	_estilizar_boton_primario(boton_iniciar)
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
