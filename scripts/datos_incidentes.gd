class_name DatosIncidentes

const MODO_INCIDENTES_HABILITADO: bool = true
const AVISO_MODO_INCIDENTES_NO_DISPONIBLE: String = "Modo Incidentes no disponible por el momento."

const CATALOGO: Dictionary = {
	"incidente_01": {
		"id": "incidente_01",
		"titulo": "Hospital San Lucas // Bloqueo por Phishing",
		"sector": "Salud y Hospitales",
		"dificultad": "Inicial",
		"vidas_iniciales": 3,
		"velocidad_base_intrusion": 0.0,
		"orden_desbloqueo": 1,
		"desbloqueable": true,
		"escena": "res://scenes/incidente_hospital.tscn",
		"resumen": "Estación clínica bloqueada tras un correo de phishing. Explora el sistema local, recupera el token cifrado y desbloquea el equipo.",
		"rutas_log": [
			"/home/medico/registros/red_clinica.log",
			"/home/medico/registros/.sesion_auditoria.log"
		],
		"evidencias_clave": [
			"factura_proveedor.eml",
			"token_respaldo.b64"
		]
	},
	"incidente_02": {
		"id": "incidente_02",
		"titulo": "Grupo Andina S.A. // Fuga y Alteración Contable",
		"sector": "Corporativo y Finanzas",
		"dificultad": "Media",
		"vidas_iniciales": 3,
		"velocidad_base_intrusion": 0.0,
		"orden_desbloqueo": 2,
		"desbloqueable": true,
		"escena": "res://scenes/incidente_empresa.tscn",
		"resumen": "Un archivo financiero clave fue alterado y preparado para fuga externa. Investiga las carpetas corporativas, restaura la versión íntegra y elimina el paquete exfiltrado.",
		"rutas_log": [
			"/home/analista/administracion/registro_accesos.log",
			"/home/analista/correo_interno/alerta_integridad.eml"
		],
		"evidencias_clave": [
			"balance_q4_oficial.csv",
			"paquete_exfiltracion.tar.enc"
		]
	},
	"incidente_03": {
		"id": "incidente_03",
		"titulo": "",
		"sector": "",
		"dificultad": "",
		"vidas_iniciales": 3,
		"velocidad_base_intrusion": 0.85,
		"orden_desbloqueo": 3,
		"desbloqueable": false,
		"resumen": "",
		"rutas_log": [],
		"evidencias_clave": []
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
