extends Node

const RUTA_MUSICA_MENU: String = "res://assets/audio/sfx/musica_menu.wav"
const RUTA_MUSICA_TERMINAL: String = "res://assets/audio/sfx/musica_terminal.wav"

var musica_menu: AudioStream = null
var musica_terminal: AudioStream = null
var reproductor: AudioStreamPlayer
var pista_actual: String = ""
var tween_musica: Tween = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	reproductor = AudioStreamPlayer.new()
	reproductor.bus = &"Music"
	reproductor.volume_db = 0.0
	add_child(reproductor)
	musica_menu = load(RUTA_MUSICA_MENU)
	musica_terminal = load(RUTA_MUSICA_TERMINAL)

func reproducir_musica(pista: String) -> void:
	var nuevo_stream: AudioStream = null
	match pista:
		"menu":
			if musica_menu == null:
				musica_menu = load(RUTA_MUSICA_MENU)
			nuevo_stream = musica_menu
		"terminal":
			if musica_terminal == null:
				musica_terminal = load(RUTA_MUSICA_TERMINAL)
			nuevo_stream = musica_terminal
		_:
			return

	if nuevo_stream == null:
		return

	if is_instance_valid(tween_musica) and tween_musica.is_running():
		tween_musica.kill()

	# Si la misma pista ya está sonando, asegurar que su volumen suba a 0.0 dB
	if pista == pista_actual and reproductor.playing and reproductor.stream == nuevo_stream:
		if reproductor.volume_db < -0.5:
			tween_musica = create_tween()
			tween_musica.tween_property(reproductor, "volume_db", 0.0, 0.5).set_trans(Tween.TRANS_SINE)
		return

	pista_actual = pista

	if reproductor.playing:
		tween_musica = create_tween()
		tween_musica.tween_property(reproductor, "volume_db", -80.0, 0.5).set_trans(Tween.TRANS_SINE)
		await tween_musica.finished
		if pista_actual != pista:
			return

	reproductor.stream = nuevo_stream
	reproductor.volume_db = -80.0
	reproductor.play()

	tween_musica = create_tween()
	tween_musica.tween_property(reproductor, "volume_db", 0.0, 0.5).set_trans(Tween.TRANS_SINE)
