extends Control

const LigaTelemetriaScript = preload("res://scripts/liga_telemetria.gd")
const ESCENA_LIGA: String = "res://scenes/liga_sector7.tscn"
const OLEADA_ID_DEFAULT: String = "ctf_forense_01"

# Paleta Elysium OS // Sector Siete (autónoma, sin dependencias externas).
const COL_PANEL_BG: Color = Color(0.106, 0.129, 0.165, 0.96)
const COL_BARRA_BG: Color = Color(0.078, 0.102, 0.133, 0.95)
const COL_SURFACE_SEC: Color = Color(0.086, 0.106, 0.133, 0.96)
const COL_HOVER_SEC: Color = Color(0.118, 0.161, 0.220, 1.0)
const COL_BORDE_SEC: Color = Color(0.188, 0.212, 0.239, 1.0)
const COL_BORDE_ACENTO: Color = Color(0.239, 0.682, 0.914, 0.38)
const COL_ACENTO: Color = Color(0.239, 0.682, 0.914, 1.0)
const COL_ACENTO_HOVER: Color = Color(0.345, 0.753, 0.961, 1.0)
const COL_AMBAR: Color = Color(0.92, 0.67, 0.28, 1.0)
const COL_VERDE: Color = Color(0.32, 0.82, 0.54, 1.0)
const COL_ROJO: Color = Color(0.95, 0.42, 0.40, 1.0)
const COL_TEXTO_PRI: Color = Color(0.902, 0.929, 0.953, 1.0)
const COL_TEXTO_SEC: Color = Color(0.545, 0.580, 0.620, 1.0)
const COL_TEXTO_OSCURO: Color = Color(0.051, 0.067, 0.090, 1.0)

# Evidencia CTF de referencia por oleada (aislada de la campaña principal).
const EVIDENCIA_POR_OLEADA: Dictionary = {
	"ctf_forense_01": {
		"evidencia": "CABECERA CAPTURADA (pkt_042.raw):\n  X-Sector7-Trace: Uzd7Zm9yZW5zZV9zN18wMX0=\n  X-Encoding: Base64\n  X-Format: S7{...}",
		"pista": "Decodifica el valor de X-Sector7-Trace (Base64) para obtener la bandera.",
		"bandera_esperada": "S7{forense_s7_01}",
	},
	"scada_red_01": {
		"evidencia": "REGISTRO SCADA:\n  [WARN] Pulso remoto desde 10.7.42.9 -> PLC-02\n  [HINT] Formato requerido: S7{...}",
		"pista": "Oleada histórica de referencia. Introduce una bandera válida S7{...}.",
		"bandera_esperada": "",
	},
}

@onready var barra_superior: PanelContainer = %BarraSuperior
@onready var etiqueta_titulo_sup: Label = %EtiquetaTituloSup
@onready var etiqueta_sesion_sup: Label = %EtiquetaSesionSup
@onready var etiqueta_cronometro: Label = %EtiquetaCronometro
@onready var etiqueta_reintentos: Label = %EtiquetaReintentos
@onready var panel_evidencia: PanelContainer = %PanelEvidencia
@onready var titulo_oleada: Label = %TituloOleada
@onready var texto_evidencia: Label = %TextoEvidencia
@onready var texto_pista: Label = %TextoPista
@onready var lista_checks: VBoxContainer = %ListaChecks
@onready var panel_envio: PanelContainer = %PanelEnvio
@onready var etiqueta_nonce: Label = %EtiquetaNonce
@onready var input_bandera: LineEdit = %InputBandera
@onready var boton_validar: Button = %BotonValidar
@onready var boton_enviar: Button = %BotonEnviar
@onready var etiqueta_estado: Label = %EtiquetaEstado
@onready var barra_inferior: PanelContainer = %BarraInferior
@onready var boton_volver: Button = %BotonVolver

var _oleada_id: String = OLEADA_ID_DEFAULT
var _oleada: Dictionary = {}
var _checks_ordenados: Array[Dictionary] = []
var _checks_completados: Array[String] = []
var _tiempo_seg: float = 0.0
var _reintentos: int = 0
var _cronometro_activo: bool = true
var _attempt_nonce: String = ""
var _bandera_validada: String = ""
var _enviando: bool = false
var _saliendo: bool = false
var _flag_regex: RegEx = RegEx.new()


func _ready() -> void:
	_flag_regex.compile("^S7\\{[A-Za-z0-9_-]{4,64}\\}$")
	_resolver_oleada_objetivo()
	_checks_ordenados = LigaTelemetriaScript.obtener_checks_ordenados(_oleada)

	if is_instance_valid(boton_validar):
		boton_validar.pressed.connect(_on_validar_bandera_pressed)
	if is_instance_valid(boton_enviar):
		boton_enviar.pressed.connect(_on_enviar_resultado_pressed)
	if is_instance_valid(boton_volver):
		boton_volver.pressed.connect(_on_volver_pressed)
	if is_instance_valid(input_bandera):
		input_bandera.text_submitted.connect(func(_t: String) -> void: _on_validar_bandera_pressed())

	_conectar_api_signals()
	_aplicar_estilo()
	_poblar_ui()
	_iniciar_intento_remoto_si_corresponde()


func _exit_tree() -> void:
	_desconectar_api_signals()


func _process(delta: float) -> void:
	if not _cronometro_activo:
		return
	_tiempo_seg += delta
	_actualizar_cronometro()


func _obtener_api_client() -> Node:
	return get_node_or_null("/root/ApiClient")


func _conectar_api_signals() -> void:
	var api: Node = _obtener_api_client()
	if not is_instance_valid(api):
		return
	if api.has_signal("liga_attempt_started") and not api.is_connected("liga_attempt_started", _on_liga_attempt_started):
		api.connect("liga_attempt_started", _on_liga_attempt_started)
	if api.has_signal("liga_submission_accepted") and not api.is_connected("liga_submission_accepted", _on_liga_submission_accepted):
		api.connect("liga_submission_accepted", _on_liga_submission_accepted)
	if api.has_signal("request_failed") and not api.is_connected("request_failed", _on_api_request_failed):
		api.connect("request_failed", _on_api_request_failed)


func _desconectar_api_signals() -> void:
	var api: Node = _obtener_api_client()
	if not is_instance_valid(api):
		return
	if api.has_signal("liga_attempt_started") and api.is_connected("liga_attempt_started", _on_liga_attempt_started):
		api.disconnect("liga_attempt_started", _on_liga_attempt_started)
	if api.has_signal("liga_submission_accepted") and api.is_connected("liga_submission_accepted", _on_liga_submission_accepted):
		api.disconnect("liga_submission_accepted", _on_liga_submission_accepted)
	if api.has_signal("request_failed") and api.is_connected("request_failed", _on_api_request_failed):
		api.disconnect("request_failed", _on_api_request_failed)


func _resolver_oleada_objetivo() -> void:
	var solicitado: String = ""
	if get_tree().has_meta("liga_oleada_id"):
		solicitado = str(get_tree().get_meta("liga_oleada_id")).strip_edges()
	var oleadas: Array[Dictionary] = LigaTelemetriaScript.cargar_oleadas()
	if not solicitado.is_empty():
		for item: Dictionary in oleadas:
			if str(item.get("id", "")).strip_edges() == solicitado:
				_oleada = item
				_oleada_id = solicitado
				return
	for item: Dictionary in oleadas:
		var estado: Dictionary = LigaTelemetriaScript.evaluar_estado_ventana(item)
		if bool(estado.get("activa", false)):
			_oleada = item
			_oleada_id = str(item.get("id", OLEADA_ID_DEFAULT)).strip_edges()
			return
	if not oleadas.is_empty():
		_oleada = oleadas[0]
		_oleada_id = str(_oleada.get("id", OLEADA_ID_DEFAULT)).strip_edges()
	else:
		_oleada = {}
		_oleada_id = OLEADA_ID_DEFAULT


func _iniciar_intento_remoto_si_corresponde() -> void:
	var api: Node = _obtener_api_client()
	if is_instance_valid(api) and api.has_method("is_authenticated") and bool(api.call("is_authenticated")):
		if is_instance_valid(etiqueta_sesion_sup):
			etiqueta_sesion_sup.text = "[ ONLINE ]"
			etiqueta_sesion_sup.add_theme_color_override("font_color", COL_VERDE)
		if is_instance_valid(etiqueta_nonce):
			etiqueta_nonce.text = "NONCE: solicitando a /api/liga/start..."
		if api.has_method("start_liga_attempt"):
			api.call("start_liga_attempt", _oleada_id)
	else:
		if is_instance_valid(etiqueta_sesion_sup):
			etiqueta_sesion_sup.text = "[ MODO LOCAL ]"
			etiqueta_sesion_sup.add_theme_color_override("font_color", COL_AMBAR)
		if is_instance_valid(etiqueta_nonce):
			etiqueta_nonce.text = "NONCE: sin sesión (el intento se guardará en local)"


func _crear_stylebox(bg: Color, border: Color, borde_px: int = 1, radio: int = 6, pad_x: int = 16, pad_y: int = 12) -> StyleBoxFlat:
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


func _aplicar_estilo() -> void:
	if is_instance_valid(barra_superior):
		var sb_sup: StyleBoxFlat = _crear_stylebox(COL_BARRA_BG, COL_BORDE_ACENTO, 0, 0, 20, 8)
		sb_sup.border_width_bottom = 1
		barra_superior.add_theme_stylebox_override("panel", sb_sup)
	if is_instance_valid(panel_evidencia):
		panel_evidencia.add_theme_stylebox_override("panel", _crear_stylebox(COL_PANEL_BG, COL_BORDE_ACENTO, 1, 10, 22, 18))
	if is_instance_valid(panel_envio):
		panel_envio.add_theme_stylebox_override("panel", _crear_stylebox(COL_PANEL_BG, COL_BORDE_ACENTO, 1, 10, 22, 18))
	if is_instance_valid(barra_inferior):
		var sb_inf: StyleBoxFlat = _crear_stylebox(COL_BARRA_BG, COL_BORDE_SEC, 0, 0, 20, 6)
		sb_inf.border_width_top = 1
		barra_inferior.add_theme_stylebox_override("panel", sb_inf)

	if is_instance_valid(boton_enviar):
		boton_enviar.add_theme_stylebox_override("normal", _crear_stylebox(COL_ACENTO, COL_ACENTO, 1, 6, 18, 10))
		boton_enviar.add_theme_stylebox_override("hover", _crear_stylebox(COL_ACENTO_HOVER, COL_ACENTO_HOVER, 1, 6, 18, 10))
		boton_enviar.add_theme_stylebox_override("disabled", _crear_stylebox(COL_SURFACE_SEC, COL_BORDE_SEC, 1, 6, 18, 10))
		boton_enviar.add_theme_color_override("font_color", COL_TEXTO_OSCURO)
		boton_enviar.add_theme_color_override("font_hover_color", COL_TEXTO_OSCURO)
		boton_enviar.add_theme_color_override("font_disabled_color", COL_TEXTO_SEC)

	for btn: Button in [boton_validar, boton_volver]:
		if is_instance_valid(btn):
			btn.add_theme_stylebox_override("normal", _crear_stylebox(COL_SURFACE_SEC, COL_BORDE_SEC, 1, 6, 14, 8))
			btn.add_theme_stylebox_override("hover", _crear_stylebox(COL_HOVER_SEC, COL_ACENTO, 1, 6, 14, 8))
			btn.add_theme_color_override("font_color", COL_TEXTO_PRI)
			btn.add_theme_color_override("font_hover_color", COL_ACENTO)


func _poblar_ui() -> void:
	var codigo: String = str(_oleada.get("codigo", _oleada_id)).to_upper()
	var titulo: String = str(_oleada.get("titulo", _oleada_id))
	if is_instance_valid(etiqueta_titulo_sup):
		etiqueta_titulo_sup.text = "> LIGA SECTOR 7 // RUNNER CTF // %s" % codigo
	if is_instance_valid(titulo_oleada):
		titulo_oleada.text = "%s (%s)" % [titulo, _oleada_id]

	var evidencia_cfg: Dictionary = EVIDENCIA_POR_OLEADA.get(_oleada_id, {}) as Dictionary
	if is_instance_valid(texto_evidencia):
		texto_evidencia.text = str(evidencia_cfg.get(
			"evidencia",
			"Evidencia CTF para %s.\nVerifica los checks e ingresa la bandera en formato S7{...}." % _oleada_id
		))
	if is_instance_valid(texto_pista):
		texto_pista.text = "PISTA: %s" % str(evidencia_cfg.get("pista", "Completa los checks ordenados y sella la bandera."))

	_actualizar_cronometro()
	_actualizar_reintentos()
	_reconstruir_lista_checks()


func _reconstruir_lista_checks() -> void:
	if not is_instance_valid(lista_checks):
		return
	for hijo: Node in lista_checks.get_children():
		hijo.queue_free()

	for check: Dictionary in _checks_ordenados:
		var cid: String = str(check.get("id", ""))
		var ctitulo: String = str(check.get("titulo", cid))
		var cdetalle: String = str(check.get("detalle", ""))
		var marcado: bool = _checks_completados.has(cid)

		var btn_check: CheckBox = CheckBox.new()
		btn_check.text = "%s — %s" % [ctitulo, cdetalle]
		btn_check.button_pressed = marcado
		btn_check.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn_check.add_theme_font_size_override("font_size", 12)
		btn_check.add_theme_color_override("font_color", COL_VERDE if marcado else COL_TEXTO_PRI)
		btn_check.toggled.connect(_on_check_toggled.bind(cid))
		lista_checks.add_child(btn_check)


func _on_check_toggled(activo: bool, check_id: String) -> void:
	if activo:
		if not _checks_completados.has(check_id):
			_checks_completados.append(check_id)
	else:
		_checks_completados.erase(check_id)


func _actualizar_cronometro() -> void:
	if not is_instance_valid(etiqueta_cronometro):
		return
	var mins: int = int(_tiempo_seg) / 60
	var segs: float = fmod(_tiempo_seg, 60.0)
	etiqueta_cronometro.text = "TIEMPO: %02d:%04.1f" % [mins, segs]


func _actualizar_reintentos() -> void:
	if is_instance_valid(etiqueta_reintentos):
		etiqueta_reintentos.text = "REINTENTOS: %d" % _reintentos


func _mostrar_estado(texto: String, color: Color) -> void:
	if not is_instance_valid(etiqueta_estado):
		return
	etiqueta_estado.text = texto
	etiqueta_estado.add_theme_color_override("font_color", color)
	etiqueta_estado.visible = true


func _on_validar_bandera_pressed() -> void:
	if not is_instance_valid(input_bandera):
		return
	var valor: String = input_bandera.text.strip_edges()
	if valor.is_empty():
		_mostrar_estado("> Ingresa una bandera con formato S7{...}.", COL_AMBAR)
		return
	if _flag_regex.search(valor) == null:
		_reintentos += 1
		_actualizar_reintentos()
		_mostrar_estado("> Formato inválido. Se requiere S7{...} (+1 reintento).", COL_ROJO)
		return

	var evidencia_cfg: Dictionary = EVIDENCIA_POR_OLEADA.get(_oleada_id, {}) as Dictionary
	var esperada: String = str(evidencia_cfg.get("bandera_esperada", "")).strip_edges()
	if not esperada.is_empty() and valor != esperada:
		_reintentos += 1
		_actualizar_reintentos()
		_mostrar_estado("> Bandera incorrecta. Revisa la evidencia (+1 reintento).", COL_ROJO)
		return

	_bandera_validada = valor
	if not _checks_ordenados.is_empty():
		var ultimo_id: String = str(_checks_ordenados[_checks_ordenados.size() - 1].get("id", ""))
		if not ultimo_id.is_empty() and not _checks_completados.has(ultimo_id):
			_checks_completados.append(ultimo_id)
		_reconstruir_lista_checks()
	_mostrar_estado("> Bandera válida confirmada: %s" % valor, COL_VERDE)


func _on_enviar_resultado_pressed() -> void:
	if _enviando or _saliendo:
		return
	_cronometro_activo = false

	# Respaldo local garantizado siempre
	var estado_local: Dictionary = LigaTelemetriaScript.cargar_estado_local()
	var calculo: Dictionary = {}
	if not _oleada.is_empty():
		calculo = LigaTelemetriaScript.registrar_progreso_oleada(
			estado_local,
			_oleada,
			_checks_completados.size(),
			_tiempo_seg,
			_reintentos
		)
		LigaTelemetriaScript.guardar_estado_local(estado_local)

	var api: Node = _obtener_api_client()
	if not is_instance_valid(api) or not api.has_method("is_authenticated") or not bool(api.call("is_authenticated")):
		var pts_local: int = int(calculo.get("puntaje_total", 0))
		_mostrar_estado("> Guardado en local (%d PTS simulados). Inicia sesión para enviar al ranking global." % pts_local, COL_AMBAR)
		return

	_enviando = true
	if is_instance_valid(boton_enviar):
		boton_enviar.disabled = true

	var payload: Dictionary = {
		"checks": _checks_completados.duplicate(),
		"tiempo_seg": maxf(0.0, snappedf(_tiempo_seg, 0.1)),
		"reintentos": maxi(0, _reintentos),
	}
	if not _attempt_nonce.is_empty():
		payload["attempt_nonce"] = _attempt_nonce
	if not _bandera_validada.is_empty():
		payload["flag"] = _bandera_validada

	_mostrar_estado("> Enviando resultado a /api/liga/submit...", COL_ACENTO)
	api.call("submit_liga_attempt", _oleada_id, payload)


func _on_liga_attempt_started(payload: Dictionary) -> void:
	var oid: String = str(payload.get("oleada_id", ""))
	if not oid.is_empty() and oid != _oleada_id:
		return
	_attempt_nonce = str(payload.get("attempt_nonce", "")).strip_edges()
	if is_instance_valid(etiqueta_nonce):
		if not _attempt_nonce.is_empty():
			var preview: String = _attempt_nonce.substr(0, mini(10, _attempt_nonce.length()))
			etiqueta_nonce.text = "NONCE: %s... (activo)" % preview
			etiqueta_nonce.add_theme_color_override("font_color", COL_VERDE)
		else:
			etiqueta_nonce.text = "NONCE: no recibido"
			etiqueta_nonce.add_theme_color_override("font_color", COL_AMBAR)


func _on_liga_submission_accepted(oleada_id: String, result: Dictionary) -> void:
	if not oleada_id.is_empty() and oleada_id != _oleada_id:
		return
	_enviando = false
	if is_instance_valid(boton_enviar):
		boton_enviar.disabled = false
	_mostrar_estado(
		"> ¡Resultado verificado! Puntaje: %d PTS | Puesto: #%d (respaldo local actualizado)" % [
			int(result.get("puntaje_total", 0)),
			int(result.get("rank_actual", 0)),
		],
		COL_VERDE
	)


func _on_api_request_failed(endpoint: String, status_code: int, message: String, is_network_error: bool) -> void:
	if endpoint.begins_with("/api/liga/start"):
		if is_instance_valid(etiqueta_nonce):
			etiqueta_nonce.text = "NONCE: error %d (%s)" % [status_code, "red" if is_network_error else "api"]
			etiqueta_nonce.add_theme_color_override("font_color", COL_AMBAR)
		return
	if endpoint.begins_with("/api/liga/submit"):
		_enviando = false
		if is_instance_valid(boton_enviar):
			boton_enviar.disabled = false
		var detalle: String = message if not message.is_empty() else "Error de envío"
		_mostrar_estado(
			"> [ERROR %d] %s — respaldo local conservado en user://liga_sector7_local.json" % [status_code, detalle],
			COL_ROJO
		)


func _unhandled_input(event: InputEvent) -> void:
	if _saliendo:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_on_volver_pressed()


func _on_volver_pressed() -> void:
	if _saliendo:
		return
	_saliendo = true
	if is_instance_valid(boton_volver):
		boton_volver.disabled = true
	if is_instance_valid(boton_enviar):
		boton_enviar.disabled = true
	get_tree().change_scene_to_file(ESCENA_LIGA)
