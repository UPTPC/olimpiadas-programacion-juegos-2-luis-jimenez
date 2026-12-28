extends Control

const ESCENA_CREDITOS: String = "res://scenes/creditos.tscn"
const RUTA_ICEBERG_SVG: String = "res://assets/final_corporativo_iceberg.svg"
const COMANDO_SELLO_TOTAL: String = "SELLO_OMEGA"

enum Fase {
	INTRO,
	SELLADO,
	REVELACION,
}

const COLOR_FONDO_PANEL: Color = Color("090d14")
const COLOR_AMBAR: Color = Color("f0b849")
const COLOR_AMBAR_HOVER: Color = Color("f7cc74")
const COLOR_AMBAR_PRESSED: Color = Color("d19a2e")
const COLOR_ROJO_APAGADO: Color = Color("c94a4a")
const COLOR_CIAN: Color = Color("3daee9")
const COLOR_CIAN_OSCURO: Color = Color("1b5c7a")
const COLOR_TEXTO_OSCURO: Color = Color("070a0f")

const LINEAS_INTRO: Array[String] = [
	"[color=#f0b849][b]>>> ELYSIUM GROUP · NODE-S7 // ENLACE EJECUTIVO ACTIVO[/b][/color]",
	"[color=#7e95a8]----------------------------------------------------------------[/color]",
	"[color=#3daee9][OK][/color] Directiva seleccionada: [b]BLINDAR Y SELLAR[/b].",
	"[color=#3daee9][OK][/color] Canal de respuesta cifrado abierto con el [color=#f0b849]Comité Ejecutivo[/color].",
	"[color=#c94a4a][AVISO][/color] Anomalía de difusión contenida antes del perímetro externo.",
	"[color=#f0b849][ORDEN][/color] Para consolidar la lealtad y autorizar la reasignación, ejecuta las [b]3 capas de contención[/b] sobre NODE-S7.",
	"[color=#7e95a8]----------------------------------------------------------------[/color]",
	"[color=#b8d7e8]Preparando terminal de sellado de emergencia...[/color]",
]

const NOMBRES_CAPAS: Array[String] = [
	"Purgar logs",
	"Cifrar núcleo",
	"Sellar expediente",
]

const LOGS_CAPAS: Array[Array] = [
	[
		"[color=#f0b849][CAPA 1/3][/color] Purgando trazas de auditoría y registros de intrusión en [b]NODE-S7[/b]...",
		"[color=#3daee9][OK][/color] 14,820 entradas de consola sobrescritas con ceros criptográficos.",
	],
	[
		"[color=#f0b849][CAPA 2/3][/color] Aplicando cifrado maestro de grado corporativo al núcleo Quimera...",
		"[color=#3daee9][OK][/color] Claves rotadas a estándar [b]OMEGA-AES-512[/b]. Acceso público revocado.",
	],
	[
		"[color=#f0b849][CAPA 3/3][/color] Sellando expediente clasificado y remitiendo acta al Comité Ejecutivo...",
		"[color=#c94a4a][SELLADO][/color] Firma corporativa validada. Sujeto anterior purgado del registro.",
	],
]

@onready var capa_grid: Control = %CapaGrid
@onready var badge_der: PanelContainer = %BadgeSuperiorDer
@onready var label_badge_der: Label = %LabelBadgeDer
@onready var marco_principal: PanelContainer = %MarcoPrincipal
@onready var etiqueta_titulo: Label = %EtiquetaTitulo
@onready var etiqueta_subtitulo: Label = %EtiquetaSubtitulo
@onready var separador_top: ColorRect = %SeparadorTop
@onready var boton_saltar: Button = %BotonSaltar

@onready var panel_intro: PanelContainer = %PanelFaseIntro
@onready var terminal_intro: RichTextLabel = %TerminalIntro
@onready var label_estado_intro: Label = %LabelEstadoIntro

@onready var panel_sellado: VBoxContainer = %PanelFaseSellado
@onready var barra_sellado: ProgressBar = %BarraSellado
@onready var label_porcentaje: Label = %LabelPorcentaje
@onready var log_sellado: RichTextLabel = %LogSellado
@onready var btn_capa_1: Button = %BtnCapa1
@onready var btn_capa_2: Button = %BtnCapa2
@onready var btn_capa_3: Button = %BtnCapa3
@onready var input_comando: LineEdit = %InputComando
@onready var btn_ejecutar_comando: Button = %BtnEjecutarComando

@onready var panel_revelacion: HBoxContainer = %PanelFaseRevelacion
@onready var iceberg_rect: TextureRect = %IcebergRect
@onready var texto_epilogo: RichTextLabel = %TextoEpilogo

@onready var fila_acciones: HBoxContainer = %FilaAcciones
@onready var boton_continuar: Button = %BotonContinuar
@onready var etiqueta_ayuda: Label = %EtiquetaAyuda
@onready var capa_transicion: ColorRect = %CapaTransicion

var _fase_actual: Fase = Fase.INTRO
var _capas_confirmadas: Array[bool] = [false, false, false]
var _transicion_en_curso: bool = false
var _intro_completada: bool = false
var _token_intro: int = 0
var _sellado_completo_en_curso: bool = false
var _botones_capas: Array[Button] = []


func _ready() -> void:
	_botones_capas = [btn_capa_1, btn_capa_2, btn_capa_3]

	capa_grid.draw.connect(_on_capa_grid_draw)
	boton_saltar.pressed.connect(_saltar_a_revelacion)
	boton_continuar.pressed.connect(_continuar_a_creditos)

	btn_capa_1.pressed.connect(func() -> void: _confirmar_capa(0))
	btn_capa_2.pressed.connect(func() -> void: _confirmar_capa(1))
	btn_capa_3.pressed.connect(func() -> void: _confirmar_capa(2))

	input_comando.text_submitted.connect(_procesar_comando)
	btn_ejecutar_comando.pressed.connect(func() -> void: _procesar_comando(input_comando.text))

	_aplicar_estilos_elysium()
	_cargar_textura_iceberg()

	# Fade-in suave
	if is_instance_valid(capa_transicion):
		capa_transicion.visible = true
		capa_transicion.modulate.a = 1.0
		var tween: Tween = create_tween()
		tween.tween_property(capa_transicion, "modulate:a", 0.0, 0.35).set_trans(Tween.TRANS_SINE)

	_iniciar_fase_intro()


func _cargar_textura_iceberg() -> void:
	if not is_instance_valid(iceberg_rect):
		return
	if ResourceLoader.exists(RUTA_ICEBERG_SVG, "Texture2D"):
		var tex: Resource = load(RUTA_ICEBERG_SVG)
		if tex is Texture2D:
			iceberg_rect.texture = tex as Texture2D
			return
	if FileAccess.file_exists(RUTA_ICEBERG_SVG):
		var bytes: PackedByteArray = FileAccess.get_file_as_bytes(RUTA_ICEBERG_SVG)
		if not bytes.is_empty():
			var img: Image = Image.new()
			var err: Error = img.load_svg_from_buffer(bytes, 2.0)
			if err == OK:
				iceberg_rect.texture = ImageTexture.create_from_image(img)


func _on_capa_grid_draw() -> void:
	var tam: Vector2 = capa_grid.size
	var color_grid: Color = Color(COLOR_CIAN_OSCURO.r, COLOR_CIAN_OSCURO.g, COLOR_CIAN_OSCURO.b, 0.14)
	var color_scan: Color = Color(COLOR_CIAN.r, COLOR_CIAN.g, COLOR_CIAN.b, 0.025)

	var paso: float = 48.0
	var x: float = 0.0
	while x < tam.x:
		capa_grid.draw_line(Vector2(x, 0.0), Vector2(x, tam.y), color_grid, 1.0)
		x += paso

	var y: float = 0.0
	while y < tam.y:
		capa_grid.draw_line(Vector2(0.0, y), Vector2(tam.x, y), color_grid, 1.0)
		y += paso

	var sy: float = 0.0
	while sy < tam.y:
		capa_grid.draw_line(Vector2(0.0, sy), Vector2(tam.x, sy), color_scan, 1.0)
		sy += 4.0


func _unhandled_input(event: InputEvent) -> void:
	if _transicion_en_curso:
		return
	if not (event is InputEventKey and event.pressed and not event.echo):
		return

	var tecla: InputEventKey = event as InputEventKey
	var foco_en_input: bool = is_instance_valid(input_comando) and input_comando.has_focus()

	match _fase_actual:
		Fase.INTRO:
			if tecla.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				get_viewport().set_input_as_handled()
				if not _intro_completada:
					_completar_intro_inmediata()
				else:
					_iniciar_fase_sellado()
		Fase.SELLADO:
			if foco_en_input:
				return
			match tecla.keycode:
				KEY_1, KEY_KP_1:
					get_viewport().set_input_as_handled()
					_confirmar_capa(0)
				KEY_2, KEY_KP_2:
					get_viewport().set_input_as_handled()
					_confirmar_capa(1)
				KEY_3, KEY_KP_3:
					get_viewport().set_input_as_handled()
					_confirmar_capa(2)
		Fase.REVELACION:
			if tecla.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				get_viewport().set_input_as_handled()
				_continuar_a_creditos()


func _iniciar_fase_intro() -> void:
	_fase_actual = Fase.INTRO
	_intro_completada = false
	_token_intro += 1
	var token_local: int = _token_intro

	panel_intro.visible = true
	panel_sellado.visible = false
	panel_revelacion.visible = false
	fila_acciones.visible = false
	boton_saltar.visible = true

	etiqueta_titulo.text = "PROTOCOLO DE SELLADO CORPORATIVO"
	etiqueta_subtitulo.text = "ENLACE SEGURO CON EL COMITÉ EJECUTIVO // ELYSIUM GROUP · NODE-S7"
	label_badge_der.text = "DIRECTIVA: BLINDAR Y SELLAR"
	etiqueta_ayuda.text = "ENTER / SPACE · Avanzar secuencia   |   [ SALTAR ] · Ir a revelación"
	label_estado_intro.text = ">>> TRANSMITIENDO CONFIRMACIÓN DE SELLADO AL COMITÉ..."

	terminal_intro.clear()

	for linea in LINEAS_INTRO:
		if token_local != _token_intro or _fase_actual != Fase.INTRO:
			return
		terminal_intro.append_text(linea + "\n")
		await get_tree().create_timer(0.32).timeout

	if token_local != _token_intro or _fase_actual != Fase.INTRO:
		return

	_intro_completada = true
	label_estado_intro.text = ">>> ENLACE ESTABLECIDO. INICIANDO SECUENCIA DE CONTENCIÓN..."
	await get_tree().create_timer(0.9).timeout

	if token_local != _token_intro or _fase_actual != Fase.INTRO:
		return

	_iniciar_fase_sellado()


func _completar_intro_inmediata() -> void:
	_token_intro += 1
	_intro_completada = true
	terminal_intro.clear()
	for linea in LINEAS_INTRO:
		terminal_intro.append_text(linea + "\n")
	label_estado_intro.text = ">>> ENLACE ESTABLECIDO. PULSA ENTER O SPACE PARA CONTINUAR."


func _iniciar_fase_sellado() -> void:
	if _fase_actual == Fase.SELLADO:
		return
	_token_intro += 1
	_fase_actual = Fase.SELLADO
	_sellado_completo_en_curso = false

	panel_intro.visible = false
	panel_sellado.visible = true
	panel_revelacion.visible = false
	fila_acciones.visible = false
	boton_saltar.visible = true

	etiqueta_titulo.text = "CONTENCIÓN DE CAPAS // NODE-S7"
	etiqueta_subtitulo.text = "CONFIRMA LAS 3 CAPAS O EJECUTA SELLO_OMEGA EN LA CONSOLA"
	label_badge_der.text = "FASE 2: SELLADO ACTIVO"
	etiqueta_ayuda.text = "Teclas [1] [2] [3] o botones · Escribe SELLO_OMEGA para sellado total · [ SALTAR ]"

	log_sellado.clear()
	log_sellado.append_text("[color=#f0b849]>>> TERMINAL DE CONTENCIÓN LISTO[/color]\n")
	log_sellado.append_text("[color=#7e95a8]Selecciona cada capa de protocolo para sellar la brecha en NODE-S7:[/color]\n")
	log_sellado.append_text("[color=#5e7c90]  • [1] Purgar logs   • [2] Cifrar núcleo   • [3] Sellar expediente[/color]\n")
	log_sellado.append_text("[color=#3daee9]  • Atajo ejecutivo: escribe [b]SELLO_OMEGA[/b] para confirmar las 3 capas.[/color]\n\n")

	_actualizar_progreso_sellado(false)
	input_comando.clear()
	if not _capas_confirmadas[0]:
		btn_capa_1.grab_focus()


func _confirmar_capa(indice: int) -> void:
	if _fase_actual != Fase.SELLADO or _sellado_completo_en_curso:
		return
	if indice < 0 or indice >= _capas_confirmadas.size():
		return
	if _capas_confirmadas[indice]:
		return

	_capas_confirmadas[indice] = true

	var btn: Button = _botones_capas[indice]
	btn.disabled = true
	btn.text = "[✓] %s" % NOMBRES_CAPAS[indice].to_upper()
	_aplicar_estilo_boton_capa_confirmada(btn)

	for linea in LOGS_CAPAS[indice]:
		log_sellado.append_text(str(linea) + "\n")

	_actualizar_progreso_sellado(true)

	if _contar_capas_confirmadas() == 3:
		_finalizar_sellado_y_revelar()


func _procesar_comando(texto_bruto: String) -> void:
	if _fase_actual != Fase.SELLADO or _sellado_completo_en_curso:
		return

	var cmd: String = texto_bruto.strip_edges()
	input_comando.clear()
	if cmd.is_empty():
		return

	log_sellado.append_text("[color=#85d3f5]> %s[/color]\n" % cmd)

	if cmd.to_upper() == COMANDO_SELLO_TOTAL:
		log_sellado.append_text("[color=#f0b849][b][OVERRIDE] SELLO_OMEGA aceptado. Ejecutando sellado simultáneo...[/b][/color]\n")
		for i in range(3):
			if not _capas_confirmadas[i]:
				_capas_confirmadas[i] = true
				var btn: Button = _botones_capas[i]
				btn.disabled = true
				btn.text = "[✓] %s" % NOMBRES_CAPAS[i].to_upper()
				_aplicar_estilo_boton_capa_confirmada(btn)
				for linea in LOGS_CAPAS[i]:
					log_sellado.append_text(str(linea) + "\n")
		_actualizar_progreso_sellado(true)
		_finalizar_sellado_y_revelar()
	else:
		log_sellado.append_text("[color=#c94a4a][ERROR][/color] Comando no reconocido. Usa los botones [1]-[3] o escribe [b]SELLO_OMEGA[/b].\n")


func _contar_capas_confirmadas() -> int:
	var total: int = 0
	for ok in _capas_confirmadas:
		if ok:
			total += 1
	return total


func _actualizar_progreso_sellado(animar: bool) -> void:
	var hechas: int = _contar_capas_confirmadas()
	var objetivo: float = roundf((float(hechas) / 3.0) * 100.0)
	if animar:
		var tween: Tween = create_tween()
		tween.tween_property(barra_sellado, "value", objetivo, 0.25).set_trans(Tween.TRANS_SINE)
	else:
		barra_sellado.value = objetivo
	label_porcentaje.text = "%d%% (%d/3)" % [int(objetivo), hechas]


func _finalizar_sellado_y_revelar() -> void:
	if _sellado_completo_en_curso:
		return
	_sellado_completo_en_curso = true
	input_comando.editable = false
	btn_ejecutar_comando.disabled = true

	log_sellado.append_text("\n[color=#f0b849][b]>>> SELLADO 100% COMPLETADO. AUTORIZACIÓN NIVEL 10 RECIBIDA.[/b][/color]\n")
	await get_tree().create_timer(0.85).timeout

	if _fase_actual == Fase.SELLADO:
		_mostrar_fase_revelacion()


func _saltar_a_revelacion() -> void:
	if _fase_actual == Fase.REVELACION or _transicion_en_curso:
		return
	_token_intro += 1
	_sellado_completo_en_curso = true
	_mostrar_fase_revelacion()


func _mostrar_fase_revelacion() -> void:
	_fase_actual = Fase.REVELACION

	panel_intro.visible = false
	panel_sellado.visible = false
	panel_revelacion.visible = true
	fila_acciones.visible = true
	boton_saltar.visible = false

	etiqueta_titulo.text = "SECTOR OMEGA // ACCESO EJECUTIVO NIVEL 10"
	etiqueta_subtitulo.text = "PROTOCOLO PROMETEO // PROJECT MORPHEUS"
	label_badge_der.text = "ACCESO: OMEGA-10"
	etiqueta_ayuda.text = "ENTER / SPACE · Continuar a créditos"

	badge_der.add_theme_stylebox_override("panel", _crear_stylebox(
		Color(0.086, 0.047, 0.055, 0.94),
		Color(COLOR_ROJO_APAGADO.r, COLOR_ROJO_APAGADO.g, COLOR_ROJO_APAGADO.b, 0.72),
		1, 6, 12, 5
	))
	label_badge_der.add_theme_color_override("font_color", COLOR_ROJO_APAGADO)

	texto_epilogo.clear()
	var epilogo_bbcode: String = """[color=#f0b849][b]>>> [ ELYSIUM GROUP ] SECTOR OMEGA[/b][/color]
[color=#c94a4a]ACCESO EJECUTIVO NIVEL 10 · AUTORIZACIÓN CONFIRMADA[/color]

[color=#3daee9][b]PROTOCOLO PROMETEO // PROJECT MORPHEUS[/b][/color]
[color=#7e95a8]--------------------------------------------[/color]

[color=#e6edf3][i]"Elysium Group: Esto es solo la punta del iceberg."[/i][/color]

[color=#b8d7e8]Lo que creías contener en [b]Proyecto Quimera[/b] era apenas la superficie visible de una infraestructura enterrada bajo cuatro capas de silencio corporativo.[/color]

[color=#f0b849][b]INFORME DE REASIGNACIÓN:[/b][/color]
[color=#c9d1d9]• El sujeto anterior ha sido purgado de la red.[/color]
[color=#c9d1d9]• Expediente de incidentes en NODE-S7 sellado de forma permanente.[/color]
[color=#3daee9]• [b]NUEVO ROL ASIGNADO:[/b] Encargado Titular del Proyecto Morfeo.[/color]

[color=#c94a4a][b]>>> INICIALIZANDO SECUENCIA DE CONTROL COGNITIVO... <<<[/b][/color]"""
	texto_epilogo.append_text(epilogo_bbcode)

	# Entrada visual sutil para la revelación
	iceberg_rect.modulate.a = 0.0
	texto_epilogo.modulate.a = 0.0
	var tween_rev: Tween = create_tween().set_parallel(true)
	tween_rev.tween_property(iceberg_rect, "modulate:a", 1.0, 0.55).set_trans(Tween.TRANS_SINE)
	tween_rev.tween_property(texto_epilogo, "modulate:a", 1.0, 0.55).set_trans(Tween.TRANS_SINE).set_delay(0.15)

	boton_continuar.grab_focus()


func _continuar_a_creditos() -> void:
	if _transicion_en_curso:
		return
	_transicion_en_curso = true
	boton_continuar.disabled = true

	if is_instance_valid(capa_transicion):
		var tween: Tween = create_tween()
		tween.tween_property(capa_transicion, "modulate:a", 1.0, 0.30).set_trans(Tween.TRANS_SINE)
		await tween.finished

	get_tree().set_meta("creditos_tipo_final", "corporativo")
	get_tree().change_scene_to_file(ESCENA_CREDITOS)


func _crear_stylebox(bg: Color, border: Color, borde_px: int = 1, radio: int = 6, pad_x: int = 14, pad_y: int = 7) -> StyleBoxFlat:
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


func _aplicar_estilos_elysium() -> void:
	# Botón saltar (secundario discreto)
	boton_saltar.add_theme_stylebox_override("normal", _crear_stylebox(Color(0.055, 0.082, 0.118, 0.92), Color(COLOR_CIAN.r, COLOR_CIAN.g, COLOR_CIAN.b, 0.42), 1, 5, 12, 6))
	boton_saltar.add_theme_stylebox_override("hover", _crear_stylebox(Color(0.09, 0.14, 0.20, 0.95), COLOR_AMBAR, 1, 5, 12, 6))
	boton_saltar.add_theme_stylebox_override("pressed", _crear_stylebox(Color(0.04, 0.06, 0.09, 1.0), COLOR_AMBAR, 1, 5, 12, 6))
	boton_saltar.add_theme_stylebox_override("focus", _crear_stylebox(Color(0.09, 0.14, 0.20, 0.95), COLOR_AMBAR, 1, 5, 12, 6))
	boton_saltar.add_theme_color_override("font_color", COLOR_CIAN)
	boton_saltar.add_theme_color_override("font_hover_color", COLOR_AMBAR)

	# Botones de capas de sellado
	for btn in _botones_capas:
		btn.add_theme_stylebox_override("normal", _crear_stylebox(Color(0.045, 0.075, 0.11, 0.95), Color(COLOR_AMBAR.r, COLOR_AMBAR.g, COLOR_AMBAR.b, 0.55), 1, 6, 12, 8))
		btn.add_theme_stylebox_override("hover", _crear_stylebox(Color(0.11, 0.095, 0.055, 0.98), COLOR_AMBAR_HOVER, 1, 6, 12, 8))
		btn.add_theme_stylebox_override("pressed", _crear_stylebox(Color(0.16, 0.125, 0.055, 1.0), COLOR_AMBAR, 1, 6, 12, 8))
		btn.add_theme_stylebox_override("focus", _crear_stylebox(Color(0.11, 0.095, 0.055, 0.98), COLOR_AMBAR_HOVER, 1, 6, 12, 8))
		btn.add_theme_color_override("font_color", COLOR_AMBAR)
		btn.add_theme_color_override("font_hover_color", COLOR_AMBAR_HOVER)
		btn.add_theme_color_override("font_focus_color", COLOR_AMBAR_HOVER)

	# Botón ejecutar comando
	btn_ejecutar_comando.add_theme_stylebox_override("normal", _crear_stylebox(Color(0.055, 0.10, 0.145, 0.95), Color(COLOR_CIAN.r, COLOR_CIAN.g, COLOR_CIAN.b, 0.58), 1, 5, 12, 6))
	btn_ejecutar_comando.add_theme_stylebox_override("hover", _crear_stylebox(Color(0.085, 0.16, 0.22, 0.98), COLOR_CIAN, 1, 5, 12, 6))
	btn_ejecutar_comando.add_theme_stylebox_override("pressed", _crear_stylebox(Color(0.04, 0.08, 0.12, 1.0), COLOR_CIAN, 1, 5, 12, 6))
	btn_ejecutar_comando.add_theme_stylebox_override("focus", _crear_stylebox(Color(0.085, 0.16, 0.22, 0.98), COLOR_CIAN, 1, 5, 12, 6))
	btn_ejecutar_comando.add_theme_color_override("font_color", COLOR_CIAN)

	# Botón primario continuar a créditos
	var sb_norm: StyleBoxFlat = _crear_stylebox(COLOR_AMBAR, COLOR_AMBAR, 0, 6, 20, 8)
	sb_norm.shadow_color = Color(COLOR_AMBAR.r, COLOR_AMBAR.g, COLOR_AMBAR.b, 0.24)
	sb_norm.shadow_size = 8
	var sb_hov: StyleBoxFlat = _crear_stylebox(COLOR_AMBAR_HOVER, COLOR_AMBAR_HOVER, 0, 6, 20, 8)
	sb_hov.shadow_color = Color(COLOR_AMBAR.r, COLOR_AMBAR.g, COLOR_AMBAR.b, 0.36)
	sb_hov.shadow_size = 10
	boton_continuar.add_theme_stylebox_override("normal", sb_norm)
	boton_continuar.add_theme_stylebox_override("hover", sb_hov)
	boton_continuar.add_theme_stylebox_override("pressed", _crear_stylebox(COLOR_AMBAR_PRESSED, COLOR_AMBAR_HOVER, 0, 6, 20, 8))
	boton_continuar.add_theme_stylebox_override("focus", sb_hov)
	boton_continuar.add_theme_stylebox_override("disabled", _crear_stylebox(Color("2d3748"), Color("2d3748"), 0, 6, 20, 8))
	boton_continuar.add_theme_color_override("font_color", COLOR_TEXTO_OSCURO)
	boton_continuar.add_theme_color_override("font_hover_color", COLOR_TEXTO_OSCURO)
	boton_continuar.add_theme_color_override("font_focus_color", COLOR_TEXTO_OSCURO)
	boton_continuar.add_theme_color_override("font_disabled_color", Color("8b949e"))


func _aplicar_estilo_boton_capa_confirmada(btn: Button) -> void:
	var sb_done: StyleBoxFlat = _crear_stylebox(Color(0.055, 0.095, 0.115, 0.92), Color(COLOR_CIAN.r, COLOR_CIAN.g, COLOR_CIAN.b, 0.55), 1, 6, 12, 8)
	btn.add_theme_stylebox_override("disabled", sb_done)
	btn.add_theme_color_override("font_disabled_color", COLOR_CIAN)
