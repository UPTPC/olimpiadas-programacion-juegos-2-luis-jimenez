extends "res://scripts/mision_dia_base.gd"

# Lógica pura de seguimiento para la inducción guiada del Día 1 (6 pasos).

const PASOS: Array[Dictionary] = [
	{
		"id": "paso_1",
		"titulo": "Paso 1 — Ubícate en tu estación",
		"objetivo": "Verifica tu ruta actual y lista los archivos de tu carpeta personal. El símbolo && ejecuta el segundo comando solo si el primero funciona; -la en ls muestra detalles y archivos ocultos (que empiezan con punto).",
		"ruta": "/home/soporte",
		"comando": "pwd && ls -la",
		"comando_copiar": "pwd && ls -la",
		"hallazgo": "Confirmada tu carpeta personal (/home/soporte) y los archivos disponibles de tu turno.",
	},
	{
		"id": "paso_2",
		"titulo": "Paso 2 — Lee tu nota de bienvenida",
		"objetivo": "Abre el archivo de inducción del turno. El comando cat muestra el contenido de un archivo de texto en pantalla.",
		"ruta": "/home/soporte/README_bienvenida.txt",
		"comando": "cat README_bienvenida.txt",
		"comando_copiar": "cat README_bienvenida.txt",
		"hallazgo": "Leíste las instrucciones iniciales de soporte Nivel 1 en Elysium.",
	},
	{
		"id": "paso_3",
		"titulo": "Paso 3 — Revisa los registros del sistema",
		"objetivo": "Navega hasta la carpeta de logs y comprueba qué archivos existen.",
		"ruta": "/var/log",
		"comando": "cd /var/log && ls -l",
		"comando_copiar": "cd /var/log && ls -l",
		"hallazgo": "Ubicados los registros del sistema dentro de /var/log.",
	},
	{
		"id": "paso_4",
		"titulo": "Paso 4 — Busca la anomalía del turno",
		"objetivo": "Filtra las líneas con ALERTA o ERROR en el registro de red.",
		"ruta": "/home/soporte/chequeo_red.log",
		"comando": "grep ALERTA /home/soporte/chequeo_red.log",
		"comando_copiar": "grep ALERTA /home/soporte/chequeo_red.log",
		"hallazgo": "Encontradas líneas con ALERTA en chequeo_red.log: hay actividad inusual en la red.",
	},
	{
		"id": "paso_5",
		"titulo": "Paso 5 — Genera tu reporte de Día 1",
		"objetivo": "Guarda la búsqueda redirigiendo la salida a tus Documentos. Ojo: el operador > guarda en silencio (no imprime nada en pantalla); puedes leerlo después con cat.",
		"ruta": "/home/soporte/Documentos/reporte_dia1.txt",
		"comando": "grep ALERTA /home/soporte/chequeo_red.log > /home/soporte/Documentos/reporte_dia1.txt",
		"comando_copiar": "grep ALERTA /home/soporte/chequeo_red.log > /home/soporte/Documentos/reporte_dia1.txt",
		"hallazgo": "Reporte del Día 1 guardado en /home/soporte/Documentos/reporte_dia1.txt.",
	},
	{
		"id": "paso_6",
		"titulo": "Paso 6 — Inspecciona los metadatos de una evidencia",
		"objetivo": "Analiza los metadatos EXIF (datos ocultos dentro de una foto, como cámara, fecha o autor) de la imagen sospechosa para hallar la pista en Comment.",
		"ruta": "/home/soporte/Imágenes/captura_auditoria_01.jpg",
		"comando": "exiftool /home/soporte/Imágenes/captura_auditoria_01.jpg",
		"comando_copiar": "exiftool /home/soporte/Imágenes/captura_auditoria_01.jpg",
		"hallazgo": "Los metadatos EXIF de captura_auditoria_01.jpg revelan una pista oculta en el campo Comment.",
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
	super.reiniciar()
	_p1_pwd = false
	_p1_ls = false
	_p3_cd = false
	_p3_ls = false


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
		if cmd == "echo":
			continue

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

		# Paso 4: grep ALERTA / ERROR en chequeo_red.log o elysium.log (directo o con pipe cat | grep, sin redirección >)
		var usa_grep_p4: bool = cmd == "grep" or (cmd == "cat" and sb.contains("|") and sb.contains("grep"))
		if ok_cmd and usa_grep_p4 and not s.contains(">"):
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

	# Paso 5: verificar creación efectiva de /home/soporte/Documentos/reporte_dia1.txt en VFS (sin bypass por echo)
	if not _es_solo_echo(subcomandos) and _archivo_no_vacio_en_shell(shell, RUTA_REPORTE_DIA1):
		if not bool(estado["paso_5"]):
			estado["paso_5"] = true
			cambio = true
	return cambio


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
