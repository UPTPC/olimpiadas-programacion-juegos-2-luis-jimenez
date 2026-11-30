extends Node

const RUTA_LOGROS: String = "user://logros.save"
const RUTA_SONIDO_EXITO: String = "res://assets/audio/sfx/exito.wav"

const ORDEN_LOGROS_BASE: Array[String] = [
	"empleado_del_mes",
	"voz_de_alarma",
	"forense",
	"lector_empedernido",
	"operador_eficiente",
	"clic_rapido",
	"auditor_implacable",
	"teclado_de_acero"
]

const ID_LOGRO_ESPECIAL: String = "ojo_de_quimera"

const CATALOGO_LOGROS: Dictionary = {
	"empleado_del_mes": {
		"nombre": "El Empleado del Mes",
		"descripcion": "Obtener el Final Corporativo.",
		"categoria": "General"
	},
	"voz_de_alarma": {
		"nombre": "Voz de Alarma",
		"descripcion": "Obtener el Final Hacker.",
		"categoria": "General"
	},
	"forense": {
		"nombre": "Forense",
		"descripcion": "Usar el comando analizar en la foto y descubrir los metadatos.",
		"categoria": "General"
	},
	"lector_empedernido": {
		"nombre": "Lector Empedernido",
		"descripcion": "Leer todos los archivos de la partida (incluyendo los de relleno).",
		"categoria": "General"
	},
	"operador_eficiente": {
		"nombre": "Operador Eficiente",
		"descripcion": "Terminar el juego en Modo Operador con más del 80% de integridad.",
		"categoria": "Modo Operador"
	},
	"clic_rapido": {
		"nombre": "Clic Rápido",
		"descripcion": "Terminar la partida en Modo Operador en menos de 10 minutos.",
		"categoria": "Modo Operador"
	},
	"auditor_implacable": {
		"nombre": "Auditor Implacable",
		"descripcion": "Obtener cualquiera de los dos finales jugando en Modo Auditor.",
		"categoria": "Modo Auditor"
	},
	"teclado_de_acero": {
		"nombre": "Teclado de Acero",
		"descripcion": "Completar el juego en Modo Auditor usando el comando ayuda máximo 1 vez.",
		"categoria": "Modo Auditor"
	},
	"ojo_de_quimera": {
		"nombre": "El Ojo de Quimera",
		"descripcion": "Desbloquea los 8 trofeos anteriores para completar el 100%.",
		"categoria": "Especial"
	}
}

var logros_desbloqueados: Dictionary = {}
var reproductor_sonido: AudioStreamPlayer
var capa_notificacion: CanvasLayer
var panel_notificacion: PanelContainer
var etiqueta_nombre_logro: Label
var cola_notificaciones: Array[String] = []
var mostrando_notificacion: bool = false
var tween_notificacion: Tween = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_inicializar_audio()
	_inicializar_ui_notificacion()
	cargar_logros()

func _inicializar_audio() -> void:
	reproductor_sonido = AudioStreamPlayer.new()
	reproductor_sonido.bus = &"SFX"
	reproductor_sonido.stream = load(RUTA_SONIDO_EXITO)
	add_child(reproductor_sonido)

func _inicializar_ui_notificacion() -> void:
	capa_notificacion = CanvasLayer.new()
	capa_notificacion.layer = 90
	add_child(capa_notificacion)

	var raiz_ui: Control = Control.new()
	raiz_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa_notificacion.add_child(raiz_ui)

	panel_notificacion = PanelContainer.new()
	panel_notificacion.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel_notificacion.offset_left = -360.0
	panel_notificacion.offset_top = 20.0
	panel_notificacion.offset_right = -20.0
	panel_notificacion.offset_bottom = 96.0
	panel_notificacion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_notificacion.visible = false
	panel_notificacion.modulate.a = 0.0

	var estilo: StyleBoxFlat = StyleBoxFlat.new()
	estilo.bg_color = Color(0.05, 0.08, 0.11, 0.94)
	estilo.border_width_left = 2
	estilo.border_width_top = 2
	estilo.border_width_right = 2
	estilo.border_width_bottom = 2
	estilo.border_color = Color(0.0, 1.0, 0.4, 0.9)
	estilo.corner_radius_top_left = 4
	estilo.corner_radius_top_right = 4
	estilo.corner_radius_bottom_right = 4
	estilo.corner_radius_bottom_left = 4
	panel_notificacion.add_theme_stylebox_override("panel", estilo)
	raiz_ui.add_child(panel_notificacion)

	var margen: MarginContainer = MarginContainer.new()
	margen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margen.add_theme_constant_override("margin_left", 14)
	margen.add_theme_constant_override("margin_top", 10)
	margen.add_theme_constant_override("margin_right", 14)
	margen.add_theme_constant_override("margin_bottom", 10)
	panel_notificacion.add_child(margen)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 4)
	margen.add_child(vbox)

	var etiqueta_encabezado: Label = Label.new()
	etiqueta_encabezado.mouse_filter = Control.MOUSE_FILTER_IGNORE
	etiqueta_encabezado.text = "¡LOGRO DESBLOQUEADO!"
	etiqueta_encabezado.add_theme_color_override("font_color", Color(0.0, 1.0, 0.4, 1.0))
	vbox.add_child(etiqueta_encabezado)

	etiqueta_nombre_logro = Label.new()
	etiqueta_nombre_logro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	etiqueta_nombre_logro.text = ""
	etiqueta_nombre_logro.add_theme_color_override("font_color", Color(1.0, 0.9, 0.35, 1.0))
	etiqueta_nombre_logro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(etiqueta_nombre_logro)

func cargar_logros() -> void:
	logros_desbloqueados.clear()
	for id_logro in CATALOGO_LOGROS.keys():
		logros_desbloqueados[id_logro] = false

	if not FileAccess.file_exists(RUTA_LOGROS):
		return

	var archivo: FileAccess = FileAccess.open(RUTA_LOGROS, FileAccess.READ)
	if archivo == null:
		return

	var json := JSON.new()
	if json.parse(archivo.get_as_text()) == OK and json.data is Dictionary:
		var datos: Dictionary = json.data
		for id_logro in CATALOGO_LOGROS.keys():
			if datos.has(id_logro):
				logros_desbloqueados[id_logro] = bool(datos[id_logro])
	archivo.close()

func guardar_logros() -> void:
	var archivo: FileAccess = FileAccess.open(RUTA_LOGROS, FileAccess.WRITE)
	if archivo != null:
		archivo.store_string(JSON.stringify(logros_desbloqueados))
		archivo.close()

func esta_desbloqueado(id_logro: String) -> bool:
	return bool(logros_desbloqueados.get(id_logro, false))

func obtener_total_logros() -> int:
	return CATALOGO_LOGROS.size()

func obtener_conteo_desbloqueados() -> int:
	var total: int = 0
	for id_logro in CATALOGO_LOGROS.keys():
		if esta_desbloqueado(id_logro):
			total += 1
	return total

func todos_base_desbloqueados() -> bool:
	for id_logro in ORDEN_LOGROS_BASE:
		if not esta_desbloqueado(id_logro):
			return false
	return true

func desbloquear_logro(id_logro: String) -> bool:
	if not CATALOGO_LOGROS.has(id_logro):
		return false
	if esta_desbloqueado(id_logro):
		return false

	logros_desbloqueados[id_logro] = true
	guardar_logros()

	if is_instance_valid(reproductor_sonido) and reproductor_sonido.stream != null:
		reproductor_sonido.play()

	var nombre_logro: String = str(CATALOGO_LOGROS[id_logro]["nombre"])
	_encolar_notificacion(nombre_logro)

	if id_logro != ID_LOGRO_ESPECIAL and todos_base_desbloqueados():
		desbloquear_logro(ID_LOGRO_ESPECIAL)

	return true

func _encolar_notificacion(nombre_logro: String) -> void:
	cola_notificaciones.append(nombre_logro)
	if not mostrando_notificacion:
		_mostrar_siguiente_notificacion()

func _mostrar_siguiente_notificacion() -> void:
	if cola_notificaciones.is_empty():
		mostrando_notificacion = false
		return

	mostrando_notificacion = true
	var nombre_actual: String = cola_notificaciones.pop_front()

	if is_instance_valid(etiqueta_nombre_logro):
		etiqueta_nombre_logro.text = nombre_actual

	if is_instance_valid(panel_notificacion):
		if is_instance_valid(tween_notificacion) and tween_notificacion.is_running():
			tween_notificacion.kill()

		panel_notificacion.visible = true
		panel_notificacion.modulate.a = 0.0

		tween_notificacion = create_tween()
		tween_notificacion.tween_property(panel_notificacion, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_SINE)
		tween_notificacion.tween_interval(2.8)
		tween_notificacion.tween_property(panel_notificacion, "modulate:a", 0.0, 0.35).set_trans(Tween.TRANS_SINE)
		tween_notificacion.finished.connect(func() -> void:
			if is_instance_valid(panel_notificacion):
				panel_notificacion.visible = false
			_mostrar_siguiente_notificacion()
		)
