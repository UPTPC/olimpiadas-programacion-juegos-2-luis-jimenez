class_name DatosIncidentes

const MODO_INCIDENTES_HABILITADO: bool = true
const DESBLOQUEAR_TODOS_PARA_PRUEBAS: bool = false
const AVISO_MODO_INCIDENTES_NO_DISPONIBLE: String = "Modo Incidentes no disponible por el momento."

const CATALOGO: Dictionary = {
	"incidente_01": {
		"id": "incidente_01",
		"titulo": "Hospital San Lucas // Bloqueo por Phishing",
		"sector": "Salud y Hospitales",
		"dificultad": "Inicial",
		"velocidad_base_intrusion": 0.0,
		"orden_desbloqueo": 1,
		"desbloqueable": true,
		"escena": "res://scenes/incidente_hospital.tscn",
		"resumen": "Estación clínica bloqueada tras un correo de phishing. Explora el sistema local, decodifica el token en Base64 (no es cifrado real) y desbloquea el equipo.",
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
		"titulo": "Red Eléctrica Nacional // Despacho y Subestaciones",
		"sector": "Infraestructura Crítica y Energía",
		"dificultad": "Avanzada",
		"velocidad_base_intrusion": 0.0,
		"orden_desbloqueo": 3,
		"desbloqueable": true,
		"escena": "res://scenes/incidente_electrica.tscn",
		"resumen": "Anomalía de despacho y desvío de carga en la red eléctrica nacional. Audita subestaciones y telemetría, restaura el perfil de balanceo íntegro y estabiliza MW y frecuencia en el simulador.",
		"rutas_log": [
			"/home/despachador/telemetria/mw_actual.log",
			"/home/despachador/telemetria/frecuencia_hz.log",
			"/home/despachador/telemetria/alerta_desvio.log"
		],
		"evidencias_clave": [
			"perfil_balanceo_pico.cfg.bak",
			"regla_desvio_nocturno.cfg",
			"occidente.cfg"
		]
	},
	"incidente_04": {
		"id": "incidente_04",
		"titulo": "Centro Aeroespacial // Telemetría Orbital y Resincronización",
		"sector": "Aeroespacial y Comunicaciones",
		"dificultad": "Experta",
		"velocidad_base_intrusion": 0.0,
		"orden_desbloqueo": 4,
		"desbloqueable": true,
		"escena": "res://scenes/incidente_aeroespacial.tscn",
		"resumen": "Pérdida de enlace satelital en la estación terrena T-09 tras suplantación de portadora y alteración de efemérides. Aísla el script intruso, restaura el bloque firmado y resincroniza el enlace RF.",
		"rutas_log": [
			"/home/vuelo/telemetria_rf/deriva_orbital.log",
			"/home/vuelo/telemetria_rf/ecos_portadora.log",
			"/home/vuelo/telemetria_rf/ventana_enlace.log"
		],
		"evidencias_clave": [
			"spoof_portadora.sh",
			"bloque_orbital_firmado_2026.eph.bak",
			"firmas_orbitales.sha256"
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
