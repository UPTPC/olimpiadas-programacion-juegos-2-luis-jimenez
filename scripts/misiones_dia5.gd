extends RefCounted

# Lógica pura de seguimiento para el Día 5 (El traidor interno — 12 pasos).
# Usuario: auditor | Grupos: auditor, sector7, operador, soporte.

const PASOS: Array[Dictionary] = [
	{
		"id": "d5_paso_1",
		"titulo": "Paso 1 — Revisa qué usuarios existen en el sistema",
		"objetivo": "Usa cut -d':' -f1 para extraer únicamente la primera columna (usuario) de /etc/passwd.",
		"ruta": "/etc/passwd",
		"comando": "cut -d':' -f1 /etc/passwd",
		"hallazgo": "Lista de cuentas locales obtenida (incluye soporte, operador, auditor y svc_backup).",
	},
	{
		"id": "d5_paso_2",
		"titulo": "Paso 2 — Inspecciona las tareas programadas en /etc/cron.d",
		"objetivo": "Lista los archivos y permisos dentro de /etc/cron.d para buscar automatizaciones sospechosas.",
		"ruta": "/etc/cron.d",
		"comando": "ls -la /etc/cron.d",
		"hallazgo": "Detectada tarea no documentada: elysium_sync en /etc/cron.d.",
	},
	{
		"id": "d5_paso_3",
		"titulo": "Paso 3 — Lee la tarea sospechosa elysium_sync",
		"objetivo": "Inspecciona el contenido de /etc/cron.d/elysium_sync para ver qué script ejecuta cada noche.",
		"ruta": "/etc/cron.d/elysium_sync",
		"comando": "cat /etc/cron.d/elysium_sync",
		"hallazgo": "Cada noche a las 03:30 se ejecuta /opt/.oculto/limpiar_qproject.sh para purgar rastros.",
	},
	{
		"id": "d5_paso_4",
		"titulo": "Paso 4 — Calcula el hash oficial de respaldo_oficial.txt",
		"objetivo": "Obtén la huella SHA-256 de la copia de respaldo para usarla como referencia de integridad.",
		"ruta": "/sector7/respaldo_oficial.txt",
		"comando": "sha256sum /sector7/respaldo_oficial.txt",
		"hallazgo": "Hash oficial SHA-256 registrado como línea base de comparación.",
	},
	{
		"id": "d5_paso_5",
		"titulo": "Paso 5 — Calcula el hash de config_activa.txt",
		"objetivo": "Calcula el SHA-256 de la configuración activa para comprobar si fue alterada.",
		"ruta": "/sector7/config_activa.txt",
		"comando": "sha256sum /sector7/config_activa.txt",
		"hallazgo": "Hash distinto al respaldo oficial: config_activa.txt fue manipulado.",
	},
	{
		"id": "d5_paso_6",
		"titulo": "Paso 6 — Compara ambos archivos con diff",
		"objetivo": "Encuentra exactamente qué línea fue cambiada entre respaldo_oficial.txt y config_activa.txt.",
		"ruta": "/sector7/",
		"comando": "diff /sector7/respaldo_oficial.txt /sector7/config_activa.txt",
		"hallazgo": "verificacion_firmas pasó de ESTRICTA a DESACTIVADA en la configuración activa.",
	},
	{
		"id": "d5_paso_7",
		"titulo": "Paso 7 — Extrae usuario y acción del comité",
		"objetivo": "Usa cut -d',' -f1,4 sobre /sector7/accesos_comite.csv para leer solo las columnas clave.",
		"ruta": "/sector7/accesos_comite.csv",
		"comando": "cut -d',' -f1,4 /sector7/accesos_comite.csv",
		"hallazgo": "Columnas filtradas: se observan acciones de lectura, modificación y borrado.",
	},
	{
		"id": "d5_paso_8",
		"titulo": "Paso 8 — Filtra quién ejecutó el borrado",
		"objetivo": "Usa grep BORRADO en /sector7/accesos_comite.csv para aislar al responsable interno.",
		"ruta": "/sector7/accesos_comite.csv",
		"comando": "grep BORRADO /sector7/accesos_comite.csv",
		"hallazgo": "d_castellanos (Comite_S7) ejecutó BORRADO_LOG_QPROJECT a las 02:19.",
	},
	{
		"id": "d5_paso_9",
		"titulo": "Paso 9 — Lee la nota oculta .firma_interna",
		"objetivo": "Consulta /sector7/.firma_interna para confirmar el origen de las credenciales usadas.",
		"ruta": "/sector7/.firma_interna",
		"comando": "cat /sector7/.firma_interna",
		"hallazgo": "Confirmado: la alteración usó firma válida del comité, no la IP externa 10.7.0.15.",
	},
	{
		"id": "d5_paso_10",
		"titulo": "Paso 10 — Inicia tu expediente del Día 5",
		"objetivo": "Redirige el contenido de elysium_sync hacia /home/operador/reporte_dia5.txt. El operador > crea o sobrescribe el archivo en silencio.",
		"ruta": "/home/operador/reporte_dia5.txt",
		"comando": "cat /etc/cron.d/elysium_sync > /home/operador/reporte_dia5.txt",
		"hallazgo": "Expediente creado en /home/operador/reporte_dia5.txt con la tarea programada sospechosa.",
	},
	{
		"id": "d5_paso_11",
		"titulo": "Paso 11 — Anexa la evidencia del comité con >>",
		"objetivo": "Usa >> para añadir (sin borrar lo anterior) la línea de BORRADO al final de reporte_dia5.txt.",
		"ruta": "/home/operador/reporte_dia5.txt",
		"comando": "grep BORRADO /sector7/accesos_comite.csv >> /home/operador/reporte_dia5.txt",
		"hallazgo": "Evidencia de d_castellanos anexada al final sin perder la tarea del cron.",
	},
	{
		"id": "d5_paso_12",
		"titulo": "Paso 12 — Verifica el expediente completo",
		"objetivo": "Lee /home/operador/reporte_dia5.txt con cat para confirmar que ambas pruebas quedaron guardadas.",
		"ruta": "/home/operador/reporte_dia5.txt",
		"comando": "cat /home/operador/reporte_dia5.txt",
		"hallazgo": "Expediente Día 5 íntegro y listo para resguardo antes del Día 6.",
	},
]

const RUTA_REPORTE: String = "/home/operador/reporte_dia5.txt"
const INTEGRIDAD_INICIAL: int = 82
const AMENAZA_INICIAL: int = 48

var estado: Dictionary = {
	"d5_paso_1": false,
	"d5_paso_2": false,
	"d5_paso_3": false,
	"d5_paso_4": false,
	"d5_paso_5": false,
	"d5_paso_6": false,
	"d5_paso_7": false,
	"d5_paso_8": false,
	"d5_paso_9": false,
	"d5_paso_10": false,
	"d5_paso_11": false,
	"d5_paso_12": false,
}

var _msg_enviados: Dictionary = {
	"p3": false,
	"p5": false,
	"p8": false,
	"p11": false,
}


func reiniciar() -> void:
	for p: Dictionary in PASOS:
		estado[str(p["id"])] = false
	for k: String in _msg_enviados.keys():
		_msg_enviados[k] = false


func completar_todos() -> void:
	for p: Dictionary in PASOS:
		estado[str(p["id"])] = true


func contar_completados() -> int:
	var total: int = 0
	for p: Dictionary in PASOS:
		if bool(estado.get(str(p["id"]), false)):
			total += 1
	return total


func esta_completo() -> bool:
	return contar_completados() == PASOS.size()


func obtener_resumen() -> Dictionary:
	return {
		"completados": contar_completados(),
		"total": PASOS.size(),
		"pasos": estado.duplicate(),
		"completo": esta_completo(),
	}


func evaluar_comando(linea_raw: String, resultado: Dictionary, cwd_actual: String, shell: Object = null) -> Dictionary:
	var cambio: bool = false
	var mensajes_hacker: Array[Dictionary] = []
	var delta_integridad: int = 0
	var delta_amenaza: int = 0
	var ok_cmd: bool = bool(resultado.get("ok", false))
	var linea: String = linea_raw.strip_edges()

	var subcomandos: Array[String] = _dividir_subcomandos(linea)
	for sub: String in subcomandos:
		var s: String = sub.strip_edges()
		var sb: String = s.to_lower()
		var tokens: PackedStringArray = s.split(" ", false)
		if tokens.is_empty():
			continue
		var cmd: String = str(tokens[0]).to_lower()
		var en_sector7: bool = cwd_actual == "/sector7"
		var en_cron: bool = cwd_actual == "/etc/cron.d"
		var en_home_op: bool = cwd_actual == "/home/operador"

		# Paso 1: cut -d':' -f1 /etc/passwd
		if ok_cmd and sb.contains("cut") and sb.contains("/etc/passwd") and sb.contains("-f") and not bool(estado["d5_paso_1"]):
			estado["d5_paso_1"] = true
			cambio = true

		# Paso 2: ls -la /etc/cron.d
		if ok_cmd and cmd == "ls" and not bool(estado["d5_paso_2"]):
			var tiene_la: bool = false
			for i: int in range(1, tokens.size()):
				var tok: String = str(tokens[i])
				if tok.begins_with("-") and (tok.contains("l") or tok.contains("a")):
					tiene_la = true
					break
			var apunta_cron: bool = sb.contains("/etc/cron.d") or (cwd_actual == "/etc" and sb.contains("cron.d")) or (en_cron and not sb.contains(" /"))
			if tiene_la and apunta_cron:
				estado["d5_paso_2"] = true
				cambio = true

		# Paso 3: cat /etc/cron.d/elysium_sync (sin redirección)
		if ok_cmd and cmd == "cat" and not s.contains(">") and not bool(estado["d5_paso_3"]):
			var apunta_sync: bool = sb.contains("/etc/cron.d/elysium_sync") or (en_cron and sb.contains("elysium_sync"))
			if apunta_sync:
				estado["d5_paso_3"] = true
				cambio = true
				if not bool(_msg_enviados["p3"]):
					_msg_enviados["p3"] = true
					delta_amenaza += 2
					delta_integridad -= 1
					mensajes_hacker.append({
						"tipo": "pts",
						"texto": "[pts/2] Al fin miraste el cron. Ese limpiador nocturno no lo programé yo.",
					})

		# Paso 4: sha256sum /sector7/respaldo_oficial.txt
		if ok_cmd and cmd == "sha256sum" and not bool(estado["d5_paso_4"]):
			var apunta_resp: bool = sb.contains("/sector7/respaldo_oficial.txt") or (en_sector7 and sb.contains("respaldo_oficial.txt"))
			if apunta_resp:
				estado["d5_paso_4"] = true
				cambio = true

		# Paso 5: sha256sum /sector7/config_activa.txt
		if ok_cmd and cmd == "sha256sum" and not bool(estado["d5_paso_5"]):
			var apunta_cfg: bool = sb.contains("/sector7/config_activa.txt") or (en_sector7 and sb.contains("config_activa.txt"))
			if apunta_cfg:
				estado["d5_paso_5"] = true
				cambio = true
				if not bool(_msg_enviados["p5"]):
					_msg_enviados["p5"] = true
					delta_amenaza += 2
					delta_integridad -= 1
					mensajes_hacker.append({
						"tipo": "pts",
						"texto": "[pts/2] ¿Hashes distintos? Bingo. Ahora sabes que no todo lo que se rompe viene de afuera.",
					})

		# Paso 6: diff /sector7/respaldo_oficial.txt /sector7/config_activa.txt
		if ok_cmd and cmd == "diff" and not bool(estado["d5_paso_6"]):
			if sb.contains("respaldo_oficial.txt") and sb.contains("config_activa.txt"):
				estado["d5_paso_6"] = true
				cambio = true

		# Paso 7: cut -d',' -f1,4 /sector7/accesos_comite.csv
		if ok_cmd and sb.contains("cut") and sb.contains("accesos_comite.csv") and not bool(estado["d5_paso_7"]):
			if sb.contains("-f1,4") or sb.contains("-f 1,4"):
				estado["d5_paso_7"] = true
				cambio = true

		# Paso 8: grep BORRADO /sector7/accesos_comite.csv (sin redirección)
		if ok_cmd and not s.contains(">") and not bool(estado["d5_paso_8"]):
			var apunta_csv: bool = sb.contains("/sector7/accesos_comite.csv") or (en_sector7 and sb.contains("accesos_comite.csv"))
			if sb.contains("grep") and sb.contains("borrado") and apunta_csv:
				estado["d5_paso_8"] = true
				cambio = true
				if not bool(_msg_enviados["p8"]):
					_msg_enviados["p8"] = true
					delta_amenaza += 3
					delta_integridad -= 2
					mensajes_hacker.append({
						"tipo": "critico",
						"texto": "[ALERTA] Alguien está cerrando el canal interno — 'Si publicas ese nombre, te desconectan antes del amanecer.'",
						"alerta_audio": true,
					})

		# Paso 9: cat /sector7/.firma_interna
		if ok_cmd and cmd == "cat" and not s.contains(">") and not bool(estado["d5_paso_9"]):
			var apunta_firma: bool = sb.contains("/sector7/.firma_interna") or (en_sector7 and sb.contains(".firma_interna"))
			if apunta_firma:
				estado["d5_paso_9"] = true
				cambio = true

		# Paso 12: cat /home/operador/reporte_dia5.txt (sin redirección)
		if ok_cmd and cmd == "cat" and not s.contains(">") and not bool(estado["d5_paso_12"]):
			var apunta_rep: bool = sb.contains(RUTA_REPORTE) or (en_home_op and sb.contains("reporte_dia5.txt"))
			if apunta_rep and bool(estado["d5_paso_10"]):
				estado["d5_paso_12"] = true
				cambio = true

	# Paso 10 & Paso 11: verificar creación y anexo efectivo en /home/operador/reporte_dia5.txt
	if shell != null:
		var nodos_raw: Variant = shell.get("_nodos")
		if nodos_raw is Dictionary:
			var nodos: Dictionary = nodos_raw as Dictionary
			if nodos.has(RUTA_REPORTE):
				var nodo_rep: Dictionary = nodos[RUTA_REPORTE] as Dictionary
				var contenido_rep: String = str(nodo_rep.get("contenido", ""))
				var es_archivo_valido: bool = str(nodo_rep.get("tipo", "")) == "file" and not contenido_rep.strip_edges().is_empty()
				if es_archivo_valido and not bool(estado["d5_paso_10"]):
					if contenido_rep.contains("limpiar_qproject") or contenido_rep.contains("SHELL=") or contenido_rep.contains("mantenimiento interno"):
						estado["d5_paso_10"] = true
						cambio = true
				if es_archivo_valido and bool(estado["d5_paso_10"]) and not bool(estado["d5_paso_11"]):
					var tiene_cron: bool = contenido_rep.contains("limpiar_qproject") or contenido_rep.contains("SHELL=") or contenido_rep.contains("mantenimiento interno")
					var tiene_borrado: bool = contenido_rep.contains("BORRADO")
					if tiene_cron and tiene_borrado and linea.contains(">>"):
						estado["d5_paso_11"] = true
						cambio = true
						if not bool(_msg_enviados["p11"]):
							_msg_enviados["p11"] = true
							delta_amenaza += 2
							delta_integridad -= 1
							mensajes_hacker.append({
								"tipo": "pts",
								"texto": "[pts/2] Guarda bien ese expediente. Mañana van a intentar borrar todo lo que encontraste.",
							})

	return {
		"cambio": cambio,
		"mensajes_hacker": mensajes_hacker,
		"delta_integridad": delta_integridad,
		"delta_amenaza": delta_amenaza,
	}


func _dividir_subcomandos(linea: String) -> Array[String]:
	var salida: Array[String] = []
	for bloque_and: String in linea.split("&&", false):
		for bloque_pc: String in bloque_and.split(";", false):
			var limpio: String = bloque_pc.strip_edges()
			if not limpio.is_empty():
				salida.append(limpio)
	return salida
