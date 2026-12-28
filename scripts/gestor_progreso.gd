extends Node

const DatosIncidentesScript = preload("res://scripts/datos_incidentes.gd")

signal progreso_actualizado
signal intrusion_completada
signal vidas_agotadas
signal conflicto_sync_detectado(server_snapshot: Dictionary, local_snapshot: Dictionary)

const RUTA_GUARDADO: String = "user://progreso_quimera_v2.cfg"
const RUTA_GUARDADO_JSON: String = "user://progreso_quimera.json"
const RUTA_SYNC_QUEUE: String = "user://sync_queue.json"
const RUTA_BACKUP_PRE_SYNC: String = "user://progreso_backup_pre_sync.cfg"
const SYNC_DEBOUNCE_SEC: float = 1.5
const DIA_MINIMO: int = 1
const DIA_MAXIMO: int = 7
const VELOCIDAD_MIN: float = 0.25
const VELOCIDAD_MAX: float = 12.0
const INTRUSION_MIN: float = 0.0
const INTRUSION_MAX: float = 100.0
const VIDAS_POR_DEFECTO: int = 3
const INCIDENTE_INICIAL: String = "incidente_01"

var dia_actual: int = 1
var modo_instructor: bool = true
var velocidad_intrusion: float = 0.0
var progreso_intrusion: float = 0.0
var integridad_heredada: int = 100
var amenaza_heredada: int = 0
var tiene_estado_heredado: bool = false
var pasos_completados: Dictionary = {}

var incidentes_desbloqueados: Array[String] = [INCIDENTE_INICIAL]
var incidentes_completados: Array[String] = []
var vidas_maximas: int = VIDAS_POR_DEFECTO
var vidas_actuales: int = VIDAS_POR_DEFECTO
var incidente_actual: String = ""

var _sync_queue: Dictionary = {
	"user_id": "",
	"story_revision": 0,
	"incident_revisions": {},
	"dirty": false,
	"updated_at": 0,
}
var _sync_timer: Timer = null
var _ultimo_conflicto_servidor: Dictionary = {}
var _api_conectada: bool = false


func _ready() -> void:
	_cargar_cola_sync()
	_sync_timer = Timer.new()
	_sync_timer.name = "SyncDebounceTimer"
	_sync_timer.one_shot = true
	_sync_timer.wait_time = SYNC_DEBOUNCE_SEC
	add_child(_sync_timer)
	_sync_timer.timeout.connect(_on_sync_debounce_timeout)
	call_deferred("_conectar_api_client")


func _ready() -> void:
	call_deferred("_conectar_api_remota")


func _conectar_api_remota() -> void:
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null:
		return
	if api.has_signal("sesion_actualizada") and not api.is_connected("sesion_actualizada", _aplicar_snapshot_remoto):
		api.connect("sesion_actualizada", _aplicar_snapshot_remoto)
	if api.has_signal("sincronizacion_completada") and not api.is_connected("sincronizacion_completada", _aplicar_snapshot_remoto):
		api.connect("sincronizacion_completada", _aplicar_snapshot_remoto)
	if api.has_signal("conflicto_sincronizacion") and not api.is_connected("conflicto_sincronizacion", _on_conflicto_sincronizacion):
		api.connect("conflicto_sincronizacion", _on_conflicto_sincronizacion)


func _aplicar_snapshot_remoto(snapshot: Dictionary) -> void:
	var cambio: bool = false
	var story_raw: Variant = snapshot.get("story", null)
	if story_raw is Dictionary:
		var story_dict: Dictionary = story_raw as Dictionary
		var dia_remoto: int = clampi(int(story_dict.get("current_day", dia_actual)), DIA_MINIMO, DIA_MAXIMO)
		if dia_remoto != dia_actual:
			dia_actual = dia_remoto
			cambio = true

	var inc_raw: Variant = snapshot.get("incidents", null)
	if inc_raw is Array:
		var api: Node = get_node_or_null("/root/ApiClient")
		var mapa: Dictionary = api.get("MAPA_CODIGO_A_ID") as Dictionary if api != null else {}
		for item: Variant in inc_raw:
			if not (item is Dictionary):
				continue
			var d: Dictionary = item as Dictionary
			var codigo: String = str(d.get("incident_id", d.get("incident_code", "")))
			var id_local: String = str(mapa.get(codigo, ""))
			if id_local.is_empty():
				continue
			if str(d.get("status", "")) == "completed" and not incidentes_completados.has(id_local):
				incidentes_completados.append(id_local)
				var sig: String = DatosIncidentesScript.obtener_siguiente_id(id_local)
				if not sig.is_empty():
					desbloquear_incidente(sig)
				cambio = true

	if cambio:
		guardar_progreso()
		progreso_actualizado.emit()


func _on_conflicto_sincronizacion(_estado_remoto: Dictionary, _payload_local: Dictionary) -> void:
	var api: Node = get_node_or_null("/root/ApiClient")
	if api != null and api.has_method("refrescar_tras_conflicto"):
		api.call("refrescar_tras_conflicto")


func sincronizar_historia_remota(
	integridad: int,
	flujo: float,
	rastro: String = "[RASTRO S7]",
	flags: Dictionary = {}
) -> void:
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null or not api.has_method("esta_autenticado"):
		return
	if not bool(api.call("esta_autenticado")):
		return
	var story_patch: Dictionary = api.call(
		"construir_payload_historia",
		dia_actual,
		integridad,
		flujo,
		rastro,
		flags
	) as Dictionary
	if not story_patch.is_empty():
		api.call("sync", story_patch, {})


func es_intrusion_activa() -> bool:
	return dia_actual >= 2 and dia_actual <= DIA_MAXIMO


func establecer_modo_instructor(activo: bool) -> void:
	modo_instructor = activo
	progreso_actualizado.emit()


func es_modo_instructor_activo() -> bool:
	return modo_instructor


func establecer_dia(nuevo_dia: int) -> void:
	dia_actual = clampi(nuevo_dia, DIA_MINIMO, DIA_MAXIMO)
	reiniciar_intrusion()
	progreso_actualizado.emit()


func avanzar_dia() -> bool:
	if dia_actual >= DIA_MAXIMO:
		return false
	establecer_dia(dia_actual + 1)
	return true


## Acota la velocidad dinámica de intrusión entre VELOCIDAD_MIN y VELOCIDAD_MAX; en Día 1 retorna 0.0.
func calcular_velocidad_intrusion(velocidad_base: float, modificador: float = 0.0) -> float:
	if not es_intrusion_activa():
		velocidad_intrusion = 0.0
		return velocidad_intrusion
	velocidad_intrusion = clampf(velocidad_base + modificador, VELOCIDAD_MIN, VELOCIDAD_MAX)
	return velocidad_intrusion


## Acota el avance acumulado de intrusión en [INTRUSION_MIN, INTRUSION_MAX] para evitar desbordes.
func avanzar_intrusion(delta: float, factor: float = 1.0) -> float:
	if not es_intrusion_activa() or delta <= 0.0:
		return progreso_intrusion
	var incremento: float = velocidad_intrusion * maxf(factor, 0.0) * delta
	progreso_intrusion = clampf(progreso_intrusion + incremento, INTRUSION_MIN, INTRUSION_MAX)
	if progreso_intrusion >= INTRUSION_MAX:
		intrusion_completada.emit()
	return progreso_intrusion


func reiniciar_intrusion() -> void:
	progreso_intrusion = INTRUSION_MIN
	velocidad_intrusion = 0.0


func guardar_estado_heredado(integridad: int, amenaza: int) -> void:
	integridad_heredada = clampi(integridad, 0, 100)
	amenaza_heredada = clampi(amenaza, 0, 100)
	tiene_estado_heredado = true


func reiniciar_estado_heredado() -> void:
	integridad_heredada = 100
	amenaza_heredada = 0
	tiene_estado_heredado = false


func guardar_partida_json(dia: int, pasos: Dictionary, integridad: int, amenaza: int) -> Error:
	dia_actual = clampi(dia, DIA_MINIMO, DIA_MAXIMO)
	guardar_estado_heredado(integridad, amenaza)
	pasos_completados = pasos.duplicate(true)
	var datos: Dictionary = {
		"dia_actual": dia_actual,
		"modo_instructor": modo_instructor,
		"integridad_heredada": integridad_heredada,
		"amenaza_heredada": amenaza_heredada,
		"tiene_estado_heredado": tiene_estado_heredado,
		"pasos_completados": pasos_completados,
	}
	var f: FileAccess = FileAccess.open(RUTA_GUARDADO_JSON, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(datos, "\t"))
	f.close()
	guardar_progreso()
	progreso_actualizado.emit()
	return OK


func cargar_partida_json() -> Error:
	if not FileAccess.file_exists(RUTA_GUARDADO_JSON):
		return ERR_FILE_NOT_FOUND
	var f: FileAccess = FileAccess.open(RUTA_GUARDADO_JSON, FileAccess.READ)
	if f == null:
		return FileAccess.get_open_error()
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		return ERR_PARSE_ERROR
	var datos: Dictionary = parsed as Dictionary
	dia_actual = clampi(int(datos.get("dia_actual", 1)), DIA_MINIMO, DIA_MAXIMO)
	modo_instructor = bool(datos.get("modo_instructor", true))
	integridad_heredada = clampi(int(datos.get("integridad_heredada", 100)), 0, 100)
	amenaza_heredada = clampi(int(datos.get("amenaza_heredada", 0)), 0, 100)
	tiene_estado_heredado = bool(datos.get("tiene_estado_heredado", false))
	var pasos_raw: Variant = datos.get("pasos_completados", {})
	if pasos_raw is Dictionary:
		pasos_completados = (pasos_raw as Dictionary).duplicate(true)
	progreso_actualizado.emit()
	return OK


func obtener_catalogo_incidentes() -> Array[Dictionary]:
	return DatosIncidentesScript.listar_ordenados()


func desbloquear_incidente(id_incidente: String) -> void:
	if id_incidente.is_empty():
		return
	var datos: Dictionary = DatosIncidentesScript.obtener_incidente(id_incidente)
	if datos.is_empty() or not bool(datos.get("desbloqueable", false)):
		return
	if not incidentes_desbloqueados.has(id_incidente):
		incidentes_desbloqueados.append(id_incidente)
		progreso_actualizado.emit()


func esta_incidente_desbloqueado(id_incidente: String) -> bool:
	var datos: Dictionary = DatosIncidentesScript.obtener_incidente(id_incidente)
	if datos.is_empty() or not bool(datos.get("desbloqueable", false)):
		return false
	if DatosIncidentesScript.DESBLOQUEAR_TODOS_PARA_PRUEBAS:
		return true
	return incidentes_desbloqueados.has(id_incidente)


func esta_incidente_completado(id_incidente: String) -> bool:
	return incidentes_completados.has(id_incidente)


func iniciar_incidente(id_incidente: String) -> bool:
	if not esta_incidente_desbloqueado(id_incidente):
		return false
	var datos: Dictionary = DatosIncidentesScript.obtener_incidente(id_incidente)
	if datos.is_empty():
		return false
	incidente_actual = id_incidente
	reiniciar_vidas(int(datos.get("vidas_iniciales", VIDAS_POR_DEFECTO)))
	progreso_intrusion = INTRUSION_MIN
	velocidad_intrusion = clampf(float(datos.get("velocidad_base_intrusion", VELOCIDAD_MIN)), VELOCIDAD_MIN, VELOCIDAD_MAX)
	progreso_actualizado.emit()
	return true


func completar_incidente(id_incidente: String, siguiente_incidente: String = "") -> void:
	if not id_incidente.is_empty() and not incidentes_completados.has(id_incidente):
		incidentes_completados.append(id_incidente)
	var siguiente: String = siguiente_incidente if not siguiente_incidente.is_empty() else DatosIncidentesScript.obtener_siguiente_id(id_incidente)
	if not siguiente.is_empty():
		desbloquear_incidente(siguiente)
	guardar_progreso()
	var api: Node = get_node_or_null("/root/ApiClient")
	if api != null and api.has_method("esta_autenticado") and bool(api.call("esta_autenticado")):
		var codigo: String = str(api.call("normalizar_codigo_incidente", id_incidente))
		if not codigo.is_empty():
			var inc_patch: Dictionary = api.call("construir_payload_incidente", codigo, "completed", {}) as Dictionary
			if not inc_patch.is_empty():
				api.call("sync", {}, inc_patch)
	progreso_actualizado.emit()
	var gestor_logros: Node = get_node_or_null("/root/GestorLogros")
	if gestor_logros != null and gestor_logros.has_method("registrar_incidente_completado"):
		gestor_logros.registrar_incidente_completado(id_incidente)


func descontar_vida(cantidad: int = 1) -> int:
	if cantidad <= 0:
		return vidas_actuales
	vidas_actuales = clampi(vidas_actuales - cantidad, 0, vidas_maximas)
	progreso_actualizado.emit()
	if vidas_actuales == 0:
		vidas_agotadas.emit()
	return vidas_actuales


func reiniciar_vidas(nueva_maxima: int = VIDAS_POR_DEFECTO) -> void:
	vidas_maximas = maxi(nueva_maxima, 1)
	vidas_actuales = vidas_maximas
	progreso_actualizado.emit()


func tiene_vidas() -> bool:
	return vidas_actuales > 0


func guardar_progreso() -> Error:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("campana", "dia_actual", dia_actual)
	cfg.set_value("campana", "modo_instructor", modo_instructor)
	cfg.set_value("campana", "integridad_heredada", integridad_heredada)
	cfg.set_value("campana", "amenaza_heredada", amenaza_heredada)
	cfg.set_value("campana", "tiene_estado_heredado", tiene_estado_heredado)
	cfg.set_value("incidentes", "desbloqueados", incidentes_desbloqueados)
	cfg.set_value("incidentes", "completados", incidentes_completados)
	cfg.set_value("incidentes", "vidas_maximas", vidas_maximas)
	cfg.set_value("incidentes", "vidas_actuales", vidas_actuales)
	var err: Error = cfg.save(RUTA_GUARDADO)
	if err == OK:
		_marcar_sync_pendiente()
	return err


func _cargar_seccion_incidentes(cfg: ConfigFile) -> void:
	var desb_raw: Variant = cfg.get_value("incidentes", "desbloqueados", [INCIDENTE_INICIAL])
	incidentes_desbloqueados = _normalizar_lista_strings(desb_raw, [INCIDENTE_INICIAL])
	if not INCIDENTE_INICIAL.is_empty() and not incidentes_desbloqueados.has(INCIDENTE_INICIAL):
		incidentes_desbloqueados.append(INCIDENTE_INICIAL)

	var comp_raw: Variant = cfg.get_value("incidentes", "completados", [])
	incidentes_completados = _normalizar_lista_strings(comp_raw, [])
	for id_comp: String in incidentes_completados:
		var sig: String = DatosIncidentesScript.obtener_siguiente_id(id_comp)
		if not sig.is_empty():
			desbloquear_incidente(sig)

	vidas_maximas = maxi(int(cfg.get_value("incidentes", "vidas_maximas", VIDAS_POR_DEFECTO)), 1)
	vidas_actuales = clampi(int(cfg.get_value("incidentes", "vidas_actuales", vidas_maximas)), 0, vidas_maximas)


func cargar_progreso() -> Error:
	var cfg: ConfigFile = ConfigFile.new()
	var err: Error = cfg.load(RUTA_GUARDADO)
	if err != OK:
		return err

	dia_actual = clampi(int(cfg.get_value("campana", "dia_actual", 1)), DIA_MINIMO, DIA_MAXIMO)
	modo_instructor = bool(cfg.get_value("campana", "modo_instructor", true))
	integridad_heredada = clampi(int(cfg.get_value("campana", "integridad_heredada", 100)), 0, 100)
	amenaza_heredada = clampi(int(cfg.get_value("campana", "amenaza_heredada", 0)), 0, 100)
	tiene_estado_heredado = bool(cfg.get_value("campana", "tiene_estado_heredado", false))
	_cargar_seccion_incidentes(cfg)
	reiniciar_intrusion()
	progreso_actualizado.emit()
	return OK


func cargar_progreso_incidentes() -> Error:
	var cfg: ConfigFile = ConfigFile.new()
	var err: Error = cfg.load(RUTA_GUARDADO)
	if err != OK:
		return err
	_cargar_seccion_incidentes(cfg)
	progreso_actualizado.emit()
	return OK


func reiniciar_progreso() -> void:
	dia_actual = 1
	modo_instructor = true
	reiniciar_intrusion()
	reiniciar_estado_heredado()
	incidentes_desbloqueados = [INCIDENTE_INICIAL]
	incidentes_completados = []
	vidas_maximas = VIDAS_POR_DEFECTO
	vidas_actuales = VIDAS_POR_DEFECTO
	progreso_actualizado.emit()


func _normalizar_lista_strings(origen: Variant, respaldo: Array[String]) -> Array[String]:
	var resultado: Array[String] = []
	if origen is Array:
		for item: Variant in origen:
			var texto: String = str(item)
			if not texto.is_empty() and not resultado.has(texto):
				resultado.append(texto)
	if resultado.is_empty():
		return respaldo.duplicate()
	return resultado


func tiene_cambios_pendientes_sync() -> bool:
	return bool(_sync_queue.get("dirty", false))


func forzar_sync_nube() -> void:
	if is_instance_valid(_sync_timer):
		_sync_timer.stop()
	_enviar_sync_nube()


func exportar_snapshot_local_api() -> Dictionary:
	var story_patch: Dictionary = {
		"current_day": clampi(dia_actual, DIA_MINIMO, DIA_MAXIMO),
		"instructor_mode": modo_instructor,
		"inherited_integrity": clampi(integridad_heredada, 0, 100),
		"inherited_threat": clampi(amenaza_heredada, 0, 100),
		"has_inherited_state": tiene_estado_heredado,
		"completed_steps": pasos_completados.duplicate(true),
		"revision": int(_sync_queue.get("story_revision", 0)),
	}

	var incidents_patch: Dictionary = {}
	var inc_revs: Dictionary = _obtener_incident_revisions()
	var ids_locales: Array[String] = ["incidente_01", "incidente_02", "incidente_03", "incidente_04"]
	for local_id: String in ids_locales:
		var api_id: String = _local_a_api_incidente(local_id)
		var status: String = "pending"
		if incidentes_completados.has(local_id):
			status = "completed"
		elif incidente_actual == local_id:
			status = "in_progress"
		incidents_patch[api_id] = {
			"status": status,
			"unlocked": incidentes_desbloqueados.has(local_id),
			"revision": int(inc_revs.get(api_id, 0)),
		}

	return {
		"story": story_patch,
		"incidents": incidents_patch,
	}


func resolver_conflicto_mantener_local() -> void:
	if not _ultimo_conflicto_servidor.is_empty():
		_actualizar_revisiones_desde_snapshot(_ultimo_conflicto_servidor)
	_ultimo_conflicto_servidor = {}
	_sync_queue["dirty"] = true
	_sync_queue["updated_at"] = int(Time.get_unix_time_from_system())
	_guardar_cola_sync()
	_enviar_sync_nube()


func resolver_conflicto_usar_nube(server_snapshot: Dictionary = {}) -> void:
	var fuente: Dictionary = server_snapshot if not server_snapshot.is_empty() else _ultimo_conflicto_servidor
	if fuente.is_empty():
		return
	_crear_backup_pre_sync()
	_aplicar_snapshot_servidor(fuente)
	_actualizar_revisiones_desde_snapshot(fuente)
	_ultimo_conflicto_servidor = {}
	_sync_queue["dirty"] = false
	_sync_queue["updated_at"] = int(Time.get_unix_time_from_system())
	_guardar_cola_sync()
	_guardar_progreso_local_sin_sync()
	progreso_actualizado.emit()


func _conectar_api_client() -> void:
	if _api_conectada:
		return
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null:
		return
	_api_conectada = true
	if api.has_signal("auth_state_changed"):
		api.auth_state_changed.connect(_on_api_auth_state_changed)
	if api.has_signal("session_loaded"):
		api.session_loaded.connect(_on_api_session_loaded)
	if api.has_signal("sync_succeeded"):
		api.sync_succeeded.connect(_on_api_sync_succeeded)
	if api.has_signal("sync_conflict"):
		api.sync_conflict.connect(_on_api_sync_conflict)


func _on_api_auth_state_changed(new_state: int, user: Dictionary) -> void:
	# 2 == ApiClient.AuthState.AUTHENTICATED
	if new_state == 2:
		var uid: String = str(user.get("id", user.get("username", "")))
		var prev_uid: String = str(_sync_queue.get("user_id", ""))
		if not uid.is_empty():
			if prev_uid != uid and not prev_uid.is_empty():
				_sync_queue["story_revision"] = 0
				_sync_queue["incident_revisions"] = {}
			_sync_queue["user_id"] = uid
			_guardar_cola_sync()


func _on_api_session_loaded(snapshot: Dictionary) -> void:
	var user_raw: Variant = snapshot.get("user", {})
	if user_raw is Dictionary:
		var uid: String = str((user_raw as Dictionary).get("id", (user_raw as Dictionary).get("username", "")))
		if not uid.is_empty():
			_sync_queue["user_id"] = uid

	if snapshot.has("story") or snapshot.has("incidents"):
		if not bool(_sync_queue.get("dirty", false)):
			_actualizar_revisiones_desde_snapshot(snapshot)
			_guardar_cola_sync()
		else:
			_on_sync_debounce_timeout()
	elif bool(_sync_queue.get("dirty", false)):
		_marcar_sync_pendiente()


func _on_api_sync_succeeded(snapshot: Dictionary) -> void:
	if snapshot.has("story") or snapshot.has("incidents"):
		_actualizar_revisiones_desde_snapshot(snapshot)
	elif snapshot.get("current") is Dictionary:
		_actualizar_revisiones_desde_snapshot(snapshot["current"] as Dictionary)
	_ultimo_conflicto_servidor = {}
	_sync_queue["dirty"] = false
	_sync_queue["updated_at"] = int(Time.get_unix_time_from_system())
	_guardar_cola_sync()


func _on_api_sync_conflict(server_snapshot: Dictionary, _pending_payload: Dictionary) -> void:
	_crear_backup_pre_sync()
	_actualizar_revisiones_desde_snapshot(server_snapshot)
	var local_snapshot: Dictionary = exportar_snapshot_local_api()

	var hay_conflicto_real: bool = _intentar_merge_aditivo_o_detectar_conflicto(server_snapshot)
	_guardar_cola_sync()

	if hay_conflicto_real:
		_ultimo_conflicto_servidor = server_snapshot.duplicate(true)
		_sync_queue["dirty"] = true
		_guardar_cola_sync()
		conflicto_sync_detectado.emit(server_snapshot.duplicate(true), local_snapshot)
	else:
		_ultimo_conflicto_servidor = {}
		_guardar_progreso_local_sin_sync()
		_sync_queue["dirty"] = true
		_guardar_cola_sync()
		progreso_actualizado.emit()
		_enviar_sync_nube()


func _intentar_merge_aditivo_o_detectar_conflicto(server_snapshot: Dictionary) -> bool:
	var conflicto_real: bool = false

	# Merge determinista aditivo de incidentes: completed gana sobre in_progress/pending
	var inc_srv_raw: Variant = server_snapshot.get("incidents", {})
	if inc_srv_raw is Dictionary:
		var inc_srv: Dictionary = inc_srv_raw as Dictionary
		for api_id_var: Variant in inc_srv.keys():
			var api_id: String = str(api_id_var)
			var local_id: String = _api_a_local_incidente(api_id)
			var entry_raw: Variant = inc_srv[api_id_var]
			if not (entry_raw is Dictionary):
				continue
			var entry: Dictionary = entry_raw as Dictionary
			var srv_status: String = str(entry.get("status", "pending"))
			var srv_unlocked: bool = bool(entry.get("unlocked", false))
			if srv_unlocked and not incidentes_desbloqueados.has(local_id):
				incidentes_desbloqueados.append(local_id)
			if srv_status == "completed" and not incidentes_completados.has(local_id):
				incidentes_completados.append(local_id)
				var sig: String = DatosIncidentesScript.obtener_siguiente_id(local_id)
				if not sig.is_empty() and not incidentes_desbloqueados.has(sig):
					incidentes_desbloqueados.append(sig)

	# Historia: si los días difieren sustancialmente o el estado difiere, reportar conflicto real
	var story_srv_raw: Variant = server_snapshot.get("story", {})
	if story_srv_raw is Dictionary:
		var story_srv: Dictionary = story_srv_raw as Dictionary
		var srv_day: int = clampi(int(story_srv.get("current_day", dia_actual)), DIA_MINIMO, DIA_MAXIMO)
		var srv_mode: bool = bool(story_srv.get("instructor_mode", modo_instructor))
		if srv_day != dia_actual:
			conflicto_real = true
		elif srv_mode != modo_instructor:
			conflicto_real = true
		else:
			var srv_int: int = clampi(int(story_srv.get("inherited_integrity", integridad_heredada)), 0, 100)
			var srv_thr: int = clampi(int(story_srv.get("inherited_threat", amenaza_heredada)), 0, 100)
			if srv_int != integridad_heredada or srv_thr != amenaza_heredada:
				conflicto_real = true

	return conflicto_real


func _aplicar_snapshot_servidor(snapshot: Dictionary) -> void:
	var story_raw: Variant = snapshot.get("story", {})
	if story_raw is Dictionary:
		var story: Dictionary = story_raw as Dictionary
		if story.has("current_day"):
			dia_actual = clampi(int(story.get("current_day", 1)), DIA_MINIMO, DIA_MAXIMO)
		if story.has("instructor_mode"):
			modo_instructor = bool(story.get("instructor_mode", true))
		if story.has("inherited_integrity"):
			integridad_heredada = clampi(int(story.get("inherited_integrity", 100)), 0, 100)
		if story.has("inherited_threat"):
			amenaza_heredada = clampi(int(story.get("inherited_threat", 0)), 0, 100)
		if story.has("has_inherited_state"):
			tiene_estado_heredado = bool(story.get("has_inherited_state", false))
		var steps_raw: Variant = story.get("completed_steps", null)
		if steps_raw is Dictionary:
			pasos_completados = (steps_raw as Dictionary).duplicate(true)

	var inc_raw: Variant = snapshot.get("incidents", {})
	if inc_raw is Dictionary:
		var inc_dict: Dictionary = inc_raw as Dictionary
		var nuevos_desbloqueados: Array[String] = [INCIDENTE_INICIAL]
		var nuevos_completados: Array[String] = []
		for api_id_var: Variant in inc_dict.keys():
			var local_id: String = _api_a_local_incidente(str(api_id_var))
			var entry_raw: Variant = inc_dict[api_id_var]
			if not (entry_raw is Dictionary):
				continue
			var entry: Dictionary = entry_raw as Dictionary
			if bool(entry.get("unlocked", false)) and not nuevos_desbloqueados.has(local_id):
				nuevos_desbloqueados.append(local_id)
			if str(entry.get("status", "pending")) == "completed":
				if not nuevos_completados.has(local_id):
					nuevos_completados.append(local_id)
				if not nuevos_desbloqueados.has(local_id):
					nuevos_desbloqueados.append(local_id)
				var sig: String = DatosIncidentesScript.obtener_siguiente_id(local_id)
				if not sig.is_empty() and not nuevos_desbloqueados.has(sig):
					nuevos_desbloqueados.append(sig)
		incidentes_desbloqueados = nuevos_desbloqueados
		incidentes_completados = nuevos_completados


func _actualizar_revisiones_desde_snapshot(snapshot: Dictionary) -> void:
	var story_raw: Variant = snapshot.get("story", {})
	if story_raw is Dictionary and (story_raw as Dictionary).has("revision"):
		_sync_queue["story_revision"] = int((story_raw as Dictionary).get("revision", 0))

	var inc_revs: Dictionary = _obtener_incident_revisions()
	var inc_raw: Variant = snapshot.get("incidents", {})
	if inc_raw is Dictionary:
		var inc_dict: Dictionary = inc_raw as Dictionary
		for api_id_var: Variant in inc_dict.keys():
			var entry_raw: Variant = inc_dict[api_id_var]
			if entry_raw is Dictionary and (entry_raw as Dictionary).has("revision"):
				inc_revs[str(api_id_var)] = int((entry_raw as Dictionary).get("revision", 0))
	_sync_queue["incident_revisions"] = inc_revs


func _obtener_incident_revisions() -> Dictionary:
	var revs_raw: Variant = _sync_queue.get("incident_revisions", {})
	if revs_raw is Dictionary:
		return (revs_raw as Dictionary).duplicate(true)
	return {}


func _marcar_sync_pendiente() -> void:
	_sync_queue["dirty"] = true
	_sync_queue["updated_at"] = int(Time.get_unix_time_from_system())
	_guardar_cola_sync()
	if is_instance_valid(_sync_timer):
		_sync_timer.start(SYNC_DEBOUNCE_SEC)


func _on_sync_debounce_timeout() -> void:
	_enviar_sync_nube()


func _enviar_sync_nube() -> void:
	if not bool(_sync_queue.get("dirty", false)):
		return
	var api: Node = get_node_or_null("/root/ApiClient")
	if api == null or not api.has_method("sync_progress"):
		return
	var snapshot: Dictionary = exportar_snapshot_local_api()
	api.sync_progress(snapshot.get("story", {}), snapshot.get("incidents", {}))


func _guardar_progreso_local_sin_sync() -> Error:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("campana", "dia_actual", dia_actual)
	cfg.set_value("campana", "modo_instructor", modo_instructor)
	cfg.set_value("campana", "integridad_heredada", integridad_heredada)
	cfg.set_value("campana", "amenaza_heredada", amenaza_heredada)
	cfg.set_value("campana", "tiene_estado_heredado", tiene_estado_heredado)
	cfg.set_value("incidentes", "desbloqueados", incidentes_desbloqueados)
	cfg.set_value("incidentes", "completados", incidentes_completados)
	cfg.set_value("incidentes", "vidas_maximas", vidas_maximas)
	cfg.set_value("incidentes", "vidas_actuales", vidas_actuales)
	return cfg.save(RUTA_GUARDADO)


func _crear_backup_pre_sync() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.set_value("campana", "dia_actual", dia_actual)
	cfg.set_value("campana", "modo_instructor", modo_instructor)
	cfg.set_value("campana", "integridad_heredada", integridad_heredada)
	cfg.set_value("campana", "amenaza_heredada", amenaza_heredada)
	cfg.set_value("campana", "tiene_estado_heredado", tiene_estado_heredado)
	cfg.set_value("incidentes", "desbloqueados", incidentes_desbloqueados)
	cfg.set_value("incidentes", "completados", incidentes_completados)
	cfg.set_value("incidentes", "vidas_maximas", vidas_maximas)
	cfg.set_value("incidentes", "vidas_actuales", vidas_actuales)
	cfg.set_value("backup", "timestamp", int(Time.get_unix_time_from_system()))
	cfg.set_value("backup", "user_id", str(_sync_queue.get("user_id", "")))
	cfg.save(RUTA_BACKUP_PRE_SYNC)


func _cargar_cola_sync() -> void:
	if not FileAccess.file_exists(RUTA_SYNC_QUEUE):
		return
	var f: FileAccess = FileAccess.open(RUTA_SYNC_QUEUE, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		var d: Dictionary = parsed as Dictionary
		_sync_queue["user_id"] = str(d.get("user_id", ""))
		_sync_queue["story_revision"] = int(d.get("story_revision", 0))
		var revs_raw: Variant = d.get("incident_revisions", {})
		_sync_queue["incident_revisions"] = (revs_raw as Dictionary).duplicate(true) if revs_raw is Dictionary else {}
		_sync_queue["dirty"] = bool(d.get("dirty", false))
		_sync_queue["updated_at"] = int(d.get("updated_at", 0))


func _guardar_cola_sync() -> void:
	var f: FileAccess = FileAccess.open(RUTA_SYNC_QUEUE, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(_sync_queue, "\t"))
	f.close()


func _local_a_api_incidente(local_id: String) -> String:
	var api: Node = get_node_or_null("/root/ApiClient")
	if api != null and api.has_method("incident_id_to_api"):
		return str(api.incident_id_to_api(local_id))
	return local_id


func _api_a_local_incidente(api_id: String) -> String:
	var api: Node = get_node_or_null("/root/ApiClient")
	if api != null and api.has_method("api_id_to_incident"):
		return str(api.api_id_to_incident(api_id))
	return api_id
