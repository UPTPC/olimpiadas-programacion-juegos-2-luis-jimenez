class_name Dia2Datos

const VELOCIDAD_BASE: float = 0.6
const MULTIPLICADOR_INICIAL: float = 0.60
const ARCHIVOS_INICIALES: Array[String] = ["correo_rrhh", "manual_comandos"]
const ARCHIVOS_PERSISTENTES: Array[String] = ["correo_rrhh", "manual_comandos"]
const COMANDOS_AVANZADOS_DIA2: Array[String] = ["nmap", "whoami", "ssh", "exit", "sudo", "enum4linux"]

const ARCHIVOS_DIA2: Dictionary = {
	"d2_alerta_perimetro.log": """[IDS-PERÍMETRO :: 03:08:14]
PAQUETE : SYN_SCAN [url=nmap {{IP_REAL}}][color=orange]{{IP_REAL}}[/color][/url] -> sector7-core.internal:{{PUERTO_REAL}}
RESUMEN : Barrido inicial sobre servicio expuesto en el nodo perimetral.
PASO 1  : Sondea el origen con [url=nmap {{IP_REAL}}][color=yellow]nmap {{IP_REAL}}[/color][/url] para identificar el puerto activo.""",

	"d2_canal_s7.log": """[AUTH-DAEMON // NODO sector7-core.internal]
EVENTO  : Handshake SSH atípico detectado en puerto 22 (03:10 AM).
PASO 1  : Inspecciona el nodo afectado con [url=ssh operador@sector7-core.internal][color=cyan]ssh operador@sector7-core.internal[/color][/url] ('exit' para volver).""",

	"d2_respaldo_red.log": """[NETFLOW :: SUBRED SECTOR 7 - 03:11 AM]
RUTA    : 10.7.4.19 (sector7-core) => elysium-backup.local:9999
CUENTA  : svc_backup | FIRMA: e4d909c290d0fb1c
DETALLE : Transferencia cifrada saliente fuera de la ventana de respaldo.""",

	"d2_cron_s7.log": """[CRONTAB DEL SISTEMA // DÍA 2]
# HORA      SCRIPT              CUENTA      FIRMA              ESTADO
  04:00 AM  backup_diario.sh    svc_cron    8a1f02b9c011aa04   NOMINAL (Mantenimiento)
  03:11 AM  sync_cache_s7.sh    svc_backup  e4d909c290d0fb1c   ANÓMALO (Fuera de ventana)
PASO 1  : Aísla la línea anómala con [url=grep 03:11 d2_cron_s7.log][color=yellow]grep 03:11 d2_cron_s7.log[/color][/url].""",

	"d2_captura_nodo.png": """+----------------------------------------+
|  CAPTURA DE TERMINAL :: NODO S7-NODE   |
|  .----------------------------------.  |
|  | root@s7-node:~# ./sync --silent  |  |
|  | [OK] canal cifrado -> /mnt/sec7  |  |
|  | [!] sesion remota sin registro   |  |
|  '----------------------------------'  |
+----------------------------------------+
PASO 1  : Extrae las propiedades ocultas con [url=exiftool d2_captura_nodo.png][color=cyan]exiftool d2_captura_nodo.png[/color][/url]."""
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
			return "[color=yellow]>>> [DÍA 2 - PASO 1/4]: Alerta perimetral capturada. Revisa [url=leer d2_alerta_perimetro.log][color=cyan]d2_alerta_perimetro.log[/color][/url] para identificar el origen.[/color]\n"
		2:
			return "[color=yellow]>>> [DÍA 2 - PASO 2/4]: Perímetro estabilizado. Llegó un aviso de autenticación en [url=leer d2_canal_s7.log][color=cyan]d2_canal_s7.log[/color][/url].[/color]\n"
		3:
			return "[color=yellow]>>> [DÍA 2 - PASO 3/4]: Canal sellado. Se aislaron dos registros de respaldo ([url=leer d2_respaldo_red.log][color=cyan]d2_respaldo_red.log[/color][/url] y [url=leer d2_cron_s7.log][color=cyan]d2_cron_s7.log[/color][/url]).[/color]\n"
		4:
			return "[color=yellow]>>> [DÍA 2 - PASO 4/4]: Cruce confirmado. Queda una captura del nodo ([url=leer d2_captura_nodo.png][color=cyan]d2_captura_nodo.png[/color][/url]) pendiente de análisis EXIF.[/color]\n"
		_:
			return ""


static func obtener_pista_progresion(fase: String) -> String:
	match fase:
		"fase_1":
			return "[color=cyan]>>> [SESIÓN]: Puedes validar tu usuario actual con [url=whoami][color=yellow]whoami[/color][/url] antes de iniciar el sondeo.[/color]\n\n"
		"fase_2":
			return "[color=cyan]>>> [ACCESO]: Conéctate al nodo con [url=ssh operador@sector7-core.internal][color=yellow]ssh operador@sector7-core.internal[/color][/url] ('exit' para volver) para inspeccionar el canal.[/color]\n\n"
		"fase_3":
			return "[color=cyan]>>> [RED]: Si necesitas contexto de cuentas, ejecuta [url=enum4linux sector7-core.internal][color=yellow]enum4linux sector7-core.internal[/color][/url] y revisa el crontab.[/color]\n\n"
		"fase_4":
			return "[color=cyan]>>> [FORENSE]: Revisa la captura con [url=exiftool d2_captura_nodo.png][color=yellow]exiftool d2_captura_nodo.png[/color][/url] para completar la evidencia del día.[/color]\n\n"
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


static func obtener_rastro_contencion(paso_resuelto: int) -> String:
	match paso_resuelto:
		1:
			return "[color=#00ff99][RASTRO S7] Contención 1/4: Perímetro externo bloqueado.[/color]\n"
		2:
			return "[color=#00ff99][RASTRO S7] Contención 2/4: Canal administrativo S7 sellado.[/color]\n"
		3:
			return "[color=#00ff99][RASTRO S7] Contención 3/4: Anomalía de respaldo 03:11 aislada.[/color]\n"
		4:
			return "[color=#00ff99][RASTRO S7] Contención 4/4: Evidencia forense del nodo verificada.[/color]\n"
		_:
			return ""


static func obtener_microsuceso_paso(paso_nuevo: int) -> String:
	match paso_nuevo:
		2:
			return "[color=#7da88d][SECTOR 7 :: TELEMETRÍA] Latencia estabilizada (14ms); detectado eco residual en demonio SSH (puerto 22).[/color]\n"
		3:
			return "[color=#7da88d][SECTOR 7 :: TELEMETRÍA] Sellado S7 registrado. Barrido lateral detecta ráfaga saliente hacia subred de respaldo.[/color]\n"
		4:
			return "[color=#7da88d][SECTOR 7 :: TELEMETRÍA] Subred de respaldo cerrada; volcado temporal de consola capturado en /mnt/sec7.[/color]\n"
		_:
			return ""


static func obtener_pista_quimera_paso(paso_resuelto: int) -> String:
	match paso_resuelto:
		1:
			return "[color=#9ec4b0]>>> [FRAGMENTO DE TRÁFICO]: En los paquetes descartados aparece una etiqueta repetida: 'PROYECTO QUIMERA :: PARTIDA PRESUPUESTARIA Q4'. ¿Por qué un nodo de soporte mueve fondos así?[/color]\n"
		2:
			return "[color=#9ec4b0]>>> [FRAGMENTO DE TRÁFICO]: Al cerrarse el túnel SSH quedó un memo truncado: 'Ampliar llamado de personal nocturno; rotación estricta sin preguntas'.[/color]\n"
		3:
			return "[color=#9ec4b0]>>> [FRAGMENTO DE TRÁFICO]: El intruso no buscaba cuentas bancarias: sus consultas rastreaban registros antiguos bajo el nombre clave Quimera.[/color]\n"
		4:
			return "[color=#9ec4b0]>>> [FRAGMENTO DE TRÁFICO]: Quedó una nota residual: 'Recorte de presupuesto en auditoría para sostener Quimera...'. El detalle completo está cifrado para turnos superiores.[/color]\n\n"
		_:
			return ""


static func obtener_reaccion_intruso(accion: String, objetivo: String = "", exito: bool = true, paso_actual: int = 1) -> String:
	var cmd: String = accion.strip_edges().to_lower()
	var obj: String = objetivo.strip_edges().to_lower()
	match cmd:
		"leer":
			match obj:
				"d2_alerta_perimetro.log":
					return "[color=purple][INTRUSO]: ¿Mirando el paquete SYN en tu firewall? Llegas tarde, ya sondeé esa interfaz.[/color]\n\n"
				"d2_canal_s7.log":
					return "[color=purple][INTRUSO]: Ese handshake en el puerto 22 no era para ti... ni se te ocurra sellar el canal.[/color]\n\n"
				"d2_respaldo_red.log":
					return "[color=purple][INTRUSO]: ¿Rastreando la salida hacia elysium-backup? Mantén la vista en tu turno, operador.[/color]\n\n"
				"d2_cron_s7.log":
					return "[color=purple][INTRUSO]: ¿Revisando el crontab? A las 03:11 AM nadie vigila este turno... hasta ahora.[/color]\n\n"
				"d2_captura_nodo.png":
					return "[color=purple][INTRUSO]: ¡Aléjate de esa captura de s7-node! No deberías estar revisando metadatos.[/color]\n\n"
				"correo_rrhh":
					return "[color=purple][INTRUSO]: ¿Releyendo la directiva de silencio de RRHH? Con tan poco personal, hasta un novato les sirve.[/color]\n\n"
				_:
					return ""
		"whoami":
			if paso_actual >= 3:
				return "[color=purple][INTRUSO]: Sigues comprobando credenciales... sabes bien que estás sobrepasando tu nivel.[/color]\n\n"
			return "[color=purple][INTRUSO]: ¿Comprobando quién eres? Con el recorte de presupuesto de Elysium, solo eres otro operador de turno.[/color]\n\n"
		"nmap":
			var blanco_n: String = obj if not obj.is_empty() else "la subred"
			if paso_actual >= 3:
				return "[color=purple][INTRUSO]: Deja de barrer %s. Si sigues mapeando nodos vas a encontrar lo que no debes.[/color]\n\n" % blanco_n
			return "[color=purple][INTRUSO]: Sigue escaneando %s... solo vas a ver los puertos que quise dejar expuestos.[/color]\n\n" % blanco_n
		"ssh":
			if exito:
				var blanco_s: String = obj if not obj.is_empty() else "sector7"
				if paso_actual >= 3:
					return "[color=purple][INTRUSO]: ¿Otra sesión SSH hacia %s? Estás cerrando mis rutas más rápido de lo previsto.[/color]\n\n" % blanco_s
				return "[color=purple][INTRUSO]: ¿Asomándote por SSH a %s? Cuidado con lo que encuentras en ese nodo.[/color]\n\n" % blanco_s
			return "[color=purple][INTRUSO]: Ni lo intentes por ahí; ese túnel no responde a tus credenciales.[/color]\n\n"
		"sudo":
			if exito:
				if paso_actual >= 3:
					return "[color=purple][INTRUSO]: ¿Auditando privilegios ahora? Aunque eleves consultas, Elysium no te va a explicar qué financia Quimera.[/color]\n\n"
				return "[color=purple][INTRUSO]: ¿Auditando privilegios con sudo? Tus permisos siguen atados por la directiva corporativa.[/color]\n\n"
			return "[color=purple][INTRUSO]: Jaja, ni siquiera tienes root en tu propia consola.[/color]\n\n"
		"enum4linux":
			if paso_actual >= 3:
				return "[color=purple][INTRUSO]: Deja de enumerar cuentas internas; no quiero ruido en esos recursos.[/color]\n\n"
			return "[color=purple][INTRUSO]: ¿Enumerando cuentas y recursos SMB? Eso no va a cerrar mi puerta trasera.[/color]\n\n"
		"ping":
			if paso_actual >= 3:
				return "[color=purple][INTRUSO]: ¿Aún midiendo latencia? Estás demasiado atento a cada paquete.[/color]\n\n"
			return "[color=purple][INTRUSO]: Mandando ecos ICMP... ¿crees que un ping va a frenar la extracción?[/color]\n\n"
		"traza":
			if paso_actual >= 3:
				return "[color=purple][INTRUSO]: Corta esa traza ya. No necesito que sigas el salto hacia el respaldo.[/color]\n\n"
			return "[color=purple][INTRUSO]: Trazando saltos por la subred... ya reboté mi ruta tres veces.[/color]\n\n"
		"aislar":
			if paso_actual >= 3:
				return "[color=purple][INTRUSO]: Cada nodo que aíslas me deja menos margen... empieza a ser molesto.[/color]\n\n"
			return "[color=purple][INTRUSO]: Aíslas un nodo y yo salto al siguiente enlace interno.[/color]\n\n"
		"bloquear":
			if exito:
				return "[color=purple][INTRUSO]: ¡Tsk! Cortaste mi IP %s... tendré que abrir otro pivote.[/color]\n\n" % obj
			return "[color=purple][INTRUSO]: Bloqueando señuelos otra vez. Gracias por distraerte con esa IP falsa.[/color]\n\n"
		"cortar":
			if exito:
				return "[color=purple][INTRUSO]: Cerraste el puerto %s justo a tiempo... no subestimaré tu turno.[/color]\n\n" % obj
			return "[color=purple][INTRUSO]: Ese puerto estaba vacío; mi flujo real pasa por otro lado.[/color]\n\n"
		"sellar":
			if exito:
				return "[color=purple][INTRUSO]: ¿Sellaste el canal S7? Maldición... me dejaste fuera del acceso administrativo.[/color]\n\n"
			return "[color=purple][INTRUSO]: Token incorrecto. La puerta del Sector 7 sigue abierta para mí.[/color]\n\n"
		"correlacionar":
			return "[color=purple][INTRUSO]: ¡Enlazaste el flujo de red con el cron de las 03:11! No debiste ver esa firma.[/color]\n\n"
		"verificar":
			if exito:
				return "[color=purple][INTRUSO]: Aislaste sync_cache_s7.sh... me estás cortando las rutas silenciosas.[/color]\n\n"
			return "[color=purple][INTRUSO]: Esa hora es mantenimiento normal. Sigue buscando a ciegas.[/color]\n\n"
		"exiftool":
			var blanco_e: String = obj if not obj.is_empty() else "esa captura"
			return "[color=purple][INTRUSO]: ¡Basta! Aléjate de los metadatos de %s; si sigues tirando de ese hilo verás lo que oculta Quimera.[/color]\n\n" % blanco_e
		"grep":
			if paso_actual >= 3:
				return "[color=purple][INTRUSO]: Filtrando con grep otra vez... estás demasiado cerca de las marcas de tiempo reales.[/color]\n\n"
			return "[color=purple][INTRUSO]: Filtrando líneas con grep... veamos si entiendes lo que buscas.[/color]\n\n"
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
