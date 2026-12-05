class_name Dia2Datos

const VELOCIDAD_BASE: float = 0.6
const MULTIPLICADOR_INICIAL: float = 0.60
const ARCHIVOS_INICIALES: Array[String] = ["correo_rrhh", "manual_comandos"]
const ARCHIVOS_PERSISTENTES: Array[String] = ["correo_rrhh", "manual_comandos"]


static func obtener_archivos_iniciales() -> Array[String]:
	return ARCHIVOS_INICIALES.duplicate()


static func es_archivo_persistente(nombre: String) -> bool:
	return ARCHIVOS_PERSISTENTES.has(nombre)


static func esta_jornada_completa(
	sellar_resuelto: bool,
	logs_resuelto: bool,
	ips_bloqueadas: Array[String],
	puertos_cerrados: Array[String],
	exif_captura: bool,
	exif_camara: bool
) -> bool:
	var tiene_red: bool = not ips_bloqueadas.is_empty() or not puertos_cerrados.is_empty()
	var tiene_exif: bool = exif_captura or exif_camara
	return sellar_resuelto and logs_resuelto and tiene_red and tiene_exif
