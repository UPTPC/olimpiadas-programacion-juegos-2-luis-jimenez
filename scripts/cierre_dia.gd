extends Control

const ESCENA_INTRO: String = "res://scenes/intro_dia.tscn"
const ESCENA_MENU_PRINCIPAL: String = "res://scenes/menu_principal.tscn"
const DURACION_FADE: float = 0.28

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
		"titulo": "EXPEDIENTE SELLADO — AUDITORÍA CERRADA",
		"subtitulo": "PROYECTO QUIMERA EXPUESTO · 14 / 14 PASOS FINALIZADOS",
		"resumen": "Veredicto final del expediente:\n• Proyecto Quimera (Q-PROJECT) era un sistema interno de IA de vigilancia y filtrado autorizado por el propio comité de Corporación Elysium (d_castellanos · Comite_S7).\n• La presunta intrusión desde 10.7.0.15 fue un señuelo interno diseñado para justificar la purga de registros.\n• El demonio vigilante (PID 7701) fue neutralizado y la prueba maestra quedó sellada con hash SHA-256 en /home/operador/boveda_d6/manifiesto_quimera.txt (modo 400).\n\nEstado de transmisión:\n• Copia de respaldo enviada fuera de NODE-S7 antes de la desconexión.\n• Última entrada detectada en pts/2: \"m_valdez (ALFA-6) — Gracias, ALFA-7. Esta vez el expediente no se borra.\"\n• Supervisión ha cerrado tu sesión.",
		"boton": "[ VOLVER AL MENÚ PRINCIPAL ]",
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
			resumen_final += "\n\nEstado final del sistema:\n• Integridad: %d%%\n• Amenaza: %d%%" % [int_f, ame_f]
		texto_resumen.text = resumen_final
	if is_instance_valid(boton_continuar):
		boton_continuar.text = str(info.get("boton", "[ CONTINUAR AL DÍA SIGUIENTE ]"))
		boton_continuar.pressed.connect(_on_continuar_pressed)
		boton_continuar.grab_focus()

	if is_instance_valid(capa_transicion):
		capa_transicion.visible = true
		capa_transicion.modulate.a = 1.0
		var tween: Tween = create_tween()
		tween.tween_property(capa_transicion, "modulate:a", 0.0, DURACION_FADE).set_trans(Tween.TRANS_SINE)


func _unhandled_input(event: InputEvent) -> void:
	if _transicion_en_curso or not _entrada_habilitada:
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
	if _transicion_en_curso:
		return
	_transicion_en_curso = true
	if is_instance_valid(boton_continuar):
		boton_continuar.disabled = true

	var dia_max_c: int = GestorProgreso.DIA_MAXIMO if has_node("/root/GestorProgreso") else 7
	var escena_destino: String = ESCENA_MENU_PRINCIPAL if dia_completado >= dia_max_c else ESCENA_INTRO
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
		get_tree().change_scene_to_file(escena_destino)
