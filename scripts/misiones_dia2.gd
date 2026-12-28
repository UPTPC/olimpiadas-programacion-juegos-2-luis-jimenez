extends "res://scripts/mision_dia_base.gd"

# Lógica pura de seguimiento para el Día 2 (Operador) en 2 fases:
# Fase 1: Rutina inicial (5 pasos)
# Fase 2: Contención del hacker (5 pasos, se desbloquea tras completar el Paso 5)

const PASOS: Array[Dictionary] = [
	{
		"id": "d2_paso_1",
		"fase": 1,
		"titulo": "Paso 1 — Confirma tu identidad",
		"objetivo": "Verifica tu identidad y nuevos grupos tras el ascenso a Nivel 2 (Operador).",
		"ruta": "Sesión actual",
		"comando": "id",
		"hallazgo": "Identidad confirmada: ahora operas como operador con acceso a registros del sistema.",
	},
	{
		"id": "d2_paso_2",
		"fase": 1,
		"titulo": "Paso 2 — Revisa los accesos recientes",
		"objetivo": "Filtra los accesos aceptados en el registro de autenticación.",
		"ruta": "/var/log/auth.log",
		"comando": "grep Accepted /var/log/auth.log",
		"hallazgo": "Se detectaron inicios de sesión aceptados recientes fuera del horario habitual.",
	},
	{
		"id": "d2_paso_3",
		"fase": 1,
		"titulo": "Paso 3 — Escanea los puertos expuestos de 10.7.0.15",
		"objetivo": "Ejecuta nmap 10.7.0.15 para comprobar en vivo qué puertos están abiertos en el host sospechoso (también puedes contrastar sockets locales con ss -tulnp).",
		"ruta": "10.7.0.15 (red)",
		"comando": "nmap 10.7.0.15",
		"hallazgo": "Escaneo completado: el puerto 2323/tcp (telnet-expuesto) figura abierto en 10.7.0.15.",
	},
	{
		"id": "d2_paso_4",
		"fase": 1,
		"titulo": "Paso 4 — Revisa la configuración SSH",
		"objetivo": "Comprueba los parámetros de acceso remoto por SSH (conexión remota segura a otro equipo por terminal) en /etc/ssh/sshd_config.",
		"ruta": "/etc/ssh/sshd_config",
		"comando": "cat /etc/ssh/sshd_config",
		"hallazgo": "Acceso remoto revisado: confirma por qué alguien pudo entrar antes de tu turno.",
	},
	{
		"id": "d2_paso_5",
		"fase": 1,
		"titulo": "Paso 5 — Inspecciona el mapa de hosts internos",
		"objetivo": "Consulta las direcciones internas de Sector Siete en /etc/hosts.",
		"ruta": "/etc/hosts",
		"comando": "cat /etc/hosts",
		"hallazgo": "Mapa de red interno localizado: el nodo crítico apunta hacia Sector Siete.",
	},
	{
		"id": "d2_paso_6",
		"fase": 2,
		"titulo": "Paso 6 — Rastrea la IP y puerto comprometido",
		"objetivo": "El intruso sigue conectado por el puerto 2323. Rastrea su rastro en auth.log.",
		"ruta": "/var/log/auth.log",
		"comando": "grep 2323 /var/log/auth.log",
		"hallazgo": "Conexión activa confirmada en el puerto 2323 con rastros repetidos en auth.log.",
	},
	{
		"id": "d2_paso_7",
		"fase": 2,
		"titulo": "Paso 7 — Revisa el registro interno de Elysium",
		"objetivo": "Alguien dejó huellas bajo la IP 10.7.0.15 antes de este turno. Cruza el dato en elysium.log.",
		"ruta": "/var/log/elysium.log",
		"comando": "grep 10.7.0.15 /var/log/elysium.log",
		"hallazgo": "La IP 10.7.0.15 aparece vinculada a movimientos internos previos en Elysium.",
	},
	{
		"id": "d2_paso_8",
		"fase": 2,
		"titulo": "Paso 8 — Inspecciona Sector Siete",
		"objetivo": "El canal abierto apunta a un área restringida. Usa ls -la (detalles y archivos ocultos con punto) para revisar /sector7.",
		"ruta": "/sector7",
		"comando": "ls -la /sector7",
		"hallazgo": "Localizado /sector7/registro_intrusiones.log dentro del área restringida.",
	},
	{
		"id": "d2_paso_9",
		"fase": 2,
		"titulo": "Paso 9 — Analiza el archivo de intrusión",
		"objetivo": "Alguien manipuló este registro antes de que llegaras. Lee qué quedó en el buffer.",
		"ruta": "/sector7/registro_intrusiones.log",
		"comando": "cat /sector7/registro_intrusiones.log",
		"hallazgo": "El registro fue manipulado y deja pistas del patrón interno Q-01 / Q-02.",
	},
	{
		"id": "d2_paso_10",
		"fase": 2,
		"titulo": "Paso 10 — Genera el reporte de contención",
		"objetivo": "Antes de que borren el rastro, guarda las líneas del puerto 2323 en tu carpeta de operador. Ojo: > guarda en silencio.",
		"ruta": "/home/operador/contencion_dia2.txt",
		"comando": "grep 2323 /var/log/auth.log > /home/operador/contencion_dia2.txt",
		"hallazgo": "Reporte asegurado en /home/operador/contencion_dia2.txt. Compruébalo con cat.",
	},
]

const TOTAL_FASE1: int = 5
const RUTA_REPORTE_DIA2: String = "/home/operador/contencion_dia2.txt"

var estado: Dictionary = {
	"d2_paso_1": false,
	"d2_paso_2": false,
	"d2_paso_3": false,
	"d2_paso_4": false,
	"d2_paso_5": false,
	"d2_paso_6": false,
	"d2_paso_7": false,
	"d2_paso_8": false,
	"d2_paso_9": false,
	"d2_paso_10": false,
}

var fase2_desbloqueada: bool = false
var alerta_pendiente: bool = false
var _msg_elysium_enviado: bool = false
var _msg_intrusiones_enviado: bool = false
var integridad: float = 100.0
var amenaza: float = 45.0


func reiniciar() -> void:
	super.reiniciar()
	fase2_desbloqueada = false
	alerta_pendiente = false
	_msg_elysium_enviado = false
	_msg_intrusiones_enviado = false
	integridad = 100.0
	amenaza = 45.0


func confirmar_inicio_contencion() -> void:
	alerta_pendiente = false
	fase2_desbloqueada = true
	integridad = 92.0
	amenaza = 45.0


func completar_todos() -> void:
	super.completar_todos()
	alerta_pendiente = false
	fase2_desbloqueada = true


func contar_completados_fase1() -> int:
	var total: int = 0
	for p: Dictionary in PASOS:
		if int(p.get("fase", 1)) == 1 and bool(estado.get(str(p["id"]), false)):
			total += 1
	return total


func fase1_completa() -> bool:
	return contar_completados_fase1() == TOTAL_FASE1


func obtener_resumen() -> Dictionary:
	var base: Dictionary = super.obtener_resumen()
	base["completados_fase1"] = contar_completados_fase1()
	base["total_fase1"] = TOTAL_FASE1
	base["fase2_desbloqueada"] = fase2_desbloqueada
	return base


func evaluar_comando(linea_raw: String, resultado: Dictionary, cwd_actual: String, shell: Object = null) -> Dictionary:
	var cambio: bool = false
	var alerta_activada: bool = false
	var mensajes_hacker: Array[Dictionary] = []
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
		if cmd == "echo":
			continue

		# Fase 1 — Paso 1: id
		if ok_cmd and cmd == "id" and not bool(estado["d2_paso_1"]):
			estado["d2_paso_1"] = true
			cambio = true

		# Fase 1 — Paso 2: grep Accepted /var/log/auth.log (o cat ... | grep ...)
		var usa_grep_d2: bool = cmd == "grep" or (cmd == "cat" and sb.contains("|") and sb.contains("grep"))
		if ok_cmd and usa_grep_d2 and not s.contains(">"):
			var en_auth: bool = sb.contains("/var/log/auth.log") or (cwd_actual == "/var/log" and sb.contains("auth.log"))
			if sb.contains("accepted") and en_auth and not bool(estado["d2_paso_2"]):
				estado["d2_paso_2"] = true
				cambio = true

		# Fase 1 — Paso 3: nmap 10.7.0.15 (o ss -tulnp / netstat mostrando puerto 2323)
		var out_cmd: String = str(resultado.get("stdout", ""))
		if ok_cmd and not bool(estado["d2_paso_3"]):
			var escaneo_nmap: bool = cmd == "nmap" and (sb.contains("10.7.0.15") or out_cmd.contains("2323"))
			var revision_sockets: bool = (cmd == "ss" or cmd == "netstat") and out_cmd.contains("2323")
			if escaneo_nmap or revision_sockets:
				estado["d2_paso_3"] = true
				cambio = true

		# Fase 1 — Paso 4: cat /etc/ssh/sshd_config
		if ok_cmd and cmd == "cat":
			var en_ssh: bool = sb.contains("/etc/ssh/sshd_config") or (cwd_actual == "/etc/ssh" and sb.contains("sshd_config"))
			if en_ssh and not bool(estado["d2_paso_4"]):
				estado["d2_paso_4"] = true
				cambio = true

		# Fase 1 — Paso 5: cat /etc/hosts
		if ok_cmd and cmd == "cat":
			var en_hosts: bool = sb.contains("/etc/hosts") or (cwd_actual == "/etc" and sb.contains("hosts"))
			if en_hosts and not bool(estado["d2_paso_5"]):
				estado["d2_paso_5"] = true
				cambio = true

		# Giro en vivo al completar los 5 pasos de Fase 1:
		# No desbloquea Fase 2 hasta que el jugador confirme el modal de alerta.
		if fase1_completa() and not fase2_desbloqueada and not alerta_pendiente:
			alerta_pendiente = true
			alerta_activada = true
			integridad = 92.0
			amenaza = 45.0
			cambio = true

		# Fase 2 — solo evaluable una vez desbloqueada
		if fase2_desbloqueada:
			# Paso 6: grep 2323 /var/log/auth.log (o cat ... | grep ...)
			if ok_cmd and usa_grep_d2 and not s.contains(">"):
				var en_auth2: bool = sb.contains("/var/log/auth.log") or (cwd_actual == "/var/log" and sb.contains("auth.log"))
				if sb.contains("2323") and en_auth2 and not bool(estado["d2_paso_6"]):
					estado["d2_paso_6"] = true
					cambio = true

			# Paso 7: grep 10.7.0.15 /var/log/elysium.log (o cat ... | grep ...)
			if ok_cmd and usa_grep_d2 and not s.contains(">"):
				var en_ely: bool = sb.contains("/var/log/elysium.log") or (cwd_actual == "/var/log" and sb.contains("elysium.log"))
				if sb.contains("10.7.0.15") and en_ely and not bool(estado["d2_paso_7"]):
					estado["d2_paso_7"] = true
					cambio = true
					if not _msg_elysium_enviado:
						_msg_elysium_enviado = true
						mensajes_hacker.append({
							"tipo": "pts",
							"texto": "\"Deja de perseguir mi IP. Lo que buscan no entró desde afuera.\"\n\"Revisa la basura que alguien olvidó en /tmp/ o sigue jugando a ser soporte.\"",
						})

			# Paso 8: ls -la /sector7
			if ok_cmd and cmd == "ls":
				if (sb.contains("/sector7") or cwd_actual == "/sector7") and not bool(estado["d2_paso_8"]):
					estado["d2_paso_8"] = true
					cambio = true

			# Paso 9: cat /sector7/registro_intrusiones.log
			if ok_cmd and cmd == "cat":
				var en_reg: bool = sb.contains("/sector7/registro_intrusiones.log") or (cwd_actual == "/sector7" and sb.contains("registro_intrusiones.log"))
				if en_reg and not bool(estado["d2_paso_9"]):
					estado["d2_paso_9"] = true
					cambio = true
					if not _msg_intrusiones_enviado:
						_msg_intrusiones_enviado = true
						mensajes_hacker.append({
							"tipo": "pts",
							"texto": "\"Q-01... Q-02... ¿Ya te suena el prefijo? Tranquilo, aún no estás listo para la Q.\"\n\"Nos vemos en el siguiente turno. No borres los fragmentos.\"",
						})

	# Paso 10: verificar creación efectiva de /home/operador/contencion_dia2.txt en VFS (sin bypass por echo)
	if fase2_desbloqueada and shell != null and not _es_solo_echo(subcomandos):
		var nodos_raw: Variant = shell.get("_nodos")
		if nodos_raw is Dictionary:
			var nodos: Dictionary = nodos_raw as Dictionary
			if nodos.has(RUTA_REPORTE_DIA2):
				var nodo_rep: Dictionary = nodos[RUTA_REPORTE_DIA2] as Dictionary
				if str(nodo_rep.get("tipo", "")) == "file" and not str(nodo_rep.get("contenido", "")).strip_edges().is_empty():
					if not bool(estado["d2_paso_10"]):
						estado["d2_paso_10"] = true
						cambio = true

	return {"cambio": cambio, "alerta_activada": alerta_activada, "mensajes_hacker": mensajes_hacker}


func _es_solo_echo(subcomandos: Array[String]) -> bool:
	var tiene_algo: bool = false
	for sub: String in subcomandos:
		var tokens: PackedStringArray = sub.strip_edges().split(" ", false)
		if tokens.is_empty():
			continue
		tiene_algo = true
		if str(tokens[0]).to_lower() != "echo":
			return false
	return tiene_algo
