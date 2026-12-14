extends Control

const ESCENA_SELECTOR_INCIDENTES: String = "res://scenes/selector_incidentes.tscn"
const IncidenteHospitalFSScript = preload("res://scripts/incidente_hospital_fs.gd")

const COLOR_FONDO_OS: Color = Color(0.048, 0.072, 0.105, 1.0)
const COLOR_BARRA_TOP: Color = Color(0.062, 0.095, 0.138, 0.98)
const COLOR_PANEL: Color = Color(0.078, 0.118, 0.168, 0.97)
const COLOR_SUPERFICIE_INTERNA: Color = Color(0.036, 0.056, 0.084, 0.98)
const COLOR_PANEL_BORDE: Color = Color(0.16, 0.34, 0.46, 0.78)
const COLOR_CABECERA: Color = Color(0.092, 0.168, 0.235, 1.0)
const COLOR_CABECERA_HOVER: Color = Color(0.125, 0.228, 0.315, 1.0)
const COLOR_BOTON: Color = Color(0.102, 0.175, 0.245, 0.96)
const COLOR_BOTON_HOVER: Color = Color(0.145, 0.255, 0.355, 0.98)
const COLOR_TEXTO_PRINCIPAL: Color = Color(0.89, 0.94, 0.98, 1.0)
const COLOR_TEXTO_SECUNDARIO: Color = Color(0.60, 0.74, 0.84, 1.0)
const COLOR_CIAN: Color = Color(0.38, 0.84, 0.98, 1.0)
const COLOR_AZUL_EXP: Color = Color(0.42, 0.68, 0.95, 1.0)
const COLOR_ESMERALDA: Color = Color(0.24, 0.85, 0.62, 1.0)
const COLOR_AMBAR: Color = Color(0.96, 0.72, 0.26, 1.0)
const COLOR_ERROR: Color = Color(0.98, 0.46, 0.44, 1.0)

@onready var audio_sfx: AudioStreamPlayer = %AudioSFX

var _fs: IncidenteHospitalFSScript = IncidenteHospitalFSScript.new()
var _sfx_tecleo: AudioStream = null
var _sfx_exito: AudioStream = null
var _sfx_error: AudioStream = null
var _sfx_correo: AudioStream = null

var _ventanas: Dictionary = {}
var _historial_comandos: Array[String] = []
var _indice_historial: int = 0
var _ruta_explorador: String = IncidenteHospitalFSScript.RUTA_HOME
var _mostrar_ocultos_explorador: bool = false
var _transicion_en_curso: bool = false

var _panel_estado_barra: PanelContainer = null
var _etiqueta_estado_barra: Label = null
var _etiqueta_ruta_visor: Label = null
var _texto_visor: RichTextLabel = null
var _etiqueta_ruta_explorador: Label = null
var _boton_ocultos_explorador: Button = null
var _lista_explorador: VBoxContainer = null
var _salida_terminal: RichTextLabel = null
var _prompt_terminal: Label = null
var _entrada_terminal: LineEdit = null
var _etiqueta_estado_bloqueo: Label = null
var _entrada_token: LineEdit = null
var _boton_validar_token: Button = null
var _panel_intro: Control = null
var _panel_exito: Control = null


func _ready() -> void:
	_cargar_audio()
	_construir_interfaz()
	_actualizar_explorador()
	_abrir_archivo_en_visor(IncidenteHospitalFSScript.RUTA_LISTA_COMANDOS, false)
	_imprimir_bienvenida_terminal()


func _cargar_audio() -> void:
	var gestor_musica: Node = get_node_or_null("/root/GestorMusica")
	if gestor_musica != null and gestor_musica.has_method("reproducir_musica"):
		gestor_musica.reproducir_musica("terminal")
	_sfx_tecleo = load("res://assets/audio/sfx/tecleo.wav") as AudioStream
	_sfx_exito = load("res://assets/audio/sfx/exito.wav") as AudioStream
	_sfx_error = load("res://assets/audio/sfx/error.wav") as AudioStream
	_sfx_correo = load("res://assets/audio/sfx/correo.wav") as AudioStream


func _reproducir_sfx(tipo: String) -> void:
	if not is_instance_valid(audio_sfx):
		return
	var stream: AudioStream = null
	match tipo:
		"tecleo":
			stream = _sfx_tecleo
		"exito":
			stream = _sfx_exito
		"error":
			stream = _sfx_error
		"correo":
			stream = _sfx_correo
	if stream != null:
		audio_sfx.stream = stream
		audio_sfx.play()


func _crear_stylebox(
	bg: Color,
	border: Color,
	borde_px: int = 1,
	radio: int = 6,
	pad_x: int = 10,
	pad_y: int = 6,
	sombra: bool = false
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(borde_px)
	sb.set_corner_radius_all(radio)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	if sombra:
		sb.shadow_color = Color(0.0, 0.0, 0.0, 0.28)
		sb.shadow_size = 6
		sb.shadow_offset = Vector2(0, 2)
	return sb


func _crear_stylebox_cabecera(bg: Color, acento: Color, expandida: bool) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = acento
	sb.border_width_left = 4
	sb.border_width_top = 0
	sb.border_width_right = 0
	sb.border_width_bottom = 1 if expandida else 0
	sb.corner_radius_top_left = 7
	sb.corner_radius_top_right = 7
	sb.corner_radius_bottom_left = 0 if expandida else 7
	sb.corner_radius_bottom_right = 0 if expandida else 7
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb


func _crear_stylebox_chip(bg: Color, acento: Color) -> StyleBoxFlat:
	var sb: StyleBoxFlat = _crear_stylebox(bg, acento, 1, 5, 10, 4)
	sb.border_width_left = 3
	return sb


func _estilizar_chip(boton: Button, acento: Color) -> void:
	boton.add_theme_stylebox_override("normal", _crear_stylebox_chip(COLOR_BOTON, acento))
	boton.add_theme_stylebox_override("hover", _crear_stylebox_chip(COLOR_BOTON_HOVER, COLOR_CIAN))
	boton.add_theme_stylebox_override("pressed", _crear_stylebox_chip(COLOR_CABECERA_HOVER, COLOR_ESMERALDA))
	boton.add_theme_stylebox_override("focus", _crear_stylebox_chip(COLOR_BOTON_HOVER, COLOR_CIAN))
	boton.add_theme_font_size_override("font_size", 12)
	boton.add_theme_color_override("font_color", COLOR_TEXTO_PRINCIPAL)
	boton.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))


func _estilizar_fila_explorador(boton: Button, es_carpeta: bool) -> void:
	var borde_izq: Color = COLOR_AZUL_EXP if es_carpeta else Color(0.24, 0.36, 0.46, 0.70)
	var bg_norm: Color = Color(0.06, 0.095, 0.14, 0.75)
	var bg_hov: Color = Color(0.11, 0.19, 0.27, 0.95)
	var sb_norm: StyleBoxFlat = _crear_stylebox(bg_norm, borde_izq, 0, 4, 10, 4)
	sb_norm.border_width_left = 2
	var sb_hov: StyleBoxFlat = _crear_stylebox(bg_hov, COLOR_CIAN, 0, 4, 10, 4)
	sb_hov.border_width_left = 3
	boton.add_theme_stylebox_override("normal", sb_norm)
	boton.add_theme_stylebox_override("hover", sb_hov)
	boton.add_theme_stylebox_override("pressed", sb_hov)
	boton.add_theme_stylebox_override("focus", sb_hov)
	boton.add_theme_font_size_override("font_size", 12)
	boton.add_theme_color_override("font_color", COLOR_CIAN if es_carpeta else COLOR_TEXTO_PRINCIPAL)
	boton.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))


func _estilizar_boton(boton: Button, acento: Color = COLOR_PANEL_BORDE, tam_fuente: int = 12) -> void:
	boton.add_theme_stylebox_override("normal", _crear_stylebox(COLOR_BOTON, acento, 1, 5, 10, 5))
	boton.add_theme_stylebox_override("hover", _crear_stylebox(COLOR_BOTON_HOVER, COLOR_CIAN, 1, 5, 10, 5))
	boton.add_theme_stylebox_override("pressed", _crear_stylebox(COLOR_CABECERA_HOVER, COLOR_ESMERALDA, 2, 5, 10, 5))
	boton.add_theme_stylebox_override("focus", _crear_stylebox(COLOR_BOTON_HOVER, COLOR_CIAN, 2, 5, 10, 5))
	boton.add_theme_stylebox_override("disabled", _crear_stylebox(Color(0.06, 0.09, 0.13, 0.65), Color(0.16, 0.26, 0.34, 0.45), 1, 5, 10, 5))
	boton.add_theme_font_size_override("font_size", tam_fuente)
	boton.add_theme_color_override("font_color", COLOR_TEXTO_PRINCIPAL)
	boton.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
	boton.add_theme_color_override("font_disabled_color", Color(0.45, 0.56, 0.64, 0.75))


func _estilizar_line_edit(campo: LineEdit, tam_fuente: int = 12) -> void:
	campo.add_theme_stylebox_override("normal", _crear_stylebox(COLOR_SUPERFICIE_INTERNA, COLOR_PANEL_BORDE, 1, 4, 8, 5))
	campo.add_theme_stylebox_override("focus", _crear_stylebox(Color(0.045, 0.075, 0.115, 1.0), COLOR_CIAN, 2, 4, 8, 5))
	campo.add_theme_font_size_override("font_size", tam_fuente)
	campo.add_theme_color_override("font_color", COLOR_TEXTO_PRINCIPAL)
	campo.add_theme_color_override("font_placeholder_color", COLOR_TEXTO_SECUNDARIO)


func _construir_interfaz() -> void:
	var fondo: ColorRect = ColorRect.new()
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.color = COLOR_FONDO_OS
	add_child(fondo)

	var margen: MarginContainer = MarginContainer.new()
	margen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margen.add_theme_constant_override("margin_left", 14)
	margen.add_theme_constant_override("margin_top", 10)
	margen.add_theme_constant_override("margin_right", 14)
	margen.add_theme_constant_override("margin_bottom", 10)
	add_child(margen)

	var raiz_vbox: VBoxContainer = VBoxContainer.new()
	raiz_vbox.add_theme_constant_override("separation", 8)
	margen.add_child(raiz_vbox)

	raiz_vbox.add_child(_construir_barra_superior())
	raiz_vbox.add_child(_construir_barra_escritorio())

	var area_ventanas: HBoxContainer = HBoxContainer.new()
	area_ventanas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	area_ventanas.add_theme_constant_override("separation", 10)
	raiz_vbox.add_child(area_ventanas)

	var col_izq: VBoxContainer = VBoxContainer.new()
	col_izq.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col_izq.size_flags_stretch_ratio = 0.94
	col_izq.add_theme_constant_override("separation", 10)
	area_ventanas.add_child(col_izq)

	var col_der: VBoxContainer = VBoxContainer.new()
	col_der.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col_der.size_flags_stretch_ratio = 1.06
	col_der.add_theme_constant_override("separation", 10)
	area_ventanas.add_child(col_der)

	_construir_ventana_visor(col_izq)
	_construir_ventana_explorador(col_izq)
	_construir_ventana_terminal(col_der)
	_construir_ventana_bloqueo(col_der)

	_construir_overlay_intro()
	_construir_overlay_exito()


func _construir_barra_superior() -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	var sb_barra: StyleBoxFlat = _crear_stylebox(COLOR_BARRA_TOP, COLOR_PANEL_BORDE, 1, 7, 14, 7, true)
	sb_barra.border_width_bottom = 2
	panel.add_theme_stylebox_override("panel", sb_barra)

	var hbox: HBoxContainer = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	panel.add_child(hbox)

	var marca: Label = Label.new()
	marca.text = "[+] MED-OS 4.2"
	marca.add_theme_font_size_override("font_size", 14)
	marca.add_theme_color_override("font_color", COLOR_CIAN)
	hbox.add_child(marca)

	var subtitulo: Label = Label.new()
	subtitulo.text = "Hospital San Lucas — Estación UCI-04"
	subtitulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	subtitulo.add_theme_font_size_override("font_size", 12)
	subtitulo.add_theme_color_override("font_color", COLOR_TEXTO_SECUNDARIO)
	hbox.add_child(subtitulo)

	_panel_estado_barra = PanelContainer.new()
	_panel_estado_barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_panel_estado_barra.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.22, 0.16, 0.05, 0.92), COLOR_AMBAR, 1, 10, 10, 3))
	hbox.add_child(_panel_estado_barra)

	_etiqueta_estado_barra = Label.new()
	_etiqueta_estado_barra.text = "● EQUIPO BLOQUEADO"
	_etiqueta_estado_barra.add_theme_font_size_override("font_size", 11)
	_etiqueta_estado_barra.add_theme_color_override("font_color", COLOR_AMBAR)
	_panel_estado_barra.add_child(_etiqueta_estado_barra)

	var btn_volver: Button = Button.new()
	btn_volver.text = "VOLVER A INCIDENTES"
	_estilizar_boton(btn_volver, COLOR_PANEL_BORDE, 12)
	btn_volver.pressed.connect(_on_volver_incidentes_pressed)
	hbox.add_child(btn_volver)
	return panel


func _construir_barra_escritorio() -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.058, 0.092, 0.135, 0.94), Color(0.14, 0.28, 0.38, 0.65), 1, 6, 12, 5))

	var fila: HFlowContainer = HFlowContainer.new()
	fila.add_theme_constant_override("h_separation", 8)
	fila.add_theme_constant_override("v_separation", 5)
	panel.add_child(fila)

	var etiqueta: Label = Label.new()
	etiqueta.text = "ESCRITORIO"
	etiqueta.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	etiqueta.add_theme_font_size_override("font_size", 11)
	etiqueta.add_theme_color_override("font_color", COLOR_TEXTO_SECUNDARIO)
	fila.add_child(etiqueta)

	var btn_comandos: Button = Button.new()
	btn_comandos.text = "lista_comandos.txt"
	_estilizar_chip(btn_comandos, COLOR_CIAN)
	btn_comandos.pressed.connect(func() -> void:
		_reproducir_sfx("tecleo")
		_abrir_archivo_en_visor(IncidenteHospitalFSScript.RUTA_LISTA_COMANDOS, true)
	)
	fila.add_child(btn_comandos)

	var btn_aviso: Button = Button.new()
	btn_aviso.text = "aviso_bloqueo.txt"
	_estilizar_chip(btn_aviso, COLOR_AMBAR)
	btn_aviso.pressed.connect(func() -> void:
		_reproducir_sfx("tecleo")
		_abrir_archivo_en_visor(IncidenteHospitalFSScript.RUTA_ESCRITORIO + "/aviso_bloqueo.txt", true)
	)
	fila.add_child(btn_aviso)

	var btn_papelera: Button = Button.new()
	btn_papelera.text = "papelera/"
	_estilizar_chip(btn_papelera, COLOR_AZUL_EXP)
	btn_papelera.pressed.connect(func() -> void:
		_reproducir_sfx("tecleo")
		_ruta_explorador = IncidenteHospitalFSScript.RUTA_PAPELERA
		_actualizar_explorador()
		_establecer_ventana_expandida("explorador", true)
	)
	fila.add_child(btn_papelera)

	var btn_terminal: Button = Button.new()
	btn_terminal.text = "Terminal"
	_estilizar_chip(btn_terminal, COLOR_ESMERALDA)
	btn_terminal.pressed.connect(func() -> void:
		_reproducir_sfx("tecleo")
		_establecer_ventana_expandida("terminal", true)
		if is_instance_valid(_entrada_terminal):
			_entrada_terminal.grab_focus()
	)
	fila.add_child(btn_terminal)

	var btn_token: Button = Button.new()
	btn_token.text = "Validar token"
	_estilizar_chip(btn_token, COLOR_AMBAR)
	btn_token.pressed.connect(func() -> void:
		_reproducir_sfx("tecleo")
		_establecer_ventana_expandida("bloqueo", true)
		if is_instance_valid(_entrada_token):
			_entrada_token.grab_focus()
	)
	fila.add_child(btn_token)
	return panel


func _crear_ventana_colapsable(
	padre: VBoxContainer,
	id: String,
	titulo_texto: String,
	acento: Color,
	expandida_inicial: bool = true,
	stretch: float = 1.0,
	expandir_vertical: bool = true
) -> VBoxContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_stretch_ratio = stretch
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL if (expandida_inicial and expandir_vertical) else Control.SIZE_SHRINK_BEGIN
	panel.add_theme_stylebox_override("panel", _crear_stylebox(COLOR_PANEL, COLOR_PANEL_BORDE, 1, 7, 0, 0, true))
	padre.add_child(panel)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 0)
	panel.add_child(vbox)

	var barra: Button = Button.new()
	barra.alignment = HORIZONTAL_ALIGNMENT_LEFT
	barra.tooltip_text = "Pulsa para encoger o expandir esta ventana"
	barra.add_theme_font_size_override("font_size", 12)
	barra.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
	vbox.add_child(barra)

	var cuerpo_margen: MarginContainer = MarginContainer.new()
	cuerpo_margen.visible = expandida_inicial
	cuerpo_margen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cuerpo_margen.add_theme_constant_override("margin_left", 10)
	cuerpo_margen.add_theme_constant_override("margin_top", 8)
	cuerpo_margen.add_theme_constant_override("margin_right", 10)
	cuerpo_margen.add_theme_constant_override("margin_bottom", 10)
	vbox.add_child(cuerpo_margen)

	var contenido: VBoxContainer = VBoxContainer.new()
	contenido.size_flags_vertical = Control.SIZE_EXPAND_FILL
	contenido.add_theme_constant_override("separation", 6)
	cuerpo_margen.add_child(contenido)

	_ventanas[id] = {
		"panel": panel,
		"barra": barra,
		"cuerpo": cuerpo_margen,
		"titulo": titulo_texto,
		"acento": acento,
		"expandida": expandida_inicial,
		"stretch": stretch,
		"expandir_vertical": expandir_vertical,
	}
	_actualizar_cabecera_ventana(id)
	barra.pressed.connect(_on_barra_ventana_pressed.bind(id))
	return contenido


func _actualizar_cabecera_ventana(id: String) -> void:
	if not _ventanas.has(id):
		return
	var info: Dictionary = _ventanas[id]
	var expandida: bool = bool(info["expandida"])
	var barra: Button = info["barra"]
	var titulo_texto: String = str(info["titulo"])
	var acento: Color = info["acento"]
	barra.text = "%s  %s" % ["[-]" if expandida else "[+]", titulo_texto]
	barra.add_theme_color_override("font_color", acento)
	barra.add_theme_stylebox_override("normal", _crear_stylebox_cabecera(COLOR_CABECERA, acento, expandida))
	barra.add_theme_stylebox_override("hover", _crear_stylebox_cabecera(COLOR_CABECERA_HOVER, COLOR_CIAN, expandida))
	barra.add_theme_stylebox_override("pressed", _crear_stylebox_cabecera(COLOR_CABECERA_HOVER, COLOR_ESMERALDA, expandida))
	barra.add_theme_stylebox_override("focus", _crear_stylebox_cabecera(COLOR_CABECERA_HOVER, COLOR_CIAN, expandida))


func _establecer_ventana_expandida(id: String, expandida: bool) -> void:
	if not _ventanas.has(id):
		return
	var info: Dictionary = _ventanas[id]
	info["expandida"] = expandida
	var panel: PanelContainer = info["panel"]
	var cuerpo: Control = info["cuerpo"]
	var expandir_vertical: bool = bool(info["expandir_vertical"])
	cuerpo.visible = expandida
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL if (expandida and expandir_vertical) else Control.SIZE_SHRINK_BEGIN
	_actualizar_cabecera_ventana(id)


func _on_barra_ventana_pressed(id: String) -> void:
	if not _ventanas.has(id):
		return
	var info: Dictionary = _ventanas[id]
	_establecer_ventana_expandida(id, not bool(info["expandida"]))
	_reproducir_sfx("tecleo")


func _construir_ventana_visor(col_izq: VBoxContainer) -> void:
	var cont: VBoxContainer = _crear_ventana_colapsable(col_izq, "visor", "VISOR DE ARCHIVOS", COLOR_CIAN, true, 1.25, true)

	_etiqueta_ruta_visor = Label.new()
	_etiqueta_ruta_visor.text = "~/escritorio/lista_comandos.txt"
	_etiqueta_ruta_visor.add_theme_font_size_override("font_size", 11)
	_etiqueta_ruta_visor.add_theme_color_override("font_color", COLOR_TEXTO_SECUNDARIO)
	cont.add_child(_etiqueta_ruta_visor)

	_texto_visor = RichTextLabel.new()
	_texto_visor.bbcode_enabled = false
	_texto_visor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_texto_visor.selection_enabled = true
	_texto_visor.scroll_active = true
	_texto_visor.add_theme_stylebox_override("normal", _crear_stylebox(COLOR_SUPERFICIE_INTERNA, Color(0.13, 0.27, 0.37, 0.72), 1, 5, 10, 8))
	_texto_visor.add_theme_font_size_override("normal_font_size", 12)
	_texto_visor.add_theme_color_override("default_color", COLOR_TEXTO_PRINCIPAL)
	_texto_visor.add_theme_constant_override("line_separation", 3)
	cont.add_child(_texto_visor)


func _construir_ventana_explorador(col_izq: VBoxContainer) -> void:
	var cont: VBoxContainer = _crear_ventana_colapsable(col_izq, "explorador", "EXPLORADOR Y PAPELERA", COLOR_AZUL_EXP, true, 0.85, true)

	_etiqueta_ruta_explorador = Label.new()
	_etiqueta_ruta_explorador.add_theme_font_size_override("font_size", 11)
	_etiqueta_ruta_explorador.add_theme_color_override("font_color", COLOR_CIAN)
	cont.add_child(_etiqueta_ruta_explorador)

	var barra_exp: HFlowContainer = HFlowContainer.new()
	barra_exp.add_theme_constant_override("h_separation", 6)
	barra_exp.add_theme_constant_override("v_separation", 4)
	cont.add_child(barra_exp)

	var btn_home: Button = Button.new()
	btn_home.text = "~ Home"
	_estilizar_boton(btn_home, COLOR_PANEL_BORDE, 11)
	btn_home.pressed.connect(func() -> void:
		_ruta_explorador = IncidenteHospitalFSScript.RUTA_HOME
		_actualizar_explorador()
		_reproducir_sfx("tecleo")
	)
	barra_exp.add_child(btn_home)

	var btn_subir: Button = Button.new()
	btn_subir.text = ".. Subir"
	_estilizar_boton(btn_subir, COLOR_PANEL_BORDE, 11)
	btn_subir.pressed.connect(func() -> void:
		if _ruta_explorador != IncidenteHospitalFSScript.RUTA_HOME:
			_ruta_explorador = _ruta_explorador.get_base_dir()
			_actualizar_explorador()
		_reproducir_sfx("tecleo")
	)
	barra_exp.add_child(btn_subir)

	var btn_pap: Button = Button.new()
	btn_pap.text = "papelera/"
	_estilizar_boton(btn_pap, COLOR_AZUL_EXP, 11)
	btn_pap.pressed.connect(func() -> void:
		_ruta_explorador = IncidenteHospitalFSScript.RUTA_PAPELERA
		_actualizar_explorador()
		_reproducir_sfx("tecleo")
	)
	barra_exp.add_child(btn_pap)

	_boton_ocultos_explorador = Button.new()
	_boton_ocultos_explorador.text = "Ocultos: OFF"
	_estilizar_boton(_boton_ocultos_explorador, COLOR_PANEL_BORDE, 11)
	_boton_ocultos_explorador.pressed.connect(func() -> void:
		_mostrar_ocultos_explorador = not _mostrar_ocultos_explorador
		_boton_ocultos_explorador.text = "Ocultos: ON" if _mostrar_ocultos_explorador else "Ocultos: OFF"
		_actualizar_explorador()
		_reproducir_sfx("tecleo")
	)
	barra_exp.add_child(_boton_ocultos_explorador)

	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cont.add_child(scroll)

	_lista_explorador = VBoxContainer.new()
	_lista_explorador.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista_explorador.add_theme_constant_override("separation", 4)
	scroll.add_child(_lista_explorador)


func _construir_ventana_terminal(col_der: VBoxContainer) -> void:
	var cont: VBoxContainer = _crear_ventana_colapsable(col_der, "terminal", "TERMINAL MED-OS (LINUX)", COLOR_ESMERALDA, true, 1.0, true)

	_salida_terminal = RichTextLabel.new()
	_salida_terminal.bbcode_enabled = true
	_salida_terminal.scroll_following = true
	_salida_terminal.selection_enabled = true
	_salida_terminal.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_salida_terminal.add_theme_stylebox_override("normal", _crear_stylebox(COLOR_SUPERFICIE_INTERNA, Color(0.13, 0.29, 0.39, 0.78), 1, 5, 10, 8))
	_salida_terminal.add_theme_font_size_override("normal_font_size", 12)
	_salida_terminal.add_theme_font_size_override("bold_font_size", 12)
	_salida_terminal.add_theme_color_override("default_color", COLOR_TEXTO_PRINCIPAL)
	_salida_terminal.add_theme_constant_override("line_separation", 3)
	cont.add_child(_salida_terminal)

	var fila_input: HBoxContainer = HBoxContainer.new()
	fila_input.add_theme_constant_override("separation", 8)
	cont.add_child(fila_input)

	_prompt_terminal = Label.new()
	_prompt_terminal.text = "medico@sanlucas:~$"
	_prompt_terminal.add_theme_font_size_override("font_size", 12)
	_prompt_terminal.add_theme_color_override("font_color", COLOR_ESMERALDA)
	fila_input.add_child(_prompt_terminal)

	_entrada_terminal = LineEdit.new()
	_entrada_terminal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_entrada_terminal.placeholder_text = "Comando Linux (ej. ls, cat escritorio/lista_comandos.txt, help)"
	_estilizar_line_edit(_entrada_terminal, 12)
	_entrada_terminal.text_submitted.connect(_on_terminal_text_submitted)
	_entrada_terminal.gui_input.connect(_on_terminal_gui_input)
	fila_input.add_child(_entrada_terminal)

	var btn_ejecutar: Button = Button.new()
	btn_ejecutar.text = "EJECUTAR"
	_estilizar_boton(btn_ejecutar, COLOR_ESMERALDA, 12)
	btn_ejecutar.pressed.connect(func() -> void:
		_on_terminal_text_submitted(_entrada_terminal.text)
	)
	fila_input.add_child(btn_ejecutar)


func _construir_ventana_bloqueo(col_der: VBoxContainer) -> void:
	var cont: VBoxContainer = _crear_ventana_colapsable(col_der, "bloqueo", "CONTROL DE BLOQUEO // VALIDAR TOKEN", COLOR_AMBAR, true, 0.45, false)

	_etiqueta_estado_bloqueo = Label.new()
	_etiqueta_estado_bloqueo.text = "Estado: EQUIPO BLOQUEADO — Sin penalización de vidas por intentos fallidos."
	_etiqueta_estado_bloqueo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_etiqueta_estado_bloqueo.add_theme_font_size_override("font_size", 12)
	_etiqueta_estado_bloqueo.add_theme_color_override("font_color", COLOR_AMBAR)
	cont.add_child(_etiqueta_estado_bloqueo)

	var fila: HBoxContainer = HBoxContainer.new()
	fila.add_theme_constant_override("separation", 8)
	cont.add_child(fila)

	_entrada_token = LineEdit.new()
	_entrada_token.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_entrada_token.placeholder_text = "Token de recuperación (ej. SL-UCI-...)"
	_estilizar_line_edit(_entrada_token, 12)
	_entrada_token.text_submitted.connect(_on_validar_token_submitted)
	fila.add_child(_entrada_token)

	_boton_validar_token = Button.new()
	_boton_validar_token.text = "VALIDAR"
	_estilizar_boton(_boton_validar_token, COLOR_AMBAR, 12)
	_boton_validar_token.pressed.connect(func() -> void:
		_on_validar_token_submitted(_entrada_token.text)
	)
	fila.add_child(_boton_validar_token)


func _construir_overlay_intro() -> void:
	_panel_intro = Control.new()
	_panel_intro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panel_intro)

	var velo: ColorRect = ColorRect.new()
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.color = Color(0.024, 0.042, 0.068, 0.90)
	_panel_intro.add_child(velo)

	var centro: CenterContainer = CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel_intro.add_child(centro)

	var tarjeta: PanelContainer = PanelContainer.new()
	tarjeta.custom_minimum_size = Vector2(560, 0)
	tarjeta.add_theme_stylebox_override("panel", _crear_stylebox(COLOR_PANEL, COLOR_CIAN, 2, 10, 26, 22, true))
	centro.add_child(tarjeta)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	tarjeta.add_child(vbox)

	var etiqueta_cat: Label = Label.new()
	etiqueta_cat.text = "MED-OS 4.2 :: INFORME DE INCIDENTE LOCAL"
	etiqueta_cat.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_cat.add_theme_font_size_override("font_size", 11)
	etiqueta_cat.add_theme_color_override("font_color", COLOR_TEXTO_SECUNDARIO)
	vbox.add_child(etiqueta_cat)

	var titulo: Label = Label.new()
	titulo.text = "HOSPITAL SAN LUCAS — ESTACIÓN UCI-04"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 18)
	titulo.add_theme_color_override("font_color", COLOR_CIAN)
	vbox.add_child(titulo)

	var sep: HSeparator = HSeparator.new()
	vbox.add_child(sep)

	var cuerpo: Label = Label.new()
	cuerpo.text = "El equipo clínico quedó bloqueado tras abrir un correo de phishing.\nAntes de cerrar la sesión, el sistema ocultó y desplazó el token de recuperación en las carpetas locales.\n\nRevisa el archivo lista_comandos.txt en el escritorio, explora el sistema y la papelera, decodifica el respaldo y valida el token."
	cuerpo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cuerpo.add_theme_font_size_override("font_size", 13)
	cuerpo.add_theme_color_override("font_color", COLOR_TEXTO_PRINCIPAL)
	vbox.add_child(cuerpo)

	var nota_box: PanelContainer = PanelContainer.new()
	nota_box.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.055, 0.11, 0.15, 0.9), Color(0.22, 0.56, 0.68, 0.7), 1, 5, 12, 7))
	vbox.add_child(nota_box)

	var nota: Label = Label.new()
	nota.text = "Análisis local seguro: los intentos fallidos de validación NO descuentan vidas."
	nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nota.add_theme_font_size_override("font_size", 12)
	nota.add_theme_color_override("font_color", COLOR_ESMERALDA)
	nota_box.add_child(nota)

	var fila_botones: HBoxContainer = HBoxContainer.new()
	fila_botones.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_botones.add_theme_constant_override("separation", 14)
	vbox.add_child(fila_botones)

	var btn_iniciar: Button = Button.new()
	btn_iniciar.custom_minimum_size = Vector2(205, 38)
	btn_iniciar.text = "INICIAR RECUPERACIÓN"
	_estilizar_boton(btn_iniciar, COLOR_ESMERALDA, 13)
	btn_iniciar.pressed.connect(func() -> void:
		_panel_intro.visible = false
		_reproducir_sfx("correo")
		if is_instance_valid(_entrada_terminal):
			_entrada_terminal.grab_focus()
	)
	fila_botones.add_child(btn_iniciar)

	var btn_salir: Button = Button.new()
	btn_salir.custom_minimum_size = Vector2(185, 38)
	btn_salir.text = "VOLVER A INCIDENTES"
	_estilizar_boton(btn_salir, COLOR_PANEL_BORDE, 13)
	btn_salir.pressed.connect(_on_volver_incidentes_pressed)
	fila_botones.add_child(btn_salir)

	btn_iniciar.grab_focus()


func _construir_overlay_exito() -> void:
	_panel_exito = Control.new()
	_panel_exito.visible = false
	_panel_exito.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panel_exito)

	var velo: ColorRect = ColorRect.new()
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.color = Color(0.022, 0.055, 0.065, 0.88)
	_panel_exito.add_child(velo)

	var centro: CenterContainer = CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel_exito.add_child(centro)

	var tarjeta: PanelContainer = PanelContainer.new()
	tarjeta.custom_minimum_size = Vector2(520, 0)
	tarjeta.add_theme_stylebox_override("panel", _crear_stylebox(COLOR_PANEL, COLOR_ESMERALDA, 2, 10, 26, 22, true))
	centro.add_child(tarjeta)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	tarjeta.add_child(vbox)

	var tag_exito: Label = Label.new()
	tag_exito.text = "RECUPERACIÓN COMPLETADA // MED-OS 4.2"
	tag_exito.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag_exito.add_theme_font_size_override("font_size", 11)
	tag_exito.add_theme_color_override("font_color", COLOR_TEXTO_SECUNDARIO)
	vbox.add_child(tag_exito)

	var titulo: Label = Label.new()
	titulo.text = "ESTACIÓN CLÍNICA DESBLOQUEADA"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 18)
	titulo.add_theme_color_override("font_color", COLOR_ESMERALDA)
	vbox.add_child(titulo)

	var sep: HSeparator = HSeparator.new()
	vbox.add_child(sep)

	var desc: Label = Label.new()
	desc.text = "El token de recuperación SL-UCI-4829-OK fue validado con éxito.\nEl acceso de enfermería y telemetría en la Estación UCI-04 ha quedado restablecido."
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_font_size_override("font_size", 13)
	desc.add_theme_color_override("font_color", COLOR_TEXTO_PRINCIPAL)
	vbox.add_child(desc)

	var fila: HBoxContainer = HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 14)
	vbox.add_child(fila)

	var btn_seguir: Button = Button.new()
	btn_seguir.custom_minimum_size = Vector2(185, 38)
	btn_seguir.text = "SEGUIR EN ESCRITORIO"
	_estilizar_boton(btn_seguir, COLOR_CIAN, 13)
	btn_seguir.pressed.connect(func() -> void:
		_panel_exito.visible = false
		_reproducir_sfx("tecleo")
	)
	fila.add_child(btn_seguir)

	var btn_volver: Button = Button.new()
	btn_volver.custom_minimum_size = Vector2(185, 38)
	btn_volver.text = "VOLVER A INCIDENTES"
	_estilizar_boton(btn_volver, COLOR_ESMERALDA, 13)
	btn_volver.pressed.connect(_on_volver_incidentes_pressed)
	fila.add_child(btn_volver)


func _imprimir_bienvenida_terminal() -> void:
	if not is_instance_valid(_salida_terminal):
		return
	_salida_terminal.clear()
	_salida_terminal.append_text("[color=#7ee7ff]MED-OS 4.2 Terminal Local — Hospital San Lucas (Estación 04)[/color]\n")
	_salida_terminal.append_text("[color=#8fb3c9]Escribe [b]help[/b] para listar comandos o abre [b]lista_comandos.txt[/b] desde el escritorio.[/color]\n\n")


func _abrir_archivo_en_visor(ruta_raw: String, expandir_visor: bool) -> void:
	var lectura: Dictionary = _fs.leer_archivo(ruta_raw)
	if not bool(lectura["ok"]):
		return
	var ruta_corta: String = _fs.obtener_ruta_corta(str(lectura["ruta"]))
	if is_instance_valid(_etiqueta_ruta_visor):
		_etiqueta_ruta_visor.text = ruta_corta
	if is_instance_valid(_texto_visor):
		_texto_visor.text = str(lectura["contenido"])
	if _ventanas.has("visor"):
		_ventanas["visor"]["titulo"] = "VISOR DE ARCHIVOS — " + ruta_corta.get_file()
		_actualizar_cabecera_ventana("visor")
	if expandir_visor:
		_establecer_ventana_expandida("visor", true)


func _etiqueta_archivo(nombre: String) -> String:
	if nombre.ends_with(".txt"):
		return "[TXT]"
	if nombre.ends_with(".log"):
		return "[LOG]"
	if nombre.ends_with(".b64"):
		return "[B64]"
	if nombre.ends_with(".eml"):
		return "[EML]"
	return "[DOC]"


func _actualizar_explorador() -> void:
	if not is_instance_valid(_lista_explorador):
		return
	if is_instance_valid(_etiqueta_ruta_explorador):
		_etiqueta_ruta_explorador.text = "Carpeta: " + _fs.obtener_ruta_corta(_ruta_explorador)

	for hijo: Node in _lista_explorador.get_children():
		hijo.queue_free()

	var listado: Dictionary = _fs.listar_directorio(_ruta_explorador, _mostrar_ocultos_explorador)
	if not bool(listado.get("ok", false)):
		_ruta_explorador = IncidenteHospitalFSScript.RUTA_HOME
		listado = _fs.listar_directorio(_ruta_explorador, _mostrar_ocultos_explorador)

	var dirs: Array[String] = listado["directorios"]
	var files: Array[String] = listado["archivos"]

	for d: String in dirs:
		var btn_d: Button = Button.new()
		btn_d.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn_d.text = "[DIR]  %s/" % d
		_estilizar_fila_explorador(btn_d, true)
		var ruta_sub: String = _ruta_explorador + "/" + d
		btn_d.pressed.connect(func() -> void:
			_ruta_explorador = ruta_sub
			_actualizar_explorador()
			_reproducir_sfx("tecleo")
		)
		_lista_explorador.add_child(btn_d)

	for f: String in files:
		var btn_f: Button = Button.new()
		btn_f.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn_f.text = "%s  %s" % [_etiqueta_archivo(f), f]
		_estilizar_fila_explorador(btn_f, false)
		var ruta_f: String = _ruta_explorador + "/" + f
		btn_f.pressed.connect(func() -> void:
			_abrir_archivo_en_visor(ruta_f, true)
			_reproducir_sfx("tecleo")
		)
		_lista_explorador.add_child(btn_f)

	if dirs.is_empty() and files.is_empty():
		var vacio: Label = Label.new()
		vacio.text = "(Carpeta vacía)"
		vacio.add_theme_font_size_override("font_size", 12)
		vacio.add_theme_color_override("font_color", COLOR_TEXTO_SECUNDARIO)
		_lista_explorador.add_child(vacio)


func _on_terminal_text_submitted(texto: String) -> void:
	var limpio: String = texto.strip_edges()
	if is_instance_valid(_entrada_terminal):
		_entrada_terminal.clear()
	if limpio.is_empty():
		_enfocar_entrada_terminal()
		return
	if _historial_comandos.is_empty() or _historial_comandos[_historial_comandos.size() - 1] != limpio:
		_historial_comandos.append(limpio)
	_indice_historial = _historial_comandos.size()
	_ejecutar_linea_terminal(limpio)
	_enfocar_entrada_terminal()


func _enfocar_entrada_terminal() -> void:
	if not is_instance_valid(_entrada_terminal) or not _entrada_terminal.editable or not _entrada_terminal.is_visible_in_tree():
		return
	if get_tree() != null and get_tree().paused:
		return
	if is_instance_valid(_panel_intro) and _panel_intro.visible:
		return
	if is_instance_valid(_panel_exito) and _panel_exito.visible:
		return
	if _ventanas.has("terminal") and not bool(_ventanas["terminal"].get("expandida", true)):
		return
	_entrada_terminal.call_deferred("grab_focus")


func _on_terminal_gui_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event: InputEventKey = event as InputEventKey
	if not key_event.pressed or _historial_comandos.is_empty():
		return
	if key_event.keycode == KEY_UP:
		_indice_historial = maxi(_indice_historial - 1, 0)
		_entrada_terminal.text = _historial_comandos[_indice_historial]
		_entrada_terminal.caret_column = _entrada_terminal.text.length()
		get_viewport().set_input_as_handled()
	elif key_event.keycode == KEY_DOWN:
		_indice_historial = mini(_indice_historial + 1, _historial_comandos.size())
		_entrada_terminal.text = "" if _indice_historial >= _historial_comandos.size() else _historial_comandos[_indice_historial]
		_entrada_terminal.caret_column = _entrada_terminal.text.length()
		get_viewport().set_input_as_handled()


func _on_validar_token_submitted(texto: String) -> void:
	var limpio: String = texto.strip_edges()
	if limpio.is_empty():
		_reproducir_sfx("error")
		if is_instance_valid(_entrada_token) and _entrada_token.editable:
			_entrada_token.call_deferred("grab_focus")
		return
	_establecer_ventana_expandida("terminal", true)
	_ejecutar_linea_terminal("validar " + limpio)
	if is_instance_valid(_entrada_token) and _entrada_token.editable and not (is_instance_valid(_panel_exito) and _panel_exito.visible):
		_entrada_token.call_deferred("grab_focus")


func _ejecutar_linea_terminal(linea: String) -> void:
	var prompt_actual: String = "medico@sanlucas:%s$" % _fs.obtener_ruta_corta()
	if is_instance_valid(_salida_terminal):
		_salida_terminal.append_text("[color=#6ce6a8]%s[/color] [color=#ffffff]%s[/color]\n" % [prompt_actual, linea.replace("[", "[lb]")])

	var res: Dictionary = _fs.ejecutar_comando(linea)
	if bool(res.get("limpiar", false)) and is_instance_valid(_salida_terminal):
		_salida_terminal.clear()
	else:
		var salida: String = str(res.get("salida", ""))
		if not salida.is_empty() and is_instance_valid(_salida_terminal):
			_salida_terminal.append_text(salida + "\n")

	if is_instance_valid(_prompt_terminal):
		_prompt_terminal.text = "medico@sanlucas:%s$" % _fs.obtener_ruta_corta()

	var audio: String = str(res.get("audio", ""))
	if not audio.is_empty():
		_reproducir_sfx(audio)

	var abrir_ruta: String = str(res.get("abrir_archivo", ""))
	if not abrir_ruta.is_empty():
		_abrir_archivo_en_visor(abrir_ruta, true)

	if bool(res.get("fs_cambiado", false)):
		_ruta_explorador = _fs.ruta_actual
		_actualizar_explorador()

	if bool(res.get("token_valido", false)):
		_marcar_incidente_completado()
	else:
		_actualizar_feedback_bloqueo(linea, res)


func _actualizar_feedback_bloqueo(linea: String, res: Dictionary) -> void:
	if not is_instance_valid(_etiqueta_estado_bloqueo) or _fs.sistema_desbloqueado:
		return
	var cmd_lower: String = linea.strip_edges().to_lower()
	if not (cmd_lower.begins_with("validar") or cmd_lower.begins_with("desbloquear")):
		return
	if not bool(res.get("ok", false)):
		_etiqueta_estado_bloqueo.text = "Validación rechazada — Sin penalización de vidas. Revisa Base64 y vuelve a intentar."
		_etiqueta_estado_bloqueo.add_theme_color_override("font_color", COLOR_ERROR)


func _marcar_incidente_completado() -> void:
	if is_instance_valid(_panel_estado_barra):
		_panel_estado_barra.add_theme_stylebox_override("panel", _crear_stylebox(Color(0.06, 0.21, 0.15, 0.94), COLOR_ESMERALDA, 1, 10, 10, 3))
	if is_instance_valid(_etiqueta_estado_barra):
		_etiqueta_estado_barra.text = "● DESBLOQUEADO"
		_etiqueta_estado_barra.add_theme_color_override("font_color", COLOR_ESMERALDA)
	if is_instance_valid(_etiqueta_estado_bloqueo):
		_etiqueta_estado_bloqueo.text = "Estado: ESTACIÓN DESBLOQUEADA — Token SL-UCI-4829-OK validado."
		_etiqueta_estado_bloqueo.add_theme_color_override("font_color", COLOR_ESMERALDA)
	if _ventanas.has("bloqueo"):
		_ventanas["bloqueo"]["acento"] = COLOR_ESMERALDA
		_actualizar_cabecera_ventana("bloqueo")
	if is_instance_valid(_entrada_token):
		_entrada_token.editable = false
	if is_instance_valid(_boton_validar_token):
		_boton_validar_token.disabled = true

	var gestor: Node = get_node_or_null("/root/GestorProgreso")
	if gestor != null and gestor.has_method("completar_incidente"):
		gestor.completar_incidente("incidente_01")

	if is_instance_valid(_panel_exito):
		_panel_exito.visible = true


func _on_volver_incidentes_pressed() -> void:
	if _transicion_en_curso:
		return
	_transicion_en_curso = true
	_reproducir_sfx("tecleo")
	get_tree().change_scene_to_file(ESCENA_SELECTOR_INCIDENTES)
