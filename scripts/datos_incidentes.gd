class_name DatosIncidentes

const MODO_INCIDENTES_HABILITADO: bool = false
const AVISO_MODO_INCIDENTES_NO_DISPONIBLE: String = "Modo Incidentes no disponible por el momento."

const CATALOGO: Dictionary = {
	"banco_01": {
		"id": "banco_01",
		"titulo": "Transferencia Fantasma",
		"sector": "Banca y Finanzas",
		"dificultad": "Baja",
		"vidas_iniciales": 3,
		"velocidad_base_intrusion": 0.45,
		"orden_desbloqueo": 1,
		"resumen": "Desvío nocturno de fondos desde una cuenta de servicio fuera de horario.",
		"rutas_log": [
			"/var/log/banca/auth_swift.log",
			"/var/log/banca/transacciones.log"
		],
		"evidencias_clave": [
			"token_swift_expirado",
			"ip_interna_caja_04"
		]
	},
	"hospital_01": {
		"id": "hospital_01",
		"titulo": "Pulso Alterado",
		"sector": "Salud y Clínicas",
		"dificultad": "Media",
		"vidas_iniciales": 3,
		"velocidad_base_intrusion": 0.65,
		"orden_desbloqueo": 2,
		"resumen": "Manipulación de telemetría en UCI mediante tarea programada no autorizada.",
		"rutas_log": [
			"/var/log/salud/monitores_uci.log",
			"/var/log/cron/tareas_medicas.log"
		],
		"evidencias_clave": [
			"cron_telemetria_alterado",
			"hash_firmware_uci"
		]
	},
	"logistica_01": {
		"id": "logistica_01",
		"titulo": "Contenedor Ciego",
		"sector": "Logística y Puertos",
		"dificultad": "Alta",
		"vidas_iniciales": 2,
		"velocidad_base_intrusion": 0.85,
		"orden_desbloqueo": 3,
		"resumen": "Borrado selectivo de manifiestos de carga en terminal portuaria automatizada.",
		"rutas_log": [
			"/var/log/puerto/aduana_api.log",
			"/var/log/puerto/sensores_grua.log"
		],
		"evidencias_clave": [
			"manifiesto_borrado_09",
			"sesion_ssh_grua_03"
		]
	}
}


static func obtener_incidente(id_incidente: String) -> Dictionary:
	if CATALOGO.has(id_incidente):
		var datos: Variant = CATALOGO[id_incidente]
		if datos is Dictionary:
			return datos.duplicate(true)
	return {}


static func listar_ordenados() -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for id_inc: Variant in CATALOGO.keys():
		var item: Dictionary = obtener_incidente(str(id_inc))
		if not item.is_empty():
			lista.append(item)
	lista.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("orden_desbloqueo", 999)) < int(b.get("orden_desbloqueo", 999))
	)
	return lista


static func obtener_siguiente_id(id_actual: String) -> String:
	var actual: Dictionary = obtener_incidente(id_actual)
	if actual.is_empty():
		return ""
	var orden_actual: int = int(actual.get("orden_desbloqueo", 0))
	for item: Dictionary in listar_ordenados():
		if int(item.get("orden_desbloqueo", 0)) > orden_actual:
			return str(item.get("id", ""))
	return ""
