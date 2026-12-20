extends Control

const LigaTelemetriaScript = preload("res://scripts/liga_telemetria.gd")

@onready var contenedor_tarjetas: BoxContainer = %ContenedorTarjetas
@onready var tarjeta_liga: PanelContainer = %TarjetaLiga
@onready var tarjeta_brecha: PanelContainer = %TarjetaBrecha
@onready var estado_liga: Label = %EstadoLiga
@onready var resumen_liga: Label = %ResumenLiga
@onready var boton_liga: Button = %BotonLigaSector7
@onready var boton_brecha: Button = %BotonBrechaDirecta
@onready var etiqueta_aviso: Label = %EtiquetaAviso
@onready var panel_liga: PanelContainer = %PanelLiga
@onready var cabecera_oleada: Label = %CabeceraOleada
@onready var detalle_ventana: Label = %DetalleVentana
@onready var lista_checks_oleada: VBoxContainer = %ListaChecksOleada
@onready var etiqueta_puntaje_oleada: Label = %EtiquetaPuntajeOleada
@onready var boton_cambiar_oleada: Button = %BotonCambiarOleada
@onready var boton_avanzar_check: Button = %BotonAvanzarCheck
@onready var boton_sumar_reintento: Button = %BotonSumarReintento
@onready var boton_reiniciar_oleada: Button = %BotonReiniciarOleada
@onready var boton_volver: Button = %BotonVolver

const ESCENA_MENU: String = "res://scenes/menu_principal.tscn"
const ANCHO_APILADO: float = 720.0
const PASO_TIEMPO_CHECK_SEG: float = 35.0

var _saliendo: bool = false
var _oleadas: Array[Dictionary] = []
var _indice_oleada: int = 0
var _estado_local: Dictionary = {}


func _ready() -> void:
	_oleadas = LigaTelemetriaScript.cargar_oleadas()
	_estado_local = LigaTelemetriaScript.cargar_estado_local()

	if is_instance_valid(boton_liga):
		boton_liga.pressed.connect(_on_boton_liga_pressed)
	if is_instance_valid(boton_brecha):
		boton_brecha.pressed.connect(_on_modo_en_desarrollo.bind("Brecha Directa"))
	if is_instance_valid(boton_cambiar_oleada):
		boton_cambiar_oleada.pressed.connect(_on_boton_cambiar_oleada_pressed)
	if is_instance_valid(boton_avanzar_check):
		boton_avanzar_check.pressed.connect(_on_boton_avanzar_check_pressed)
	if is_instance_valid(boton_sumar_reintento):
		boton_sumar_reintento.pressed.connect(_on_boton_sumar_reintento_pressed)
	if is_instance_valid(boton_reiniciar_oleada):
		boton_reiniciar_oleada.pressed.connect(_on_boton_reiniciar_oleada_pressed)
	if is_instance_valid(boton_volver):
		boton_volver.pressed.connect(_on_boton_volver_pressed)

	_aplicar_estilo_visual()
	_ajustar_layout_responsivo()
	_renderizar_oleada_actual()
	if get_viewport() != null and not get_viewport().size_changed.is_connected(_ajustar_layout_responsivo):
		get_viewport().size_changed.connect(_ajustar_layout_responsivo)

	if is_instance_valid(boton_volver):
		boton_volver.grab_focus()


func _exit_tree() -> void:
	if get_viewport() != null and get_viewport().size_changed.is_connected(_ajustar_layout_responsivo):
		get_viewport().size_changed.disconnect(_ajustar_layout_responsivo)


func _crear_stylebox(bg: Color, border: Color, borde_px: int = 1, radio: int = 6, pad_x: int = 14, pad_y: int = 9) -> StyleBoxFlat:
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


func _estilizar_boton(boton: Button) -> void:
	if not is_instance_valid(boton):
		return
	boton.add_theme_stylebox_override("normal", _crear_stylebox(Color(0.025, 0.050, 0.040, 0.95), Color(0.16, 0.62, 0.42, 0.78), 1, 6))
	boton.add_theme_stylebox_override("hover", _crear_stylebox(Color(0.050, 0.120, 0.088, 0.98), Color(0.24, 0.90, 0.56, 0.92), 1, 6))
	boton.add_theme_stylebox_override("pressed", _crear_stylebox(Color(0.075, 0.190, 0.135, 1.0), Color(0.35, 1.0, 0.65, 1.0), 2, 6))
	boton.add_theme_stylebox_override("focus", _crear_stylebox(Color(0.045, 0.105, 0.078, 0.98), Color(0.32, 0.96, 0.60, 0.95), 2, 6))
	boton.add_theme_color_override("font_color", Color(0.84, 0.97, 0.89, 1.0))
	boton.add_theme_color_override("font_hover_color", Color(0.95, 1.0, 0.97, 1.0))
	boton.add_theme_color_override("font_focus_color", Color(0.95, 1.0, 0.97, 1.0))


func _aplicar_estilo_visual() -> void:
	var sb_tarjeta_liga: StyleBoxFlat = _crear_stylebox(Color(0.018, 0.036, 0.030, 0.97), Color(0.18, 0.78, 0.45, 0.88), 2, 8, 22, 20)
	var sb_tarjeta_brecha: StyleBoxFlat = _crear_stylebox(Color(0.018, 0.036, 0.030, 0.97), Color(0.16, 0.68, 0.58, 0.88), 2, 8, 22, 20)
	if is_instance_valid(tarjeta_liga):
		tarjeta_liga.add_theme_stylebox_override("panel", sb_tarjeta_liga)
	if is_instance_valid(tarjeta_brecha):
		tarjeta_brecha.add_theme_stylebox_override("panel", sb_tarjeta_brecha)
	if is_instance_valid(panel_liga):
		panel_liga.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.014, 0.028, 0.024, 0.98), Color(0.16, 0.62, 0.44, 0.85), 1, 8, 18, 14))

	for btn: Button in [boton_liga, boton_brecha, boton_cambiar_oleada, boton_avanzar_check, boton_sumar_reintento, boton_reiniciar_oleada, boton_volver]:
		_estilizar_boton(btn)

	var filtro_crt: ColorRect = get_node_or_null("CapaCRT/FiltroCRT") as ColorRect
	if is_instance_valid(filtro_crt) and filtro_crt.material is ShaderMaterial:
		var mat_crt: ShaderMaterial = filtro_crt.material as ShaderMaterial
		mat_crt.set_shader_parameter("vignette_intensity", 0.12)
		mat_crt.set_shader_parameter("vignette_smoothness", 0.28)


func _ajustar_layout_responsivo() -> void:
	if not is_instance_valid(contenedor_tarjetas):
		return
	var ancho: float = get_viewport_rect().size.x
	contenedor_tarjetas.vertical = ancho < ANCHO_APILADO


func _unhandled_input(event: InputEvent) -> void:
	if _saliendo:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var evento_tecla: InputEventKey = event as InputEventKey
		if evento_tecla.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_on_boton_volver_pressed()


func _obtener_oleada_actual() -> Dictionary:
	if _oleadas.is_empty():
		return {}
	return _oleadas[clampi(_indice_oleada, 0, _oleadas.size() - 1)]


func _renderizar_oleada_actual() -> void:
	var oleada: Dictionary = _obtener_oleada_actual()
	if oleada.is_empty():
		if is_instance_valid(estado_liga):
			estado_liga.text = "[ SIN CATÁLOGO ]"
			estado_liga.add_theme_color_override("font_color", Color(1.0, 0.42, 0.36, 1.0))
		if is_instance_valid(resumen_liga):
			resumen_liga.text = "No se encontraron oleadas locales."
		return

	var info_ventana: Dictionary = LigaTelemetriaScript.evaluar_estado_ventana(oleada)
	var activa: bool = bool(info_ventana.get("activa", false))
	var estado_txt: String = str(info_ventana.get("estado", "cerrada"))
	var oleada_id: String = str(oleada.get("id", ""))
	var codigo: String = str(oleada.get("codigo", oleada_id))
	var titulo: String = str(oleada.get("titulo", codigo))
	var registro: Dictionary = LigaTelemetriaScript.obtener_registro_oleada(_estado_local, oleada_id)
	var checks_ok: int = int(registro.get("checks_completados", 0))
	var tiempo_seg: float = float(registro.get("tiempo_seg", 0.0))
	var reintentos: int = int(registro.get("reintentos", 0))
	var calculo: Dictionary = LigaTelemetriaScript.calcular_puntaje(oleada, checks_ok, tiempo_seg, reintentos)
	var total_checks: int = int(calculo.get("total_checks", 3))
	var puntaje: int = int(calculo.get("puntaje_total", 0))

	if is_instance_valid(estado_liga):
		estado_liga.text = "[ VENTANA: %s ]" % estado_txt.to_upper()
		estado_liga.add_theme_color_override(
			"font_color",
			Color(0.25, 0.96, 0.62, 1.0) if activa else Color(1.0, 0.68, 0.25, 1.0)
		)
	if is_instance_valid(resumen_liga):
		resumen_liga.text = "%s | Checks: %d/%d | %d pts" % [codigo, checks_ok, total_checks, puntaje]

	if is_instance_valid(cabecera_oleada):
		cabecera_oleada.text = "OLEADA %s — %s" % [codigo, titulo]
	if is_instance_valid(detalle_ventana):
		var vent: Dictionary = oleada.get("ventana", {}) as Dictionary
		detalle_ventana.text = "Ventana: %s (%s → %s) | Objetivo: %ds" % [
			estado_txt,
			str(vent.get("inicio_utc", "")).substr(0, 10),
			str(vent.get("fin_utc", "")).substr(0, 10),
			int(vent.get("duracion_objetivo_seg", 180)),
		]

	if is_instance_valid(lista_checks_oleada):
		for hijo: Node in lista_checks_oleada.get_children():
			hijo.queue_free()
		var checks: Array[Dictionary] = LigaTelemetriaScript.obtener_checks_ordenados(oleada)
		for i: int in range(checks.size()):
			var chk: Dictionary = checks[i]
			var completado: bool = i < checks_ok
			var lbl: Label = Label.new()
			lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lbl.add_theme_font_size_override("font_size", 12)
			lbl.text = "%s %d/3 · %s — %s" % [
				"[x]" if completado else "[ ]",
				int(chk.get("orden", i + 1)),
				str(chk.get("titulo", "")),
				str(chk.get("detalle", "")),
			]
			lbl.add_theme_color_override(
				"font_color",
				Color(0.28, 0.98, 0.62, 1.0) if completado else Color(0.70, 0.80, 0.76, 1.0)
			)
			lista_checks_oleada.add_child(lbl)

	if is_instance_valid(etiqueta_puntaje_oleada):
		etiqueta_puntaje_oleada.text = "Puntaje simulado: %d pts (base %d + bono %d - pen. %d) | Reintentos: %d | Tiempo: %.1fs" % [
			puntaje,
			int(calculo.get("puntos_base_ganados", 0)),
			int(calculo.get("bono_tiempo", 0)),
			int(calculo.get("penalizacion_reintentos", 0)),
			reintentos,
			tiempo_seg,
		]

	if is_instance_valid(boton_avanzar_check):
		boton_avanzar_check.disabled = (not activa) or checks_ok >= total_checks
	if is_instance_valid(boton_sumar_reintento):
		boton_sumar_reintento.disabled = not activa
	if is_instance_valid(boton_reiniciar_oleada):
		boton_reiniciar_oleada.disabled = checks_ok == 0 and reintentos == 0 and tiempo_seg <= 0.0


func _guardar_y_actualizar(checks_ok: int, tiempo_seg: float, reintentos: int) -> void:
	var oleada: Dictionary = _obtener_oleada_actual()
	if oleada.is_empty():
		return
	LigaTelemetriaScript.registrar_progreso_oleada(_estado_local, oleada, checks_ok, tiempo_seg, reintentos)
	LigaTelemetriaScript.guardar_estado_local(_estado_local)
	_renderizar_oleada_actual()


func _on_boton_liga_pressed() -> void:
	if _saliendo:
		return
	if is_instance_valid(panel_liga):
		panel_liga.visible = not panel_liga.visible
	if is_instance_valid(etiqueta_aviso):
		etiqueta_aviso.text = ""
	_renderizar_oleada_actual()


func _on_boton_cambiar_oleada_pressed() -> void:
	if _saliendo or _oleadas.is_empty():
		return
	_indice_oleada = (_indice_oleada + 1) % _oleadas.size()
	_renderizar_oleada_actual()


func _on_boton_avanzar_check_pressed() -> void:
	var oleada: Dictionary = _obtener_oleada_actual()
	if oleada.is_empty():
		return
	if not bool(LigaTelemetriaScript.evaluar_estado_ventana(oleada).get("activa", false)):
		return
	var reg: Dictionary = LigaTelemetriaScript.obtener_registro_oleada(_estado_local, str(oleada.get("id", "")))
	var total: int = LigaTelemetriaScript.obtener_checks_ordenados(oleada).size()
	var next_checks: int = clampi(int(reg.get("checks_completados", 0)) + 1, 0, total)
	var next_tiempo: float = float(reg.get("tiempo_seg", 0.0)) + PASO_TIEMPO_CHECK_SEG
	_guardar_y_actualizar(next_checks, next_tiempo, int(reg.get("reintentos", 0)))


func _on_boton_sumar_reintento_pressed() -> void:
	var oleada: Dictionary = _obtener_oleada_actual()
	if oleada.is_empty():
		return
	if not bool(LigaTelemetriaScript.evaluar_estado_ventana(oleada).get("activa", false)):
		return
	var reg: Dictionary = LigaTelemetriaScript.obtener_registro_oleada(_estado_local, str(oleada.get("id", "")))
	_guardar_y_actualizar(
		int(reg.get("checks_completados", 0)),
		float(reg.get("tiempo_seg", 0.0)) + 10.0,
		int(reg.get("reintentos", 0)) + 1
	)


func _on_boton_reiniciar_oleada_pressed() -> void:
	_guardar_y_actualizar(0, 0.0, 0)


func _on_modo_en_desarrollo(nombre_modo: String) -> void:
	if _saliendo:
		return
	if is_instance_valid(etiqueta_aviso):
		etiqueta_aviso.text = "[ %s: EN DESARROLLO — Disponible en una próxima actualización ]" % nombre_modo


func _on_boton_volver_pressed() -> void:
	if _saliendo:
		return
	_saliendo = true
	for btn: Button in [boton_volver, boton_liga, boton_brecha, boton_cambiar_oleada, boton_avanzar_check, boton_sumar_reintento, boton_reiniciar_oleada]:
		if is_instance_valid(btn):
			btn.disabled = true
	get_tree().change_scene_to_file(ESCENA_MENU)
