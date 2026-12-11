class_name Dia2Datos

const VELOCIDAD_BASE: float = 0.6
const MULTIPLICADOR_INICIAL: float = 0.60
const ARCHIVOS_INICIALES: Array[String] = ["correo_rrhh", "manual_comandos"]
const ARCHIVOS_PERSISTENTES: Array[String] = ["correo_rrhh", "manual_comandos"]
const COMANDOS_AVANZADOS_DIA2: Array[String] = ["nmap", "whoami", "ssh", "exit", "sudo", "enum4linux"]

const ARCHIVOS_DIA2: Dictionary = {
	"d2_alerta_perimetro.log": """[REGISTRO PERIMETRAL DÍA 2 - 03:08 AM]
ORIGEN ANÓMALO: [url=nmap {{IP_REAL}}][color=orange]{{IP_REAL}}[/color][/url] -> sector7-core.internal:{{PUERTO_REAL}}
ESTADO: Sondeo activo sobre servicio expuesto (puerto {{PUERTO_REAL}}).
ACCIÓN SUGERIDA: Verifica los puertos con 'nmap {{IP_REAL}}' y contén la amenaza ejecutando [url=bloquear {{IP_REAL}}][color=red]bloquear {{IP_REAL}}[/color][/url] o [url=cortar {{PUERTO_REAL}}][color=red]cortar {{PUERTO_REAL}}[/color][/url].""",

	"d2_canal_s7.log": """[REGISTRO SSH INTERNO DÍA 2 - 03:10 AM]
NODO OBJETIVO: sector7-core.internal (puerto 22)
ALERTA: Intento de secuestro de canal administrativo en Sector 7.
TOKEN DE SELLADO CIFRADO (Base64): U0VDVE9SNy1TU0g=
ACCIÓN SUGERIDA: Puedes inspeccionar el nodo con [url=ssh operador@sector7-core.internal][color=cyan]ssh operador@sector7-core.internal[/color][/url] ('exit' para volver), decodificar el token con 'base64 -d U0VDVE9SNy1TU0g=' y aplicar 'sellar SECTOR7-SSH'.""",

	"d2_respaldo_red.log": """[FLUJO DE SUBRED DÍA 2 - 03:11 AM]
ORIGEN: 10.7.4.19 (sector7-core) -> DESTINO: elysium-backup.local:9999
ACTOR: svc_backup | FIRMA: e4d909c290d0fb1c
ALERTA: Transferencia cifrada saliente fuera de la ventana autorizada.""",

	"d2_cron_s7.log": """[TAREAS PROGRAMADAS CRON DÍA 2]
# HORARIO   PROCESO             ACTOR       FIRMA              ESTADO
  04:00 AM  backup_diario.sh    svc_cron    8a1f02b9c011aa04   NOMINAL (Mantenimiento)
  03:11 AM  sync_cache_s7.sh    svc_backup  e4d909c290d0fb1c   ANÓMALO (Fuera de ventana)
ACCIÓN SUGERIDA: Contrasta el horario con 'grep 03:11 d2_cron_s7.log' y ejecuta [url=correlacionar d2_respaldo_red.log d2_cron_s7.log][color=cyan]correlacionar d2_respaldo_red.log d2_cron_s7.log[/color][/url] (o 'verificar 03:11').""",

	"d2_captura_nodo.png": """+----------------------------------------+
|  CAPTURA DE TERMINAL :: NODO S7-NODE   |
|  .----------------------------------.  |
|  | root@s7-node:~# ./sync --silent  |  |
|  | [OK] canal cifrado -> /mnt/sec7  |  |
|  | [!] sesion remota sin registro   |  |
|  '----------------------------------'  |
+----------------------------------------+
ACCIÓN SUGERIDA: Inspecciona los metadatos EXIF con [url=exiftool d2_captura_nodo.png][color=cyan]exiftool d2_captura_nodo.png[/color][/url] y revisa tus privilegios con [url=sudo -l][color=yellow]sudo -l[/color][/url] o [url=sudo estado][color=yellow]sudo estado[/color][/url]."""
}

const METADATOS_DIA2: Dictionary = {
	"d2_respaldo_red.log": {
		"origen_ruta": "/var/log/net/d2_respaldo_red.log",
		"timestamp": "03:11",
		"usuario_actor": "svc_backup",
		"hash_firma": "e4d909c290d0fb1c",
		"fuente_log": "red",
		"relevancia": "alta"
	},
	"d2_cron_s7.log": {
		"origen_ruta": "/var/log/cron/d2_cron_s7.log",
		"timestamp": "03:11",
		"usuario_actor": "svc_backup",
		"hash_firma": "e4d909c290d0fb1c",
		"fuente_log": "sistema",
		"relevancia": "alta"
	}
}


static func tiene_archivo(clave: String) -> bool:
	return ARCHIVOS_DIA2.has(clave.strip_edges().to_lower())


static func obtener_contenido(clave: String, ip_real: String = "", puerto_real: String = "") -> String:
	var key: String = clave.strip_edges().to_lower()
	if not ARCHIVOS_DIA2.has(key):
		return ""
	var ip_segura: String = ip_real if not ip_real.is_empty() else "192.168.1.50"
	var puerto_seguro: String = puerto_real if not puerto_real.is_empty() else "443"
	var texto: String = str(ARCHIVOS_DIA2[key])
	return texto.replace("{{IP_REAL}}", ip_segura).replace("{{PUERTO_REAL}}", puerto_seguro)


static func obtener_paso_actual(
	tiene_red: bool,
	sellar_resuelto: bool,
	logs_resuelto: bool,
	exif_resuelto: bool
) -> int:
	if not tiene_red:
		return 1
	if not sellar_resuelto:
		return 2
	if not logs_resuelto:
		return 3
	if not exif_resuelto:
		return 4
	return 5


static func obtener_archivos_paso(paso: int) -> Array[String]:
	match paso:
		1:
			return ["d2_alerta_perimetro.log"]
		2:
			return ["d2_canal_s7.log"]
		3:
			return ["d2_respaldo_red.log", "d2_cron_s7.log"]
		4:
			return ["d2_captura_nodo.png"]
		_:
			return []


static func obtener_aviso_paso(paso: int) -> String:
	match paso:
		1:
			return "[color=yellow]>>> [DÍA 2 - PASO 1/4]: Primer registro capturado ('d2_alerta_perimetro.log'). Abre el archivo con [url=leer d2_alerta_perimetro.log][color=cyan]leer d2_alerta_perimetro.log[/color][/url].[/color]\n"
		2:
			return "[color=yellow]>>> [DÍA 2 - PASO 2/4]: Perímetro contenido. Nuevo registro SSH ([url=leer d2_canal_s7.log][color=cyan]d2_canal_s7.log[/color][/url]) disponible en el panel.[/color]\n"
		3:
			return "[color=yellow]>>> [DÍA 2 - PASO 3/4]: Canal sellado. Capturados 'd2_respaldo_red.log' y 'd2_cron_s7.log' para cruce de horarios.[/color]\n"
		4:
			return "[color=yellow]>>> [DÍA 2 - PASO 4/4]: Anomalía horaria aislada. Evidencia visual ([url=exiftool d2_captura_nodo.png][color=cyan]d2_captura_nodo.png[/color][/url]) lista para análisis EXIF.[/color]\n"
		_:
			return ""


static func obtener_pista_progresion(fase: String) -> String:
	match fase:
		"fase_1":
			return "[color=cyan]>>> [PROGRESIÓN DÍA 2 - FASE 1]: Puedes confirmar tu sesión con [url=whoami][color=yellow]whoami[/color][/url] y revisar 'manual_comandos' sin prisa.[/color]\n\n"
		"fase_2":
			return "[color=cyan]>>> [PROGRESIÓN DÍA 2 - FASE 2]: Inspecciona el nodo con [url=ssh operador@sector7-core.internal][color=yellow]ssh operador@sector7-core.internal[/color][/url] ('exit' para volver), decodifica con 'base64 -d' y sella el canal.[/color]\n\n"
		"fase_3":
			return "[color=cyan]>>> [PROGRESIÓN DÍA 2 - FASE 3]: Enumera recursos con [url=enum4linux sector7-core.internal][color=yellow]enum4linux sector7-core.internal[/color][/url], filtra con 'grep' y cruza los dos logs del respaldo.[/color]\n\n"
		"fase_4":
			return "[color=cyan]>>> [PROGRESIÓN DÍA 2 - FASE 4]: Extrae metadatos con [url=exiftool d2_captura_nodo.png][color=yellow]exiftool d2_captura_nodo.png[/color][/url] y audita permisos bajo Directiva Sector 7 con [url=sudo -l][color=yellow]sudo -l[/color][/url] o [url=sudo estado][color=yellow]sudo estado[/color][/url].[/color]\n\n"
		_:
			return ""


static func obtener_recordatorio_paso(paso: int, ip_real: String, puerto_real: String) -> String:
	var ip_segura: String = ip_real if not ip_real.is_empty() else "192.168.1.50"
	var puerto_seguro: String = puerto_real if not puerto_real.is_empty() else "443"
	match paso:
		1:
			return "\n[color=#ffaa00]>>> [RECORDATORIO DÍA 2 - PASO 1]: Lee 'd2_alerta_perimetro.log' y bloquea la IP (%s) o corta el puerto (%s).[/color]\n\n" % [ip_segura, puerto_seguro]
		2:
			return "\n[color=#ffaa00]>>> [RECORDATORIO DÍA 2 - PASO 2]: Abre 'd2_canal_s7.log', decodifica el token Base64 y ejecuta 'sellar <clave>'.[/color]\n\n"
		3:
			return "\n[color=#ffaa00]>>> [RECORDATORIO DÍA 2 - PASO 3]: Cruza 'd2_respaldo_red.log' y 'd2_cron_s7.log' con 'correlacionar' (o 'verificar 03:11').[/color]\n\n"
		4:
			return "\n[color=#ffaa00]>>> [RECORDATORIO DÍA 2 - PASO 4]: Analiza 'd2_captura_nodo.png' con 'exiftool d2_captura_nodo.png' para cerrar la jornada.[/color]\n\n"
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
