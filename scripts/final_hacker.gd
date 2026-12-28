extends Control

enum Fase { INTRO, EMISION, REVELACION }

const ESCENA_CREDITOS: String = "res://scenes/creditos.tscn"
const COMANDO_MANIFIESTO: String = "EMITIR_MANIFIESTO"
const PEERS_OBJETIVO_FINAL: int = 18402

const LINEAS_INTRO: Array[Dictionary] = [
	{
		"texto": "[ CANAL P2P ESTABLECIDO ]",
		"color": "#00e676",
		"pausa": 0.45,
		"vel": 0.022
	},
	{
		"texto": "> Rompiendo bloqueo de contención NODE-S7... [ OK ]",
		"color": "#18ffff",
		"pausa": 0.35,
		"vel": 0.014
	},
	{
		"texto": "> Aislamiento de telemetría Elysium OS... [ BYPASSED ]",
		"color": "#00b0ff",
		"pausa": 0.35,
		"vel": 0.014
	},
	{
		"texto": "> Desempaquetando manifiesto de control mental... [ LISTO ]",
		"color": "#00e676",
		"pausa": 0.35,
		"vel": 0.014
	},
	{
		"texto": "> Firma verificada: m_valdez // ALFA-6",
		"color": "#18ffff",
		"pausa": 0.35,
		"vel": 0.016
	},
	{
		"texto": "> Preparando enrutamiento por nodos espejo P2P...",
		"color": "#00e676",
		"pausa": 0.75,
		"vel": 0.016
	}
]

const INFO_NODOS: Dictionary = {
	"eu": {
		"nombre": "EU-04",
		"etiqueta_ok": "[1] EU-04 :: OK",
		"peers": 5420,
		"progreso": 33.0,
		"hash": "9f4c...a81d",
		"region": "Europa Central"
	},
	"as": {
		"nombre": "AS-12",
		"etiqueta_ok": "[2] AS-12 :: OK",
		"peers": 6190,
		"progreso": 33.0,
		"hash": "3b7e...e204",
		"region": "Asia-Pacífico"
	},
	"am": {
		"nombre": "AM-09",
		"etiqueta_ok": "[3] AM-09 :: OK",
		"peers": 6792,
		"progreso": 34.0,
		"hash": "c12a...f908",
		"region": "América"
	}
}

@onready var capa_atmosfera: Control = %CapaAtmosfera
@onready var label_badge_der: Label = %LabelBadgeDer
@onready var etiqueta_titulo: Label = %EtiquetaTitulo
@onready var etiqueta_subtitulo: Label = %EtiquetaSubtitulo
@onready var etiqueta_fase_badge: Label = %EtiquetaFaseBadge

@onready var panel_intro: PanelContainer = %PanelIntro
@onready var texto_intro: RichTextLabel = %TextoIntro

@onready var panel_emision: VBoxContainer = %PanelEmision
@onready var etiqueta_peers: Label = %EtiquetaPeers
@onready var barra_progreso: ProgressBar = %BarraProgreso
@onready var etiqueta_progreso: Label = %EtiquetaProgreso
@onready var btn_nodo_eu: Button = %BtnNodoEU
@onready var btn_nodo_as: Button = %BtnNodoAS
@onready var btn_nodo_am: Button = %BtnNodoAM
@onready var log_emision: RichTextLabel = %LogEmision
@onready var input_comando: LineEdit = %InputComando
@onready var btn_ejecutar_cmd: Button = %BtnEjecutarCmd

@onready var panel_revelacion: HBoxContainer = %PanelRevelacion
@onready var imagen_red_p2p: TextureRect = %ImagenRedP2P
@onready var texto_epilogo: RichTextLabel = %TextoEpilogo
@onready var etiqueta_stats_final: Label = %EtiquetaStatsFinal

@onready var boton_saltar: Button = %BotonSaltar
@onready var boton_continuar: Button = %BotonContinuar
@onready var etiqueta_ayuda: Label = %EtiquetaAyuda
@onready var capa_transicion: ColorRect = %CapaTransicion

var fase_actual: Fase = Fase.INTRO
var _secuencia_id: int = 0
var _transicion_en_curso: bool = false
var _nodos_activos: Dictionary = {"eu": false, "as": false, "am": false}
var _peers_actuales: int = 0
var _peers_objetivo: int = 0
var _progreso_objetivo: float = 0.0
var _tiempo_anim: float = 0.0
var _paquetes_bg: Array[Dictionary] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_inicializar_paquetes_fondo()

	if is_instance_valid(capa_atmosfera):
		capa_atmosfera.draw.connect(_dibujar_atmosfera)

	boton_saltar.pressed.connect(_saltar_a_revelacion)
	boton_continuar.pressed.connect(_continuar_a_creditos)

	btn_nodo_eu.pressed.connect(func() -> void: _activar_nodo("eu"))
	btn_nodo_as.pressed.connect(func() -> void: _activar_nodo("as"))
	btn_nodo_am.pressed.connect(func() -> void: _activar_nodo("am"))

	input_comando.text_submitted.connect(_on_comando_enviado)
	btn_ejecutar_cmd.pressed.connect(func() -> void: _on_comando_enviado(input_comando.text))

	# Fade-in inicial suave
	if is_instance_valid(capa_transicion):
		capa_transicion.visible = true
		capa_transicion.modulate.a = 1.0
		var tween_in: Tween = create_tween()
		tween_in.tween_property(capa_transicion, "modulate:a", 0.0, 0.35).set_trans(Tween.TRANS_SINE)

	_iniciar_fase_intro()


func _process(delta: float) -> void:
	_tiempo_anim += delta

	# Pulso sutil del indicador de señal en el badge superior derecho
	if is_instance_valid(label_badge_der):
		var pulso: float = 0.78 + 0.22 * sin(_tiempo_anim * 3.8)
		label_badge_der.modulate.a = pulso

	# Actualiza partículas lineales de transmisión en el fondo
	var ancho: float = maxf(size.x, 1152.0)
	var alto: float = maxf(size.y, 648.0)
	for i in range(_paquetes_bg.size()):
		var p: Dictionary = _paquetes_bg[i]
		p["x"] = float(p["x"]) + float(p["vel"]) * delta
		if float(p["x"]) > ancho + 60.0:
			p["x"] = -float(p["largo"]) - _rng.randf_range(20.0, 140.0)
			p["y"] = _rng.randf_range(20.0, alto - 20.0)
		_paquetes_bg[i] = p

	if is_instance_valid(capa_atmosfera):
		capa_atmosfera.queue_redraw()

	# Suavizado dinámico del contador de peers en fase de emisión
	if fase_actual == Fase.EMISION and is_instance_valid(etiqueta_peers):
		if _peers_actuales < _peers_objetivo:
			var paso: int = maxi(1, int((_peers_objetivo - _peers_actuales) * delta * 6.0))
			_peers_actuales = mini(_peers_objetivo, _peers_actuales + paso)
		var jitter: int = 0
		if _peers_actuales > 0 and _peers_actuales < PEERS_OBJETIVO_FINAL:
			jitter = int(sin(_tiempo_anim * 9.0) * 7.0)
		var mostrar: int = maxi(0, _peers_actuales + jitter)
		etiqueta_peers.text = "PEERS CONECTADOS: %s" % _formatear_entero(mostrar)


func _unhandled_input(event: InputEvent) -> void:
	if _transicion_en_curso:
		return
	if not (event is InputEventKey and event.pressed and not event.echo):
		return

	var tecla: InputEventKey = event as InputEventKey
	match fase_actual:
		Fase.REVELACION:
			if tecla.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
				get_viewport().set_input_as_handled()
				_continuar_a_creditos()
		Fase.EMISION:
			if input_comando.has_focus():
				return
			match tecla.keycode:
				KEY_1, KEY_KP_1:
					get_viewport().set_input_as_handled()
					_activar_nodo("eu")
				KEY_2, KEY_KP_2:
					get_viewport().set_input_as_handled()
					_activar_nodo("as")
				KEY_3, KEY_KP_3:
					get_viewport().set_input_as_handled()
					_activar_nodo("am")


func _inicializar_paquetes_fondo() -> void:
	_paquetes_bg.clear()
	for _i in range(18):
		_paquetes_bg.append({
			"x": _rng.randf_range(0.0, 1152.0),
			"y": _rng.randf_range(16.0, 632.0),
			"largo": _rng.randf_range(28.0, 96.0),
			"vel": _rng.randf_range(45.0, 145.0),
			"alpha": _rng.randf_range(0.05, 0.14),
			"cyan": _rng.randf() > 0.5
		})


func _dibujar_atmosfera() -> void:
	var w: float = capa_atmosfera.size.x
	var h: float = capa_atmosfera.size.y

	# Scanlines sutiles sobre el fondo #040a08
	var color_scan: Color = Color(0.0, 0.9, 0.46, 0.028)
	var y: float = 0.0
	while y < h:
		capa_atmosfera.draw_line(Vector2(0.0, y), Vector2(w, y), color_scan, 1.0)
		y += 4.0

	# Ráfagas sutiles de paquetes en tránsito
	for p in _paquetes_bg:
		var px: float = float(p["x"])
		var py: float = float(p["y"])
		var largo: float = float(p["largo"])
		var alpha: float = float(p["alpha"])
		var col: Color = Color(0.094, 1.0, 1.0, alpha) if bool(p["cyan"]) else Color(0.0, 0.9, 0.46, alpha)
		capa_atmosfera.draw_line(Vector2(px, py), Vector2(px + largo, py), col, 1.4)
		capa_atmosfera.draw_circle(Vector2(px + largo, py), 1.8, Color(col.r, col.g, col.b, minf(alpha * 2.2, 0.45)))


func _iniciar_fase_intro() -> void:
	_secuencia_id += 1
	var token: int = _secuencia_id
	fase_actual = Fase.INTRO

	panel_intro.visible = true
	panel_emision.visible = false
	panel_revelacion.visible = false
	boton_saltar.visible = true
	boton_continuar.visible = false

	etiqueta_titulo.text = "PROTOCOLO DE LIBERACIÓN // CANAL P2P"
	etiqueta_subtitulo.text = "FASE 1/3 · Ruptura de contención NODE-S7 y preparación del manifiesto..."
	etiqueta_fase_badge.text = "[ ENLACE ACTIVO ]"
	etiqueta_ayuda.text = "Puedes omitir la secuencia en cualquier momento con [ SALTAR ]"

	texto_intro.clear()
	var acumulado: String = ""

	for item in LINEAS_INTRO:
		if token != _secuencia_id:
			return
		var linea: String = str(item["texto"])
		var color_hex: String = str(item["color"])
		var pausa: float = float(item["pausa"])
		var vel: float = float(item["vel"])

		var parcial: String = ""
		for c_idx in range(linea.length()):
			if token != _secuencia_id:
				return
			parcial += linea[c_idx]
			texto_intro.clear()
			texto_intro.append_text(acumulado + "[color=%s]%s[/color][color=#18ffff]▌[/color]" % [color_hex, parcial])
			await get_tree().create_timer(vel).timeout

		acumulado += "[color=%s]%s[/color]\n" % [color_hex, linea]
		texto_intro.clear()
		texto_intro.append_text(acumulado)
		await get_tree().create_timer(pausa).timeout

	if token != _secuencia_id:
		return
	_iniciar_fase_emision()


func _iniciar_fase_emision() -> void:
	_secuencia_id += 1
	fase_actual = Fase.EMISION

	panel_intro.visible = false
	panel_emision.visible = true
	panel_revelacion.visible = false
	boton_saltar.visible = true
	boton_continuar.visible = false

	etiqueta_titulo.text = "DIFUSIÓN DEL MANIFIESTO // NODOS ESPEJO P2P"
	etiqueta_subtitulo.text = "FASE 2/3 · Activa los 3 nodos espejo o ejecuta EMITIR_MANIFIESTO."
	etiqueta_fase_badge.text = "[ ESPERANDO EMISIÓN ]"
	etiqueta_ayuda.text = "Atajos: teclas 1 · 2 · 3  |  Comando rápido: EMITIR_MANIFIESTO  |  [ SALTAR ]"

	_nodos_activos = {"eu": false, "as": false, "am": false}
	_peers_actuales = 0
	_peers_objetivo = 0
	_progreso_objetivo = 0.0
	barra_progreso.value = 0.0
	etiqueta_peers.text = "PEERS CONECTADOS: 0"
	etiqueta_progreso.text = "DIFUSIÓN: 0%"

	btn_nodo_eu.disabled = false
	btn_nodo_as.disabled = false
	btn_nodo_am.disabled = false
	btn_nodo_eu.text = "[1] Enrutar Nodo EU-04"
	btn_nodo_as.text = "[2] Enrutar Nodo AS-12"
	btn_nodo_am.text = "[3] Emitir a Red AM-09"
	input_comando.text = ""
	input_comando.editable = true

	log_emision.clear()
	_log_bb("[color=#00e676][ SISTEMA ][/color] [color=#b8e6c8]Manifiesto de reescritura de conciencia listo para distribución P2P.[/color]")
	_log_bb("[color=#00b0ff][ RUTA ][/color] [color=#b8e6c8]Selecciona los 3 nodos espejo (EU-04, AS-12, AM-09) o escribe [b]EMITIR_MANIFIESTO[/b].[/color]")


func _on_comando_enviado(texto_crudo: String) -> void:
	if fase_actual != Fase.EMISION or _transicion_en_curso:
		return
	var cmd: String = texto_crudo.strip_edges().to_upper()
	input_comando.text = ""
	if cmd.is_empty():
		return

	_log_bb("[color=#18ffff]alfa6@p2p:~$[/color] %s" % cmd)

	if cmd == COMANDO_MANIFIESTO:
		_log_bb("[color=#00e676][ OVERRIDE ][/color] [color=#18ffff]Autorización global aceptada. Activando nodos espejo en cascada...[/color]")
		_emitir_todos_en_cascada()
	elif cmd in ["EU-04", "EU", "1"]:
		_activar_nodo("eu")
	elif cmd in ["AS-12", "AS", "2"]:
		_activar_nodo("as")
	elif cmd in ["AM-09", "AM", "3"]:
		_activar_nodo("am")
	else:
		_log_bb("[color=#ffab40][ AVISO ][/color] Comando no reconocido. Usa [b]EMITIR_MANIFIESTO[/b] o los botones [1] [2] [3].")


func _emitir_todos_en_cascada() -> void:
	var token: int = _secuencia_id
	input_comando.editable = false
	for clave in ["eu", "as", "am"]:
		if token != _secuencia_id or fase_actual != Fase.EMISION:
			return
		if not bool(_nodos_activos.get(clave, false)):
			_activar_nodo(clave)
			await get_tree().create_timer(0.28).timeout


func _activar_nodo(clave: String) -> void:
	if fase_actual != Fase.EMISION or _transicion_en_curso:
		return
	if bool(_nodos_activos.get(clave, true)):
		return
	if not INFO_NODOS.has(clave):
		return

	_nodos_activos[clave] = true
	var info: Dictionary = INFO_NODOS[clave]
	var nombre: String = str(info["nombre"])
	var peers_add: int = int(info["peers"])
	var prog_add: float = float(info["progreso"])
	var hash_corto: String = str(info["hash"])
	var region: String = str(info["region"])

	var btn: Button = _obtener_boton_nodo(clave)
	if is_instance_valid(btn):
		btn.disabled = true
		btn.text = str(info["etiqueta_ok"])

	_peers_objetivo = mini(PEERS_OBJETIVO_FINAL, _peers_objetivo + peers_add)
	_progreso_objetivo = minf(100.0, _progreso_objetivo + prog_add)

	var tween_barra: Tween = create_tween()
	tween_barra.tween_property(barra_progreso, "value", _progreso_objetivo, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	etiqueta_progreso.text = "DIFUSIÓN: %d%%" % int(round(_progreso_objetivo))
	etiqueta_fase_badge.text = "[ EMITIENDO %d%% ]" % int(round(_progreso_objetivo))

	_log_bb("[color=#00e676][ OK ][/color] Nodo [color=#18ffff]%s[/color] (%s) enlazado · +%s peers · SHA256:%s" % [
		nombre, region, _formatear_entero(peers_add), hash_corto
	])

	if bool(_nodos_activos["eu"]) and bool(_nodos_activos["as"]) and bool(_nodos_activos["am"]):
		_finalizar_emision()


func _finalizar_emision() -> void:
	var token: int = _secuencia_id
	input_comando.editable = false
	_peers_objetivo = PEERS_OBJETIVO_FINAL
	_peers_actuales = PEERS_OBJETIVO_FINAL
	etiqueta_peers.text = "PEERS CONECTADOS: %s" % _formatear_entero(PEERS_OBJETIVO_FINAL)
	etiqueta_progreso.text = "DIFUSIÓN: 100%"
	etiqueta_fase_badge.text = "[ DIFUSIÓN COMPLETA ]"

	_log_bb("[color=#18ffff][ BROADCAST ][/color] [b][color=#00e676]100% de paquetes propagados en la malla P2P global.[/color][/b]")
	_log_bb("[color=#00b0ff][ ALERTA ][/color] Contención NODE-S7 colapsada. Iniciando revelación de red...")

	await get_tree().create_timer(0.85).timeout
	if token != _secuencia_id:
		return

	# Breve destello dramático antes de revelar el mapa SVG y epílogo
	if is_instance_valid(capa_transicion):
		var tween_flash: Tween = create_tween()
		tween_flash.tween_property(capa_transicion, "modulate:a", 0.72, 0.09)
		tween_flash.tween_property(capa_transicion, "modulate:a", 0.0, 0.28).set_trans(Tween.TRANS_SINE)

	_mostrar_fase_revelacion()


func _saltar_a_revelacion() -> void:
	if _transicion_en_curso or fase_actual == Fase.REVELACION:
		return
	_mostrar_fase_revelacion()


func _mostrar_fase_revelacion() -> void:
	_secuencia_id += 1
	fase_actual = Fase.REVELACION

	panel_intro.visible = false
	panel_emision.visible = false
	panel_revelacion.visible = true
	boton_saltar.visible = false
	boton_continuar.visible = true

	etiqueta_titulo.text = "RED P2P GLOBAL // LIBERACIÓN CONFIRMADA"
	etiqueta_subtitulo.text = "FASE 3/3 · El manifiesto de Proyecto Quimera ya no puede ser detenido."
	etiqueta_fase_badge.text = "[ ALFA-6 :: LIBRE ]"
	etiqueta_ayuda.text = "ENTER / SPACE · Continuar a los créditos finales"

	etiqueta_stats_final.text = "PEERS: %s   |   PAQUETES: 100%%   |   ESTADO: LIBERADO" % _formatear_entero(PEERS_OBJETIVO_FINAL)

	texto_epilogo.clear()
	texto_epilogo.append_text("""[color=#00e676][b][ CANAL P2P ESTABLECIDO ][/b][/color]

[color=#18ffff][INTRUSO]: Vi lo que hiciste. No dejaré que te pudras ahí adentro. Estoy manipulando las cerraduras. Nos vemos afuera.[/color]

[color=#ff5252][b][ CONEXIÓN PERDIDA ][/b][/color]

[color=#b8e6c8]El manifiesto de reescritura de conciencia de Proyecto Quimera fue replicado en miles de nodos espejo alrededor del mundo.[/color]

[color=#8ee6bd]Ningún servidor central puede borrar la verdad una vez distribuida. La red ahora pertenece a todos.[/color]

[color=#00b0ff]Firma de transmisión:[/color] [color=#18ffff][b]m_valdez (ALFA-6)[/b][/color]
[color=#00b0ff]Bloqueo NODE-S7:[/color] [color=#00e676]ANULADO[/color]""")

	# Animación sutil de entrada para el SVG de la red P2P
	if is_instance_valid(imagen_red_p2p):
		imagen_red_p2p.modulate.a = 0.0
		var tween_svg: Tween = create_tween()
		tween_svg.tween_property(imagen_red_p2p, "modulate:a", 1.0, 0.55).set_trans(Tween.TRANS_SINE)

	boton_continuar.grab_focus()


func _continuar_a_creditos() -> void:
	if _transicion_en_curso:
		return
	_transicion_en_curso = true
	boton_continuar.disabled = true

	if is_instance_valid(capa_transicion):
		var tween_out: Tween = create_tween()
		tween_out.tween_property(capa_transicion, "modulate:a", 1.0, 0.3).set_trans(Tween.TRANS_SINE)
		await tween_out.finished

	get_tree().set_meta("creditos_tipo_final", "hacker")
	get_tree().change_scene_to_file(ESCENA_CREDITOS)


func _obtener_boton_nodo(clave: String) -> Button:
	match clave:
		"eu":
			return btn_nodo_eu
		"as":
			return btn_nodo_as
		"am":
			return btn_nodo_am
		_:
			return null


func _log_bb(linea: String) -> void:
	if is_instance_valid(log_emision):
		log_emision.append_text(linea + "\n")


func _formatear_entero(valor: int) -> String:
	var s: String = str(absi(valor))
	var out: String = ""
	var contador: int = 0
	for i in range(s.length() - 1, -1, -1):
		if contador > 0 and contador % 3 == 0:
			out = "," + out
		out = s[i] + out
		contador += 1
	return "-" + out if valor < 0 else out
