extends Control

const CiberarenaUITheme = preload("res://scripts/ciberarena_ui_theme.gd")
const CiberarenaSessionHelper = preload("res://scripts/ciberarena_session_helper.gd")
const BrechaReglas = preload("res://scripts/brecha_reglas.gd")

@onready var fondo: ColorRect = %Fondo
@onready var barra_superior: PanelContainer = %BarraSuperior
@onready var etiqueta_ronda: Label = %EtiquetaRonda
@onready var badge_estado_duelo: PanelContainer = %BadgeEstadoDuelo
@onready var texto_badge_estado_duelo: Label = %TextoBadgeEstadoDuelo

@onready var panel_jugador: PanelContainer = %PanelJugador
@onready var titulo_jugador: Label = %TituloJugador
@onready var barra_jugador: ProgressBar = %BarraJugador
@onready var texto_integridad_jugador: Label = %TextoIntegridadJugador
@onready var estado_jugador: Label = %EstadoJugador

@onready var panel_ia: PanelContainer = %PanelIA
@onready var barra_ia: ProgressBar = %BarraIA
@onready var texto_integridad_ia: Label = %TextoIntegridadIA
@onready var estado_ia: Label = %EstadoIA

@onready var panel_log: PanelContainer = %PanelLog
@onready var etiqueta_intencion_ia: Label = %EtiquetaIntencionIA
@onready var texto_log: RichTextLabel = %TextoLog

@onready var panel_resultado: PanelContainer = %PanelResultado
@onready var texto_resultado: Label = %TextoResultado
@onready var boton_revancha: Button = %BotonRevancha
@onready var boton_volver_resultado: Button = %BotonVolverResultado

@onready var boton_atacar: Button = %BotonAtacar
@onready var boton_defender: Button = %BotonDefender
@onready var boton_escanear: Button = %BotonEscanear
@onready var boton_volver: Button = %BotonVolver

const ESCENA_BRECHA: String = CiberarenaSessionHelper.ESCENA_BRECHA

var _motor: BrechaReglas = BrechaReglas.new()
var _saliendo: bool = false


func _ready() -> void:
	if is_instance_valid(boton_atacar):
		boton_atacar.pressed.connect(_ejecutar_accion.bind(BrechaReglas.ACCION_ATACAR))
	if is_instance_valid(boton_defender):
		boton_defender.pressed.connect(_ejecutar_accion.bind(BrechaReglas.ACCION_DEFENDER))
	if is_instance_valid(boton_escanear):
		boton_escanear.pressed.connect(_ejecutar_accion.bind(BrechaReglas.ACCION_ESCANEAR))
	if is_instance_valid(boton_revancha):
		boton_revancha.pressed.connect(_reiniciar_duelo)
	if is_instance_valid(boton_volver_resultado):
		boton_volver_resultado.pressed.connect(_volver_a_brecha)
	if is_instance_valid(boton_volver):
		boton_volver.pressed.connect(_volver_a_brecha)

	if is_instance_valid(titulo_jugador):
		var alias: String = CiberarenaSessionHelper.obtener_alias(self, "OPERADOR")
		titulo_jugador.text = "TU NODO // %s" % alias.to_upper()

	_aplicar_estilo_visual()
	_refrescar_ui(_motor.obtener_estado())
	if is_instance_valid(boton_atacar):
		boton_atacar.grab_focus()


func _aplicar_estilo_visual() -> void:
	CiberarenaUITheme.aplicar_fondo_elysium(fondo, CiberarenaUITheme.COL_BRECHA, 0.08)
	if is_instance_valid(barra_superior):
		var sb_sup: StyleBoxFlat = CiberarenaUITheme.crear_stylebox(CiberarenaUITheme.COL_BG_TOP, CiberarenaUITheme.COL_SLATE, 0, 0, 22, 8)
		sb_sup.border_width_bottom = 1
		barra_superior.add_theme_stylebox_override("panel", sb_sup)

	CiberarenaUITheme.aplicar_badge(badge_estado_duelo, CiberarenaUITheme.COL_BRECHA, 0.12, 0.42, 5, 10, 3)
	CiberarenaUITheme.aplicar_panel_tarjeta(panel_jugador, CiberarenaUITheme.COL_LIGA_SOFT, 1, 10, 18, 14)
	CiberarenaUITheme.aplicar_panel_tarjeta(panel_ia, CiberarenaUITheme.COL_BRECHA_SOFT, 1, 10, 18, 14)
	CiberarenaUITheme.aplicar_panel_tarjeta(panel_log, CiberarenaUITheme.COL_SLATE, 1, 10, 18, 14)
	CiberarenaUITheme.aplicar_panel_tarjeta(panel_resultado, CiberarenaUITheme.COL_BRECHA, 2, 10, 18, 12)

	_estilizar_barra(barra_jugador, CiberarenaUITheme.COL_LIGA)
	_estilizar_barra(barra_ia, CiberarenaUITheme.COL_BRECHA)

	CiberarenaUITheme.aplicar_boton_primario(
		boton_atacar,
		CiberarenaUITheme.COL_BRECHA,
		CiberarenaUITheme.COL_BRECHA_HOVER,
		CiberarenaUITheme.COL_BRECHA_PRESSED,
		CiberarenaUITheme.COL_BG_BOTTOM,
		14,
		11
	)
	CiberarenaUITheme.aplicar_boton_secundario(
		boton_defender,
		CiberarenaUITheme.COL_LIGA_SOFT,
		CiberarenaUITheme.COL_LIGA,
		CiberarenaUITheme.COL_TEXT,
		Color("ffffff"),
		14,
		11
	)
	CiberarenaUITheme.aplicar_boton_secundario(
		boton_escanear,
		CiberarenaUITheme.COL_BRECHA_SOFT,
		CiberarenaUITheme.COL_BRECHA,
		CiberarenaUITheme.COL_BRECHA,
		CiberarenaUITheme.COL_BRECHA_HOVER,
		14,
		11
	)
	CiberarenaUITheme.aplicar_boton_secundario(
		boton_volver,
		CiberarenaUITheme.COL_SLATE,
		CiberarenaUITheme.COL_BRECHA,
		CiberarenaUITheme.COL_TEXT,
		Color("ffffff"),
		14,
		10
	)
	CiberarenaUITheme.aplicar_boton_primario(
		boton_revancha,
		CiberarenaUITheme.COL_BRECHA,
		CiberarenaUITheme.COL_BRECHA_HOVER,
		CiberarenaUITheme.COL_BRECHA_PRESSED,
		CiberarenaUITheme.COL_BG_BOTTOM,
		16,
		8
	)
	CiberarenaUITheme.aplicar_boton_secundario(
		boton_volver_resultado,
		CiberarenaUITheme.COL_SLATE,
		CiberarenaUITheme.COL_LIGA,
		CiberarenaUITheme.COL_TEXT,
		Color("ffffff"),
		16,
		8
	)


func _estilizar_barra(barra: ProgressBar, fill_color: Color) -> void:
	if not is_instance_valid(barra):
		return
	var sb_bg: StyleBoxFlat = CiberarenaUITheme.crear_stylebox(CiberarenaUITheme.COL_BG_BOTTOM, CiberarenaUITheme.COL_SLATE, 1, 5, 0, 0)
	var sb_fill: StyleBoxFlat = CiberarenaUITheme.crear_stylebox(fill_color, fill_color, 0, 4, 0, 0)
	barra.add_theme_stylebox_override("background", sb_bg)
	barra.add_theme_stylebox_override("fill", sb_fill)


func _ejecutar_accion(accion: String) -> void:
	if _saliendo or _motor.terminado:
		return
	var estado: Dictionary = _motor.ejecutar_turno(accion)
	if bool(estado.get("terminado", false)):
		var ganador: String = str(estado.get("ganador", ""))
		if ganador == "jugador":
			CiberarenaUITheme.reproducir_sfx(self, "victoria", -8.0)
		elif ganador == "ia":
			CiberarenaUITheme.reproducir_sfx(self, "derrota", -8.0)
		else:
			CiberarenaUITheme.reproducir_sfx(self, "aviso", -10.0)
	else:
		CiberarenaUITheme.reproducir_sfx(self, "tecleo", -12.0)
	_refrescar_ui(estado)


func _reiniciar_duelo() -> void:
	CiberarenaUITheme.reproducir_sfx(self, "aviso", -12.0)
	_motor.reiniciar()
	_refrescar_ui(_motor.obtener_estado())
	if is_instance_valid(boton_atacar):
		boton_atacar.grab_focus()


func _refrescar_ui(estado: Dictionary) -> void:
	var ronda_actual: int = int(estado.get("ronda", 1))
	var max_rondas: int = int(estado.get("max_rondas", BrechaReglas.MAX_RONDAS))
	var hp_j: int = int(estado.get("jugador_integridad", 100))
	var hp_i: int = int(estado.get("ia_integridad", 100))
	var esc_j: bool = bool(estado.get("jugador_escaneo_activo", false))
	var esc_i: bool = bool(estado.get("ia_escaneo_activo", false))
	var siguiente_ia: String = str(estado.get("siguiente_ia", ""))
	var terminado: bool = bool(estado.get("terminado", false))
	var ganador: String = str(estado.get("ganador", ""))

	if is_instance_valid(etiqueta_ronda):
		etiqueta_ronda.text = "RONDA %02d / %02d" % [ronda_actual, max_rondas]

	if is_instance_valid(barra_jugador):
		barra_jugador.value = float(hp_j)
	if is_instance_valid(texto_integridad_jugador):
		texto_integridad_jugador.text = "INTEGRIDAD: %d / 100" % hp_j
	if is_instance_valid(estado_jugador):
		estado_jugador.text = "ESCANEO ACTIVO (+8)" if esc_j else "ESTÁNDAR"
		estado_jugador.add_theme_color_override("font_color", CiberarenaUITheme.COL_BRECHA if esc_j else CiberarenaUITheme.COL_TEXT_MUTED)

	if is_instance_valid(barra_ia):
		barra_ia.value = float(hp_i)
	if is_instance_valid(texto_integridad_ia):
		texto_integridad_ia.text = "INTEGRIDAD: %d / 100" % hp_i
	if is_instance_valid(estado_ia):
		estado_ia.text = "CARGANDO ATAQUE (+8)" if esc_i else ("EXPUESTO" if esc_j else "ESTÁNDAR")
		estado_ia.add_theme_color_override("font_color", CiberarenaUITheme.COL_DANGER if esc_i else (CiberarenaUITheme.COL_BRECHA if esc_j else CiberarenaUITheme.COL_TEXT_MUTED))

	if is_instance_valid(etiqueta_intencion_ia):
		if terminado:
			etiqueta_intencion_ia.text = "DUELO FINALIZADO"
			etiqueta_intencion_ia.add_theme_color_override("font_color", CiberarenaUITheme.COL_TEXT_MUTED)
		elif not siguiente_ia.is_empty():
			etiqueta_intencion_ia.text = "PRÓXIMA ACCIÓN IA: [ %s ]" % BrechaReglas.etiqueta_accion(siguiente_ia)
			etiqueta_intencion_ia.add_theme_color_override("font_color", CiberarenaUITheme.COL_BRECHA)
		else:
			etiqueta_intencion_ia.text = "PRÓXIMA ACCIÓN IA: [ OCULTA — USA ESCANEAR ]"
			etiqueta_intencion_ia.add_theme_color_override("font_color", CiberarenaUITheme.COL_TEXT_MUTED)

	if is_instance_valid(texto_log):
		var lineas: Array = estado.get("historial", []) as Array
		texto_log.clear()
		for linea: Variant in lineas:
			texto_log.append_text(str(linea) + "\n")

	for btn: Button in [boton_atacar, boton_defender, boton_escanear]:
		if is_instance_valid(btn):
			btn.disabled = terminado

	if is_instance_valid(panel_resultado):
		panel_resultado.visible = terminado

	if terminado:
		var etiqueta_res: String = "[ EMPATE ]"
		var col_res: Color = CiberarenaUITheme.COL_BRECHA
		var msg_res: String = "Empate táctico. Ambos nodos en equilibrio."
		if ganador == "jugador":
			etiqueta_res = "[ VICTORIA ]"
			col_res = CiberarenaUITheme.COL_OK
			msg_res = "VICTORIA // Nodo rival neutralizado (%d vs %d)." % [hp_j, hp_i]
		elif ganador == "ia":
			etiqueta_res = "[ DERROTA ]"
			col_res = CiberarenaUITheme.COL_DANGER
			msg_res = "DERROTA // Tu nodo cayó ante la IA (%d vs %d)." % [hp_j, hp_i]
		else:
			msg_res = "EMPATE // Integridad final %d vs %d." % [hp_j, hp_i]

		if is_instance_valid(texto_badge_estado_duelo):
			texto_badge_estado_duelo.text = etiqueta_res
			texto_badge_estado_duelo.add_theme_color_override("font_color", col_res)
		CiberarenaUITheme.aplicar_badge(badge_estado_duelo, col_res, 0.14, 0.55, 5, 10, 3)
		CiberarenaUITheme.aplicar_panel_tarjeta(panel_resultado, col_res, 2, 10, 18, 12)
		if is_instance_valid(texto_resultado):
			texto_resultado.text = msg_res
			texto_resultado.add_theme_color_override("font_color", col_res)
		if is_instance_valid(boton_revancha):
			boton_revancha.grab_focus()
	else:
		if is_instance_valid(texto_badge_estado_duelo):
			texto_badge_estado_duelo.text = "[ EN CURSO ]"
			texto_badge_estado_duelo.add_theme_color_override("font_color", CiberarenaUITheme.COL_BRECHA)
		CiberarenaUITheme.aplicar_badge(badge_estado_duelo, CiberarenaUITheme.COL_BRECHA, 0.12, 0.42, 5, 10, 3)


func _unhandled_input(event: InputEvent) -> void:
	if _saliendo:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var kc: Key = (event as InputEventKey).keycode
		if kc == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_volver_a_brecha()
		elif not _motor.terminado:
			if kc == KEY_1:
				get_viewport().set_input_as_handled()
				_ejecutar_accion(BrechaReglas.ACCION_ATACAR)
			elif kc == KEY_2:
				get_viewport().set_input_as_handled()
				_ejecutar_accion(BrechaReglas.ACCION_DEFENDER)
			elif kc == KEY_3:
				get_viewport().set_input_as_handled()
				_ejecutar_accion(BrechaReglas.ACCION_ESCANEAR)


func _volver_a_brecha() -> void:
	if _saliendo:
		return
	_saliendo = true
	CiberarenaUITheme.reproducir_sfx(self, "tecleo", -10.0)
	for btn: Button in [boton_atacar, boton_defender, boton_escanear, boton_revancha, boton_volver_resultado, boton_volver]:
		if is_instance_valid(btn):
			btn.disabled = true
	CiberarenaSessionHelper.ir_a_escena(self, ESCENA_BRECHA)
