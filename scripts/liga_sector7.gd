extends Control

const LigaTelemetriaScript = preload("res://scripts/liga_telemetria.gd")
const ESCENA_CIBERARENA: String = "res://scenes/ciberarena.tscn"
const ESCENA_RUNNER: String = "res://scenes/liga_mision_runner.tscn"

# Paleta unificada Elysium OS // Sector Siete (#141a22 -> #0d1117, #1b212a, #3daee9, #e6edf3, #8b949e).
const COL_PANEL_BG: Color = Color(0.106, 0.129, 0.165, 0.96) # #1b212a
const COL_BARRA_BG: Color = Color(0.078, 0.102, 0.133, 0.95) # #141a22
const COL_SURFACE_SEC: Color = Color(0.086, 0.106, 0.133, 0.96) # #161b22
const COL_HOVER_SEC: Color = Color(0.118, 0.161, 0.220, 1.0) # #1e2938
const COL_BORDE_SEC: Color = Color(0.188, 0.212, 0.239, 1.0) # #30363d
const COL_BORDE_ACENTO: Color = Color(0.239, 0.682, 0.914, 0.38) # #3daee9 @ 0.38
const COL_BORDE_ACENTO_SUAVE: Color = Color(0.239, 0.682, 0.914, 0.22)
const COL_ACENTO: Color = Color(0.239, 0.682, 0.914, 1.0) # #3daee9
const COL_ACENTO_HOVER: Color = Color(0.345, 0.753, 0.961, 1.0) # #58c0f5
const COL_ACENTO_PRESSED: Color = Color(0.180, 0.560, 0.780, 1.0)
const COL_AMBAR: Color = Color(0.92, 0.67, 0.28, 1.0)
const COL_AMBAR_BG: Color = Color(0.13, 0.10, 0.06, 0.95)
const COL_AMBAR_BORDE: Color = Color(0.48, 0.36, 0.18, 0.90)
const COL_TEXTO_PRI: Color = Color(0.902, 0.929, 0.953, 1.0) # #e6edf3
const COL_TEXTO_SEC: Color = Color(0.545, 0.580, 0.620, 1.0) # #8b949e
const COL_TEXTO_OSCURO: Color = Color(0.051, 0.067, 0.090, 1.0) # #0d1117

const BOTS_REFERENCIA: Array[Dictionary] = [
	{"operador_id": "bot_node_04", "nombre": "[BOT] NODE_04", "puntaje_total": 1240, "checks_completados": 3, "reintentos": 0, "tiempo_seg": 72.1, "timestamp_unix": 100},
	{"operador_id": "bot_orbit_88", "nombre": "[BOT] ORBIT_88", "puntaje_total": 1125, "checks_completados": 3, "reintentos": 1, "tiempo_seg": 90.4, "timestamp_unix": 110},
	{"operador_id": "bot_grid_02", "nombre": "[BOT] GRID_02", "puntaje_total": 980, "checks_completados": 3, "reintentos": 2, "tiempo_seg": 121.0, "timestamp_unix": 120},
	{"operador_id": "bot_scada_x", "nombre": "[BOT] SCADA_X", "puntaje_total": 845, "checks_completados": 2, "reintentos": 0, "tiempo_seg": 95.8, "timestamp_unix": 130},
	{"operador_id": "bot_cyber_99", "nombre": "[BOT] CYBER_99", "puntaje_total": 720, "checks_completados": 2, "reintentos": 1, "tiempo_seg": 144.2, "timestamp_unix": 140},
	{"operador_id": "bot_andina_01", "nombre": "[BOT] ANDINA_01", "puntaje_total": 650, "checks_completados": 2, "reintentos": 2, "tiempo_seg": 168.5, "timestamp_unix": 150},
]


class MarcoEsquineros extends Control:
	var color_esquina: Color = Color(0.28, 0.42, 0.48, 0.85)
	var largo: float = 12.0
	var grosor: float = 1.6

	func _init(p_color: Color = Color(0.28, 0.42, 0.48, 0.85), p_largo: float = 12.0, p_grosor: float = 1.6) -> void:
		color_esquina = p_color
		largo = p_largo
		grosor = p_grosor
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w < 24.0 or h < 20.0:
			return
		draw_polyline(PackedVector2Array([Vector2(0.0, largo), Vector2.ZERO, Vector2(largo, 0.0)]), color_esquina, grosor)
		draw_polyline(PackedVector2Array([Vector2(w - largo, 0.0), Vector2(w, 0.0), Vector2(w, largo)]), color_esquina, grosor)
		draw_polyline(PackedVector2Array([Vector2(0.0, h - largo), Vector2.ZERO + Vector2(0.0, h), Vector2(largo, h)]), color_esquina, grosor)
		draw_polyline(PackedVector2Array([Vector2(w - largo, h), Vector2(w, h), Vector2(w, h - largo)]), color_esquina, grosor)


class ReglaCalibracion extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(0, 8)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		if w <= 10.0:
			return
		var col_base: Color = Color(0.20, 0.30, 0.34, 0.72)
		var col_tick: Color = Color(0.24, 0.36, 0.40, 0.58)
		draw_line(Vector2(0.0, h - 1.0), Vector2(w, h - 1.0), col_base, 1.0)
		var x: float = 8.0
		var idx: int = 0
		while x < w - 8.0:
			var alto_tick: float = 6.0 if idx % 8 == 0 else (4.0 if idx % 4 == 0 else 2.0)
			draw_line(Vector2(x, h - 1.0 - alto_tick), Vector2(x, h - 1.0), col_tick, 1.0)
			x += 10.0
			idx += 1


@onready var barra_superior: PanelContainer = %BarraSuperior
@onready var contenedor_regla: Control = %ContenedorRegla
@onready var indicador_online: Panel = %IndicadorOnline
@onready var estado_sup: Label = %EstadoSup
@onready var etiqueta_operador_sup: Label = %EtiquetaOperadorSup
@onready var etiqueta_puntos_sup: Label = %EtiquetaPuntosSup
@onready var etiqueta_tiempo_sup: Label = %EtiquetaTiempoSup
@onready var panel_desafio: PanelContainer = %PanelDesafio
@onready var pill_desafio: PanelContainer = %PillDesafio
@onready var texto_pill: Label = %TextoPill
@onready var titulo_desafio: Label = %TituloDesafio
@onready var subtitulo_desafio: Label = %SubtituloDesafio
@onready var v_protocolo: Label = %VProtocolo
@onready var v_dificultad: Label = %VDificultad
@onready var v_entorno: Label = %VEntorno
@onready var v_condiciones: Label = %VCondiciones
@onready var v_recompensa: Label = %VRecompensa
@onready var badge_estado: PanelContainer = %BadgeEstado
@onready var texto_badge_estado: Label = %TextoBadgeEstado
@onready var marco_boton_iniciar: MarginContainer = %MarcoBotonIniciar
@onready var boton_iniciar: Button = %BotonIniciarEntorno
@onready var aviso_entorno: Label = %AvisoEntorno
@onready var panel_ranking: PanelContainer = %PanelRanking
@onready var lista_filas: VBoxContainer = %ListaFilas
@onready var nota_ranking: Label = get_node_or_null("VBoxPantalla/MargenCentro/HBoxCentro/PanelRanking/VBoxRanking/NotaLocal") as Label
@onready var barra_inferior: PanelContainer = %BarraInferior
@onready var boton_volver: Button = %BotonVolver

enum EstadoRanking {
	LOCAL_OFFLINE,
	GLOBAL_VACIO,
	GLOBAL,
}

const OLEADA_ID_DEFAULT: String = "ctf_forense_01"
const RANKING_LIMIT_DEFAULT: int = 20

var _estado_local: Dictionary = {}
var _saliendo: bool = false
var _oleada_id_activa: String = OLEADA_ID_DEFAULT
var _oleada_activa: Dictionary = {}
var _estado_ranking: EstadoRanking = EstadoRanking.LOCAL_OFFLINE
var _ranking_global_rows: Array = []


func _ready() -> void:
	_estado_local = LigaTelemetriaScript.cargar_estado_local()
	_oleada_activa = _resolver_oleada_activa_dict()
	_oleada_id_activa = str(_oleada_activa.get("id", OLEADA_ID_DEFAULT)).strip_edges()
	if _oleada_id_activa.is_empty():
		_oleada_id_activa = OLEADA_ID_DEFAULT

	if is_instance_valid(boton_iniciar):
		boton_iniciar.pressed.connect(_on_boton_iniciar_pressed)
	if is_instance_valid(boton_volver):
		boton_volver.pressed.connect(_on_boton_volver_pressed)

	_conectar_api_signals()
	_aplicar_estilo_visual()
	_poblar_panel_desafio()
	_poblar_cabecera_y_ranking()
	refrescar_ranking_oleada(_oleada_id_activa)

	if is_instance_valid(boton_iniciar):
		boton_iniciar.grab_focus()


func _exit_tree() -> void:
	_desconectar_api_signals()


func _obtener_api_client() -> Node:
	return get_node_or_null("/root/ApiClient")


func _conectar_api_signals() -> void:
	var api: Node = _obtener_api_client()
	if not is_instance_valid(api):
		return
	if api.has_signal("auth_state_changed") and not api.is_connected("auth_state_changed", _on_auth_state_changed):
		api.connect("auth_state_changed", _on_auth_state_changed)
	if api.has_signal("liga_ranking_loaded") and not api.is_connected("liga_ranking_loaded", _on_liga_ranking_loaded):
		api.connect("liga_ranking_loaded", _on_liga_ranking_loaded)
	if api.has_signal("liga_submission_accepted") and not api.is_connected("liga_submission_accepted", _on_liga_submission_accepted):
		api.connect("liga_submission_accepted", _on_liga_submission_accepted)
	if api.has_signal("request_failed") and not api.is_connected("request_failed", _on_api_request_failed):
		api.connect("request_failed", _on_api_request_failed)


func _desconectar_api_signals() -> void:
	var api: Node = _obtener_api_client()
	if not is_instance_valid(api):
		return
	if api.has_signal("auth_state_changed") and api.is_connected("auth_state_changed", _on_auth_state_changed):
		api.disconnect("auth_state_changed", _on_auth_state_changed)
	if api.has_signal("liga_ranking_loaded") and api.is_connected("liga_ranking_loaded", _on_liga_ranking_loaded):
		api.disconnect("liga_ranking_loaded", _on_liga_ranking_loaded)
	if api.has_signal("liga_submission_accepted") and api.is_connected("liga_submission_accepted", _on_liga_submission_accepted):
		api.disconnect("liga_submission_accepted", _on_liga_submission_accepted)
	if api.has_signal("request_failed") and api.is_connected("request_failed", _on_api_request_failed):
		api.disconnect("request_failed", _on_api_request_failed)


func _resolver_oleada_activa_dict() -> Dictionary:
	var oleadas: Array[Dictionary] = LigaTelemetriaScript.cargar_oleadas()
	for oleada: Dictionary in oleadas:
		var estado: Dictionary = LigaTelemetriaScript.evaluar_estado_ventana(oleada)
		if bool(estado.get("activa", false)):
			var oid: String = str(oleada.get("id", "")).strip_edges()
			if not oid.is_empty():
				return oleada
	if not oleadas.is_empty():
		return oleadas[0]
	return {}


func _resolver_oleada_activa() -> String:
	var oleada: Dictionary = _resolver_oleada_activa_dict()
	var oid: String = str(oleada.get("id", "")).strip_edges()
	return oid if not oid.is_empty() else OLEADA_ID_DEFAULT


func _poblar_panel_desafio() -> void:
	if _oleada_activa.is_empty():
		if is_instance_valid(estado_sup):
			estado_sup.text = "[ SIN OLEADA ]"
		if is_instance_valid(titulo_desafio):
			titulo_desafio.text = "[ SIN OLEADA ACTIVA ]"
		if is_instance_valid(subtitulo_desafio):
			subtitulo_desafio.text = "No se encontraron oleadas en data/liga_oleadas.json."
		if is_instance_valid(texto_badge_estado):
			texto_badge_estado.text = "[ ESTADO: NO DISPONIBLE ]"
		if is_instance_valid(boton_iniciar):
			boton_iniciar.disabled = true
		return

	var codigo: String = str(_oleada_activa.get("codigo", _oleada_id_activa)).to_upper()
	var titulo: String = str(_oleada_activa.get("titulo", _oleada_id_activa))
	var descripcion: String = str(_oleada_activa.get("descripcion", ""))
	var modo: String = str(_oleada_activa.get("mode", "ranked")).to_upper()
	var formato_bandera: String = str(_oleada_activa.get("formato_bandera", "S7{...}"))
	var dificultad: String = str(_oleada_activa.get("dificultad", "Nivel Operativo"))
	var entorno: String = str(_oleada_activa.get("entorno", "Runner CTF aislado"))
	var condiciones: String = str(_oleada_activa.get("condiciones", "Formato bandera %s" % formato_bandera))
	var puntos_base: int = int(_oleada_activa.get("puntos_base", 0))
	var bono_max: int = int(_oleada_activa.get("bono_tiempo_max", 0))
	var pen_reintento: int = int(_oleada_activa.get("penalizacion_reintento", 0))
	var checks: Array[Dictionary] = LigaTelemetriaScript.obtener_checks_ordenados(_oleada_activa)
	var ventana_eval: Dictionary = LigaTelemetriaScript.evaluar_estado_ventana(_oleada_activa)
	var activa: bool = bool(ventana_eval.get("activa", false))

	if is_instance_valid(estado_sup):
		estado_sup.text = "[ OLEADA ACTIVA ]" if activa else "[ VENTANA CERRADA ]"
		estado_sup.add_theme_color_override("font_color", COL_ACENTO if activa else COL_AMBAR)

	if is_instance_valid(texto_pill):
		texto_pill.text = "[ %s // %s // %s ]" % [codigo, modo, _oleada_id_activa]

	if is_instance_valid(titulo_desafio):
		titulo_desafio.text = titulo

	if is_instance_valid(subtitulo_desafio):
		subtitulo_desafio.text = descripcion

	if is_instance_valid(v_protocolo):
		v_protocolo.text = "CTF (%d checks) // Bandera %s" % [checks.size(), formato_bandera]
	if is_instance_valid(v_dificultad):
		v_dificultad.text = dificultad
	if is_instance_valid(v_entorno):
		v_entorno.text = entorno
	if is_instance_valid(v_condiciones):
		v_condiciones.text = condiciones
	if is_instance_valid(v_recompensa):
		v_recompensa.text = "+%d PTS base // Bono máx +%d // -%d por reintento" % [puntos_base, bono_max, pen_reintento]

	if is_instance_valid(badge_estado):
		var col_bg: Color = Color(COL_ACENTO.r, COL_ACENTO.g, COL_ACENTO.b, 0.12) if activa else COL_AMBAR_BG
		var col_bd: Color = COL_BORDE_ACENTO if activa else COL_AMBAR_BORDE
		badge_estado.add_theme_stylebox_override("panel", _crear_stylebox(col_bg, col_bd, 1, 6, 14, 6))
	if is_instance_valid(texto_badge_estado):
		texto_badge_estado.text = "[ ESTADO: ACTIVA — ABIERTA ]" if activa else "[ ESTADO: VENTANA CERRADA ]"
		texto_badge_estado.add_theme_color_override("font_color", COL_ACENTO if activa else COL_AMBAR)
	if is_instance_valid(boton_iniciar):
		boton_iniciar.disabled = false


func _obtener_alias_operador() -> String:
	var api: Node = _obtener_api_client()
	if is_instance_valid(api) and api.has_method("is_authenticated") and bool(api.call("is_authenticated")):
		var user_raw: Variant = api.call("get_current_user")
		if user_raw is Dictionary:
			var uname: String = str((user_raw as Dictionary).get("username", "")).strip_edges()
			if not uname.is_empty():
				return uname
	return str(_estado_local.get("operador_alias", "USER_LOCAL"))


func refrescar_ranking_oleada(oleada_id: String = "") -> void:
	var objetivo: String = oleada_id.strip_edges()
	if not objetivo.is_empty():
		_oleada_id_activa = objetivo
	var api: Node = _obtener_api_client()
	if not is_instance_valid(api) or not api.has_method("fetch_liga_ranking"):
		_activar_fallback_local()
		return
	api.call("fetch_liga_ranking", _oleada_id_activa, RANKING_LIMIT_DEFAULT, 0)


func enviar_resultado_liga(
	checks: Array,
	tiempo_seg: float,
	reintentos: int,
	attempt_nonce: String = "",
	idempotency_key: String = "",
	flag: String = ""
) -> bool:
	# Guardar siempre respaldo local antes de intentar envío remoto
	if not _oleada_activa.is_empty():
		LigaTelemetriaScript.registrar_progreso_oleada(_estado_local, _oleada_activa, checks.size(), tiempo_seg, reintentos)
		LigaTelemetriaScript.guardar_estado_local(_estado_local)

	var api: Node = _obtener_api_client()
	if not is_instance_valid(api) or not api.has_method("is_authenticated") or not bool(api.call("is_authenticated")):
		_mostrar_aviso("> Resultado guardado localmente. Inicia sesión para subirlo al ranking global.", false)
		return false
	if not api.has_method("submit_liga_attempt"):
		_mostrar_aviso("> Cliente API no disponible. Resultado conservado en almacenamiento local.", true)
		return false
	var payload: Dictionary = {
		"checks": checks.duplicate(true),
		"tiempo_seg": maxf(0.0, tiempo_seg),
		"reintentos": maxi(0, reintentos),
	}
	var clean_nonce: String = attempt_nonce.strip_edges()
	if not clean_nonce.is_empty():
		payload["attempt_nonce"] = clean_nonce
	var clean_idem: String = idempotency_key.strip_edges()
	if not clean_idem.is_empty():
		payload["idempotency_key"] = clean_idem
	var clean_flag: String = flag.strip_edges()
	if not clean_flag.is_empty():
		payload["flag"] = clean_flag
	api.call("submit_liga_attempt", _oleada_id_activa, payload)
	return true


func _mostrar_aviso(texto: String, es_error: bool = false) -> void:
	if not is_instance_valid(aviso_entorno):
		return
	aviso_entorno.text = texto
	aviso_entorno.add_theme_color_override("font_color", Color(0.95, 0.42, 0.40, 1.0) if es_error else COL_AMBAR)
	aviso_entorno.visible = true


func _on_auth_state_changed(_new_state: int, _user: Dictionary) -> void:
	_poblar_cabecera_y_ranking()
	refrescar_ranking_oleada(_oleada_id_activa)


func _on_liga_ranking_loaded(oleada_id: String, rows: Array) -> void:
	if not oleada_id.is_empty() and oleada_id != _oleada_id_activa:
		return
	if rows.is_empty():
		_estado_ranking = EstadoRanking.GLOBAL_VACIO
		_ranking_global_rows = []
		_poblar_cabecera_y_ranking()
		return
	_estado_ranking = EstadoRanking.GLOBAL
	_ranking_global_rows = rows.duplicate(true)
	_poblar_cabecera_y_ranking()


func _on_liga_submission_accepted(oleada_id: String, result: Dictionary) -> void:
	if not oleada_id.is_empty() and oleada_id != _oleada_id_activa:
		return
	if bool(result.get("ok", false)):
		_mostrar_aviso("> Envío aceptado en ranking global: %d PTS (puesto #%d)." % [
			int(result.get("puntaje_total", 0)),
			int(result.get("rank_actual", 0)),
		], false)
		refrescar_ranking_oleada(_oleada_id_activa)


func _on_api_request_failed(endpoint: String, status_code: int, message: String, is_network_error: bool) -> void:
	if endpoint.begins_with("/api/liga/ranking"):
		_activar_fallback_local()
		return
	if endpoint.begins_with("/api/liga/submit"):
		var detalle: String = message if not message.is_empty() else "Error al enviar resultado."
		if status_code == 401:
			_mostrar_aviso("> [ERROR 401] Sesión expirada. Resultado conservado en local. (%s)" % detalle, true)
		elif status_code == 409:
			_mostrar_aviso("> [ERROR 409] Conflicto de intento/nonce. Resultado conservado en local. (%s)" % detalle, true)
		elif status_code >= 500 or is_network_error:
			_mostrar_aviso("> [ERROR %d] Servidor no disponible. Resultado conservado en local. (%s)" % [status_code, detalle], true)
		else:
			_mostrar_aviso("> [ERROR %d] %s (respaldo local conservado)" % [status_code, detalle], true)


func _activar_fallback_local() -> void:
	_estado_ranking = EstadoRanking.LOCAL_OFFLINE
	_ranking_global_rows = []
	_poblar_cabecera_y_ranking()


func _crear_stylebox(bg: Color, border: Color, borde_px: int = 1, radio: int = 4, pad_x: int = 14, pad_y: int = 8) -> StyleBoxFlat:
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


func _aplicar_estilo_visual() -> void:
	if is_instance_valid(barra_superior):
		var sb_sup: StyleBoxFlat = _crear_stylebox(COL_BARRA_BG, COL_BORDE_ACENTO_SUAVE, 0, 0, 20, 8)
		sb_sup.border_width_bottom = 1
		barra_superior.add_theme_stylebox_override("panel", sb_sup)

	if is_instance_valid(contenedor_regla):
		contenedor_regla.custom_minimum_size = Vector2(0, 6)

	if is_instance_valid(indicador_online):
		var sb_dot: StyleBoxFlat = StyleBoxFlat.new()
		sb_dot.bg_color = COL_ACENTO
		sb_dot.set_corner_radius_all(6)
		indicador_online.add_theme_stylebox_override("panel", sb_dot)

	if is_instance_valid(panel_desafio):
		var sb_desafio: StyleBoxFlat = _crear_stylebox(COL_PANEL_BG, COL_BORDE_ACENTO, 1, 12, 28, 24)
		sb_desafio.shadow_color = Color(0.0, 0.0, 0.0, 0.30)
		sb_desafio.shadow_size = 12
		sb_desafio.shadow_offset = Vector2(0, 4)
		panel_desafio.add_theme_stylebox_override("panel", sb_desafio)

	if is_instance_valid(pill_desafio):
		pill_desafio.add_theme_stylebox_override("panel", _crear_stylebox(Color(COL_ACENTO.r, COL_ACENTO.g, COL_ACENTO.b, 0.12), COL_BORDE_ACENTO, 1, 999, 12, 4))

	if is_instance_valid(badge_estado):
		badge_estado.add_theme_stylebox_override("panel", _crear_stylebox(COL_AMBAR_BG, COL_AMBAR_BORDE, 1, 6, 14, 6))

	if is_instance_valid(boton_iniciar):
		var sb_ini_normal: StyleBoxFlat = _crear_stylebox(COL_ACENTO, COL_ACENTO, 1, 8, 24, 11)
		sb_ini_normal.shadow_color = Color(0.05, 0.18, 0.30, 0.28)
		sb_ini_normal.shadow_size = 8
		sb_ini_normal.shadow_offset = Vector2(0, 2)
		var sb_ini_hover: StyleBoxFlat = _crear_stylebox(COL_ACENTO_HOVER, COL_ACENTO_HOVER, 1, 8, 24, 11)
		var sb_ini_pressed: StyleBoxFlat = _crear_stylebox(COL_ACENTO_PRESSED, COL_ACENTO_PRESSED, 1, 8, 24, 11)
		var sb_ini_focus: StyleBoxFlat = _crear_stylebox(COL_ACENTO, Color(COL_TEXTO_PRI.r, COL_TEXTO_PRI.g, COL_TEXTO_PRI.b, 0.85), 2, 8, 24, 11)
		var sb_ini_disabled: StyleBoxFlat = _crear_stylebox(COL_SURFACE_SEC, COL_BORDE_SEC, 1, 8, 24, 11)
		boton_iniciar.add_theme_stylebox_override("normal", sb_ini_normal)
		boton_iniciar.add_theme_stylebox_override("hover", sb_ini_hover)
		boton_iniciar.add_theme_stylebox_override("pressed", sb_ini_pressed)
		boton_iniciar.add_theme_stylebox_override("focus", sb_ini_focus)
		boton_iniciar.add_theme_stylebox_override("disabled", sb_ini_disabled)
		boton_iniciar.add_theme_color_override("font_color", COL_TEXTO_OSCURO)
		boton_iniciar.add_theme_color_override("font_hover_color", COL_TEXTO_OSCURO)
		boton_iniciar.add_theme_color_override("font_pressed_color", COL_TEXTO_OSCURO)
		boton_iniciar.add_theme_color_override("font_focus_color", COL_TEXTO_OSCURO)
		boton_iniciar.add_theme_color_override("font_disabled_color", COL_TEXTO_SEC)
		var fuente_bold: FontVariation = FontVariation.new()
		fuente_bold.variation_embolden = 0.55
		boton_iniciar.add_theme_font_override("font", fuente_bold)

	if is_instance_valid(panel_ranking):
		var sb_rank: StyleBoxFlat = _crear_stylebox(COL_PANEL_BG, COL_BORDE_ACENTO, 1, 12, 20, 20)
		sb_rank.shadow_color = Color(0.0, 0.0, 0.0, 0.30)
		sb_rank.shadow_size = 12
		sb_rank.shadow_offset = Vector2(0, 4)
		panel_ranking.add_theme_stylebox_override("panel", sb_rank)

	if is_instance_valid(barra_inferior):
		var sb_inf: StyleBoxFlat = _crear_stylebox(COL_BARRA_BG, COL_BORDE_SEC, 0, 0, 20, 6)
		sb_inf.border_width_top = 1
		barra_inferior.add_theme_stylebox_override("panel", sb_inf)

	if is_instance_valid(boton_volver):
		boton_volver.add_theme_stylebox_override("normal", _crear_stylebox(COL_SURFACE_SEC, COL_BORDE_SEC, 1, 6, 12, 5))
		boton_volver.add_theme_stylebox_override("hover", _crear_stylebox(COL_HOVER_SEC, COL_TEXTO_SEC, 1, 6, 12, 5))
		boton_volver.add_theme_stylebox_override("focus", _crear_stylebox(COL_HOVER_SEC, COL_ACENTO, 1, 6, 12, 5))
		boton_volver.add_theme_stylebox_override("pressed", _crear_stylebox(COL_TEXTO_OSCURO, COL_ACENTO, 1, 6, 12, 5))
		boton_volver.add_theme_color_override("font_color", COL_TEXTO_PRI)
		boton_volver.add_theme_color_override("font_hover_color", COL_TEXTO_PRI)
		boton_volver.add_theme_color_override("font_focus_color", COL_TEXTO_PRI)
		boton_volver.add_theme_color_override("font_pressed_color", COL_ACENTO)


func _leer_registro_local_activo() -> Dictionary:
	var mapa: Dictionary = _estado_local.get("oleadas", {}) as Dictionary
	var mejor: Dictionary = {
		"puntaje_total": 0,
		"checks_completados": 0,
		"reintentos": 0,
		"tiempo_seg": 0.0,
		"timestamp_unix": 0,
	}
	for clave: Variant in mapa.keys():
		var raw: Variant = mapa[clave]
		if not (raw is Dictionary):
			continue
		var d: Dictionary = raw as Dictionary
		var candidato: Dictionary = {
			"puntaje_total": maxi(0, int(d.get("puntaje_simulado", 0))),
			"checks_completados": clampi(int(d.get("checks_completados", 0)), 0, 3),
			"reintentos": maxi(0, int(d.get("reintentos", 0))),
			"tiempo_seg": maxf(0.0, float(d.get("tiempo_seg", 0.0))),
			"timestamp_unix": int(d.get("actualizado_en", 0)),
		}
		if LigaTelemetriaScript.comparar_resultados(candidato, mejor):
			mejor = candidato
	return mejor


func _poblar_cabecera_y_ranking() -> void:
	var local_reg: Dictionary = _leer_registro_local_activo()
	var pts_sup: int = int(local_reg.get("puntaje_total", 0))
	var tiempo_sup: float = float(local_reg.get("tiempo_seg", 0.0))
	var nombre_operador: String = _obtener_alias_operador()

	var filas: Array[Dictionary] = []
	match _estado_ranking:
		EstadoRanking.GLOBAL:
			for item: Variant in _ranking_global_rows:
				if not (item is Dictionary):
					continue
				var entry: Dictionary = item as Dictionary
				var uname: String = str(entry.get("username", entry.get("nombre", "OPERADOR")))
				var es_propio: bool = (uname == nombre_operador)
				var pts_entry: int = maxi(0, int(entry.get("puntaje_total", 0)))
				var tmp_entry: float = maxf(0.0, float(entry.get("tiempo_seg", 0.0)))
				if es_propio:
					pts_sup = pts_entry
					tiempo_sup = tmp_entry
				filas.append({
					"rank": int(entry.get("rank", filas.size() + 1)),
					"nombre": ("[OP] %s" % uname) if es_propio else uname,
					"es_local": es_propio,
					"puntaje_total": pts_entry,
					"tiempo_seg": tmp_entry,
				})
		EstadoRanking.GLOBAL_VACIO:
			pass
		EstadoRanking.LOCAL_OFFLINE:
			for bot: Dictionary in BOTS_REFERENCIA:
				var copia: Dictionary = bot.duplicate(true)
				copia["es_local"] = false
				filas.append(copia)
			filas.append({
				"operador_id": "operador_local",
				"nombre": "[OP] %s" % nombre_operador,
				"es_local": true,
				"puntaje_total": pts_sup,
				"checks_completados": int(local_reg.get("checks_completados", 0)),
				"reintentos": int(local_reg.get("reintentos", 0)),
				"tiempo_seg": tiempo_sup,
				"timestamp_unix": int(local_reg.get("timestamp_unix", 0)),
			})
			filas.sort_custom(LigaTelemetriaScript.comparar_resultados)

	if is_instance_valid(etiqueta_operador_sup):
		etiqueta_operador_sup.text = "OPERADOR: %s" % nombre_operador
	if is_instance_valid(etiqueta_puntos_sup):
		etiqueta_puntos_sup.text = "PUNTOS: %d PTS" % pts_sup
	if is_instance_valid(etiqueta_tiempo_sup):
		etiqueta_tiempo_sup.text = "TIEMPO: %.1fs" % tiempo_sup

	if is_instance_valid(nota_ranking):
		match _estado_ranking:
			EstadoRanking.GLOBAL:
				nota_ranking.text = "[RANKING GLOBAL // %s]" % _oleada_id_activa
				nota_ranking.add_theme_color_override("font_color", COL_ACENTO)
			EstadoRanking.GLOBAL_VACIO:
				nota_ranking.text = "[RANKING GLOBAL // %s — SIN REGISTROS AÚN]" % _oleada_id_activa
				nota_ranking.add_theme_color_override("font_color", COL_TEXTO_SEC)
			EstadoRanking.LOCAL_OFFLINE:
				nota_ranking.text = "[LOCAL / OFFLINE: user://liga_sector7_local.json — [BOT]]"
				nota_ranking.add_theme_color_override("font_color", COL_AMBAR)

	if not is_instance_valid(lista_filas):
		return
	for hijo: Node in lista_filas.get_children():
		hijo.queue_free()

	if _estado_ranking == EstadoRanking.GLOBAL_VACIO:
		var vacio_label: Label = Label.new()
		vacio_label.text = "> Aún no hay envíos verificados para %s.\n> Sé el primero en capturar la bandera." % _oleada_id_activa
		vacio_label.add_theme_font_size_override("font_size", 12)
		vacio_label.add_theme_color_override("font_color", COL_TEXTO_SEC)
		vacio_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lista_filas.add_child(vacio_label)
		return

	for i: int in range(filas.size()):
		var f: Dictionary = filas[i]
		var rank_num: int = int(f.get("rank", i + 1))
		var es_primero: bool = (rank_num == 1)
		var es_local: bool = bool(f.get("es_local", false))

		var fila_panel: PanelContainer = PanelContainer.new()
		var sb_fila: StyleBoxFlat = StyleBoxFlat.new()
		sb_fila.content_margin_left = 8
		sb_fila.content_margin_right = 8
		sb_fila.content_margin_top = 6
		sb_fila.content_margin_bottom = 6
		if es_primero:
			sb_fila.bg_color = Color(COL_ACENTO.r, COL_ACENTO.g, COL_ACENTO.b, 0.12)
			sb_fila.border_color = COL_ACENTO
			sb_fila.border_width_left = 2
			sb_fila.border_width_bottom = 1
			sb_fila.set_corner_radius_all(4)
		else:
			sb_fila.bg_color = COL_HOVER_SEC if es_local else Color(0.0, 0.0, 0.0, 0.0)
			sb_fila.border_color = Color(COL_BORDE_SEC.r, COL_BORDE_SEC.g, COL_BORDE_SEC.b, 0.65)
			sb_fila.border_width_bottom = 1
			if es_local:
				sb_fila.set_corner_radius_all(4)
		fila_panel.add_theme_stylebox_override("panel", sb_fila)

		var hbox: HBoxContainer = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 6)

		var col_pos: Color = COL_ACENTO if (es_primero or es_local) else COL_TEXTO_SEC
		var col_nom: Color = COL_TEXTO_PRI if not es_local else COL_ACENTO
		var col_pts: Color = COL_ACENTO if es_primero else COL_TEXTO_PRI
		var col_tmp: Color = COL_TEXTO_PRI if es_primero else COL_TEXTO_SEC

		var l_pos: Label = Label.new()
		l_pos.custom_minimum_size = Vector2(36, 0)
		l_pos.add_theme_font_size_override("font_size", 12)
		l_pos.add_theme_color_override("font_color", col_pos)
		l_pos.text = "#%02d" % rank_num

		var l_nom: Label = Label.new()
		l_nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l_nom.clip_text = true
		l_nom.add_theme_font_size_override("font_size", 12)
		l_nom.add_theme_color_override("font_color", col_nom)
		l_nom.text = str(f.get("nombre", ""))

		var l_pts: Label = Label.new()
		l_pts.custom_minimum_size = Vector2(48, 0)
		l_pts.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		l_pts.add_theme_font_size_override("font_size", 12)
		l_pts.add_theme_color_override("font_color", col_pts)
		l_pts.text = "%d" % int(f.get("puntaje_total", 0))

		var l_tmp: Label = Label.new()
		l_tmp.custom_minimum_size = Vector2(56, 0)
		l_tmp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		l_tmp.add_theme_font_size_override("font_size", 12)
		l_tmp.add_theme_color_override("font_color", col_tmp)
		l_tmp.text = "%.1fs" % float(f.get("tiempo_seg", 0.0))

		hbox.add_child(l_pos)
		hbox.add_child(l_nom)
		hbox.add_child(l_pts)
		hbox.add_child(l_tmp)
		fila_panel.add_child(hbox)
		lista_filas.add_child(fila_panel)


func _on_boton_iniciar_pressed() -> void:
	if _saliendo:
		return
	if _oleada_activa.is_empty():
		_mostrar_aviso("> No hay oleada activa disponible para iniciar.", true)
		return
	_saliendo = true
	if is_instance_valid(boton_iniciar):
		boton_iniciar.disabled = true
	if is_instance_valid(boton_volver):
		boton_volver.disabled = true
	get_tree().set_meta("liga_oleada_id", _oleada_id_activa)
	get_tree().change_scene_to_file(ESCENA_RUNNER)


func _unhandled_input(event: InputEvent) -> void:
	if _saliendo:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_on_boton_volver_pressed()


func _on_boton_volver_pressed() -> void:
	if _saliendo:
		return
	_saliendo = true
	if is_instance_valid(boton_volver):
		boton_volver.disabled = true
	if is_instance_valid(boton_iniciar):
		boton_iniciar.disabled = true
	get_tree().change_scene_to_file(ESCENA_CIBERARENA)
