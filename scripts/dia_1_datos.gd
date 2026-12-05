class_name Dia1Datos

const DatosBase = preload("res://scripts/datos_capacitacion_dia1.gd")

const FLUJO_INICIAL: float = 0.0
const VENTANA_ACTIVA: int = DatosBase.VENTANA_ACTIVA_DIA1


static func obtener_archivos_iniciales() -> Array[String]:
	return DatosBase.construir_ventana_inicial(VENTANA_ACTIVA)


static func tiene_archivo(clave: String) -> bool:
	return DatosBase.ARCHIVOS_PRACTICA.has(clave.strip_edges().to_lower())


static func obtener_contenido(clave: String) -> String:
	return DatosBase.obtener_contenido_archivo(clave)


static func rotar_reto(activos: Array[String], resueltos: Array[String], resuelto: String) -> Dictionary:
	return DatosBase.rotar_ventana_resuelto(activos, resueltos, resuelto, VENTANA_ACTIVA)


static func validar_extraccion(activos: Array[String], dato: String) -> String:
	return DatosBase.validar_respuesta_reto(activos, dato)
