extends Control

const ESCENA_ESCRITORIO: String = "res://scenes/escritorio_os.tscn"
const ESCENA_LOGIN_SO: String = "res://scenes/pantalla_login_so.tscn"
const VELOCIDAD_ESCRITURA: float = 0.016
const DURACION_FADE: float = 0.32

const DATOS_INTRO: Dictionary = {
	1: {
		"encabezado": "INDUCCIÓN — DÍA 1 · OPERADOR ALFA-7",
		"bloques": [
			{
				"etiqueta": "01 / 03 · IDENTIDAD",
				"texto": "Bienvenido a Corporación Elysium — Sector Siete (NODE-S7). Has sido asignado como Operador ALFA-7 (Nivel 1 · Soporte) en tu primer turno de inducción."
			},
			{
				"etiqueta": "02 / 03 · TU TRABAJO",
				"texto": "Tu función hoy es verificar tu estación en Elysium OS, practicar los comandos básicos de la terminal Linux y revisar el estado general del sistema sin alterar servicios críticos."
			},
			{
				"etiqueta": "03 / 03 · AVISO DEL TURNO",
				"texto": "Antes de cerrar el turno, revisa la anomalía registrada en chequeo_red.log y analiza los metadatos de captura_auditoria_01.jpg. Abre MoviHistoria en el escritorio para seguir tu guía paso a paso."
			}
		]
	},
	2: {
		"encabezado": "TURNO — DÍA 2 · OPERADOR ALFA-7 (NIVEL 2)",
		"bloques": [
			{
				"etiqueta": "01 / 02 · ASCENSO DE PERMISOS",
				"texto": "Ascenso confirmado: tu cuenta ha sido promovida a operador (operador@elysium-s7) con grupos operador y soporte. Ya tienes acceso a /home/operador, /var/log/auth.log y /etc/ufw/user.rules."
			},
			{
				"etiqueta": "02 / 02 · OBJETIVO DEL DÍA 2",
				"texto": "Se detectó actividad anómala desde 10.7.0.15 hacia el puerto 2323. Abre Konsole y MoviHistoria para iniciar la Fase 1 de auditoría e infiltración."
			}
		]
	},
	3: {
		"encabezado": "TURNO — DÍA 3 · FORENSE Y ARCHIVOS OCULTOS",
		"bloques": [
			{
				"etiqueta": "01 / 03 · ACCESO ELEVADO: GRUPO SECTOR7",
				"texto": "Tu cuenta operador ha sido incorporada al grupo sector7 (grupos: operador, soporte, sector7). Ya tienes lectura sobre los archivos de evidencia en /sector7/, mientras que /root/ continúa restringido para niveles superiores."
			},
			{
				"etiqueta": "02 / 03 · ARCHIVOS OCULTOS Y RASTROS",
				"texto": "La auditoría detectó archivos ocultos y rastros borrados a medias en /sector7 y /tmp. Tendrás que usar herramientas forenses (find, head, tail, wc, file y strings) para reconstruir lo ocurrido antes del turno."
			},
			{
				"etiqueta": "03 / 03 · ADVERTENCIA DEL TURNO",
				"texto": "El intruso sabe que lo estás buscando y mantiene presión directa sobre NODE-S7. Espera interrupciones en vivo dentro de Konsole que afectarán la Integridad y el nivel de Amenaza."
			}
		]
	},
	4: {
		"encabezado": "TURNO — DÍA 4 · CRIPTOGRAFÍA Y OFUSCACIÓN",
		"bloques": [
			{
				"etiqueta": "01 / 03 · ASCENSO A AUDITOR NIVEL 3",
				"texto": "Ascenso confirmado: tu sesión ahora opera como auditor (grupos: auditor, sector7, operador, soporte). El directorio /root/ permanece restringido para los días finales de la semana."
			},
			{
				"etiqueta": "02 / 03 · CANALES CIFRADOS EN /sector7/cripto/",
				"texto": "La auditoría localizó tráfico y notas codificadas dentro de /sector7/cripto/. Necesitarás combinar base64, tr (ROT13), sort | uniq y diff para reconstruir la comunicación oculta."
			},
			{
				"etiqueta": "03 / 03 · OFUSCACIÓN DEL PROYECTO INTERNO",
				"texto": "Advertencia: el intruso no solo oculta comandos; está ofuscando los nombres reales del proyecto interno para impedir que rastrees su origen. Mantén bajo control la Amenaza y protege la Integridad."
			}
		]
	},
	5: {
		"encabezado": "TURNO — DÍA 5 · EL TRAIDOR INTERNO",
		"bloques": [
			{
				"etiqueta": "01 / 03 · CIERRE DEL ANÁLISIS CIFRADO",
				"texto": "Tu reporte cifrado del Día 4 ya quedó asegurado. Sin embargo, el último bloque descifrado dejó una duda grave: alguien borró la autorización original de Q-PROJECT desde adentro."
			},
			{
				"etiqueta": "02 / 03 · MANIPULACIÓN INTERNA CONFIRMADA",
				"texto": "Las pistas ya no apuntan únicamente a la IP externa 10.7.0.15. Existen indicios claros de que un usuario con credenciales válidas dentro de Elysium alteró configuraciones y registros del comité."
			},
			{
				"etiqueta": "03 / 03 · MISIÓN: FIRMAS Y TAREAS PROGRAMADAS",
				"texto": "Audita usuarios, tareas en /etc/cron.d, hashes SHA-256 y accesos del comité antes de que borren más pruebas. Construye tu expediente usando > y >> para no perder evidencia."
			}
		]
	},
	6: {
		"encabezado": "TURNO — DÍA 6 · CONTENCIÓN AVANZADA",
		"bloques": [
			{
				"etiqueta": "01 / 03 · PURGA NOCTURNA ACTIVADA",
				"texto": "Alerta en NODE-S7: se activó un script de purga nocturna (/opt/elysium-suite/limpiador_qproject.sh) programado para eliminar tus reportes y registros de auditoría."
			},
			{
				"etiqueta": "02 / 03 · RESGUARDO, PERMISOS Y PROCESOS",
				"texto": "Tu objetivo hoy es crear una bóveda segura, neutralizar el proceso limpiador (ps, chmod, kill), respaldar tu expediente del Día 5 y aislar la evidencia crítica antes de que desaparezca."
			},
			{
				"etiqueta": "03 / 03 · ACCESO FINAL EN EL DÍA 7",
				"texto": "Advertencia: el directorio /root/ aún permanece sellado. El acceso total a /root/ y el archivo maestro se liberarán únicamente en el Día 7."
			}
		]
	},
	7: {
		"encabezado": "TURNO FINAL — DÍA 7 · LA VERDAD DE QUIMERA",
		"bloques": [
			{
				"etiqueta": "01 / 03 · ELEVACIÓN FINAL: ROOT (NIVEL 4)",
				"texto": "Elevación confirmada: tu sesión opera ahora como root (root@elysium-s7) con acceso total a los grupos root, auditor, sector7, operador y soporte."
			},
			{
				"etiqueta": "02 / 03 · APERTURA DEL DIRECTORIO /root/",
				"texto": "Las barreras de /root/ han caído. Adentro aguarda el archivo maestro de Proyecto Quimera junto con las pruebas binarias, metadatos EXIF y registros originales del comité."
			},
			{
				"etiqueta": "03 / 03 · ÚLTIMA JORNADA · 20 PASOS",
				"texto": "Esta es la jornada final de la semana. Integra todo lo aprendido en 20 pasos para descifrar la verdad, sellar el expediente maestro con SHA-256 y cerrar la investigación."
			}
		]
	}
}

@onready var label_encabezado: Label = %LabelEncabezado
@onready var label_etiqueta_bloque: Label = %LabelEtiquetaBloque
@onready var texto_narrativo: RichTextLabel = %TextoNarrativo
@onready var label_indicador: Label = %LabelIndicador
@onready var boton_saltar: Button = %BotonSaltar
@onready var boton_siguiente: Button = %BotonSiguiente
@onready var capa_transicion: ColorRect = %CapaTransicion
@onready var panel_memo: PanelContainer = %PanelMemo

var _dia_actual: int = 1
var _bloques: Array = []
var _indice_bloque: int = 0
var _total_caracteres: int = 0
var _progreso_caracteres: float = 0.0
var _escribiendo: bool = false
var _transicion_en_curso: bool = false


func _ready() -> void:
	if get_tree() != null and get_tree().has_meta("dia_campana"):
		_dia_actual = maxi(1, int(get_tree().get_meta("dia_campana")))
	elif has_node("/root/GestorProgreso"):
		_dia_actual = maxi(1, int(GestorProgreso.dia_actual))
	if has_node("/root/GestorProgreso"):
		GestorProgreso.establecer_dia(_dia_actual)

	var datos_dia: Dictionary = DATOS_INTRO.get(_dia_actual, DATOS_INTRO[1]) as Dictionary
	if is_instance_valid(label_encabezado):
		if DATOS_INTRO.has(_dia_actual):
			label_encabezado.text = str(datos_dia.get("encabezado", "INDUCCIÓN — DÍA %d · OPERADOR ALFA-7" % _dia_actual))
		else:
			label_encabezado.text = "TURNO — DÍA %d · OPERADOR ALFA-7" % _dia_actual

	_bloques = datos_dia.get("bloques", []) as Array

	if is_instance_valid(boton_siguiente):
		boton_siguiente.pressed.connect(_on_siguiente_pressed)
	if is_instance_valid(boton_saltar):
		boton_saltar.pressed.connect(_ir_al_escritorio)
	if is_instance_valid(panel_memo):
		panel_memo.gui_input.connect(_on_panel_gui_input)
	if is_instance_valid(texto_narrativo):
		texto_narrativo.gui_input.connect(_on_panel_gui_input)

	_mostrar_bloque(0)

	if is_instance_valid(capa_transicion):
		capa_transicion.visible = true
		capa_transicion.modulate.a = 1.0
		var tween: Tween = create_tween()
		tween.tween_property(capa_transicion, "modulate:a", 0.0, DURACION_FADE).set_trans(Tween.TRANS_SINE)

	if is_instance_valid(boton_siguiente):
		boton_siguiente.grab_focus()


func _process(delta: float) -> void:
	if not _escribiendo or _transicion_en_curso:
		return
	_progreso_caracteres += delta / VELOCIDAD_ESCRITURA
	var visibles: int = mini(int(_progreso_caracteres), _total_caracteres)
	if is_instance_valid(texto_narrativo):
		texto_narrativo.visible_characters = visibles
	if visibles >= _total_caracteres:
		_finalizar_escritura()


func _unhandled_input(event: InputEvent) -> void:
	if _transicion_en_curso:
		return
	if event is InputEventKey:
		var ev_key: InputEventKey = event as InputEventKey
		if ev_key.pressed and not ev_key.echo:
			if ev_key.keycode == KEY_SPACE or ev_key.keycode == KEY_ENTER or ev_key.keycode == KEY_KP_ENTER:
				get_viewport().set_input_as_handled()
				if _escribiendo:
					_completar_texto_instante()
				else:
					_on_siguiente_pressed()
			elif ev_key.keycode == KEY_ESCAPE:
				get_viewport().set_input_as_handled()
				_ir_al_escritorio()


func _on_panel_gui_input(event: InputEvent) -> void:
	if _transicion_en_curso:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and _escribiendo:
			_completar_texto_instante()


func _mostrar_bloque(indice: int) -> void:
	if _bloques.is_empty():
		_ir_al_escritorio()
		return

	_indice_bloque = clampi(indice, 0, _bloques.size() - 1)
	var bloque: Dictionary = _bloques[_indice_bloque] as Dictionary
	var texto: String = str(bloque.get("texto", ""))
	var etiqueta: String = str(bloque.get("etiqueta", "%02d / %02d" % [_indice_bloque + 1, _bloques.size()]))

	if is_instance_valid(label_etiqueta_bloque):
		label_etiqueta_bloque.text = etiqueta

	if is_instance_valid(texto_narrativo):
		texto_narrativo.text = texto
		texto_narrativo.visible_characters = 0
		_total_caracteres = texto_narrativo.get_total_character_count()
		if _total_caracteres <= 0:
			_total_caracteres = texto.length()

	_progreso_caracteres = 0.0
	_escribiendo = true

	if is_instance_valid(label_indicador):
		label_indicador.text = "Clic o Espacio/Enter para completar"

	if is_instance_valid(boton_siguiente):
		if _indice_bloque >= _bloques.size() - 1:
			boton_siguiente.text = "[ INICIAR TURNO ]"
		else:
			boton_siguiente.text = "[ SIGUIENTE ]"


func _completar_texto_instante() -> void:
	if is_instance_valid(texto_narrativo):
		texto_narrativo.visible_characters = -1
	_finalizar_escritura()


func _finalizar_escritura() -> void:
	_escribiendo = false
	if is_instance_valid(texto_narrativo):
		texto_narrativo.visible_characters = -1
	if is_instance_valid(label_indicador):
		if _indice_bloque >= _bloques.size() - 1:
			label_indicador.text = "Listo para iniciar turno"
		else:
			label_indicador.text = "Espacio/Enter o [ SIGUIENTE ] para continuar"


func _on_siguiente_pressed() -> void:
	if _transicion_en_curso:
		return
	if _indice_bloque >= _bloques.size() - 1:
		_ir_al_escritorio()
	else:
		_mostrar_bloque(_indice_bloque + 1)


func _ir_al_escritorio() -> void:
	if _transicion_en_curso:
		return
	_transicion_en_curso = true

	if is_instance_valid(boton_siguiente):
		boton_siguiente.disabled = true
	if is_instance_valid(boton_saltar):
		boton_saltar.disabled = true

	if is_instance_valid(capa_transicion):
		capa_transicion.visible = true
		var tween: Tween = create_tween()
		tween.tween_property(capa_transicion, "modulate:a", 1.0, DURACION_FADE).set_trans(Tween.TRANS_SINE)
		await tween.finished

	if has_node("/root/GestorProgreso"):
		GestorProgreso.establecer_dia(_dia_actual)
	if get_tree() != null:
		get_tree().set_meta("dia_campana", _dia_actual)
		var escena_destino: String = ESCENA_LOGIN_SO if _dia_actual == 1 else ESCENA_ESCRITORIO
		get_tree().change_scene_to_file(escena_destino)
