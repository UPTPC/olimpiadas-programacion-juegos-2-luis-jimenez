extends Control

const ESCENA_ESCRITORIO: String = "res://scenes/escritorio_os.tscn"
const ShellLinuxScript: GDScript = preload("res://scripts/shell_linux.gd")
const HOST_DEFECTO: String = "elysium-s7-node01"
const HOME_DEFECTO: String = "/home/soporte"
const DURACION_FADE_ENTRADA: float = 0.24
const DURACION_FADE_SALIDA: float = 0.30

@onready var label_reloj: Label = %LabelReloj
@onready var label_fecha: Label = %LabelFecha
@onready var label_usuario: Label = %LabelUsuario
@onready var label_sesion_host: Label = %LabelSesionHost
@onready var boton_iniciar: Button = %BotonIniciarSesion
@onready var capa_transicion: ColorRect = %CapaTransicion
@onready var timer_reloj: Timer = %TimerReloj
@onready var patron_rejilla: Control = %PatronRejilla

var _dia_actual: int = 1
var _usuario_activo: String = "soporte"
var _transicion_en_curso: bool = false


func _ready() -> void:
	if get_tree() != null and get_tree().has_meta("dia_campana"):
		_dia_actual = maxi(1, int(get_tree().get_meta("dia_campana")))
	elif has_node("/root/GestorProgreso"):
		_dia_actual = maxi(1, int(GestorProgreso.dia_actual))

	_cargar_usuario_activo()
	_actualizar_reloj()

	if is_instance_valid(timer_reloj):
		timer_reloj.timeout.connect(_actualizar_reloj)
		timer_reloj.start()

	if is_instance_valid(patron_rejilla):
		patron_rejilla.draw.connect(_dibujar_rejilla)
		patron_rejilla.resized.connect(patron_rejilla.queue_redraw)
		patron_rejilla.queue_redraw()

	if is_instance_valid(boton_iniciar):
		boton_iniciar.pressed.connect(_iniciar_sesion)
		boton_iniciar.grab_focus()

	if is_instance_valid(capa_transicion):
		capa_transicion.visible = true
		capa_transicion.modulate.a = 1.0
		var tween: Tween = create_tween()
		tween.tween_property(capa_transicion, "modulate:a", 0.0, DURACION_FADE_ENTRADA).set_trans(Tween.TRANS_SINE)
		tween.finished.connect(func() -> void:
			if is_instance_valid(capa_transicion) and not _transicion_en_curso:
				capa_transicion.visible = false
		)


func _cargar_usuario_activo() -> void:
	var shell_temp: RefCounted = ShellLinuxScript.new("soporte", HOST_DEFECTO, HOME_DEFECTO)
	shell_temp.configurar_permisos_dia(_dia_actual)
	var usuario_prompt: String = str(shell_temp.usuario_actual).strip_edges()
	if not usuario_prompt.is_empty():
		_usuario_activo = usuario_prompt
	else:
		_usuario_activo = "soporte"

	if is_instance_valid(label_usuario):
		label_usuario.text = _usuario_activo
	if is_instance_valid(label_sesion_host):
		label_sesion_host.text = "%s@%s · Nivel 1" % [_usuario_activo, HOST_DEFECTO]


func _dibujar_rejilla() -> void:
	if not is_instance_valid(patron_rejilla):
		return
	var tam: Vector2 = patron_rejilla.size
	var paso: float = 44.0
	var color_linea: Color = Color(0.239, 0.682, 0.914, 0.04)
	var x: float = 0.0
	while x <= tam.x:
		patron_rejilla.draw_line(Vector2(x, 0.0), Vector2(x, tam.y), color_linea, 1.0)
		x += paso
	var y: float = 0.0
	while y <= tam.y:
		patron_rejilla.draw_line(Vector2(0.0, y), Vector2(tam.x, y), color_linea, 1.0)
		y += paso


func _actualizar_reloj() -> void:
	var hora_sistema: String = Time.get_time_string_from_system()
	var hora_corta: String = hora_sistema.substr(0, 5) if hora_sistema.length() >= 5 else "08:00"
	if is_instance_valid(label_reloj):
		label_reloj.text = hora_corta
	if is_instance_valid(label_fecha):
		label_fecha.text = "Día %d · Inducción · NODE-S7" % _dia_actual


func _unhandled_input(event: InputEvent) -> void:
	if _transicion_en_curso:
		return
	if event is InputEventKey:
		var ev_key: InputEventKey = event as InputEventKey
		if ev_key.pressed and not ev_key.echo:
			if ev_key.keycode == KEY_ENTER or ev_key.keycode == KEY_KP_ENTER or ev_key.keycode == KEY_SPACE:
				get_viewport().set_input_as_handled()
				_iniciar_sesion()


func _iniciar_sesion() -> void:
	if _transicion_en_curso:
		return
	_transicion_en_curso = true

	if is_instance_valid(boton_iniciar):
		boton_iniciar.disabled = true

	if is_instance_valid(capa_transicion):
		capa_transicion.visible = true
		var tween: Tween = create_tween()
		tween.tween_property(capa_transicion, "modulate:a", 1.0, DURACION_FADE_SALIDA).set_trans(Tween.TRANS_SINE)
		await tween.finished

	if has_node("/root/GestorProgreso"):
		GestorProgreso.establecer_dia(_dia_actual)
	if get_tree() != null:
		get_tree().set_meta("dia_campana", _dia_actual)
		get_tree().change_scene_to_file(ESCENA_ESCRITORIO)
