extends Control

# Referencias directas a los nodos de la interfaz usando nombres únicos (%)
@onready var vista_terminal: RichTextLabel = %VistaTerminal
@onready var entrada_comando: LineEdit = %EntradaComando
@onready var barra_integridad: ProgressBar = %BarraIntegridad
@onready var barra_amenaza: ProgressBar = %BarraAmenaza
@onready var lista_archivos: ItemList = %ListaArchivos
@onready var etiqueta_estado: Label = %EtiquetaEstado
@onready var audio_tecleo: AudioStreamPlayer = %AudioTecleo
@onready var audio_error: AudioStreamPlayer = %AudioError
@onready var audio_exito: AudioStreamPlayer = %AudioExito
@onready var audio_correo: AudioStreamPlayer = %AudioCorreo
@onready var margen_principal: MarginContainer = $Fondo/MargenPrincipal
@onready var prompt_terminal: Label = %PromptTerminal
@onready var prologo_overlay: MarginContainer = %PrologoOverlay
@onready var texto_prologo: RichTextLabel = %TextoPrologo
@onready var pista_prologo: Label = %PistaPrologo

# --- Escena Modular del Menú de Pausa ---
const PAUSA: PackedScene = preload("res://scenes/pausa.tscn")

# --- Colores de la Lista de Archivos ---
const COLOR_HISTORIA = Color(0.5, 1.0, 0.5) # Verde claro
const COLOR_DATOS = Color(1.0, 0.7, 0.0)    # Naranja/Amarillo

# --- Lista de Archivos Visibles ---
var archivos_visibles: Array[String] = []

# --- Control de Evidencia Bloqueada (Anti-Spam) ---
var ips_bloqueadas: Array[String] = []
var puertos_cerrados: Array[String] = []
var claves_usadas: Array[String] = []

# --- Estado del Juego y Temporizadores ---
enum EstadoJornada {
	INICIO_LECTURA,
	SENALES_INTRUSION,
	OPERACION_ACTIVA,
	INTERVENCION_CRITICA,
	JORNADA_COMPLETADA
}
var estado_jornada: EstadoJornada = EstadoJornada.INICIO_LECTURA
var juego_iniciado: bool = false
var juego_terminado: bool = false
var decisiones_disponibles: bool = false
var amenaza_congelada: bool = false
var typewriter_tween: Tween = null
var pulso_intrusion_tween: Tween = null
const DIA_MAXIMO_IMPLEMENTADO: int = 4
var modo_debug: bool = true
var esperando_fin_juego: bool = false
var en_creditos: bool = false
var prologo_activo: bool = false
var arranque_activo: bool = false
var prologo_saltado: bool = false
var prologo_avanzar_solicitado: bool = false
var prologo_tween: Tween = null

var nivel_amenaza: float = 0.0
var nivel_integridad: float = 100.0
var tiempo_juego: float = 0.0

@export_group("Velocidad de Extracción")
## Velocidad base de avance de la barra de extracción (% por segundo) con multiplicador 1.0x.
@export var velocidad_base: float = 0.6
## Reducción del multiplicador de velocidad al acertar una acción defensiva (ej. 0.15 = -15%).
@export var paso_acierto: float = 0.15
## Aumento del multiplicador de velocidad al fallar una acción/comando (ej. 0.20 = +20%).
@export var paso_fallo: float = 0.20
## Tope mínimo del multiplicador de velocidad (nunca se detiene por completo).
@export var velocidad_minima: float = 0.4
## Tope máximo del multiplicador de velocidad (evita que sea imposible remontar).
@export var velocidad_maxima: float = 2.2

var multiplicador_extraccion: float = 1.0
var velocidad_extraccion: float = 0.6
const PENALIZACION_INTEGRIDAD: float = 5.0

# --- Aleatoriedad de IPs, Puertos y Burlas del Hacker ---
var IPs_POSIBLES: Array[String] = ["192.168.1.50", "10.0.0.45", "172.16.0.99", "192.168.4.77"]
var PUERTOS_POSIBLES: Array[String] = ["443", "80", "8080", "22"]
var ip_real_actual: String = ""
var puerto_real_actual: String = ""

var BURLAS_HACKER_DEFENSA: Array[String] = [
	"[color=purple][INTRUSO]: Buen intento, pero sigo adentro.[/color]\n\n",
	"[color=purple][INTRUSO]: ¿Eso es todo tu cortafuegos? Lento, operador, muy lento.[/color]\n\n",
	"[color=purple][INTRUSO]: Cortas un cable y yo abro tres túneles más.[/color]\n\n",
	"[color=purple][INTRUSO]: Tu cortafuegos es un chiste corporativo.[/color]\n\n",
	"[color=purple][INTRUSO]: Sigue parchando a ciegas, me haces el trabajo más divertido.[/color]\n\n",
	"[color=purple][INTRUSO]: ¿Te pagan horas extras por defender a quienes te van a borrar la memoria?[/color]\n\n",
	"[color=purple][INTRUSO]: Cada segundo que pierdes leyendo basura, estoy más cerca del núcleo.[/color]\n\n"
]

# --- Sistema de Disparadores Narrativos (Opción C) ---
# Registro de archivos ya desbloqueados por la cadena narrativa (evita duplicados)
var archivos_descubiertos: Array[String] = []
var archivos_leidos: Array[String] = []
var usos_ayuda: int = 0

const ARCHIVOS_LECTURA_COMPLETA: Array[String] = [
	"manual_elysium", "log_borrado", "manual_comandos",
	"log_acceso_01", "log_puerto_443", "foto_servidor.jpg", "metadatos_foto",
	"correo_cientifico_1", "log_respaldo_9999", "correo_cientifico_2",
	"correo_urgente_jefe", "log_corrupto_02", "chat_interceptado",
	"expediente_borrado", "reporte_sujetos", "quimera_maestro"
]

# Orden de rescate: el temporizador anti-estancamiento fuerza el primer archivo pendiente
var SECUENCIA_RESCATE: Array[String] = [
	"log_acceso_01", "log_puerto_443", "correo_cientifico_1", "correo_cientifico_2"
]

# Comandos reconocidos: reinician el temporizador de inactividad
var COMANDOS_VALIDOS: Array[String] = [
	"cerrar", "operar", "continuar", "help", "man", "ping", "traceroute", "aislar", "bloquear",
	"descifrar", "parchear", "validar", "blindar", "liberar", "clear",
	"ls", "cd", "cat", "head", "tail", "find", "tree", "history", "echo", "touch", "mkdir", "rm", "cp", "mv",
	"file", "pwd", "whoami", "id", "hostname", "uname", "ps", "kill", "ip", "ifconfig",
	"nmap", "netstat", "ss", "ufw", "iptables", "crontab", "env", "chmod", "chown", "stat", "cut", "date",
	"ssh", "sudo", "enum4linux", "exit", "logout", "exiftool",
	"sellar", "desbloquear", "base64", "tr", "wc", "sort", "uniq", "strings", "md5sum", "sha256sum",
	"rot13", "grep", "correlacionar", "cruzar", "extraer", "capturar", "resolver", "verificar", "marcar"
]

# --- Puzzle Único de Bloqueo de Canal (Base64 / Doble Clic) ---
const TOKEN_PUZZLE_BASE64: String = "U0VDVE9SNy1TU0g="
const TOKEN_PUZZLE_CLAVE: String = "SECTOR7-SSH"
const TOKENS_CANDIDATOS_PUZZLE: Array[String] = ["ELYSIUM-00", "SECTOR7-SSH", "QUIMERA-99"]
var puzzle_sellar_activo: bool = false
var puzzle_sellar_resuelto: bool = false
var puzzle_logs_activo: bool = false
var puzzle_logs_resuelto: bool = false
var exif_captura_inspeccionada: bool = false
var exif_camara_inspeccionada: bool = false

const TIEMPO_RESCATE: float = 45.0
var tiempo_inactividad: float = 0.0

# --- Ruido Ambiental Periódico ---
const INTERVALO_RUIDO: float = 20.0
var tiempo_ruido: float = 0.0
var ARCHIVOS_RUIDO: Array[String] = [
	"memo_cafeteria", "log_mantenimiento", "manual_impresora", "audio_estatica", "correo_vacaciones"
]

# --- Sistema de Cooldown ---
var cooldown_bloqueo: float = 0.0
var cooldown_aislar: float = 0.0
var cooldown_ping: float = 0.0
var cooldown_token: float = 0.0

# --- Temporizadores y Banderas del Hacker ---
var tiempo_hacker: float = 0.0
var hacker_msg_1: bool = false
var hacker_msg_2: bool = false
const DatosIncidentesScript = preload("res://scripts/datos_incidentes.gd")
const DatosCapacitacionDia1Script = preload("res://scripts/datos_capacitacion_dia1.gd")
const Dia1DatosScript = preload("res://scripts/dia_1_datos.gd")
const Dia2DatosScript = preload("res://scripts/dia_2_datos.gd")
const ConsolaAnimadaScript = preload("res://scripts/consola_animada.gd")
const ComandosAvanzadosScript = preload("res://scripts/comandos_avanzados.gd")
const ShellLinuxScript = preload("res://scripts/shell_linux.gd")
const AutocompletadoTerminalScript = preload("res://scripts/autocompletado_terminal.gd")
var shell_linux: ShellLinuxScript = null
var autocompletado_terminal: AutocompletadoTerminalScript = AutocompletadoTerminalScript.new()
var _historial_comandos: Array[String] = []
var _indice_historial: int = -1
var _borrador_historial: String = ""
var _ultimo_frame_tab: int = -1

var hacker_msg_3: bool = false
var hacker_msg_4: bool = false
var modo_incidente_activo: bool = false
var incidente_actual_id: String = ""
var incidente_actual_datos: Dictionary = {}
var dia1_resueltos: Array[String] = []
var dia1_pasos_previos: Array[String] = []
var dia2_completado: bool = false
var dia2_paso_desbloqueado: int = 0
var dia2_fases_comandos_mostradas: Array[String] = []
var dia2_reacciones_emitidas: Array[String] = []
var dia3_completado: bool = false
var dia3_paso_desbloqueado: int = 0
var dia3_fases_comandos_mostradas: Array[String] = []
var dia3_reacciones_emitidas: Array[String] = []
var dia3_ssh_verificado: bool = false
var dia3_b64_resuelto: bool = false
var dia3_rot13_resuelto: bool = false
var dia3_sudo_auditado: bool = false
var dia3_grep_resuelto: bool = false
var dia3_enum_verificado: bool = false
var dia3_nmap_verificado: bool = false
var dia3_exif_volcado: bool = false
var dia3_ruta_red: String = "puerto"
var dia4_completado: bool = false
var dia4_etapa: int = 0
var dia4_reacciones_emitidas: Array[String] = []
var dia4_fallos_token: int = 0
var dia4_tiempo_espera_token: float = 0.0
var dia4_pista_token_mostrada: bool = false
var transicion_dia_en_curso: bool = false
var esperando_tecla_fin_dia: bool = false
var dia_pendiente_modal: int = 0
var esperando_tecla_transicion_dia: bool = false
var tecla_transicion_dia_pulsada: bool = false
var brecha_70_disparada: bool = false
const INTERVALO_PARPADEO_70: float = 5.5
const INTERVALO_INTERVENCION_70: float = 11.0
var tiempo_parpadeo_70: float = 0.0
var tiempo_intervencion_70: float = 0.0
var intervencion_70_indice: int = 0
var intervencion_70_activa: bool = false
var placeholder_previo_70: String = ""
var panel_dia_completado: PanelContainer = null
var etiqueta_titulo_dia_completado: Label = null
var boton_repetir_dia: Button = null
var boton_guardar_salir_dia: Button = null
var boton_siguiente_dia: Button = null
var consola_animada: ConsolaAnimadaScript = null
var sesion_ssh_activa: bool = false
var sesion_ssh_usuario: String = ""
var sesion_ssh_host: String = ""

class FondoRejillaRetro extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 10.0 or h <= 10.0:
			return
		var paso: float = 28.0
		var c_grid: Color = Color(0.11, 0.34, 0.32, 0.13)
		var x: float = 0.0
		while x <= w:
			draw_line(Vector2(x, 0.0), Vector2(x, h), c_grid, 1.0)
			x += paso
		var y: float = 0.0
		while y <= h:
			draw_line(Vector2(0.0, y), Vector2(w, y), c_grid, 1.0)
			y += paso


class MarcoEsquinerosRetro extends Control:
	var color_esquina: Color = Color(0.24, 0.88, 0.96, 0.88)
	var largo: float = 10.0

	func _init(p_color: Color = Color(0.24, 0.88, 0.96, 0.88), p_largo: float = 10.0) -> void:
		color_esquina = p_color
		largo = p_largo
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w < 24.0 or h < 20.0:
			return
		var g: float = 2.0
		draw_polyline(PackedVector2Array([Vector2(0.0, largo), Vector2.ZERO, Vector2(largo, 0.0)]), color_esquina, g)
		draw_polyline(PackedVector2Array([Vector2(w - largo, 0.0), Vector2(w, 0.0), Vector2(w, largo)]), color_esquina, g)
		draw_polyline(PackedVector2Array([Vector2(0.0, h - largo), Vector2(0.0, h), Vector2(largo, h)]), color_esquina, g)
		draw_polyline(PackedVector2Array([Vector2(w - largo, h), Vector2(w, h), Vector2(w, h - largo)]), color_esquina, g)


class BarraSegmentadaRetro extends Control:
	var _porcentaje: float = 100.0
	var _segmentos: int = 20
	var _modo_amenaza: bool = false

	func _init(p_modo_amenaza: bool = false) -> void:
		_modo_amenaza = p_modo_amenaza
		_porcentaje = 0.0 if p_modo_amenaza else 100.0
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func establecer_porcentaje(valor: float) -> void:
		var nuevo: float = clampf(valor, 0.0, 100.0)
		if is_equal_approx(nuevo, _porcentaje):
			return
		_porcentaje = nuevo
		queue_redraw()

	static func calcular_color_amenaza(valor: float) -> Color:
		var v: float = clampf(valor, 0.0, 100.0)
		var c_bajo: Color = Color(0.15, 0.90, 0.72, 0.96)
		var c_medio: Color = Color(0.98, 0.82, 0.20, 0.96)
		var c_alto: Color = Color(1.0, 0.48, 0.14, 0.96)
		var c_critico: Color = Color(1.0, 0.20, 0.24, 0.98)
		if v <= 35.0:
			return c_bajo.lerp(c_medio, v / 35.0)
		if v <= 70.0:
			return c_medio.lerp(c_alto, (v - 35.0) / 35.0)
		return c_alto.lerp(c_critico, (v - 70.0) / 30.0)

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 20.0 or h <= 8.0:
			return
		var color_activo: Color = Color(0.20, 0.96, 0.58, 0.95)
		var color_borde: Color = Color(0.16, 0.56, 0.52, 0.78)
		if _modo_amenaza:
			color_activo = calcular_color_amenaza(_porcentaje)
			color_borde = color_borde.lerp(color_activo, clampf(_porcentaje / 100.0, 0.0, 0.85))
		elif _porcentaje <= 30.0:
			color_activo = Color(0.98, 0.28, 0.28, 0.95)
		elif _porcentaje <= 70.0:
			color_activo = Color(0.98, 0.65, 0.16, 0.95)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.015, 0.032, 0.038, 0.98), true)
		draw_rect(Rect2(Vector2.ZERO, size), color_borde, false, 1.0)
		var pad: float = 3.0
		var gap: float = 2.0
		var ancho_util: float = maxf(10.0, w - pad * 2.0 - gap * float(_segmentos - 1))
		var ancho_seg: float = ancho_util / float(_segmentos)
		var alto_seg: float = maxf(4.0, h - pad * 2.0)
		var activos: int = int(roundf((_porcentaje / 100.0) * float(_segmentos)))
		var color_inactivo: Color = Color(0.06, 0.14, 0.16, 0.85)
		for i: int in range(_segmentos):
			var sx: float = pad + float(i) * (ancho_seg + gap)
			var col: Color = color_activo if i < activos else color_inactivo
			draw_rect(Rect2(sx, pad, ancho_seg, alto_seg), col, true)


var _barra_superior_retro: Control = null
var _barra_inferior_retro: Control = null
var _etiqueta_cabecera_dia: RichTextLabel = null
var _etiqueta_pie_nodos: Label = null
var _titulo_consola_retro: Label = null
var _boton_ejecutar: Button = null
var _marco_prompt_retro: Control = null
var _barra_segmentada_retro: BarraSegmentadaRetro = null
var _etiqueta_porcentaje_integridad: Label = null
var _fila_segmentada_amenaza: Control = null
var _barra_amenaza_segmentada: BarraSegmentadaRetro = null
var _etiqueta_porcentaje_amenaza: Label = null
var _etiqueta_amenaza_nivel: RichTextLabel = null
var _texto_estadisticas_retro: RichTextLabel = null
var _bloque_objetivos_dia1: Control = null
var _titulo_objetivos_dia1: Label = null
var _texto_objetivos_dia1: RichTextLabel = null
var _etiqueta_footer_retro: RichTextLabel = null


func _crear_stylebox_crt(bg: Color, border: Color, borde_px: int = 1, radio: int = 6, pad_x: int = 10, pad_y: int = 8) -> StyleBoxFlat:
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


func _estilizar_boton_crt(boton: Button) -> void:
	if not is_instance_valid(boton):
		return
	boton.add_theme_stylebox_override("normal", _crear_stylebox_crt(Color(0.025, 0.050, 0.040, 0.95), Color(0.16, 0.62, 0.42, 0.78), 1, 6, 12, 8))
	boton.add_theme_stylebox_override("hover", _crear_stylebox_crt(Color(0.050, 0.120, 0.088, 0.98), Color(0.24, 0.90, 0.56, 0.92), 1, 6, 12, 8))
	boton.add_theme_stylebox_override("focus", _crear_stylebox_crt(Color(0.045, 0.105, 0.078, 0.98), Color(0.32, 0.96, 0.60, 0.95), 2, 6, 12, 8))
	boton.add_theme_stylebox_override("disabled", _crear_stylebox_crt(Color(0.022, 0.032, 0.028, 0.65), Color(0.16, 0.30, 0.24, 0.40), 1, 6, 12, 8))
	boton.add_theme_color_override("font_color", Color(0.84, 0.97, 0.89, 1.0))
	boton.add_theme_color_override("font_hover_color", Color(0.95, 1.0, 0.97, 1.0))
	boton.add_theme_color_override("font_focus_color", Color(0.95, 1.0, 0.97, 1.0))
	boton.add_theme_color_override("font_disabled_color", Color(0.45, 0.56, 0.50, 0.75))


func _aplicar_estilo_visual_terminal() -> void:
	var fondo: ColorRect = get_node_or_null("Fondo") as ColorRect
	if is_instance_valid(fondo):
		fondo.color = Color(0.031, 0.055, 0.062, 1.0)
		var rejilla: FondoRejillaRetro = FondoRejillaRetro.new()
		fondo.add_child(rejilla)
		fondo.move_child(rejilla, 0)

	_barra_superior_retro = get_node_or_null("%BarraSuperior") as Control
	_barra_inferior_retro = get_node_or_null("%BarraInferior") as Control
	_etiqueta_cabecera_dia = get_node_or_null("%EtiquetaCabeceraDia") as RichTextLabel
	_etiqueta_pie_nodos = get_node_or_null("%EtiquetaPieNodos") as Label
	_titulo_consola_retro = get_node_or_null("%TituloConsola") as Label
	_boton_ejecutar = get_node_or_null("%BotonEjecutar") as Button
	_marco_prompt_retro = get_node_or_null("%MarcoPrompt") as Control
	_etiqueta_porcentaje_integridad = get_node_or_null("%EtiquetaPorcentajeIntegridad") as Label
	_fila_segmentada_amenaza = get_node_or_null("%FilaSegmentadaAmenaza") as Control
	_etiqueta_porcentaje_amenaza = get_node_or_null("%EtiquetaPorcentajeAmenaza") as Label
	_etiqueta_amenaza_nivel = get_node_or_null("%EtiquetaAmenazaNivel") as RichTextLabel
	_texto_estadisticas_retro = get_node_or_null("%TextoEstadisticas") as RichTextLabel
	_bloque_objetivos_dia1 = get_node_or_null("%BloqueObjetivosDia1") as Control
	_titulo_objetivos_dia1 = get_node_or_null("%TituloObjetivosDia1") as Label
	_texto_objetivos_dia1 = get_node_or_null("%TextoObjetivosDia1") as RichTextLabel
	_etiqueta_footer_retro = get_node_or_null("%EtiquetaFooterRetro") as RichTextLabel

	var borde_teal: Color = Color(0.14, 0.56, 0.54, 0.80)
	var borde_cian: Color = Color(0.24, 0.86, 0.94, 0.88)
	var bg_panel: Color = Color(0.020, 0.040, 0.048, 0.96)
	var bg_bloque: Color = Color(0.015, 0.031, 0.038, 0.97)

	if is_instance_valid(_barra_superior_retro):
		_barra_superior_retro.add_theme_stylebox_override("panel", _crear_stylebox_crt(bg_panel, borde_teal, 1, 3, 12, 6))
		_barra_superior_retro.add_child(MarcoEsquinerosRetro.new(borde_cian, 8.0))
	var badge_monitoreo: Control = get_node_or_null("%BadgeMonitoreo") as Control
	if is_instance_valid(badge_monitoreo):
		badge_monitoreo.add_theme_stylebox_override("panel", _crear_stylebox_crt(Color(0.025, 0.068, 0.075, 0.95), Color(0.18, 0.62, 0.66, 0.72), 1, 2, 10, 3))
	if is_instance_valid(_barra_inferior_retro):
		var sb_foot: StyleBoxFlat = _crear_stylebox_crt(Color(0.016, 0.038, 0.044, 0.98), borde_teal, 0, 0, 12, 4)
		sb_foot.border_width_top = 1
		_barra_inferior_retro.add_theme_stylebox_override("panel", sb_foot)

	for nombre_marco: String in ["%MarcoIzquierdo", "%MarcoConsola", "%MarcoDerecho", "%BloqueIntegridad"]:
		var marco: Control = get_node_or_null(nombre_marco) as Control
		if is_instance_valid(marco):
			marco.add_theme_stylebox_override("panel", _crear_stylebox_crt(bg_panel, borde_teal, 1, 3, 10, 8))
			marco.add_child(MarcoEsquinerosRetro.new(borde_cian, 10.0))

	for nombre_sub: String in ["%SubBannerIzq", "%PieNodosPanel", "%BloqueAmenaza", "%BloqueEstadisticas", "%BloqueObjetivosDia1", "%BloqueGuiaComandos"]:
		var sub: Control = get_node_or_null(nombre_sub) as Control
		if is_instance_valid(sub):
			sub.add_theme_stylebox_override("panel", _crear_stylebox_crt(bg_bloque, Color(0.12, 0.44, 0.44, 0.68), 1, 2, 8, 6))

	if is_instance_valid(vista_terminal):
		vista_terminal.add_theme_stylebox_override("normal", _crear_stylebox_crt(Color(0.012, 0.024, 0.030, 0.98), Color(0.10, 0.36, 0.38, 0.65), 1, 2, 12, 10))
		vista_terminal.add_theme_constant_override("line_separation", 4)
		vista_terminal.add_theme_color_override("default_color", Color(0.84, 0.96, 0.88, 1.0))
	if is_instance_valid(lista_archivos):
		lista_archivos.add_theme_stylebox_override("panel", _crear_stylebox_crt(Color(0.012, 0.024, 0.030, 0.98), Color(0.10, 0.38, 0.40, 0.65), 1, 2, 6, 6))
		lista_archivos.add_theme_stylebox_override("selected", _crear_stylebox_crt(Color(0.06, 0.24, 0.22, 0.94), Color(0.24, 0.90, 0.72, 0.90), 1, 2, 6, 3))
		lista_archivos.add_theme_stylebox_override("selected_focus", _crear_stylebox_crt(Color(0.08, 0.28, 0.26, 0.96), Color(0.32, 0.98, 0.82, 0.95), 1, 2, 6, 3))
		lista_archivos.add_theme_stylebox_override("hovered", _crear_stylebox_crt(Color(0.04, 0.14, 0.14, 0.80), Color(0.18, 0.62, 0.60, 0.58), 1, 2, 6, 3))
		lista_archivos.add_theme_constant_override("v_separation", 4)
	if is_instance_valid(_marco_prompt_retro):
		_marco_prompt_retro.add_theme_stylebox_override("panel", _crear_stylebox_crt(Color(0.016, 0.032, 0.036, 0.98), Color(0.86, 0.62, 0.18, 0.82), 1, 3, 10, 4))
	if is_instance_valid(entrada_comando):
		var vacio_sb: StyleBoxFlat = _crear_stylebox_crt(Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), 0, 0, 2, 2)
		entrada_comando.add_theme_stylebox_override("normal", vacio_sb)
		entrada_comando.add_theme_stylebox_override("focus", vacio_sb)
		entrada_comando.add_theme_stylebox_override("read_only", _crear_stylebox_crt(Color(0.12, 0.03, 0.04, 0.70), Color(0.75, 0.24, 0.26, 0.75), 1, 2, 6, 2))
		entrada_comando.add_theme_color_override("font_color", Color(0.88, 0.98, 0.91, 1.0))
		entrada_comando.add_theme_color_override("font_placeholder_color", Color(0.45, 0.66, 0.60, 0.85))
		entrada_comando.add_theme_color_override("caret_color", Color(0.22, 1.0, 0.55, 1.0))
	if is_instance_valid(prompt_terminal):
		prompt_terminal.add_theme_color_override("font_color", Color(0.20, 0.98, 0.58, 1.0))
	if is_instance_valid(_boton_ejecutar):
		_estilizar_boton_crt(_boton_ejecutar)
		if not _boton_ejecutar.pressed.is_connected(_on_boton_ejecutar_pressed):
			_boton_ejecutar.pressed.connect(_on_boton_ejecutar_pressed)

	var cont_seg: Control = get_node_or_null("%ContenedorBarraSegmentada") as Control
	if is_instance_valid(cont_seg):
		_barra_segmentada_retro = BarraSegmentadaRetro.new(false)
		cont_seg.add_child(_barra_segmentada_retro)

	var cont_amz: Control = get_node_or_null("%ContenedorBarraAmenaza") as Control
	if is_instance_valid(cont_amz):
		_barra_amenaza_segmentada = BarraSegmentadaRetro.new(true)
		cont_amz.add_child(_barra_amenaza_segmentada)

	if is_instance_valid(barra_integridad):
		barra_integridad.add_theme_stylebox_override("background", _crear_stylebox_crt(Color(0.022, 0.042, 0.034, 0.96), Color(0.14, 0.54, 0.36, 0.72), 1, 3, 0, 0))
		barra_integridad.add_theme_stylebox_override("fill", _crear_stylebox_crt(Color(0.10, 0.78, 0.42, 0.95), Color(0.25, 0.98, 0.58, 0.90), 1, 3, 0, 0))
	if is_instance_valid(barra_amenaza):
		barra_amenaza.add_theme_stylebox_override("background", _crear_stylebox_crt(Color(0.048, 0.020, 0.024, 0.96), Color(0.62, 0.18, 0.22, 0.75), 1, 2, 0, 0))
		barra_amenaza.add_theme_stylebox_override("fill", _crear_stylebox_crt(Color(0.86, 0.18, 0.24, 0.95), Color(1.0, 0.38, 0.42, 0.90), 1, 2, 0, 0))

	var texto_guia: RichTextLabel = get_node_or_null("%TextoGuia") as RichTextLabel
	if is_instance_valid(texto_guia):
		texto_guia.clear()
		texto_guia.append_text("[color=#33ff99]ls[/color]      [color=#9ec4b8]- Listar nodos/archivos[/color]\n")
		texto_guia.append_text("[color=#33ff99]leer[/color]    [color=#9ec4b8]- Ver contenido (o cat)[/color]\n")
		texto_guia.append_text("[color=#33ff99]grep[/color]    [color=#9ec4b8]- Filtrar registros[/color]\n")
		texto_guia.append_text("[color=#33ff99]nmap[/color]    [color=#9ec4b8]- Escanear puertos/IP[/color]\n")
		texto_guia.append_text("[color=#33ff99]traza[/color]   [color=#9ec4b8]- Rastrear intruso[/color]\n")
		texto_guia.append_text("[color=#33ff99]ayuda[/color]   [color=#9ec4b8]- Manual del sistema[/color]")

	if is_instance_valid(margen_principal):
		margen_principal.visibility_changed.connect(func() -> void:
			var vis: bool = margen_principal.visible
			if is_instance_valid(_barra_superior_retro):
				_barra_superior_retro.visible = vis
			if is_instance_valid(_barra_inferior_retro):
				_barra_inferior_retro.visible = vis
		)

	if is_instance_valid(texto_prologo):
		texto_prologo.add_theme_constant_override("line_separation", 4)
	var filtro_crt: ColorRect = get_node_or_null("CapaCRT/FiltroCRT") as ColorRect
	if is_instance_valid(filtro_crt) and filtro_crt.material is ShaderMaterial:
		var mat_crt: ShaderMaterial = filtro_crt.material as ShaderMaterial
		mat_crt.set_shader_parameter("vignette_intensity", 0.12)
		mat_crt.set_shader_parameter("vignette_smoothness", 0.28)
	_actualizar_telemetria_retro()


func _on_boton_ejecutar_pressed() -> void:
	if juego_terminado or esperando_tecla_fin_dia or esperando_tecla_transicion_dia or intervencion_70_activa:
		return
	if not is_instance_valid(entrada_comando) or not entrada_comando.editable:
		return
	_on_entrada_comando_text_submitted(entrada_comando.text)


func _ocultar_marcos_retro_pantalla_completa() -> void:
	if is_instance_valid(_barra_superior_retro):
		_barra_superior_retro.visible = false
	if is_instance_valid(_barra_inferior_retro):
		_barra_inferior_retro.visible = false
	if is_instance_valid(_titulo_consola_retro):
		_titulo_consola_retro.visible = false
	var sep_consola: Control = get_node_or_null("Fondo/MargenPrincipal/HBoxContainer/PanelCentral/MarcoConsola/VBoxConsola/SeparadorConsola") as Control
	if is_instance_valid(sep_consola):
		sep_consola.visible = false
	if is_instance_valid(_marco_prompt_retro):
		_marco_prompt_retro.visible = false
	if is_instance_valid(_boton_ejecutar):
		_boton_ejecutar.visible = false


func _actualizar_telemetria_retro() -> void:
	var gestor_progreso: Node = _obtener_gestor_progreso()
	var dia_num: int = int(gestor_progreso.get("dia_actual")) if gestor_progreso != null else 1
	var modo_auditor: bool = bool(get_tree().get_meta("modo_auditor", false))

	if is_instance_valid(_titulo_consola_retro):
		var rol_str: String = "AUDITOR@SECTOR7" if modo_auditor else "OPERADOR@SECTOR7"
		_titulo_consola_retro.text = "[ CONSOLA PRINCIPAL - %s ]" % rol_str

	if is_instance_valid(_barra_segmentada_retro):
		_barra_segmentada_retro.establecer_porcentaje(nivel_integridad)
	if is_instance_valid(_etiqueta_porcentaje_integridad):
		var int_pct: int = clampi(int(roundf(nivel_integridad)), 0, 100)
		_etiqueta_porcentaje_integridad.text = "%d%%" % int_pct
		if int_pct <= 30:
			_etiqueta_porcentaje_integridad.add_theme_color_override("font_color", Color(1.0, 0.30, 0.30, 1.0))
		elif int_pct <= 70:
			_etiqueta_porcentaje_integridad.add_theme_color_override("font_color", Color(1.0, 0.68, 0.18, 1.0))
		else:
			_etiqueta_porcentaje_integridad.add_theme_color_override("font_color", Color(0.20, 1.0, 0.60, 1.0))

	var intrusion_activa_ui: bool = _es_intrusion_campana_activa()
	if is_instance_valid(barra_amenaza):
		barra_amenaza.visible = false
	if is_instance_valid(_fila_segmentada_amenaza):
		_fila_segmentada_amenaza.visible = intrusion_activa_ui
	if is_instance_valid(_barra_amenaza_segmentada):
		_barra_amenaza_segmentada.establecer_porcentaje(nivel_amenaza)
	if is_instance_valid(_etiqueta_porcentaje_amenaza):
		var amz_pct: int = clampi(int(roundf(nivel_amenaza)), 0, 100)
		_etiqueta_porcentaje_amenaza.text = "%d%%" % amz_pct
		_etiqueta_porcentaje_amenaza.add_theme_color_override("font_color", BarraSegmentadaRetro.calcular_color_amenaza(nivel_amenaza))

	var amenaza_txt: String = "NOMINAL"
	var amenaza_col: String = "#33ff99"
	if nivel_amenaza >= 100.0 or nivel_integridad <= 0.0:
		amenaza_txt = "CRÍTICA [BRECHA]"
		amenaza_col = "#ff4444"
	elif nivel_amenaza >= 70.0 or nivel_integridad <= 30.0:
		amenaza_txt = "ALTA-CRÍTICA [▲]"
		amenaza_col = "#ff6633"
	elif nivel_amenaza >= 25.0 or nivel_integridad <= 75.0:
		amenaza_txt = "MODERADA-ALTA [▲]"
		amenaza_col = "#ffaa22"
	elif not _es_dia_capacitacion() and _es_intrusion_campana_activa():
		amenaza_txt = "VIGILANCIA ACTIVA"
		amenaza_col = "#00e5ff"

	if is_instance_valid(_etiqueta_amenaza_nivel):
		_etiqueta_amenaza_nivel.text = "NIVEL DE AMENAZA: [color=%s]%s[/color]" % [amenaza_col, amenaza_txt]

	if is_instance_valid(_etiqueta_cabecera_dia):
		var hora: String = Time.get_time_string_from_system()
		var est_online: String = "[color=#00e5ff][ ONLINE ][/color]" if not juego_terminado else "[color=#ff4444][ OFFLINE ][/color]"
		var etiqueta_dia: String = "INCIDENTE" if modo_incidente_activo else ("DÍA %02d" % dia_num)
		_etiqueta_cabecera_dia.text = "[right]%s // AMENAZA: [color=%s]%s[/color] • %s • %s[/right]" % [etiqueta_dia, amenaza_col, amenaza_txt, hora, est_online]

	if is_instance_valid(_texto_estadisticas_retro):
		var desc_dia: String = "Inducción"
		match dia_num:
			2:
				desc_dia = "Alerta Perimetral"
			3:
				desc_dia = "Contramedidas S7"
			4:
				desc_dia = "Núcleo S7"
		var estado_txt: String = "Lectura inicial"
		match estado_jornada:
			EstadoJornada.SENALES_INTRUSION:
				estado_txt = "Señales detectadas"
			EstadoJornada.OPERACION_ACTIVA:
				estado_txt = "Operación activa"
			EstadoJornada.INTERVENCION_CRITICA:
				estado_txt = "Intervención >70%"
			EstadoJornada.JORNADA_COMPLETADA:
				estado_txt = "Jornada completada"

		var flujo_str: String = "0.00x (PASIVO)" if _es_dia_capacitacion() else ("%.2fx" % multiplicador_extraccion)
		var rastro_str: String = "[color=#88aa99]SIN RASTRO[/color]" if _es_dia_capacitacion() else "[color=#ffaa22][RASTRO S7][/color]"
		var bloques_total: int = 5
		var bloques_llenos: int = clampi(int(ceilf((nivel_integridad / 100.0) * float(bloques_total))), 0, bloques_total)
		if modo_incidente_activo and gestor_progreso != null:
			bloques_total = maxi(int(gestor_progreso.get("vidas_maximas")), 1)
			bloques_llenos = clampi(int(gestor_progreso.get("vidas_actuales")), 0, bloques_total)
		var arr_b: Array[String] = []
		for b: int in range(bloques_total):
			arr_b.append("■" if b < bloques_llenos else "□")
		var bloques_str: String = "[color=#33ff99][%s][/color]" % " ".join(arr_b)
		var etiqueta_bloques: String = "INTENTOS DISPONIBLES" if modo_incidente_activo else "BLOQUES DE DEFENSA"

		_texto_estadisticas_retro.text = "• DÍA ACTUAL: [color=#00e5ff]DÍA %02d (%s)[/color]\n• ESTADO: [color=#d8f0e4]%s[/color]\n• FLUJO DE RED: [color=#33ff99]%s[/color]\n• RASTRO INTRUSO: %s\n• %s: %s" % [
			dia_num,
			desc_dia,
			estado_txt,
			flujo_str,
			rastro_str,
			etiqueta_bloques,
			bloques_str,
		]

	if is_instance_valid(_etiqueta_footer_retro):
		var flujo_f: String = "PASIVO" if _es_dia_capacitacion() else ("%.2fx" % multiplicador_extraccion)
		var int_f: int = clampi(int(roundf(nivel_integridad)), 0, 100)
		var estado_f: String = "[color=#33ff99]TERMINAL EN LÍNEA[/color]" if not juego_terminado else "[color=#ff5555]SESIÓN CERRADA[/color]"
		_etiqueta_footer_retro.text = "[center][color=#729892]SISTEMA DE ANÁLISIS FORENSE // SECTOR 7  •  DÍA %02d  •  FLUJO: %s  •  INTEGRIDAD: %d%%  •  [/color]%s[/center]" % [
			dia_num,
			flujo_f,
			int_f,
			estado_f,
		]

	_actualizar_panel_objetivos_dia1()


func _obtener_definicion_objetivos_dia1() -> Array[Dictionary]:
	return [
		{"archivo": "estado_impresoras.log", "titulo": "Filtrar log (grep -> extraer)", "pista": "grep WARN estado_impresoras.log"},
		{"archivo": "chequeo_red.log", "titulo": "Verificar red (ping .10)", "pista": "ping 192.168.10.10"},
		{"archivo": "muestra_codificada.ctf", "titulo": "Decodificar (base64 -> rot13)", "pista": "base64 -d ... y luego rot13"},
		{"archivo": "auditoria_puertos.ctf", "titulo": "Cerrar puerto 2323 (nmap -> cortar)", "pista": "nmap 192.168.10.55 y cortar 2323"},
		{"archivo": "credencial_practica.jpg", "titulo": "Leer EXIF (exiftool -> extraer)", "pista": "exiftool credencial_practica.jpg"},
	]


func _obtener_siguiente_pendiente_dia1() -> Dictionary:
	for obj: Dictionary in _obtener_definicion_objetivos_dia1():
		var arch: String = str(obj["archivo"])
		if not dia1_resueltos.has(arch):
			return obj
	return {}


func _actualizar_panel_objetivos_dia1() -> void:
	if not is_instance_valid(_bloque_objetivos_dia1):
		return
	var mostrar: bool = _es_dia_capacitacion() and not modo_incidente_activo
	_bloque_objetivos_dia1.visible = mostrar
	if not mostrar:
		return

	var defs: Array[Dictionary] = _obtener_definicion_objetivos_dia1()
	var hechos: int = 0
	var lineas: PackedStringArray = PackedStringArray()
	for i: int in range(defs.size()):
		var obj: Dictionary = defs[i]
		var arch: String = str(obj["archivo"])
		var completado: bool = dia1_resueltos.has(arch)
		if completado:
			hechos += 1
			lineas.append("[color=#33ff99][x][/color] [color=#88c8aa]%d. %s[/color]" % [i + 1, str(obj["titulo"])])
		elif arch == "auditoria_puertos.ctf" and dia1_pasos_previos.has(arch):
			lineas.append("[color=#ffcc44][ ][/color] [color=#ffe088]%d. %s (nmap OK -> cortar 2323)[/color]" % [i + 1, str(obj["titulo"])])
		elif dia1_pasos_previos.has(arch):
			lineas.append("[color=#ffcc44][ ][/color] [color=#e8f2ee]%d. %s (paso previo OK)[/color]" % [i + 1, str(obj["titulo"])])
		else:
			lineas.append("[color=#709098][ ][/color] [color=#c4d8de]%d. %s[/color]" % [i + 1, str(obj["titulo"])])

	var total: int = defs.size()
	if is_instance_valid(_titulo_objetivos_dia1):
		if hechos >= total:
			_titulo_objetivos_dia1.text = "[ DÍA 1 COMPLETADO (%d/%d) ]" % [hechos, total]
		else:
			_titulo_objetivos_dia1.text = "[ OBJETIVOS // DÍA 1 (%d/%d) ]" % [hechos, total]

	if is_instance_valid(_texto_objetivos_dia1):
		var texto_obj: String = "\n".join(lineas)
		if hechos >= total:
			texto_obj += "\n[color=#00ff99]» Todo completado. Avanza al Día 2.[/color]"
		else:
			var sig: Dictionary = _obtener_siguiente_pendiente_dia1()
			if not sig.is_empty():
				texto_obj += "\n[color=#00e5ff]» Sig: %s[/color]" % str(sig["pista"])
		_texto_objetivos_dia1.text = texto_obj


func _ready() -> void:
	var gestor_musica: Node = get_node_or_null("/root/GestorMusica")
	if gestor_musica != null:
		gestor_musica.reproducir_musica("terminal")

	# Selección aleatoria de la IP y Puerto reales para esta partida
	ip_real_actual = IPs_POSIBLES.pick_random()
	puerto_real_actual = PUERTOS_POSIBLES.pick_random()
	velocidad_extraccion = velocidad_base * multiplicador_extraccion

	var modo_auditor: bool = bool(get_tree().get_meta("modo_auditor", false))
	var intentar_cargar: bool = get_tree().get_meta("cargar_partida", false)
	modo_incidente_activo = bool(get_tree().get_meta("modo_incidente", false))
	incidente_actual_id = str(get_tree().get_meta("incidente_id", ""))
	if modo_incidente_activo and not incidente_actual_id.is_empty():
		incidente_actual_datos = DatosIncidentesScript.obtener_incidente(incidente_actual_id)
		if not incidente_actual_datos.is_empty():
			velocidad_base = clampf(float(incidente_actual_datos.get("velocidad_base_intrusion", velocidad_base)), 0.25, 12.0)
			velocidad_extraccion = velocidad_base * multiplicador_extraccion
		var gestor_progreso: Node = _obtener_gestor_progreso()
		if gestor_progreso != null and gestor_progreso.get("incidente_actual") != incidente_actual_id:
			gestor_progreso.iniciar_incidente(incidente_actual_id)

	consola_animada = ConsolaAnimadaScript.new(vista_terminal, audio_tecleo, audio_exito, audio_error)
	_inicializar_shell_linux()
	if is_instance_valid(prompt_terminal):
		_actualizar_prompt_terminal()
		entrada_comando.visibility_changed.connect(func() -> void:
			if is_instance_valid(prompt_terminal) and is_instance_valid(entrada_comando):
				prompt_terminal.visible = entrada_comando.visible
			if is_instance_valid(_boton_ejecutar) and is_instance_valid(entrada_comando):
				_boton_ejecutar.visible = entrada_comando.visible
			if is_instance_valid(_marco_prompt_retro) and is_instance_valid(entrada_comando):
				_marco_prompt_retro.visible = entrada_comando.visible
		)

	entrada_comando.text_submitted.connect(_on_entrada_comando_text_submitted)
	entrada_comando.gui_input.connect(_on_entrada_comando_gui_input)
	lista_archivos.item_activated.connect(_on_lista_archivos_item_activated)
	vista_terminal.meta_clicked.connect(_on_vista_terminal_meta_clicked)
	_aplicar_estilo_visual_terminal()

	# Si es nueva partida, ocultar la interfaz completa antes del boot CRT para mostrar el prólogo en pantalla limpia
	var es_nueva_partida: bool = not intentar_cargar or not FileAccess.file_exists("user://quimera.save")
	if es_nueva_partida and not modo_incidente_activo:
		_reiniciar_estado_nueva_partida()
	if es_nueva_partida:
		if is_instance_valid(margen_principal):
			margen_principal.visible = false
		if is_instance_valid(prologo_overlay):
			prologo_overlay.visible = true
		entrada_comando.editable = false
	else:
		entrada_comando.grab_focus()

	# Efecto CRT Boot (línea horizontal que se expande) + Doble Beep
	if is_instance_valid(%CapaTransicion):
		%CapaTransicion.visible = true
		%CapaTransicion.pivot_offset = %CapaTransicion.size * 0.5
		%CapaTransicion.scale = Vector2(1.0, 0.02)
		%CapaTransicion.modulate.a = 1.0

		var tween_crt: Tween = create_tween()
		tween_crt.tween_property(%CapaTransicion, "scale:y", 1.0, 0.45).set_trans(Tween.TRANS_SINE)
		tween_crt.tween_property(%CapaTransicion, "modulate:a", 0.0, 0.65).set_trans(Tween.TRANS_SINE)

	if is_instance_valid(%AudioExito):
		%AudioExito.play()
		await get_tree().create_timer(0.4).timeout
		if is_instance_valid(%AudioExito):
			%AudioExito.play()

	if intentar_cargar and cargar_partida():
		# La partida se cargó correctamente, no imprimimos el prólogo ni el correo de bienvenida inicial.
		if is_instance_valid(prologo_overlay):
			prologo_overlay.visible = false
		if is_instance_valid(margen_principal):
			margen_principal.visible = true
		entrada_comando.editable = true
		entrada_comando.grab_focus()
	else:
		await _ejecutar_prologo()

		if is_instance_valid(prologo_overlay):
			prologo_overlay.visible = false
		if is_instance_valid(texto_prologo):
			texto_prologo.clear()
		if is_instance_valid(margen_principal):
			margen_principal.visible = true

		# Configuración inicial de la UI y lista de archivos antes de la secuencia en vivo
		barra_integridad.value = nivel_integridad
		barra_amenaza.value = nivel_amenaza
		_configurar_estado_campana_dia()
		actualizar_etiqueta_estado()
		if _es_dia_capacitacion():
			dia1_resueltos.clear()
			dia1_pasos_previos.clear()
			archivos_visibles = Dia1DatosScript.obtener_archivos_iniciales()
		else:
			var gp_inicio_lista: Node = _obtener_gestor_progreso()
			if not modo_incidente_activo and gp_inicio_lista != null and int(gp_inicio_lista.get("dia_actual")) == 2:
				velocidad_base = Dia2DatosScript.VELOCIDAD_BASE
				multiplicador_extraccion = Dia2DatosScript.MULTIPLICADOR_INICIAL
				archivos_visibles = Dia2DatosScript.obtener_archivos_iniciales()
			elif not modo_incidente_activo and gp_inicio_lista != null and int(gp_inicio_lista.get("dia_actual")) == 3:
				velocidad_base = DatosEvidencia.Dia3.VELOCIDAD_BASE
				multiplicador_extraccion = DatosEvidencia.Dia3.MULTIPLICADOR_INICIAL
				archivos_visibles = DatosEvidencia.Dia3.obtener_archivos_iniciales()
			elif not modo_incidente_activo and gp_inicio_lista != null and int(gp_inicio_lista.get("dia_actual")) == 4:
				velocidad_base = DatosEvidencia.Dia4.VELOCIDAD_BASE
				multiplicador_extraccion = DatosEvidencia.Dia4.MULTIPLICADOR_INICIAL
				archivos_visibles = DatosEvidencia.Dia4.obtener_archivos_iniciales()
			else:
				archivos_visibles = ["correo_rrhh", "manual_elysium", "log_borrado", "manual_comandos"]
		refrescar_lista_archivos()

		vista_terminal.clear()
		await _ejecutar_arranque_linux(modo_auditor)

		if _es_dia_capacitacion():
			_cambiar_estado_jornada(EstadoJornada.OPERACION_ACTIVA)
			vista_terminal.append_text("[color=#00ff99]--- ENTORNO DE CAPACITACIÓN :: DÍA 1 ---[/color]\n")
			vista_terminal.append_text("[color=#b8d8be]Archivos de práctica cargados en el panel lateral.[/color]\n\n")
			if _es_autocompletado_activo():
				vista_terminal.append_text("[color=#00ff99]>>> [INSTRUCTOR - DÍA 1]: Bienvenido al turno de inducción. No hay barra de intrusión activa hoy.\n>>> Puedes hacer doble clic sobre los comandos o archivos resaltados para autocompletarlos.\n>>> Explora con 'ls', abre documentos con 'leer <archivo>', prueba 'base64' o consulta 'exiftool credencial_practica.jpg'.[/color]\n\n")
			else:
				vista_terminal.append_text("[color=#00ff99]>>> [DÍA 1 - SIN ASISTENCIA]: Sesión de verificación inicial sin barra de intrusión activa.\n>>> Escribe los comandos manualmente ('ls', 'leer <archivo>', 'base64', 'exiftool credencial_practica.jpg', 'ayuda').[/color]\n\n")
		else:
			_cambiar_estado_jornada(EstadoJornada.INICIO_LECTURA)
			if _es_dia4_campana():
				vista_terminal.append_text(DatosEvidencia.Dia4.obtener_encabezado_jornada_activa())
				if DatosEvidencia.ARCHIVOS.has("correo_rrhh"):
					vista_terminal.append_text("[color=cyan]--- correo_rrhh ---[/color]\n")
					vista_terminal.append_text(formatear_texto_con_colores(DatosEvidencia.ARCHIVOS["correo_rrhh"]) + "\n\n")
				vista_terminal.append_text(DatosEvidencia.Dia4.obtener_aviso_lectura_inicial(multiplicador_extraccion))
			else:
				# 1. Logo en ASCII con bloques sólidos (Verde Neón)
				var logo = """
	███████╗██╗  ██╗   ██╗███████╗██╗██╗   ██╗███╗   ███╗
	██╔════╝██║  ╚██╗ ██╔╝██╔════╝██║██║   ██║████╗ ████║
	█████╗  ██║   ╚████╔╝ ███████╗██║██║   ██║██╔████╔██║
	██╔══╝  ██║    ╚██╔╝  ╚════██║██║██║   ██║██║╚██╔╝██║
	███████╗███████╗██║   ███████║██║╚██████╔╝██║ ╚═╝ ██║
	╚══════╝╚══════╝╚═╝   ╚══════╝╚═╝ ╚═════╝ ╚═╝     ╚═╝
	                  G R O U P
	"""
				vista_terminal.append_text("[color=#00ff00]" + logo + "[/color]\n\n")

				# 2. Mostrar el correo de RRHH automáticamente
				if DatosEvidencia.ARCHIVOS.has("correo_rrhh"):
					vista_terminal.append_text("[color=cyan]--- correo_rrhh ---[/color]\n")
					vista_terminal.append_text(formatear_texto_con_colores(DatosEvidencia.ARCHIVOS["correo_rrhh"]) + "\n\n")

				vista_terminal.append_text("[color=yellow]>>> Escribe 'cerrar' para aceptar la directiva y comenzar el turno.[/color]\n\n")
			if modo_incidente_activo and not incidente_actual_datos.is_empty():
				var gestor_progreso: Node = _obtener_gestor_progreso()
				var vidas_act: int = int(gestor_progreso.get("vidas_actuales")) if gestor_progreso != null else int(incidente_actual_datos.get("vidas_iniciales", 3))
				var vidas_max: int = int(gestor_progreso.get("vidas_maximas")) if gestor_progreso != null else int(incidente_actual_datos.get("vidas_iniciales", 3))
				vista_terminal.append_text("[color=cyan]>>> [INCIDENTE: %s | %s | Dificultad: %s | Vidas: %d/%d][/color]\n" % [
					str(incidente_actual_datos.get("titulo", incidente_actual_id)),
					str(incidente_actual_datos.get("sector", "General")),
					str(incidente_actual_datos.get("dificultad", "Media")),
					vidas_act,
					vidas_max
				])
				vista_terminal.append_text("[color=white]>>> %s[/color]\n\n" % str(incidente_actual_datos.get("resumen", "")))

		if modo_auditor:
			vista_terminal.append_text("[color=yellow]>>> MODO AUDITOR ACTIVO: Autocompletado deshabilitado. Todos los comandos deben escribirse manualmente por teclado.[/color]\n\n")
			if DatosEvidencia.ARCHIVOS.has("manual_comandos"):
				vista_terminal.append_text(formatear_texto_con_colores(DatosEvidencia.ARCHIVOS["manual_comandos"]) + "\n\n")
			vista_terminal.visible_characters = -1

		entrada_comando.editable = true
		entrada_comando.grab_focus()

func _ejecutar_prologo() -> void:
	if not is_instance_valid(prologo_overlay) or not is_instance_valid(texto_prologo):
		return

	prologo_activo = true
	prologo_saltado = false
	prologo_avanzar_solicitado = false

	prologo_overlay.visible = true
	texto_prologo.clear()
	texto_prologo.visible_characters = 0

	if is_instance_valid(pista_prologo):
		pista_prologo.text = "[ ENTER / CLIC: Completar texto ]"
		pista_prologo.modulate = Color(0.75, 0.9, 0.78, 0.85)

	var bloques: Array[Dictionary] = []
	if _es_intrusion_campana_activa():
		bloques = [
			{
				"texto": "[center][color=#00ff66]+------------------------------------------+
|   ELYSIUM :: VIGILANCIA SECTOR 07        |
|        .------------------------.        |
|       /    (  ( (  (*)  ) )  )   \\       |
|      |   PERÍMETRO EN OBSERVACIÓN |      |
|       \\__________________________/       |
+------------------------------------------+[/color][/center]\n\n[color=#00ff66][b]SECTOR 7 :: INFRAESTRUCTURA ELYSIUM — 03:12 HRS[/b][/color]\n[color=#b8d8be]Turno nocturno de vigilancia. Todos los nodos de superficie permanecen en reposo mientras la red interna ejecuta sus respaldos rutinarios bajo silencio operativo.[/color]\n\n",
				"pausa": 0.35
			},
			{
				"texto": "[color=#ff4444][b][!] ALERTA DE INTRUSIÓN ACTIVA[/b][/color]\n[color=#e0e0e0]Una conexión externa no autorizada ha perforado el perímetro del Sector 7. Su ruta evade los registros estándar y apunta directo a una partición cifrada etiquetada como:[/color]\n\n[center][color=#ff5555]EXTERIOR  ===//===>  [ SECTOR 7 ]  --->  [/color][color=#ffcc00][b][PROYECTO QUIMERA][/b][/color][/center]\n\n",
				"pausa": 0.4
			},
			{
				"texto": "[color=#e0e0e0]No tienes autorización para indagar en ese directorio, pero el túnel de extracción ya está abierto. Tu objetivo inmediato es contener la brecha antes de que completen la descarga.[/color]\n\n[color=#88aa99]Recursos Humanos exige silencio absoluto y estabilidad en los servidores. En Elysium, quienes fallan en contener una fuga —o hacen demasiadas preguntas— no terminan el turno.[/color]\n",
				"pausa": 0.25
			}
		]
	else:
		bloques = [
			{
				"texto": "[center][color=#00ff66]+------------------------------------------+
|   INDUCCIÓN OPERATIVA :: ESTACIÓN DSI-01 |
|        .------------------------.        |
|       /    (  ( (  [OK]  ) )  )  \\       |
|      |   CONSOLA EN CAPACITACIÓN  |      |
|       \\__________________________/       |
+------------------------------------------+[/color][/center]\n\n[color=#00ff66][b]ESTACIÓN DSI-01 :: DÍA 1 — SESIÓN DE ENTRENAMIENTO[/b][/color]\n[color=#b8d8be]Turno inicial de inducción bajo supervisión del instructor. Los servicios locales operan en estado nominal sin incidentes activos.[/color]\n\n",
				"pausa": 0.35
			},
			{
				"texto": "[color=#e0e0e0]Tu labor hoy consiste en familiarizarte con la terminal DSI-OS-K-7.1, revisar los manuales operativos y validar la lectura de registros base.[/color]\n\n[color=#88aa99]Completa la verificación inicial con calma; la monitorización de intrusión se activará en las jornadas posteriores.[/color]\n",
				"pausa": 0.25
			}
		]

	var completado_al_instante: bool = false
	for idx in range(bloques.size()):
		if completado_al_instante:
			texto_prologo.append_text(str(bloques[idx]["texto"]))
			continue

		var bloque: Dictionary = bloques[idx]
		var caracteres_previos: int = texto_prologo.get_total_character_count()
		texto_prologo.append_text(str(bloque["texto"]))
		await get_tree().process_frame

		var caracteres_totales: int = texto_prologo.get_total_character_count()
		var nuevos_caracteres: int = maxi(1, caracteres_totales - caracteres_previos)
		texto_prologo.visible_characters = caracteres_previos

		var duracion: float = maxf(0.18, float(nuevos_caracteres) * 0.007)
		prologo_tween = create_tween()
		prologo_tween.tween_property(texto_prologo, "visible_characters", caracteres_totales, duracion)

		var ultimo_tick_audio: int = caracteres_previos
		while is_instance_valid(prologo_tween) and prologo_tween.is_running():
			if prologo_avanzar_solicitado or prologo_saltado:
				prologo_avanzar_solicitado = false
				prologo_saltado = false
				prologo_tween.kill()
				completado_al_instante = true
				break
			if texto_prologo.visible_characters - ultimo_tick_audio >= 6:
				ultimo_tick_audio = texto_prologo.visible_characters
				if is_instance_valid(audio_tecleo) and not audio_tecleo.playing:
					audio_tecleo.play()
			await get_tree().process_frame

		if completado_al_instante:
			continue

		texto_prologo.visible_characters = caracteres_totales
		await _esperar_pausa_prologo(float(bloque["pausa"]))
		if prologo_avanzar_solicitado or prologo_saltado:
			prologo_avanzar_solicitado = false
			prologo_saltado = false
			completado_al_instante = true

	if completado_al_instante:
		await get_tree().process_frame
	texto_prologo.visible_characters = -1

	# Pausa obligatoria al finalizar el prólogo: espera confirmación del jugador
	var blink_tween: Tween = null
	if is_instance_valid(pista_prologo):
		pista_prologo.text = "[ Presiona ENTER o haz CLIC para iniciar sesión... ]"
		pista_prologo.modulate = Color(0.4, 1.0, 0.55, 1.0)
		blink_tween = create_tween().set_loops()
		blink_tween.tween_property(pista_prologo, "modulate:a", 0.28, 0.7).set_trans(Tween.TRANS_SINE)
		blink_tween.tween_property(pista_prologo, "modulate:a", 1.0, 0.7).set_trans(Tween.TRANS_SINE)

	prologo_avanzar_solicitado = false
	prologo_saltado = false
	while not prologo_avanzar_solicitado and not prologo_saltado:
		await get_tree().process_frame

	if is_instance_valid(blink_tween) and blink_tween.is_running():
		blink_tween.kill()
	if is_instance_valid(pista_prologo):
		pista_prologo.modulate = Color(1.0, 1.0, 1.0, 1.0)

	if is_instance_valid(prologo_tween) and prologo_tween.is_running():
		prologo_tween.kill()
	prologo_activo = false
	prologo_avanzar_solicitado = false
	prologo_saltado = false

func _esperar_pausa_prologo(duracion: float) -> void:
	var acumulado: float = 0.0
	while acumulado < duracion:
		if prologo_saltado or prologo_avanzar_solicitado:
			return
		await get_tree().process_frame
		if not get_tree().paused:
			acumulado += get_process_delta_time()

func _ejecutar_arranque_linux(modo_auditor: bool) -> void:
	arranque_activo = true
	prologo_saltado = false
	prologo_avanzar_solicitado = false

	var usuario_prompt: String = "auditor@dsi-os:/sector7#" if modo_auditor else "operador@sector7:~$"
	var perfil_sesion: String = "auditor (uid=0-audit, autocompletado=OFF)" if modo_auditor else "operador (uid=1042, nivel=vigilancia-s7)"

	var lineas_telemetria: Array[String] = [
		"[color=#668866][NET] sondeando nodos locales ... OK (4ms)[/color]\n",
		"[color=#668866][NET] verificando puertos internos [22/tcp, 80/tcp, 443/tcp, 631/ipp] ... OK[/color]\n",
		"[color=#668866][TELEMETRÍA] latencia enlace local: 11.4ms | carga bus: 38%[/color]\n",
		"[color=#668866]kernel: dsi-os 5.15.0 #1 SMP | consola segura montada en /dev/ttyS0[/color]\n",
		"[color=#668866]sesión: %s[/color]\n" % perfil_sesion
	]
	if _es_intrusion_campana_activa():
		lineas_telemetria.insert(3, "[color=#668866]ssh: estableciendo enlace cifrado con elysium-s7.internal:22 ... OK[/color]\n")

	for idx in range(lineas_telemetria.size()):
		vista_terminal.append_text(lineas_telemetria[idx])
		if not prologo_saltado and not prologo_avanzar_solicitado:
			if is_instance_valid(audio_tecleo) and not audio_tecleo.playing:
				audio_tecleo.play()
			await _esperar_pausa_prologo(0.085)

	if _es_intrusion_campana_activa():
		# Alerta de intrusión en vivo con contraste de color ámbar/rojo y parpadeo corto (Días 2 y 3 / Incidentes)
		var bloque_alerta: String = """[color=#ffaa00][b]alerta: [!] flujo anómalo detectado hacia partición restringida[/b][/color]
[color=#ff4444]+--------------------------------------------+
| [SEC-07] ELYSIUM :: PERÍMETRO COMPROMETIDO |
| RUTA: EXT ==//==> S7 :: DESTINO: [BLOQUE]  |
+--------------------------------------------+[/color]
"""
		vista_terminal.append_text(bloque_alerta)

		if not prologo_saltado and not prologo_avanzar_solicitado:
			var colores_pulso: Array[Color] = [
				Color(1.0, 0.32, 0.25, 1.0),
				Color(1.0, 0.78, 0.2, 1.0),
				Color(1.0, 0.35, 0.25, 1.0)
			]
			for color_pulso in colores_pulso:
				if prologo_saltado or prologo_avanzar_solicitado:
					break
				vista_terminal.modulate = color_pulso
				await _esperar_pausa_prologo(0.065)
				vista_terminal.modulate = Color.WHITE
				await _esperar_pausa_prologo(0.055)
	else:
		var bloque_induccion: String = """[color=#00ff99][b]estado: [OK] protocolo de inducción y verificación inicial activo[/b][/color]
[color=#00cc88]+--------------------------------------------+
| [DSI-01] ENTORNO :: CAPACITACIÓN DÍA 1     |
| MODO: ENTRENAMIENTO | INTRUSIÓN: INACTIVA  |
+--------------------------------------------+[/color]
"""
		vista_terminal.append_text(bloque_induccion)

	vista_terminal.modulate = Color.WHITE
	if _es_intrusion_campana_activa():
		vista_terminal.append_text("[color=#00ff66]%s[/color] [color=#cccccc]cat /var/spool/mail/rrhh_directiva.msg[/color]\n\n" % usuario_prompt)
	else:
		vista_terminal.append_text("[color=#00ff66]%s[/color] [color=#cccccc]ls /home/soporte/practica_dia1[/color]\n\n" % usuario_prompt)

	arranque_activo = false
	prologo_avanzar_solicitado = false
	prologo_saltado = false

func guardar_partida() -> void:
	var gestor_progreso: Node = _obtener_gestor_progreso()
	var dia_guardado: int = int(gestor_progreso.get("dia_actual")) if gestor_progreso != null else 1
	var datos: Dictionary = {
		"guardado_activo": true,
		"dia_actual": dia_guardado,
		"juego_iniciado": juego_iniciado,
		"nivel_amenaza": nivel_amenaza,
		"multiplicador_extraccion": multiplicador_extraccion,
		"nivel_integridad": nivel_integridad,
		"puzzle_sellar_activo": puzzle_sellar_activo,
		"puzzle_sellar_resuelto": puzzle_sellar_resuelto,
		"puzzle_logs_activo": puzzle_logs_activo,
		"puzzle_logs_resuelto": puzzle_logs_resuelto,
		"exif_captura_inspeccionada": exif_captura_inspeccionada,
		"exif_camara_inspeccionada": exif_camara_inspeccionada,
		"dia2_paso_desbloqueado": dia2_paso_desbloqueado,
		"dia3_completado": dia3_completado,
		"dia3_paso_desbloqueado": dia3_paso_desbloqueado,
		"dia3_ssh_verificado": dia3_ssh_verificado,
		"dia3_b64_resuelto": dia3_b64_resuelto,
		"dia3_rot13_resuelto": dia3_rot13_resuelto,
		"dia3_sudo_auditado": dia3_sudo_auditado,
		"dia3_grep_resuelto": dia3_grep_resuelto,
		"dia3_enum_verificado": dia3_enum_verificado,
		"dia3_nmap_verificado": dia3_nmap_verificado,
		"dia3_exif_volcado": dia3_exif_volcado,
		"dia3_ruta_red": dia3_ruta_red,
		"dia4_completado": dia4_completado,
		"dia4_etapa": dia4_etapa,
		"dia4_fallos_token": dia4_fallos_token,
		"dia4_tiempo_espera_token": dia4_tiempo_espera_token,
		"dia4_pista_token_mostrada": dia4_pista_token_mostrada,
		"brecha_70_disparada": brecha_70_disparada,
		"tiempo_juego": tiempo_juego,
		"archivos_visibles": archivos_visibles,
		"archivos_descubiertos": archivos_descubiertos,
		"ips_bloqueadas": ips_bloqueadas,
		"puertos_cerrados": puertos_cerrados,
		"claves_usadas": claves_usadas
	}
	var archivo: FileAccess = FileAccess.open("user://quimera.save", FileAccess.WRITE)
	if archivo != null:
		archivo.store_string(JSON.stringify(datos))
		archivo.close()
	print("Partida guardada")

func cargar_partida() -> bool:
	if not FileAccess.file_exists("user://quimera.save"):
		return false
	var archivo: FileAccess = FileAccess.open("user://quimera.save", FileAccess.READ)
	if archivo == null:
		return false
	var contenido: String = archivo.get_as_text()
	archivo.close()

	var datos: Variant = JSON.parse_string(contenido)
	if datos is Dictionary and datos.get("guardado_activo", false):
		var gestor_progreso_carga: Node = _obtener_gestor_progreso()
		if gestor_progreso_carga != null and gestor_progreso_carga.has_method("establecer_dia") and datos.has("dia_actual"):
			gestor_progreso_carga.establecer_dia(clampi(int(datos.get("dia_actual", 1)), 1, DIA_MAXIMO_IMPLEMENTADO))
		if _es_dia2_campana():
			velocidad_base = Dia2DatosScript.VELOCIDAD_BASE
		elif _es_dia3_campana():
			velocidad_base = DatosEvidencia.Dia3.VELOCIDAD_BASE
		elif _es_dia4_campana():
			velocidad_base = DatosEvidencia.Dia4.VELOCIDAD_BASE
		_cambiar_estado_jornada(EstadoJornada.OPERACION_ACTIVA if bool(datos.get("juego_iniciado", false)) else EstadoJornada.INICIO_LECTURA)
		nivel_amenaza = float(datos.get("nivel_amenaza", nivel_amenaza))
		multiplicador_extraccion = clampf(float(datos.get("multiplicador_extraccion", 1.0)), velocidad_minima, velocidad_maxima)
		velocidad_extraccion = velocidad_base * multiplicador_extraccion
		nivel_integridad = float(datos.get("nivel_integridad", nivel_integridad))
		puzzle_sellar_activo = bool(datos.get("puzzle_sellar_activo", false))
		puzzle_sellar_resuelto = bool(datos.get("puzzle_sellar_resuelto", false))
		puzzle_logs_activo = bool(datos.get("puzzle_logs_activo", false))
		puzzle_logs_resuelto = bool(datos.get("puzzle_logs_resuelto", false))
		exif_captura_inspeccionada = bool(datos.get("exif_captura_inspeccionada", false))
		exif_camara_inspeccionada = bool(datos.get("exif_camara_inspeccionada", false))
		dia2_paso_desbloqueado = int(datos.get("dia2_paso_desbloqueado", 0))
		dia3_completado = bool(datos.get("dia3_completado", false))
		dia3_paso_desbloqueado = int(datos.get("dia3_paso_desbloqueado", 0))
		dia3_ssh_verificado = bool(datos.get("dia3_ssh_verificado", false))
		dia3_b64_resuelto = bool(datos.get("dia3_b64_resuelto", false))
		dia3_rot13_resuelto = bool(datos.get("dia3_rot13_resuelto", false))
		dia3_sudo_auditado = bool(datos.get("dia3_sudo_auditado", false))
		dia3_grep_resuelto = bool(datos.get("dia3_grep_resuelto", false))
		dia3_enum_verificado = bool(datos.get("dia3_enum_verificado", false))
		dia3_nmap_verificado = bool(datos.get("dia3_nmap_verificado", false))
		dia3_exif_volcado = bool(datos.get("dia3_exif_volcado", false))
		dia3_ruta_red = str(datos.get("dia3_ruta_red", "puerto"))
		dia4_completado = bool(datos.get("dia4_completado", false))
		dia4_etapa = int(datos.get("dia4_etapa", 0))
		dia4_fallos_token = int(datos.get("dia4_fallos_token", 0))
		dia4_tiempo_espera_token = float(datos.get("dia4_tiempo_espera_token", 0.0))
		dia4_pista_token_mostrada = bool(datos.get("dia4_pista_token_mostrada", false))
		brecha_70_disparada = bool(datos.get("brecha_70_disparada", nivel_amenaza >= 70.0))
		tiempo_juego = float(datos.get("tiempo_juego", tiempo_juego))

		var arrays_estado: Dictionary = {
			"archivos_visibles": archivos_visibles,
			"archivos_descubiertos": archivos_descubiertos,
			"ips_bloqueadas": ips_bloqueadas,
			"puertos_cerrados": puertos_cerrados,
			"claves_usadas": claves_usadas
		}
		for clave in arrays_estado:
			if datos.has(clave) and datos[clave] is Array:
				var destino: Array[String] = arrays_estado[clave]
				destino.clear()
				for elemento in datos[clave]:
					destino.append(str(elemento))

		barra_amenaza.value = nivel_amenaza
		barra_integridad.value = nivel_integridad
		var gestor_progreso: Node = _obtener_gestor_progreso()
		if gestor_progreso != null and _es_intrusion_campana_activa():
			gestor_progreso.progreso_intrusion = clampf(nivel_amenaza, 0.0, 100.0)
		_configurar_estado_campana_dia()
		actualizar_etiqueta_estado()
		refrescar_lista_archivos()

		if juego_iniciado:
			vista_terminal.clear()
			vista_terminal.append_text("[color=green]>>> SESIÓN RESTAURADA DESDE EL ÚLTIMO GUARDADO.[/color]\n\n")
			if _es_dia4_campana() and dia4_etapa >= 1:
				vista_terminal.append_text(DatosEvidencia.Dia4.obtener_directiva_etapa(dia4_etapa, ip_real_actual, puerto_real_actual, _es_autocompletado_activo()))

		return true

	return false

func _etiqueta_tipo_archivo_retro(nombre: String) -> String:
	if nombre.ends_with(".jpg") or nombre.ends_with(".png") or nombre.begins_with("metadatos_"):
		return "BIN"
	if nombre.contains("token") or nombre.contains("clave") or nombre.contains("maestro"):
		return "KEY"
	if nombre.contains("log") or nombre.begins_with("d2_") or nombre.begins_with("d3_") or nombre.begins_with("d4_") or nombre.contains("traza"):
		return "LOG"
	return "TXT"


func _agregar_nodo_arbol_no_seleccionable(etiqueta: String, color_texto: Color) -> void:
	lista_archivos.add_item(etiqueta)
	var idx: int = lista_archivos.item_count - 1
	lista_archivos.set_item_selectable(idx, false)
	lista_archivos.set_item_disabled(idx, true)
	lista_archivos.set_item_custom_fg_color(idx, color_texto)


func refrescar_lista_archivos() -> void:
	lista_archivos.clear()
	var modo_auditor: bool = bool(get_tree().get_meta("modo_auditor", false))
	var es_d2_campana: bool = _es_dia2_campana()
	var es_d3_campana: bool = _es_dia3_campana()
	var es_d4_campana: bool = _es_dia4_campana()

	var visibles_validos: Array[String] = []
	for nombre in archivos_visibles:
		if DatosEvidencia.ARCHIVOS.has(nombre) or DatosCapacitacionDia1Script.ARCHIVOS_PRACTICA.has(nombre) or Dia2DatosScript.tiene_archivo(nombre) or DatosEvidencia.Dia3.tiene_archivo(nombre) or DatosEvidencia.Dia4.tiene_archivo(nombre):
			visibles_validos.append(nombre)

	_agregar_nodo_arbol_no_seleccionable("[DIR] ~/sistema/", Color(0.45, 0.90, 0.96, 1.0))

	var total_vis: int = visibles_validos.size()
	for idx_v: int in range(total_vis):
		var nombre: String = visibles_validos[idx_v]
		var rama: String = " └── " if idx_v == total_vis - 1 else " ├── "
		var tipo_tag: String = _etiqueta_tipo_archivo_retro(nombre)
		var sufijo: String = ""
		if es_d3_campana:
			if DatosEvidencia.Dia3.tiene_archivo(nombre):
				sufijo = " (Activo)"
			elif DatosEvidencia.Dia3.es_archivo_persistente(nombre):
				sufijo = " (Ref.)"
		elif es_d4_campana:
			if DatosEvidencia.Dia4.tiene_archivo(nombre):
				sufijo = " (Activo)"
			elif DatosEvidencia.Dia4.es_archivo_persistente(nombre):
				sufijo = " (Ref.)"
		var etiqueta_item: String = "%s[%s] %s%s" % [rama, tipo_tag, nombre, sufijo]
		lista_archivos.add_item(etiqueta_item)
		var item_idx: int = lista_archivos.item_count - 1
		if DatosCapacitacionDia1Script.ARCHIVOS_PRACTICA.has(nombre) or Dia2DatosScript.tiene_archivo(nombre) or DatosEvidencia.Dia3.tiene_archivo(nombre) or DatosEvidencia.Dia4.tiene_archivo(nombre) or nombre in ["log_acceso_01", "log_puerto_443", "log_ssh_nodo_s7", "log_cron_respaldo", "correo_cientifico_1", "correo_cientifico_2", "log_corrupto_02", "chat_interceptado", "expediente_borrado", "reporte_sujetos", "log_respaldo_9999", "correo_urgente_jefe", "foto_servidor.jpg", "metadatos_foto", "captura_s7.png", "camara_s7.jpg"]:
			lista_archivos.set_item_custom_fg_color(item_idx, COLOR_DATOS)
		else:
			lista_archivos.set_item_custom_fg_color(item_idx, COLOR_HISTORIA)

	if not es_d3_campana and not es_d4_campana:
		if puzzle_sellar_activo and not puzzle_sellar_resuelto and not modo_auditor:
			for token in TOKENS_CANDIDATOS_PUZZLE:
				lista_archivos.add_item("[TOKEN] %s" % token)
				var token_idx: int = lista_archivos.item_count - 1
				lista_archivos.set_item_custom_fg_color(token_idx, Color(0.35, 0.9, 1.0))
		if puzzle_logs_activo and not puzzle_logs_resuelto and not modo_auditor:
			var pistas_logs: Array[String] = []
			pistas_logs.append("03:11 (sync_cache_s7.sh)")
			pistas_logs.append("04:00 (Mantenimiento)")
			for pista_log: String in pistas_logs:
				lista_archivos.add_item("[PISTA] %s" % pista_log)
				var pista_idx: int = lista_archivos.item_count - 1
				lista_archivos.set_item_custom_fg_color(pista_idx, Color(1.0, 0.8, 0.3))
	if not es_d2_campana and not es_d3_campana and not es_d4_campana and exif_captura_inspeccionada and not claves_usadas.has("admin_root") and not modo_auditor:
		for clave_exif in ["admin_root", "guest_00"]:
			lista_archivos.add_item("[EXIF] Aplicar clave: %s" % clave_exif)
			var exif_idx: int = lista_archivos.item_count - 1
			lista_archivos.set_item_custom_fg_color(exif_idx, Color(0.55, 0.95, 1.0))
	if not es_d2_campana and not es_d3_campana and not es_d4_campana and exif_camara_inspeccionada and not puertos_cerrados.has(puerto_real_actual) and not modo_auditor:
		for puerto_exif in [puerto_real_actual, "9001"]:
			lista_archivos.add_item("[EXIF] Cortar puerto: %s" % puerto_exif)
			var exif_p_idx: int = lista_archivos.item_count - 1
			lista_archivos.set_item_custom_fg_color(exif_p_idx, Color(0.55, 0.95, 1.0))
	if _es_dia_capacitacion() and _es_autocompletado_activo() and archivos_visibles.has("auditoria_puertos.ctf") and not dia1_pasos_previos.has("auditoria_puertos.ctf"):
		lista_archivos.add_item("[NMAP] 192.168.10.55")
		var nmap_d1_idx: int = lista_archivos.item_count - 1
		lista_archivos.set_item_custom_fg_color(nmap_d1_idx, Color(0.35, 0.9, 1.0))

	_agregar_nodo_arbol_no_seleccionable("├── [DIR] ~/respaldos/", Color(0.42, 0.72, 0.78, 0.88))
	_agregar_nodo_arbol_no_seleccionable("└── [BIN] papelera_reciclaje/", Color(0.48, 0.68, 0.66, 0.85))
	if is_instance_valid(_etiqueta_pie_nodos):
		_etiqueta_pie_nodos.text = "NODOS EN LÍNEA: 14/14 • ENCRIPTADO: AES-256"

func imprimir_ruido(texto: String) -> void:
	if _es_dia_capacitacion():
		return
	vista_terminal.append_text("[color=gray]" + texto + "[/color]\n")
	if is_instance_valid(audio_correo):
		audio_correo.play()

func _cancelar_consola_animada() -> void:
	if consola_animada != null:
		consola_animada.cancelar()


func _actualizar_prompt_terminal() -> void:
	if not is_instance_valid(prompt_terminal):
		return
	if sesion_ssh_activa:
		prompt_terminal.text = "%s@%s:~# " % [sesion_ssh_usuario, sesion_ssh_host]
		return
	var modo_auditor_activo: bool = bool(get_tree().get_meta("modo_auditor", false))
	prompt_terminal.text = "auditor@dsi-os:/sector7# " if modo_auditor_activo else "operador@sector7:~$ "


func _cerrar_sesion_ssh_silenciosa() -> void:
	sesion_ssh_activa = false
	sesion_ssh_usuario = ""
	sesion_ssh_host = ""
	_actualizar_prompt_terminal()


func _extraer_args(partes: PackedStringArray, desde: int = 1) -> Array[String]:
	var salida: Array[String] = []
	for i: int in range(desde, partes.size()):
		salida.append(partes[i])
	return salida


func _construir_contexto_comandos(es_sudo: bool = false) -> Dictionary:
	var gestor_progreso: Node = _obtener_gestor_progreso()
	var dia_actual: int = int(gestor_progreso.get("dia_actual")) if gestor_progreso != null else 1
	var nombre_estado: String = "INICIO_LECTURA"
	match estado_jornada:
		EstadoJornada.SENALES_INTRUSION:
			nombre_estado = "SENALES_INTRUSION"
		EstadoJornada.OPERACION_ACTIVA:
			nombre_estado = "OPERACION_ACTIVA"
		EstadoJornada.INTERVENCION_CRITICA:
			nombre_estado = "INTERVENCION_CRITICA"
		EstadoJornada.JORNADA_COMPLETADA:
			nombre_estado = "JORNADA_COMPLETADA"
	return {
		"es_dia1": _es_dia_capacitacion(),
		"dia_actual": dia_actual,
		"modo_auditor": bool(get_tree().get_meta("modo_auditor", false)),
		"autocompletado": _es_autocompletado_activo(),
		"juego_iniciado": juego_iniciado,
		"estado_jornada_nombre": nombre_estado,
		"nivel_amenaza": nivel_amenaza,
		"nivel_integridad": nivel_integridad,
		"ip_real": ip_real_actual,
		"puerto_real": puerto_real_actual,
		"sesion_ssh_activa": sesion_ssh_activa,
		"sesion_ssh_usuario": sesion_ssh_usuario,
		"sesion_ssh_host": sesion_ssh_host,
		"es_sudo": es_sudo
	}


func _ejecutar_comando_red_animado(comando: String, args: Array[String], es_sudo: bool = false) -> void:
	var ctx: Dictionary = _construir_contexto_comandos(es_sudo)
	var objetivo: String = args[0] if not args.is_empty() else ""

	match comando:
		"ping", "traza":
			var es_traza: bool = (comando == "traza")
			if _es_dia_capacitacion():
				var res_p1: Dictionary = ComandosAvanzadosScript.construir_secuencia_ping(objetivo, es_traza, ctx)
				var pasos_p1: Array[Dictionary] = res_p1.get("pasos", [])
				var obj_limpio: String = objetivo.strip_edges().to_lower()
				var resolver_red: bool = bool(res_p1.get("ok", false)) and obj_limpio in ["192.168.10.10", "fs-oficina.local"] and archivos_visibles.has("chequeo_red.log")
				consola_animada.reproducir_secuencia(pasos_p1, func() -> void:
					if resolver_red:
						_resolver_objetivo_dia1("chequeo_red.log", obj_limpio)
				)
			elif not juego_iniciado:
				vista_terminal.append_text("[color=gray]Diagnóstico: Latencia 12ms. Red en reposo.[/color]\n\n")
			elif cooldown_ping > 0.0:
				if is_instance_valid(audio_error):
					audio_error.play()
				vista_terminal.append_text("[color=red]FIREWALL EN ENFRIAMIENTO. Espera unos segundos.[/color]\n\n")
			else:
				cooldown_ping = 3.0
				var obj_d2: String = objetivo if not objetivo.strip_edges().is_empty() else (ip_real_actual if not ip_real_actual.is_empty() else "sector7-core.internal")
				var res_p2: Dictionary = ComandosAvanzadosScript.construir_secuencia_ping(obj_d2, es_traza, ctx)
				var pasos_p2: Array[Dictionary] = res_p2.get("pasos", [])
				consola_animada.reproducir_secuencia(pasos_p2, func() -> void:
					if juego_iniciado and not juego_terminado:
						ajustar_balance(0.0, +2.0)
						_modificar_velocidad_extraccion(false)
						vista_terminal.append_text("\n")
						if _es_dia4_campana():
							var coincide_ip_d4: bool = ip_real_actual.is_empty() or obj_d2.strip_edges().to_lower() == ip_real_actual.to_lower()
							if coincide_ip_d4:
								if not es_traza:
									if not _avanzar_etapa_dia4(7, "ping", obj_d2):
										_emitir_reaccion_intruso_dia4("ping", obj_d2, true)
								else:
									if not _avanzar_etapa_dia4(8, "traza", obj_d2):
										_emitir_reaccion_intruso_dia4("traza", obj_d2, true)
							else:
								_emitir_reaccion_intruso_dia4(comando, obj_d2, true)
						else:
							_emitir_reaccion_intruso_dia2(comando, obj_d2, true)
				)

		"nmap":
			var res_n: Dictionary = ComandosAvanzadosScript.construir_secuencia_nmap(objetivo, ctx)
			if bool(res_n.get("marca_paso_dia1", false)) and not dia1_pasos_previos.has("auditoria_puertos.ctf"):
				dia1_pasos_previos.append("auditoria_puertos.ctf")
				refrescar_lista_archivos()
				_actualizar_panel_objetivos_dia1()
			var pasos_n: Array[Dictionary] = res_n.get("pasos", [])
			var ok_n: bool = bool(res_n.get("ok", false))
			consola_animada.reproducir_secuencia(pasos_n, func() -> void:
				if ok_n:
					if _es_dia3_campana() and not ip_real_actual.is_empty() and objetivo.strip_edges().to_lower() == ip_real_actual.to_lower():
						dia3_nmap_verificado = true
						refrescar_lista_archivos()
					elif _es_dia4_campana():
						var obj_n_d4: String = objetivo.strip_edges().to_lower()
						if (not ip_real_actual.is_empty() and obj_n_d4 == ip_real_actual.to_lower()) or obj_n_d4 == "sector7-core.internal":
							if _avanzar_etapa_dia4(9, "nmap", objetivo):
								return
					_emitir_reaccion_intruso_dia2("nmap", objetivo, true)
			)

		"enum4linux":
			var res_e: Dictionary = ComandosAvanzadosScript.construir_secuencia_enum4linux(objetivo, ctx)
			var pasos_e: Array[Dictionary] = res_e.get("pasos", [])
			var ok_e: bool = bool(res_e.get("ok", false))
			consola_animada.reproducir_secuencia(pasos_e, func() -> void:
				if ok_e:
					if _es_dia3_campana() and objetivo.strip_edges().to_lower() in ["s7-node", "s7-node.internal", "sector7-core.internal", "10.7.4.19", "elysium-backup.local"]:
						dia3_enum_verificado = true
						_avanzar_progresion_dia3()
						_verificar_fin_dia3()
						refrescar_lista_archivos()
					elif _es_dia4_campana() and objetivo.strip_edges().to_lower() in ["s7-node", "s7-node.internal", "sector7-core.internal", "10.7.4.19", "elysium-backup.local"]:
						if _avanzar_etapa_dia4(13, "enum4linux", objetivo):
							return
					_emitir_reaccion_intruso_dia2("enum4linux", objetivo, true)
			)


func _cambiar_estado_jornada(nuevo_estado: EstadoJornada) -> void:
	_cancelar_consola_animada()
	if nuevo_estado != EstadoJornada.OPERACION_ACTIVA:
		_detener_intervencion_70()
		_detener_pulso_intrusion_previa()
	estado_jornada = nuevo_estado
	match nuevo_estado:
		EstadoJornada.INICIO_LECTURA, EstadoJornada.SENALES_INTRUSION:
			juego_iniciado = false
			amenaza_congelada = true
		EstadoJornada.OPERACION_ACTIVA:
			juego_iniciado = true
			amenaza_congelada = false
		EstadoJornada.INTERVENCION_CRITICA:
			juego_iniciado = true
			amenaza_congelada = true
		EstadoJornada.JORNADA_COMPLETADA:
			amenaza_congelada = true
	_actualizar_telemetria_retro()


func _reiniciar_estado_nueva_partida() -> void:
	_cancelar_consola_animada()
	_cerrar_sesion_ssh_silenciosa()
	var gestor_progreso: Node = _obtener_gestor_progreso()
	if gestor_progreso != null:
		if gestor_progreso.has_method("establecer_dia"):
			gestor_progreso.establecer_dia(1)
		if gestor_progreso.has_method("reiniciar_intrusion"):
			gestor_progreso.reiniciar_intrusion()
	nivel_amenaza = 0.0
	nivel_integridad = 100.0
	multiplicador_extraccion = 1.0
	velocidad_extraccion = 0.0
	tiempo_juego = 0.0
	tiempo_hacker = 0.0
	tiempo_ruido = 0.0
	tiempo_inactividad = 0.0
	hacker_msg_1 = false
	hacker_msg_2 = false
	hacker_msg_3 = false
	hacker_msg_4 = false
	dia1_resueltos.clear()
	dia1_pasos_previos.clear()
	dia2_completado = false
	dia2_paso_desbloqueado = 0
	dia2_fases_comandos_mostradas.clear()
	dia2_reacciones_emitidas.clear()
	dia3_completado = false
	dia3_paso_desbloqueado = 0
	dia3_fases_comandos_mostradas.clear()
	dia3_reacciones_emitidas.clear()
	dia3_ssh_verificado = false
	dia3_b64_resuelto = false
	dia3_rot13_resuelto = false
	dia3_sudo_auditado = false
	dia3_grep_resuelto = false
	dia3_enum_verificado = false
	dia3_nmap_verificado = false
	dia3_exif_volcado = false
	dia3_ruta_red = "puerto"
	dia4_completado = false
	dia4_etapa = 0
	dia4_reacciones_emitidas.clear()
	dia4_fallos_token = 0
	dia4_tiempo_espera_token = 0.0
	dia4_pista_token_mostrada = false
	esperando_tecla_fin_dia = false
	dia_pendiente_modal = 0
	_reiniciar_estado_brecha_70()
	ips_bloqueadas.clear()
	puertos_cerrados.clear()
	claves_usadas.clear()
	archivos_visibles.clear()
	archivos_descubiertos.clear()
	puzzle_sellar_activo = false
	puzzle_sellar_resuelto = false
	puzzle_logs_activo = false
	puzzle_logs_resuelto = false
	exif_captura_inspeccionada = false
	exif_camara_inspeccionada = false


func _detener_pulso_intrusion_previa() -> void:
	if is_instance_valid(pulso_intrusion_tween) and pulso_intrusion_tween.is_running():
		pulso_intrusion_tween.kill()
	pulso_intrusion_tween = null
	if is_instance_valid(margen_principal):
		margen_principal.modulate = Color.WHITE
	if is_instance_valid(vista_terminal):
		vista_terminal.modulate = Color.WHITE
	if is_instance_valid(%CapaTransicion):
		%CapaTransicion.modulate = Color(1.0, 1.0, 1.0, 0.0)


func _reproducir_pulso_intrusion_previa() -> void:
	_detener_pulso_intrusion_previa()
	if is_instance_valid(audio_error):
		audio_error.play()

	pulso_intrusion_tween = create_tween()
	if is_instance_valid(%CapaTransicion):
		%CapaTransicion.visible = true
		%CapaTransicion.scale = Vector2.ONE
		%CapaTransicion.modulate = Color(1.0, 1.0, 1.0, 0.0)

	# Destellos rápidos y marcados en el contenedor principal y la capa de pantalla (sin alterar layout)
	var picos: Array[Dictionary] = [
		{"ui": Color(1.0, 0.25, 0.2, 1.0), "capa": 0.75, "dur": 0.08, "audio": false},
		{"ui": Color(1.0, 0.85, 0.25, 1.0), "capa": 0.10, "dur": 0.07, "audio": false},
		{"ui": Color(1.0, 0.18, 0.18, 1.0), "capa": 0.88, "dur": 0.09, "audio": true},
		{"ui": Color(1.0, 0.78, 0.2, 1.0), "capa": 0.08, "dur": 0.07, "audio": false},
		{"ui": Color(1.0, 0.28, 0.2, 1.0), "capa": 0.65, "dur": 0.08, "audio": false}
	]
	for paso: Dictionary in picos:
		if bool(paso["audio"]):
			pulso_intrusion_tween.tween_callback(func() -> void:
				if is_instance_valid(audio_error):
					audio_error.play()
			)
		var dur: float = float(paso["dur"])
		var color_ui: Color = paso["ui"]
		var alpha_capa: float = float(paso["capa"])
		var primero: bool = true
		if is_instance_valid(margen_principal):
			pulso_intrusion_tween.tween_property(margen_principal, "modulate", color_ui, dur)
			primero = false
		if is_instance_valid(vista_terminal):
			if primero:
				pulso_intrusion_tween.tween_property(vista_terminal, "modulate", color_ui, dur)
				primero = false
			else:
				pulso_intrusion_tween.parallel().tween_property(vista_terminal, "modulate", color_ui, dur)
		if is_instance_valid(%CapaTransicion):
			if primero:
				pulso_intrusion_tween.tween_property(%CapaTransicion, "modulate:a", alpha_capa, dur)
			else:
				pulso_intrusion_tween.parallel().tween_property(%CapaTransicion, "modulate:a", alpha_capa, dur)

	if is_instance_valid(margen_principal):
		pulso_intrusion_tween.tween_property(margen_principal, "modulate", Color.WHITE, 0.12)
	if is_instance_valid(vista_terminal):
		pulso_intrusion_tween.parallel().tween_property(vista_terminal, "modulate", Color.WHITE, 0.12)
	if is_instance_valid(%CapaTransicion):
		pulso_intrusion_tween.parallel().tween_property(%CapaTransicion, "modulate:a", 0.0, 0.12)


func _mostrar_senales_previas_intrusion_dia2() -> void:
	_cambiar_estado_jornada(EstadoJornada.SENALES_INTRUSION)
	vista_terminal.clear()
	vista_terminal.append_text("[color=#ffaa00][b]>>> [ALERTA TEMPRANA - SEÑALES PREVIAS DE INTRUSIÓN][/b][/color]\n")
	vista_terminal.append_text("[color=#ff5555]+------------------------------------------------------------+\n")
	vista_terminal.append_text("| [RED-S7] Tráfico anómalo detectado en puertos internos     |\n")
	vista_terminal.append_text("| ORIGEN: IP externa no autorizada :: ESCANEO ACTIVO         |\n")
	vista_terminal.append_text("+------------------------------------------------------------+[/color]\n\n")
	vista_terminal.append_text("[color=#cccccc]Alguien está intentando colarse en la subred de Elysium. El temporizador de intrusión sigue pausado (0.0) mientras revisas esta alerta.[/color]\n")
	vista_terminal.append_text("[color=yellow]>>> Escribe [url=continuar][color=cyan]continuar[/color][/url] (o presiona Enter) para iniciar el turno operativo (flujo %.2fx).[/color]\n\n" % multiplicador_extraccion)
	_reproducir_pulso_intrusion_previa()


func _es_dia2_campana() -> bool:
	if modo_incidente_activo or _es_dia_capacitacion():
		return false
	var gestor_progreso: Node = _obtener_gestor_progreso()
	return gestor_progreso != null and int(gestor_progreso.get("dia_actual")) == 2


func _tiene_contencion_red_real_dia2() -> bool:
	var ip_ok: bool = not ip_real_actual.is_empty() and ips_bloqueadas.has(ip_real_actual)
	var puerto_ok: bool = not puerto_real_actual.is_empty() and puertos_cerrados.has(puerto_real_actual)
	return ip_ok or puerto_ok


func _mostrar_pista_progresion_dia2(fase: String) -> void:
	if _es_dia_capacitacion() or dia2_fases_comandos_mostradas.has(fase):
		return
	var texto_pista: String = Dia2DatosScript.obtener_pista_progresion(fase)
	if texto_pista.is_empty():
		return
	dia2_fases_comandos_mostradas.append(fase)
	vista_terminal.append_text(texto_pista)


func _emitir_reaccion_intruso_dia2(accion: String, objetivo: String = "", exito: bool = true) -> void:
	if not juego_iniciado or juego_terminado:
		return
	if _es_dia3_campana():
		_emitir_reaccion_intruso_dia3(accion, objetivo, exito)
		return
	if _es_dia4_campana():
		_emitir_reaccion_intruso_dia4(accion, objetivo, exito)
		return
	if not _es_dia2_campana():
		return
	var clave_reaccion: String = "%s|%s|%s" % [accion.strip_edges().to_lower(), objetivo.strip_edges().to_lower(), str(exito)]
	if dia2_reacciones_emitidas.has(clave_reaccion):
		return
	var reaccion: String = Dia2DatosScript.obtener_reaccion_intruso(accion, objetivo, exito, maxi(1, dia2_paso_desbloqueado))
	if reaccion.is_empty():
		return
	dia2_reacciones_emitidas.append(clave_reaccion)
	vista_terminal.append_text(reaccion)


func _emitir_reaccion_intruso_dia3(accion: String, objetivo: String = "", exito: bool = true) -> void:
	if not _es_dia3_campana() or not juego_iniciado or juego_terminado:
		return
	var clave_reaccion_d3: String = "%s|%s|%s" % [accion.strip_edges().to_lower(), objetivo.strip_edges().to_lower(), str(exito)]
	if dia3_reacciones_emitidas.has(clave_reaccion_d3):
		return
	var reaccion_d3: String = DatosEvidencia.Dia3.obtener_reaccion_intruso(accion, objetivo, exito, maxi(1, dia3_paso_desbloqueado))
	if reaccion_d3.is_empty():
		return
	dia3_reacciones_emitidas.append(clave_reaccion_d3)
	vista_terminal.append_text(reaccion_d3)


func _desbloquear_paso_dia2(paso: int) -> void:
	if not _es_dia2_campana() or paso <= dia2_paso_desbloqueado or paso < 1 or paso > 4:
		return
	if dia2_paso_desbloqueado >= 1:
		var rastro_previo: String = Dia2DatosScript.obtener_rastro_contencion(dia2_paso_desbloqueado)
		if not rastro_previo.is_empty():
			vista_terminal.append_text(rastro_previo)
		var pista_quimera: String = Dia2DatosScript.obtener_pista_quimera_paso(dia2_paso_desbloqueado)
		if not pista_quimera.is_empty():
			vista_terminal.append_text(pista_quimera)
		var microsuceso: String = Dia2DatosScript.obtener_microsuceso_paso(paso)
		if not microsuceso.is_empty():
			vista_terminal.append_text(microsuceso)
		for arch_previo: String in Dia2DatosScript.obtener_archivos_paso(dia2_paso_desbloqueado):
			_eliminar_archivo_lista(arch_previo)
	dia2_paso_desbloqueado = paso
	for arch_nuevo: String in Dia2DatosScript.obtener_archivos_paso(paso):
		_desbloquear_archivo(arch_nuevo, "")
	var aviso_paso: String = Dia2DatosScript.obtener_aviso_paso(paso)
	if not aviso_paso.is_empty():
		vista_terminal.append_text(aviso_paso)
	_mostrar_pista_progresion_dia2("fase_%d" % paso)


func _avanzar_progresion_dia2() -> void:
	if not _es_dia2_campana() or not juego_iniciado or dia2_completado:
		return
	var paso_objetivo: int = Dia2DatosScript.obtener_paso_actual(
		_tiene_contencion_red_real_dia2(),
		puzzle_sellar_resuelto,
		puzzle_logs_resuelto,
		exif_captura_inspeccionada or exif_camara_inspeccionada
	)
	if paso_objetivo >= 5:
		_verificar_fin_dia2()
		return
	if paso_objetivo > dia2_paso_desbloqueado:
		_desbloquear_paso_dia2(paso_objetivo)


func _iniciar_operacion_dia2_desde_senales() -> void:
	_detener_pulso_intrusion_previa()
	tiempo_hacker = 0.0
	_cambiar_estado_jornada(EstadoJornada.OPERACION_ACTIVA)
	vista_terminal.clear()
	vista_terminal.append_text("[color=green]>>> TURNO OPERATIVO INICIADO (flujo %.2fx). Escribe 'ayuda' o abre los archivos del panel.[/color]\n\n" % multiplicador_extraccion)
	_desbloquear_paso_dia2(1)


func _es_dia3_campana() -> bool:
	if modo_incidente_activo or _es_dia_capacitacion():
		return false
	var gestor_progreso: Node = _obtener_gestor_progreso()
	return gestor_progreso != null and int(gestor_progreso.get("dia_actual")) == 3


func _tiene_contencion_red_real_dia3() -> bool:
	var ip_ok: bool = not ip_real_actual.is_empty() and ips_bloqueadas.has(ip_real_actual)
	var puerto_ok: bool = not puerto_real_actual.is_empty() and puertos_cerrados.has(puerto_real_actual)
	return ip_ok or puerto_ok


func _registrar_bifurcacion_red_dia3(ruta: String) -> void:
	if not _es_dia3_campana() or not juego_iniciado or dia3_completado:
		return
	if dia3_paso_desbloqueado != 1:
		return
	dia3_ruta_red = ruta
	if not dia3_enum_verificado:
		vista_terminal.append_text("[color=cyan]>>> [VERIFICACIÓN PENDIENTE]: Contención de red registrada; ejecuta [url=enum4linux s7-node.internal][color=yellow]enum4linux s7-node.internal[/color][/url] para liberar el siguiente registro.[/color]\n\n")


func _mostrar_senales_previas_intrusion_dia3() -> void:
	_cambiar_estado_jornada(EstadoJornada.SENALES_INTRUSION)
	vista_terminal.clear()
	var pasos_alerta: Array[Dictionary] = DatosEvidencia.Dia3.obtener_pasos_alerta_temprana(multiplicador_extraccion)
	if consola_animada != null:
		consola_animada.reproducir_secuencia(pasos_alerta)
	else:
		for paso: Dictionary in pasos_alerta:
			vista_terminal.append_text(str(paso.get("texto", "")))
	_reproducir_pulso_intrusion_previa()


func _mostrar_pista_progresion_dia3(fase: String) -> void:
	if _es_dia_capacitacion() or dia3_fases_comandos_mostradas.has(fase):
		return
	var texto_pista: String = DatosEvidencia.Dia3.obtener_pista_progresion(fase)
	if texto_pista.is_empty():
		return
	dia3_fases_comandos_mostradas.append(fase)
	vista_terminal.append_text(texto_pista)


func _desbloquear_paso_dia3(paso: int) -> void:
	if not _es_dia3_campana() or paso <= dia3_paso_desbloqueado or paso < 1 or paso > 4:
		return
	if dia3_paso_desbloqueado >= 1:
		var rastro_previo: String = DatosEvidencia.Dia3.obtener_rastro_contencion(dia3_paso_desbloqueado)
		if not rastro_previo.is_empty():
			vista_terminal.append_text(rastro_previo)
		var pista_quimera: String = DatosEvidencia.Dia3.obtener_pista_quimera_bloqueo_ip() if (dia3_paso_desbloqueado == 1 and dia3_ruta_red == "ip") else DatosEvidencia.Dia3.obtener_pista_quimera_paso(dia3_paso_desbloqueado)
		if not pista_quimera.is_empty():
			vista_terminal.append_text(pista_quimera)
		var microsuceso: String = DatosEvidencia.Dia3.obtener_microsuceso_paso(paso)
		if not microsuceso.is_empty():
			vista_terminal.append_text(microsuceso)
		for arch_previo: String in DatosEvidencia.Dia3.obtener_archivos_paso(dia3_paso_desbloqueado, dia3_ruta_red):
			_eliminar_archivo_lista(arch_previo)
		if dia3_paso_desbloqueado == 2:
			_eliminar_archivo_lista("d3_enlace_interno.log")
			_eliminar_archivo_lista("d3_pivote_ip.log")
		elif dia3_paso_desbloqueado == 3:
			_eliminar_archivo_lista("d3_telemetria_s7b.log")
			_eliminar_archivo_lista("d3_auditoria_turnos.log")
	dia3_paso_desbloqueado = paso
	for arch_nuevo: String in DatosEvidencia.Dia3.obtener_archivos_paso(paso, dia3_ruta_red):
		_desbloquear_archivo(arch_nuevo, "")
	var aviso_paso: String = DatosEvidencia.Dia3.obtener_aviso_paso(paso, dia3_ruta_red)
	if not aviso_paso.is_empty():
		vista_terminal.append_text(aviso_paso)
	_mostrar_pista_progresion_dia3("fase_%d" % paso)
	refrescar_lista_archivos()


func _avanzar_progresion_dia3() -> void:
	if not _es_dia3_campana() or not juego_iniciado or dia3_completado:
		return
	var paso_objetivo: int = DatosEvidencia.Dia3.obtener_paso_actual(
		_tiene_contencion_red_real_dia3() and dia3_enum_verificado,
		puzzle_sellar_resuelto,
		puzzle_logs_resuelto,
		dia3_exif_volcado
	)
	if paso_objetivo >= 5:
		_verificar_fin_dia3()
		return
	if paso_objetivo > dia3_paso_desbloqueado:
		_desbloquear_paso_dia3(dia3_paso_desbloqueado + 1)


func _iniciar_operacion_dia3_desde_senales() -> void:
	_detener_pulso_intrusion_previa()
	tiempo_hacker = 0.0
	_cambiar_estado_jornada(EstadoJornada.OPERACION_ACTIVA)
	vista_terminal.clear()
	vista_terminal.append_text("[color=green]>>> TURNO OPERATIVO DÍA 3 INICIADO (flujo %.2fx). Escribe 'ayuda' o abre los archivos del panel.[/color]\n\n" % multiplicador_extraccion)
	_desbloquear_paso_dia3(1)


func _verificar_fin_dia3() -> void:
	if _es_dia_capacitacion() or modo_incidente_activo or dia3_completado or not juego_iniciado:
		return
	var gestor_progreso: Node = _obtener_gestor_progreso()
	if gestor_progreso == null or int(gestor_progreso.get("dia_actual")) != 3:
		return
	if DatosEvidencia.Dia3.esta_jornada_completa(
		_tiene_contencion_red_real_dia3() and dia3_enum_verificado,
		puzzle_sellar_resuelto,
		puzzle_logs_resuelto,
		dia3_exif_volcado
	):
		dia3_completado = true
		var rastro_final_d3: String = DatosEvidencia.Dia3.obtener_rastro_contencion(4)
		if not rastro_final_d3.is_empty():
			vista_terminal.append_text(rastro_final_d3)
		var pista_final_d3: String = DatosEvidencia.Dia3.obtener_pista_quimera_paso(4)
		if not pista_final_d3.is_empty():
			vista_terminal.append_text(pista_final_d3)
		vista_terminal.append_text("[color=#00ff99]>>> [JORNADA DÍA 3 COMPLETADA]: Contención perimetral, auditoría SSH + doble cifrado, cruce S7-B y verificación EXIF completados.[/color]\n\n")
		refrescar_lista_archivos()
		_programar_menu_dia_completado(3)


func _es_dia4_campana() -> bool:
	if modo_incidente_activo or _es_dia_capacitacion():
		return false
	var gestor_progreso: Node = _obtener_gestor_progreso()
	return gestor_progreso != null and int(gestor_progreso.get("dia_actual")) == 4


func _emitir_reaccion_intruso_dia4(accion: String, objetivo: String = "", exito: bool = true) -> void:
	if not _es_dia4_campana() or not juego_iniciado or juego_terminado:
		return
	var clave_reaccion_d4: String = "%s|%s|%s" % [accion.strip_edges().to_lower(), objetivo.strip_edges().to_lower(), str(exito)]
	if dia4_reacciones_emitidas.has(clave_reaccion_d4):
		return
	var reaccion_d4: String = DatosEvidencia.Dia4.obtener_reaccion_intruso(accion, objetivo, exito, maxi(1, dia4_etapa))
	if reaccion_d4.is_empty():
		return
	dia4_reacciones_emitidas.append(clave_reaccion_d4)
	vista_terminal.append_text(reaccion_d4)


func _mostrar_senales_previas_intrusion_dia4() -> void:
	_cambiar_estado_jornada(EstadoJornada.SENALES_INTRUSION)
	vista_terminal.clear()
	var pasos_alerta: Array[Dictionary] = DatosEvidencia.Dia4.obtener_pasos_alerta_temprana(multiplicador_extraccion)
	if consola_animada != null:
		consola_animada.reproducir_secuencia(pasos_alerta)
	else:
		for paso: Dictionary in pasos_alerta:
			vista_terminal.append_text(str(paso.get("texto", "")))
	_reproducir_pulso_intrusion_previa()


func _iniciar_operacion_dia4_desde_senales() -> void:
	_detener_pulso_intrusion_previa()
	tiempo_hacker = 0.0
	_cambiar_estado_jornada(EstadoJornada.OPERACION_ACTIVA)
	dia4_etapa = 1
	vista_terminal.clear()
	vista_terminal.append_text("[color=#ff4444]>>> JORNADA FINAL DÍA 4 INICIADA (flujo %.2fx). Control del servidor disputado.[/color]\n\n" % multiplicador_extraccion)
	vista_terminal.append_text(DatosEvidencia.Dia4.obtener_directiva_etapa(dia4_etapa, ip_real_actual, puerto_real_actual, _es_autocompletado_activo()))
	refrescar_lista_archivos()


func _avanzar_etapa_dia4(etapa_esperada: int, accion: String, objetivo: String = "") -> bool:
	if not _es_dia4_campana() or not juego_iniciado or juego_terminado or dia4_etapa != etapa_esperada:
		return false
	_emitir_reaccion_intruso_dia4(accion, objetivo, true)
	var rastro: String = DatosEvidencia.Dia4.obtener_rastro_etapa(etapa_esperada)
	if not rastro.is_empty():
		vista_terminal.append_text(rastro)
	var pista_q: String = DatosEvidencia.Dia4.obtener_pista_quimera_etapa(etapa_esperada)
	if not pista_q.is_empty():
		vista_terminal.append_text(pista_q)
	if etapa_esperada == 7:
		cooldown_ping = 0.0
	elif etapa_esperada == 10:
		cooldown_bloqueo = 0.0
	dia4_etapa = etapa_esperada + 1
	match etapa_esperada:
		5:
			_desbloquear_archivo("d4_brecha_nucleo.log", "")
		12:
			_eliminar_archivo_lista("d4_brecha_nucleo.log")
			_desbloquear_archivo("d4_nodo_quimera.log", "")
		19:
			_eliminar_archivo_lista("d4_nodo_quimera.log")
			_desbloquear_archivo("d4_purga_memoria.log", "")
		20:
			_desbloquear_archivo("d4_registro_sujetos.log", "")
		21:
			_eliminar_archivo_lista("d4_purga_memoria.log")
			_eliminar_archivo_lista("d4_registro_sujetos.log")
			_desbloquear_archivo("d4_evidencia_s7.jpg", "")
		24:
			_eliminar_archivo_lista("d4_evidencia_s7.jpg")
			dia4_fallos_token = 0
			dia4_tiempo_espera_token = 0.0
			dia4_pista_token_mostrada = false
		25:
			_desbloquear_archivo("d4_quimera_maestro.log", "")
			dia4_tiempo_espera_token = 0.0
		26:
			decisiones_disponibles = true
			amenaza_congelada = true
			dia4_completado = true
	var microsuceso: String = DatosEvidencia.Dia4.obtener_microsuceso_etapa(dia4_etapa)
	if not microsuceso.is_empty():
		vista_terminal.append_text(microsuceso)
	vista_terminal.append_text(DatosEvidencia.Dia4.obtener_directiva_etapa(dia4_etapa, ip_real_actual, puerto_real_actual, _es_autocompletado_activo()))
	refrescar_lista_archivos()
	return true


func _process(delta: float) -> void:
	if estado_jornada != EstadoJornada.OPERACION_ACTIVA or not juego_iniciado or juego_terminado:
		return

	# --- RITMO DINÁMICO ---
	tiempo_juego += delta
	if _es_intrusion_campana_activa():
		tiempo_hacker += delta

	# Avance continuo de la barra de extracción según velocidad dinámica (solo en Días 2 y 3)
	if not amenaza_congelada and _es_intrusion_campana_activa():
		var gestor_progreso: Node = _obtener_gestor_progreso()
		var amenaza_previa: float = nivel_amenaza
		if gestor_progreso != null:
			velocidad_extraccion = gestor_progreso.calcular_velocidad_intrusion(velocidad_base * multiplicador_extraccion, 0.0)
			nivel_amenaza = gestor_progreso.avanzar_intrusion(delta, 1.0)
			nivel_integridad = clampf(nivel_integridad - (nivel_amenaza - amenaza_previa), 0.0, 100.0)
		else:
			velocidad_extraccion = velocidad_base * multiplicador_extraccion
			var avance: float = velocidad_extraccion * delta
			nivel_amenaza = clampf(nivel_amenaza + avance, 0.0, 100.0)
			nivel_integridad = clampf(nivel_integridad - avance, 0.0, 100.0)

		barra_amenaza.value = nivel_amenaza
		barra_integridad.value = nivel_integridad
		actualizar_etiqueta_estado()
		_verificar_brecha_70()
		_actualizar_efectos_brecha_70(delta)

	# --- REDUCCIÓN DE COOLDOWNS ---
	if cooldown_bloqueo > 0.0:
		cooldown_bloqueo = max(0.0, cooldown_bloqueo - delta)
	if cooldown_aislar > 0.0:
		cooldown_aislar = max(0.0, cooldown_aislar - delta)
	if cooldown_ping > 0.0:
		cooldown_ping = max(0.0, cooldown_ping - delta)
	if cooldown_token > 0.0:
		cooldown_token = max(0.0, cooldown_token - delta)

	# --- MENSAJES BURLONES DEL HACKER (solo tras acciones reales del jugador) ---
	if _es_intrusion_campana_activa():
		if _es_dia2_campana():
			if not amenaza_congelada:
				tiempo_inactividad += delta
				if tiempo_inactividad >= TIEMPO_RESCATE:
					tiempo_inactividad = 0.0
					var recordatorio: String = Dia2DatosScript.obtener_recordatorio_paso(dia2_paso_desbloqueado, ip_real_actual, puerto_real_actual)
					if not recordatorio.is_empty():
						vista_terminal.append_text(recordatorio)
		elif _es_dia3_campana():
			if not amenaza_congelada:
				tiempo_inactividad += delta
				if tiempo_inactividad >= TIEMPO_RESCATE:
					tiempo_inactividad = 0.0
					var recordatorio_d3: String = DatosEvidencia.Dia3.obtener_recordatorio_paso(dia3_paso_desbloqueado, ip_real_actual, puerto_real_actual)
					if not recordatorio_d3.is_empty():
						vista_terminal.append_text(recordatorio_d3)
		elif _es_dia4_campana():
			if not amenaza_congelada:
				if dia4_etapa == 25 and not dia4_pista_token_mostrada:
					dia4_tiempo_espera_token += delta
					if dia4_tiempo_espera_token >= DatosEvidencia.Dia4.TIEMPO_PISTA_TOKEN:
						dia4_pista_token_mostrada = true
						vista_terminal.append_text(DatosEvidencia.Dia4.obtener_pista_token_correo(true))
				tiempo_inactividad += delta
				if tiempo_inactividad >= TIEMPO_RESCATE:
					tiempo_inactividad = 0.0
					var recordatorio_d4: String = DatosEvidencia.Dia4.obtener_recordatorio_etapa(dia4_etapa, ip_real_actual, puerto_real_actual)
					if not recordatorio_d4.is_empty():
						vista_terminal.append_text(recordatorio_d4)
		else:
			var jugador_actuo: bool = not archivos_leidos.is_empty() or not ips_bloqueadas.is_empty() or not puertos_cerrados.is_empty() or puzzle_sellar_resuelto
			if jugador_actuo:
				if tiempo_hacker >= 20.0 and not hacker_msg_1:
					hacker_msg_1 = true
					vista_terminal.append_text("\n[color=purple][INTRUSO]: ¿Crees que puedes detenerme con eso? Patético.[/color]\n")

				if tiempo_hacker >= 45.0 and not hacker_msg_2:
					hacker_msg_2 = true
					vista_terminal.append_text("\n[color=purple][INTRUSO]: Elysium te está mintiendo, operador. Pregúntate qué es Quimera.[/color]\n")

				if tiempo_hacker >= 60.0 and not hacker_msg_4:
					hacker_msg_4 = true
					vista_terminal.append_text("\n[color=purple][INTRUSO]: Te estás quedando sin tiempo, operador. ¿O crees que Elysium te va a salvar?[/color]\n")

				if tiempo_hacker >= 75.0 and not hacker_msg_3:
					hacker_msg_3 = true
					vista_terminal.append_text("\n[color=purple][INTRUSO]: Ya casi termino. No te preocupes, a ti no te van a culpar... bueno, sí.[/color]\n")

			# --- TIMER DE RESCATE Y RUIDO AMBIENTAL (pausados durante el clímax) ---
			if not amenaza_congelada:
				# Salvavidas contra estancamiento
				tiempo_inactividad += delta
				if tiempo_inactividad >= TIEMPO_RESCATE:
					tiempo_inactividad = 0.0
					_forzar_siguiente_archivo()

				# Ruido de fondo cíclico
				tiempo_ruido += delta
				if tiempo_ruido >= INTERVALO_RUIDO:
					tiempo_ruido = 0.0
					var clave_ruido: String = ARCHIVOS_RUIDO.pick_random()
					if DatosEvidencia.ARCHIVOS.has(clave_ruido):
						imprimir_ruido("\n>>> [SISTEMA] " + DatosEvidencia.ARCHIVOS[clave_ruido])

	# Comprobar condiciones de derrota
	if nivel_amenaza >= 100.0 or nivel_integridad <= 0.0:
		nivel_amenaza = 100.0
		nivel_integridad = 0.0
		barra_amenaza.value = 100.0
		barra_integridad.value = 0.0
		actualizar_etiqueta_estado()
		disparar_game_over("BRECHA TOTAL: El servidor colapsó y la conexión ha sido neutralizada.")

func actualizar_etiqueta_estado() -> void:
	if not is_instance_valid(etiqueta_estado): return

	var sufijo_flujo: String = "\nFLUJO: %.2fx" % multiplicador_extraccion
	if modo_incidente_activo:
		var gestor_progreso: Node = _obtener_gestor_progreso()
		if gestor_progreso != null:
			sufijo_flujo += " | VIDAS: %d/%d" % [int(gestor_progreso.get("vidas_actuales")), int(gestor_progreso.get("vidas_maximas"))]
	if nivel_amenaza >= 100.0 or nivel_integridad <= 0.0:
		etiqueta_estado.text = "ESTADO: SISTEMA COLAPSADO" + sufijo_flujo
		etiqueta_estado.self_modulate = Color(1.0, 0.2, 0.2)
	elif nivel_amenaza >= 70.0 or nivel_integridad <= 30.0:
		etiqueta_estado.text = "ESTADO: SISTEMA ALTAMENTE COMPROMETIDO" + sufijo_flujo
		etiqueta_estado.self_modulate = Color(1.0, 0.45, 0.1)
	elif nivel_amenaza >= 25.0 or nivel_integridad <= 75.0:
		etiqueta_estado.text = "ESTADO: SISTEMA COMPROMETIDO" + sufijo_flujo
		etiqueta_estado.self_modulate = Color(1.0, 0.9, 0.2)
	else:
		etiqueta_estado.text = "ESTADO: SISTEMA ESTABLE" + sufijo_flujo
		etiqueta_estado.self_modulate = Color(0.2, 1.0, 0.3)
	_actualizar_telemetria_retro()


func _obtener_gestor_progreso() -> Node:
	return get_node_or_null("/root/GestorProgreso")


func _es_intrusion_campana_activa() -> bool:
	if modo_incidente_activo:
		return true
	var gestor_progreso: Node = _obtener_gestor_progreso()
	if gestor_progreso != null and gestor_progreso.has_method("es_intrusion_activa"):
		return bool(gestor_progreso.es_intrusion_activa())
	return true


func _es_autocompletado_activo() -> bool:
	if bool(get_tree().get_meta("modo_auditor", false)):
		return false
	var gestor_progreso: Node = _obtener_gestor_progreso()
	if gestor_progreso != null and gestor_progreso.has_method("es_modo_instructor_activo"):
		return bool(gestor_progreso.es_modo_instructor_activo())
	return true


func _es_dia_capacitacion() -> bool:
	return not modo_incidente_activo and not _es_intrusion_campana_activa()


func _procesar_extraccion_dia1(dato: String) -> void:
	var archivo_resuelto: String = DatosCapacitacionDia1Script.validar_respuesta_reto(archivos_visibles, dato)
	if archivo_resuelto.is_empty():
		audio_error.play()
		vista_terminal.append_text("[color=orange]Dato '%s' no corresponde a ningún reto activo. Revisa los archivos con 'grep', 'base64', 'rot13' o 'exiftool'.[/color]\n\n" % dato)
		return
	if archivo_resuelto == "muestra_codificada.ctf" and not dia1_pasos_previos.has("muestra_codificada.ctf"):
		audio_error.play()
		vista_terminal.append_text("[color=orange]>>> [PASO PREVIO REQUERIDO]: Primero decodifica 'muestra_codificada.ctf' con 'base64 -d' y luego aplica 'rot13' antes de extraer el texto.[/color]\n\n")
		return
	if DatosCapacitacionDia1Script.requiere_grep_previo(archivo_resuelto) and not dia1_pasos_previos.has(archivo_resuelto):
		audio_error.play()
		var cmd_grep_req: String = DatosCapacitacionDia1Script.obtener_comando_previo(archivo_resuelto)
		vista_terminal.append_text("[color=orange]>>> [PASO PREVIO REQUERIDO]: Primero filtra '%s' con 'grep' (ej. %s) antes de extraer el dato.[/color]\n\n" % [archivo_resuelto, cmd_grep_req])
		return
	audio_exito.play()
	_resolver_objetivo_dia1(archivo_resuelto, dato)


func _resolver_objetivo_dia1(archivo_resuelto: String, dato_extraido: String = "") -> void:
	if not _es_dia_capacitacion():
		return
	if not DatosCapacitacionDia1Script.ORDEN_ARCHIVOS_DIA1.has(archivo_resuelto):
		return
	if dia1_resueltos.has(archivo_resuelto):
		return

	var detalle_dato: String = DatosCapacitacionDia1Script.obtener_detalle_extraccion(archivo_resuelto, dato_extraido)
	var resultado: Dictionary = DatosCapacitacionDia1Script.rotar_ventana_resuelto(
		archivos_visibles,
		dia1_resueltos,
		archivo_resuelto,
		3
	)
	archivos_visibles.clear()
	for item_act: Variant in resultado.get("activos", []):
		archivos_visibles.append(str(item_act))
	dia1_resueltos.clear()
	for item_res: Variant in resultado.get("resueltos", []):
		dia1_resueltos.append(str(item_res))
	refrescar_lista_archivos()
	_actualizar_telemetria_retro()

	if archivo_resuelto == "auditoria_puertos.ctf":
		vista_terminal.append_text("[color=#00ff99]>>> [PUERTO 2323/tcp CERRADO - %s]: %s[/color]\n" % [archivo_resuelto, detalle_dato])
		vista_terminal.append_text("[color=#9ee8cf]    Por qué importa: bloquear 2323/tcp impide nuevas entradas telnet no autorizadas en 192.168.10.55 sin afectar los servicios válidos (22/tcp ssh y 80/tcp http).[/color]\n")
	else:
		vista_terminal.append_text("[color=#00ff99]>>> [DATO EXTRAÍDO - %s]: %s ('%s' retirado de la lista activa).[/color]\n" % [archivo_resuelto, detalle_dato, archivo_resuelto])

	var agregado: String = str(resultado.get("agregado", ""))
	if not agregado.is_empty():
		vista_terminal.append_text("[color=cyan]>>> [NUEVA TAREA]: '%s' incorporado a la lista activa.[/color]\n" % agregado)

	if bool(resultado.get("completado_dia1", false)):
		vista_terminal.append_text("\n[color=#00ff99]========================================================[/color]\n")
		vista_terminal.append_text("[color=#00ff99][b]>>> DÍA 1 COMPLETADO (5/5 OBJETIVOS SUPERADOS) <<<[/b][/color]\n")
		vista_terminal.append_text("[color=#b8d8be]Resumen: logs filtrados (grep), red verificada (ping), cadena Base64/ROT13 decodificada, puerto expuesto 2323/tcp cerrado y metadatos EXIF validados.[/color]\n")
		vista_terminal.append_text("[color=#b8d8be]>>> [MEMO DE OFICINA]: Misterio resuelto: quien dejó la impresora del piso 3 al 14%% de tóner y se llevó el último café fue el pasante de mantenimiento.[/color]\n")
		vista_terminal.append_text("[color=cyan]Siguiente paso: elige 'Pasar al siguiente día' (Día 2) o 'Guardar y salir al menú principal'.[/color]\n")
		vista_terminal.append_text("[color=#00ff99]========================================================[/color]\n\n")
		_programar_menu_dia_completado(1)
	else:
		var sig_obj: Dictionary = _obtener_siguiente_pendiente_dia1()
		if not sig_obj.is_empty():
			vista_terminal.append_text("[color=#00e5ff]>>> [PROGRESO DÍA 1: %d/5] Siguiente objetivo: %s (pista: [color=yellow]%s[/color]).[/color]\n\n" % [
				dia1_resueltos.size(),
				str(sig_obj["titulo"]),
				str(sig_obj["pista"]),
			])
		else:
			vista_terminal.append_text("\n")


func _reportar_comando_no_reconocido(texto_original: String, comando_base: String) -> void:
	audio_error.play()
	vista_terminal.append_text("> " + texto_original + "\n")
	if _es_dia_capacitacion():
		vista_terminal.append_text("[color=red]bash: %s: orden no encontrada. Escribe 'ayuda' o 'help'.[/color]\n\n" % comando_base)
	else:
		vista_terminal.append_text("[color=red]Error: Comando no reconocido. Escribe 'ayuda'.[/color]\n\n")
	if juego_iniciado and not _es_dia_capacitacion():
		ajustar_balance(0.0, -PENALIZACION_INTEGRIDAD)
		_modificar_velocidad_extraccion(true)
		vista_terminal.append_text("\n")


func _detener_intervencion_70() -> void:
	if not intervencion_70_activa:
		return
	intervencion_70_activa = false
	if is_instance_valid(entrada_comando):
		entrada_comando.placeholder_text = placeholder_previo_70
		if not juego_terminado and estado_jornada == EstadoJornada.OPERACION_ACTIVA:
			entrada_comando.editable = true
			entrada_comando.call_deferred("grab_focus")


func _reiniciar_estado_brecha_70() -> void:
	brecha_70_disparada = false
	tiempo_parpadeo_70 = 0.0
	tiempo_intervencion_70 = 0.0
	intervencion_70_indice = 0
	_detener_intervencion_70()
	_detener_pulso_intrusion_previa()


func _reproducir_pulso_sutil_70() -> void:
	if is_instance_valid(pulso_intrusion_tween) and pulso_intrusion_tween.is_running():
		return
	if is_instance_valid(audio_error):
		audio_error.play()
	pulso_intrusion_tween = create_tween()
	if is_instance_valid(vista_terminal):
		pulso_intrusion_tween.tween_property(vista_terminal, "modulate", Color(1.0, 0.35, 0.28, 1.0), 0.07)
		pulso_intrusion_tween.tween_property(vista_terminal, "modulate", Color.WHITE, 0.14)
	if is_instance_valid(%CapaTransicion):
		%CapaTransicion.visible = true
		%CapaTransicion.scale = Vector2.ONE
		pulso_intrusion_tween.parallel().tween_property(%CapaTransicion, "modulate:a", 0.32, 0.07)
		pulso_intrusion_tween.tween_property(%CapaTransicion, "modulate:a", 0.0, 0.14)


func _restaurar_control_tras_intervencion_70(duracion: float) -> void:
	await get_tree().create_timer(duracion).timeout
	if not intervencion_70_activa:
		return
	_detener_intervencion_70()
	if is_inside_tree() and estado_jornada == EstadoJornada.OPERACION_ACTIVA and not juego_terminado:
		vista_terminal.append_text("[color=#00ff99]>>> [CONTROL RESTAURADO]: Consola operativa nuevamente.[/color]\n\n")


func _disparar_intervencion_consola_70() -> void:
	if intervencion_70_activa or not juego_iniciado or juego_terminado or estado_jornada != EstadoJornada.OPERACION_ACTIVA:
		return
	if not is_instance_valid(entrada_comando):
		return
	var modo_ev: int = intervencion_70_indice % 3
	intervencion_70_indice += 1
	if is_instance_valid(audio_error):
		audio_error.play()
	match modo_ev:
		0:
			placeholder_previo_70 = entrada_comando.placeholder_text
			intervencion_70_activa = true
			entrada_comando.editable = false
			entrada_comando.placeholder_text = "[CONSOLA INTERVENIDA POR INTRUSO...]"
			vista_terminal.append_text("\n[color=#d28cff][b][INTRUSO :: OVERRIDE][/b]: > ./exfiltrar_nucleo --forzar[/color]\n")
			vista_terminal.append_text("[color=red]>>> [b][INTERVENCIÓN DE CONSOLA][/b]: El intruso bloqueó la entrada brevemente (1.2s)...[/color]\n")
			_restaurar_control_tras_intervencion_70(1.2)
		1:
			vista_terminal.append_text("\n[color=#d28cff][b][INTRUSO :: TTY-0][/b]: > cat /etc/shadow >> /dev/tcp/ext[/color]\n")
			vista_terminal.append_text("[color=#ffaa00]>>> [b][AVISO][/b]: Intento de volcado interceptado por el filtro local.[/color]\n\n")
		_:
			placeholder_previo_70 = entrada_comando.placeholder_text
			intervencion_70_activa = true
			entrada_comando.editable = false
			entrada_comando.placeholder_text = "[SEÑAL INTERCEPTADA - RETOMANDO CONTROL...]"
			vista_terminal.append_text("\n[color=#d28cff][b][INTRUSO :: TTY-0][/b]: > kill -9 auditor_turno[/color]\n")
			vista_terminal.append_text("[color=red]>>> [b][INTERVENCIÓN][/b]: Señal rechazada; restaurando entrada en 0.9s...[/color]\n")
			_restaurar_control_tras_intervencion_70(0.9)


func _actualizar_efectos_brecha_70(delta: float) -> void:
	if not brecha_70_disparada or amenaza_congelada or not _es_intrusion_campana_activa():
		return
	if nivel_amenaza < 70.0 or nivel_amenaza >= 100.0:
		return
	if estado_jornada != EstadoJornada.OPERACION_ACTIVA or not juego_iniciado or juego_terminado:
		return
	tiempo_parpadeo_70 += delta
	if tiempo_parpadeo_70 >= INTERVALO_PARPADEO_70:
		tiempo_parpadeo_70 = 0.0
		_reproducir_pulso_sutil_70()
	tiempo_intervencion_70 += delta
	if tiempo_intervencion_70 >= INTERVALO_INTERVENCION_70:
		tiempo_intervencion_70 = 0.0
		_disparar_intervencion_consola_70()


func _verificar_brecha_70() -> void:
	if brecha_70_disparada or not juego_iniciado or juego_terminado or not _es_intrusion_campana_activa():
		return
	if nivel_amenaza < 70.0 or nivel_amenaza >= 100.0:
		return
	brecha_70_disparada = true
	tiempo_parpadeo_70 = 0.0
	tiempo_intervencion_70 = 0.0
	_reproducir_pulso_intrusion_previa()
	vista_terminal.append_text("\n[color=red][b]>>> [ALERTA CRÍTICA - BRECHA 70%]: Umbral de extracción comprometido en Sector 7. Contén las rutas activas de inmediato.[/b][/color]\n")
	if _es_dia2_campana():
		vista_terminal.append_text("[color=purple][INTRUSO]: 70% dentro de tu turno... un poco más y ni todo Sector 7 podrá ocultar lo que extraje.[/color]\n\n")
	elif _es_dia3_campana():
		vista_terminal.append_text("[color=purple][INTRUSO]: 70% en el Día 3... a este ritmo voy a exponer cada registro del Subnivel S7-B antes de que cierres el enlace.[/color]\n\n")
	elif _es_dia4_campana():
		vista_terminal.append_text("[color=purple][INTRUSO]: 70% sobre el núcleo... si no descubres qué es Quimera antes del colapso, te borrarán la memoria igual que a mí.[/color]\n\n")
	else:
		vista_terminal.append_text("[color=purple][INTRUSO]: 70% superado. Tu perímetro ya está cediendo, operador.[/color]\n\n")


func _verificar_fin_dia2() -> void:
	if _es_dia_capacitacion() or modo_incidente_activo or dia2_completado or not juego_iniciado:
		return
	var gestor_progreso: Node = _obtener_gestor_progreso()
	if gestor_progreso == null or int(gestor_progreso.get("dia_actual")) != 2:
		return
	var ips_reales: Array[String] = []
	if not ip_real_actual.is_empty() and ips_bloqueadas.has(ip_real_actual):
		ips_reales.append(ip_real_actual)
	var puertos_reales: Array[String] = []
	if not puerto_real_actual.is_empty() and puertos_cerrados.has(puerto_real_actual):
		puertos_reales.append(puerto_real_actual)
	if Dia2DatosScript.esta_jornada_completa(
		puzzle_sellar_resuelto,
		puzzle_logs_resuelto,
		ips_reales,
		puertos_reales,
		exif_captura_inspeccionada,
		exif_camara_inspeccionada
	):
		dia2_completado = true
		var rastro_final_d2: String = Dia2DatosScript.obtener_rastro_contencion(4)
		if not rastro_final_d2.is_empty():
			vista_terminal.append_text(rastro_final_d2)
		var pista_final_d2: String = Dia2DatosScript.obtener_pista_quimera_paso(4)
		if not pista_final_d2.is_empty():
			vista_terminal.append_text(pista_final_d2)
		vista_terminal.append_text("[color=#00ff99]>>> [JORNADA DÍA 2 COMPLETADA]: Contención inicial, decodificación, cruce de logs y EXIF verificados.[/color]\n\n")
		_programar_menu_dia_completado(2)


func _completar_incidente_si_aplica() -> void:
	if not modo_incidente_activo or incidente_actual_id.is_empty():
		return
	var gestor_progreso: Node = _obtener_gestor_progreso()
	if gestor_progreso != null and gestor_progreso.has_method("completar_incidente"):
		gestor_progreso.completar_incidente(incidente_actual_id)


func _configurar_estado_campana_dia() -> void:
	var intrusion_activa: bool = _es_intrusion_campana_activa()
	if is_instance_valid(barra_amenaza):
		barra_amenaza.visible = false
	if not intrusion_activa:
		nivel_amenaza = 0.0
		velocidad_extraccion = 0.0
		if is_instance_valid(barra_amenaza):
			barra_amenaza.value = 0.0
	else:
		var gestor_progreso: Node = _obtener_gestor_progreso()
		if gestor_progreso != null:
			velocidad_extraccion = gestor_progreso.calcular_velocidad_intrusion(velocidad_base * multiplicador_extraccion, 0.0)
	_actualizar_telemetria_retro()


func _aplicar_test_dia(dia: int, texto_original: String) -> void:
	if dia > DIA_MAXIMO_IMPLEMENTADO:
		vista_terminal.append_text("> " + texto_original + "\n")
		vista_terminal.append_text("[color=yellow]>>> [MODO PRUEBA]: El Día %d aún no está implementado (días disponibles: 1, 2, 3 y 4).[/color]\n\n" % dia)
		return
	_cancelar_consola_animada()
	_cerrar_sesion_ssh_silenciosa()
	_detener_pulso_intrusion_previa()
	_ocultar_menu_dia_completado()
	modo_incidente_activo = false
	juego_terminado = false
	if dia == 2 or dia == 3 or dia == 4:
		_cambiar_estado_jornada(EstadoJornada.INICIO_LECTURA)
	else:
		_cambiar_estado_jornada(EstadoJornada.OPERACION_ACTIVA)

	var gestor_progreso: Node = _obtener_gestor_progreso()
	if gestor_progreso != null and gestor_progreso.has_method("establecer_dia"):
		gestor_progreso.establecer_dia(dia)

	nivel_amenaza = 0.0
	nivel_integridad = 100.0
	multiplicador_extraccion = 1.0
	dia2_completado = false
	dia2_paso_desbloqueado = 0
	dia2_fases_comandos_mostradas.clear()
	dia2_reacciones_emitidas.clear()
	dia3_completado = false
	dia3_paso_desbloqueado = 0
	dia3_fases_comandos_mostradas.clear()
	dia3_reacciones_emitidas.clear()
	dia3_ssh_verificado = false
	dia3_b64_resuelto = false
	dia3_rot13_resuelto = false
	dia3_sudo_auditado = false
	dia3_grep_resuelto = false
	dia3_enum_verificado = false
	dia3_nmap_verificado = false
	dia3_exif_volcado = false
	dia3_ruta_red = "puerto"
	dia4_completado = false
	dia4_etapa = 0
	dia4_reacciones_emitidas.clear()
	dia4_fallos_token = 0
	dia4_tiempo_espera_token = 0.0
	dia4_pista_token_mostrada = false
	esperando_tecla_fin_dia = false
	dia_pendiente_modal = 0
	_reiniciar_estado_brecha_70()
	ips_bloqueadas.clear()
	puertos_cerrados.clear()
	claves_usadas.clear()
	archivos_descubiertos.clear()
	puzzle_sellar_activo = false
	puzzle_sellar_resuelto = false
	puzzle_logs_activo = false
	puzzle_logs_resuelto = false
	exif_captura_inspeccionada = false
	exif_camara_inspeccionada = false
	tiempo_hacker = 0.0
	tiempo_ruido = 0.0
	tiempo_inactividad = 0.0
	hacker_msg_1 = false
	hacker_msg_2 = false
	hacker_msg_3 = false
	hacker_msg_4 = false
	if is_instance_valid(barra_amenaza):
		barra_amenaza.value = 0.0
	if is_instance_valid(barra_integridad):
		barra_integridad.value = 100.0

	_configurar_estado_campana_dia()
	actualizar_etiqueta_estado()
	if dia == 1:
		dia1_resueltos.clear()
		dia1_pasos_previos.clear()
		archivos_visibles = Dia1DatosScript.obtener_archivos_iniciales()
	elif dia == 2:
		archivos_visibles = Dia2DatosScript.obtener_archivos_iniciales()
	elif dia == 3:
		archivos_visibles = DatosEvidencia.Dia3.obtener_archivos_iniciales()
	elif dia == 4:
		archivos_visibles = DatosEvidencia.Dia4.obtener_archivos_iniciales()
	else:
		archivos_visibles = ["correo_rrhh", "manual_elysium", "log_borrado", "manual_comandos"]
	refrescar_lista_archivos()

	vista_terminal.append_text("> " + texto_original + "\n")
	if dia == 1:
		vista_terminal.append_text("[color=#00ff99]>>> [MODO PRUEBA - DÍA 1]: Inducción activa. Barra de intrusión desactivada.[/color]\n\n")
	elif dia == 2:
		velocidad_base = Dia2DatosScript.VELOCIDAD_BASE
		multiplicador_extraccion = Dia2DatosScript.MULTIPLICADOR_INICIAL
		_configurar_estado_campana_dia()
		actualizar_etiqueta_estado()
		vista_terminal.append_text("[color=#ffaa00]>>> [DÍA 2 - LECTURA INICIAL]: Temporizador pausado. Lee 'correo_rrhh' / 'manual_comandos' y escribe 'cerrar' o 'operar' para iniciar el flujo suave (%.2fx).[/color]\n\n" % multiplicador_extraccion)
	elif dia == 3:
		velocidad_base = DatosEvidencia.Dia3.VELOCIDAD_BASE
		multiplicador_extraccion = DatosEvidencia.Dia3.MULTIPLICADOR_INICIAL
		_configurar_estado_campana_dia()
		actualizar_etiqueta_estado()
		vista_terminal.append_text(DatosEvidencia.Dia3.obtener_aviso_lectura_inicial(multiplicador_extraccion))
	elif dia == 4:
		velocidad_base = DatosEvidencia.Dia4.VELOCIDAD_BASE
		multiplicador_extraccion = DatosEvidencia.Dia4.MULTIPLICADOR_INICIAL
		_configurar_estado_campana_dia()
		actualizar_etiqueta_estado()
		vista_terminal.append_text(DatosEvidencia.Dia4.obtener_aviso_lectura_inicial(multiplicador_extraccion))
	else:
		vista_terminal.append_text("[color=#ffaa00]>>> [MODO PRUEBA - DÍA %d]: Ataque activo. Barra de intrusión con clamp activa (velocidad %.2fx).[/color]\n\n" % [dia, velocidad_extraccion])


func _mostrar_menu_dia_completado(dia_completado: int) -> void:
	_cambiar_estado_jornada(EstadoJornada.JORNADA_COMPLETADA)
	if panel_dia_completado == null:
		panel_dia_completado = PanelContainer.new()
		panel_dia_completado.name = "PanelDiaCompletado"
		panel_dia_completado.set_anchors_preset(Control.PRESET_CENTER)
		panel_dia_completado.grow_horizontal = Control.GROW_DIRECTION_BOTH
		panel_dia_completado.grow_vertical = Control.GROW_DIRECTION_BOTH
		panel_dia_completado.custom_minimum_size = Vector2(340, 210)

		var estilo_panel: StyleBoxFlat = StyleBoxFlat.new()
		estilo_panel.bg_color = Color(0.02, 0.035, 0.03, 0.97)
		estilo_panel.border_color = Color(0.15, 0.75, 0.4, 0.95)
		estilo_panel.set_border_width_all(2)
		estilo_panel.set_corner_radius_all(6)
		panel_dia_completado.add_theme_stylebox_override("panel", estilo_panel)

		var margen_dc: MarginContainer = MarginContainer.new()
		margen_dc.add_theme_constant_override("margin_left", 18)
		margen_dc.add_theme_constant_override("margin_top", 16)
		margen_dc.add_theme_constant_override("margin_right", 18)
		margen_dc.add_theme_constant_override("margin_bottom", 16)
		panel_dia_completado.add_child(margen_dc)

		var vbox_dc: VBoxContainer = VBoxContainer.new()
		vbox_dc.add_theme_constant_override("separation", 10)
		margen_dc.add_child(vbox_dc)

		etiqueta_titulo_dia_completado = Label.new()
		etiqueta_titulo_dia_completado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vbox_dc.add_child(etiqueta_titulo_dia_completado)

		boton_repetir_dia = Button.new()
		boton_repetir_dia.text = "Repetir día"
		boton_repetir_dia.custom_minimum_size = Vector2(280, 40)
		_estilizar_boton_crt(boton_repetir_dia)
		boton_repetir_dia.pressed.connect(_on_repetir_dia_pressed)
		vbox_dc.add_child(boton_repetir_dia)

		boton_guardar_salir_dia = Button.new()
		boton_guardar_salir_dia.text = "Guardar y salir al menú principal"
		boton_guardar_salir_dia.custom_minimum_size = Vector2(280, 40)
		_estilizar_boton_crt(boton_guardar_salir_dia)
		boton_guardar_salir_dia.pressed.connect(_on_guardar_salir_menu_pressed)
		vbox_dc.add_child(boton_guardar_salir_dia)

		boton_siguiente_dia = Button.new()
		boton_siguiente_dia.text = "Pasar al siguiente día"
		boton_siguiente_dia.custom_minimum_size = Vector2(280, 40)
		_estilizar_boton_crt(boton_siguiente_dia)
		boton_siguiente_dia.pressed.connect(_on_pasar_siguiente_dia_pressed)
		vbox_dc.add_child(boton_siguiente_dia)

		add_child(panel_dia_completado)

	etiqueta_titulo_dia_completado.text = "DÍA 1 COMPLETADO (5/5 OBJETIVOS)" if dia_completado == 1 else ("DÍA %d COMPLETADO" % dia_completado)
	var siguiente_disponible: bool = dia_completado < DIA_MAXIMO_IMPLEMENTADO
	boton_siguiente_dia.disabled = not siguiente_disponible
	boton_siguiente_dia.text = "Pasar al siguiente día" if siguiente_disponible else "Día %d (En desarrollo)" % (dia_completado + 1)
	panel_dia_completado.modulate.a = 0.0
	panel_dia_completado.visible = true
	var tween_menu: Tween = create_tween()
	tween_menu.tween_property(panel_dia_completado, "modulate:a", 1.0, 0.28).set_trans(Tween.TRANS_SINE)
	if not boton_siguiente_dia.disabled:
		boton_siguiente_dia.grab_focus()
	else:
		boton_repetir_dia.grab_focus()


func _programar_menu_dia_completado(dia_completado: int) -> void:
	_cambiar_estado_jornada(EstadoJornada.JORNADA_COMPLETADA)
	esperando_tecla_fin_dia = false
	dia_pendiente_modal = 0
	_reiniciar_estado_brecha_70()
	if is_instance_valid(entrada_comando):
		entrada_comando.editable = false
	var pasos_cierre: Array[Dictionary] = [
		{"texto": "[color=#7da88d]>>> Consolidando registros del Día %d y cerrando canal...[/color]\n" % dia_completado, "retardo": 0.45, "audio": "tecleo"},
		{"texto": "[color=yellow]>>> Turno cerrado. Presiona cualquier tecla (o haz clic) para abrir el resumen de jornada...[/color]\n\n", "retardo": 0.50, "audio": "exito"}
	]
	if consola_animada != null:
		consola_animada.reproducir_secuencia(pasos_cierre, func() -> void:
			dia_pendiente_modal = dia_completado
			esperando_tecla_fin_dia = true
		)
	else:
		dia_pendiente_modal = dia_completado
		esperando_tecla_fin_dia = true


func _ocultar_menu_dia_completado() -> void:
	if is_instance_valid(panel_dia_completado):
		panel_dia_completado.visible = false


func _aplicar_carga_dia_campana(dia: int) -> void:
	vista_terminal.clear()
	_aplicar_test_dia(dia, "Iniciar Día %d" % dia)
	if dia == 1:
		vista_terminal.append_text("[color=#00ff99]--- ENTORNO DE CAPACITACIÓN :: DÍA 1 ---[/color]\n\n")
	elif dia == 2:
		vista_terminal.append_text("[color=#ffaa00]--- JORNADA ACTIVA :: DÍA 2 ---[/color]\n")
		if DatosEvidencia.ARCHIVOS.has("correo_rrhh"):
			vista_terminal.append_text("[color=cyan]--- correo_rrhh ---[/color]\n")
			vista_terminal.append_text(formatear_texto_con_colores(DatosEvidencia.ARCHIVOS["correo_rrhh"]) + "\n\n")
		vista_terminal.append_text("[color=yellow]>>> Escribe 'cerrar' o 'operar' para iniciar el turno activo, o abre 'correo_rrhh' / 'manual_comandos' en el panel lateral.[/color]\n\n")
	elif dia == 3:
		vista_terminal.append_text(DatosEvidencia.Dia3.obtener_encabezado_jornada_activa())
		if DatosEvidencia.ARCHIVOS.has("correo_rrhh"):
			vista_terminal.append_text("[color=cyan]--- correo_rrhh ---[/color]\n")
			vista_terminal.append_text(formatear_texto_con_colores(DatosEvidencia.ARCHIVOS["correo_rrhh"]) + "\n\n")
		vista_terminal.append_text("[color=yellow]>>> Escribe 'cerrar' o 'operar' para iniciar el turno activo (%.2fx), o abre 'correo_rrhh' / 'manual_comandos' en el panel lateral.[/color]\n\n" % multiplicador_extraccion)
	elif dia == 4:
		vista_terminal.append_text(DatosEvidencia.Dia4.obtener_encabezado_jornada_activa())
		if DatosEvidencia.ARCHIVOS.has("correo_rrhh"):
			vista_terminal.append_text("[color=cyan]--- correo_rrhh ---[/color]\n")
			vista_terminal.append_text(formatear_texto_con_colores(DatosEvidencia.ARCHIVOS["correo_rrhh"]) + "\n\n")
		vista_terminal.append_text("[color=yellow]>>> Escribe 'cerrar' o 'operar' para iniciar el turno final (%.2fx), o abre 'correo_rrhh' / 'manual_comandos' en el panel lateral.[/color]\n\n" % multiplicador_extraccion)
	else:
		vista_terminal.append_text("[color=#ffaa00]--- JORNADA ACTIVA :: DÍA %d ---[/color]\n" % dia)
		vista_terminal.append_text("[color=yellow]>>> Escribe 'ayuda' o revisa los archivos en el panel lateral.[/color]\n\n")
	if is_instance_valid(entrada_comando):
		entrada_comando.editable = true
		entrada_comando.grab_focus()


func _obtener_banner_transicion_dia(dia: int) -> Dictionary:
	if dia == 3:
		return {
			"pista": "[ SEÑAL INTERVENIDA :: PRESIONA CUALQUIER TECLA O HAZ CLIC PARA CONTINUAR ]",
			"color_pista": Color(1.0, 0.68, 0.32, 0.96),
			"texto": """\n\n\n[center][color=#ff6633]+====================================================+
|  [!] ELYSIUM // SEÑAL INTERFERIDA :: DÍA 3        |
|  TTY-0 OVERRIDE -> s7-node.internal COMPROMETIDO   |
+====================================================+[/color]

[color=#ffaa00]>>> [TELEMETRÍA S7-B]: Enlace interno desviado hacia pg-quimera:5432[/color]
[color=#ff7755]>>> [ESTADO DEL SERVIDOR]: Barrido lateral activo | Señuelos en perímetro[/color]
[color=purple][INTRUSO]: "Tu consola ya no arranca limpia, operador. Hoy juego dentro de tu propia red."[/color][/center]"""
		}
	if dia >= 4:
		return {
			"pista": "[ ROOT-OVERRIDE ACTIVO :: PRESIONA CUALQUIER TECLA O HAZ CLIC PARA CONTINUAR ]",
			"color_pista": Color(1.0, 0.22, 0.28, 0.98),
			"texto": """\n\n[center][color=#aa1133]▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓[/color]
[font_size=18][color=#ff2233]+====================================================+
|  [ROOT-OVERRIDE] DSI-OS-K-7.1 :: DÍA %d (CRÍTICO)   |
|  PERÍMETRO REBASADO // AUDITORÍA LOCAL ANULADA     |
+====================================================+[/color][/font_size]
[color=#aa1133]▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓[/color]

[color=#ff4444]>>> [ALERTA DE NÚCLEO]: Privilegios del servidor bajo disputa activa[/color]
[color=#ffaa00]>>> [SECTOR 7]: Contención automática deshabilitada por sesión remota[/color]
[color=purple][INTRUSO]: "Llegaste al último turno. Ya no puedes tapar lo que hay en el núcleo."[/color][/center]""" % dia
		}

	var color_marco: String = "#ffaa00" if dia >= 2 else "#00ff99"
	var subtitulo_dia: String = "Sincronizando credenciales de Sector 7..." if dia >= 2 else "Preparando entorno de capacitación..."
	var detalle_dia: String = "Cargando directiva de turno y registros iniciales..." if dia >= 2 else "Restaurando estación de prácticas..."
	return {
		"pista": "[ PRESIONA CUALQUIER TECLA O HAZ CLIC PARA CONTINUAR ]",
		"color_pista": Color(0.75, 0.95, 0.80, 0.95),
		"texto": """\n\n\n[center][color=%s]+----------------------------------------------+
|     ELYSIUM CORP :: CAMBIO DE JORNADA        |
|           INICIANDO TURNO :: DÍA %d           |
+----------------------------------------------+[/color]

[color=#00ff99]>>> %s[/color]
[color=#b8d8be]>>> %s[/color][/center]""" % [color_marco, dia, subtitulo_dia, detalle_dia]
	}


func _cargar_dia_campana(dia: int) -> void:
	if transicion_dia_en_curso:
		return
	transicion_dia_en_curso = true
	_cancelar_consola_animada()
	_ocultar_menu_dia_completado()
	if is_instance_valid(entrada_comando):
		entrada_comando.editable = false

	if is_instance_valid(%CapaTransicion):
		%CapaTransicion.visible = true
		%CapaTransicion.scale = Vector2.ONE
		var tween_out: Tween = create_tween()
		tween_out.tween_property(%CapaTransicion, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_SINE)
		await tween_out.finished

	if is_instance_valid(margen_principal):
		margen_principal.visible = false
	if is_instance_valid(prologo_overlay) and is_instance_valid(texto_prologo):
		prologo_overlay.visible = true
		texto_prologo.clear()
		texto_prologo.visible_characters = -1
		var banner_dia: Dictionary = _obtener_banner_transicion_dia(dia)
		if is_instance_valid(pista_prologo):
			pista_prologo.text = str(banner_dia.get("pista", "[ PRESIONA CUALQUIER TECLA O HAZ CLIC PARA CONTINUAR ]"))
			pista_prologo.modulate = banner_dia.get("color_pista", Color(0.75, 0.95, 0.80, 0.95))
		texto_prologo.append_text(str(banner_dia.get("texto", "")))

	if dia >= 3 and is_instance_valid(audio_error):
		audio_error.play()
	elif is_instance_valid(audio_exito):
		audio_exito.play()

	if is_instance_valid(%CapaTransicion):
		var tween_banner_in: Tween = create_tween()
		tween_banner_in.tween_property(%CapaTransicion, "modulate:a", 0.0, 0.25).set_trans(Tween.TRANS_SINE)
		await tween_banner_in.finished

	tecla_transicion_dia_pulsada = false
	esperando_tecla_transicion_dia = true
	while esperando_tecla_transicion_dia and not tecla_transicion_dia_pulsada and is_inside_tree():
		await get_tree().process_frame
	esperando_tecla_transicion_dia = false
	tecla_transicion_dia_pulsada = false
	if is_instance_valid(pista_prologo):
		pista_prologo.text = ""

	if is_instance_valid(%CapaTransicion):
		var tween_banner_out: Tween = create_tween()
		tween_banner_out.tween_property(%CapaTransicion, "modulate:a", 1.0, 0.20).set_trans(Tween.TRANS_SINE)
		await tween_banner_out.finished

	if is_instance_valid(texto_prologo):
		texto_prologo.clear()
	if is_instance_valid(prologo_overlay):
		prologo_overlay.visible = false
	if is_instance_valid(margen_principal):
		margen_principal.visible = true

	_aplicar_carga_dia_campana(dia)

	if (dia == 2 or dia == 3 or dia == 4) and is_instance_valid(audio_correo):
		audio_correo.play()

	if is_instance_valid(%CapaTransicion):
		var tween_in: Tween = create_tween()
		tween_in.tween_property(%CapaTransicion, "modulate:a", 0.0, 0.35).set_trans(Tween.TRANS_SINE)
	transicion_dia_en_curso = false


func _on_repetir_dia_pressed() -> void:
	var gestor_progreso: Node = _obtener_gestor_progreso()
	var dia_actual: int = int(gestor_progreso.get("dia_actual")) if gestor_progreso != null else 1
	_cargar_dia_campana(dia_actual)


func _on_guardar_salir_menu_pressed() -> void:
	_ocultar_menu_dia_completado()
	guardar_partida()
	var gestor_progreso: Node = _obtener_gestor_progreso()
	if gestor_progreso != null and gestor_progreso.has_method("guardar_progreso"):
		gestor_progreso.guardar_progreso()
	if is_inside_tree():
		get_tree().change_scene_to_file("res://scenes/menu_principal.tscn")


func _on_pasar_siguiente_dia_pressed() -> void:
	var gestor_progreso: Node = _obtener_gestor_progreso()
	var dia_actual: int = int(gestor_progreso.get("dia_actual")) if gestor_progreso != null else 1
	if dia_actual >= DIA_MAXIMO_IMPLEMENTADO:
		if is_instance_valid(boton_siguiente_dia):
			boton_siguiente_dia.disabled = true
			boton_siguiente_dia.text = "Día %d (En desarrollo)" % (dia_actual + 1)
		vista_terminal.append_text("[color=yellow]>>> [AVISO]: El Día %d aún no está implementado. Puedes repetir el Día %d o guardar y salir.[/color]\n\n" % [dia_actual + 1, dia_actual])
		return
	var nuevo_dia: int = dia_actual + 1
	if gestor_progreso != null:
		if gestor_progreso.has_method("establecer_dia"):
			gestor_progreso.establecer_dia(nuevo_dia)
		elif gestor_progreso.has_method("avanzar_dia"):
			gestor_progreso.avanzar_dia()
		if gestor_progreso.has_method("guardar_progreso"):
			gestor_progreso.guardar_progreso()
		nuevo_dia = int(gestor_progreso.get("dia_actual"))
	_cargar_dia_campana(nuevo_dia)


func _modificar_velocidad_extraccion(es_fallo: bool) -> void:
	if not juego_iniciado or juego_terminado or not _es_intrusion_campana_activa():
		return

	if not es_fallo and (_es_dia3_campana() or _es_dia4_campana()):
		vista_terminal.append_text("[color=green][DEFENSA] Contramedida aplicada; el flujo de extracción se mantiene en %.2fx.[/color]\n" % multiplicador_extraccion)
		return

	var anterior: float = multiplicador_extraccion
	if es_fallo:
		multiplicador_extraccion = clampf(multiplicador_extraccion + paso_fallo, velocidad_minima, velocidad_maxima)
	else:
		multiplicador_extraccion = clampf(multiplicador_extraccion - paso_acierto, velocidad_minima, velocidad_maxima)

	var gestor_progreso: Node = _obtener_gestor_progreso()
	if gestor_progreso != null:
		velocidad_extraccion = gestor_progreso.calcular_velocidad_intrusion(velocidad_base * multiplicador_extraccion, 0.0)
	else:
		velocidad_extraccion = velocidad_base * multiplicador_extraccion
	actualizar_etiqueta_estado()

	if es_fallo:
		if is_equal_approx(multiplicador_extraccion, velocidad_maxima):
			if is_equal_approx(anterior, velocidad_maxima):
				vista_terminal.append_text("[color=red][ALERTA] Flujo de extracción en límite máximo (%.2fx).[/color]\n" % multiplicador_extraccion)
			else:
				vista_terminal.append_text("[color=red][ALERTA] Flujo de extracción acelerado al límite máximo (%.2fx).[/color]\n" % multiplicador_extraccion)
		else:
			vista_terminal.append_text("[color=orange][ALERTA] Flujo de extracción acelerado (%.2fx).[/color]\n" % multiplicador_extraccion)
	else:
		if is_equal_approx(multiplicador_extraccion, velocidad_minima):
			if is_equal_approx(anterior, velocidad_minima):
				vista_terminal.append_text("[color=cyan][DEFENSA] Flujo de extracción en límite mínimo (%.2fx).[/color]\n" % multiplicador_extraccion)
			else:
				vista_terminal.append_text("[color=green][DEFENSA] Flujo de extracción ralentizado al límite mínimo (%.2fx).[/color]\n" % multiplicador_extraccion)
		else:
			vista_terminal.append_text("[color=green][DEFENSA] Flujo de extracción ralentizado (%.2fx).[/color]\n" % multiplicador_extraccion)

func ajustar_balance(_delta_amenaza: float, delta_integridad: float) -> void:
	if not juego_iniciado or juego_terminado: return

	# La barra de extracción avanza de forma continua en _process(); aquí solo se ajusta integridad.
	nivel_integridad = clamp(nivel_integridad + delta_integridad, 0.0, 100.0)

	barra_amenaza.value = nivel_amenaza
	barra_integridad.value = nivel_integridad
	actualizar_etiqueta_estado()

	if nivel_amenaza >= 100.0 or nivel_integridad <= 0.0:
		nivel_amenaza = 100.0
		nivel_integridad = 0.0
		barra_amenaza.value = 100.0
		barra_integridad.value = 0.0
		actualizar_etiqueta_estado()
		disparar_game_over("COLAPSO DEL SISTEMA: Parámetros críticos rebasados.")

func _inicializar_shell_linux() -> void:
	var home_init: String = "/home/soporte/practica_dia1" if _es_dia_capacitacion() else "/sector7"
	var host_init: String = "lab-soporte" if _es_dia_capacitacion() else "sector7"
	shell_linux = ShellLinuxScript.new("soporte", host_init, home_init)
	shell_linux.lista_archivos_externos = func() -> Array[String]:
		return archivos_visibles
	shell_linux.lector_archivo_externo = Callable(self, "_leer_archivo_para_shell")
	shell_linux.proveedor_nmap = func(objetivo: String, es_sudo: bool) -> String:
		var ctx: Dictionary = _construir_contexto_comandos(es_sudo)
		var res_n: Dictionary = ComandosAvanzadosScript.construir_secuencia_nmap(objetivo, ctx)
		var out: String = ""
		for p: Variant in res_n.get("pasos", []):
			if p is Dictionary:
				out += str((p as Dictionary).get("texto", ""))
		# Retirar etiquetas BBCode basicas para que | grep / > archivo guarden texto limpio.
		var re: RegEx = RegEx.new()
		re.compile("\\[/?(color|b|i|url)[^\\]]*\\]")
		return re.sub(out, "", true)


func _leer_archivo_para_shell(nombre_archivo: String) -> String:
	var clave: String = nombre_archivo.strip_edges().to_lower()
	if _es_dia_capacitacion() and DatosCapacitacionDia1Script.ARCHIVOS_PRACTICA.has(clave):
		return str(DatosCapacitacionDia1Script.ARCHIVOS_PRACTICA[clave]) + "\n"
	if Dia2DatosScript.tiene_archivo(clave):
		return Dia2DatosScript.obtener_contenido(clave, ip_real_actual, puerto_real_actual) + "\n"
	if DatosEvidencia.Dia3.tiene_archivo(clave):
		return DatosEvidencia.Dia3.obtener_contenido(clave, ip_real_actual, puerto_real_actual) + "\n"
	if DatosEvidencia.Dia4.tiene_archivo(clave):
		return DatosEvidencia.Dia4.obtener_contenido(clave, ip_real_actual, puerto_real_actual) + "\n"
	if DatosEvidencia.ARCHIVOS.has(clave):
		return str(DatosEvidencia.ARCHIVOS[clave]) + "\n"
	return ""


func _ejecutar_en_shell_linux(linea: String) -> void:
	var res: Dictionary = shell_linux.ejecutar_linea(linea)
	if bool(res.get("clear", false)):
		_cancelar_consola_animada()
		vista_terminal.clear()
		return
	vista_terminal.append_text("> " + linea + "\n")
	var out: String = str(res.get("stdout", ""))
	var err: String = str(res.get("stderr", ""))
	if not out.is_empty():
		vista_terminal.append_text(out + ("" if out.ends_with("\n") else "\n"))
	if not err.is_empty():
		audio_error.play()
		vista_terminal.append_text("[color=red]" + err + "[/color]")
	for ev: Dictionary in res.get("eventos", []):
		var tipo: String = str(ev.get("tipo", ""))
		match tipo:
			"archivo_escrito":
				vista_terminal.append_text("[color=#7da88d]>>> Guardado en %s (%s)[/color]\n" % [str(ev.get("ruta", "")), str(ev.get("modo", ">"))])
			"nmap":
				if _es_dia_capacitacion() and str(ev.get("objetivo", "")).to_lower() in ["192.168.10.55", "lab-soporte.local"]:
					if not dia1_pasos_previos.has("auditoria_puertos.ctf"):
						dia1_pasos_previos.append("auditoria_puertos.ctf")
						refrescar_lista_archivos()
						_actualizar_panel_objetivos_dia1()
			"grep", "grep_pipe":
				if _es_dia_capacitacion() and str(ev.get("patron", "")).to_lower().contains("warn"):
					if archivos_visibles.has("estado_impresoras.log") and not dia1_pasos_previos.has("estado_impresoras.log"):
						dia1_pasos_previos.append("estado_impresoras.log")
						_actualizar_panel_objetivos_dia1()
			"tr":
				if _es_dia_capacitacion() and str(ev.get("salida", "")).to_lower() == "puerto de impresora 631 verificado":
					if not dia1_pasos_previos.has("muestra_codificada.ctf"):
						dia1_pasos_previos.append("muestra_codificada.ctf")
						_actualizar_panel_objetivos_dia1()
			"cerrar_puerto":
				var puerto_ev: String = str(ev.get("puerto", ""))
				if _es_dia_capacitacion():
					if puerto_ev == "2323" and archivos_visibles.has("auditoria_puertos.ctf"):
						if not dia1_pasos_previos.has("auditoria_puertos.ctf"):
							audio_error.play()
							vista_terminal.append_text("[color=orange]>>> [PASO PREVIO REQUERIDO]: Escanea 192.168.10.55 con 'nmap 192.168.10.55' antes de cerrar 2323.[/color]\n")
						else:
							audio_exito.play()
							_resolver_objetivo_dia1("auditoria_puertos.ctf", "2323")
					elif puerto_ev == "23" and not dia1_resueltos.has("auditoria_puertos.ctf"):
						vista_terminal.append_text("[color=orange]>>> [PUERTO INCORRECTO]: El servicio expuesto está en el puerto [color=yellow]2323[/color] (192.168.10.55), no en 23.[/color]\n")
	vista_terminal.append_text("\n")
	vista_terminal.scroll_following = true
	if not (is_instance_valid(typewriter_tween) and typewriter_tween.is_running()):
		vista_terminal.call_deferred("scroll_to_line", max(0, vista_terminal.get_line_count() - 1))


func _on_entrada_comando_text_submitted(texto: String) -> void:
	if juego_terminado: return

	if is_instance_valid(typewriter_tween) and typewriter_tween.is_running():
		typewriter_tween.kill()
		vista_terminal.visible_characters = -1
	_cancelar_consola_animada()

	var entrada_limpia: String = texto.strip_edges()
	if entrada_limpia == "":
		if estado_jornada == EstadoJornada.SENALES_INTRUSION:
			if _es_dia4_campana():
				_iniciar_operacion_dia4_desde_senales()
			elif _es_dia3_campana():
				_iniciar_operacion_dia3_desde_senales()
			else:
				_iniciar_operacion_dia2_desde_senales()
		_enfocar_entrada_comando()
		return

	if _historial_comandos.is_empty() or _historial_comandos[_historial_comandos.size() - 1] != entrada_limpia:
		_historial_comandos.append(entrada_limpia)
		if _historial_comandos.size() > 200:
			_historial_comandos.pop_front()
	_indice_historial = -1
	_borrador_historial = ""
	if autocompletado_terminal != null:
		autocompletado_terminal.reiniciar_estado()

	var partes: PackedStringArray = entrada_limpia.split(" ", false)
	var comando_base: String = partes[0].to_lower()

	if shell_linux == null:
		_inicializar_shell_linux()
	shell_linux.establecer_contexto_directorio(
		"/home/soporte/practica_dia1" if _es_dia_capacitacion() else "/sector7",
		"lab-soporte" if _es_dia_capacitacion() else "sector7"
	)

	var tiene_pipe_o_redir: bool = ShellLinuxScript.tiene_operadores_shell(entrada_limpia)
	var solo_shell_linux: bool = comando_base in [
		"cd", "head", "tail", "find", "tree", "history", "echo", "touch", "mkdir", "rm", "cp", "mv",
		"wc", "sort", "uniq", "strings", "tr", "md5sum", "sha256sum", "cut", "stat", "date",
		"id", "hostname", "uname", "ps", "kill", "ip", "ifconfig", "netstat", "ss",
		"ufw", "iptables", "crontab", "env", "chmod", "chown", "traceroute"
	]
	var redir_vfs_flags: bool = false
	if comando_base == "ls" and partes.size() >= 2:
		var a1: String = partes[1]
		if (a1.begins_with("-") and (a1.contains("a") or a1.contains("h"))) or a1.begins_with("/") or a1.begins_with(".") or a1.begins_with("~") or shell_linux.cwd != shell_linux.home_dir:
			redir_vfs_flags = true
	elif comando_base == "cat" and partes.size() >= 2:
		var ac: String = partes[1]
		if ac == "-n" or ac.begins_with("/") or ac.begins_with("~") or (not _leer_archivo_para_shell(ac.get_file().to_lower()).length() > 0 and shell_linux._nodos.has(shell_linux.normalizar_ruta(ac))):
			redir_vfs_flags = true
	elif comando_base == "grep" and partes.size() >= 2:
		for ag: String in partes.slice(1):
			if (ag.begins_with("-") and (ag.contains("i") or ag.contains("r") or ag.contains("R"))) or ag.begins_with("/") or ag.begins_with("~"):
				redir_vfs_flags = true
				break
			if shell_linux._nodos.has(shell_linux.normalizar_ruta(ag)) and not archivos_visibles.has(ag.get_file()):
				redir_vfs_flags = true
				break
	elif comando_base == "pwd" and shell_linux.cwd != shell_linux.home_dir:
		redir_vfs_flags = true

	if tiene_pipe_o_redir or solo_shell_linux or redir_vfs_flags:
		tiempo_inactividad = 0.0
		audio_tecleo.play()
		_ejecutar_en_shell_linux(entrada_limpia)
		entrada_comando.clear()
		_enfocar_entrada_comando()
		return

	# Cualquier comando reconocido cuenta como actividad del operador
	if COMANDOS_VALIDOS.has(comando_base):
		tiempo_inactividad = 0.0
		audio_tecleo.play()
		if shell_linux != null:
			shell_linux.historial.append(entrada_limpia)
			if shell_linux.historial.size() > 200:
				shell_linux.historial.pop_front()

	match comando_base:
		"cerrar", "operar", "continuar":
			if estado_jornada == EstadoJornada.SENALES_INTRUSION:
				if _es_dia4_campana():
					_iniciar_operacion_dia4_desde_senales()
				elif _es_dia3_campana():
					_iniciar_operacion_dia3_desde_senales()
				else:
					_iniciar_operacion_dia2_desde_senales()
			elif estado_jornada == EstadoJornada.INICIO_LECTURA or not juego_iniciado:
				var gp_cerrar: Node = _obtener_gestor_progreso()
				var dia_cerrar: int = int(gp_cerrar.get("dia_actual")) if gp_cerrar != null else 1
				if dia_cerrar == 2 and not modo_incidente_activo:
					_mostrar_senales_previas_intrusion_dia2()
				elif dia_cerrar == 3 and not modo_incidente_activo:
					_mostrar_senales_previas_intrusion_dia3()
				elif dia_cerrar == 4 and not modo_incidente_activo:
					_mostrar_senales_previas_intrusion_dia4()
				else:
					_cambiar_estado_jornada(EstadoJornada.OPERACION_ACTIVA)
					vista_terminal.clear()
					vista_terminal.append_text("[color=green]>>> DIRECTIVA ACEPTADA. INICIANDO TURNO DE NOCHE...[/color]\n\n")
					vista_terminal.append_text("[color=yellow]>>> [BLOQUEO S7]: Canal comprometido detectado. Escribe [url=sellar][color=cyan]sellar[/color][/url] para inspeccionar el reto de autorización.[/color]\n\n")
					# El correo de RRHH ya fue leído en la pantalla de inicio: dispara el primer eslabón
					_procesar_disparador_lectura("correo_rrhh")
			else:
				vista_terminal.append_text("> " + texto + "\n")
				vista_terminal.append_text("El turno ya está en curso, operador.\n\n")

		"base64":
			vista_terminal.append_text("> " + texto + "\n")
			var indice_b64: int = 1
			if partes.size() >= 2 and (partes[1] == "-d" or partes[1] == "--decode"):
				indice_b64 = 2
			if partes.size() <= indice_b64:
				vista_terminal.append_text("[color=gray]Uso: base64 [-d] <cadena_codificada>[/color]\n\n")
			else:
				var entrada_b64: String = partes[indice_b64].strip_edges()
				var decodificado: String = DatosCapacitacionDia1Script.decodificar_base64(entrada_b64)
				if decodificado.is_empty():
					audio_error.play()
					vista_terminal.append_text("[color=red]base64: entrada inválida o secuencia UTF-8 no legible.[/color]\n\n")
				else:
					audio_exito.play()
					vista_terminal.append_text("[color=cyan][BASE64 DECODIFICADO]: %s[/color]\n" % decodificado)
					if _es_dia_capacitacion() and _es_autocompletado_activo():
						if decodificado == "Chregb qr vzcerfben 631 irevsvpnqb":
							vista_terminal.append_text("[color=#00ff99]>>> [INSTRUCTOR]: El texto sigue en ROT13. Aplica [url=rot13 %s][color=yellow]rot13 %s[/color][/url].[/color]\n" % [decodificado, decodificado])
						else:
							vista_terminal.append_text("[color=#00ff99]>>> [INSTRUCTOR]: Autocompleta con [url=extraer %s][color=yellow]extraer %s[/color][/url].[/color]\n" % [decodificado, decodificado])
					elif _es_dia2_campana() and decodificado == TOKEN_PUZZLE_CLAVE and not puzzle_sellar_resuelto:
						puzzle_sellar_activo = true
						refrescar_lista_archivos()
						vista_terminal.append_text("[color=yellow]>>> [CASCADA DÍA 2]: Clave obtenida. Sella el canal con [url=sellar %s][color=cyan]sellar %s[/color][/url].[/color]\n" % [TOKEN_PUZZLE_CLAVE, TOKEN_PUZZLE_CLAVE])
					elif _es_dia3_campana() and decodificado == DatosEvidencia.Dia3.TOKEN_ROT13 and not puzzle_sellar_resuelto:
						dia3_b64_resuelto = true
						refrescar_lista_archivos()
						var pista_rot_d3: String = "[url=rot13 %s][color=cyan]rot13 %s[/color][/url]" % [decodificado, decodificado] if _es_autocompletado_activo() else "rot13 %s" % decodificado
						vista_terminal.append_text("[color=yellow]>>> [CASCADA DÍA 3]: Primera capa abierta; el texto sigue en ROT13. Aplica %s.[/color]\n" % pista_rot_d3)
						_emitir_reaccion_intruso_dia2("base64", entrada_b64, true)
					elif _es_dia4_campana() and decodificado == DatosEvidencia.Dia4.TOKEN_ROT13 and not puzzle_sellar_resuelto:
						if dia4_etapa < 16:
							vista_terminal.append_text("[color=orange]>>> [ORDEN EN CASCADA]: Abre primero la sesión SSH en 's7-node.internal' antes de decodificar esta capa.[/color]\n")
						else:
							_avanzar_etapa_dia4(16, "base64", entrada_b64)
					vista_terminal.append_text("\n")

		"rot13":
			vista_terminal.append_text("> " + texto + "\n")
			if partes.size() < 2:
				vista_terminal.append_text("[color=gray]Uso: rot13 <texto_codificado>[/color]\n\n")
			else:
				var entrada_rot: String = entrada_limpia.substr(partes[0].length()).strip_edges()
				var salida_rot: String = DatosCapacitacionDia1Script.aplicar_rot13(entrada_rot)
				audio_exito.play()
				vista_terminal.append_text("[color=cyan][ROT13 DECODIFICADO]: %s[/color]\n" % salida_rot)
				if _es_dia_capacitacion() and salida_rot.to_lower() == "puerto de impresora 631 verificado":
					if not dia1_pasos_previos.has("muestra_codificada.ctf"):
						dia1_pasos_previos.append("muestra_codificada.ctf")
						_actualizar_panel_objetivos_dia1()
				if _es_dia_capacitacion() and _es_autocompletado_activo():
					vista_terminal.append_text("[color=#00ff99]>>> [INSTRUCTOR]: Envía el resultado con [url=extraer %s][color=yellow]extraer %s[/color][/url] o [url=capturar %s][color=yellow]capturar %s[/color][/url].[/color]\n" % [salida_rot, salida_rot, salida_rot, salida_rot])
				elif _es_dia3_campana() and salida_rot.to_upper() == DatosEvidencia.Dia3.TOKEN_CLAVE and not puzzle_sellar_resuelto:
					dia3_rot13_resuelto = true
					puzzle_sellar_activo = true
					refrescar_lista_archivos()
					if dia3_ssh_verificado:
						var cmd_sellar_d3: String = "[url=sellar %s][color=cyan]sellar %s[/color][/url]" % [DatosEvidencia.Dia3.TOKEN_CLAVE, DatosEvidencia.Dia3.TOKEN_CLAVE] if _es_autocompletado_activo() else "sellar %s" % DatosEvidencia.Dia3.TOKEN_CLAVE
						vista_terminal.append_text("[color=yellow]>>> [CASCADA DÍA 3]: Clave final obtenida. Sella el nodo con %s.[/color]\n" % cmd_sellar_d3)
					else:
						vista_terminal.append_text("[color=yellow]>>> [CASCADA DÍA 3]: Clave obtenida. Conéctate por SSH a 's7-node.internal' antes de ejecutar 'sellar %s'.[/color]\n" % DatosEvidencia.Dia3.TOKEN_CLAVE)
					_emitir_reaccion_intruso_dia2("rot13", salida_rot, true)
				elif _es_dia4_campana() and salida_rot.to_upper() == DatosEvidencia.Dia4.TOKEN_CLAVE and not puzzle_sellar_resuelto:
					if dia4_etapa < 17:
						vista_terminal.append_text("[color=orange]>>> [ORDEN EN CASCADA]: Decodifica primero la capa Base64 con 'base64 -d %s'.[/color]\n" % DatosEvidencia.Dia4.TOKEN_BASE64)
					else:
						puzzle_sellar_activo = true
						_avanzar_etapa_dia4(17, "rot13", salida_rot)
				vista_terminal.append_text("\n")

		"grep":
			vista_terminal.append_text("> " + texto + "\n")
			var mostrar_num_grep: bool = false
			var contar_grep: bool = false
			var invertir_grep: bool = false
			var args_grep: Array[String] = []
			for i_g: int in range(1, partes.size()):
				var tok: String = partes[i_g].strip_edges()
				if tok.begins_with("-") and tok.length() > 1:
					if tok.contains("n"):
						mostrar_num_grep = true
					if tok.contains("c"):
						contar_grep = true
					if tok.contains("v"):
						invertir_grep = true
				else:
					args_grep.append(tok)

			if args_grep.is_empty():
				vista_terminal.append_text("[color=gray]Uso: grep [-n|-c|-v|-i] <patron> [archivo][/color]\n\n")
			else:
				var patron_grep: String = args_grep[0].trim_prefix("\"").trim_suffix("\"").trim_prefix("'").trim_suffix("'")
				var archivo_grep: String = args_grep[1].get_file().to_lower() if args_grep.size() >= 2 else ""
				var existe_archivo_g: bool = true
				if not archivo_grep.is_empty():
					if _es_dia_capacitacion():
						existe_archivo_g = DatosCapacitacionDia1Script.ARCHIVOS_PRACTICA.has(archivo_grep)
					elif _es_dia2_campana():
						existe_archivo_g = Dia2DatosScript.tiene_archivo(archivo_grep) or DatosEvidencia.ARCHIVOS.has(archivo_grep)
					elif _es_dia3_campana():
						existe_archivo_g = DatosEvidencia.Dia3.tiene_archivo(archivo_grep) or DatosEvidencia.ARCHIVOS.has(archivo_grep)
					elif _es_dia4_campana():
						existe_archivo_g = DatosEvidencia.Dia4.tiene_archivo(archivo_grep) or DatosEvidencia.ARCHIVOS.has(archivo_grep)
					else:
						existe_archivo_g = DatosEvidencia.ARCHIVOS.has(archivo_grep)
				if not existe_archivo_g:
					audio_error.play()
					vista_terminal.append_text("[color=red]grep: %s: No existe el archivo o el directorio[/color]\n\n" % args_grep[1])
				else:
					var resultados_grep: Array[String] = []
					if _es_dia_capacitacion():
						resultados_grep = DatosCapacitacionDia1Script.filtrar_lineas_grep(patron_grep, archivo_grep, archivos_visibles, mostrar_num_grep, invertir_grep)
					else:
						var archivos_buscar: Array[String] = []
						if not archivo_grep.is_empty():
							archivos_buscar.append(archivo_grep)
						else:
							archivos_buscar.assign(archivos_visibles)
						for arch_g: String in archivos_buscar:
							var contenido_g: String = ""
							if _es_dia2_campana() and Dia2DatosScript.tiene_archivo(arch_g):
								contenido_g = Dia2DatosScript.obtener_contenido(arch_g, ip_real_actual, puerto_real_actual)
							elif _es_dia3_campana() and DatosEvidencia.Dia3.tiene_archivo(arch_g):
								contenido_g = DatosEvidencia.Dia3.obtener_contenido(arch_g, ip_real_actual, puerto_real_actual)
							elif _es_dia4_campana() and DatosEvidencia.Dia4.tiene_archivo(arch_g):
								contenido_g = DatosEvidencia.Dia4.obtener_contenido(arch_g, ip_real_actual, puerto_real_actual)
							elif DatosEvidencia.ARCHIVOS.has(arch_g):
								contenido_g = DatosEvidencia.ARCHIVOS[arch_g]
							if not contenido_g.is_empty():
								var lineas_ev: PackedStringArray = contenido_g.split("\n")
								for idx_ev: int in range(lineas_ev.size()):
									var linea_g: String = lineas_ev[idx_ev]
									var coincide_ev: bool = linea_g.to_lower().contains(patron_grep.to_lower())
									if coincide_ev != invertir_grep:
										if mostrar_num_grep:
											resultados_grep.append("%s:%d: %s" % [arch_g, idx_ev + 1, linea_g])
										else:
											resultados_grep.append("%s: %s" % [arch_g, linea_g])

					if contar_grep:
						audio_exito.play()
						vista_terminal.append_text("[color=cyan]%d[/color]\n\n" % resultados_grep.size())
					elif resultados_grep.is_empty():
						vista_terminal.append_text("[color=gray]Sin coincidencias para '%s'.[/color]\n\n" % patron_grep)
					else:
						audio_exito.play()
						vista_terminal.append_text("[color=cyan]--- GREP (%d coincidencias) ---[/color]\n" % resultados_grep.size())
						for linea_res: String in resultados_grep:
							vista_terminal.append_text("[color=#b8d8be]%s[/color]\n" % linea_res)
						if not _es_dia_capacitacion():
							if _es_dia4_campana() and dia4_etapa == 20:
								var patron_l_d4: String = patron_grep.to_lower()
								var es_filtro_d4: bool = patron_l_d4 in ["op_00", "id_op_00", "03:19", "poda_memoria", "poda_memoria.sh", "quimera"]
								var toco_purga_d4: bool = archivo_grep in ["", "d4_purga_memoria.log"]
								if es_filtro_d4 and toco_purga_d4:
									puzzle_logs_activo = true
									_avanzar_etapa_dia4(20, "grep", patron_grep)
								else:
									_emitir_reaccion_intruso_dia4("grep", patron_grep, true)
									vista_terminal.append_text("[color=gray]>>> [FILTRO DÍA 4]: Filtra por 'OP_00' sobre 'd4_purga_memoria.log'.[/color]\n")
							else:
								_emitir_reaccion_intruso_dia2("grep", patron_grep, true)
							if _es_dia2_campana() and dia2_paso_desbloqueado == 3 and not puzzle_logs_resuelto:
								if not puzzle_logs_activo:
									puzzle_logs_activo = true
									refrescar_lista_archivos()
								vista_terminal.append_text("[color=yellow]>>> [CASCADA DÍA 2]: Anomalía filtrada. Ahora enlaza ambos registros con [url=correlacionar d2_respaldo_red.log d2_cron_s7.log][color=cyan]correlacionar d2_respaldo_red.log d2_cron_s7.log[/color][/url] (o 'verificar 03:11').[/color]\n")
							elif _es_dia3_campana() and dia3_paso_desbloqueado == 3 and not puzzle_logs_resuelto:
								var patron_lower_d3: String = patron_grep.to_lower()
								var es_filtro_s7b: bool = patron_lower_d3 in ["03:17", "protocolo_retencion", "protocolo_retencion.sh", "svc_quimera", "9c41a8e07f12b305", "anomalo", "anómalo", "purga", "calibracion_sensorial", "linea_base_cognitiva"]
								var toco_auditoria_d3: bool = archivo_grep in ["", "d3_auditoria_turnos.log", "d3_telemetria_s7b.log"]
								if es_filtro_s7b and toco_auditoria_d3:
									var era_nuevo_grep: bool = not dia3_grep_resuelto
									dia3_grep_resuelto = true
									puzzle_logs_activo = true
									var desbloqueo_tel: bool = _desbloquear_archivo("d3_telemetria_s7b.log", "[color=yellow]>>> [TELEMETRÍA S7-B CAPTURADA]: El filtro aisló la firma 9c41a8e07f12b305 y destapó [url=leer d3_telemetria_s7b.log][color=cyan]d3_telemetria_s7b.log[/color][/url].[/color]\n")
									if era_nuevo_grep or desbloqueo_tel:
										refrescar_lista_archivos()
									if not dia3_sudo_auditado:
										var cmd_sudo_d3: String = "[url=sudo logs][color=cyan]sudo logs[/color][/url]" if _es_autocompletado_activo() else "'sudo logs'"
										vista_terminal.append_text("[color=yellow]>>> [CASCADA DÍA 3]: Anomalía de las 03:17 aislada. Valida la firma del kernel con %s para autorizar la correlación.[/color]\n" % cmd_sudo_d3)
									else:
										var cmd_corr_d3: String = "[url=correlacionar d3_telemetria_s7b.log d3_auditoria_turnos.log][color=cyan]correlacionar d3_telemetria_s7b.log d3_auditoria_turnos.log[/color][/url]" if _es_autocompletado_activo() else "'correlacionar d3_telemetria_s7b.log d3_auditoria_turnos.log'"
										vista_terminal.append_text("[color=yellow]>>> [CASCADA DÍA 3]: Filtro y firma de kernel listos. Enlaza ambos registros con %s (o 'verificar 03:17').[/color]\n" % cmd_corr_d3)
								else:
									vista_terminal.append_text("[color=gray]>>> [CONSEJO S7-B]: Filtra por la marca anómala '03:17' o '9c41a8e07f12b305' sobre 'd3_auditoria_turnos.log'.[/color]\n")
						if _es_dia_capacitacion():
							var archivos_filtrados_dia1: Array[String] = []
							for linea_g_dia1: String in resultados_grep:
								var arch_g_d1: String = linea_g_dia1.split(":")[0]
								if DatosCapacitacionDia1Script.ORDEN_ARCHIVOS_DIA1.has(arch_g_d1) and not archivos_filtrados_dia1.has(arch_g_d1):
									archivos_filtrados_dia1.append(arch_g_d1)
									if not dia1_pasos_previos.has(arch_g_d1):
										dia1_pasos_previos.append(arch_g_d1)
										_actualizar_panel_objetivos_dia1()
							if _es_autocompletado_activo() and not archivos_filtrados_dia1.is_empty():
								var primero_g: String = archivos_filtrados_dia1[0]
								var cmd_sig: String = DatosCapacitacionDia1Script.obtener_comando_reto(primero_g)
								if not cmd_sig.is_empty():
									var cmd_cap: String = "capturar " + cmd_sig.trim_prefix("extraer ")
									vista_terminal.append_text("[color=#00ff99]>>> [INSTRUCTOR]: Filtrado completado. Ejecuta [url=%s][color=yellow]%s[/color][/url] o [url=%s][color=yellow]%s[/color][/url] para extraer el dato.[/color]\n" % [cmd_sig, cmd_sig, cmd_cap, cmd_cap])
						vista_terminal.append_text("\n")

		"sellar", "desbloquear":
			vista_terminal.append_text("> " + texto + "\n")
			if not juego_iniciado:
				vista_terminal.append_text("[color=gray]El canal aún no está bajo protocolo de turno activo. Escribe 'cerrar' primero.[/color]\n\n")
			elif _es_dia4_campana() and decisiones_disponibles:
				disparar_final_corporativo()
			elif puzzle_sellar_resuelto:
				vista_terminal.append_text("[color=green]>>> [BLOQUEO S7]: El canal comprometido ya fue sellado.[/color]\n\n")
			elif partes.size() < 2:
				_activar_puzzle_sellar(true)
			else:
				_resolver_puzzle_sellar(partes[1].strip_edges())

		"extraer", "capturar", "resolver":
			vista_terminal.append_text("> " + texto + "\n")
			if not _es_dia_capacitacion():
				vista_terminal.append_text("[color=gray]Comando exclusivo de los retos de capacitación del Día 1.[/color]\n\n")
			elif partes.size() < 2:
				vista_terminal.append_text("[color=gray]Uso: extraer <dato_encontrado> | capturar <dato_encontrado>[/color]\n\n")
			else:
				var dato_ext: String = entrada_limpia.substr(partes[0].length()).strip_edges()
				_procesar_extraccion_dia1(dato_ext)

		"verificar", "marcar":
			vista_terminal.append_text("> " + texto + "\n")
			if _es_dia_capacitacion():
				if partes.size() < 2:
					vista_terminal.append_text("[color=gray]Uso: verificar <dato_encontrado> (o extraer <dato>)[/color]\n\n")
				else:
					var dato_verif: String = entrada_limpia.substr(partes[0].length()).strip_edges()
					_procesar_extraccion_dia1(dato_verif)
			elif not juego_iniciado:
				vista_terminal.append_text("[color=gray]El registro de auditoría está en reposo.[/color]\n\n")
			elif puzzle_logs_resuelto:
				vista_terminal.append_text("[color=green]>>> [AUDITORÍA S7]: La anomalía horaria del respaldo ya fue marcada.[/color]\n\n")
			elif partes.size() < 2:
				var ej_verif: String = "verificar 03:11"
				if _es_dia3_campana():
					ej_verif = "verificar 03:17"
				elif _es_dia4_campana():
					ej_verif = "verificar 03:19"
				vista_terminal.append_text("[color=yellow]Uso: verificar <hora_o_proceso> (ej. %s).[/color]\n\n" % ej_verif)
			else:
				_resolver_puzzle_logs(partes[1].strip_edges())

		"correlacionar", "cruzar":
			vista_terminal.append_text("> " + texto + "\n")
			if not juego_iniciado:
				vista_terminal.append_text("[color=gray]El módulo de correlación está en reposo.[/color]\n\n")
			elif partes.size() < 3:
				var ej_cruce: String = "correlacionar log_respaldo_9999 log_cron_respaldo"
				if _es_dia2_campana():
					ej_cruce = "correlacionar d2_respaldo_red.log d2_cron_s7.log"
				elif _es_dia3_campana():
					ej_cruce = "correlacionar d3_telemetria_s7b.log d3_auditoria_turnos.log"
				elif _es_dia4_campana():
					ej_cruce = "correlacionar d4_purga_memoria.log d4_registro_sujetos.log"
				vista_terminal.append_text("[color=yellow]Uso: correlacionar <archivo_a> <archivo_b> (ej. %s).[/color]\n\n" % ej_cruce)
			elif _es_dia3_campana() and dia3_paso_desbloqueado < 3:
				audio_error.play()
				vista_terminal.append_text("[color=orange]>>> [FASE PREVIA REQUERIDA]: Sella primero el acceso interno antes de correlacionar registros de S7-B.[/color]\n\n")
			elif _es_dia3_campana() and not dia3_grep_resuelto:
				audio_error.play()
				vista_terminal.append_text("[color=orange]>>> [FILTRO REQUERIDO]: Aísla primero la marca '03:17' en 'd3_auditoria_turnos.log' con 'grep -n 03:17 d3_auditoria_turnos.log'.[/color]\n\n")
			elif _es_dia3_campana() and not dia3_sudo_auditado:
				audio_error.play()
				vista_terminal.append_text("[color=orange]>>> [AUDITORÍA REQUERIDA]: Eleva el diagnóstico del kernel con 'sudo logs' (o 'sudo estado') antes de confirmar el cruce S7-B.[/color]\n\n")
			elif _es_dia4_campana() and dia4_etapa < 21:
				audio_error.play()
				vista_terminal.append_text("[color=orange]>>> [ORDEN EN CASCADA]: Filtra primero 'OP_00' en 'd4_purga_memoria.log' con grep antes de correlacionar expedientes.[/color]\n\n")
			else:
				var arch_a: String = partes[1].strip_edges().get_file().to_lower()
				var arch_b: String = partes[2].strip_edges().get_file().to_lower()
				var tabla_meta: Dictionary = Dia2DatosScript.METADATOS_DIA2
				if _es_dia3_campana():
					tabla_meta = DatosEvidencia.Dia3.METADATOS_DIA3
				elif _es_dia4_campana():
					tabla_meta = DatosEvidencia.Dia4.METADATOS_DIA4
				var cruce: Dictionary = DatosEvidencia.validar_cruce(arch_a, arch_b, tabla_meta)
				if bool(cruce.get("valido", false)):
					audio_exito.play()
					vista_terminal.append_text("[color=green]>>> [CRUCE CONFIRMADO]: %s[/color]\n" % str(cruce.get("resumen", "")))
					var par_dia2_ok: bool = (arch_a == "d2_respaldo_red.log" and arch_b == "d2_cron_s7.log") or (arch_a == "d2_cron_s7.log" and arch_b == "d2_respaldo_red.log")
					var par_dia3_ok: bool = _es_dia3_campana() and ((arch_a == "d3_telemetria_s7b.log" and arch_b == "d3_auditoria_turnos.log") or (arch_a == "d3_auditoria_turnos.log" and arch_b == "d3_telemetria_s7b.log"))
					var par_dia4_ok: bool = _es_dia4_campana() and ((arch_a == "d4_purga_memoria.log" and arch_b == "d4_registro_sujetos.log") or (arch_a == "d4_registro_sujetos.log" and arch_b == "d4_purga_memoria.log"))
					var par_legacy_ok: bool = (arch_a == "log_respaldo_9999" and arch_b == "log_cron_respaldo") or (arch_a == "log_cron_respaldo" and arch_b == "log_respaldo_9999")
					if not puzzle_logs_resuelto and (par_dia2_ok or par_dia3_ok or par_dia4_ok or par_legacy_ok):
						puzzle_logs_resuelto = true
						puzzle_logs_activo = false
						ajustar_balance(0.0, +5.0)
						_modificar_velocidad_extraccion(false)
						refrescar_lista_archivos()
					vista_terminal.append_text("\n")
					if _es_dia4_campana():
						if not _avanzar_etapa_dia4(21, "correlacionar", arch_a):
							_emitir_reaccion_intruso_dia4("correlacionar", arch_a, true)
					else:
						_emitir_reaccion_intruso_dia2("correlacionar", arch_a, true)
						_avanzar_progresion_dia2()
						_verificar_fin_dia2()
						_avanzar_progresion_dia3()
						_verificar_fin_dia3()
				else:
					audio_error.play()
					vista_terminal.append_text("[color=orange]>>> [SIN CORRELACIÓN]: %s[/color]\n\n" % str(cruce.get("resumen", "")))

		"help", "man":
			usos_ayuda += 1
			vista_terminal.visible_characters = -1
			var texto_ayuda: String = "> " + texto + "\n"
			if _es_dia_capacitacion():
				texto_ayuda += formatear_texto_con_colores("""--- MANUAL LINUX (DÍA 1) ---
- [color=#00ff00]pwd[/color] / [color=#00ff00]cd <ruta>[/color] / [color=#00ff00]ls [-l|-a|-la|-lh][/color] / [color=#00ff00]tree[/color]: Navegación del sistema de archivos.
- [color=#00ff00]cat <archivo>[/color] / [color=#00ff00]head[/color] / [color=#00ff00]tail[/color] / [color=#00ff00]find[/color]: Inspección y búsqueda de archivos.
- [color=#00ff00]echo[/color] / [color=#00ff00]touch[/color] / [color=#00ff00]mkdir[/color] / [color=#00ff00]cp[/color] / [color=#00ff00]mv[/color] / [color=#00ff00]rm[/color]: Gestión de archivos en el VFS.
- [color=#00ff00]grep [-i|-r|-n|-v|-c] <patron> [archivo][/color] / [color=#00ff00]wc[/color] / [color=#00ff00]sort[/color] / [color=#00ff00]uniq[/color] / [color=#00ff00]strings[/color]: Análisis de texto.
- [color=#00ff00]base64 [-d][/color] / [color=#00ff00]tr[/color] / [color=#00ff00]md5sum[/color] / [color=#00ff00]sha256sum[/color] / [color=#00ff00]exiftool[/color] / [color=#00ff00]file[/color]: Forense y criptografía.
- [color=#00ff00]ping[/color] / [color=#00ff00]traceroute[/color] / [color=#00ff00]nmap[/color] / [color=#00ff00]netstat[/color] / [color=#00ff00]ss[/color] / [color=#00ff00]ip[/color] / [color=#00ff00]ifconfig[/color]: Red y puertos.
- [color=#00ff00]ufw deny <puerto>[/color] / [color=#00ff00]iptables[/color] / [color=#00ff00]ps[/color] / [color=#00ff00]kill[/color] / [color=#00ff00]chmod[/color] / [color=#00ff00]chown[/color] / [color=#00ff00]sudo[/color]: Seguridad y sistema.
- [color=#00ff00]whoami[/color] / [color=#00ff00]id[/color] / [color=#00ff00]hostname[/color] / [color=#00ff00]uname[/color] / [color=#00ff00]env[/color] / [color=#00ff00]crontab -l[/color] / [color=#00ff00]history[/color] / [color=#00ff00]clear[/color].
- Tuberías y redirecciones: [color=yellow]cmd1 | cmd2[/color], [color=yellow]cmd > archivo[/color], [color=yellow]cmd >> archivo[/color].
- Validación de reto Día 1: [color=#00ff00]extraer <dato>[/color].""") + "\n\n"
			elif DatosEvidencia.ARCHIVOS.has("manual_comandos"):
				texto_ayuda += formatear_texto_con_colores(DatosEvidencia.ARCHIVOS["manual_comandos"]) + "\n\n"
			vista_terminal.append_text(texto_ayuda)
			if _es_dia4_campana() and juego_iniciado:
				if not _avanzar_etapa_dia4(1, "ayuda"):
					_emitir_reaccion_intruso_dia4("ayuda", "", true)

		"ping":
			vista_terminal.append_text("> " + texto + "\n")
			_ejecutar_comando_red_animado("ping", _extraer_args(partes, 1), false)

		"nmap":
			vista_terminal.append_text("> " + texto + "\n")
			_ejecutar_comando_red_animado("nmap", _extraer_args(partes, 1), false)

		"enum4linux":
			vista_terminal.append_text("> " + texto + "\n")
			if _es_dia_capacitacion() and Dia1DatosScript.es_comando_reservado_dia2(comando_base):
				vista_terminal.append_text(Dia1DatosScript.obtener_aviso_comando_reservado(comando_base))
			else:
				_ejecutar_comando_red_animado("enum4linux", _extraer_args(partes, 1), false)

		"ssh":
			vista_terminal.append_text("> " + texto + "\n")
			if _es_dia_capacitacion() and Dia1DatosScript.es_comando_reservado_dia2(comando_base):
				vista_terminal.append_text(Dia1DatosScript.obtener_aviso_comando_reservado(comando_base))
			else:
				var arg_ssh: String = partes[1].strip_edges() if partes.size() >= 2 else ""
				if arg_ssh.to_lower() in ["salir", "cerrar", "exit"]:
					if sesion_ssh_activa:
						var host_previo: String = sesion_ssh_host
						_cerrar_sesion_ssh_silenciosa()
						if is_instance_valid(audio_exito):
							audio_exito.play()
						vista_terminal.append_text("[color=cyan]Conexión con %s cerrada. Sesión local restaurada.[/color]\n\n" % host_previo)
						if _es_dia4_campana():
							if not _avanzar_etapa_dia4(18, "exit", host_previo):
								_emitir_reaccion_intruso_dia4("exit", host_previo, true)
					else:
						vista_terminal.append_text("[color=gray]No hay ninguna sesión SSH remota activa.[/color]\n\n")
				elif _es_dia4_campana() and not arg_ssh.is_empty() and dia4_etapa < 15:
					if is_instance_valid(audio_error):
						audio_error.play()
					vista_terminal.append_text("[color=orange]>>> [ORDEN EN CASCADA]: Completa la enumeración SMB y la elevación 'sudo logs' antes de abrir SSH en 's7-node.internal'.[/color]\n\n")
				else:
					var res_ssh: Dictionary = ComandosAvanzadosScript.construir_secuencia_ssh(arg_ssh, _construir_contexto_comandos())
					var pasos_ssh: Array[Dictionary] = res_ssh.get("pasos", [])
					var conectar_ssh: bool = bool(res_ssh.get("conectar", false))
					var u_ssh: String = str(res_ssh.get("usuario", ""))
					var h_ssh: String = str(res_ssh.get("host", ""))
					var ok_ssh: bool = bool(res_ssh.get("ok", false))
					consola_animada.reproducir_secuencia(pasos_ssh, func() -> void:
						if conectar_ssh:
							sesion_ssh_activa = true
							sesion_ssh_usuario = u_ssh
							sesion_ssh_host = h_ssh
							_actualizar_prompt_terminal()
						if _es_dia4_campana():
							if conectar_ssh and h_ssh in ["s7-node", "s7-node.internal"]:
								if not _avanzar_etapa_dia4(15, "ssh", h_ssh):
									_emitir_reaccion_intruso_dia4("ssh", h_ssh, true)
							else:
								_emitir_reaccion_intruso_dia4("ssh", h_ssh if conectar_ssh else arg_ssh, ok_ssh)
						else:
							_emitir_reaccion_intruso_dia2("ssh", h_ssh if conectar_ssh else arg_ssh, ok_ssh)
							if conectar_ssh and _es_dia2_campana() and dia2_paso_desbloqueado == 2 and not puzzle_sellar_resuelto:
								vista_terminal.append_text("[color=yellow]>>> [CASCADA DÍA 2]: Sello cifrado detectado en el nodo ([b]%s[/b]). Decodifícalo con [url=base64 -d %s][color=cyan]base64 -d %s[/color][/url].[/color]\n\n" % [TOKEN_PUZZLE_BASE64, TOKEN_PUZZLE_BASE64, TOKEN_PUZZLE_BASE64])
							elif conectar_ssh and _es_dia3_campana() and h_ssh in ["s7-node", "s7-node.internal"]:
								dia3_ssh_verificado = true
								refrescar_lista_archivos()
								if dia3_paso_desbloqueado == 2 and not puzzle_sellar_resuelto:
									var cmd_b64_d3: String = "[url=base64 -d %s][color=cyan]base64 -d %s[/color][/url]" % [DatosEvidencia.Dia3.TOKEN_BASE64, DatosEvidencia.Dia3.TOKEN_BASE64] if _es_autocompletado_activo() else "base64 -d %s" % DatosEvidencia.Dia3.TOKEN_BASE64
									vista_terminal.append_text("[color=yellow]>>> [CASCADA DÍA 3]: Sesión SSH auditada en %s. Decodifica con %s -> 'rot13' y sella el nodo.[/color]\n\n" % [h_ssh, cmd_b64_d3])
					)

		"exit", "logout":
			vista_terminal.append_text("> " + texto + "\n")
			if sesion_ssh_activa:
				var host_saliente: String = sesion_ssh_host
				_cerrar_sesion_ssh_silenciosa()
				if is_instance_valid(audio_exito):
					audio_exito.play()
				vista_terminal.append_text("[color=cyan]Conexión con %s cerrada. Sesión local restaurada.[/color]\n\n" % host_saliente)
				if _es_dia4_campana():
					if not _avanzar_etapa_dia4(18, "exit", host_saliente):
						_emitir_reaccion_intruso_dia4("exit", host_saliente, true)
			else:
				vista_terminal.append_text("[color=gray]No hay sesión SSH activa (usa el menú de pausa o Esc para salir del turno).[/color]\n\n")

		"sudo":
			vista_terminal.append_text("> " + texto + "\n")
			if _es_dia_capacitacion() and Dia1DatosScript.es_comando_reservado_dia2(comando_base):
				vista_terminal.append_text(Dia1DatosScript.obtener_aviso_comando_reservado(comando_base))
			else:
				var sub_args: Array[String] = _extraer_args(partes, 1)
				var res_sudo: Dictionary = ComandosAvanzadosScript.construir_secuencia_sudo(sub_args, _construir_contexto_comandos())
				var pasos_sudo: Array[Dictionary] = res_sudo.get("pasos", [])
				var cmd_delegado: String = str(res_sudo.get("delegar", ""))
				var args_delegado_raw: Variant = res_sudo.get("delegar_args", [])
				var args_delegado: Array[String] = []
				if args_delegado_raw is Array:
					for item_arg: Variant in args_delegado_raw:
						args_delegado.append(str(item_arg))
				var ok_sudo: bool = bool(res_sudo.get("ok", false))
				var subcmd_sudo: String = sub_args[0] if not sub_args.is_empty() else ""
				consola_animada.reproducir_secuencia(pasos_sudo, func() -> void:
					if not cmd_delegado.is_empty():
						_ejecutar_comando_red_animado(cmd_delegado, args_delegado, true)
					elif _es_dia4_campana():
						if ok_sudo and subcmd_sudo in ["logs", "estado", "status", "dmesg"]:
							if dia4_etapa < 14:
								vista_terminal.append_text("[color=orange]>>> [ORDEN EN CASCADA]: Ejecuta primero 'enum4linux s7-node.internal' antes de auditar el kernel.[/color]\n\n")
							elif not _avanzar_etapa_dia4(14, "sudo", subcmd_sudo):
								_emitir_reaccion_intruso_dia4("sudo", subcmd_sudo, true)
						else:
							_emitir_reaccion_intruso_dia4("sudo", subcmd_sudo, ok_sudo)
					else:
						_emitir_reaccion_intruso_dia2("sudo", subcmd_sudo, ok_sudo)
						if ok_sudo and _es_dia3_campana() and subcmd_sudo in ["logs", "estado", "status", "dmesg"]:
							dia3_sudo_auditado = true
							if dia3_paso_desbloqueado == 3 and not puzzle_logs_resuelto:
								var desbloqueo_sudo: bool = _desbloquear_archivo("d3_telemetria_s7b.log", "[color=yellow]>>> [AUDITORÍA DÍA 3]: Firma de kernel validada. Telemetría vinculada capturada ([url=leer d3_telemetria_s7b.log][color=cyan]d3_telemetria_s7b.log[/color][/url]).[/color]\n")
								if dia3_grep_resuelto:
									var cmd_corr_sudo: String = "[url=correlacionar d3_telemetria_s7b.log d3_auditoria_turnos.log][color=cyan]correlacionar d3_telemetria_s7b.log d3_auditoria_turnos.log[/color][/url]" if _es_autocompletado_activo() else "'correlacionar d3_telemetria_s7b.log d3_auditoria_turnos.log'"
									vista_terminal.append_text("[color=yellow]>>> [CASCADA DÍA 3]: Todo listo para enlazar ambos registros con %s (o 'verificar 03:17').[/color]\n\n" % cmd_corr_sudo)
								elif not desbloqueo_sudo:
									vista_terminal.append_text("[color=yellow]>>> [AUDITORÍA DÍA 3]: Firma de kernel validada. Filtra '03:17' en d3_auditoria_turnos.log con 'grep -n 03:17 d3_auditoria_turnos.log'.[/color]\n\n")
								else:
									vista_terminal.append_text("[color=yellow]>>> [AUDITORÍA DÍA 3]: Filtra ahora la marca anómala con [url=grep -n 03:17 d3_auditoria_turnos.log][color=cyan]grep -n 03:17 d3_auditoria_turnos.log[/color][/url].[/color]\n\n")
							refrescar_lista_archivos()
				)

		"aislar":
			vista_terminal.append_text("> " + texto + "\n")
			if not juego_iniciado:
				vista_terminal.append_text("[color=gray]No hay anomalías activas para aislar.[/color]\n\n")
			elif cooldown_aislar > 0.0 and not (_es_dia4_campana() and dia4_etapa == 12):
				vista_terminal.append_text("[color=red]FIREWALL EN ENFRIAMIENTO. Espera unos segundos.[/color]\n\n")
			else:
				cooldown_aislar = 5.0
				ajustar_balance(0.0, +5.0)
				vista_terminal.append_text("[color=green]>>> NODO AISLADO: Perímetro reforzado (+5% integridad).[/color]\n")
				_modificar_velocidad_extraccion(false)
				if _es_dia4_campana():
					if not _avanzar_etapa_dia4(12, "aislar"):
						_emitir_reaccion_intruso_dia4("aislar", "", true)
				elif _es_dia2_campana() or _es_dia3_campana():
					_emitir_reaccion_intruso_dia2("aislar", "", true)
				else:
					vista_terminal.append_text(BURLAS_HACKER_DEFENSA.pick_random())

		"bloquear":
			vista_terminal.append_text("> " + texto + "\n")
			if _es_dia_capacitacion():
				if partes.size() < 2:
					vista_terminal.append_text("[color=gray]Uso: cortar <puerto> | bloquear <puerto>[/color]\n\n")
				else:
					var obj_d1: String = partes[1].strip_edges().to_lower()
					if obj_d1 == "2323" and archivos_visibles.has("auditoria_puertos.ctf"):
						if not dia1_pasos_previos.has("auditoria_puertos.ctf"):
							audio_error.play()
							vista_terminal.append_text("[color=orange]>>> [PASO PREVIO REQUERIDO]: Primero escanea 192.168.10.55 con 'nmap 192.168.10.55' para identificar el puerto expuesto.[/color]\n\n")
						else:
							audio_exito.play()
							_resolver_objetivo_dia1("auditoria_puertos.ctf", obj_d1)
					elif obj_d1 == "23" and not dia1_resueltos.has("auditoria_puertos.ctf"):
						audio_error.play()
						vista_terminal.append_text("[color=orange]>>> [PUERTO INCORRECTO]: El servicio telnet expuesto en este laboratorio NO está en el puerto 23, sino en el [color=yellow]2323[/color] (host 192.168.10.55). Ejecuta 'nmap 192.168.10.55' y luego 'cortar 2323' (o 'bloquear 2323').[/color]\n\n")
					elif obj_d1 == "2323" and dia1_resueltos.has("auditoria_puertos.ctf"):
						var sig_ya: Dictionary = _obtener_siguiente_pendiente_dia1()
						if sig_ya.is_empty():
							vista_terminal.append_text("[color=#00ff99]>>> El puerto 2323/tcp ya está cerrado y todos los objetivos del Día 1 están completados (5/5).[/color]\n\n")
						else:
							vista_terminal.append_text("[color=cyan]>>> El puerto 2323/tcp ya está cerrado. Progreso Día 1: %d/5. Siguiente objetivo: %s ('%s').[/color]\n\n" % [dia1_resueltos.size(), str(sig_ya["titulo"]), str(sig_ya["pista"])])
					else:
						vista_terminal.append_text("[color=gray]El objetivo '%s' no presenta exposición no autorizada en el entorno de práctica.[/color]\n\n" % obj_d1)
			elif not juego_iniciado:
				vista_terminal.append_text("[color=gray]No hay intrusiones activas para repeler.[/color]\n\n")
			elif partes.size() < 2:
				vista_terminal.append_text("[color=red]Error: Especifica la IP o el puerto a bloquear. Ej: bloquear " + ip_real_actual + " o cortar " + puerto_real_actual + "[/color]\n\n")
			else:
				var objetivo: String = partes[1].strip_edges().to_lower()
				var es_ip: bool = objetivo.contains(".") or (comando_base == "bloquear" and not objetivo.is_valid_int())

				# 1. Verificación estricta Anti-Spam antes del cooldown
				if es_ip and ips_bloqueadas.has(objetivo):
					audio_error.play()
					ajustar_balance(0.0, -2.0)
					vista_terminal.append_text("[color=red]El cortafuegos ya bloqueó esta IP. No puedes volver a aplicarla (-2% integridad).[/color]\n")
					_modificar_velocidad_extraccion(true)
					vista_terminal.append_text("\n")
				elif not es_ip and puertos_cerrados.has(objetivo):
					audio_error.play()
					ajustar_balance(0.0, -2.0)
					vista_terminal.append_text("[color=red]El cortafuegos ya bloqueó este puerto. No puedes volver a aplicarlo (-2% integridad).[/color]\n")
					_modificar_velocidad_extraccion(true)
					vista_terminal.append_text("\n")
				elif cooldown_bloqueo > 0.0:
					vista_terminal.append_text("[color=red]FIREWALL EN ENFRIAMIENTO. Espera unos segundos.[/color]\n\n")
				elif es_ip:
					if objetivo == ip_real_actual:
						if _es_dia4_campana() and dia4_etapa < 10:
							audio_error.play()
							vista_terminal.append_text("[color=orange]>>> [ORDEN EN CASCADA]: Completa primero el diagnóstico ping -> traza -> nmap sobre '%s' antes de bloquearla.[/color]\n\n" % objetivo)
						else:
							ips_bloqueadas.append(objetivo)
							cooldown_bloqueo = 8.0
							audio_exito.play()
							ajustar_balance(0.0, +5.0)
							vista_terminal.append_text("[color=green]>>> CONTRAMEDIDA CRÍTICA: Intrusión contenida (+5% integridad).[/color]\n")
							_modificar_velocidad_extraccion(false)
							if _es_dia4_campana():
								if not _avanzar_etapa_dia4(10, "bloquear", objetivo):
									_emitir_reaccion_intruso_dia4("bloquear", objetivo, true)
							elif _es_dia2_campana() or _es_dia3_campana():
								_emitir_reaccion_intruso_dia2("bloquear", objetivo, true)
							else:
								vista_terminal.append_text(BURLAS_HACKER_DEFENSA.pick_random())
							_avanzar_progresion_dia2()
							_verificar_fin_dia2()
							_registrar_bifurcacion_red_dia3("ip")
							_avanzar_progresion_dia3()
							_verificar_fin_dia3()
					else:
						ips_bloqueadas.append(objetivo)
						cooldown_bloqueo = 8.0
						audio_error.play()
						ajustar_balance(0.0, -PENALIZACION_INTEGRIDAD)
						vista_terminal.append_text("[color=red]>>> IP SEÑUELO: Esa dirección era un espejismo del intruso (-5% integridad).[/color]\n")
						_modificar_velocidad_extraccion(true)
						if _es_dia2_campana() or _es_dia3_campana() or _es_dia4_campana():
							_emitir_reaccion_intruso_dia2("bloquear", objetivo, false)
						else:
							vista_terminal.append_text(BURLAS_HACKER_DEFENSA.pick_random())
				else:
					if objetivo == puerto_real_actual:
						if _es_dia4_campana() and dia4_etapa < 11:
							audio_error.play()
							vista_terminal.append_text("[color=orange]>>> [ORDEN EN CASCADA]: Bloquea primero la IP hostil externa antes de cortar el puerto %s.[/color]\n\n" % objetivo)
						else:
							puertos_cerrados.append(objetivo)
							cooldown_bloqueo = 8.0
							audio_exito.play()
							ajustar_balance(0.0, +5.0)
							vista_terminal.append_text("[color=green]>>> PUERTO BLOQUEADO: Conexión terminada (+5% integridad).[/color]\n")
							_modificar_velocidad_extraccion(false)
							if _es_dia4_campana():
								if not _avanzar_etapa_dia4(11, "cortar", objetivo):
									_emitir_reaccion_intruso_dia4("cortar", objetivo, true)
							elif _es_dia2_campana() or _es_dia3_campana():
								_emitir_reaccion_intruso_dia2("cortar", objetivo, true)
							else:
								vista_terminal.append_text(BURLAS_HACKER_DEFENSA.pick_random())
							_avanzar_progresion_dia2()
							_verificar_fin_dia2()
							_registrar_bifurcacion_red_dia3("puerto")
							_avanzar_progresion_dia3()
							_verificar_fin_dia3()
					else:
						puertos_cerrados.append(objetivo)
						cooldown_bloqueo = 8.0
						audio_error.play()
						ajustar_balance(0.0, -PENALIZACION_INTEGRIDAD)
						vista_terminal.append_text("[color=red]>>> PUERTO SEÑUELO: Ese puerto era una trampa vacía (-5% integridad).[/color]\n")
						_modificar_velocidad_extraccion(true)
						if _es_dia2_campana() or _es_dia3_campana() or _es_dia4_campana():
							_emitir_reaccion_intruso_dia2("cortar", objetivo, false)
						else:
							vista_terminal.append_text(BURLAS_HACKER_DEFENSA.pick_random())

		"descifrar", "parchear":
			vista_terminal.append_text("> " + texto + "\n")
			if not juego_iniciado:
				vista_terminal.append_text("[color=gray]Protocolos de cifrado en reposo.[/color]\n\n")
			elif partes.size() < 2:
				audio_error.play()
				vista_terminal.append_text("[color=red]Error: Especifica la clave o token. Ej: descifrar admin123[/color]\n")
				ajustar_balance(0.0, -PENALIZACION_INTEGRIDAD)
				_modificar_velocidad_extraccion(true)
				vista_terminal.append_text("\n")
			else:
				var clave: String = partes[1].strip_edges().to_lower()
				if _es_dia4_campana():
					if clave == DatosEvidencia.Dia4.TOKEN_VALIDACION:
						vista_terminal.append_text("[color=yellow]>>> AVISO: Este valor es un token de validación directa. Escribe 'validar <token>' manualmente en consola.[/color]\n\n")
					elif dia4_etapa < 24:
						audio_error.play()
						vista_terminal.append_text("[color=orange]>>> [ORDEN EN CASCADA]: Extrae primero los metadatos EXIF de 'd4_evidencia_s7.jpg' antes de aplicar la clave.[/color]\n\n")
					elif clave == DatosEvidencia.Dia4.CLAVE_DESCIFRADO.to_lower():
						var clave_d4_mark: String = "d4:" + clave
						if claves_usadas.has(clave_d4_mark) or dia4_etapa > 24:
							vista_terminal.append_text("[color=yellow]>>> [NÚCLEO S7]: Esta clave de descifrado ya fue aplicada.[/color]\n\n")
						else:
							claves_usadas.append(clave_d4_mark)
							audio_exito.play()
							ajustar_balance(0.0, +10.0)
							vista_terminal.append_text("[color=cyan]>>> PARCHE DE NÚCLEO APLICADO: Contenedor descifrado (+10% integridad).[/color]\n\n")
							_modificar_velocidad_extraccion(false)
							_avanzar_etapa_dia4(24, "descifrar", clave)
					else:
						audio_error.play()
						vista_terminal.append_text("[color=red]>>> CLAVE INCORRECTA: Alarma perimetral disparada (-5% integridad).[/color]\n")
						ajustar_balance(0.0, -PENALIZACION_INTEGRIDAD)
						_modificar_velocidad_extraccion(true)
						vista_terminal.append_text("\n")
						_emitir_reaccion_intruso_dia4("descifrar", clave, false)
				elif clave == "elysium":
					vista_terminal.append_text("[color=yellow]>>> AVISO: 'elysium' es un token de validación directa. Usa 'validar elysium'.[/color]\n\n")
				elif clave in ["quimera", "admin123", "root", "admin", "admin_root"]:
					if claves_usadas.has(clave):
						vista_terminal.append_text("[color=red]Este parche de seguridad ya fue aplicado anteriormente.[/color]\n\n")
					else:
						claves_usadas.append(clave)
						audio_exito.play()
						ajustar_balance(0.0, +10.0)
						vista_terminal.append_text("[color=cyan]>>> PARCHE DE SEGURIDAD APLICADO: Sector asegurado (+10% integridad).[/color]\n")
						_modificar_velocidad_extraccion(false)
						vista_terminal.append_text("\n")
						if clave == "root":
							if is_instance_valid(typewriter_tween) and typewriter_tween.is_running():
								typewriter_tween.kill()
							vista_terminal.visible_characters = -1
							_eliminar_archivo_lista("log_corrupto_02")
							_desbloquear_archivo("chat_interceptado", "[color=yellow]>>> CANAL P2P DESCIFRADO: 'chat_interceptado' disponible en directorio.[/color]\n\n")
						elif clave == "admin123":
							vista_terminal.append_text("[color=yellow]>>> ALERTA DE SISTEMA: Acceso raíz detectado. Se requiere token de emergencia para ver el Archivo Maestro. Usa 'validar <token>'.[/color]\n\n")
				else:
					audio_error.play()
					vista_terminal.append_text("[color=red]>>> CLAVE INCORRECTA: Alarma perimetral disparada (-5% integridad).[/color]\n")
					ajustar_balance(0.0, -PENALIZACION_INTEGRIDAD)
					_modificar_velocidad_extraccion(true)
					vista_terminal.append_text("\n")

		"validar":
			vista_terminal.append_text("> " + texto + "\n")
			if not juego_iniciado:
				vista_terminal.append_text("[color=gray]Sistema en reposo. Token no requerido.[/color]\n\n")
			elif cooldown_token > 0.0:
				vista_terminal.append_text("[color=red]TOKEN EN ENFRIAMIENTO. Espera unos segundos.[/color]\n\n")
			elif _es_dia4_campana():
				if dia4_etapa < 25:
					audio_error.play()
					vista_terminal.append_text("[color=orange]>>> [ORDEN EN CASCADA]: Descifra primero el contenedor con 'descifrar admin123' antes de validar el token.[/color]\n\n")
				elif archivos_visibles.has("d4_quimera_maestro.log") or dia4_etapa > 25:
					vista_terminal.append_text("[color=yellow]>>> PROTOCOLO YA CONCEDIDO: El archivo 'd4_quimera_maestro.log' ya se encuentra disponible.[/color]\n\n")
				elif partes.size() < 2:
					audio_error.play()
					vista_terminal.append_text("[color=yellow]Uso manual: validar <token>[/color]\n\n")
				elif partes[1].strip_edges().to_lower() != DatosEvidencia.Dia4.TOKEN_VALIDACION:
					var intento_token: String = partes[1].strip_edges().to_lower()
					dia4_fallos_token += 1
					audio_error.play()
					vista_terminal.append_text("[color=red]Error: Token inválido ('%s'). Ingresa manualmente el token corporativo.[/color]\n\n" % intento_token)
					_emitir_reaccion_intruso_dia4("validar", intento_token, false)
					if dia4_fallos_token == DatosEvidencia.Dia4.MAX_FALLOS_TOKEN_PISTA or (dia4_fallos_token > DatosEvidencia.Dia4.MAX_FALLOS_TOKEN_PISTA and not dia4_pista_token_mostrada):
						dia4_pista_token_mostrada = true
						vista_terminal.append_text(DatosEvidencia.Dia4.obtener_pista_token_correo(false))
				else:
					cooldown_token = 10.0
					audio_exito.play()
					ajustar_balance(0.0, 5.0)
					_modificar_velocidad_extraccion(false)
					vista_terminal.append_text("[color=green]>>> AUTENTICACIÓN DIRECTIVA ACEPTADA: Acceso concedido a 'd4_quimera_maestro.log'.[/color]\n\n")
					_avanzar_etapa_dia4(25, "validar", "elysium")
			elif partes.size() < 2 or partes[1].strip_edges().to_lower() != "elysium":
				audio_error.play()
				vista_terminal.append_text("[color=red]Error: Token inválido o no especificado.[/color]\n\n")
			elif archivos_visibles.has("quimera_maestro"):
				vista_terminal.append_text("[color=yellow]>>> PROTOCOLO YA CONCEDIDO: El archivo 'quimera_maestro' ya se encuentra en el directorio.[/color]\n\n")
			else:
				cooldown_token = 10.0
				audio_exito.play()
				ajustar_balance(0.0, 5.0)
				_agregar_archivo_lista("quimera_maestro")
				_eliminar_archivo_lista("log_acceso_01")
				_eliminar_archivo_lista("correo_cientifico_1")
				vista_terminal.append_text("[color=green]>>> AUTENTICACIÓN DIRECTIVA ACEPTADA: Acceso al archivo 'quimera_maestro' concedido en el directorio.[/color]\n\n")

		"blindar":
			vista_terminal.append_text("> " + texto + "\n")
			if not juego_iniciado:
				vista_terminal.append_text("[color=gray]El sistema no está bajo amenaza activa.[/color]\n\n")
			elif not decisiones_disponibles:
				vista_terminal.append_text("[color=red]ACCESO DENEGADO: El protocolo de sellado requiere descubrir los registros clasificados del núcleo.[/color]\n\n")
			else:
				disparar_final_corporativo()

		"liberar":
			vista_terminal.append_text("> " + texto + "\n")
			if not juego_iniciado:
				vista_terminal.append_text("[color=gray]No hay tráfico de enlace establecido para transmitir.[/color]\n\n")
			elif not decisiones_disponibles:
				vista_terminal.append_text("[color=red]CANAL BLOQUEADO: No puedes transmitir datos sin haber descubierto el archivo maestro de Quimera.[/color]\n\n")
			else:
				disparar_final_hacker()

		"clear":
			_cancelar_consola_animada()
			vista_terminal.clear()
			if _es_dia4_campana() and juego_iniciado:
				if not _avanzar_etapa_dia4(2, "limpiar"):
					_emitir_reaccion_intruso_dia4("limpiar", "", true)
					if dia4_etapa > 2 and dia4_etapa <= 27:
						vista_terminal.append_text(DatosEvidencia.Dia4.obtener_directiva_etapa(dia4_etapa, ip_real_actual, puerto_real_actual, _es_autocompletado_activo()))

		"pwd":
			vista_terminal.append_text("> " + texto + "\n")
			vista_terminal.append_text(("/home/soporte/practica_dia1\n\n" if _es_dia_capacitacion() else "/sector7\n\n"))
			if _es_dia4_campana() and juego_iniciado:
				if not _avanzar_etapa_dia4(3, "pwd"):
					_emitir_reaccion_intruso_dia4("pwd", "", true)

		"whoami":
			vista_terminal.append_text("> " + texto + "\n")
			vista_terminal.append_text(ComandosAvanzadosScript.construir_salida_whoami(_construir_contexto_comandos()))
			if _es_dia4_campana() and juego_iniciado:
				if not _avanzar_etapa_dia4(4, "whoami"):
					_emitir_reaccion_intruso_dia4("whoami", "", true)
			else:
				_emitir_reaccion_intruso_dia2("whoami", "", true)

		"file":
			vista_terminal.append_text("> " + texto + "\n")
			if not juego_iniciado:
				vista_terminal.append_text("[color=gray]Analizador de archivos en reposo.[/color]\n\n")
			elif partes.size() < 2:
				vista_terminal.append_text("[color=yellow]No hay metadatos ocultos en este archivo.[/color]\n\n")
			else:
				var objetivo_archivo: String = partes[1].strip_edges().to_lower()
				if objetivo_archivo.is_valid_int():
					var pos: int = objetivo_archivo.to_int() - 1
					if pos >= 0 and pos < archivos_visibles.size():
						objetivo_archivo = archivos_visibles[pos]
				if objetivo_archivo == "foto_servidor.jpg":
					if is_instance_valid(audio_exito):
						audio_exito.play()
					_desbloquear_archivo("metadatos_foto", "")
					vista_terminal.append_text("[color=green][SISTEMA] Metadatos extraídos con éxito.[/color]\n\n")
					mostrar_contenido_archivo("metadatos_foto")
					var gestor_logros: Node = get_node_or_null("/root/GestorLogros")
					if gestor_logros != null:
						gestor_logros.desbloquear_logro("forense")
				elif objetivo_archivo == "d4_evidencia_s7.jpg":
					if _es_dia4_campana() and dia4_etapa < 22:
						audio_error.play()
						vista_terminal.append_text("[color=orange]>>> [ORDEN EN CASCADA]: Correlaciona primero los registros S7-B antes de analizar la evidencia visual.[/color]\n\n")
					else:
						if is_instance_valid(audio_exito):
							audio_exito.play()
						vista_terminal.append_text("[color=green]=== ANÁLISIS BINARIO :: d4_evidencia_s7.jpg ===[/color]\n")
						vista_terminal.append_text("[color=#b8d8be]Tipo detectado: JPEG/EXIF con bloque auxiliar cifrado de núcleo S7-B (App1/UserComment).[/color]\n\n")
						if _es_dia4_campana():
							if not _avanzar_etapa_dia4(22, "analizar", objetivo_archivo):
								_emitir_reaccion_intruso_dia4("analizar", objetivo_archivo, true)
				else:
					vista_terminal.append_text("[color=yellow]No hay metadatos ocultos en este archivo.[/color]\n\n")

		"exiftool":
			vista_terminal.append_text("> " + texto + "\n")
			if not juego_iniciado:
				vista_terminal.append_text("[color=gray]Extractor EXIF en reposo.[/color]\n\n")
			elif partes.size() < 2:
				vista_terminal.append_text("[color=yellow]Uso: exiftool <archivo> o metadatos <archivo>[/color]\n\n")
			else:
				var objetivo_exif: String = partes[1].strip_edges().to_lower()
				if objetivo_exif.is_valid_int():
					var pos_exif: int = objetivo_exif.to_int() - 1
					if pos_exif >= 0 and pos_exif < archivos_visibles.size():
						objetivo_exif = archivos_visibles[pos_exif]
				_mostrar_exif_imagen(objetivo_exif)

		"ls":
			vista_terminal.append_text("> " + texto + "\n")
			var formato_largo: bool = partes.size() >= 2 and (partes[1].contains("l"))
			if _es_dia_capacitacion():
				vista_terminal.append_text("[color=yellow]/home/soporte/practica_dia1:[/color]\n")
			else:
				vista_terminal.append_text("[color=yellow]ARCHIVOS DEL SERVIDOR:[/color]\n")
			var num: int = 1
			for archivo in archivos_visibles:
				if formato_largo:
					vista_terminal.append_text("-rw-r--r-- 1 soporte soporte  [%d] %s\n" % [num, archivo])
				else:
					vista_terminal.append_text("  [%d] %s\n" % [num, archivo])
				num += 1
			vista_terminal.append_text("\n")
			if _es_dia4_campana() and juego_iniciado:
				if not _avanzar_etapa_dia4(5, "ls"):
					_emitir_reaccion_intruso_dia4("ls", "", true)

		"cat":
			if partes.size() < 2:
				audio_error.play()
				vista_terminal.append_text("> " + texto + "\n")
				vista_terminal.append_text("[color=red]cat: falta un operando de archivo. Uso: cat <archivo>[/color]\n\n")
				if juego_iniciado and not _es_dia_capacitacion():
					vista_terminal.append_text("[color=orange][DESESTABILIZACIÓN] Parámetro vacío (-5% integridad).[/color]\n")
					ajustar_balance(0.0, -PENALIZACION_INTEGRIDAD)
					_modificar_velocidad_extraccion(true)
					vista_terminal.append_text("\n")
			else:
				var argumento_crudo: String = partes[1].strip_edges()
				var argumento: String = argumento_crudo.get_file().to_lower()
				var archivo_objetivo: String = ""

				if argumento.is_valid_int():
					var posicion: int = argumento.to_int() - 1
					if posicion >= 0 and posicion < archivos_visibles.size():
						archivo_objetivo = archivos_visibles[posicion]
				else:
					# 1. Búsqueda exacta en archivos_visibles
					for arch in archivos_visibles:
						if arch.to_lower() == argumento:
							archivo_objetivo = arch
							break

					# 2. Búsqueda por prefijo / coincidencia parcial en archivos_visibles
					if archivo_objetivo == "":
						for arch in archivos_visibles:
							if arch.to_lower().begins_with(argumento) or arch.to_lower().contains(argumento):
								archivo_objetivo = arch
								break

					# 3. Búsqueda exacta en Dia2Datos, Dia3, Dia4, DatosCapacitacionDia1 o DatosEvidencia.ARCHIVOS
					if archivo_objetivo == "" and _es_dia2_campana() and Dia2DatosScript.tiene_archivo(argumento):
						archivo_objetivo = argumento
					elif archivo_objetivo == "" and _es_dia3_campana() and DatosEvidencia.Dia3.tiene_archivo(argumento):
						archivo_objetivo = argumento
					elif archivo_objetivo == "" and _es_dia4_campana() and DatosEvidencia.Dia4.tiene_archivo(argumento):
						archivo_objetivo = argumento
					elif archivo_objetivo == "" and DatosCapacitacionDia1Script.ARCHIVOS_PRACTICA.has(argumento):
						archivo_objetivo = argumento
					elif archivo_objetivo == "" and DatosEvidencia.ARCHIVOS.has(argumento):
						archivo_objetivo = argumento

					# 4. Búsqueda por prefijo / parcial en Dia2Datos, Dia3, Dia4 o DatosEvidencia.ARCHIVOS
					if archivo_objetivo == "" and _es_dia2_campana():
						for clave_d2: Variant in Dia2DatosScript.ARCHIVOS_DIA2.keys():
							var c_d2: String = str(clave_d2)
							if c_d2.to_lower().begins_with(argumento) or c_d2.to_lower().contains(argumento):
								archivo_objetivo = c_d2
								break
					if archivo_objetivo == "" and _es_dia3_campana():
						for clave_d3: Variant in DatosEvidencia.Dia3.ARCHIVOS_DIA3.keys():
							var c_d3: String = str(clave_d3)
							if c_d3.to_lower().begins_with(argumento) or c_d3.to_lower().contains(argumento):
								archivo_objetivo = c_d3
								break
					if archivo_objetivo == "" and _es_dia4_campana():
						for clave_d4: Variant in DatosEvidencia.Dia4.ARCHIVOS_DIA4.keys():
							var c_d4: String = str(clave_d4)
							if c_d4.to_lower().begins_with(argumento) or c_d4.to_lower().contains(argumento):
								archivo_objetivo = c_d4
								break
					if archivo_objetivo == "":
						for clave in DatosEvidencia.ARCHIVOS.keys():
							if clave.to_lower().begins_with(argumento) or clave.to_lower().contains(argumento):
								archivo_objetivo = clave
								break

				if archivo_objetivo != "":
					if archivo_objetivo == "quimera_maestro" and not archivos_visibles.has("quimera_maestro"):
						vista_terminal.append_text("> " + texto + "\n")
						vista_terminal.append_text("[color=red]ACCESO DENEGADO: El archivo 'quimera_maestro' requiere autorización de emergencia (validar <token>).[/color]\n\n")
					elif _es_dia4_campana() and DatosEvidencia.Dia4.tiene_archivo(archivo_objetivo) and not archivos_visibles.has(archivo_objetivo) and not archivos_descubiertos.has(archivo_objetivo):
						vista_terminal.append_text("> " + texto + "\n")
						if archivo_objetivo == "d4_quimera_maestro.log":
							vista_terminal.append_text("[color=red]ACCESO DENEGADO: El archivo 'd4_quimera_maestro.log' requiere validar el token de emergencia (validar <token>).[/color]\n\n")
						else:
							vista_terminal.append_text("[color=orange]>>> [ORDEN EN CASCADA]: Completa primero la etapa anterior para desbloquear '%s'.[/color]\n\n" % archivo_objetivo)
					else:
						vista_terminal.append_text("\n\n")
						vista_terminal.append_text("> " + texto + "\n")
						mostrar_contenido_archivo(archivo_objetivo)
				else:
					audio_error.play()
					vista_terminal.append_text("> " + texto + "\n")
					if argumento.is_valid_int():
						vista_terminal.append_text("[color=red]cat: índice fuera de rango.[/color]\n\n")
					else:
						vista_terminal.append_text("[color=red]cat: %s: No existe el archivo o el directorio[/color]\n\n" % argumento_crudo)
					if juego_iniciado and not _es_dia_capacitacion():
						ajustar_balance(0.0, -PENALIZACION_INTEGRIDAD)
						_modificar_velocidad_extraccion(true)
						vista_terminal.append_text("\n")

		"test_maestro":
			if modo_debug:
				_cambiar_estado_jornada(EstadoJornada.OPERACION_ACTIVA)
				_agregar_archivo_lista("quimera_maestro")
				vista_terminal.append_text("> " + texto + "\n")
				vista_terminal.append_text("[color=yellow]>>> MODO DEBUG: Archivo maestro desbloqueado para pruebas de final.[/color]\n\n")
			else:
				_reportar_comando_no_reconocido(texto, comando_base)

		"test_dia", "test_dia1", "test_dia2", "test_dia3", "test_dia4":
			if modo_debug:
				var dia_objetivo: int = 0
				if comando_base == "test_dia1":
					dia_objetivo = 1
				elif comando_base == "test_dia2":
					dia_objetivo = 2
				elif comando_base == "test_dia3":
					dia_objetivo = 3
				elif comando_base == "test_dia4":
					dia_objetivo = 4
				elif partes.size() >= 2 and partes[1].strip_edges().is_valid_int():
					dia_objetivo = int(partes[1].strip_edges())

				if dia_objetivo >= 1 and dia_objetivo <= DIA_MAXIMO_IMPLEMENTADO:
					_aplicar_test_dia(dia_objetivo, texto)
				elif dia_objetivo > DIA_MAXIMO_IMPLEMENTADO:
					vista_terminal.append_text("> " + texto + "\n")
					vista_terminal.append_text("[color=yellow]>>> MODO PRUEBA: El Día %d aún no está implementado (disponibles: 1, 2, 3 y 4).[/color]\n\n" % dia_objetivo)
				else:
					vista_terminal.append_text("> " + texto + "\n")
					vista_terminal.append_text("[color=yellow]>>> MODO DEBUG: Uso 'test_dia <1|2|3|4>' o 'test_dia1', 'test_dia2', 'test_dia3', 'test_dia4'.[/color]\n\n")
			else:
				_reportar_comando_no_reconocido(texto, comando_base)

		"test_fin_dia", "test_menu_dia":
			if modo_debug:
				var gestor_progreso_fin: Node = _obtener_gestor_progreso()
				var dia_menu: int = int(gestor_progreso_fin.get("dia_actual")) if gestor_progreso_fin != null else 1
				if partes.size() >= 2:
					var arg_dia: String = partes[1].strip_edges()
					if arg_dia.is_valid_int() and int(arg_dia) >= 1 and int(arg_dia) <= DIA_MAXIMO_IMPLEMENTADO:
						dia_menu = int(arg_dia)
						if gestor_progreso_fin != null and gestor_progreso_fin.has_method("establecer_dia"):
							gestor_progreso_fin.establecer_dia(dia_menu)
					elif arg_dia.is_valid_int() and int(arg_dia) > DIA_MAXIMO_IMPLEMENTADO:
						vista_terminal.append_text("> " + texto + "\n")
						vista_terminal.append_text("[color=yellow]>>> MODO PRUEBA: El Día %d aún no está implementado (disponibles: 1, 2, 3 y 4).[/color]\n\n" % int(arg_dia))
						dia_menu = 0
					else:
						vista_terminal.append_text("> " + texto + "\n")
						vista_terminal.append_text("[color=yellow]>>> MODO DEBUG: Uso 'test_fin_dia [1|2|3|4]' o 'test_menu_dia [1|2|3|4]'.[/color]\n\n")
						dia_menu = 0
				if dia_menu >= 1 and dia_menu <= DIA_MAXIMO_IMPLEMENTADO:
					vista_terminal.append_text("> " + texto + "\n")
					vista_terminal.append_text("[color=yellow]>>> MODO DEBUG: Menú de fin de Día %d abierto.[/color]\n\n" % dia_menu)
					_mostrar_menu_dia_completado(dia_menu)
			else:
				_reportar_comando_no_reconocido(texto, comando_base)

		_:
			_reportar_comando_no_reconocido(texto, comando_base)

	vista_terminal.scroll_following = true
	if not (is_instance_valid(typewriter_tween) and typewriter_tween.is_running()):
		vista_terminal.call_deferred("scroll_to_line", max(0, vista_terminal.get_line_count() - 1))

	entrada_comando.clear()
	_enfocar_entrada_comando()


func _puede_enfocar_entrada_comando() -> bool:
	if juego_terminado or en_creditos or esperando_fin_juego:
		return false
	if esperando_tecla_fin_dia or esperando_tecla_transicion_dia or intervencion_70_activa:
		return false
	if is_instance_valid(panel_dia_completado) and panel_dia_completado.visible:
		return false
	if get_tree() != null and get_tree().paused:
		return false
	if not is_instance_valid(entrada_comando) or not entrada_comando.editable or not entrada_comando.is_visible_in_tree():
		return false
	return true


func _enfocar_entrada_comando() -> void:
	if _puede_enfocar_entrada_comando():
		entrada_comando.call_deferred("grab_focus")

func _agregar_archivo_lista(nombre: String) -> void:
	if not archivos_visibles.has(nombre):
		if archivos_visibles.size() >= 6:
			for i in range(archivos_visibles.size()):
				if not (archivos_visibles[i] in ["correo_rrhh", "manual_comandos", "quimera_maestro", "d4_quimera_maestro.log"]):
					archivos_visibles.remove_at(i)
					break
		archivos_visibles.append(nombre)
	refrescar_lista_archivos()

func _eliminar_archivo_lista(nombre: String) -> void:
	if Dia2DatosScript.es_archivo_persistente(nombre) or DatosEvidencia.Dia3.es_archivo_persistente(nombre) or DatosEvidencia.Dia4.es_archivo_persistente(nombre):
		return
	archivos_visibles.erase(nombre)
	refrescar_lista_archivos()

# --- SISTEMA DE DISPARADORES NARRATIVOS ---

# Desbloquea un archivo una sola vez en toda la partida. Devuelve true si fue nuevo.
func _desbloquear_archivo(nombre: String, aviso: String) -> bool:
	if archivos_descubiertos.has(nombre):
		return false
	archivos_descubiertos.append(nombre)
	_agregar_archivo_lista(nombre)
	vista_terminal.append_text(aviso)
	audio_exito.play()
	return true

# Cadena reactiva: leer un archivo clave revela el siguiente eslabón
func _procesar_disparador_lectura(clave_archivo: String) -> void:
	if _es_dia2_campana() or _es_dia3_campana() or _es_dia4_campana():
		return
	match clave_archivo:
		"correo_rrhh":
			_desbloquear_archivo("log_acceso_01", "[color=yellow]>>> NUEVO REGISTRO DE RED DETECTADO.[/color]\n")
		"log_acceso_01":
			_desbloquear_archivo("log_puerto_443", "[color=yellow]>>> ALERTA DE RED: ESCANEO DE PUERTOS DETECTADO.[/color]\n")
			_desbloquear_archivo("log_ssh_nodo_s7", "[color=yellow]>>> REGISTRO SSH INTERNO DETECTADO: 'log_ssh_nodo_s7' disponible en directorio.[/color]\n")
			_mostrar_pista_progresion_dia2("fase_2")
		"log_puerto_443":
			if not archivos_descubiertos.has("correo_cientifico_1"):
				# Se elimina antes de agregar para no desplazar otro archivo por el límite de lista
				if archivos_visibles.has("log_borrado"):
					_eliminar_archivo_lista("log_borrado")
				_desbloquear_archivo("correo_cientifico_1", "[color=yellow]>>> NUEVO CORREO CIENTÍFICO INTERCEPTADO.[/color]\n")
			_desbloquear_archivo("foto_servidor.jpg", "[color=yellow]>>> ARCHIVO ADJUNTO DETECTADO: 'foto_servidor.jpg' disponible en directorio.[/color]\n")
			_desbloquear_archivo("captura_s7.png", "[color=yellow]>>> IMAGEN CAPTURADA: 'captura_s7.png' disponible en directorio.[/color]\n")
			_mostrar_pista_progresion_dia2("fase_3")
		"correo_cientifico_1":
			_desbloquear_archivo("log_respaldo_9999", "[color=yellow]>>> AVISO DE SUBRED: Registro 'log_respaldo_9999' capturado.[/color]\n")
			_desbloquear_archivo("log_cron_respaldo", "[color=yellow]>>> TAREA PROGRAMADA DETECTADA: 'log_cron_respaldo' disponible en directorio.[/color]\n")
			_desbloquear_archivo("camara_s7.jpg", "[color=yellow]>>> IMAGEN CCTV DETECTADA: 'camara_s7.jpg' disponible en directorio.[/color]\n")
			_desbloquear_archivo("correo_cientifico_2", "[color=yellow]>>> NUEVO CORREO INTERNO INTERCEPTADO.[/color]\n")
		"correo_cientifico_2":
			_desbloquear_archivo("correo_urgente_jefe", "[color=yellow]>>> MENSAJE PRIORITARIO DE SUPERVISIÓN RECIBIDO.[/color]\n")
			_desbloquear_archivo("log_corrupto_02", "[color=yellow]>>> NUEVO REGISTRO CIFRADO DETECTADO: 'log_corrupto_02' disponible en directorio.[/color]\n")
		"chat_interceptado":
			_desbloquear_archivo("expediente_borrado", "[color=yellow]>>> EXPEDIENTE RECUPERADO: 'expediente_borrado' disponible en directorio.[/color]\n")
		"expediente_borrado":
			_desbloquear_archivo("reporte_sujetos", "[color=yellow]>>> SECTOR MÉDICO EXPUESTO: 'reporte_sujetos' disponible en directorio.[/color]\n\n")

# Salvavidas: fuerza el primer archivo pendiente de la secuencia narrativa
func _forzar_siguiente_archivo() -> void:
	for nombre in SECUENCIA_RESCATE:
		if not archivos_descubiertos.has(nombre):
			if nombre == "correo_cientifico_1" and archivos_visibles.has("log_borrado"):
				_eliminar_archivo_lista("log_borrado")
			_desbloquear_archivo(nombre, "\n[color=yellow]>>> TRÁFICO FORZADO: La intrusión ha dejado al descubierto un nuevo archivo en el sistema.[/color]\n\n")
			return

func _evaluar_logros_final(tipo_final: String) -> void:
	var gestor_logros: Node = get_node_or_null("/root/GestorLogros")
	if gestor_logros == null:
		return

	if tipo_final == "corporativo":
		gestor_logros.desbloquear_logro("empleado_del_mes")
	elif tipo_final == "hacker":
		gestor_logros.desbloquear_logro("voz_de_alarma")

	var es_auditor: bool = bool(get_tree().get_meta("modo_auditor", false))
	if not es_auditor:
		if nivel_integridad > 80.0:
			gestor_logros.desbloquear_logro("operador_eficiente")
		if tiempo_juego < 600.0:
			gestor_logros.desbloquear_logro("clic_rapido")
	else:
		gestor_logros.desbloquear_logro("auditor_implacable")
		if usos_ayuda <= 1:
			gestor_logros.desbloquear_logro("teclado_de_acero")

func disparar_final_corporativo() -> void:
	if juego_terminado: return
	_cambiar_estado_jornada(EstadoJornada.INTERVENCION_CRITICA)
	juego_terminado = true
	_completar_incidente_si_aplica()
	_evaluar_logros_final("corporativo")
	entrada_comando.editable = false
	entrada_comando.placeholder_text = "[SESIÓN SELLADA - LEALTAD CORPORATIVA REGISTRADA]"

	# 1. Primer apagón inmediato a negro (sin bips)
	if is_instance_valid(%CapaTransicion):
		%CapaTransicion.visible = true
		%CapaTransicion.scale = Vector2.ONE
		var tween_apagon: Tween = create_tween()
		tween_apagon.tween_property(%CapaTransicion, "modulate:a", 0.85, 0.08)
		tween_apagon.tween_property(%CapaTransicion, "modulate:a", 0.15, 0.08)
		tween_apagon.tween_property(%CapaTransicion, "modulate:a", 0.9, 0.08)
		tween_apagon.tween_property(%CapaTransicion, "modulate:a", 0.2, 0.08)
		tween_apagon.tween_property(%CapaTransicion, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_SINE)
		await tween_apagon.finished

	# 2. Limpiar terminal y ocultar paneles laterales para pantalla ejecutiva centrada
	_ocultar_marcos_retro_pantalla_completa()
	var panel_izq: Control = get_node_or_null("Fondo/MargenPrincipal/HBoxContainer/PanelIzquierdo")
	var panel_der: Control = get_node_or_null("Fondo/MargenPrincipal/HBoxContainer/PanelDerecho")
	if is_instance_valid(panel_izq):
		panel_izq.visible = false
	if is_instance_valid(panel_der):
		panel_der.visible = false
	if is_instance_valid(entrada_comando):
		entrada_comando.visible = false

	vista_terminal.clear()
	vista_terminal.scroll_active = false
	vista_terminal.scroll_following = false

	var iceberg_ascii: String = """[center][color=#00aa55]        /\\
       /  \\
      / /\\ \\
     / /__\\ \\
    /_/____\\_\\
    \\        /
     \\  ()  /
	  \\____/[/color][/center]"""

	vista_terminal.append_text("\n[center][color=green]>>> [ ELYSIUM GROUP ] SECTOR OMEGA - ACCESO EJECUTIVO NIVEL 10[/color][/center]\n")
	vista_terminal.append_text("[center][color=green]PROTOCOLO PROMETEO // PROJECT MORPHEUS[/color][/center]\n\n")
	vista_terminal.append_text(iceberg_ascii + "\n\n")
	vista_terminal.append_text("[center][color=green]\"Elysium Group: Esto es solo la punta del iceberg.\"[/color][/center]\n\n")
	vista_terminal.append_text("[center][color=cyan]INFORME DE REASIGNACIÓN: El sujeto anterior ha sido purgado de la red.[/color][/center]\n")
	vista_terminal.append_text("[center][color=cyan]NUEVO ROL ASIGNADO: Encargado Titular del Proyecto Morfeo.[/color][/center]\n\n")
	vista_terminal.append_text("[center][color=yellow]>>> INICIALIZANDO SECUENCIA DE CONTROL COGNITIVO... <<<[/color][/center]\n")

	if is_instance_valid(%CapaTransicion):
		var tween_revelar: Tween = create_tween()
		tween_revelar.tween_property(%CapaTransicion, "modulate:a", 0.0, 0.5).set_trans(Tween.TRANS_SINE)
		await tween_revelar.finished

	# 3. Pausa generosa de lectura (6.0s) y segundo pantallazo rápido a negro
	await get_tree().create_timer(6.0).timeout

	if is_instance_valid(%CapaTransicion):
		var tween_apagon2: Tween = create_tween()
		tween_apagon2.tween_property(%CapaTransicion, "modulate:a", 0.8, 0.07)
		tween_apagon2.tween_property(%CapaTransicion, "modulate:a", 0.2, 0.07)
		tween_apagon2.tween_property(%CapaTransicion, "modulate:a", 1.0, 0.2).set_trans(Tween.TRANS_SINE)
		await tween_apagon2.finished

	# 4. Créditos ejecutivos y revelado final
	mostrar_creditos_corporativos()

	if is_instance_valid(%CapaTransicion):
		await get_tree().create_timer(0.5).timeout
		var tween_final: Tween = create_tween()
		tween_final.tween_property(%CapaTransicion, "modulate:a", 0.0, 0.5).set_trans(Tween.TRANS_SINE)

func disparar_final_hacker() -> void:
	if juego_terminado: return
	_cambiar_estado_jornada(EstadoJornada.INTERVENCION_CRITICA)
	juego_terminado = true
	_completar_incidente_si_aplica()
	_evaluar_logros_final("hacker")
	entrada_comando.editable = false
	entrada_comando.placeholder_text = "[CONEXIÓN PERDIDA]"

	# 1. Primer apagón inmediato al ejecutar 'liberar'
	if is_instance_valid(%CapaTransicion):
		%CapaTransicion.visible = true
		%CapaTransicion.scale = Vector2.ONE
		var tween_apagon: Tween = create_tween()
		tween_apagon.tween_property(%CapaTransicion, "modulate:a", 0.85, 0.08)
		tween_apagon.tween_property(%CapaTransicion, "modulate:a", 0.15, 0.08)
		tween_apagon.tween_property(%CapaTransicion, "modulate:a", 0.9, 0.08)
		tween_apagon.tween_property(%CapaTransicion, "modulate:a", 0.2, 0.08)
		tween_apagon.tween_property(%CapaTransicion, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_SINE)
		await tween_apagon.finished

	# 2. Doble bip de éxito durante el apagón
	if is_instance_valid(%AudioExito):
		%AudioExito.play()
		await get_tree().create_timer(0.3).timeout
		if is_instance_valid(%AudioExito):
			%AudioExito.play()

	# 3. Limpiar terminal y ocultar paneles laterales para vista minimalista centrada
	_ocultar_marcos_retro_pantalla_completa()
	var panel_izq: Control = get_node_or_null("Fondo/MargenPrincipal/HBoxContainer/PanelIzquierdo")
	var panel_der: Control = get_node_or_null("Fondo/MargenPrincipal/HBoxContainer/PanelDerecho")
	if is_instance_valid(panel_izq):
		panel_izq.visible = false
	if is_instance_valid(panel_der):
		panel_der.visible = false
	if is_instance_valid(entrada_comando):
		entrada_comando.visible = false

	vista_terminal.clear()
	vista_terminal.scroll_active = false
	vista_terminal.scroll_following = false
	vista_terminal.append_text("\n\n\n[center][color=green][CANAL P2P ESTABLECIDO][/color][/center]\n\n")
	vista_terminal.append_text("[center][color=cyan][INTRUSO]: Vi lo que hiciste. No dejaré que te pudras ahí adentro. Estoy manipulando las cerraduras. Nos vemos afuera.[/color][/center]\n\n")
	vista_terminal.append_text("[center][color=red][CONEXION PERDIDA][/color][/center]\n")

	if is_instance_valid(%CapaTransicion):
		var tween_revelar: Tween = create_tween()
		tween_revelar.tween_property(%CapaTransicion, "modulate:a", 0.0, 0.5).set_trans(Tween.TRANS_SINE)
		await tween_revelar.finished

	# 4. Pausa dramática de lectura y segundo pantallazo a negro
	await get_tree().create_timer(3.5).timeout

	if is_instance_valid(%CapaTransicion):
		var tween_apagon2: Tween = create_tween()
		tween_apagon2.tween_property(%CapaTransicion, "modulate:a", 0.8, 0.07)
		tween_apagon2.tween_property(%CapaTransicion, "modulate:a", 0.2, 0.07)
		tween_apagon2.tween_property(%CapaTransicion, "modulate:a", 1.0, 0.2).set_trans(Tween.TRANS_SINE)
		await tween_apagon2.finished

	# 5. Créditos del final hacker y revelado final
	mostrar_creditos_hacker()

	if is_instance_valid(%CapaTransicion):
		await get_tree().create_timer(0.5).timeout
		var tween_final: Tween = create_tween()
		tween_final.tween_property(%CapaTransicion, "modulate:a", 0.0, 0.5).set_trans(Tween.TRANS_SINE)

func disparar_game_over(motivo: String) -> void:
	if juego_terminado: return
	_cancelar_consola_animada()
	if modo_incidente_activo:
		var gestor_progreso: Node = _obtener_gestor_progreso()
		if gestor_progreso != null and gestor_progreso.has_method("descontar_vida"):
			var restantes: int = int(gestor_progreso.descontar_vida(1))
			gestor_progreso.guardar_progreso()
			if restantes > 0:
				nivel_amenaza = 0.0
				nivel_integridad = 100.0
				gestor_progreso.reiniciar_intrusion()
				barra_amenaza.value = 0.0
				barra_integridad.value = 100.0
				actualizar_etiqueta_estado()
				vista_terminal.append_text("\n[color=orange]>>> [FALLO CRÍTICO]: %s[/color]\n" % motivo)
				vista_terminal.append_text("[color=yellow]>>> [REINTENTO DISPONIBLE]: Se descontó 1 vida. Vidas restantes: %d/%d. Sistema estabilizado.[/color]\n\n" % [restantes, int(gestor_progreso.get("vidas_maximas"))])
				return
			vista_terminal.append_text("\n[color=red]>>> [VIDAS AGOTADAS]: No quedan intentos para este incidente.[/color]\n")

	juego_terminado = true
	entrada_comando.editable = false
	entrada_comando.placeholder_text = "[TERMINAL BLOQUEADA - SISTEMA FUERA DE LÍNEA]"

	vista_terminal.append_text("\n[color=red]====================================================[/color]\n")
	vista_terminal.append_text("[color=red]                 ALERTA: BRECHA TOTAL               [/color]\n")
	vista_terminal.append_text("[color=red]====================================================[/color]\n")
	vista_terminal.append_text("[color=white]" + motivo + "[/color]\n")
	vista_terminal.append_text("[color=gray]Acceso revocado por el protocolo central. Operador desconectado.[/color]\n\n")

func formatear_texto_con_colores(texto: String) -> String:
	var regex: RegEx = RegEx.new()
	regex.compile("\\[url(=[^\\]]+)?\\](?!\\s*\\[color)(.*?)\\[/url\\]")
	return regex.sub(texto, "[url$1][color=#ffb84d]$2[/color][/url]", true)

func mostrar_contenido_archivo(nombre_archivo: String) -> void:
	_cancelar_consola_animada()
	if is_instance_valid(typewriter_tween) and typewriter_tween.is_running():
		typewriter_tween.kill()
		vista_terminal.visible_characters = -1

	var clave_archivo: String = nombre_archivo.strip_edges().to_lower()
	if DatosCapacitacionDia1Script.ARCHIVOS_PRACTICA.has(clave_archivo):
		var contenido_dia1: String = DatosCapacitacionDia1Script.obtener_contenido_archivo(clave_archivo)
		vista_terminal.append_text("[color=#4deeea][b]┏━ [ %s ][/b][/color]\n" % clave_archivo)
		vista_terminal.append_text(formatear_texto_con_colores(contenido_dia1) + "\n")
		var pregunta_reto: String = DatosCapacitacionDia1Script.obtener_pregunta_reto(clave_archivo)
		if not pregunta_reto.is_empty():
			vista_terminal.append_text("[color=yellow]>>> [RETO PRÁCTICO]: %s[/color]\n" % pregunta_reto)
			if _es_autocompletado_activo():
				var cmd_reto_archivo: String = DatosCapacitacionDia1Script.obtener_comando_siguiente_paso(
					clave_archivo,
					dia1_pasos_previos.has(clave_archivo)
				)
				if not cmd_reto_archivo.is_empty():
					if clave_archivo == "auditoria_puertos.ctf" and dia1_pasos_previos.has(clave_archivo):
						vista_terminal.append_text("[color=#00ff99]>>> [INSTRUCTOR]: Ejecuta [url=cortar 2323][color=yellow]cortar 2323[/color][/url] o [url=bloquear 2323][color=yellow]bloquear 2323[/color][/url] para cerrar el puerto expuesto.[/color]\n")
					elif cmd_reto_archivo.begins_with("extraer "):
						var cmd_cap_archivo: String = "capturar " + cmd_reto_archivo.trim_prefix("extraer ")
						vista_terminal.append_text("[color=#00ff99]>>> [INSTRUCTOR]: Ejecuta [url=%s][color=yellow]%s[/color][/url] o [url=%s][color=yellow]%s[/color][/url] para extraer el dato.[/color]\n" % [cmd_reto_archivo, cmd_reto_archivo, cmd_cap_archivo, cmd_cap_archivo])
					else:
						vista_terminal.append_text("[color=#00ff99]>>> [INSTRUCTOR]: Ejecuta [url=%s][color=yellow]%s[/color][/url] para continuar.[/color]\n" % [cmd_reto_archivo, cmd_reto_archivo])
		vista_terminal.append_text("\n")
		return

	if Dia2DatosScript.tiene_archivo(clave_archivo):
		var contenido_d2: String = Dia2DatosScript.obtener_contenido(clave_archivo, ip_real_actual, puerto_real_actual)
		vista_terminal.append_text("[color=#4deeea][b]┏━ [ %s ][/b][/color]\n" % clave_archivo)
		vista_terminal.append_text(formatear_texto_con_colores(contenido_d2) + "\n\n")
		vista_terminal.visible_characters = -1
		vista_terminal.scroll_following = true
		vista_terminal.call_deferred("scroll_to_line", max(0, vista_terminal.get_line_count() - 1))
		tiempo_inactividad = 0.0
		_emitir_reaccion_intruso_dia2("leer", clave_archivo, true)
		return

	if DatosEvidencia.Dia3.tiene_archivo(clave_archivo):
		var contenido_d3: String = DatosEvidencia.Dia3.obtener_contenido(clave_archivo, ip_real_actual, puerto_real_actual)
		vista_terminal.append_text("[color=#4deeea][b]┏━ [ %s ][/b][/color]\n" % clave_archivo)
		vista_terminal.append_text(formatear_texto_con_colores(contenido_d3) + "\n\n")
		vista_terminal.visible_characters = -1
		vista_terminal.scroll_following = true
		vista_terminal.call_deferred("scroll_to_line", max(0, vista_terminal.get_line_count() - 1))
		tiempo_inactividad = 0.0
		_emitir_reaccion_intruso_dia2("leer", clave_archivo, true)
		return

	if DatosEvidencia.Dia4.tiene_archivo(clave_archivo):
		var contenido_d4: String = DatosEvidencia.Dia4.obtener_contenido(clave_archivo, ip_real_actual, puerto_real_actual)
		vista_terminal.append_text("[color=#4deeea][b]┏━ [ %s ][/b][/color]\n" % clave_archivo)
		vista_terminal.append_text(formatear_texto_con_colores(contenido_d4) + "\n\n")
		vista_terminal.visible_characters = -1
		vista_terminal.scroll_following = true
		vista_terminal.call_deferred("scroll_to_line", max(0, vista_terminal.get_line_count() - 1))
		tiempo_inactividad = 0.0
		if _es_dia4_campana():
			if clave_archivo == "d4_brecha_nucleo.log" and dia4_etapa == 6:
				_avanzar_etapa_dia4(6, "leer", clave_archivo)
			elif clave_archivo == "d4_quimera_maestro.log" and dia4_etapa == 26:
				_avanzar_etapa_dia4(26, "leer", clave_archivo)
			else:
				_emitir_reaccion_intruso_dia4("leer", clave_archivo, true)
		return

	if DatosEvidencia.ARCHIVOS.has(clave_archivo):
		var contenido_archivo: String = DatosEvidencia.ARCHIVOS[clave_archivo]

		# Reemplazo dinámico de IP y Puerto reales según la partida actual
		if clave_archivo == "log_acceso_01":
			contenido_archivo = contenido_archivo.replace("192.168.1.50", ip_real_actual)
		elif clave_archivo == "log_puerto_443":
			contenido_archivo = contenido_archivo.replace("443", puerto_real_actual)

		var caracteres_previos: int = vista_terminal.get_total_character_count()

		vista_terminal.append_text("[color=#4deeea][b]┏━ [ %s ][/b][/color]\n" % clave_archivo)
		vista_terminal.append_text(formatear_texto_con_colores(contenido_archivo) + "\n\n")

		if clave_archivo == "log_acceso_01" and not puzzle_sellar_resuelto and not puzzle_sellar_activo:
			_activar_puzzle_sellar(false)

		if clave_archivo == "log_cron_respaldo" and not puzzle_logs_resuelto and not puzzle_logs_activo:
			puzzle_logs_activo = true
			var modo_auditor_logs: bool = bool(get_tree().get_meta("modo_auditor", false))
			if modo_auditor_logs:
				vista_terminal.append_text("[color=yellow]>>> CONTRASTE DE REGISTROS: Compara el horario de 'log_cron_respaldo' con 'log_respaldo_9999' y ejecuta 'verificar <hora_o_proceso>' en consola.[/color]\n\n")
			else:
				vista_terminal.append_text("[color=yellow]>>> CONTRASTE DE REGISTROS: Haz DOBLE CLIC sobre la [PISTA] anómala en ARCHIVOS (o escribe 'verificar <hora_o_proceso>').[/color]\n\n")

		if clave_archivo == "reporte_sujetos":
			vista_terminal.append_text("[color=yellow]>>> ALERTA DE SISTEMA: Acceso raíz detectado. Se requiere token de emergencia para ver el Archivo Maestro. Usa 'validar <token>'.[/color]\n\n")

		if clave_archivo == "quimera_maestro":
			decisiones_disponibles = true
			amenaza_congelada = true
			print("¡DECISIONES DESBLOQUEADAS!")
			vista_terminal.append_text("[color=cyan]>>> VERDAD REVELADA: Los comandos [url=blindar][color=orange]blindar[/color][/url] y [url=liberar][color=orange]liberar[/color][/url] están disponibles.[/color]\n\n")

		if clave_archivo in ["manual_comandos", "log_corrupto_02", "chat_interceptado", "expediente_borrado"]:
			vista_terminal.visible_characters = -1
			vista_terminal.scroll_following = true
			vista_terminal.call_deferred("scroll_to_line", max(0, vista_terminal.get_line_count() - 1))
		else:
			vista_terminal.visible_characters = caracteres_previos
			vista_terminal.scroll_following = true

			var total_caracteres: int = vista_terminal.get_total_character_count()
			var duracion: float = max(0.5, float(total_caracteres - caracteres_previos) * 0.015)
			typewriter_tween = create_tween()
			typewriter_tween.tween_method(func(val: int) -> void:
				if is_instance_valid(vista_terminal):
					vista_terminal.visible_characters = val
					vista_terminal.scroll_following = true
					vista_terminal.scroll_to_line(max(0, vista_terminal.get_line_count() - 1))
			, caracteres_previos, total_caracteres, duracion)
			typewriter_tween.finished.connect(func() -> void:
				if is_instance_valid(vista_terminal):
					vista_terminal.visible_characters = -1
					vista_terminal.scroll_following = true
					vista_terminal.call_deferred("scroll_to_line", max(0, vista_terminal.get_line_count() - 1))
			)

		# Limpiar la lista al leer para evitar basura visual (excepto quimera_maestro, manual_comandos y correo_rrhh)
		if clave_archivo != "quimera_maestro" and clave_archivo != "manual_comandos" and clave_archivo != "correo_rrhh":
			_eliminar_archivo_lista(clave_archivo)

		# Abrir un archivo cuenta como actividad y dispara el siguiente eslabón narrativo
		tiempo_inactividad = 0.0
		if not archivos_leidos.has(clave_archivo):
			archivos_leidos.append(clave_archivo)
			var todos_leidos: bool = true
			for req in ARCHIVOS_LECTURA_COMPLETA:
				if not archivos_leidos.has(req):
					todos_leidos = false
					break
			if todos_leidos:
				var gestor_logros: Node = get_node_or_null("/root/GestorLogros")
				if gestor_logros != null:
					gestor_logros.desbloquear_logro("lector_empedernido")
		_procesar_disparador_lectura(clave_archivo)
	else:
		vista_terminal.append_text("[color=red]Error: El archivo '" + nombre_archivo + "' no existe o fue borrado del servidor.[/color]\n\n")

func _activar_puzzle_sellar(refrescar_ahora: bool = true) -> void:
	if puzzle_sellar_resuelto:
		return
	puzzle_sellar_activo = true
	var modo_auditor_actual: bool = bool(get_tree().get_meta("modo_auditor", false))
	if _es_dia4_campana():
		vista_terminal.append_text("[color=#ff4444]=== BLOQUEO DE NÚCLEO [DÍA 4 :: SECTOR 7] ===[/color]\n")
		vista_terminal.append_text("[color=white]TOKEN CIFRADO (Base64 -> ROT13): [b]%s[/b][/color]\n" % DatosEvidencia.Dia4.TOKEN_BASE64)
		vista_terminal.append_text(DatosEvidencia.Dia4.obtener_directiva_etapa(dia4_etapa, ip_real_actual, puerto_real_actual, _es_autocompletado_activo()))
		if refrescar_ahora:
			refrescar_lista_archivos()
		return
	if _es_dia3_campana():
		vista_terminal.append_text("[color=cyan]=== BLOQUEO DE NODO INTERNO [SUBNIVEL S7-B] ===[/color]\n")
		vista_terminal.append_text("[color=white]TOKEN CIFRADO (Base64 -> ROT13): [b]%s[/b][/color]\n" % DatosEvidencia.Dia3.TOKEN_BASE64)
		vista_terminal.append_text("[color=#aaaaaa]PISTA DE REGISTRO: Audita 's7-node.internal' por SSH y decodifica en dos capas (d3_enlace_interno.log).[/color]\n")
		if modo_auditor_actual:
			vista_terminal.append_text("[color=yellow]>>> MODO AUDITOR: Ejecuta 'base64 -d %s', aplica 'rot13' y luego 'sellar <clave>'.[/color]\n\n" % DatosEvidencia.Dia3.TOKEN_BASE64)
		else:
			vista_terminal.append_text("[color=yellow]>>> MODO OPERADOR: Tras validar SSH y decodificar, usa [TOKEN] en ARCHIVOS o 'sellar <clave>'.[/color]\n\n")
			if refrescar_ahora:
				refrescar_lista_archivos()
		return
	vista_terminal.append_text("[color=cyan]=== BLOQUEO DE CANAL COMPROMETIDO [SECTOR 7] ===[/color]\n")
	vista_terminal.append_text("[color=white]TOKEN CIFRADO (Base64): [b]%s[/b][/color]\n" % TOKEN_PUZZLE_BASE64)
	var pista_canal_ref: String = "d2_canal_s7.log" if _es_dia2_campana() else "log_acceso_01"
	vista_terminal.append_text("[color=#aaaaaa]PISTA DE REGISTRO: Combina la zona de tu turno (correo_rrhh) y el protocolo de acceso (%s).[/color]\n" % pista_canal_ref)
	if modo_auditor_actual:
		vista_terminal.append_text("[color=yellow]>>> MODO AUDITOR: Decodifica con 'base64 %s' y ejecuta 'sellar <clave>' en consola.[/color]\n\n" % TOKEN_PUZZLE_BASE64)
	else:
		vista_terminal.append_text("[color=yellow]>>> MODO OPERADOR: Haz DOBLE CLIC sobre el [TOKEN] correcto en la lista de ARCHIVOS (o escribe 'sellar <clave>').[/color]\n\n")
		if refrescar_ahora:
			refrescar_lista_archivos()

func _resolver_puzzle_sellar(respuesta: String) -> void:
	if not juego_iniciado or juego_terminado or puzzle_sellar_resuelto:
		return

	if _es_dia4_campana():
		if dia4_etapa < 19:
			audio_error.play()
			if dia4_etapa == 18 and sesion_ssh_activa:
				vista_terminal.append_text("[color=orange]>>> [ORDEN EN CASCADA]: Cierra primero la sesión SSH con 'exit' antes de sellar el núcleo localmente.[/color]\n\n")
			else:
				vista_terminal.append_text("[color=orange]>>> [ORDEN EN CASCADA]: Completa primero la secuencia SSH + Base64 + ROT13 + exit antes de sellar.[/color]\n\n")
			return
		if sesion_ssh_activa:
			audio_error.play()
			vista_terminal.append_text("[color=orange]>>> [SESIÓN REMOTA ABIERTA]: Ejecuta 'exit' para volver a la terminal local antes de sellar.[/color]\n\n")
			return
		if respuesta.strip_edges().to_upper() == DatosEvidencia.Dia4.TOKEN_CLAVE:
			puzzle_sellar_resuelto = true
			puzzle_sellar_activo = false
			audio_exito.play()
			ajustar_balance(0.0, +5.0)
			vista_terminal.append_text("[color=green][ACCESO CONCEDIDO] Nodo interno s7-node.internal sellado correctamente (+5% integridad).[/color]\n")
			_modificar_velocidad_extraccion(false)
			vista_terminal.append_text("\n")
			_avanzar_etapa_dia4(19, "sellar", respuesta)
		else:
			audio_error.play()
			ajustar_balance(0.0, -PENALIZACION_INTEGRIDAD)
			vista_terminal.append_text("[color=red][ERROR DE SELLADO] Token '%s' rechazado (-5%% integridad). Revisa las capas Base64 -> ROT13.[/color]\n" % respuesta)
			_modificar_velocidad_extraccion(true)
			vista_terminal.append_text("\n")
			_emitir_reaccion_intruso_dia4("sellar", respuesta, false)
		return

	if _es_dia3_campana():
		if dia3_paso_desbloqueado < 2:
			audio_error.play()
			vista_terminal.append_text("[color=orange]>>> [ORDEN REQUERIDO]: Completa primero la contención perimetral y la enumeración SMB antes de sellar el nodo.[/color]\n\n")
			return
		if not dia3_ssh_verificado:
			audio_error.play()
			vista_terminal.append_text("[color=orange]>>> [ACCESO REQUERIDO]: Conéctate primero por SSH a 's7-node.internal' (ssh operador@s7-node.internal) antes de sellar el nodo.[/color]\n\n")
			return
		if respuesta.strip_edges().to_upper() == DatosEvidencia.Dia3.TOKEN_CLAVE:
			puzzle_sellar_resuelto = true
			puzzle_sellar_activo = false
			audio_exito.play()
			ajustar_balance(0.0, +5.0)
			vista_terminal.append_text("[color=green][ACCESO CONCEDIDO] Nodo interno s7-node.internal sellado correctamente (+5% integridad).[/color]\n")
			_modificar_velocidad_extraccion(false)
			vista_terminal.append_text("\n")
			_emitir_reaccion_intruso_dia2("sellar", respuesta, true)
			refrescar_lista_archivos()
			_avanzar_progresion_dia3()
			_verificar_fin_dia3()
		else:
			audio_error.play()
			ajustar_balance(0.0, -PENALIZACION_INTEGRIDAD)
			vista_terminal.append_text("[color=red][ERROR DE SELLADO] Token '%s' rechazado (-5%% integridad). Revisa las dos capas (Base64 -> ROT13) en d3_enlace_interno.log.[/color]\n" % respuesta)
			_modificar_velocidad_extraccion(true)
			vista_terminal.append_text("\n")
			_emitir_reaccion_intruso_dia2("sellar", respuesta, false)
		return

	if respuesta.strip_edges().to_upper() == TOKEN_PUZZLE_CLAVE:
		puzzle_sellar_resuelto = true
		puzzle_sellar_activo = false
		audio_exito.play()
		ajustar_balance(0.0, +5.0)
		vista_terminal.append_text("[color=green][ACCESO CONCEDIDO] Canal comprometido sellado correctamente (+5% integridad).[/color]\n")
		_modificar_velocidad_extraccion(false)
		vista_terminal.append_text("\n")
		_emitir_reaccion_intruso_dia2("sellar", respuesta, true)
		refrescar_lista_archivos()
		_avanzar_progresion_dia2()
		_verificar_fin_dia2()
	else:
		audio_error.play()
		ajustar_balance(0.0, -PENALIZACION_INTEGRIDAD)
		var canal_pista: String = "d2_canal_s7.log" if _es_dia2_campana() else "log_acceso_01"
		vista_terminal.append_text("[color=red][ERROR DE SELLADO] Token '%s' rechazado (-5%% integridad). Pista: Revisa la zona de tu turno en correo_rrhh y el protocolo en %s.[/color]\n" % [respuesta, canal_pista])
		_modificar_velocidad_extraccion(true)
		vista_terminal.append_text("\n")
		_emitir_reaccion_intruso_dia2("sellar", respuesta, false)

func _resolver_puzzle_logs(respuesta: String) -> void:
	if not juego_iniciado or juego_terminado or puzzle_logs_resuelto:
		return

	var normalizada: String = respuesta.strip_edges().to_lower()
	if _es_dia4_campana():
		if dia4_etapa < 21:
			audio_error.play()
			vista_terminal.append_text("[color=orange]>>> [ORDEN EN CASCADA]: Filtra primero 'OP_00' en 'd4_purga_memoria.log' con grep antes de verificar la anomalía.[/color]\n\n")
			return
		if normalizada in ["03:19", "op_00", "id_op_00", "poda_memoria.sh", "poda_memoria"]:
			puzzle_logs_resuelto = true
			puzzle_logs_activo = false
			audio_exito.play()
			ajustar_balance(0.0, +5.0)
			vista_terminal.append_text("[color=green][PURGA S7-B VERIFICADA] Anomalía de las 03:19 AM sobre ID_OP_00 confirmada (+5% integridad).[/color]\n")
			_modificar_velocidad_extraccion(false)
			vista_terminal.append_text("\n")
			_avanzar_etapa_dia4(21, "verificar", respuesta)
		else:
			audio_error.play()
			ajustar_balance(0.0, -PENALIZACION_INTEGRIDAD)
			vista_terminal.append_text("[color=red][PISTA DESCARTADA] '%s' no corresponde a la purga de las 03:19 (-5%% integridad).[/color]\n" % respuesta)
			_modificar_velocidad_extraccion(true)
			vista_terminal.append_text("\n")
			_emitir_reaccion_intruso_dia4("verificar", respuesta, false)
		return
	if _es_dia3_campana():
		if dia3_paso_desbloqueado < 3:
			audio_error.play()
			vista_terminal.append_text("[color=orange]>>> [ORDEN REQUERIDO]: Sella primero el acceso en s7-node.internal antes de verificar anomalías de S7-B.[/color]\n\n")
			return
		if not dia3_grep_resuelto:
			audio_error.play()
			vista_terminal.append_text("[color=orange]>>> [FILTRO REQUERIDO]: Aísla primero la marca '03:17' en 'd3_auditoria_turnos.log' con 'grep -n 03:17 d3_auditoria_turnos.log'.[/color]\n\n")
			return
		if not dia3_sudo_auditado:
			audio_error.play()
			vista_terminal.append_text("[color=orange]>>> [AUDITORÍA REQUERIDA]: Ejecuta 'sudo logs' (o 'sudo estado') antes de confirmar la anomalía S7-B.[/color]\n\n")
			return
		if normalizada in ["03:17", "protocolo_retencion.sh", "protocolo_retencion", "svc_quimera"]:
			puzzle_logs_resuelto = true
			puzzle_logs_activo = false
			audio_exito.play()
			ajustar_balance(0.0, +5.0)
			vista_terminal.append_text("[color=green][ANOMALÍA S7-B CONFIRMADA] Purga de turnos (03:17 AM) vinculada a telemetría (+5% integridad).[/color]\n")
			_modificar_velocidad_extraccion(false)
			vista_terminal.append_text("\n")
			_emitir_reaccion_intruso_dia2("verificar", respuesta, true)
			refrescar_lista_archivos()
			_avanzar_progresion_dia3()
			_verificar_fin_dia3()
		else:
			audio_error.play()
			ajustar_balance(0.0, -PENALIZACION_INTEGRIDAD)
			vista_terminal.append_text("[color=red][PISTA DESCARTADA] '%s' no corresponde a la anomalía de las 03:17 (-5%% integridad). Contrasta 'd3_telemetria_s7b.log' y 'd3_auditoria_turnos.log'.[/color]\n" % respuesta)
			_modificar_velocidad_extraccion(true)
			vista_terminal.append_text("\n")
			_emitir_reaccion_intruso_dia2("verificar", respuesta, false)
		return

	if normalizada in ["03:11", "sync_cache_s7.sh", "sync_cache_s7", "9999"]:
		puzzle_logs_resuelto = true
		puzzle_logs_activo = false
		audio_exito.play()
		ajustar_balance(0.0, +5.0)
		vista_terminal.append_text("[color=green][ANOMALÍA CONFIRMADA] Sincronización fuera de ventana (03:11 AM) aislada (+5% integridad).[/color]\n")
		_modificar_velocidad_extraccion(false)
		vista_terminal.append_text("\n")
		_emitir_reaccion_intruso_dia2("verificar", respuesta, true)
		refrescar_lista_archivos()
		_avanzar_progresion_dia2()
		_verificar_fin_dia2()
	else:
		audio_error.play()
		ajustar_balance(0.0, -PENALIZACION_INTEGRIDAD)
		var par_logs: String = "'d2_respaldo_red.log' con 'd2_cron_s7.log'" if _es_dia2_campana() else "'log_respaldo_9999' con 'log_cron_respaldo'"
		vista_terminal.append_text("[color=red][PISTA DESCARTADA] '%s' corresponde a la ventana nominal o no es la anomalía (-5%% integridad). Contrasta %s.[/color]\n" % [respuesta, par_logs])
		_modificar_velocidad_extraccion(true)
		vista_terminal.append_text("\n")
		_emitir_reaccion_intruso_dia2("verificar", respuesta, false)

func _mostrar_exif_imagen(nombre_archivo: String) -> void:
	var modo_auditor_exif: bool = bool(get_tree().get_meta("modo_auditor", false))
	match nombre_archivo:
		"credencial_practica.jpg":
			if is_instance_valid(audio_exito):
				audio_exito.play()
			var mod_meta: Dictionary = DatosCapacitacionDia1Script.obtener_modulo("cap_metadatos")
			var meta_img: Dictionary = DatosCapacitacionDia1Script.obtener_metadatos_imagen(mod_meta)
			vista_terminal.append_text("[color=cyan]=== EXIFTOOL :: credencial_practica.jpg ===[/color]\n")
			for clave_m: Variant in meta_img.keys():
				vista_terminal.append_text("[color=#b8d8be]%s : %s[/color]\n" % [str(clave_m), str(meta_img[clave_m])])
			if DatosCapacitacionDia1Script.tiene_imagen_disponible(mod_meta):
				vista_terminal.append_text("[color=#88aa99]Recurso visual: %s[/color]\n" % str(mod_meta.get("ruta_imagen", "")))
			if _es_dia_capacitacion() and _es_autocompletado_activo():
				var cmd_meta: String = DatosCapacitacionDia1Script.obtener_comando_reto("credencial_practica.jpg")
				if not cmd_meta.is_empty():
					vista_terminal.append_text("[color=#00ff99]>>> [INSTRUCTOR]: Autocompleta con [url=%s][color=yellow]%s[/color][/url].[/color]\n" % [cmd_meta, cmd_meta])
			vista_terminal.append_text("\n")
		"d4_evidencia_s7.jpg":
			if _es_dia4_campana() and dia4_etapa < 23:
				if is_instance_valid(audio_error):
					audio_error.play()
				vista_terminal.append_text("[color=orange]>>> [ORDEN EN CASCADA]: Analiza primero 'd4_evidencia_s7.jpg' con 'analizar d4_evidencia_s7.jpg' antes de extraer los metadatos EXIF.[/color]\n\n")
			else:
				if is_instance_valid(audio_exito):
					audio_exito.play()
				vista_terminal.append_text("""[color=cyan]=== EXIFTOOL :: d4_evidencia_s7.jpg ===[/color]
[color=#b8d8be]Date/Time Original : 2026:11:22 03:19:02
Device / Source    : VAULT-GRABBER // pg-quimera:5432
MIME / Resolution  : image/jpeg | 1280x720
Artist / Signature : ID_OP_00 (Ex-Operador Sector 7)
UserComment / Note : Clave raíz de emergencia -> admin123[/color]
""")
				vista_terminal.append_text("[color=yellow]>>> [EVIDENCIA EXIF DÍA 4 VERIFICADA]: Metadatos ocultos extraídos.[/color]\n\n")
				if _es_dia4_campana():
					if not _avanzar_etapa_dia4(23, "exiftool", "d4_evidencia_s7.jpg"):
						_emitir_reaccion_intruso_dia4("exiftool", "d4_evidencia_s7.jpg", true)
		"d3_volcado_s7b.png":
			if is_instance_valid(audio_exito):
				audio_exito.play()
			vista_terminal.append_text("""[color=cyan]=== EXIFTOOL :: d3_volcado_s7b.png ===[/color]
[color=#b8d8be]Date/Time Original : 2026:11:21 03:17:04
Device / Source    : S7B-TELEMETRY-GRABBER // pg-quimera:5432
MIME / Resolution  : image/png | 1024x576
Artist / Signature : svc_quimera (Subnivel S7-B)
UserComment / Note : perfil_operador_activo :: umbral_estabilidad -> protocolo_retencion (OP_01..OP_03)[/color]
""")
			if _es_dia3_campana() and dia3_paso_desbloqueado >= 4:
				dia3_exif_volcado = true
				vista_terminal.append_text("[color=yellow]>>> [EVIDENCIA EXIF DÍA 3 VERIFICADA]: Volcado S7-B registrado.[/color]\n\n")
				_emitir_reaccion_intruso_dia2("exiftool", "d3_volcado_s7b.png", true)
				_avanzar_progresion_dia3()
				_verificar_fin_dia3()
			else:
				vista_terminal.append_text("[color=orange]>>> [ORDEN REQUERIDO]: Correlaciona primero los registros de S7-B antes de validar este volcado.[/color]\n\n")
		"d2_captura_nodo.png":
			if is_instance_valid(audio_exito):
				audio_exito.play()
			exif_captura_inspeccionada = true
			vista_terminal.append_text("""[color=cyan]=== EXIFTOOL :: d2_captura_nodo.png ===[/color]
[color=#b8d8be]Date/Time Original : 2026:11:20 03:11:09
Device / Source    : TTY-GRABBER // s7-node.internal
MIME / Resolution  : image/png | 800x450
Artist / Signature : Operador_Anterior (ID_OP_00)
UserComment / Note : Proceso oculto ./sync --silent ejecutado sobre /mnt/sec7[/color]
""")
			vista_terminal.append_text("[color=yellow]>>> [EVIDENCIA EXIF VERIFICADA]: Anomalía registrada.[/color]\n\n")
			_emitir_reaccion_intruso_dia2("exiftool", "d2_captura_nodo.png", true)
			_avanzar_progresion_dia2()
			_verificar_fin_dia2()
		"captura_s7.png":
			if is_instance_valid(audio_exito):
				audio_exito.play()
			exif_captura_inspeccionada = true
			vista_terminal.append_text("""[color=cyan]=== EXIFTOOL :: captura_s7.png ===[/color]
[color=#b8d8be]Date/Time Original : 2026:11:20 03:10:42
Device / Source    : TTY-GRABBER // s7-node.internal
MIME / Resolution  : image/png | 800x450
Artist / Signature : Operador_Anterior (ID_OP_00)
UserComment / Note : Parche de emergencia verificado -> clave: [url=descifrar admin_root][color=yellow]admin_root[/color][/url][/color]
""")
			if modo_auditor_exif:
				vista_terminal.append_text("[color=yellow]>>> MODO AUDITOR: Usa la clave extraída con 'descifrar <clave>' en consola.[/color]\n\n")
			else:
				vista_terminal.append_text("[color=yellow]>>> MODO OPERADOR: Haz DOBLE CLIC sobre la opción [EXIF] en ARCHIVOS o ejecuta 'descifrar admin_root'.[/color]\n\n")
				refrescar_lista_archivos()
			_verificar_fin_dia2()
		"camara_s7.jpg":
			if is_instance_valid(audio_exito):
				audio_exito.play()
			exif_camara_inspeccionada = true
			vista_terminal.append_text("""[color=cyan]=== EXIFTOOL :: camara_s7.jpg ===[/color]
[color=#b8d8be]Date/Time Original : 2026:11:20 03:11:04
Device / Source    : CAM-PASILLO-ESTE-07 (Subnivel S7)
MIME / Resolution  : image/jpeg | 1280x720
Artist / Signature : ELYSIUM-CCTV-DAEMON v2.4
UserComment / Note : Enlace físico anómalo detectado en puerto activo [url=cortar %s][color=yellow]%s[/color][/url][/color]
""" % [puerto_real_actual, puerto_real_actual])
			if modo_auditor_exif:
				vista_terminal.append_text("[color=yellow]>>> MODO AUDITOR: Bloquea el puerto detectado con 'cortar <puerto>' en consola.[/color]\n\n")
			else:
				vista_terminal.append_text("[color=yellow]>>> MODO OPERADOR: Haz DOBLE CLIC sobre el puerto [EXIF] en ARCHIVOS o ejecuta 'cortar %s'.[/color]\n\n" % puerto_real_actual)
				refrescar_lista_archivos()
			_verificar_fin_dia2()
		"foto_servidor.jpg":
			if is_instance_valid(audio_exito):
				audio_exito.play()
			_desbloquear_archivo("metadatos_foto", "")
			mostrar_contenido_archivo("metadatos_foto")
		_:
			vista_terminal.append_text("[color=yellow]No se encontraron metadatos EXIF en '%s'. Prueba con 'captura_s7.png' o 'camara_s7.jpg'.[/color]\n\n" % nombre_archivo)

func _on_lista_archivos_item_activated(index: int) -> void:
	if juego_terminado or esperando_tecla_fin_dia or esperando_tecla_transicion_dia or intervencion_70_activa:
		return
	if consola_animada != null and consola_animada.esta_ejecutando():
		return
	if not _es_autocompletado_activo():
		return
	if index >= 0 and index < lista_archivos.item_count:
		var texto_item: String = lista_archivos.get_item_text(index)
		if texto_item.begins_with("[TOKEN] "):
			var token_seleccionado: String = texto_item.trim_prefix("[TOKEN] ").strip_edges()
			if _es_dia4_campana():
				vista_terminal.append_text("[color=orange]>>> [VALIDACIÓN MANUAL REQUERIDA]: En el Día 4 no está permitido validar tokens por doble clic; ingrésalo manualmente por consola.[/color]\n\n")
				entrada_comando.grab_focus()
				return
			if _es_dia3_campana():
				entrada_comando.text = "sellar " + token_seleccionado
				entrada_comando.grab_focus()
				entrada_comando.caret_column = entrada_comando.text.length()
				return
			vista_terminal.append_text("> [DOBLE CLIC] sellar %s\n" % token_seleccionado)
			_resolver_puzzle_sellar(token_seleccionado)
			return
		if texto_item.begins_with("[PISTA] "):
			var pista_seleccionada: String = texto_item.trim_prefix("[PISTA] ").strip_edges().split(" ")[0]
			if _es_dia3_campana():
				entrada_comando.text = "verificar " + pista_seleccionada
				entrada_comando.grab_focus()
				entrada_comando.caret_column = entrada_comando.text.length()
				return
			vista_terminal.append_text("> [DOBLE CLIC] verificar %s\n" % pista_seleccionada)
			_resolver_puzzle_logs(pista_seleccionada)
			return
		if texto_item.begins_with("[EXIF] Aplicar clave: "):
			var clave_sel: String = texto_item.trim_prefix("[EXIF] Aplicar clave: ").strip_edges()
			_on_entrada_comando_text_submitted("descifrar " + clave_sel)
			refrescar_lista_archivos()
			return
		if texto_item.begins_with("[EXIF] Cortar puerto: "):
			var puerto_sel: String = texto_item.trim_prefix("[EXIF] Cortar puerto: ").strip_edges()
			_on_entrada_comando_text_submitted("cortar " + puerto_sel)
			refrescar_lista_archivos()
			return
		if texto_item.begins_with("[NMAP] "):
			var objetivo_nmap_sel: String = texto_item.trim_prefix("[NMAP] ").strip_edges()
			_on_entrada_comando_text_submitted("nmap " + objetivo_nmap_sel)
			return
		var partes_item: PackedStringArray = texto_item.split("] ", false, 1)
		if partes_item.size() < 2:
			return
		var archivo_seleccionado: String = partes_item[1].replace(" (Activo)", "").replace(" (Ref.)", "").strip_edges()
		entrada_comando.text = "leer " + archivo_seleccionado
		entrada_comando.grab_focus()
		entrada_comando.caret_column = entrada_comando.text.length()

func _on_vista_terminal_meta_clicked(meta: Variant) -> void:
	if juego_terminado or esperando_tecla_fin_dia or esperando_tecla_transicion_dia or intervencion_70_activa:
		return
	if not _es_autocompletado_activo():
		return
	var text_original: String = str(meta).strip_edges()
	var text_lower: String = text_original.to_lower()
	var primera_palabra: String = text_lower.split(" ", false)[0] if not text_lower.is_empty() else ""

	if _es_dia4_campana() and (primera_palabra == "validar" or text_lower in ["descifrar elysium", "parchear elysium", "elysium"]):
		if is_instance_valid(audio_error):
			audio_error.play()
		vista_terminal.append_text("[color=orange]>>> [VALIDACIÓN MANUAL REQUERIDA]: En el Día 4 el token no se valida ni autocompleta con clic; escribe 'validar <token>' manualmente en consola.[/color]\n\n")
		entrada_comando.grab_focus()
		return

	var comandos_directos: Array[String] = [
		"ayuda", "help", "man", "ls", "archivos", "dir", "leer", "cat", "analizar", "file",
		"exiftool", "metadatos", "leer_exif", "ping", "traza",
		"aislar", "bloquear", "cortar", "descifrar", "parchear",
		"validar", "blindar", "liberar", "limpiar", "clear", "pwd", "whoami", "nmap",
		"ssh", "sudo", "enum4linux", "exit", "logout",
		"cerrar", "operar", "continuar",
		"sellar", "desbloquear", "base64", "rot13", "decodificar", "grep", "correlacionar", "cruzar", "extraer", "capturar", "resolver", "verificar", "marcar"
	]

	if text_lower == "descifrar elysium" or text_lower == "parchear elysium" or text_lower == "elysium":
		entrada_comando.text = "validar elysium"
	elif primera_palabra in comandos_directos:
		entrada_comando.text = text_original
	elif text_lower.find(".") != -1 or text_lower.is_valid_int():
		entrada_comando.text = "bloquear " + text_original
	else:
		entrada_comando.text = "descifrar " + text_original

	entrada_comando.grab_focus()
	entrada_comando.caret_column = entrada_comando.text.length()

func mostrar_creditos(tipo_final: String) -> void:
	vista_terminal.clear()
	if is_instance_valid(%CapaTransicion):
		%CapaTransicion.modulate.a = 0.0

	if tipo_final == "corporativo":
		var iceberg: String = "      /\\\n     /  \\\n    /    \\\n   /      \\\n  /        \\\n /__________\\\n"
		vista_terminal.append_text("[color=cyan]" + iceberg + "[/color]\n")
		vista_terminal.append_text("[color=yellow]>>> EXPEDIENTE CORPORATIVO SELLADO[/color]\n")
		vista_terminal.append_text("[color=white]Ascenso a Operador Nivel 5 confirmado. Destino: PROYECTO TÁRTAROS (Nivel 7).[/color]\n")
		vista_terminal.append_text("[color=yellow]Elysium Group: Esto es solo la punta del iceberg.[/color]\n\n")
	elif tipo_final == "hacker":
		var puerta_abierta: String = "   _______\n  |  ___  |\n  | |   | |\n  | |  o| |\n  |_|___|_|  [ P2P :: ACCESO LIBERADO ]\n"
		vista_terminal.append_text("[color=green]" + puerta_abierta + "[/color]\n")
		vista_terminal.append_text("[color=magenta]>>> TRANSMISIÓN GLOBAL COMPLETADA[/color]\n")
		vista_terminal.append_text("[color=cyan][INTRUSO]: Las cerraduras del Sector 7 están abiertas. La verdad ya es pública. Nos vemos afuera.[/color]\n\n")

	vista_terminal.append_text("\n[color=yellow]====================================================[/color]\n")
	vista_terminal.append_text("[color=yellow]        PROTOCOLO PROMETEO: PROYECTO QUIMERA         [/color]\n")
	vista_terminal.append_text("[color=yellow]====================================================[/color]\n")
	vista_terminal.append_text("[color=white]                Desarrollado por LJ STUDIO              [/color]\n")
	vista_terminal.append_text("[color=gray]                Beta 0.1 - Gracias por jugar.          [/color]")
	vista_terminal.append_text("\n\n[color=yellow]>>> Presiona ENTER para volver al menú principal.[/color]")
	vista_terminal.scroll_following = true

	esperando_fin_juego = true

func mostrar_creditos_corporativos() -> void:
	_ocultar_marcos_retro_pantalla_completa()
	# 1. Estética de fondo y márgenes amplios para evitar recortes en los bordes CRT
	var fondo: ColorRect = get_node_or_null("Fondo")
	if is_instance_valid(fondo):
		fondo.color = Color(0.039215688, 0.05490196, 0.078431375, 1)

	var margen: MarginContainer = get_node_or_null("Fondo/MargenPrincipal")
	if is_instance_valid(margen):
		margen.add_theme_constant_override("margin_left", 48)
		margen.add_theme_constant_override("margin_right", 48)
		margen.add_theme_constant_override("margin_top", 28)
		margen.add_theme_constant_override("margin_bottom", 28)

	var hbox: HBoxContainer = get_node_or_null("Fondo/MargenPrincipal/HBoxContainer")
	if is_instance_valid(hbox):
		hbox.add_theme_constant_override("separation", 0)

	var panel_central: Control = get_node_or_null("Fondo/MargenPrincipal/HBoxContainer/PanelCentral")
	if is_instance_valid(panel_central):
		panel_central.clip_contents = false

	var panel_izq: Control = get_node_or_null("Fondo/MargenPrincipal/HBoxContainer/PanelIzquierdo")
	var panel_der: Control = get_node_or_null("Fondo/MargenPrincipal/HBoxContainer/PanelDerecho")
	var margen_prompt: Control = get_node_or_null("Fondo/MargenPrincipal/HBoxContainer/PanelCentral/MargenPrompt")
	if is_instance_valid(panel_izq):
		panel_izq.visible = false
	if is_instance_valid(panel_der):
		panel_der.visible = false
	if is_instance_valid(margen_prompt):
		margen_prompt.visible = false
	if is_instance_valid(lista_archivos):
		lista_archivos.clear()
	if is_instance_valid(entrada_comando):
		entrada_comando.visible = false

	# 2. Tipografía nítida (sin contorno borroso) y sin escala reducida
	vista_terminal.clear()
	vista_terminal.scale = Vector2.ONE
	vista_terminal.scroll_active = false
	vista_terminal.scroll_following = false
	vista_terminal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vista_terminal.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
	vista_terminal.add_theme_constant_override("line_separation", 4)
	vista_terminal.add_theme_font_size_override("normal_font_size", 18)
	vista_terminal.add_theme_font_size_override("bold_font_size", 20)
	vista_terminal.add_theme_constant_override("shadow_offset_x", 0)
	vista_terminal.add_theme_constant_override("shadow_offset_y", 0)
	vista_terminal.add_theme_constant_override("shadow_outline_size", 0)

	# 3. Estructura definitiva en español, tamaño legible y sin recortes laterales
	var bloque_creditos: String = """[center][font_size=24][b][color=#00ff66]¡FELICITACIONES! - ASCENSO A NIVEL 5 APROBADO[/color][/b][/font_size][/center]

[center][color=#00aa55]        /\\
       /  \\
      / /\\ \\
     / /__\\ \\
    /_/____\\_\\
    \\        /
     \\  ()  /
      \\____/[/color][/center]

[center][font_size=19][color=#00ff66]>>>[/color] [color=#cccccc][ ELYSIUM GROUP ] SECTOR OMEGA - INFRAESTRUCTURA OCULTA[/color][/font_size][/center]
[center][font_size=19][color=#00ff66]>>>[/color] [color=#aaaaaa]ACCESO TOTAL CONCEDIDO // PROYECTO PROMETEO ACTIVO[/color][/font_size][/center]
[center][color=#888888]"Elysium Group: Esto es solo la punta del iceberg."[/color][/center]

[center][font_size=20][b][color=#cccccc]LJ STUDIO PRESENTA: PROYECTO QUIMERA[/color][/b][/font_size][/center]
[center][font_size=18][color=#cccccc]Desarrollo: LUIS JIMÉNEZ & DEEPSYNC[/color][/font_size][/center]
[center][font_size=18][color=#aaaaaa]Agradecimientos: JOSÉ HERRERA & EQUIPO CIENCIA Y TECNOLOGÍA[/color][/font_size][/center]
[center][font_size=19][color=#b8e6c8]Motor Gráfico: GODOT 4  |  Sistema Operativo Terminal v5.0
Estado: Purgando Servidores[/color][/font_size][/center]

[center][font_size=20][b][color=yellow]>>> PRESIONE ENTER PARA VOLVER AL MENÚ PRINCIPAL <<<[/color][/b][/font_size][/center]"""

	vista_terminal.append_text(bloque_creditos)

	en_creditos = true

func mostrar_creditos_hacker() -> void:
	_ocultar_marcos_retro_pantalla_completa()
	# 1. Estética de fondo y márgenes amplios para evitar recortes en los bordes CRT
	var fondo: ColorRect = get_node_or_null("Fondo")
	if is_instance_valid(fondo):
		fondo.color = Color(0.039215688, 0.05490196, 0.078431375, 1)

	var margen: MarginContainer = get_node_or_null("Fondo/MargenPrincipal")
	if is_instance_valid(margen):
		margen.add_theme_constant_override("margin_left", 48)
		margen.add_theme_constant_override("margin_right", 48)
		margen.add_theme_constant_override("margin_top", 28)
		margen.add_theme_constant_override("margin_bottom", 28)

	var hbox: HBoxContainer = get_node_or_null("Fondo/MargenPrincipal/HBoxContainer")
	if is_instance_valid(hbox):
		hbox.add_theme_constant_override("separation", 0)

	var panel_central: Control = get_node_or_null("Fondo/MargenPrincipal/HBoxContainer/PanelCentral")
	if is_instance_valid(panel_central):
		panel_central.clip_contents = false

	var panel_izq: Control = get_node_or_null("Fondo/MargenPrincipal/HBoxContainer/PanelIzquierdo")
	var panel_der: Control = get_node_or_null("Fondo/MargenPrincipal/HBoxContainer/PanelDerecho")
	var margen_prompt: Control = get_node_or_null("Fondo/MargenPrincipal/HBoxContainer/PanelCentral/MargenPrompt")
	if is_instance_valid(panel_izq):
		panel_izq.visible = false
	if is_instance_valid(panel_der):
		panel_der.visible = false
	if is_instance_valid(margen_prompt):
		margen_prompt.visible = false
	if is_instance_valid(lista_archivos):
		lista_archivos.clear()
	if is_instance_valid(entrada_comando):
		entrada_comando.visible = false

	# 2. Tipografía nítida (sin contorno borroso) y sin escala reducida
	vista_terminal.clear()
	vista_terminal.scale = Vector2.ONE
	vista_terminal.scroll_active = false
	vista_terminal.scroll_following = false
	vista_terminal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vista_terminal.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
	vista_terminal.add_theme_constant_override("line_separation", 4)
	vista_terminal.add_theme_font_size_override("normal_font_size", 18)
	vista_terminal.add_theme_font_size_override("bold_font_size", 20)
	vista_terminal.add_theme_constant_override("shadow_offset_x", 0)
	vista_terminal.add_theme_constant_override("shadow_offset_y", 0)
	vista_terminal.add_theme_constant_override("shadow_outline_size", 0)

	# 3. Estructura definitiva temática hacker en español (sin recortes laterales)
	var bloque_creditos: String = """[center][font_size=24][b][color=#00ff66]¡SISTEMA ELYSIUM COMPROMETIDO! - ACCESO P2P LIBRE[/color][/b][/font_size][/center]

[center][color=#00aa55]     _________
    |  _____  |
    | |     | |
    | |   o | |   [ PUERTA ABIERTA :: LIBERTAD ]
    |_|_____|_|[/color][/center]

[center][font_size=19][color=#00ff66]>>> [ MODO LIBRE ] RED P2P DESCENTRALIZADA >>>[/color][/font_size][/center]
[center][color=#888888]"La verdad ha sido transmitida. El exterior te espera."[/color][/center]

[center][font_size=20][b][color=#cccccc]LJ STUDIO PRESENTA: PROYECTO QUIMERA[/color][/b][/font_size][/center]
[center][font_size=18][color=#cccccc]Desarrollo: LUIS JIMÉNEZ & DEEPSYNC[/color][/font_size][/center]
[center][font_size=18][color=#aaaaaa]Agradecimientos: JOSÉ HERRERA & EQUIPO CIENCIA Y TECNOLOGÍA[/color][/font_size][/center]
[center][font_size=19][color=#b8e6c8]GODOT 4  |  Terminal OS v5.0
Estado: Encriptación P2P Estable[/color][/font_size][/center]

[center][font_size=20][b][color=yellow]>>> PRESIONE ENTER PARA VOLVER AL MENÚ PRINCIPAL <<<[/color][/b][/font_size][/center]"""

	vista_terminal.append_text(bloque_creditos)

	en_creditos = true

# --- SISTEMA DE PAUSA ---

func _obtener_comandos_autocompletado() -> Array[String]:
	var lista: Array[String] = ShellLinuxScript.listar_comandos_linux()
	for extra: String in COMANDOS_VALIDOS:
		if not lista.has(extra):
			lista.append(extra)
	lista.sort()
	return lista


func _procesar_autocompletado_tab() -> void:
	if not is_instance_valid(entrada_comando) or not entrada_comando.editable:
		return
	var frame_actual: int = Engine.get_process_frames()
	if frame_actual == _ultimo_frame_tab:
		return
	_ultimo_frame_tab = frame_actual

	if shell_linux == null:
		_inicializar_shell_linux()
	shell_linux.establecer_contexto_directorio(
		"/home/soporte/practica_dia1" if _es_dia_capacitacion() else "/sector7",
		"lab-soporte" if _es_dia_capacitacion() else "sector7"
	)

	var res: Dictionary = autocompletado_terminal.completar(
		entrada_comando.text,
		entrada_comando.caret_column,
		_obtener_comandos_autocompletado(),
		Callable(shell_linux, "_listar_hijos"),
		shell_linux.cwd,
		shell_linux.home_dir
	)
	if bool(res.get("modificado", false)):
		entrada_comando.text = str(res.get("nuevo_texto", entrada_comando.text))
		entrada_comando.caret_column = int(res.get("nuevo_caret", entrada_comando.text.length()))
		if is_instance_valid(audio_tecleo):
			audio_tecleo.play()
	elif bool(res.get("mostrar_sugerencias", false)):
		var sugs: Array = res.get("sugerencias", []) as Array
		if not sugs.is_empty() and is_instance_valid(vista_terminal):
			vista_terminal.append_text("[color=#88ccbb]" + "  ".join(PackedStringArray(sugs)) + "[/color]\n")
			vista_terminal.scroll_following = true
			if not (is_instance_valid(typewriter_tween) and typewriter_tween.is_running()):
				vista_terminal.call_deferred("scroll_to_line", maxi(0, vista_terminal.get_line_count() - 1))


func _navegar_historial(direccion: int) -> void:
	if not is_instance_valid(entrada_comando) or _historial_comandos.is_empty():
		return
	if direccion < 0:
		if _indice_historial == -1:
			_borrador_historial = entrada_comando.text
			_indice_historial = _historial_comandos.size() - 1
		elif _indice_historial > 0:
			_indice_historial -= 1
		entrada_comando.text = _historial_comandos[_indice_historial]
	else:
		if _indice_historial == -1:
			return
		_indice_historial += 1
		if _indice_historial >= _historial_comandos.size():
			_indice_historial = -1
			entrada_comando.text = _borrador_historial
			_borrador_historial = ""
		else:
			entrada_comando.text = _historial_comandos[_indice_historial]
	entrada_comando.caret_column = entrada_comando.text.length()
	if autocompletado_terminal != null:
		autocompletado_terminal.reiniciar_estado()


func _manejar_tecla_entrada(event: InputEvent) -> bool:
	if not (event is InputEventKey):
		return false
	var ek: InputEventKey = event as InputEventKey
	if not ek.pressed:
		return false
	var key: int = ek.keycode
	if key == KEY_TAB:
		if is_instance_valid(entrada_comando):
			entrada_comando.accept_event()
		if get_viewport() != null:
			get_viewport().set_input_as_handled()
		if not ek.echo:
			_procesar_autocompletado_tab()
		return true
	if key == KEY_UP:
		if is_instance_valid(entrada_comando):
			entrada_comando.accept_event()
		if get_viewport() != null:
			get_viewport().set_input_as_handled()
		if not ek.echo:
			_navegar_historial(-1)
		return true
	if key == KEY_DOWN:
		if is_instance_valid(entrada_comando):
			entrada_comando.accept_event()
		if get_viewport() != null:
			get_viewport().set_input_as_handled()
		if not ek.echo:
			_navegar_historial(1)
		return true
	if not ek.echo and key not in [KEY_SHIFT, KEY_CTRL, KEY_ALT]:
		if autocompletado_terminal != null:
			autocompletado_terminal.reiniciar_estado()
	return false


func _on_entrada_comando_gui_input(event: InputEvent) -> void:
	if not is_instance_valid(entrada_comando) or not entrada_comando.editable:
		return
	if esperando_tecla_fin_dia or esperando_tecla_transicion_dia:
		return
	_manejar_tecla_entrada(event)


func _input(event: InputEvent) -> void:
	if get_tree().paused:
		return
	if esperando_tecla_fin_dia:
		var avanza_fin: bool = false
		if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode != KEY_ESCAPE:
			avanza_fin = true
		elif event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			avanza_fin = true
		if avanza_fin:
			get_viewport().set_input_as_handled()
			esperando_tecla_fin_dia = false
			var dia_m: int = dia_pendiente_modal
			dia_pendiente_modal = 0
			_mostrar_menu_dia_completado(dia_m)
		return
	if esperando_tecla_transicion_dia:
		var avanza_trans: bool = false
		if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode != KEY_ESCAPE:
			avanza_trans = true
		elif event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			avanza_trans = true
		if avanza_trans:
			get_viewport().set_input_as_handled()
			tecla_transicion_dia_pulsada = true
		return


func _unhandled_input(event: InputEvent) -> void:
	if (prologo_activo or arranque_activo) and not get_tree().paused:
		if event is InputEventKey and event.pressed and not event.echo:
			var key_prologo: int = (event as InputEventKey).keycode
			if event.is_action_pressed("ui_accept") or key_prologo == KEY_ENTER or key_prologo == KEY_KP_ENTER:
				get_viewport().set_input_as_handled()
				prologo_avanzar_solicitado = true
				return
		elif event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			prologo_avanzar_solicitado = true
			return

	if esperando_fin_juego or en_creditos:
		if event is InputEventKey and event.pressed and not event.echo:
			var key: int = (event as InputEventKey).keycode
			if key == KEY_ENTER or key == KEY_KP_ENTER:
				get_viewport().set_input_as_handled()
				esperando_fin_juego = false
				en_creditos = false
				get_tree().change_scene_to_file("res://scenes/menu_principal.tscn")
		return

	if juego_terminado or get_tree().paused:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			get_tree().paused = true
			var menu: CanvasLayer = PAUSA.instantiate()
			add_child(menu)
			menu.tree_exited.connect(func() -> void:
				if is_instance_valid(entrada_comando) and not juego_terminado and not prologo_activo:
					entrada_comando.call_deferred("grab_focus")
			)
