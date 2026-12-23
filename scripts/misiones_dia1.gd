extends RefCounted

# Lógica pura de seguimiento para la inducción guiada del Día 1 (5 pasos).

const PASOS: Array[Dictionary] = [
	{
		"id": "paso_1",
		"titulo": "Paso 1 — Ubícate en tu estación",
		"objetivo": "Verifica tu ruta actual y lista los archivos de tu carpeta personal.",
		"ruta": "/home/soporte",
		"comando": "pwd && ls -la",
		"comando_copiar": "pwd && ls -la",
	},
	{
		"id": "paso_2",
		"titulo": "Paso 2 — Lee tu nota de bienvenida",
		"objetivo": "Abre el archivo de inducción del turno.",
		"ruta": "/home/soporte/README_bienvenida.txt",
		"comando": "cat README_bienvenida.txt",
		"comando_copiar": "cat README_bienvenida.txt",
	},
	{
		"id": "paso_3",
		"titulo": "Paso 3 — Revisa los registros del sistema",
		"objetivo": "Navega hasta la carpeta de logs y comprueba qué archivos existen.",
		"ruta": "/var/log",
		"comando": "cd /var/log && ls -l",
		"comando_copiar": "cd /var/log && ls -l",
	},
	{
		"id": "paso_4",
		"titulo": "Paso 4 — Busca la anomalía del turno",
		"objetivo": "Filtra las líneas con ALERTA o ERROR en el registro de red.",
		"ruta": "/home/soporte/chequeo_red.log",
		"comando": "grep ALERTA /home/soporte/chequeo_red.log",
		"comando_copiar": "grep ALERTA /home/soporte/chequeo_red.log",
	},
	{
		"id": "paso_5",
		"titulo": "Paso 5 — Genera tu reporte de Día 1",
		"objetivo": "Guarda la búsqueda redirigiendo la salida a tus Documentos.",
		"ruta": "/home/soporte/Documentos/reporte_dia1.txt",
		"comando": "grep ALERTA /home/soporte/chequeo_red.log > /home/soporte/Documentos/reporte_dia1.txt",
		"comando_copiar": "grep ALERTA /home/soporte/chequeo_red.log > /home/soporte/Documentos/reporte_dia1.txt",
	},
	{
		"id": "paso_6",
		"titulo": "Paso 6 — Inspecciona los metadatos de una evidencia",
		"objetivo": "Analiza los metadatos EXIF de la imagen sospechosa para hallar la pista en Comment.",
		"ruta": "/home/soporte/Imágenes/captura_auditoria_01.jpg",
		"comando": "exiftool /home/soporte/Imágenes/captura_auditoria_01.jpg",
		"comando_copiar": "exiftool /home/soporte/Imágenes/captura_auditoria_01.jpg",
	},
]

const RUTA_REPORTE_DIA1: String = "/home/soporte/Documentos/reporte_dia1.txt"

var estado: Dictionary = {
	"paso_1": false,
	"paso_2": false,
	"paso_3": false,
	"paso_4": false,
	"paso_5": false,
	"paso_6": false,
}

var _p1_pwd: bool = false
var _p1_ls: bool = false
var _p3_cd: bool = false
var _p3_ls: bool = false


func reiniciar() -> void:
	for p: Dictionary in PASOS:
		estado[str(p["id"])] = false
	_p1_pwd = false
	_p1_ls = false
	_p3_cd = false
	_p3_ls = false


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


func evaluar_comando(linea_raw: String, resultado: Dictionary, cwd_actual: String, shell: Object = null) -> bool:
	var cambio: bool = false
	var ok_cmd: bool = bool(resultado.get("ok", false))
	var linea: String = linea_raw.strip_edges()
	var bajo: String = linea.to_lower()

	# Permitir comandos encadenados con ; o &&
	var subcomandos: Array[String] = _dividir_subcomandos(linea)
	for sub: String in subcomandos:
		var s: String = sub.strip_edges()
		var sb: String = s.to_lower()
		var tokens: PackedStringArray = s.split(" ", false)
		if tokens.is_empty():
			continue
		var cmd: String = str(tokens[0]).to_lower()

		# Paso 1: pwd y ls en /home/soporte (o ruta personal sin argumento distinto)
		if ok_cmd and cmd == "pwd":
			_p1_pwd = true
		if ok_cmd and cmd == "ls":
			if cwd_actual == "/home/soporte" or sb.contains("/home/soporte"):
				_p1_ls = true
			if cwd_actual == "/var/log" or sb.contains("/var/log"):
				_p3_ls = true
		if _p1_pwd and _p1_ls and not bool(estado["paso_1"]):
			estado["paso_1"] = true
			cambio = true

		# Paso 2: cat README_bienvenida.txt
		if ok_cmd and cmd == "cat" and sb.contains("readme_bienvenida.txt"):
			if not bool(estado["paso_2"]):
				estado["paso_2"] = true
				cambio = true

		# Paso 3: cd /var/log y ls en /var/log
		if ok_cmd and cmd == "cd" and (sb.contains("/var/log") or cwd_actual == "/var/log"):
			_p3_cd = true
		if ok_cmd and cwd_actual == "/var/log":
			_p3_cd = true
		if _p3_cd and _p3_ls and not bool(estado["paso_3"]):
			estado["paso_3"] = true
			cambio = true

		# Paso 4: grep ALERTA / ERROR en chequeo_red.log o elysium.log (sin redirección >)
		if ok_cmd and cmd == "grep" and not s.contains(">"):
			var tiene_clave: bool = bajo.contains("alerta") or bajo.contains("error") or bajo.contains("warn")
			var tiene_log: bool = sb.contains("chequeo_red.log") or sb.contains("elysium.log")
			if tiene_clave and tiene_log and not bool(estado["paso_4"]):
				estado["paso_4"] = true
				cambio = true

		# Paso 6: exiftool sobre captura_auditoria_01.jpg (absoluto o relativo)
		if ok_cmd and cmd == "exiftool" and sb.contains("captura_auditoria_01.jpg"):
			if not bool(estado["paso_6"]):
				estado["paso_6"] = true
				cambio = true

	# Paso 5: verificar creación efectiva de /home/soporte/Documentos/reporte_dia1.txt en VFS
	if shell != null:
		var nodos_raw: Variant = shell.get("_nodos")
		if nodos_raw is Dictionary:
			var nodos: Dictionary = nodos_raw as Dictionary
			if nodos.has(RUTA_REPORTE_DIA1):
				var nodo_rep: Dictionary = nodos[RUTA_REPORTE_DIA1] as Dictionary
				if str(nodo_rep.get("tipo", "")) == "file" and not str(nodo_rep.get("contenido", "")).strip_edges().is_empty():
					if not bool(estado["paso_5"]):
						estado["paso_5"] = true
						cambio = true
	return cambio


func _dividir_subcomandos(linea: String) -> Array[String]:
	var salida: Array[String] = []
	for bloque_and: String in linea.split("&&", false):
		for bloque_pc: String in bloque_and.split(";", false):
			var limpio: String = bloque_pc.strip_edges()
			if not limpio.is_empty():
				salida.append(limpio)
	return salida
