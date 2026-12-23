extends RefCounted

# Lógica pura de seguimiento para el Día 3 (Forense y archivos ocultos — 10 pasos).
# Usuario: operador | Grupos: operador, soporte, sector7.

const PASOS: Array[Dictionary] = [
	{
		"id": "d3_paso_1",
		"titulo": "Paso 1 — Confirma tu nuevo grupo",
		"objetivo": "Verifica que tu sesión de operador incluya el grupo sector7 antes de acceder a la evidencia.",
		"ruta": "Sesión actual",
		"comando": "id",
	},
	{
		"id": "d3_paso_2",
		"titulo": "Paso 2 — Lista archivos ocultos en /sector7",
		"objetivo": "Inspecciona todo el contenido de /sector7, incluyendo archivos ocultos que empiezan por punto.",
		"ruta": "/sector7",
		"comando": "ls -la /sector7",
	},
	{
		"id": "d3_paso_3",
		"titulo": "Paso 3 — Localiza logs ocultos en /tmp",
		"objetivo": "Rastrea archivos .log escondidos dentro de subdirectorios temporales en /tmp.",
		"ruta": "/tmp",
		"comando": "find /tmp -name \"*.log\"",
	},
	{
		"id": "d3_paso_4",
		"titulo": "Paso 4 — Inspecciona el encabezado del manifiesto",
		"objetivo": "Revisa las primeras 8 líneas de manifiesto_s7.txt para verificar su origen y estructura.",
		"ruta": "/sector7/manifiesto_s7.txt",
		"comando": "head -n 8 /sector7/manifiesto_s7.txt",
	},
	{
		"id": "d3_paso_5",
		"titulo": "Paso 5 — Revisa el final del manifiesto",
		"objetivo": "Lee las últimas 6 líneas de manifiesto_s7.txt en busca de una autorización previa oculta.",
		"ruta": "/sector7/manifiesto_s7.txt",
		"comando": "tail -n 6 /sector7/manifiesto_s7.txt",
	},
	{
		"id": "d3_paso_6",
		"titulo": "Paso 6 — Cuenta las líneas del manifiesto",
		"objetivo": "Determina la extensión exacta del registro manifiesto_s7.txt para documentar la cadena forense.",
		"ruta": "/sector7/manifiesto_s7.txt",
		"comando": "wc -l /sector7/manifiesto_s7.txt",
	},
	{
		"id": "d3_paso_7",
		"titulo": "Paso 7 — Lee la nota oculta en /sector7",
		"objetivo": "Abre el archivo oculto .oculto_q3 dejado a medias dentro de /sector7.",
		"ruta": "/sector7/.oculto_q3",
		"comando": "cat /sector7/.oculto_q3",
	},
	{
		"id": "d3_paso_8",
		"titulo": "Paso 8 — Identifica el tipo de volcado binario",
		"objetivo": "Comprueba qué clase de archivo es dump_memoria.bin antes de intentar leerlo.",
		"ruta": "/sector7/dump_memoria.bin",
		"comando": "file /sector7/dump_memoria.bin",
	},
	{
		"id": "d3_paso_9",
		"titulo": "Paso 9 — Extrae cadenas legibles del binario",
		"objetivo": "Recupera las cadenas de texto legibles incrustadas dentro de dump_memoria.bin.",
		"ruta": "/sector7/dump_memoria.bin",
		"comando": "strings /sector7/dump_memoria.bin",
	},
	{
		"id": "d3_paso_10",
		"titulo": "Paso 10 — Guarda la evidencia forense",
		"objetivo": "Redirige las cadenas extraídas de dump_memoria.bin a /home/operador/evidencia_dia3.txt.",
		"ruta": "/home/operador/evidencia_dia3.txt",
		"comando": "strings /sector7/dump_memoria.bin > /home/operador/evidencia_dia3.txt",
	},
]

const RUTA_EVIDENCIA_DIA3: String = "/home/operador/evidencia_dia3.txt"
const INTEGRIDAD_INICIAL: int = 92
const AMENAZA_INICIAL: int = 32
const MITIGACION_AMENAZA_PASO_8: int = 5
const MITIGACION_AMENAZA_PASO_10: int = 8

var estado: Dictionary = {
	"d3_paso_1": false,
	"d3_paso_2": false,
	"d3_paso_3": false,
	"d3_paso_4": false,
	"d3_paso_5": false,
	"d3_paso_6": false,
	"d3_paso_7": false,
	"d3_paso_8": false,
	"d3_paso_9": false,
	"d3_paso_10": false,
}

var _msg_enviados: Dictionary = {
	"p2": false,
	"p5": false,
	"p7": false,
	"p9": false,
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

		# Paso 1: id
		if ok_cmd and cmd == "id" and not bool(estado["d3_paso_1"]):
			estado["d3_paso_1"] = true
			cambio = true

		# Paso 2: ls -la /sector7
		if ok_cmd and cmd == "ls":
			var tiene_a: bool = false
			for i: int in range(1, tokens.size()):
				var tok: String = str(tokens[i])
				if tok.begins_with("-") and tok.contains("a"):
					tiene_a = true
					break
			var apunta_s7: bool = sb.contains("/sector7") or (cwd_actual == "/sector7" and not sb.contains(" /"))
			if tiene_a and apunta_s7 and not bool(estado["d3_paso_2"]):
				estado["d3_paso_2"] = true
				cambio = true
				if not bool(_msg_enviados["p2"]):
					_msg_enviados["p2"] = true
					delta_amenaza += 2
					delta_integridad -= 1
					mensajes_hacker.append({
						"tipo": "broadcast",
						"texto": "¿Crees que un grupo de Linux te protege? Sigo dentro de tu /sector7.",
					})

		# Paso 3: find /tmp -name "*.log"
		if ok_cmd and cmd == "find":
			var apunta_tmp: bool = sb.contains("/tmp") or cwd_actual == "/tmp"
			if apunta_tmp and sb.contains(".log") and not bool(estado["d3_paso_3"]):
				estado["d3_paso_3"] = true
				cambio = true

		# Paso 4: head -n 8 /sector7/manifiesto_s7.txt
		if ok_cmd and cmd == "head":
			var apunta_man_h: bool = sb.contains("/sector7/manifiesto_s7.txt") or (cwd_actual == "/sector7" and sb.contains("manifiesto_s7.txt"))
			if apunta_man_h and not bool(estado["d3_paso_4"]):
				estado["d3_paso_4"] = true
				cambio = true

		# Paso 5: tail -n 6 /sector7/manifiesto_s7.txt
		if ok_cmd and cmd == "tail":
			var apunta_man_t: bool = sb.contains("/sector7/manifiesto_s7.txt") or (cwd_actual == "/sector7" and sb.contains("manifiesto_s7.txt"))
			if apunta_man_t and not bool(estado["d3_paso_5"]):
				estado["d3_paso_5"] = true
				cambio = true
				if not bool(_msg_enviados["p5"]):
					_msg_enviados["p5"] = true
					delta_amenaza += 3
					delta_integridad -= 2
					mensajes_hacker.append({
						"tipo": "broadcast",
						"texto": "Deja de leer el final de ese manifiesto. Hay firmas ahí que no quieres conocer.",
					})

		# Paso 6: wc -l /sector7/manifiesto_s7.txt
		if ok_cmd and cmd == "wc":
			var apunta_man_w: bool = sb.contains("/sector7/manifiesto_s7.txt") or (cwd_actual == "/sector7" and sb.contains("manifiesto_s7.txt"))
			if sb.contains("-l") and apunta_man_w and not bool(estado["d3_paso_6"]):
				estado["d3_paso_6"] = true
				cambio = true

		# Paso 7: cat /sector7/.oculto_q3
		if ok_cmd and cmd == "cat":
			var apunta_oc: bool = sb.contains("/sector7/.oculto_q3") or (cwd_actual == "/sector7" and sb.contains(".oculto_q3"))
			if apunta_oc and not bool(estado["d3_paso_7"]):
				estado["d3_paso_7"] = true
				cambio = true
				if not bool(_msg_enviados["p7"]):
					_msg_enviados["p7"] = true
					delta_amenaza += 3
					delta_integridad -= 2
					mensajes_hacker.append({
						"tipo": "critico",
						"texto": "Encontraste .oculto_q3... Qué curioso. Alguien en tu propia corporación lo dejó ahí.",
					})

		# Paso 8: file /sector7/dump_memoria.bin (mitigación parcial de amenaza)
		if ok_cmd and cmd == "file":
			var apunta_bin_f: bool = sb.contains("/sector7/dump_memoria.bin") or (cwd_actual == "/sector7" and sb.contains("dump_memoria.bin"))
			if apunta_bin_f and not bool(estado["d3_paso_8"]):
				estado["d3_paso_8"] = true
				cambio = true
				delta_amenaza -= MITIGACION_AMENAZA_PASO_8

		# Paso 9: strings /sector7/dump_memoria.bin (sin redirección)
		if ok_cmd and cmd == "strings" and not s.contains(">"):
			var apunta_bin_s: bool = sb.contains("/sector7/dump_memoria.bin") or (cwd_actual == "/sector7" and sb.contains("dump_memoria.bin"))
			if apunta_bin_s and not bool(estado["d3_paso_9"]):
				estado["d3_paso_9"] = true
				cambio = true
				if not bool(_msg_enviados["p9"]):
					_msg_enviados["p9"] = true
					delta_amenaza += 2
					delta_integridad -= 2
					mensajes_hacker.append({
						"tipo": "critico",
						"texto": "[ALERTA] Intento de desconexión forzada detectado — El intruso está subiendo la presión en NODE-S7.",
						"alerta_audio": true,
					})

	# Paso 10: verificar creación efectiva de /home/operador/evidencia_dia3.txt (mitigación parcial de amenaza)
	if shell != null and not bool(estado["d3_paso_10"]):
		var nodos_raw: Variant = shell.get("_nodos")
		if nodos_raw is Dictionary:
			var nodos: Dictionary = nodos_raw as Dictionary
			if nodos.has(RUTA_EVIDENCIA_DIA3):
				var nodo_ev: Dictionary = nodos[RUTA_EVIDENCIA_DIA3] as Dictionary
				if str(nodo_ev.get("tipo", "")) == "file" and not str(nodo_ev.get("contenido", "")).strip_edges().is_empty():
					estado["d3_paso_10"] = true
					cambio = true
					delta_amenaza -= MITIGACION_AMENAZA_PASO_10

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
