extends Node

enum AuthState {
	UNKNOWN,
	UNAUTHENTICATED,
	AUTHENTICATED,
	OFFLINE,
}

enum SyncState {
	IDLE,
	SYNCING,
	SYNCED,
	PENDING,
	CONFLICT,
	ERROR,
}

signal auth_state_changed(new_state: AuthState, user: Dictionary)
signal sync_state_changed(new_state: SyncState, detalle: String)
signal session_loaded(snapshot: Dictionary)
signal sync_succeeded(snapshot: Dictionary)
signal sync_conflict(server_snapshot: Dictionary, pending_payload: Dictionary)
signal request_failed(endpoint: String, status_code: int, message: String, is_network_error: bool)
signal liga_ranking_loaded(oleada_id: String, rows: Array)
signal liga_attempt_started(payload: Dictionary)
signal liga_submission_accepted(oleada_id: String, result: Dictionary)
signal admin_overview_loaded(data: Dictionary)
signal admin_users_loaded(data: Dictionary)
signal admin_user_updated(user_id: String, result: Dictionary)
signal password_changed(result: Dictionary)

const SESSION_CACHE_PATH: String = "user://session_cache.dat"
const SESSION_CACHE_SALT: String = "pq_session_v1_quimera"
const POOL_SIZE: int = 3
const WEB_TIMEOUT_SEC: float = 8.0
const NATIVE_TIMEOUT_SEC: float = 10.0
const MAX_RETRIES: int = 3
const RETRY_BASE_DELAY_SEC: float = 0.6

const RETRYABLE_STATUS_CODES: Array[int] = [429, 502, 503, 504]
const NON_RETRYABLE_STATUS_CODES: Array[int] = [400, 401, 403, 409]

const INCIDENT_LOCAL_TO_API: Dictionary = {
	"incidente_01": "hospital",
	"incidente_02": "empresa",
	"incidente_03": "electrica",
	"incidente_04": "aeroespacial",
}

const INCIDENT_API_TO_LOCAL: Dictionary = {
	"hospital": "incidente_01",
	"empresa": "incidente_02",
	"electrica": "incidente_03",
	"aeroespacial": "incidente_04",
}

var _base_url: String = ""
var _auth_state: AuthState = AuthState.UNKNOWN
var _sync_state: SyncState = SyncState.IDLE
var _current_user: Dictionary = {}
var _session_token: String = ""
var _session_epoch: int = 0
var _next_request_id: int = 1

var _pool: Array[Dictionary] = []
var _request_queue: Array[Dictionary] = []
var _is_web: bool = false


static func incident_id_to_api(local_id: String) -> String:
	return str(INCIDENT_LOCAL_TO_API.get(local_id, local_id))


static func api_id_to_incident(api_id: String) -> String:
	return str(INCIDENT_API_TO_LOCAL.get(api_id, api_id))


static func is_valid_username(username: String) -> bool:
	var regex: RegEx = RegEx.new()
	if regex.compile("^[A-Za-z0-9_.-]{3,24}$") != OK:
		return false
	return regex.search(username) != null


static func is_valid_password(password: String) -> bool:
	var length: int = password.length()
	return length >= 10 and length <= 128


func _ready() -> void:
	_is_web = OS.has_feature("web")
	if _is_web and _base_url.is_empty():
		var origin_val: Variant = JavaScriptBridge.eval("window.location.origin", true)
		if origin_val is String:
			_base_url = (origin_val as String).strip_edges().trim_suffix("/")
	elif not _is_web and OS.is_debug_build() and _base_url.is_empty():
		_base_url = "http://localhost:3000"
	_inicializar_pool()
	if not _is_web:
		_cargar_token_nativo()


func configure(base_url: String) -> void:
	_base_url = base_url.strip_edges().trim_suffix("/")


func get_base_url() -> String:
	return _base_url


func is_authenticated() -> bool:
	return _auth_state == AuthState.AUTHENTICATED and not _current_user.is_empty()


func is_superadmin() -> bool:
	return is_authenticated() and str(_current_user.get("role", "")) == "superadmin"


func get_current_user() -> Dictionary:
	return _current_user.duplicate(true)


func get_auth_state() -> AuthState:
	return _auth_state


func get_sync_state() -> SyncState:
	return _sync_state


func register(username: String, password: String) -> void:
	var clean_user: String = username.strip_edges()
	if not is_valid_username(clean_user):
		request_failed.emit("/api/auth/register", 400, "Usuario inválido (3-24 chars: letras, números, _, ., -).", false)
		return
	if not is_valid_password(password):
		request_failed.emit("/api/auth/register", 400, "La contraseña debe tener entre 10 y 128 caracteres.", false)
		return

	_session_epoch += 1
	var body: Dictionary = {
		"username": clean_user,
		"password": password,
	}
	_enqueue_request({
		"endpoint": "/api/auth/register",
		"method": HTTPClient.METHOD_POST,
		"body": body,
		"tag": "auth",
		"kind": "register",
		"include_native_header": not _is_web,
		"epoch": _session_epoch,
		"attempt": 0,
	})


func login(username: String, password: String) -> void:
	var clean_user: String = username.strip_edges()
	if not is_valid_username(clean_user):
		request_failed.emit("/api/auth/login", 400, "Usuario inválido (3-24 chars: letras, números, _, ., -).", false)
		return
	if not is_valid_password(password):
		request_failed.emit("/api/auth/login", 400, "La contraseña debe tener entre 10 y 128 caracteres.", false)
		return

	_session_epoch += 1
	var body: Dictionary = {
		"username": clean_user,
		"password": password,
	}
	_enqueue_request({
		"endpoint": "/api/auth/login",
		"method": HTTPClient.METHOD_POST,
		"body": body,
		"tag": "auth",
		"kind": "login",
		"include_native_header": not _is_web,
		"epoch": _session_epoch,
		"attempt": 0,
	})


func logout() -> void:
	var prev_token: String = _session_token
	_session_epoch += 1
	cancel_active_requests("sync")
	cancel_active_requests("auth")

	_current_user = {}
	_session_token = ""
	if not _is_web:
		_borrar_token_nativo()

	_set_auth_state(AuthState.UNAUTHENTICATED)
	_set_sync_state(SyncState.IDLE, "Sesión cerrada")
	var gp: Node = get_node_or_null("/root/GestorProgreso")
	if gp != null and gp.has_method("limpiar_sesion_local"):
		gp.call("limpiar_sesion_local")

	if _is_api_configured():
		var headers_extra: Array[String] = []
		if not _is_web and not prev_token.is_empty():
			headers_extra.append("Authorization: Bearer %s" % prev_token)
		_enqueue_request({
			"endpoint": "/api/auth/logout",
			"method": HTTPClient.METHOD_POST,
			"body": {},
			"tag": "logout",
			"kind": "logout",
			"extra_headers": headers_extra,
			"skip_auth_header": true,
			"epoch": _session_epoch,
			"attempt": 0,
		})


func fetch_me() -> void:
	if not _is_api_configured():
		if _current_user.is_empty():
			_set_auth_state(AuthState.OFFLINE)
		return
	if not _is_web and _session_token.is_empty():
		_set_auth_state(AuthState.UNAUTHENTICATED)
		return

	_enqueue_request({
		"endpoint": "/api/session/me",
		"method": HTTPClient.METHOD_GET,
		"body": null,
		"tag": "auth",
		"kind": "me",
		"epoch": _session_epoch,
		"attempt": 0,
	})


func sync_progress(story_patch: Dictionary, incident_patch: Dictionary) -> void:
	var payload: Dictionary = {}
	if not story_patch.is_empty():
		payload["story"] = story_patch.duplicate(true)
	if not incident_patch.is_empty():
		if incident_patch.has("incident_code") or incident_patch.has("incident_id"):
			payload["incident"] = incident_patch.duplicate(true)
		else:
			payload["incidents"] = incident_patch.duplicate(true)
	if payload.is_empty():
		return

	if not _is_api_configured():
		_set_sync_state(SyncState.PENDING, "API no configurada (modo local)")
		return

	if not is_authenticated():
		_set_sync_state(SyncState.PENDING, "Sin sesión activa")
		return

	# Coalescing: si ya hay un sync pendiente en cola, fusionar el parche
	for queued: Dictionary in _request_queue:
		if str(queued.get("kind", "")) == "sync" and int(queued.get("epoch", -1)) == _session_epoch:
			queued["body"] = _coalescer_sync_payload(queued.get("body", {}), payload)
			_set_sync_state(SyncState.PENDING, "Cambios agrupados para sincronizar")
			return

	_set_sync_state(SyncState.PENDING, "Pendiente de sincronizar")
	_enqueue_request({
		"endpoint": "/api/progress/sync",
		"method": HTTPClient.METHOD_PUT,
		"body": payload,
		"tag": "sync",
		"kind": "sync",
		"epoch": _session_epoch,
		"attempt": 0,
	})


func cancel_active_requests(tag: String = "") -> void:
	var filtrar_por_tag: bool = not tag.is_empty()
	if not filtrar_por_tag:
		_request_queue.clear()
	else:
		var filtrada: Array[Dictionary] = []
		for job: Dictionary in _request_queue:
			if str(job.get("tag", "")) != tag:
				filtrada.append(job)
		_request_queue = filtrada

	for slot: Dictionary in _pool:
		if not bool(slot.get("busy", false)):
			continue
		var slot_job: Dictionary = slot.get("job", {})
		if filtrar_por_tag and str(slot_job.get("tag", "")) != tag:
			continue
		var http: HTTPRequest = slot.get("node") as HTTPRequest
		if is_instance_valid(http):
			http.cancel_request()
		slot["busy"] = false
		slot["request_id"] = 0
		slot["job"] = {}

	call_deferred("_bombear_cola")


func fetch_liga_ranking(oleada_id: String, limit: int = 20, offset: int = 0) -> void:
	var clean_oleada: String = oleada_id.strip_edges()
	var safe_limit: int = clampi(limit, 1, 100)
	var safe_offset: int = maxi(0, offset)
	var endpoint: String = "/api/liga/ranking?oleada_id=%s&limit=%d&offset=%d" % [
		clean_oleada.uri_encode(),
		safe_limit,
		safe_offset,
	]

	if clean_oleada.is_empty():
		call_deferred("emit_signal", "request_failed", endpoint, 400, "oleada_id requerido.", false)
		return

	if not _is_api_configured():
		call_deferred("emit_signal", "request_failed", endpoint, 0, "API no configurada (modo local).", true)
		return

	_enqueue_request({
		"endpoint": endpoint,
		"method": HTTPClient.METHOD_GET,
		"body": null,
		"tag": "liga",
		"kind": "liga_ranking",
		"oleada_id": clean_oleada,
		"epoch": _session_epoch,
		"attempt": 0,
	})


func start_liga_attempt(oleada_id: String) -> void:
	var clean_oleada: String = oleada_id.strip_edges()
	var endpoint: String = "/api/liga/start"

	if clean_oleada.is_empty():
		call_deferred("emit_signal", "request_failed", endpoint, 400, "oleada_id requerido.", false)
		return

	if not _is_api_configured():
		call_deferred("emit_signal", "request_failed", endpoint, 0, "API no configurada (modo local).", true)
		return

	if not is_authenticated():
		call_deferred("emit_signal", "request_failed", endpoint, 401, "Sesión requerida para iniciar un intento en la Liga.", false)
		return

	_enqueue_request({
		"endpoint": endpoint,
		"method": HTTPClient.METHOD_POST,
		"body": {"oleada_id": clean_oleada},
		"tag": "liga_start",
		"kind": "liga_start",
		"oleada_id": clean_oleada,
		"epoch": _session_epoch,
		"attempt": 0,
	})


func submit_liga_attempt(oleada_id: String, payload: Dictionary) -> void:
	var clean_oleada: String = oleada_id.strip_edges()
	var endpoint: String = "/api/liga/submit"

	if clean_oleada.is_empty():
		call_deferred("emit_signal", "request_failed", endpoint, 400, "oleada_id requerido.", false)
		return

	if not _is_api_configured():
		call_deferred("emit_signal", "request_failed", endpoint, 0, "API no configurada (modo local).", true)
		return

	if not is_authenticated():
		call_deferred("emit_signal", "request_failed", endpoint, 401, "Sesión requerida para enviar resultados a la Liga.", false)
		return

	var body: Dictionary = payload.duplicate(true)
	body["oleada_id"] = clean_oleada
	var idem_key: String = str(body.get("idempotency_key", "")).strip_edges()
	if idem_key.is_empty():
		idem_key = _generar_idempotency_key()
	body["idempotency_key"] = idem_key

	var headers_extra: Array[String] = ["Idempotency-Key: %s" % idem_key]
	_enqueue_request({
		"endpoint": endpoint,
		"method": HTTPClient.METHOD_POST,
		"body": body,
		"extra_headers": headers_extra,
		"tag": "liga_submit",
		"kind": "liga_submit",
		"oleada_id": clean_oleada,
		"epoch": _session_epoch,
		"attempt": 0,
	})


func fetch_admin_overview() -> void:
	var endpoint: String = "/api/admin/overview"
	if not _is_api_configured():
		call_deferred("emit_signal", "request_failed", endpoint, 0, "API no configurada (modo local).", true)
		return
	if not is_authenticated():
		call_deferred("emit_signal", "request_failed", endpoint, 401, "Sesión requerida.", false)
		return
	if not is_superadmin():
		call_deferred("emit_signal", "request_failed", endpoint, 403, "Acceso denegado: requiere rol superadmin.", false)
		return

	_enqueue_request({
		"endpoint": endpoint,
		"method": HTTPClient.METHOD_GET,
		"body": null,
		"tag": "admin",
		"kind": "admin_overview",
		"epoch": _session_epoch,
		"attempt": 0,
	})


func fetch_admin_users(search: String = "", limit: int = 50, offset: int = 0) -> void:
	var safe_limit: int = clampi(limit, 1, 200)
	var safe_offset: int = maxi(0, offset)
	var clean_search: String = search.strip_edges()
	var endpoint: String = "/api/admin/users?search=%s&limit=%d&offset=%d" % [
		clean_search.uri_encode(),
		safe_limit,
		safe_offset,
	]

	if not _is_api_configured():
		call_deferred("emit_signal", "request_failed", endpoint, 0, "API no configurada (modo local).", true)
		return
	if not is_authenticated():
		call_deferred("emit_signal", "request_failed", endpoint, 401, "Sesión requerida.", false)
		return
	if not is_superadmin():
		call_deferred("emit_signal", "request_failed", endpoint, 403, "Acceso denegado: requiere rol superadmin.", false)
		return

	_enqueue_request({
		"endpoint": endpoint,
		"method": HTTPClient.METHOD_GET,
		"body": null,
		"tag": "admin",
		"kind": "admin_users",
		"epoch": _session_epoch,
		"attempt": 0,
	})


func update_admin_user(user_id: String, patch: Dictionary) -> void:
	var clean_id: String = user_id.strip_edges()
	var endpoint: String = "/api/admin/users/%s" % clean_id.uri_encode()
	if clean_id.is_empty():
		call_deferred("emit_signal", "request_failed", "/api/admin/users", 400, "ID de usuario requerido.", false)
		return
	if not _is_api_configured():
		call_deferred("emit_signal", "request_failed", endpoint, 0, "API no configurada (modo local).", true)
		return
	if not is_authenticated():
		call_deferred("emit_signal", "request_failed", endpoint, 401, "Sesión requerida.", false)
		return
	if not is_superadmin():
		call_deferred("emit_signal", "request_failed", endpoint, 403, "Acceso denegado: requiere rol superadmin.", false)
		return

	_enqueue_request({
		"endpoint": endpoint,
		"method": HTTPClient.METHOD_PATCH,
		"body": patch.duplicate(true),
		"tag": "admin",
		"kind": "admin_update_user",
		"user_id": clean_id,
		"epoch": _session_epoch,
		"attempt": 0,
	})


func change_password(current_password: String, new_password: String) -> void:
	var endpoint: String = "/api/auth/change-password"
	if not _is_api_configured():
		call_deferred("emit_signal", "request_failed", endpoint, 0, "API no configurada (modo local).", true)
		return
	if not is_authenticated():
		call_deferred("emit_signal", "request_failed", endpoint, 401, "Sesión requerida.", false)
		return
	if current_password.is_empty():
		call_deferred("emit_signal", "request_failed", endpoint, 400, "Ingresa la contraseña actual.", false)
		return
	if not is_valid_password(new_password):
		call_deferred("emit_signal", "request_failed", endpoint, 400, "La nueva contraseña debe tener entre 10 y 128 caracteres.", false)
		return

	_enqueue_request({
		"endpoint": endpoint,
		"method": HTTPClient.METHOD_POST,
		"body": {
			"current_password": current_password,
			"new_password": new_password,
		},
		"tag": "auth",
		"kind": "change_password",
		"epoch": _session_epoch,
		"attempt": 0,
	})


func _generar_idempotency_key() -> String:
	var crypto: Crypto = Crypto.new()
	var bytes: PackedByteArray = crypto.generate_random_bytes(16)
	if bytes.size() == 16:
		bytes[6] = (bytes[6] & 0x0f) | 0x40
		bytes[8] = (bytes[8] & 0x3f) | 0x80
		var h: String = bytes.hex_encode()
		return "%s-%s-%s-%s-%s" % [
			h.substr(0, 8),
			h.substr(8, 4),
			h.substr(12, 4),
			h.substr(16, 4),
			h.substr(20, 12),
		]
	return "liga-%d-%d" % [int(Time.get_unix_time_from_system() * 1000.0), randi()]


func _inicializar_pool() -> void:
	for i: int in range(POOL_SIZE):
		var http: HTTPRequest = HTTPRequest.new()
		http.name = "ApiHttpSlot_%d" % i
		http.timeout = WEB_TIMEOUT_SEC if _is_web else NATIVE_TIMEOUT_SEC
		add_child(http)
		var slot_index: int = i
		http.request_completed.connect(_on_request_completed.bind(slot_index))
		_pool.append({
			"node": http,
			"busy": false,
			"request_id": 0,
			"job": {},
		})


func _is_api_configured() -> bool:
	if _is_web:
		return true
	return not _base_url.is_empty()


func _set_auth_state(new_state: AuthState) -> void:
	if _auth_state == new_state and new_state != AuthState.AUTHENTICATED:
		return
	_auth_state = new_state
	auth_state_changed.emit(_auth_state, get_current_user())


func _set_sync_state(new_state: SyncState, detalle: String = "") -> void:
	_sync_state = new_state
	sync_state_changed.emit(_sync_state, detalle)


func _enqueue_request(job: Dictionary) -> void:
	_request_queue.append(job)
	call_deferred("_bombear_cola")


func _tag_en_curso(tag: String) -> bool:
	if tag != "auth" and tag != "sync":
		return false
	for slot: Dictionary in _pool:
		if not bool(slot.get("busy", false)):
			continue
		var slot_job: Dictionary = slot.get("job", {})
		if str(slot_job.get("tag", "")) == tag:
			return true
	return false


func _obtener_slot_libre() -> int:
	for i: int in range(_pool.size()):
		if not bool(_pool[i].get("busy", false)):
			return i
	return -1


func _bombear_cola() -> void:
	if _request_queue.is_empty():
		return

	var idx: int = 0
	while idx < _request_queue.size():
		var slot_idx: int = _obtener_slot_libre()
		if slot_idx == -1:
			return
		var job: Dictionary = _request_queue[idx]
		var tag: String = str(job.get("tag", ""))
		if _tag_en_curso(tag):
			idx += 1
			continue
		_request_queue.remove_at(idx)
		_despachar_job(slot_idx, job)


func _despachar_job(slot_idx: int, job: Dictionary) -> void:
	var slot: Dictionary = _pool[slot_idx]
	var http: HTTPRequest = slot.get("node") as HTTPRequest
	if not is_instance_valid(http):
		return

	var endpoint: String = str(job.get("endpoint", ""))
	if not _is_api_configured():
		_set_auth_state(AuthState.OFFLINE)
		if str(job.get("kind", "")) == "sync":
			_set_sync_state(SyncState.PENDING, "API no configurada")
		request_failed.emit(endpoint, 0, "API no configurada", true)
		return

	var req_id: int = _next_request_id
	_next_request_id += 1
	slot["busy"] = true
	slot["request_id"] = req_id
	slot["job"] = job

	if str(job.get("kind", "")) == "sync":
		_set_sync_state(SyncState.SYNCING, "Sincronizando con la nube...")

	var url: String = _base_url + endpoint
	var method: int = int(job.get("method", HTTPClient.METHOD_GET))
	var headers: PackedStringArray = PackedStringArray()
	headers.append("Accept: application/json")

	if bool(job.get("include_native_header", false)):
		headers.append("X-Client-Platform: native")

	if not bool(job.get("skip_auth_header", false)) and not _is_web and not _session_token.is_empty():
		headers.append("Authorization: Bearer %s" % _session_token)

	var extra_raw: Variant = job.get("extra_headers", [])
	if extra_raw is Array:
		for h: Variant in extra_raw:
			headers.append(str(h))

	var body_text: String = ""
	var body_raw: Variant = job.get("body", null)
	if body_raw != null and method != HTTPClient.METHOD_GET:
		headers.append("Content-Type: application/json")
		body_text = JSON.stringify(body_raw)

	var err: Error = http.request(url, headers, method, body_text)
	if err != OK:
		slot["busy"] = false
		slot["request_id"] = 0
		slot["job"] = {}
		_manejar_fallo(job, 0, "Error iniciando solicitud HTTP (%d)" % err, true)
		call_deferred("_bombear_cola")


func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray, slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= _pool.size():
		return
	var slot: Dictionary = _pool[slot_idx]
	var job: Dictionary = slot.get("job", {})
	slot["busy"] = false
	slot["request_id"] = 0
	slot["job"] = {}

	if job.is_empty():
		call_deferred("_bombear_cola")
		return

	var job_epoch: int = int(job.get("epoch", -1))
	var kind: String = str(job.get("kind", ""))
	if kind != "logout" and job_epoch != _session_epoch:
		call_deferred("_bombear_cola")
		return

	var is_network_error: bool = result != HTTPRequest.RESULT_SUCCESS
	var raw_text: String = body.get_string_from_utf8()
	var parsed: Variant = JSON.parse_string(raw_text) if not raw_text.is_empty() else null

	if is_network_error:
		_manejar_fallo(job, response_code, _mensaje_error_red(result), true)
		call_deferred("_bombear_cola")
		return

	if response_code >= 200 and response_code < 300:
		var data: Dictionary = parsed as Dictionary if parsed is Dictionary else {}
		_manejar_exito(job, data)
		call_deferred("_bombear_cola")
		return

	var msg: String = _extraer_mensaje_error(parsed, response_code)
	if kind == "sync" and response_code == 409:
		var current_snapshot: Dictionary = {}
		if parsed is Dictionary:
			var curr_raw: Variant = (parsed as Dictionary).get("current", {})
			if curr_raw is Dictionary:
				current_snapshot = (curr_raw as Dictionary).duplicate(true)
		var pending_payload: Dictionary = job.get("body", {})
		_set_sync_state(SyncState.CONFLICT, msg)
		sync_conflict.emit(current_snapshot, pending_payload)
		call_deferred("_bombear_cola")
		return

	_manejar_fallo(job, response_code, msg, false)
	call_deferred("_bombear_cola")


func _manejar_exito(job: Dictionary, data: Dictionary) -> void:
	var kind: String = str(job.get("kind", ""))
	match kind:
		"login", "register":
			_aplicar_datos_sesion(data)
			session_loaded.emit(data.duplicate(true))
		"me":
			_aplicar_datos_sesion(data)
			session_loaded.emit(data.duplicate(true))
		"sync":
			_set_sync_state(SyncState.SYNCED, "Sincronizado")
			sync_succeeded.emit(data.duplicate(true))
		"liga_ranking":
			var entries: Array = []
			var entries_raw: Variant = data.get("entries", [])
			if entries_raw is Array:
				entries = (entries_raw as Array).duplicate(true)
			var resp_oleada: String = str(data.get("oleada_id", job.get("oleada_id", "")))
			liga_ranking_loaded.emit(resp_oleada, entries)
		"liga_start":
			var start_result: Dictionary = data.duplicate(true)
			if not start_result.has("ok"):
				start_result["ok"] = true
			liga_attempt_started.emit(start_result)
		"liga_submit":
			var resp_oleada: String = str(job.get("oleada_id", ""))
			var result: Dictionary = data.duplicate(true)
			if not result.has("ok"):
				result["ok"] = true
			liga_submission_accepted.emit(resp_oleada, result)
		"admin_overview":
			admin_overview_loaded.emit(data.duplicate(true))
		"admin_users":
			admin_users_loaded.emit(data.duplicate(true))
		"admin_update_user":
			var target_id: String = str(job.get("user_id", ""))
			var result: Dictionary = data.duplicate(true)
			if not result.has("ok"):
				result["ok"] = true
			admin_user_updated.emit(target_id, result)
		"change_password":
			var result: Dictionary = data.duplicate(true)
			if not result.has("ok"):
				result["ok"] = true
			_current_user["must_change_password"] = false
			auth_state_changed.emit(_auth_state, get_current_user())
			password_changed.emit(result)
		"logout":
			pass


func _aplicar_datos_sesion(data: Dictionary) -> void:
	var user_raw: Variant = data.get("user", {})
	if user_raw is Dictionary:
		_current_user = (user_raw as Dictionary).duplicate(true)
	elif data.has("username") or data.has("id"):
		_current_user = {
			"id": data.get("id", ""),
			"username": data.get("username", ""),
			"role": data.get("role", "player"),
			"must_change_password": bool(data.get("must_change_password", false)),
		}

	if not _is_web:
		var token_raw: Variant = data.get("session_token", "")
		if token_raw is String and not (token_raw as String).is_empty():
			_session_token = token_raw as String
			_guardar_token_nativo(_session_token)

	_set_auth_state(AuthState.AUTHENTICATED)


func _manejar_fallo(job: Dictionary, status_code: int, message: String, is_network_error: bool) -> void:
	var endpoint: String = str(job.get("endpoint", ""))
	var kind: String = str(job.get("kind", ""))
	var attempt: int = int(job.get("attempt", 0))

	if kind == "logout":
		return

	var debe_reintentar: bool = false
	if is_network_error:
		debe_reintentar = attempt < MAX_RETRIES - 1
	elif not NON_RETRYABLE_STATUS_CODES.has(status_code) and RETRYABLE_STATUS_CODES.has(status_code):
		debe_reintentar = attempt < MAX_RETRIES - 1

	if debe_reintentar:
		var next_job: Dictionary = job.duplicate(true)
		next_job["attempt"] = attempt + 1
		var delay: float = RETRY_BASE_DELAY_SEC * pow(2.0, float(attempt))
		var expected_epoch: int = int(job.get("epoch", _session_epoch))
		var timer: SceneTreeTimer = get_tree().create_timer(delay)
		timer.timeout.connect(func() -> void:
			if expected_epoch != _session_epoch:
				return
			_enqueue_request(next_job)
		)
		return

	if status_code == 401 and (kind == "me" or kind == "sync" or kind == "liga_start" or kind == "liga_submit" or kind == "admin_overview" or kind == "admin_users" or kind == "admin_update_user"):
		_current_user = {}
		_session_token = ""
		if not _is_web:
			_borrar_token_nativo()
		_set_auth_state(AuthState.UNAUTHENTICATED)

	if is_network_error:
		if kind == "me" or kind == "login" or kind == "register":
			_set_auth_state(AuthState.OFFLINE)
		if kind == "sync":
			_set_sync_state(SyncState.PENDING, "Sin conexión — guardado local")
	elif kind == "sync":
		_set_sync_state(SyncState.ERROR, message)

	if endpoint.begins_with("/api/auth/"):
		push_warning("ApiClient fallo %s (HTTP %d, red=%s): %s" % [endpoint, status_code, str(is_network_error), message])

	request_failed.emit(endpoint, status_code, message, is_network_error)


func _coalescer_sync_payload(existente: Dictionary, nuevo: Dictionary) -> Dictionary:
	var resultado: Dictionary = existente.duplicate(true)

	var story_actual: Dictionary = {}
	if resultado.get("story") is Dictionary:
		story_actual = (resultado["story"] as Dictionary).duplicate(true)
	if nuevo.get("story") is Dictionary:
		var story_nuevo: Dictionary = nuevo["story"] as Dictionary
		for key: Variant in story_nuevo.keys():
			story_actual[key] = story_nuevo[key]
	resultado["story"] = story_actual

	if nuevo.has("incident") and nuevo.get("incident") is Dictionary:
		resultado["incident"] = (nuevo["incident"] as Dictionary).duplicate(true)

	var inc_actual: Dictionary = {}
	if resultado.get("incidents") is Dictionary:
		inc_actual = (resultado["incidents"] as Dictionary).duplicate(true)
	if nuevo.get("incidents") is Dictionary:
		var inc_nuevo: Dictionary = nuevo["incidents"] as Dictionary
		for key: Variant in inc_nuevo.keys():
			if inc_actual.has(key) and inc_actual[key] is Dictionary and inc_nuevo[key] is Dictionary:
				var merged_inc: Dictionary = (inc_actual[key] as Dictionary).duplicate(true)
				var incoming_inc: Dictionary = inc_nuevo[key] as Dictionary
				for sub_key: Variant in incoming_inc.keys():
					merged_inc[sub_key] = incoming_inc[sub_key]
				inc_actual[key] = merged_inc
			else:
				inc_actual[key] = inc_nuevo[key]
	if not inc_actual.is_empty():
		resultado["incidents"] = inc_actual
	return resultado


func _extraer_mensaje_error(parsed: Variant, status_code: int) -> String:
	if parsed is Dictionary:
		var d: Dictionary = parsed as Dictionary
		if d.has("error") and d["error"] is String:
			return d["error"] as String
		if d.has("message") and d["message"] is String:
			return d["message"] as String
	return "Error HTTP %d" % status_code


func _mensaje_error_red(result: int) -> String:
	match result:
		HTTPRequest.RESULT_TIMEOUT:
			return "Tiempo de espera agotado."
		HTTPRequest.RESULT_CANT_CONNECT, HTTPRequest.RESULT_CANT_RESOLVE:
			return "No se pudo conectar con el servidor."
		HTTPRequest.RESULT_TLS_HANDSHAKE_ERROR:
			return "Error de conexión segura (TLS)."
		_:
			return "Error de red (%d)." % result


func _obtener_clave_cache() -> String:
	var uid: String = OS.get_unique_id()
	if uid.is_empty():
		uid = "godot_local_device"
	return ("%s::%s" % [SESSION_CACHE_SALT, uid]).sha256_text()


func _guardar_token_nativo(token: String) -> void:
	if token.is_empty():
		return
	var f: FileAccess = FileAccess.open_encrypted_with_pass(SESSION_CACHE_PATH, FileAccess.WRITE, _obtener_clave_cache())
	if f == null:
		return
	f.store_string(JSON.stringify({
		"session_token": token,
		"updated_at": int(Time.get_unix_time_from_system()),
	}))
	f.close()


func _cargar_token_nativo() -> void:
	if not FileAccess.file_exists(SESSION_CACHE_PATH):
		return
	var f: FileAccess = FileAccess.open_encrypted_with_pass(SESSION_CACHE_PATH, FileAccess.READ, _obtener_clave_cache())
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		var token_raw: Variant = (parsed as Dictionary).get("session_token", "")
		if token_raw is String:
			_session_token = token_raw as String


func _borrar_token_nativo() -> void:
	if FileAccess.file_exists(SESSION_CACHE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SESSION_CACHE_PATH))
