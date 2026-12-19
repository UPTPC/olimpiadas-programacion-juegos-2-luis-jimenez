# Proyecto Quimera - Sistema de Analisis Forense
# Copyright (C) 2026 Luis Jimenez
# Licencia: GNU GPL v3.0 (ver LICENSE)

extends Node

signal sesion_actualizada(snapshot: Dictionary)
signal sesion_cerrada()
signal autenticacion_requerida(motivo: String)
signal sincronizacion_completada(snapshot: Dictionary)
signal conflicto_sincronizacion(estado_remoto: Dictionary, payload_local: Dictionary)
signal error_api(operacion: String, codigo_http: int, mensaje: String)

const DEFAULT_API_BASE_URL: String = "https://proyecto-quimera.vercel.app"
const NOMBRE_COOKIE_SESION: String = "pq_session"
const RUTA_CACHE_SESION: String = "user://session_cache.json"
const TTL_CACHE_SESION_SEG: int = 86400

const CODIGOS_INCIDENTE_VALIDOS: Array[String] = [
	"hospital",
	"empresa",
	"electrica",
	"aeroespacial",
]
const ESTADOS_INCIDENTE_VALIDOS: Array[String] = [
	"pending",
	"in_progress",
	"completed",
]

const MAPA_ID_A_CODIGO: Dictionary = {
	"incidente_01": "hospital",
	"incidente_02": "empresa",
	"incidente_03": "electrica",
	"incidente_04": "aeroespacial",
}
const MAPA_CODIGO_A_ID: Dictionary = {
	"hospital": "incidente_01",
	"empresa": "incidente_02",
	"electrica": "incidente_03",
	"aeroespacial": "incidente_04",
}

var _url_base: String = DEFAULT_API_BASE_URL
var _http: HTTPRequest = null
var _cola_peticiones: Array[Dictionary] = []
var _peticion_en_curso: Dictionary = {}

# Solo en memoria RAM para clientes nativos; nunca se persiste en disco ni user://
var _cookie_sesion_memoria: String = ""
var _autenticado: bool = false
var user_role: String = ""
var _usuario_actual: Dictionary = {}
var _cache_sesion_visual: Dictionary = {}
var _ultimo_snapshot: Dictionary = {}
var _revision_historia: int = 1
var _revisiones_incidentes: Dictionary = {
	"hospital": 1,
	"empresa": 1,
	"electrica": 1,
	"aeroespacial": 1,
}


func _ready() -> void:
	_url_base = _resolver_url_base()
	_http = HTTPRequest.new()
	_http.timeout = 12.0
	_http.request_completed.connect(_on_request_completed)
	add_child(_http)

	if OS.has_feature("web") and DisplayServer.get_name() != "headless":
		rehidratar_sesion()
	elif not OS.has_feature("web"):
		_cache_sesion_visual = _cargar_cache_sesion_visual()


func _resolver_url_base() -> String:
	var env_url: String = OS.get_environment("QUIMERA_API_URL").strip_edges().trim_suffix("/")
	if env_url.begins_with("https://") or env_url.begins_with("http://"):
		return env_url

	var cfg_url: String = str(ProjectSettings.get_setting("quimera/api_base_url", "")).strip_edges().trim_suffix("/")
	if cfg_url.begins_with("https://") or cfg_url.begins_with("http://"):
		return cfg_url

	if OS.has_feature("web") and ClassDB.class_exists("JavaScriptBridge"):
		var origin_val: Variant = JavaScriptBridge.eval("window.location.origin", true)
		var origin_str: String = str(origin_val).strip_edges().trim_suffix("/")
		if origin_str.begins_with("https://") or origin_str.begins_with("http://"):
			return origin_str

	return DEFAULT_API_BASE_URL


func establecer_url_base(nueva_url: String) -> void:
	var limpia: String = nueva_url.strip_edges().trim_suffix("/")
	if limpia.begins_with("https://") or limpia.begins_with("http://"):
		_url_base = limpia


func obtener_url_base() -> String:
	return _url_base


func esta_autenticado() -> bool:
	return _autenticado


func obtener_rol_usuario() -> String:
	return user_role


func es_superadmin() -> bool:
	return _autenticado and user_role == "superadmin"


func esta_ocupado() -> bool:
	return not _peticion_en_curso.is_empty() or not _cola_peticiones.is_empty()


func tiene_posible_sesion() -> bool:
	return OS.has_feature("web") or not _cookie_sesion_memoria.is_empty() or not _cache_sesion_visual.is_empty()


func obtener_cache_sesion_visual() -> Dictionary:
	return _cache_sesion_visual.duplicate(true)


func obtener_url_panel_admin() -> String:
	return _url_base + "/admin"


func obtener_usuario() -> Dictionary:
	return _usuario_actual.duplicate(true)


func obtener_ultimo_snapshot() -> Dictionary:
	return _ultimo_snapshot.duplicate(true)


func obtener_revision_historia() -> int:
	return _revision_historia


func obtener_revision_incidente(incident_code: String) -> int:
	var codigo: String = normalizar_codigo_incidente(incident_code)
	if codigo.is_empty():
		return 1
	return int(_revisiones_incidentes.get(codigo, 1))


func normalizar_codigo_incidente(id_o_codigo: String) -> String:
	var limpio: String = id_o_codigo.strip_edges().to_lower()
	if CODIGOS_INCIDENTE_VALIDOS.has(limpio):
		return limpio
	if MAPA_ID_A_CODIGO.has(limpio):
		return str(MAPA_ID_A_CODIGO[limpio])
	return ""


func construir_payload_historia(
	current_day: int,
	integrity: int,
	flow_rate: float,
	trace_marker: String,
	flags: Dictionary,
	expected_revision: int = -1
) -> Dictionary:
	var dia: int = clampi(current_day, 1, 4)
	var integ: int = clampi(integrity, 0, 100)
	var flujo: float = clampf(flow_rate, 0.0, 25.0)
	var rastro: String = trace_marker.strip_edges()
	if rastro.is_empty():
		rastro = "[RASTRO S7]"
	if rastro.length() > 64:
		rastro = rastro.substr(0, 64)
	var rev: int = _revision_historia if expected_revision < 1 else expected_revision
	return {
		"current_day": dia,
		"integrity": integ,
		"flow_rate": snappedf(flujo, 0.001),
		"trace_marker": rastro,
		"flags": flags.duplicate(true),
		"expected_revision": rev,
	}


func construir_payload_incidente(
	incident_code: String,
	status: String,
	payload: Dictionary = {},
	expected_revision: int = -1
) -> Dictionary:
	var codigo: String = normalizar_codigo_incidente(incident_code)
	if codigo.is_empty():
		return {}
	var st: String = status.strip_edges().to_lower()
	if not ESTADOS_INCIDENTE_VALIDOS.has(st):
		return {}
	var rev: int = obtener_revision_incidente(codigo) if expected_revision < 1 else expected_revision
	return {
		"incident_code": codigo,
		"status": st,
		"payload": payload.duplicate(true),
		"expected_revision": rev,
	}


func rehidratar_sesion() -> void:
	me()


func me() -> void:
	_encolar_peticion("me", "/api/session/me", HTTPClient.METHOD_GET, {})


func register(username: String, password: String) -> void:
	_encolar_peticion(
		"register",
		"/api/auth/register",
		HTTPClient.METHOD_POST,
		{"username": username.strip_edges(), "password": password}
	)


func login(username: String, password: String) -> void:
	_encolar_peticion(
		"login",
		"/api/auth/login",
		HTTPClient.METHOD_POST,
		{"username": username.strip_edges(), "password": password}
	)


func logout() -> void:
	_encolar_peticion("logout", "/api/auth/logout", HTTPClient.METHOD_POST, {})


func sync(story_patch: Dictionary = {}, incident_patch: Dictionary = {}) -> void:
	var cuerpo: Dictionary = {}
	if not story_patch.is_empty():
		cuerpo["story"] = story_patch.duplicate(true)
	if not incident_patch.is_empty():
		cuerpo["incident"] = incident_patch.duplicate(true)
	if cuerpo.is_empty():
		error_api.emit("sync", 400, "Se requiere al menos story o incident para sincronizar.")
		return
	_encolar_peticion("sync", "/api/progress/sync", HTTPClient.METHOD_PUT, cuerpo)


func refrescar_tras_conflicto() -> void:
	me()


func _encolar_peticion(operacion: String, ruta: String, metodo: HTTPClient.Method, body: Dictionary) -> void:
	_cola_peticiones.append({
		"operacion": operacion,
		"ruta": ruta,
		"metodo": metodo,
		"body": body,
	})
	_despachar_siguiente()


func _despachar_siguiente() -> void:
	if not _peticion_en_curso.is_empty() or _cola_peticiones.is_empty():
		return
	if _http == null:
		return

	var req: Dictionary = _cola_peticiones.pop_front()
	_peticion_en_curso = req

	var url: String = _url_base + str(req["ruta"])
	var metodo: HTTPClient.Method = req["metodo"] as HTTPClient.Method
	var body_dict: Dictionary = req["body"] as Dictionary
	var body_json: String = "" if metodo == HTTPClient.METHOD_GET else JSON.stringify(body_dict)

	var headers: PackedStringArray = PackedStringArray(["Accept: application/json"])
	if metodo != HTTPClient.METHOD_GET:
		headers.append("Content-Type: application/json")
	if not OS.has_feature("web"):
		headers.append("Origin: " + _url_base)
		if not _cookie_sesion_memoria.is_empty():
			headers.append("Cookie: %s=%s" % [NOMBRE_COOKIE_SESION, _cookie_sesion_memoria])

	var err: Error = _http.request(url, headers, metodo, body_json)
	if err != OK:
		var op: String = str(req["operacion"])
		_peticion_en_curso = {}
		error_api.emit(op, 0, "No se pudo iniciar la solicitud HTTP.")
		_despachar_siguiente()


func _on_request_completed(
	result: int,
	response_code: int,
	headers: PackedStringArray,
	body: PackedByteArray
) -> void:
	var req: Dictionary = _peticion_en_curso.duplicate(true)
	_peticion_en_curso = {}

	if result != HTTPRequest.RESULT_SUCCESS:
		error_api.emit(str(req.get("operacion", "desconocida")), 0, "Error de red al conectar con el servidor.")
		_despachar_siguiente()
		return

	var body_texto: String = body.get_string_from_utf8()
	_procesar_respuesta_http(
		str(req.get("operacion", "")),
		response_code,
		headers,
		body_texto,
		req.get("body", {}) as Dictionary
	)
	_despachar_siguiente()


func _procesar_respuesta_http(
	operacion: String,
	response_code: int,
	headers: PackedStringArray,
	body_texto: String,
	payload_enviado: Dictionary
) -> void:
	if not OS.has_feature("web"):
		_actualizar_cookie_desde_headers(headers)

	var parsed: Dictionary = {}
	if not body_texto.is_empty():
		var json_val: Variant = JSON.parse_string(body_texto)
		if json_val is Dictionary:
			parsed = json_val as Dictionary

	if response_code == 401 or (operacion == "me" and response_code == 403):
		_limpiar_estado_sesion()
		var msg_auth: String = str(parsed.get("error", "Sesión no válida o expirada."))
		autenticacion_requerida.emit(msg_auth)
		if operacion == "login":
			error_api.emit("login", response_code, msg_auth)
		return

	if operacion == "logout" and response_code >= 200 and response_code < 300:
		_limpiar_estado_sesion()
		sesion_cerrada.emit()
		return

	if operacion in ["register", "login", "me"] and response_code >= 200 and response_code < 300:
		_aplicar_snapshot_interno(parsed)
		_autenticado = not _usuario_actual.is_empty()
		if _autenticado:
			_guardar_cache_sesion_visual()
		sesion_actualizada.emit(obtener_ultimo_snapshot())
		return

	if operacion == "sync":
		if response_code >= 200 and response_code < 300:
			_aplicar_snapshot_interno(parsed)
			sincronizacion_completada.emit(obtener_ultimo_snapshot())
			return
		if response_code == 409:
			var remoto_raw: Variant = parsed.get("current", {})
			var estado_remoto: Dictionary = (remoto_raw as Dictionary).duplicate(true) if remoto_raw is Dictionary else {}
			conflicto_sincronizacion.emit(estado_remoto, payload_enviado.duplicate(true))
			return

	var msg_err: String = str(parsed.get("error", "Error HTTP %d" % response_code))
	if response_code == 429:
		var retry_after: String = _obtener_header(headers, "retry-after")
		if not retry_after.is_empty():
			msg_err = "%s (Reintenta en %ss)" % [msg_err, retry_after]
	error_api.emit(operacion, response_code, msg_err)


func _obtener_header(headers: PackedStringArray, nombre_buscado: String) -> String:
	var objetivo: String = nombre_buscado.to_lower()
	for h: String in headers:
		var sep: int = h.find(":")
		if sep <= 0:
			continue
		var nombre: String = h.substr(0, sep).strip_edges().to_lower()
		if nombre == objetivo:
			return h.substr(sep + 1).strip_edges()
	return ""


func _actualizar_cookie_desde_headers(headers: PackedStringArray) -> void:
	for h: String in headers:
		var sep: int = h.find(":")
		if sep <= 0:
			continue
		var nombre: String = h.substr(0, sep).strip_edges().to_lower()
		if nombre != "set-cookie":
			continue
		var valor: String = h.substr(sep + 1).strip_edges()
		if not valor.begins_with(NOMBRE_COOKIE_SESION + "="):
			continue
		var lower_val: String = valor.to_lower()
		if lower_val.find("max-age=0") != -1:
			_cookie_sesion_memoria = ""
			continue
		var fin: int = valor.find(";")
		var parte_kv: String = valor if fin == -1 else valor.substr(0, fin)
		var token: String = parte_kv.trim_prefix(NOMBRE_COOKIE_SESION + "=").strip_edges()
		if token.is_empty():
			_cookie_sesion_memoria = ""
		else:
			_cookie_sesion_memoria = token


func _aplicar_snapshot_interno(data: Dictionary) -> void:
	var user_raw: Variant = data.get("user", null)
	if user_raw is Dictionary:
		_usuario_actual = (user_raw as Dictionary).duplicate(true)
		var rol_raw: String = str(_usuario_actual.get("role", "user")).strip_edges().to_lower()
		user_role = "superadmin" if rol_raw == "superadmin" else "user"

	var story_raw: Variant = data.get("story", null)
	if story_raw is Dictionary:
		var story_dict: Dictionary = story_raw as Dictionary
		_revision_historia = maxi(1, int(story_dict.get("revision", _revision_historia)))

	var inc_raw: Variant = data.get("incidents", null)
	if inc_raw is Array:
		for item: Variant in inc_raw:
			if item is Dictionary:
				var d: Dictionary = item as Dictionary
				var codigo: String = normalizar_codigo_incidente(str(d.get("incident_id", d.get("incident_code", ""))))
				if not codigo.is_empty():
					_revisiones_incidentes[codigo] = maxi(1, int(d.get("revision", 1)))

	_ultimo_snapshot = data.duplicate(true)
	if not _ultimo_snapshot.has("user") and not _usuario_actual.is_empty():
		_ultimo_snapshot["user"] = _usuario_actual.duplicate(true)


func _guardar_cache_sesion_visual() -> void:
	# Snapshot no sensible solo para UX en nativo/APK; nunca guarda tokens, cookies ni claves.
	if OS.has_feature("web") or _usuario_actual.is_empty():
		return
	var datos: Dictionary = {
		"username": str(_usuario_actual.get("username", "")),
		"role": user_role if user_role in ["user", "superadmin"] else "user",
		"cached_at": int(Time.get_unix_time_from_system()),
	}
	if str(datos["username"]).is_empty():
		return
	_cache_sesion_visual = datos.duplicate(true)
	var archivo: FileAccess = FileAccess.open(RUTA_CACHE_SESION, FileAccess.WRITE)
	if archivo != null:
		archivo.store_string(JSON.stringify(datos))
		archivo.close()


func _cargar_cache_sesion_visual() -> Dictionary:
	if OS.has_feature("web") or not FileAccess.file_exists(RUTA_CACHE_SESION):
		return {}
	var archivo: FileAccess = FileAccess.open(RUTA_CACHE_SESION, FileAccess.READ)
	if archivo == null:
		return {}
	var texto: String = archivo.get_as_text()
	archivo.close()
	var parsed: Variant = JSON.parse_string(texto)
	if not (parsed is Dictionary):
		_limpiar_cache_sesion_visual()
		return {}
	var d: Dictionary = parsed as Dictionary
	var nombre: String = str(d.get("username", "")).strip_edges()
	var rol: String = str(d.get("role", "user")).strip_edges().to_lower()
	var cached_at: int = int(d.get("cached_at", 0))
	var ahora: int = int(Time.get_unix_time_from_system())
	if nombre.is_empty() or not (rol in ["user", "superadmin"]) or cached_at <= 0 or (ahora - cached_at) > TTL_CACHE_SESION_SEG:
		_limpiar_cache_sesion_visual()
		return {}
	return {
		"username": nombre,
		"role": rol,
		"cached_at": cached_at,
	}


func _limpiar_cache_sesion_visual() -> void:
	_cache_sesion_visual = {}
	if not OS.has_feature("web") and FileAccess.file_exists(RUTA_CACHE_SESION):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RUTA_CACHE_SESION))


func _limpiar_estado_sesion() -> void:
	_cookie_sesion_memoria = ""
	_autenticado = false
	user_role = ""
	_usuario_actual = {}
	_ultimo_snapshot = {}
	_revision_historia = 1
	_revisiones_incidentes = {
		"hospital": 1,
		"empresa": 1,
		"electrica": 1,
		"aeroespacial": 1,
	}
	_limpiar_cache_sesion_visual()
