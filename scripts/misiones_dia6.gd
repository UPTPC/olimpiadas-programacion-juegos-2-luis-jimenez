extends "res://scripts/mision_dia_base.gd"

# Lógica pura de seguimiento para el Día 6 (Contención avanzada — 12 pasos).
# Usuario: auditor | Grupos: auditor, sector7, operador, soporte.

const PASOS: Array[Dictionary] = [
	{
		"id": "d6_paso_1",
		"titulo": "Paso 1 — Crea una bóveda segura para tus pruebas",
		"objetivo": "Usa mkdir -p para crear la carpeta /home/operador/boveda_d6 (la opción -p evita errores si ya existe).",
		"ruta": "/home/operador/boveda_d6",
		"comando": "mkdir -p /home/operador/boveda_d6",
		"hallazgo": "Carpeta segura /home/operador/boveda_d6 creada para resguardar tus pruebas.",
	},
	{
		"id": "d6_paso_2",
		"titulo": "Paso 2 — Lista los procesos activos del sistema",
		"objetivo": "Ejecuta ps aux (lista de todos los procesos activos con usuario, PID y comando) para inspeccionar qué está corriendo en NODE-S7.",
		"ruta": "NODE-S7 (procesos)",
		"comando": "ps aux",
		"hallazgo": "Tabla de procesos obtenida: systemd, sshd, elysium-ui, postgres y un script activo.",
	},
	{
		"id": "d6_paso_3",
		"titulo": "Paso 3 — Filtra el proceso sospechoso de limpieza",
		"objetivo": "Combina ps aux con una tubería (|) y grep limpiador para ubicar el PID del script de purga.",
		"ruta": "NODE-S7 (procesos)",
		"comando": "ps aux | grep limpiador",
		"hallazgo": "Proceso sospechoso localizado: PID 4127 (/opt/elysium-suite/limpiador_qproject.sh --purge).",
	},
	{
		"id": "d6_paso_4",
		"titulo": "Paso 4 — Inspecciona el script de purga nocturna",
		"objetivo": "Usa cat sobre /opt/elysium-suite/limpiador_qproject.sh para revisar qué archivos intenta eliminar.",
		"ruta": "/opt/elysium-suite/limpiador_qproject.sh",
		"comando": "cat /opt/elysium-suite/limpiador_qproject.sh",
		"hallazgo": "El script borra reporte_dia*.txt y logs de Q-PROJECT por orden de [COMITÉ INTERNO].",
	},
	{
		"id": "d6_paso_5",
		"titulo": "Paso 5 — Quita permisos de ejecución al script",
		"objetivo": "Ejecuta chmod -x para desactivar el permiso de ejecución y evitar que limpiador_qproject.sh vuelva a lanzarse.",
		"ruta": "/opt/elysium-suite/limpiador_qproject.sh",
		"comando": "chmod -x /opt/elysium-suite/limpiador_qproject.sh",
		"hallazgo": "Permiso de ejecución removido (-x); el script quedó neutralizado en disco.",
	},
	{
		"id": "d6_paso_6",
		"titulo": "Paso 6 — Detén el proceso activo del limpiador",
		"objetivo": "Usa kill -9 4127 (-9 envía SIGKILL: cierre forzado inmediato) usando el PID (número de identificación del proceso) del Paso 3.",
		"ruta": "PID 4127",
		"comando": "kill -9 4127",
		"hallazgo": "Proceso limpiador (PID 4127) terminado en memoria.",
	},
	{
		"id": "d6_paso_7",
		"titulo": "Paso 7 — Confirma que el proceso ya no esté activo",
		"objetivo": "Vuelve a ejecutar ps aux | grep limpiador para verificar que el PID 4127 desapareció de la lista.",
		"ruta": "NODE-S7 (procesos)",
		"comando": "ps aux | grep limpiador",
		"hallazgo": "Confirmado: el proceso limpiador ya no aparece en ejecución.",
	},
	{
		"id": "d6_paso_8",
		"titulo": "Paso 8 — Respalda tu expediente del Día 5",
		"objetivo": "Usa cp para guardar una copia de seguridad (reporte_dia5.bak) dentro de /home/operador/boveda_d6/.",
		"ruta": "/home/operador/boveda_d6/reporte_dia5.bak",
		"comando": "cp /home/operador/reporte_dia5.txt /home/operador/boveda_d6/reporte_dia5.bak",
		"hallazgo": "Copia de seguridad reporte_dia5.bak asegurada dentro de /home/operador/boveda_d6.",
	},
	{
		"id": "d6_paso_9",
		"titulo": "Paso 9 — Lee el registro crítico antes de moverlo",
		"objetivo": "Usa cat para revisar /sector7/evidencia_critica_d6.log y confirmar la última orden del comité.",
		"ruta": "/sector7/evidencia_critica_d6.log",
		"comando": "cat /sector7/evidencia_critica_d6.log",
		"hallazgo": "Orden emitida por [COMITÉ INTERNO]; el archivo maestro sigue sellado en /root/ bajo autorización de Supervisión.",
	},
	{
		"id": "d6_paso_10",
		"titulo": "Paso 10 — Mueve la evidencia crítica a tu bóveda",
		"objetivo": "Usa mv para aislar /sector7/evidencia_critica_d6.log dentro de /home/operador/boveda_d6/.",
		"ruta": "/home/operador/boveda_d6/evidencia_critica_d6.log",
		"comando": "mv /sector7/evidencia_critica_d6.log /home/operador/boveda_d6/evidencia_critica_d6.log",
		"hallazgo": "evidencia_critica_d6.log movido desde /sector7/ hacia tu bóveda segura.",
	},
	{
		"id": "d6_paso_11",
		"titulo": "Paso 11 — Protege la evidencia en solo lectura",
		"objetivo": "Aplica chmod 400 (4 = solo lectura para el dueño, 00 = sin permisos para grupo ni otros) para dejar evidencia_critica_d6.log en -r--------.",
		"ruta": "/home/operador/boveda_d6/evidencia_critica_d6.log",
		"comando": "chmod 400 /home/operador/boveda_d6/evidencia_critica_d6.log",
		"hallazgo": "Permisos actualizados a solo lectura para tu usuario (-r--------).",
	},
	{
		"id": "d6_paso_12",
		"titulo": "Paso 12 — Verifica contenido y permisos finales",
		"objetivo": "Ejecuta ls -la /home/operador/boveda_d6 para confirmar ambos archivos y sus permisos finales.",
		"ruta": "/home/operador/boveda_d6",
		"comando": "ls -la /home/operador/boveda_d6",
		"hallazgo": "Bóveda Día 6 verificada con reporte_dia5.bak y evidencia_critica_d6.log (-r--------).",
	},
]

const RUTA_BOVEDA: String = "/home/operador/boveda_d6"
const RUTA_SCRIPT: String = "/opt/elysium-suite/limpiador_qproject.sh"
const RUTA_BACKUP: String = "/home/operador/boveda_d6/reporte_dia5.bak"
const RUTA_EVIDENCIA_ORIG: String = "/sector7/evidencia_critica_d6.log"
const RUTA_EVIDENCIA_BOVEDA: String = "/home/operador/boveda_d6/evidencia_critica_d6.log"
const INTEGRIDAD_INICIAL: int = 77
const AMENAZA_INICIAL: int = 57

var estado: Dictionary = {
	"d6_paso_1": false,
	"d6_paso_2": false,
	"d6_paso_3": false,
	"d6_paso_4": false,
	"d6_paso_5": false,
	"d6_paso_6": false,
	"d6_paso_7": false,
	"d6_paso_8": false,
	"d6_paso_9": false,
	"d6_paso_10": false,
	"d6_paso_11": false,
	"d6_paso_12": false,
}

var _msg_enviados: Dictionary = {
	"p3": false,
	"p5": false,
	"p6": false,
	"p10": false,
}


func evaluar_comando(linea_raw: String, resultado: Dictionary, cwd_actual: String, shell: Object = null) -> Dictionary:
	var cambio: bool = false
	var mensajes_hacker: Array[Dictionary] = []
	var delta_integridad: int = 0
	var delta_amenaza: int = 0
	var ok_cmd: bool = bool(resultado.get("ok", false))
	var out_cmd: String = str(resultado.get("stdout", ""))
	var linea: String = linea_raw.strip_edges()

	var nodos: Dictionary = {}
	if shell != null:
		var nodos_raw: Variant = shell.get("_nodos")
		if nodos_raw is Dictionary:
			nodos = nodos_raw as Dictionary

	var subcomandos: Array[String] = _dividir_subcomandos(linea)
	for sub: String in subcomandos:
		var s: String = sub.strip_edges()
		var sb: String = s.to_lower()
		var tokens: PackedStringArray = s.split(" ", false)
		if tokens.is_empty():
			continue
		var cmd: String = str(tokens[0]).to_lower()
		var en_opt_suite: bool = cwd_actual == "/opt/elysium-suite"
		var en_sector7: bool = cwd_actual == "/sector7"
		var en_home_op: bool = cwd_actual == "/home/operador"
		var en_boveda: bool = cwd_actual == RUTA_BOVEDA

		# Paso 1: mkdir -p /home/operador/boveda_d6
		if ok_cmd and cmd == "mkdir" and not bool(estado["d6_paso_1"]):
			var apunta_boveda: bool = sb.contains(RUTA_BOVEDA) or (en_home_op and sb.contains("boveda_d6"))
			if apunta_boveda and (nodos.is_empty() or nodos.has(RUTA_BOVEDA)):
				estado["d6_paso_1"] = true
				cambio = true

		# Paso 2: ps aux (sin pipe)
		if ok_cmd and cmd == "ps" and not s.contains("|") and not bool(estado["d6_paso_2"]):
			if sb.contains("aux") or sb.contains("-ef") or tokens.size() == 1:
				estado["d6_paso_2"] = true
				cambio = true

		# Paso 3: ps aux | grep limpiador (mientras PID 4127 siga activo)
		if ok_cmd and sb.contains("ps") and sb.contains("grep") and sb.contains("limpiador") and not bool(estado["d6_paso_3"]):
			if out_cmd.contains("4127") or out_cmd.contains("limpiador_qproject"):
				estado["d6_paso_3"] = true
				cambio = true
				if not bool(_msg_enviados["p3"]):
					_msg_enviados["p3"] = true
					delta_amenaza += 3
					delta_integridad -= 2
					mensajes_hacker.append({
						"tipo": "pts",
						"texto": "[pts/2] Por fin lo viste. Tienes menos de lo que crees antes de que borre tus reportes.",
					})

		# Paso 4: cat /opt/elysium-suite/limpiador_qproject.sh
		if ok_cmd and cmd == "cat" and not bool(estado["d6_paso_4"]):
			var apunta_script: bool = sb.contains(RUTA_SCRIPT) or (en_opt_suite and sb.contains("limpiador_qproject.sh"))
			if apunta_script:
				estado["d6_paso_4"] = true
				cambio = true

		# Paso 5: chmod -x (o equivalente octal/simbólico que quite x) /opt/elysium-suite/limpiador_qproject.sh
		if ok_cmd and cmd == "chmod" and not bool(estado["d6_paso_5"]):
			var apunta_script_ch: bool = sb.contains(RUTA_SCRIPT) or (en_opt_suite and sb.contains("limpiador_qproject.sh"))
			var sin_x: bool = false
			if shell != null and shell.has_method("obtener_nodo"):
				var n_scr: Dictionary = shell.call("obtener_nodo", RUTA_SCRIPT) as Dictionary
				if not n_scr.is_empty():
					sin_x = not str(n_scr.get("permisos", "")).contains("x")
			elif nodos.has(RUTA_SCRIPT):
				sin_x = not str((nodos[RUTA_SCRIPT] as Dictionary).get("permisos", "")).contains("x")
			if apunta_script_ch and sin_x:
				estado["d6_paso_5"] = true
				cambio = true
				if not bool(_msg_enviados["p5"]):
					_msg_enviados["p5"] = true
					mensajes_hacker.append({
						"tipo": "broadcast",
						"texto": "[pts/2] ¡¿Le quitaste permisos al limpiador?! ¡Espera — todavía tengo el proceso vivo en memoria!",
					})

		# Paso 6: kill -9 4127
		if ok_cmd and cmd == "kill" and sb.contains("4127") and not bool(estado["d6_paso_6"]):
			estado["d6_paso_6"] = true
			cambio = true
			if not bool(_msg_enviados["p6"]):
				_msg_enviados["p6"] = true
				delta_amenaza += 3
				delta_integridad -= 2
				mensajes_hacker.append({
					"tipo": "critico",
					"texto": "[ALERTA] Proceso limpiador terminado — '¿Crees que matar un PID detiene al comité? Buena suerte mañana.'",
					"alerta_audio": true,
				})

		# Paso 7: ps aux | grep limpiador (tras matar PID 4127)
		if ok_cmd and bool(estado["d6_paso_6"]) and sb.contains("ps") and sb.contains("grep") and sb.contains("limpiador") and not bool(estado["d6_paso_7"]):
			if not out_cmd.contains("4127") and not out_cmd.contains("limpiador_qproject"):
				estado["d6_paso_7"] = true
				cambio = true

		# Paso 8: cp /home/operador/reporte_dia5.txt /home/operador/boveda_d6/reporte_dia5.bak
		if ok_cmd and cmd == "cp" and not bool(estado["d6_paso_8"]):
			var ok_cp_cmd: bool = sb.contains("reporte_dia5.txt") and sb.contains("reporte_dia5.bak")
			var existe_bak: bool = nodos.is_empty() or nodos.has(RUTA_BACKUP)
			if ok_cp_cmd and existe_bak:
				estado["d6_paso_8"] = true
				cambio = true

		# Paso 9: cat /sector7/evidencia_critica_d6.log (o ya movido a boveda_d6 para evitar softlock)
		if ok_cmd and cmd == "cat" and not bool(estado["d6_paso_9"]):
			var apunta_ev: bool = sb.contains(RUTA_EVIDENCIA_ORIG) or sb.contains(RUTA_EVIDENCIA_BOVEDA) or ((en_sector7 or en_boveda) and sb.contains("evidencia_critica_d6.log"))
			if apunta_ev:
				estado["d6_paso_9"] = true
				cambio = true

		# Paso 10: mv /sector7/evidencia_critica_d6.log /home/operador/boveda_d6/evidencia_critica_d6.log
		if ok_cmd and cmd == "mv" and not bool(estado["d6_paso_10"]):
			var ok_mv_cmd: bool = sb.contains("evidencia_critica_d6.log") and (sb.contains("boveda_d6") or en_boveda)
			var movido_vfs: bool = nodos.is_empty() or (nodos.has(RUTA_EVIDENCIA_BOVEDA) and not nodos.has(RUTA_EVIDENCIA_ORIG))
			if ok_mv_cmd and movido_vfs:
				estado["d6_paso_10"] = true
				cambio = true
				if not bool(_msg_enviados["p10"]):
					_msg_enviados["p10"] = true
					delta_amenaza += 2
					delta_integridad -= 1
					mensajes_hacker.append({
						"tipo": "pts",
						"texto": "[pts/2] Esconderlo en boveda_d6 no cambia lo que hay en /root/. Mañana se cierra el expediente.",
					})

		# Paso 11: chmod 400 (o equivalente simbólico u=r,go=) /home/operador/boveda_d6/evidencia_critica_d6.log
		if ok_cmd and cmd == "chmod" and not bool(estado["d6_paso_11"]):
			var apunta_ev_bov: bool = sb.contains(RUTA_EVIDENCIA_BOVEDA) or (en_boveda and sb.contains("evidencia_critica_d6.log"))
			var es_400: bool = false
			if shell != null and shell.has_method("obtener_nodo"):
				var n_ev: Dictionary = shell.call("obtener_nodo", RUTA_EVIDENCIA_BOVEDA) as Dictionary
				if not n_ev.is_empty():
					es_400 = str(n_ev.get("permisos", "")) == "-r--------"
			elif nodos.has(RUTA_EVIDENCIA_BOVEDA):
				es_400 = str((nodos[RUTA_EVIDENCIA_BOVEDA] as Dictionary).get("permisos", "")) == "-r--------"
			if apunta_ev_bov and es_400:
				estado["d6_paso_11"] = true
				cambio = true

		# Paso 12: ls -la /home/operador/boveda_d6
		if ok_cmd and cmd == "ls" and not bool(estado["d6_paso_12"]):
			var tiene_la: bool = false
			for i: int in range(1, tokens.size()):
				var tok: String = str(tokens[i])
				if tok.begins_with("-") and (tok.contains("l") or tok.contains("a")):
					tiene_la = true
					break
			var apunta_bov_ls: bool = sb.contains(RUTA_BOVEDA) or (en_home_op and sb.contains("boveda_d6")) or (en_boveda and not sb.contains(" /"))
			if tiene_la and apunta_bov_ls:
				estado["d6_paso_12"] = true
				cambio = true

	return {
		"cambio": cambio,
		"mensajes_hacker": mensajes_hacker,
		"delta_integridad": delta_integridad,
		"delta_amenaza": delta_amenaza,
	}
