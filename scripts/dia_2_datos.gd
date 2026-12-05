class_name Dia2Datos

const VELOCIDAD_BASE: float = 0.6
const MULTIPLICADOR_INICIAL: float = 0.60
const ARCHIVOS_INICIALES: Array[String] = ["correo_rrhh", "manual_comandos"]
const ARCHIVOS_PERSISTENTES: Array[String] = ["correo_rrhh", "manual_comandos"]
const COMANDOS_AVANZADOS_DIA2: Array[String] = ["nmap", "whoami", "ssh", "exit", "sudo", "enum4linux"]


static func obtener_pista_progresion(fase: String) -> String:
	match fase:
		"fase_1":
			return "[color=cyan]>>> [PROGRESIÓN DÍA 2 - FASE 1]: Comienza verificando tu identidad con [url=whoami][color=yellow]whoami[/color][/url] y mapeando la red con [url=nmap sector7-core.internal][color=yellow]nmap sector7-core.internal[/color][/url]. Consulta 'manual_comandos' cuando lo necesites.[/color]\n\n"
		"fase_2":
			return "[color=cyan]>>> [PROGRESIÓN DÍA 2 - FASE 2]: Registro SSH detectado. Prueba acceder con [url=ssh operador@sector7-core.internal][color=yellow]ssh operador@sector7-core.internal[/color][/url] ('exit' para volver) o enumera recursos con [url=enum4linux sector7-core.internal][color=yellow]enum4linux sector7-core.internal[/color][/url].[/color]\n\n"
		"fase_3":
			return "[color=cyan]>>> [PROGRESIÓN DÍA 2 - FASE 3]: Actividad privilegiada detectada. Audita tus permisos bajo Directiva Sector 7 con [url=sudo -l][color=yellow]sudo -l[/color][/url] o [url=sudo estado][color=yellow]sudo estado[/color][/url].[/color]\n\n"
		_:
			return ""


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
