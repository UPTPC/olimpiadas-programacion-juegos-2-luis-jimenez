extends Control

const CiberarenaUITheme = preload("res://scripts/ciberarena_ui_theme.gd")
const CiberarenaSessionHelper = preload("res://scripts/ciberarena_session_helper.gd")

@onready var fondo: ColorRect = %Fondo
@onready var badge_estado: PanelContainer = %BadgeEstado
@onready var panel_ficha: PanelContainer = %PanelFicha
@onready var panel_reglas: PanelContainer = %PanelReglas
@onready var boton_iniciar: Button = %BotonIniciarDuelo
@onready var boton_volver: Button = %BotonVolver

const ESCENA_CIBERARENA: String = CiberarenaSessionHelper.ESCENA_CIBERARENA
const ESCENA_DUELO: String = CiberarenaSessionHelper.ESCENA_BRECHA_DUELO

var _saliendo: bool = false


func _ready() -> void:
	if is_instance_valid(boton_iniciar):
		boton_iniciar.pressed.connect(_navegar_a.bind(ESCENA_DUELO))
		boton_iniciar.mouse_entered.connect(_reproducir_hover)
	if is_instance_valid(boton_volver):
		boton_volver.pressed.connect(_navegar_a.bind(ESCENA_CIBERARENA))
		boton_volver.mouse_entered.connect(_reproducir_hover)
	_aplicar_estilo_visual()
	if is_instance_valid(boton_iniciar):
		boton_iniciar.grab_focus()


func _reproducir_hover() -> void:
	CiberarenaUITheme.reproducir_sfx(self, "tecleo", -18.0)


func _aplicar_estilo_visual() -> void:
	CiberarenaUITheme.aplicar_fondo_elysium(fondo, CiberarenaUITheme.COL_BRECHA, 0.09)
	CiberarenaUITheme.aplicar_badge(badge_estado, CiberarenaUITheme.COL_BRECHA, 0.12, 0.42, 6, 12, 4)
	CiberarenaUITheme.aplicar_panel_tarjeta(panel_ficha, CiberarenaUITheme.COL_BRECHA_SOFT, 1, 10, 22, 16)
	CiberarenaUITheme.aplicar_panel_tarjeta(panel_reglas, CiberarenaUITheme.COL_SLATE, 1, 10, 22, 16)

	CiberarenaUITheme.aplicar_boton_primario(
		boton_iniciar,
		CiberarenaUITheme.COL_BRECHA,
		CiberarenaUITheme.COL_BRECHA_HOVER,
		CiberarenaUITheme.COL_BRECHA_PRESSED,
		CiberarenaUITheme.COL_BG_BOTTOM,
		18,
		11
	)
	CiberarenaUITheme.aplicar_boton_secundario(
		boton_volver,
		CiberarenaUITheme.COL_SLATE,
		CiberarenaUITheme.COL_BRECHA,
		CiberarenaUITheme.COL_TEXT,
		Color("ffffff"),
		18,
		10
	)


func _unhandled_input(event: InputEvent) -> void:
	if _saliendo:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_navegar_a(ESCENA_CIBERARENA)


func _navegar_a(ruta_escena: String) -> void:
	if _saliendo:
		return
	_saliendo = true
	CiberarenaUITheme.reproducir_sfx(self, "tecleo", -10.0)
	for btn: Button in [boton_iniciar, boton_volver]:
		if is_instance_valid(btn):
			btn.disabled = true
	CiberarenaSessionHelper.ir_a_escena(self, ruta_escena)
