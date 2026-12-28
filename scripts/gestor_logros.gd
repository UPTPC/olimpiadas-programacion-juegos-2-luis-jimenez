extends Node

## Gestor de Trofeos y Logros multiusuario para Proyecto Quimera (Elysium OS).
## - Aislamiento estricto por identidad de usuario (ApiClient) en user://trofeos_<namespace>.json.
## - Sin sesión autenticada, usa un espacio local aislado (invitado_local) que nunca contamina cuentas reales.
## - El antiguo archivo global user://logros.save queda obsoleto y se ignora por completo (nunca se migra).
## - Solo existen 2 categorías válidas: "historia" e "incidentes" (cero trofeos de Ciberarena).

signal trofeo_desbloqueado(id_trofeo: String, registro: Dictionary)
signal trofeos_recargados(espacio_id: String)

const SCHEMA_VERSION: int = 2
const PREFIJO_ARCHIVO: String = "user://trofeos_"
const SUFIJO_ARCHIVO: String = ".json"
const NAMESPACE_INVITADO: String = "invitado_local"
const RUTA_SONIDO_EXITO: String = "res://assets/audio/sfx/exito.wav"

const CATEGORIA_HISTORIA: String = "historia"
const CATEGORIA_INCIDENTES: String = "incidentes"
const CATEGORIAS_VALIDAS: Array[String] = [
	CATEGORIA_HISTORIA,
	CATEGORIA_INCIDENTES,
]

const ETIQUETAS_CATEGORIA: Dictionary = {
	CATEGORIA_HISTORIA: "Historia",
	CATEGORIA_INCIDENTES: "Incidentes",
}

const ETIQUETAS_RAREZA: Dictionary = {
	"comun": "Común",
	"poco_comun": "Poco común",
	"raro": "Raro",
	"epico": "Épico",
	"legendario": "Legendario",
}

const COLORES_RAREZA: Dictionary = {
	"comun": Color("8b949e"),
	"poco_comun": Color("3daee9"),
	"raro": Color("58a6ff"),
	"epico": Color("a371f7"),
	"legendario": Color("f0b849"),
}

const ORDEN_TROFEOS: Array[String] = [
	# Modo Historia (9)
	"historia_dia_1",
	"historia_dia_2",
	"historia_dia_3",
	"historia_dia_4",
	"historia_dia_5",
	"historia_dia_6",
	"historia_dia_7",
	"historia_auditor_turno",
	"historia_integridad_alta",
	# Modo Incidentes (5)
	"incidente_hospital",
	"incidente_empresa",
	"incidente_electrica",
	"incidente_aeroespacial",
	"incidentes_todos",
]

const MAPA_DIA_A_TROFEO: Dictionary = {
	1: "historia_dia_1",
	2: "historia_dia_2",
	3: "historia_dia_3",
	4: "historia_dia_4",
	5: "historia_dia_5",
	6: "historia_dia_6",
	7: "historia_dia_7",
}

const MAPA_INCIDENTE_A_TROFEO: Dictionary = {
	"incidente_01": "incidente_hospital",
	"incidente_02": "incidente_empresa",
	"incidente_03": "incidente_electrica",
	"incidente_04": "incidente_aeroespacial",
}

const IDS_INCIDENTES_INDIVIDUALES: Array[String] = [
	"incidente_hospital",
	"incidente_empresa",
	"incidente_electrica",
	"incidente_aeroespacial",
]

const CATALOGO_TROFEOS: Dictionary = {
	"historia_dia_1": {
		"id": "historia_dia_1",
		"categoria": "historia",
		"titulo": "Inducción Completada",
		"descripcion": "Finalizaste los 6 pasos iniciales en Linux y obtuviste el ascenso a Operador en NODE-S7.",
		"criterio": "Completar el Día 1 en Modo Historia.",
		"rareza": "comun",
		"puntos": 10,
	},
	"historia_dia_2": {
		"id": "historia_dia_2",
		"categoria": "historia",
		"titulo": "Vector Aislado",
		"descripcion": "Contuviste la intrusión lateral del puerto 2323 y obtuviste acceso a /sector7/.",
		"criterio": "Completar el Día 2 en Modo Historia.",
		"rareza": "comun",
		"puntos": 15,
	},
	"historia_dia_3": {
		"id": "historia_dia_3",
		"categoria": "historia",
		"titulo": "Rastro Forense",
		"descripcion": "Extrajiste evidencia oculta de dump_memoria.bin y localizaste .oculto_q3.",
		"criterio": "Completar el Día 3 en Modo Historia.",
		"rareza": "poco_comun",
		"puntos": 20,
	},
	"historia_dia_4": {
		"id": "historia_dia_4",
		"categoria": "historia",
		"titulo": "Doble Capa Rota",
		"descripcion": "Descifraste las capas Base64 y ROT13 en /sector7/cripto y aseguraste el reporte.",
		"criterio": "Completar el Día 4 en Modo Historia.",
		"rareza": "poco_comun",
		"puntos": 25,
	},
	"historia_dia_5": {
		"id": "historia_dia_5",
		"categoria": "historia",
		"titulo": "El Traidor Interno",
		"descripcion": "Validaste con hashes SHA-256 y registros del comité que el sabotaje provino de adentro.",
		"criterio": "Completar el Día 5 en Modo Historia.",
		"rareza": "raro",
		"puntos": 30,
	},
	"historia_dia_6": {
		"id": "historia_dia_6",
		"categoria": "historia",
		"titulo": "Purga Contenida",
		"descripcion": "Neutralizaste el proceso limpiador (PID 4127) y resguardaste la evidencia con permisos 400.",
		"criterio": "Completar el Día 6 en Modo Historia.",
		"rareza": "raro",
		"puntos": 35,
	},
	"historia_dia_7": {
		"id": "historia_dia_7",
		"categoria": "historia",
		"titulo": "Expediente Sellado",
		"descripcion": "Detuviste al demonio vigilante (PID 7701) y sellaste manifiesto_quimera.txt para exponer Proyecto Quimera.",
		"criterio": "Completar el Día 7 y cerrar la campaña en Modo Historia.",
		"rareza": "epico",
		"puntos": 50,
	},
	"historia_auditor_turno": {
		"id": "historia_auditor_turno",
		"categoria": "historia",
		"titulo": "Sin Ruedas Auxiliares",
		"descripcion": "Completaste un turno completo operando manualmente en Modo Auditor, sin autocompletado.",
		"criterio": "Finalizar cualquier día en Modo Auditor.",
		"rareza": "raro",
		"puntos": 40,
	},
	"historia_integridad_alta": {
		"id": "historia_integridad_alta",
		"categoria": "historia",
		"titulo": "Operación Impecable",
		"descripcion": "Cerraste la investigación de Proyecto Quimera manteniendo la estación bajo control.",
		"criterio": "Finalizar el Día 7 con integridad >= 80%.",
		"rareza": "epico",
		"puntos": 50,
	},
	"incidente_hospital": {
		"id": "incidente_hospital",
		"categoria": "incidentes",
		"titulo": "Guardia Clínica",
		"descripcion": "Desbloqueaste la estación clínica tras analizar el phishing y decodificar el token en Base64.",
		"criterio": "Completar incidente_01 (Hospital San Lucas).",
		"rareza": "comun",
		"puntos": 20,
	},
	"incidente_empresa": {
		"id": "incidente_empresa",
		"categoria": "incidentes",
		"titulo": "Auditoría Íntegra",
		"descripcion": "Restauraste el balance oficial y neutralizaste el paquete de exfiltración corporativa.",
		"criterio": "Completar incidente_02 (Grupo Andina S.A.).",
		"rareza": "poco_comun",
		"puntos": 25,
	},
	"incidente_electrica": {
		"id": "incidente_electrica",
		"categoria": "incidentes",
		"titulo": "Frecuencia Nominal",
		"descripcion": "Restauraste el perfil de balanceo y estabilizaste MW y frecuencia en la red eléctrica nacional.",
		"criterio": "Completar incidente_03 (Red Eléctrica Nacional).",
		"rareza": "raro",
		"puntos": 35,
	},
	"incidente_aeroespacial": {
		"id": "incidente_aeroespacial",
		"categoria": "incidentes",
		"titulo": "Enlace Recuperado",
		"descripcion": "Aislaste el script de suplantación orbital y resincronizaste el enlace RF de la estación T-09.",
		"criterio": "Completar incidente_04 (Centro Aeroespacial).",
		"rareza": "epico",
		"puntos": 45,
	},
	"incidentes_todos": {
		"id": "incidentes_todos",
		"categoria": "incidentes",
		"titulo": "Respuesta de Élite",
		"descripcion": "Resolviste los cuatro incidentes críticos independientes de Elysium OS en todos los sectores.",
		"criterio": "Completar incidente_01, incidente_02, incidente_03 e incidente_04.",
		"rareza": "legendario",
		"puntos": 75,
	},
}

## Alias mantenido solo por compatibilidad con código heredado; apunta al catálogo nuevo.
const CATALOGO_LOGROS: Dictionary = CATALOGO_TROFEOS
const ORDEN_LOGROS_BASE: Array[String] = ORDEN_TROFEOS

## Mapa runtime: id_trofeo -> { "unlocked_at": int, "fecha": String }
var trofeos_desbloqueados: Dictionary = {}
var _namespace_actual: String = NAMESPACE_INVITADO
var _user_id_actual: String = ""
var _etiqueta_usuario_actual: String = "MODO LOCAL (INVITADO)"
var _api_conectada: bool = false

var reproductor_sonido: AudioStreamPlayer
var capa_notificacion: CanvasLayer
var panel_notificacion: PanelContainer
var etiqueta_categoria_toast: Label
var etiqueta_nombre_logro: Label
var etiqueta_detalle_toast: Label
var cola_notificaciones: Array[Dictionary] = []
var mostrando_notificacion: bool = false
var tween_notificacion: Tween = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_inicializar_audio()
	_inicializar_ui_notificacion()
	_resolver_identidad_activa()
	cargar_trofeos()
	call_deferred("_conectar_api_client")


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
	sincronizar_con_sesion_activa()


func _on_api_auth_state_changed(_new_state: int, _user: Dictionary) -> void:
	sincronizar_con_sesion_activa()


func _on_api_session_loaded(snapshot: Dictionary) -> void:
	sincronizar_con_sesion_activa()
	# Hook para sincronización futura con backend si el snapshot incluye "trophies" / "achievements".
	var srv_trophies: Variant = snapshot.get("trophies", snapshot.get("achievements", null))
	if srv_trophies is Dictionary:
		aplicar_snapshot_servidor(srv_trophies as Dictionary)


func _inicializar_audio() -> void:
	reproductor_sonido = AudioStreamPlayer.new()
	reproductor_sonido.bus = &"SFX"
	if ResourceLoader.exists(RUTA_SONIDO_EXITO):
		reproductor_sonido.stream = load(RUTA_SONIDO_EXITO)
	add_child(reproductor_sonido)


func _inicializar_ui_notificacion() -> void:
	capa_notificacion = CanvasLayer.new()
	capa_notificacion.layer = 90
	add_child(capa_notificacion)

	var raiz_ui: Control = Control.new()
	raiz_ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa_notificacion.add_child(raiz_ui)

	panel_notificacion = PanelContainer.new()
	panel_notificacion.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel_notificacion.offset_left = -368.0
	panel_notificacion.offset_top = 18.0
	panel_notificacion.offset_right = -18.0
	panel_notificacion.offset_bottom = 104.0
	panel_notificacion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_notificacion.visible = false
	panel_notificacion.modulate.a = 0.0

	var estilo: StyleBoxFlat = StyleBoxFlat.new()
	estilo.bg_color = Color("1b212a")
	estilo.border_color = Color("3daee9")
	estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(8)
	estilo.shadow_color = Color(0.239, 0.682, 0.914, 0.22)
	estilo.shadow_size = 12
	panel_notificacion.add_theme_stylebox_override("panel", estilo)
	raiz_ui.add_child(panel_notificacion)

	var margen: MarginContainer = MarginContainer.new()
	margen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margen.add_theme_constant_override("margin_left", 14)
	margen.add_theme_constant_override("margin_top", 10)
	margen.add_theme_constant_override("margin_right", 14)
	margen.add_theme_constant_override("margin_bottom", 10)
	panel_notificacion.add_child(margen)

	var vbox: VBoxContainer = VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 3)
	margen.add_child(vbox)

	etiqueta_categoria_toast = Label.new()
	etiqueta_categoria_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	etiqueta_categoria_toast.text = "ELYSIUM OS  //  TROFEO DESBLOQUEADO"
	etiqueta_categoria_toast.add_theme_font_size_override("font_size", 10)
	etiqueta_categoria_toast.add_theme_color_override("font_color", Color("3daee9"))
	vbox.add_child(etiqueta_categoria_toast)

	etiqueta_nombre_logro = Label.new()
	etiqueta_nombre_logro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	etiqueta_nombre_logro.text = ""
	etiqueta_nombre_logro.add_theme_font_size_override("font_size", 14)
	etiqueta_nombre_logro.add_theme_color_override("font_color", Color("e6edf3"))
	etiqueta_nombre_logro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(etiqueta_nombre_logro)

	etiqueta_detalle_toast = Label.new()
	etiqueta_detalle_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	etiqueta_detalle_toast.text = ""
	etiqueta_detalle_toast.add_theme_font_size_override("font_size", 11)
	etiqueta_detalle_toast.add_theme_color_override("font_color", Color("8b949e"))
	vbox.add_child(etiqueta_detalle_toast)


func _resolver_identidad_activa() -> Dictionary:
	var api: Node = get_node_or_null("/root/ApiClient")
	var autenticado: bool = false
	var user: Dictionary = {}
	if api != null and api.has_method("is_authenticated") and bool(api.is_authenticated()):
		if api.has_method("get_current_user"):
			var raw: Variant = api.get_current_user()
			if raw is Dictionary:
				user = raw as Dictionary
		autenticado = not user.is_empty()

	if autenticado:
		var raw_id: String = str(user.get("id", "")).strip_edges()
		var raw_email: String = str(user.get("email", "")).strip_edges().to_lower()
		var raw_username: String = str(user.get("username", "")).strip_edges()
		var clave_canonica: String = ""
		if not raw_id.is_empty():
			clave_canonica = "id:" + raw_id.to_lower()
		elif not raw_email.is_empty():
			clave_canonica = "email:" + raw_email
		elif not raw_username.is_empty():
			clave_canonica = "user:" + raw_username.to_lower()

		if not clave_canonica.is_empty():
			var digest: String = ("pq_trofeos_v2|" + clave_canonica).sha256_text().substr(0, 16)
			_namespace_actual = "u_" + digest
			_user_id_actual = raw_id if not raw_id.is_empty() else (raw_email if not raw_email.is_empty() else raw_username.to_lower())
			var nombre_visible: String = raw_username if not raw_username.is_empty() else (raw_email if not raw_email.is_empty() else raw_id)
			_etiqueta_usuario_actual = "CUENTA: " + nombre_visible
			return {"namespace": _namespace_actual, "user_id": _user_id_actual, "autenticado": true}

	_namespace_actual = NAMESPACE_INVITADO
	_user_id_actual = ""
	_etiqueta_usuario_actual = "MODO LOCAL (INVITADO)"
	return {"namespace": _namespace_actual, "user_id": "", "autenticado": false}


func obtener_namespace_actual() -> String:
	return _namespace_actual


func obtener_etiqueta_usuario_actual() -> String:
	return _etiqueta_usuario_actual


func obtener_ruta_guardado_actual() -> String:
	return "%s%s%s" % [PREFIJO_ARCHIVO, _namespace_actual, SUFIJO_ARCHIVO]


func sincronizar_con_sesion_activa() -> void:
	var prev_ns: String = _namespace_actual
	_resolver_identidad_activa()
	if _namespace_actual != prev_ns:
		cola_notificaciones.clear()
		cargar_trofeos()


func cargar_trofeos() -> void:
	trofeos_desbloqueados.clear()
	var ruta: String = obtener_ruta_guardado_actual()
	if FileAccess.file_exists(ruta):
		var archivo: FileAccess = FileAccess.open(ruta, FileAccess.READ)
		if archivo != null:
			var json: JSON = JSON.new()
			if json.parse(archivo.get_as_text()) == OK and json.data is Dictionary:
				var datos: Dictionary = json.data as Dictionary
				var ver: int = int(datos.get("version", 0))
				var ns_guardado: String = str(datos.get("namespace", ""))
				if ver == SCHEMA_VERSION and ns_guardado == _namespace_actual:
					var raw_desb: Variant = datos.get("desbloqueados", {})
					if raw_desb is Dictionary:
						var desb_dict: Dictionary = raw_desb as Dictionary
						for id_trofeo_var: Variant in desb_dict.keys():
							var id_trofeo: String = str(id_trofeo_var)
							if not CATALOGO_TROFEOS.has(id_trofeo):
								continue
							var entrada: Variant = desb_dict[id_trofeo_var]
							if entrada is Dictionary:
								var reg: Dictionary = entrada as Dictionary
								trofeos_desbloqueados[id_trofeo] = {
									"unlocked_at": int(reg.get("unlocked_at", 0)),
									"fecha": str(reg.get("fecha", "")),
								}
			archivo.close()
	trofeos_recargados.emit(_namespace_actual)


func guardar_trofeos() -> Error:
	var payload: Dictionary = {
		"version": SCHEMA_VERSION,
		"namespace": _namespace_actual,
		"user_id": _user_id_actual,
		"updated_at": int(Time.get_unix_time_from_system()),
		"desbloqueados": trofeos_desbloqueados.duplicate(true),
	}
	var archivo: FileAccess = FileAccess.open(obtener_ruta_guardado_actual(), FileAccess.WRITE)
	if archivo == null:
		return FileAccess.get_open_error()
	archivo.store_string(JSON.stringify(payload, "\t"))
	archivo.close()
	return OK


func reiniciar_trofeos_usuario_actual() -> void:
	trofeos_desbloqueados.clear()
	guardar_trofeos()
	trofeos_recargados.emit(_namespace_actual)


func exportar_estado_sync() -> Dictionary:
	return {
		"version": SCHEMA_VERSION,
		"namespace": _namespace_actual,
		"user_id": _user_id_actual,
		"unlocked": trofeos_desbloqueados.duplicate(true),
		"total_puntos": obtener_puntos_desbloqueados(),
		"updated_at": int(Time.get_unix_time_from_system()),
	}


func aplicar_snapshot_servidor(snapshot: Dictionary) -> void:
	var fuente: Dictionary = snapshot
	if snapshot.has("unlocked") and snapshot["unlocked"] is Dictionary:
		fuente = snapshot["unlocked"] as Dictionary
	elif snapshot.has("desbloqueados") and snapshot["desbloqueados"] is Dictionary:
		fuente = snapshot["desbloqueados"] as Dictionary

	var hubo_cambios: bool = false
	for id_var: Variant in fuente.keys():
		var id_trofeo: String = str(id_var)
		if not CATALOGO_TROFEOS.has(id_trofeo):
			continue
		var entrada: Variant = fuente[id_var]
		if not (entrada is Dictionary):
			continue
		var reg: Dictionary = entrada as Dictionary
		var srv_ts: int = int(reg.get("unlocked_at", 0))
		var srv_fecha: String = str(reg.get("fecha", ""))
		if not trofeos_desbloqueados.has(id_trofeo):
			trofeos_desbloqueados[id_trofeo] = {
				"unlocked_at": srv_ts,
				"fecha": srv_fecha,
			}
			hubo_cambios = true
		elif srv_ts > 0:
			var local_reg: Dictionary = trofeos_desbloqueados[id_trofeo] as Dictionary
			var local_ts: int = int(local_reg.get("unlocked_at", 0))
			if local_ts == 0 or srv_ts < local_ts:
				local_reg["unlocked_at"] = srv_ts
				if not srv_fecha.is_empty():
					local_reg["fecha"] = srv_fecha
				trofeos_desbloqueados[id_trofeo] = local_reg
				hubo_cambios = true

	if hubo_cambios:
		guardar_trofeos()
		trofeos_recargados.emit(_namespace_actual)


func obtener_ids_por_categoria(categoria: String = "todos") -> Array[String]:
	if categoria == "todos" or categoria.is_empty():
		return ORDEN_TROFEOS.duplicate()
	var resultado: Array[String] = []
	for id_trofeo: String in ORDEN_TROFEOS:
		var info: Dictionary = CATALOGO_TROFEOS[id_trofeo] as Dictionary
		if str(info.get("categoria", "")) == categoria:
			resultado.append(id_trofeo)
	return resultado


func esta_desbloqueado(id_trofeo: String) -> bool:
	return trofeos_desbloqueados.has(id_trofeo)


func obtener_registro_desbloqueo(id_trofeo: String) -> Dictionary:
	if trofeos_desbloqueados.has(id_trofeo):
		return (trofeos_desbloqueados[id_trofeo] as Dictionary).duplicate(true)
	return {}


func obtener_total_trofeos(categoria: String = "todos") -> int:
	return obtener_ids_por_categoria(categoria).size()


func obtener_conteo_desbloqueados(categoria: String = "todos") -> int:
	var total: int = 0
	for id_trofeo: String in obtener_ids_por_categoria(categoria):
		if esta_desbloqueado(id_trofeo):
			total += 1
	return total


func obtener_puntos_totales(categoria: String = "todos") -> int:
	var suma: int = 0
	for id_trofeo: String in obtener_ids_por_categoria(categoria):
		var info: Dictionary = CATALOGO_TROFEOS[id_trofeo] as Dictionary
		suma += int(info.get("puntos", 0))
	return suma


func obtener_puntos_desbloqueados(categoria: String = "todos") -> int:
	var suma: int = 0
	for id_trofeo: String in obtener_ids_por_categoria(categoria):
		if esta_desbloqueado(id_trofeo):
			var info: Dictionary = CATALOGO_TROFEOS[id_trofeo] as Dictionary
			suma += int(info.get("puntos", 0))
	return suma


func desbloquear_trofeo(id_trofeo: String) -> bool:
	if not CATALOGO_TROFEOS.has(id_trofeo):
		return false
	if esta_desbloqueado(id_trofeo):
		return false

	var ahora_unix: int = int(Time.get_unix_time_from_system())
	var dt: Dictionary = Time.get_datetime_dict_from_system()
	var fecha_fmt: String = "%04d-%02d-%02d %02d:%02d" % [
		int(dt.get("year", 2026)),
		int(dt.get("month", 1)),
		int(dt.get("day", 1)),
		int(dt.get("hour", 0)),
		int(dt.get("minute", 0)),
	]
	var registro: Dictionary = {
		"unlocked_at": ahora_unix,
		"fecha": fecha_fmt,
	}
	trofeos_desbloqueados[id_trofeo] = registro
	guardar_trofeos()

	if is_instance_valid(reproductor_sonido) and reproductor_sonido.stream != null:
		reproductor_sonido.play()

	var info: Dictionary = CATALOGO_TROFEOS[id_trofeo] as Dictionary
	_encolar_notificacion(info)
	trofeo_desbloqueado.emit(id_trofeo, registro.duplicate(true))

	if id_trofeo in IDS_INCIDENTES_INDIVIDUALES and _todos_incidentes_individuales_completados():
		desbloquear_trofeo("incidentes_todos")

	return true


func registrar_dia_completado(dia: int, integridad_final: int, modo_auditor: bool) -> void:
	if MAPA_DIA_A_TROFEO.has(dia):
		desbloquear_trofeo(str(MAPA_DIA_A_TROFEO[dia]))
	if modo_auditor and dia >= 1 and dia <= 7:
		desbloquear_trofeo("historia_auditor_turno")
	if dia >= 7 and integridad_final >= 80:
		desbloquear_trofeo("historia_integridad_alta")


func registrar_incidente_completado(id_incidente: String) -> void:
	if MAPA_INCIDENTE_A_TROFEO.has(id_incidente):
		desbloquear_trofeo(str(MAPA_INCIDENTE_A_TROFEO[id_incidente]))


func _todos_incidentes_individuales_completados() -> bool:
	for id_trofeo: String in IDS_INCIDENTES_INDIVIDUALES:
		if not esta_desbloqueado(id_trofeo):
			return false
	return true


# Aliases de compatibilidad con nombres anteriores
func cargar_logros() -> void:
	cargar_trofeos()


func guardar_logros() -> void:
	guardar_trofeos()


func obtener_total_logros() -> int:
	return obtener_total_trofeos("todos")


func desbloquear_logro(id_logro: String) -> bool:
	return desbloquear_trofeo(id_logro)


func _encolar_notificacion(info: Dictionary) -> void:
	cola_notificaciones.append(info)
	if not mostrando_notificacion:
		_mostrar_siguiente_notificacion()


func _mostrar_siguiente_notificacion() -> void:
	if cola_notificaciones.is_empty():
		mostrando_notificacion = false
		return

	mostrando_notificacion = true
	var info_actual: Dictionary = cola_notificaciones.pop_front()
	var cat: String = str(info_actual.get("categoria", "historia"))
	var cat_label: String = str(ETIQUETAS_CATEGORIA.get(cat, "Sistema")).to_upper()
	var rareza: String = str(info_actual.get("rareza", "comun"))
	var rareza_label: String = str(ETIQUETAS_RAREZA.get(rareza, "Común"))
	var puntos: int = int(info_actual.get("puntos", 0))

	if is_instance_valid(etiqueta_categoria_toast):
		etiqueta_categoria_toast.text = "TROFEO DESBLOQUEADO  //  %s" % cat_label
	if is_instance_valid(etiqueta_nombre_logro):
		etiqueta_nombre_logro.text = str(info_actual.get("titulo", ""))
	if is_instance_valid(etiqueta_detalle_toast):
		etiqueta_detalle_toast.text = "%s  ·  +%d pts" % [rareza_label, puntos]

	if is_instance_valid(panel_notificacion):
		if is_instance_valid(tween_notificacion) and tween_notificacion.is_running():
			tween_notificacion.kill()

		panel_notificacion.visible = true
		panel_notificacion.modulate.a = 0.0

		tween_notificacion = create_tween()
		tween_notificacion.tween_property(panel_notificacion, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_SINE)
		tween_notificacion.tween_interval(3.0)
		tween_notificacion.tween_property(panel_notificacion, "modulate:a", 0.0, 0.32).set_trans(Tween.TRANS_SINE)
		tween_notificacion.finished.connect(func() -> void:
			if is_instance_valid(panel_notificacion):
				panel_notificacion.visible = false
			_mostrar_siguiente_notificacion()
		)
