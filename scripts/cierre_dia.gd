extends Control

const ESCENA_INTRO: String = "res://scenes/intro_dia.tscn"
const ESCENA_MENU_PRINCIPAL: String = "res://scenes/menu_principal.tscn"
const ESCENA_CREDITOS: String = "res://scenes/creditos.tscn"
const ESCENA_FINAL_CORPORATIVO: String = "res://scenes/final_corporativo.tscn"
const ESCENA_FINAL_HACKER: String = "res://scenes/final_hacker.tscn"
const DURACION_FADE: float = 0.28

const FINAL_CORPORATIVO: String = "corporativo"
const FINAL_HACKER: String = "hacker"

const ICEBERG_ASCII: String = """        /\\
       /  \\
      / /\\ \\
     / /__\\ \\
    /_/____\\_\\
    \\        /
     \\  ()  /
      \\____/"""

const RESUMEN_DIAS: Dictionary = {
	1: {
		"titulo": "CIERRE DE TURNO — DÍA 1 COMPLETADO",
		"subtitulo": "INDUCCIÓN LINUX · 6 / 6 PASOS FINALIZADOS",
		"resumen": "Registro de turno archivado (Nivel 1 · Soporte).\n\nAscenso autorizado:\n• Nuevo usuario: operador@elysium-s7 (Nivel 2 · Operador)\n• Grupos: operador, soporte\n• Acceso desbloqueado: /home/operador, /var/log/auth.log y /etc/ufw/user.rules\n\nNota del expediente:\n• Tu captura EXIF quedó registrada en la auditoría automática. Alguien con privilegios de lectura en Supervisión abrió tu reporte tres segundos después de que cerraras la terminal.",
		"boton": "[ CONTINUAR AL DÍA 2 ]",
	},
	2: {
		"titulo": "CIERRE DE TURNO — DÍA 2 COMPLETADO",
		"subtitulo": "INFILTRACIÓN Y VECTORES · 10 / 10 PASOS FINALIZADOS",
		"resumen": "Has aislado la intrusión lateral y sellado los hallazgos del turno.\n\nAscenso autorizado:\n• Nuevo grupo asignado: sector7\n• Acceso desbloqueado: /sector7/ y /var/log/elysium.log\n\nNota del expediente:\n• La sesión remota en pts/2 dejó una línea sin firmar antes de desconectarse: \"m_valdez no borró los fragmentos. Pregúntale a Supervisión por qué sigue abierto el 2323.\"",
		"boton": "[ CONTINUAR AL DÍA 3 ]",
	},
	3: {
		"titulo": "CIERRE DE TURNO — DÍA 3 COMPLETADO",
		"subtitulo": "FORENSE Y ARCHIVOS OCULTOS · 10 / 10 PASOS FINALIZADOS",
		"resumen": "Has preservado la evidencia forense pese a las interrupciones activas en NODE-S7.\n\nEvidencia recolectada:\n• /home/operador/evidencia_dia3.txt (cadenas extraídas de dump_memoria.bin)\n• /sector7/manifiesto_s7.txt y /sector7/.oculto_q3 (fragmento FRAG-3B)\n• /tmp/.rastros_d3/sesion_fantasma.log localizado en directorio oculto\n\nNota del expediente:\n• La autorización [REDACTADO] anterior al despliegue (Q_STAGE=03 / no_es_externo) lleva el sello de Supervisión. Desde pts/2 (ALFA-6) solo llegó un aviso: \"No abras /sector7/cripto sin respaldo.\"",
		"boton": "[ CONTINUAR AL DÍA 4 ]",
	},
	4: {
		"titulo": "CIERRE DE TURNO — DÍA 4 COMPLETADO",
		"subtitulo": "CRIPTOGRAFÍA Y OFUSCACIÓN · 11 / 11 PASOS FINALIZADOS",
		"resumen": "Has roto las capas Base64 y ROT13 en /sector7/cripto/ y asegurado el reporte codificado.\n\nEvidencia asegurada:\n• /home/operador/reporte_dia4.txt (mensaje descifrado de doble_capa.b64)\n• /home/operador/reporte_dia4.b64 (reporte codificado para canal seguro)\n• Nodo no registrado detectado al comparar conexiones_v1.log y conexiones_v2.log\n\nNota del expediente:\n• El mensaje Q-04 apunta a Q-PROJECT y confirma que la autorización original fue borrada desde adentro. Una alerta silenciosa acaba de reenviar tu hash de reporte a la cuenta de Supervisión.",
		"boton": "[ CONTINUAR AL DÍA 5 ]",
	},
	5: {
		"titulo": "CIERRE DE TURNO — DÍA 5 COMPLETADO",
		"subtitulo": "EL TRAIDOR INTERNO · 12 / 12 PASOS FINALIZADOS",
		"resumen": "Hashes SHA-256, comparación de archivos y registros del comité confirman que la manipulación de NODE-S7 provino de credenciales internas válidas.\n\nEvidencia preservada en tu expediente:\n• /home/operador/reporte_dia5.txt (tarea programada elysium_sync + registro de BORRADO anexado con >>)\n• Discrepancia confirmada entre respaldo_oficial.txt y config_activa.txt\n• Nota oculta /sector7/.firma_interna documentando acceso válido del comité\n\nNota del expediente:\n• El nombre d_castellanos ya figura en tu reporte. Supervisión ha programado un barrido automático sobre /home/operador antes del próximo turno.",
		"boton": "[ CONTINUAR AL DÍA 6 ]",
	},
	6: {
		"titulo": "CIERRE DE TURNO — DÍA 6 COMPLETADO",
		"subtitulo": "CONTENCIÓN AVANZADA · 12 / 12 PASOS FINALIZADOS",
		"resumen": "Has contenido la purga nocturna en NODE-S7 y protegido la evidencia crítica bajo permisos estrictos.\n\nAcciones aseguradas:\n• Proceso limpiador (PID 4127) neutralizado y limpiador_qproject.sh sin permisos de ejecución (-x)\n• Respaldo /home/operador/boveda_d6/reporte_dia5.bak guardado en tu bóveda\n• Registro evidencia_critica_d6.log aislado en /home/operador/boveda_d6/ con permisos solo lectura (400)\n\nNota del expediente:\n• El rastro en pts/2 se apagó por primera vez en toda la semana: ALFA-6 (m_valdez) dejó su llave maestra incompleta antes de que Supervisión revocara su acceso. Todo lo que queda para probar la orden de d_castellanos sigue sellado en /root/.",
		"boton": "[ CONTINUAR AL DÍA 7 ]",
	},
	7: {
		"titulo": "PROTOCOLO FINAL — DECISIÓN DE EXPEDIENTE",
		"subtitulo": "PROYECTO QUIMERA EXPUESTO · 14 / 14 PASOS FINALIZADOS",
		"resumen": "Has completado la auditoría de NODE-S7 y descubierto la verdad tras Elysium OS:\n• Proyecto Quimera (Q-PROJECT) no es una IA defensiva: es una arquitectura interna de control cognitivo y reescritura de conciencia autorizada por el propio comité de Corporación Elysium (d_castellanos · Comite_S7).\n• La presunta intrusión desde 10.7.0.15 fue un señuelo interno diseñado para purgar sujetos y registros incómodos.\n• El demonio vigilante (PID 7701) fue neutralizado y la prueba maestra quedó sellada con hash SHA-256 en /home/operador/boveda_d6/manifiesto_quimera.txt (modo 400).\n\nLa red aguarda tu última orden antes del cierre definitivo de sesión:\n• [BLINDAR Y SELLAR — FINAL CORPORATIVO]: Sella el expediente dentro de Elysium OS, conserva la estructura de control cognitivo y acepta la reasignación ejecutiva del Comité.\n• [LIBERAR Y PUBLICAR — FINAL HACKER]: Rompe el bloqueo de NODE-S7, libera el manifiesto fuera de la red y expón la reescritura de conciencia ante el exterior.",
		"boton": "[ VER CRÉDITOS ]",
	},
}

@onready var label_encabezado: Label = %LabelEncabezado
@onready var label_subtitulo: Label = %LabelSubtitulo
@onready var texto_resumen: RichTextLabel = %TextoResumen
@onready var boton_continuar: Button = %BotonContinuar
@onready var capa_transicion: ColorRect = %CapaTransicion

var dia_completado: int = 1
var _transicion_en_curso: bool = false
var _entrada_habilitada: bool = false
var _es_cierre_final: bool = false
var _en_decision_final: bool = false
var _final_elegido: String = ""
var _boton_corporativo: Button = null
var _boton_hacker: Button = null
var _estado_final_bbcode: String = ""


func _ready() -> void:
	var tree_act: SceneTree = get_tree()
	if tree_act != null:
		tree_act.create_timer(0.4).timeout.connect(func() -> void:
			_entrada_habilitada = true
		)
	else:
		_entrada_habilitada = true
	if get_tree() != null and get_tree().has_meta("dia_completado"):
		dia_completado = maxi(1, int(get_tree().get_meta("dia_completado")))
	elif get_tree() != null and get_tree().has_meta("dia_campana"):
		dia_completado = maxi(1, int(get_tree().get_meta("dia_campana")))
	elif has_node("/root/GestorProgreso"):
		dia_completado = maxi(1, int(GestorProgreso.dia_actual))

	var dia_max_c: int = GestorProgreso.DIA_MAXIMO if has_node("/root/GestorProgreso") else 7
	_es_cierre_final = dia_completado >= dia_max_c

	var info: Dictionary = RESUMEN_DIAS.get(dia_completado, {
		"titulo": "CIERRE DE TURNO — DÍA %d COMPLETADO" % dia_completado,
		"subtitulo": "OPERACIÓN SECTOR SIETE · REPORTE REGISTRADO",
		"resumen": "Has finalizado el turno del Día %d. Prepárate para iniciar el siguiente día." % dia_completado,
	}) as Dictionary

	if is_instance_valid(label_encabezado):
		label_encabezado.text = str(info.get("titulo", "CIERRE DE TURNO"))
	if is_instance_valid(label_subtitulo):
		label_subtitulo.text = str(info.get("subtitulo", ""))
	if is_instance_valid(texto_resumen):
		var resumen_final: String = str(info.get("resumen", ""))
		if get_tree() != null and get_tree().has_meta("integridad_final") and get_tree().has_meta("amenaza_final"):
			var int_f: int = clampi(int(get_tree().get_meta("integridad_final")), 0, 100)
			var ame_f: int = clampi(int(get_tree().get_meta("amenaza_final")), 0, 100)
			if has_node("/root/GestorProgreso") and GestorProgreso.has_method("guardar_estado_heredado"):
				GestorProgreso.guardar_estado_heredado(int_f, ame_f)
			var bloque_estado: String = "\n\nEstado final del sistema:\n• Integridad: %d%%\n• Amenaza: %d%%" % [int_f, ame_f]
			resumen_final += bloque_estado
			_estado_final_bbcode = "\n\n[color=#8fa3b8]Estado final del sistema · Integridad: %d%% · Amenaza: %d%%[/color]" % [int_f, ame_f]
		texto_resumen.text = resumen_final
	if is_instance_valid(boton_continuar):
		boton_continuar.text = str(info.get("boton", "[ CONTINUAR AL DÍA SIGUIENTE ]"))
		boton_continuar.pressed.connect(_on_continuar_pressed)
		if not _es_cierre_final:
			boton_continuar.grab_focus()

	if _es_cierre_final:
		_configurar_decision_dia7()

	if is_instance_valid(capa_transicion):
		capa_transicion.visible = true
		capa_transicion.modulate.a = 1.0
		var tween: Tween = create_tween()
		tween.tween_property(capa_transicion, "modulate:a", 0.0, DURACION_FADE).set_trans(Tween.TRANS_SINE)


func _unhandled_input(event: InputEvent) -> void:
	if _transicion_en_curso or not _entrada_habilitada or _en_decision_final:
		return
	if event is InputEventKey:
		var ev_key: InputEventKey = event as InputEventKey
		if ev_key.pressed and not ev_key.echo:
			if ev_key.keycode == KEY_SPACE or ev_key.keycode == KEY_ENTER or ev_key.keycode == KEY_KP_ENTER:
				get_viewport().set_input_as_handled()
				_on_continuar_pressed()


func avanzar_al_siguiente_dia() -> int:
	var dia_max: int = GestorProgreso.DIA_MAXIMO if has_node("/root/GestorProgreso") else 7
	var nuevo_dia: int = clampi(dia_completado + 1, 1, dia_max)
	if has_node("/root/GestorProgreso"):
		GestorProgreso.establecer_dia(nuevo_dia)
		if GestorProgreso.has_method("guardar_progreso"):
			GestorProgreso.guardar_progreso()
	if get_tree() != null:
		get_tree().set_meta("dia_campana", nuevo_dia)
	return nuevo_dia


func _on_continuar_pressed() -> void:
	if _transicion_en_curso or _en_decision_final:
		return
	_transicion_en_curso = true
	if is_instance_valid(boton_continuar):
		boton_continuar.disabled = true

	var dia_max_c: int = GestorProgreso.DIA_MAXIMO if has_node("/root/GestorProgreso") else 7
	var escena_destino: String = ESCENA_CREDITOS if dia_completado >= dia_max_c else ESCENA_INTRO
	if dia_completado < dia_max_c:
		avanzar_al_siguiente_dia()
	elif has_node("/root/GestorProgreso") and GestorProgreso.has_method("guardar_progreso"):
		GestorProgreso.guardar_progreso()

	if is_instance_valid(capa_transicion):
		capa_transicion.visible = true
		var tween: Tween = create_tween()
		tween.tween_property(capa_transicion, "modulate:a", 1.0, DURACION_FADE).set_trans(Tween.TRANS_SINE)
		await tween.finished

	if get_tree() != null:
		if dia_completado >= dia_max_c and not _final_elegido.is_empty():
			get_tree().set_meta("creditos_tipo_final", _final_elegido)
		get_tree().change_scene_to_file(escena_destino)


func _configurar_decision_dia7() -> void:
	_en_decision_final = true
	var panel: PanelContainer = get_node_or_null("Centro/PanelCierre") as PanelContainer
	if is_instance_valid(panel):
		panel.custom_minimum_size = Vector2(740, 0)
	if is_instance_valid(boton_continuar):
		boton_continuar.visible = false

	var fila_acciones: HBoxContainer = get_node_or_null("Centro/PanelCierre/Layout/FilaAcciones") as HBoxContainer
	if not is_instance_valid(fila_acciones):
		return
	fila_acciones.alignment = BoxContainer.ALIGNMENT_CENTER
	fila_acciones.add_theme_constant_override("separation", 18)

	_boton_corporativo = _crear_boton_decision(
		"BotonCorporativo",
		"[ BLINDAR Y SELLAR · CORPORATIVO ]",
		Color(0.14, 0.24, 0.36, 1.0),
		Color(0.20, 0.34, 0.50, 1.0),
		Color(0.84, 0.70, 0.36, 0.90),
		Color(0.95, 0.86, 0.60, 1.0)
	)
	_boton_corporativo.tooltip_text = "Sellar el expediente bajo autoridad del Comité y aceptar el control cognitivo."
	_boton_corporativo.pressed.connect(func() -> void:
		_seleccionar_final(FINAL_CORPORATIVO)
	)
	fila_acciones.add_child(_boton_corporativo)

	_boton_hacker = _crear_boton_decision(
		"BotonHacker",
		"[ LIBERAR Y PUBLICAR · HACKER ]",
		Color(0.06, 0.26, 0.18, 1.0),
		Color(0.10, 0.38, 0.26, 1.0),
		Color(0.22, 0.92, 0.60, 0.90),
		Color(0.76, 1.0, 0.88, 1.0)
	)
	_boton_hacker.tooltip_text = "Publicar el manifiesto fuera de NODE-S7 y exponer Proyecto Quimera."
	_boton_hacker.pressed.connect(func() -> void:
		_seleccionar_final(FINAL_HACKER)
	)
	fila_acciones.add_child(_boton_hacker)

	_boton_corporativo.grab_focus()


func _crear_boton_decision(
	nombre: String,
	texto: String,
	bg_normal: Color,
	bg_hover: Color,
	borde: Color,
	color_texto: Color
) -> Button:
	var btn: Button = Button.new()
	btn.name = nombre
	btn.text = texto
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.add_theme_font_size_override("font_size", 13)
	btn.add_theme_color_override("font_color", color_texto)
	btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
	btn.add_theme_color_override("font_pressed_color", Color(1.0, 1.0, 1.0, 1.0))
	btn.add_theme_color_override("font_focus_color", Color(1.0, 1.0, 1.0, 1.0))

	var sb_normal: StyleBoxFlat = StyleBoxFlat.new()
	sb_normal.content_margin_left = 18.0
	sb_normal.content_margin_top = 12.0
	sb_normal.content_margin_right = 18.0
	sb_normal.content_margin_bottom = 12.0
	sb_normal.bg_color = bg_normal
	sb_normal.border_width_left = 1
	sb_normal.border_width_top = 1
	sb_normal.border_width_right = 1
	sb_normal.border_width_bottom = 1
	sb_normal.border_color = borde
	sb_normal.set_corner_radius_all(6)

	var sb_hover: StyleBoxFlat = sb_normal.duplicate() as StyleBoxFlat
	sb_hover.bg_color = bg_hover
	sb_hover.border_color = color_texto

	btn.add_theme_stylebox_override("normal", sb_normal)
	btn.add_theme_stylebox_override("hover", sb_hover)
	btn.add_theme_stylebox_override("pressed", sb_hover)
	btn.add_theme_stylebox_override("focus", sb_hover)
	return btn


func _seleccionar_final(tipo_final: String) -> void:
	if _transicion_en_curso or not _en_decision_final:
		return
	_transicion_en_curso = true
	_en_decision_final = false
	_final_elegido = tipo_final

	if is_instance_valid(_boton_corporativo):
		_boton_corporativo.disabled = true
	if is_instance_valid(_boton_hacker):
		_boton_hacker.disabled = true

	if has_node("/root/GestorProgreso") and GestorProgreso.has_method("guardar_progreso"):
		GestorProgreso.guardar_progreso()

	var escena_destino: String = ESCENA_FINAL_CORPORATIVO if tipo_final == FINAL_CORPORATIVO else ESCENA_FINAL_HACKER
	if is_instance_valid(capa_transicion):
		capa_transicion.visible = true
		var tween: Tween = create_tween()
		tween.tween_property(capa_transicion, "modulate:a", 1.0, DURACION_FADE).set_trans(Tween.TRANS_SINE)
		await tween.finished

	if get_tree() != null:
		get_tree().set_meta("creditos_tipo_final", _final_elegido)
		get_tree().change_scene_to_file(escena_destino)


func _aplicar_estilo_epilogo(
	color_panel_bg: Color,
	color_borde: Color,
	color_badge_bg: Color,
	color_badge_texto: Color,
	color_subtitulo: Color,
	color_btn_bg: Color,
	color_btn_hover: Color,
	color_btn_texto: Color
) -> void:
	var panel: PanelContainer = get_node_or_null("Centro/PanelCierre") as PanelContainer
	if is_instance_valid(panel):
		var sb_panel: StyleBoxFlat = StyleBoxFlat.new()
		sb_panel.content_margin_left = 34.0
		sb_panel.content_margin_top = 28.0
		sb_panel.content_margin_right = 34.0
		sb_panel.content_margin_bottom = 26.0
		sb_panel.bg_color = color_panel_bg
		sb_panel.border_width_left = 1
		sb_panel.border_width_top = 1
		sb_panel.border_width_right = 1
		sb_panel.border_width_bottom = 1
		sb_panel.border_color = color_borde
		sb_panel.set_corner_radius_all(12)
		sb_panel.shadow_color = Color(0.0, 0.0, 0.0, 0.55)
		sb_panel.shadow_size = 20
		panel.add_theme_stylebox_override("panel", sb_panel)

	var badge: PanelContainer = get_node_or_null("Centro/PanelCierre/Layout/Badge") as PanelContainer
	if is_instance_valid(badge):
		var sb_badge: StyleBoxFlat = StyleBoxFlat.new()
		sb_badge.content_margin_left = 10.0
		sb_badge.content_margin_top = 4.0
		sb_badge.content_margin_right = 10.0
		sb_badge.content_margin_bottom = 4.0
		sb_badge.bg_color = color_badge_bg
		sb_badge.border_width_left = 1
		sb_badge.border_width_top = 1
		sb_badge.border_width_right = 1
		sb_badge.border_width_bottom = 1
		sb_badge.border_color = color_borde
		sb_badge.set_corner_radius_all(6)
		badge.add_theme_stylebox_override("panel", sb_badge)

	if is_instance_valid(label_encabezado):
		label_encabezado.add_theme_color_override("font_color", color_badge_texto)
	if is_instance_valid(label_subtitulo):
		label_subtitulo.add_theme_color_override("font_color", color_subtitulo)

	if is_instance_valid(boton_continuar):
		var sb_btn: StyleBoxFlat = StyleBoxFlat.new()
		sb_btn.content_margin_left = 22.0
		sb_btn.content_margin_top = 11.0
		sb_btn.content_margin_right = 22.0
		sb_btn.content_margin_bottom = 11.0
		sb_btn.bg_color = color_btn_bg
		sb_btn.border_width_left = 1
		sb_btn.border_width_top = 1
		sb_btn.border_width_right = 1
		sb_btn.border_width_bottom = 1
		sb_btn.border_color = color_borde
		sb_btn.set_corner_radius_all(6)

		var sb_btn_hover: StyleBoxFlat = sb_btn.duplicate() as StyleBoxFlat
		sb_btn_hover.bg_color = color_btn_hover

		boton_continuar.add_theme_stylebox_override("normal", sb_btn)
		boton_continuar.add_theme_stylebox_override("hover", sb_btn_hover)
		boton_continuar.add_theme_stylebox_override("pressed", sb_btn_hover)
		boton_continuar.add_theme_stylebox_override("focus", sb_btn_hover)
		boton_continuar.add_theme_color_override("font_color", color_btn_texto)
		boton_continuar.add_theme_color_override("font_hover_color", color_btn_texto)
		boton_continuar.add_theme_color_override("font_pressed_color", color_btn_texto)
		boton_continuar.add_theme_color_override("font_focus_color", color_btn_texto)


func _mostrar_epilogo_corporativo() -> void:
	_aplicar_estilo_epilogo(
		Color(0.06, 0.09, 0.14, 1.0),
		Color(0.84, 0.70, 0.36, 0.72),
		Color(0.84, 0.70, 0.36, 0.14),
		Color(0.92, 0.79, 0.44, 1.0),
		Color(0.85, 0.91, 0.98, 1.0),
		Color(0.84, 0.70, 0.36, 1.0),
		Color(0.93, 0.80, 0.48, 1.0),
		Color(0.06, 0.08, 0.12, 1.0)
	)
	if is_instance_valid(label_encabezado):
		label_encabezado.text = "SESIÓN SELLADA — LEALTAD CORPORATIVA REGISTRADA"
	if is_instance_valid(label_subtitulo):
		label_subtitulo.text = "ELYSIUM GROUP · SECTOR OMEGA — ACCESO EJECUTIVO NIVEL 10"
	if is_instance_valid(texto_resumen):
		texto_resumen.text = (
			"[center][color=#d6b45a]>>> [ ELYSIUM GROUP ] SECTOR OMEGA - ACCESO EJECUTIVO NIVEL 10[/color][/center]\n"
			+ "[center][color=#8ec4e8]PROTOCOLO PROMETEO // PROJECT MORPHEUS[/color][/center]\n\n"
			+ "[center][color=#5ea8d8]" + ICEBERG_ASCII + "[/color][/center]\n\n"
			+ "[center][color=#e8d294]\"Elysium Group: Esto es solo la punta del iceberg.\"[/color][/center]\n\n"
			+ "[center][color=#9dd0f0]INFORME DE REASIGNACIÓN: El sujeto anterior ha sido purgado de la red.[/color][/center]\n"
			+ "[center][color=#9dd0f0]NUEVO ROL ASIGNADO: Encargado Titular del Proyecto Morfeo.[/color][/center]\n\n"
			+ "[center][color=#c9d6e5]El expediente /home/operador/boveda_d6/manifiesto_quimera.txt ha sido blindado y sellado dentro de Elysium OS.[/color][/center]\n"
			+ "[center][color=#f0cf6e]>>> INICIALIZANDO SECUENCIA DE CONTROL COGNITIVO... <<<[/color][/center]"
			+ _estado_final_bbcode
		)


func _mostrar_epilogo_hacker() -> void:
	_aplicar_estilo_epilogo(
		Color(0.04, 0.09, 0.08, 1.0),
		Color(0.20, 0.90, 0.58, 0.72),
		Color(0.16, 0.85, 0.54, 0.14),
		Color(0.28, 0.96, 0.66, 1.0),
		Color(0.36, 0.92, 0.96, 1.0),
		Color(0.20, 0.90, 0.58, 1.0),
		Color(0.36, 0.96, 0.72, 1.0),
		Color(0.03, 0.08, 0.06, 1.0)
	)
	if is_instance_valid(label_encabezado):
		label_encabezado.text = "TRANSMISIÓN COMPLETADA — CONEXIÓN PERDIDA"
	if is_instance_valid(label_subtitulo):
		label_subtitulo.text = "CANAL P2P EXTERNO · PROYECTO QUIMERA LIBERADO"
	if is_instance_valid(texto_resumen):
		texto_resumen.text = (
			"\n[center][color=#38f09c][ CANAL P2P ESTABLECIDO ][/color][/center]\n\n"
			+ "[center][color=#4de8f0][INTRUSO]: Vi lo que hiciste. No dejaré que te pudras ahí adentro.\nEstoy manipulando las cerraduras. Nos vemos afuera.[/color][/center]\n\n"
			+ "[center][color=#d6f5e6]El manifiesto maestro (/home/operador/boveda_d6/manifiesto_quimera.txt) fue publicado fuera de NODE-S7.\nLa arquitectura de reescritura de conciencia de Proyecto Quimera ya no pertenece al Comité.[/color][/center]\n\n"
			+ "[center][color=#38f09c]Última entrada en pts/2: \"m_valdez (ALFA-6) — Gracias, ALFA-7. Esta vez el expediente no se borra.\"[/color][/center]\n\n"
			+ "[center][color=#ff5c6c][ CONEXIÓN PERDIDA ][/color][/center]"
			+ _estado_final_bbcode
		)
