class_name ConsolaAnimada
extends RefCounted

const INTERVALO_MIN_TECLEO_MS: int = 110

var _vista_terminal: RichTextLabel = null
var _audio_tecleo: AudioStreamPlayer = null
var _audio_exito: AudioStreamPlayer = null
var _audio_error: AudioStreamPlayer = null
var _tween_activo: Tween = null
var _token_secuencia: int = 0
var _ejecutando: bool = false
var _ultimo_ms_tecleo: int = 0


func _init(
	vista: RichTextLabel,
	tecleo: AudioStreamPlayer = null,
	exito: AudioStreamPlayer = null,
	error: AudioStreamPlayer = null
) -> void:
	_vista_terminal = vista
	_audio_tecleo = tecleo
	_audio_exito = exito
	_audio_error = error


func esta_ejecutando() -> bool:
	return _ejecutando


func cancelar() -> void:
	_token_secuencia += 1
	if is_instance_valid(_tween_activo) and _tween_activo.is_running():
		_tween_activo.kill()
	_tween_activo = null
	_ejecutando = false


static func barra_progreso(porcentaje: int, ancho: int = 16) -> String:
	var pct: int = clampi(porcentaje, 0, 100)
	var w: int = clampi(ancho, 4, 32)
	var llenos: int = int(round(float(pct) * float(w) / 100.0))
	return "[%s%s] %3d%%" % ["#".repeat(llenos), ".".repeat(w - llenos), pct]


func reproducir_secuencia(pasos: Array[Dictionary], al_finalizar: Callable = Callable()) -> void:
	cancelar()
	if not is_instance_valid(_vista_terminal) or not _vista_terminal.is_inside_tree() or pasos.is_empty():
		if al_finalizar.is_valid():
			al_finalizar.call()
		return

	var token: int = _token_secuencia
	_ejecutando = true
	_tween_activo = _vista_terminal.create_tween()

	for paso: Dictionary in pasos:
		var retardo: float = clampf(float(paso.get("retardo", 0.09)), 0.0, 1.0)
		var texto_linea: String = str(paso.get("texto", ""))
		var tipo_audio: String = str(paso.get("audio", ""))
		if retardo > 0.0:
			_tween_activo.tween_interval(retardo)
		_tween_activo.tween_callback(_emitir_paso.bind(token, texto_linea, tipo_audio))

	_tween_activo.tween_callback(_finalizar_secuencia.bind(token, al_finalizar))


func _emitir_paso(token: int, texto_linea: String, tipo_audio: String) -> void:
	if token != _token_secuencia or not is_instance_valid(_vista_terminal) or not _vista_terminal.is_inside_tree():
		return
	if not texto_linea.is_empty():
		_vista_terminal.visible_characters = -1
		_vista_terminal.append_text(texto_linea)
		_vista_terminal.scroll_following = true
		_vista_terminal.scroll_to_line(maxi(0, _vista_terminal.get_line_count() - 1))
	_reproducir_audio(tipo_audio)


func _finalizar_secuencia(token: int, al_finalizar: Callable) -> void:
	if token != _token_secuencia:
		return
	_ejecutando = false
	_tween_activo = null
	if al_finalizar.is_valid():
		al_finalizar.call()


func _reproducir_audio(tipo: String) -> void:
	match tipo:
		"tecleo":
			var ahora_ms: int = Time.get_ticks_msec()
			if is_instance_valid(_audio_tecleo) and not _audio_tecleo.playing and (ahora_ms - _ultimo_ms_tecleo) >= INTERVALO_MIN_TECLEO_MS:
				_audio_tecleo.play()
				_ultimo_ms_tecleo = ahora_ms
		"exito":
			if is_instance_valid(_audio_exito):
				_audio_exito.play()
		"error":
			if is_instance_valid(_audio_error):
				_audio_error.play()
