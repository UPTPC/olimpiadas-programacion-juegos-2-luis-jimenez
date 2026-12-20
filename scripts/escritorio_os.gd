class_name EscritorioOS
extends Control

signal dia_cambiado(nuevo_dia: int)
signal aplicacion_solicitada(id_app: String)
signal menu_inicio_pulsado
signal secuencia_reproducida_solicitada(dia: int)
signal exportar_bitacora_solicitada(dia: int)

@export_range(1, 30, 1) var dia_actual: int = 1
@export var usuario_actual: String = "ALFA-7"
@export var rol_actual: String = "Soporte"
@export var nivel_actual: int = 1

const NOMBRES_DIAS_ES: Array[String] = [
	"Domingo", "Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado"
]
const NOMBRES_MESES_ES: Array[String] = [
	"", "Enero", "Febrero", "Marzo", "Abril", "Mayo", "Junio",
	"Julio", "Agosto", "Septiembre", "Octubre", "Noviembre", "Diciembre"
]

const DESCRIPCIONES_DIA: Dictionary = {
	1: "Introducción y Diagnóstico",
	2: "Infiltración y Vectores",
	3: "Análisis Forense",
	4: "Contención de Amenazas",
}

@onready var logo_elysium: Label = %LogoElysium
@onready var reloj_estado: Label = %RelojEstado
@onready var telemetria_barra: Label = %TelemetriaBarra
@onready var usuario_nivel: Label = %UsuarioNivel
@onready var area_central: Control = %AreaCentral
@onready var capa_ventanas: Control = %CapaVentanas
@onready var ventana_movihistoria: PanelContainer = %VentanaMoviHistoria
@onready var barra_titulo_ventana: Control = %BarraTituloVentana
@onready var titulo_requerimientos: Label = %TituloRequerimientos
@onready var estado_operaciones: Label = %EstadoOperaciones
@onready var lista_requerimientos: VBoxContainer = %ListaRequerimientos
@onready var panel_estado_barras: VBoxContainer = %PanelEstadoBarras
@onready var barra_integridad: ProgressBar = %BarraIntegridad
@onready var barra_amenaza: ProgressBar = %BarraAmenaza
@onready var boton_inicio_e: Button = %BotonInicioE
@onready var barra_tareas: HBoxContainer = %BarraTareas
@onready var toast_alerta: Label = %TextoAlertaToast
@onready var timer_reloj: Timer = %TimerReloj

@onready var icono_terminal: Button = %IconoTerminal
@onready var icono_movihistoria: Button = %IconoMoviHistoria
@onready var icono_archivos: Button = %IconoArchivos
@onready var icono_escaner_red: Button = %IconoEscanerRed
@onready var icono_cripto: Button = %IconoCripto
@onready var icono_bitacora: Button = %IconoBitacora
@onready var icono_seguridad: Button = %IconoSeguridad
@onready var icono_papelera: Button = %IconoPapelera

@onready var btn_dia_1: Button = %BtnDia1
@onready var btn_dia_2: Button = %BtnDia2
@onready var btn_dia_3: Button = %BtnDia3
@onready var btn_dia_4: Button = %BtnDia4
@onready var btn_exportar: Button = %BtnExportarBitacora
@onready var btn_reproducir: Button = %BtnReproducirSecuencia
@onready var btn_minimizar_win: Button = %BtnMinimizarVentana
@onready var btn_cerrar_win: Button = %BtnCerrarVentana
@onready var dock_terminal: Button = %DockTerminal
@onready var dock_archivos: Button = %DockArchivos
@onready var dock_movihistoria: Button = %DockMoviHistoria
@onready var dock_escaner: Button = %DockEscaner
@onready var dock_seguridad: Button = %DockSeguridad
@onready var dock_cripto: Button = %DockCripto
@onready var pager_1: Button = %BtnPager1
@onready var pager_2: Button = %BtnPager2

var _arrastrando_ventana: bool = false
var _offset_arrastre: Vector2 = Vector2.ZERO
var _estilo_icono_normal: StyleBoxFlat = null
var _estilo_icono_activo: StyleBoxFlat = null
var _estilo_dia_normal: StyleBoxFlat = null
var _estilo_dia_activo: StyleBoxFlat = null
var _estilo_dock_normal: StyleBoxFlat = null
var _estilo_dock_activo: StyleBoxFlat = null


func _ready() -> void:
	_preparar_estilos_dinamicos()
	dia_cambiado.connect(_on_dia_cambiado)
	if is_instance_valid(boton_inicio_e):
		boton_inicio_e.pressed.connect(func() -> void: menu_inicio_pulsado.emit())
	_conectar_iconos()
	_conectar_controles_ventana()
	_conectar_dock()
	if is_instance_valid(timer_reloj):
		timer_reloj.timeout.connect(_actualizar_reloj)
		timer_reloj.start()
	_actualizar_reloj()
	if get_tree() != null and get_tree().has_meta("dia_campana"):
		dia_actual = maxi(1, int(get_tree().get_meta("dia_campana")))
	aplicar_permisos_dia(dia_actual)


func _preparar_estilos_dinamicos() -> void:
	_estilo_icono_normal = _crear_box(Color(0.059, 0.118, 0.165, 0.72), Color(0.165, 0.290, 0.369, 0.85), 1, 8)
	_estilo_icono_activo = _crear_box(Color(0.078, 0.235, 0.259, 0.88), Color(0.133, 0.827, 0.651, 0.98), 2, 8)
	_estilo_dia_normal = _crear_box(Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), 0, 4)
	_estilo_dia_activo = _crear_box(Color(0.094, 0.302, 0.353, 0.68), Color(0.220, 0.741, 0.973, 0.90), 1, 4)
	_estilo_dock_normal = _crear_box(Color(0.0, 0.0, 0.0, 0.0), Color(0.0, 0.0, 0.0, 0.0), 0, 6)
	_estilo_dock_activo = _crear_box(Color(0.094, 0.282, 0.298, 0.82), Color(0.133, 0.827, 0.651, 0.96), 1, 6)


func _crear_box(bg: Color, borde: Color, ancho: int, radio: int) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = borde
	sb.set_border_width_all(ancho)
	sb.set_corner_radius_all(radio)
	return sb


func _conectar_iconos() -> void:
	var mapa: Dictionary = _mapa_iconos_escritorio()
	for id_app: String in mapa.keys():
		var btn: Button = mapa[id_app] as Button
		if is_instance_valid(btn):
			btn.pressed.connect(func() -> void: _seleccionar_app(id_app))


func _mapa_iconos_escritorio() -> Dictionary:
	return {
		"terminal": icono_terminal,
		"movihistoria": icono_movihistoria,
		"archivos": icono_archivos,
		"escaner_red": icono_escaner_red,
		"cripto": icono_cripto,
		"bitacora": icono_bitacora,
		"seguridad": icono_seguridad,
		"papelera": icono_papelera,
	}


func _mapa_iconos_dock() -> Dictionary:
	return {
		"terminal": dock_terminal,
		"archivos": dock_archivos,
		"movihistoria": dock_movihistoria,
		"escaner_red": dock_escaner,
		"seguridad": dock_seguridad,
		"cripto": dock_cripto,
	}


func _conectar_controles_ventana() -> void:
	var dias_btns: Array[Button] = [btn_dia_1, btn_dia_2, btn_dia_3, btn_dia_4]
	for idx: int in range(dias_btns.size()):
		var btn: Button = dias_btns[idx]
		var numero_dia: int = idx + 1
		if is_instance_valid(btn):
			btn.pressed.connect(func() -> void: establecer_dia(numero_dia))
	if is_instance_valid(btn_exportar):
		btn_exportar.pressed.connect(func() -> void: exportar_bitacora_solicitada.emit(dia_actual))
	if is_instance_valid(btn_reproducir):
		btn_reproducir.pressed.connect(func() -> void: secuencia_reproducida_solicitada.emit(dia_actual))
	if is_instance_valid(btn_minimizar_win):
		btn_minimizar_win.pressed.connect(func() -> void:
			if is_instance_valid(ventana_movihistoria):
				ventana_movihistoria.visible = false
		)
	if is_instance_valid(btn_cerrar_win):
		btn_cerrar_win.pressed.connect(func() -> void:
			if is_instance_valid(ventana_movihistoria):
				ventana_movihistoria.visible = false
		)
	if is_instance_valid(barra_titulo_ventana):
		barra_titulo_ventana.gui_input.connect(_on_barra_titulo_gui_input)


func _conectar_dock() -> void:
	var mapa_dock: Dictionary = _mapa_iconos_dock()
	for id_app: String in mapa_dock.keys():
		var btn: Button = mapa_dock[id_app] as Button
		if is_instance_valid(btn):
			btn.pressed.connect(func() -> void: _seleccionar_app(id_app))
	if is_instance_valid(pager_1):
		pager_1.pressed.connect(func() -> void: _marcar_pager(1))
	if is_instance_valid(pager_2):
		pager_2.pressed.connect(func() -> void: _marcar_pager(2))


func _marcar_pager(escritorio: int) -> void:
	if is_instance_valid(pager_1):
		pager_1.add_theme_stylebox_override("normal", _estilo_dia_activo if escritorio == 1 else _estilo_dia_normal)
	if is_instance_valid(pager_2):
		pager_2.add_theme_stylebox_override("normal", _estilo_dia_activo if escritorio == 2 else _estilo_dia_normal)


func _seleccionar_app(id_app: String) -> void:
	var mapa_escritorio: Dictionary = _mapa_iconos_escritorio()
	for clave: String in mapa_escritorio.keys():
		var btn: Button = mapa_escritorio[clave] as Button
		if is_instance_valid(btn):
			btn.add_theme_stylebox_override("normal", _estilo_icono_activo if clave == id_app else _estilo_icono_normal)
	var mapa_dock: Dictionary = _mapa_iconos_dock()
	for clave: String in mapa_dock.keys():
		var b_dock: Button = mapa_dock[clave] as Button
		if is_instance_valid(b_dock):
			b_dock.add_theme_stylebox_override("normal", _estilo_dock_activo if clave == id_app else _estilo_dock_normal)
	if id_app == "movihistoria" and is_instance_valid(ventana_movihistoria):
		ventana_movihistoria.visible = true
	aplicacion_solicitada.emit(id_app)


func _on_barra_titulo_gui_input(event: InputEvent) -> void:
	if not is_instance_valid(ventana_movihistoria) or not is_instance_valid(area_central):
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_arrastrando_ventana = true
				_offset_arrastre = ventana_movihistoria.global_position - mb.global_position
			else:
				_arrastrando_ventana = false
	elif event is InputEventMouseMotion and _arrastrando_ventana:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		var limite_max: Vector2 = (area_central.size - ventana_movihistoria.size).max(Vector2.ZERO)
		var nueva_local: Vector2 = mm.global_position + _offset_arrastre - area_central.global_position
		# Limitar arrastre estrictamente dentro del área central.
		ventana_movihistoria.position = Vector2(
			clampf(nueva_local.x, 0.0, limite_max.x),
			clampf(nueva_local.y, 0.0, limite_max.y)
		)


func _actualizar_reloj() -> void:
	if not is_instance_valid(reloj_estado):
		return
	var dt: Dictionary = Time.get_datetime_dict_from_system()
	var wd: int = clampi(int(dt.get("weekday", 0)), 0, 6)
	var mes: int = clampi(int(dt.get("month", 1)), 1, 12)
	reloj_estado.text = "%s, %02d de %s de %04d, %02d:%02d:%02d" % [
		NOMBRES_DIAS_ES[wd],
		int(dt.get("day", 1)),
		NOMBRES_MESES_ES[mes],
		int(dt.get("year", 2026)),
		int(dt.get("hour", 0)),
		int(dt.get("minute", 0)),
		int(dt.get("second", 0)),
	]


func establecer_dia(nuevo_dia: int) -> void:
	var dia_seguro: int = maxi(1, nuevo_dia)
	dia_actual = dia_seguro
	dia_cambiado.emit(dia_seguro)


func _on_dia_cambiado(nuevo_dia: int) -> void:
	aplicar_permisos_dia(nuevo_dia)


func aplicar_permisos_dia(dia: int) -> void:
	var dia_seguro: int = maxi(1, dia)
	dia_actual = dia_seguro
	var mostrar_estado: bool = dia_seguro >= 2
	if is_instance_valid(panel_estado_barras):
		panel_estado_barras.visible = mostrar_estado
	if is_instance_valid(barra_integridad):
		barra_integridad.visible = mostrar_estado
	if is_instance_valid(barra_amenaza):
		barra_amenaza.visible = mostrar_estado

	var desc_dia: String = str(DESCRIPCIONES_DIA.get(dia_seguro, "Operación Activa"))
	if is_instance_valid(titulo_requerimientos):
		titulo_requerimientos.text = "SECUENCIA DE EVENTOS — DÍA %d · %s" % [dia_seguro, desc_dia.to_upper()]
	if is_instance_valid(estado_operaciones):
		var modo: String = "CONTENCIÓN DE INTRUSIÓN ACTIVA" if mostrar_estado else "AUDITORÍA DE SEGURIDAD EN CURSO"
		estado_operaciones.text = "ESTADO DE OPERACIONES: %s  |  EVENTOS: 4" % modo
	if is_instance_valid(usuario_nivel):
		usuario_nivel.text = "OPERADOR: %s\n[Nivel %d · %s]" % [usuario_actual, nivel_actual, rol_actual]
	if is_instance_valid(telemetria_barra):
		var cpu: int = clampi(14 + (dia_seguro - 1) * 16, 10, 95)
		var ram: float = clampf(3.2 + float(dia_seguro - 1) * 0.9, 1.8, 7.6)
		telemetria_barra.text = "CPU: %d%%  |  RAM: %.1f GB / 8.0 GB  |  RED: SEC7-LAN (CIFRADO)" % [cpu, ram]
	if is_instance_valid(toast_alerta):
		toast_alerta.text = (
			"[!] Alerta: Amenaza activa detectada — Día %d" % dia_seguro
			if mostrar_estado
			else "[!] Alerta: Sector Siete en modo auditoría"
		)
	var dias_btns: Array[Button] = [btn_dia_1, btn_dia_2, btn_dia_3, btn_dia_4]
	for idx: int in range(dias_btns.size()):
		var btn: Button = dias_btns[idx]
		if is_instance_valid(btn):
			btn.add_theme_stylebox_override("normal", _estilo_dia_activo if (idx + 1) == dia_seguro else _estilo_dia_normal)


func actualizar_integridad(valor: float) -> void:
	if is_instance_valid(barra_integridad):
		barra_integridad.value = clampf(valor, 0.0, 100.0)


func actualizar_amenaza(valor: float) -> void:
	if is_instance_valid(barra_amenaza):
		barra_amenaza.value = clampf(valor, 0.0, 100.0)
