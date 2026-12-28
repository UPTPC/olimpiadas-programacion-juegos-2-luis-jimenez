extends "res://scripts/mision_dia_base.gd"

# Lógica pura de seguimiento para el Día 4 (Codificación y ofuscación — 11 pasos).
# Usuario: auditor | Grupos: auditor, sector7, operador, soporte.

const PASOS: Array[Dictionary] = [
	{
		"id": "d4_paso_1",
		"titulo": "Paso 1 — Confirma tu nuevo nivel de auditor",
		"objetivo": "Verifica tu usuario auditor y tus grupos asignados antes de revisar la carpeta de ofuscación.",
		"ruta": "Sesión actual",
		"comando": "id",
		"hallazgo": "Identidad confirmada: auditor con acceso al directorio /sector7/cripto.",
	},
	{
		"id": "d4_paso_2",
		"titulo": "Paso 2 — Lista los archivos codificados en /sector7/cripto",
		"objetivo": "Inspecciona el contenido y permisos de /sector7/cripto (usa -la para detalles y ocultos).",
		"ruta": "/sector7/cripto",
		"comando": "ls -la /sector7/cripto",
		"hallazgo": "Encontrados nota_b64.txt, mensaje_rot13.txt, doble_capa.b64 y dos versiones de conexiones.log.",
	},
	{
		"id": "d4_paso_3",
		"titulo": "Paso 3 — Inspecciona nota_b64.txt",
		"objetivo": "Lee el texto codificado tal como fue almacenado en nota_b64.txt (Base64 es codificación de texto, no cifrado real).",
		"ruta": "/sector7/cripto/nota_b64.txt",
		"comando": "cat /sector7/cripto/nota_b64.txt",
		"hallazgo": "El texto parece aleatorio, pero su formato corresponde a codificación Base64.",
	},
	{
		"id": "d4_paso_4",
		"titulo": "Paso 4 — Decodifica nota_b64.txt con Base64",
		"objetivo": "Aplica base64 -d (-d = decode/decodificar) sobre nota_b64.txt para revelar la pista hacia el siguiente archivo.",
		"ruta": "/sector7/cripto/nota_b64.txt",
		"comando": "base64 -d /sector7/cripto/nota_b64.txt",
		"hallazgo": "Capa Base64 decodificada: apunta a revisar mensaje_rot13.txt.",
	},
	{
		"id": "d4_paso_5",
		"titulo": "Paso 5 — Revierte la ofuscación de mensaje_rot13.txt (ROT13)",
		"objetivo": "Usa | para pasar el texto a tr 'A-Za-z' 'N-ZA-Mn-za-m', que rota cada letra 13 posiciones en el abecedario (ROT13: ofuscación simple, no cifrado real).",
		"ruta": "/sector7/cripto/mensaje_rot13.txt",
		"comando": "cat /sector7/cripto/mensaje_rot13.txt | tr 'A-Za-z' 'N-ZA-Mn-za-m'",
		"hallazgo": "Ofuscación ROT13 revertida: confirma que el siguiente archivo tiene doble capa.",
	},
	{
		"id": "d4_paso_6",
		"titulo": "Paso 6 — Decodifica la primera capa de doble_capa.b64",
		"objetivo": "Quita únicamente la capa Base64 con base64 -d para confirmar la ofuscación restante.",
		"ruta": "/sector7/cripto/doble_capa.b64",
		"comando": "base64 -d /sector7/cripto/doble_capa.b64",
		"hallazgo": "Base64 decodificado; el mensaje aún está ofuscado con ROT13.",
	},
	{
		"id": "d4_paso_7",
		"titulo": "Paso 7 — Quita la doble capa (Base64 + ROT13)",
		"objetivo": "Encadena con doble tubería (| pasa el resultado de un comando al siguiente): primero base64 -d y luego tr ROT13.",
		"ruta": "/sector7/cripto/doble_capa.b64",
		"comando": "cat /sector7/cripto/doble_capa.b64 | base64 -d | tr 'A-Za-z' 'N-ZA-Mn-za-m'",
		"hallazgo": "Doble capa revertida: el bloque 4 revela pistas internas de Q-PROJECT.",
	},
	{
		"id": "d4_paso_8",
		"titulo": "Paso 8 — Limpia IPs duplicadas en conexiones_v2.log",
		"objetivo": "Usa sort | uniq: sort ordena las líneas primero para que uniq pueda eliminar duplicados consecutivos.",
		"ruta": "/sector7/cripto/conexiones_v2.log",
		"comando": "cat /sector7/cripto/conexiones_v2.log | sort | uniq",
		"hallazgo": "Listado limpio de direcciones únicas obtenido desde conexiones_v2.log.",
	},
	{
		"id": "d4_paso_9",
		"titulo": "Paso 9 — Compara conexiones_v1.log y conexiones_v2.log",
		"objetivo": "Usa diff para detectar la conexión oculta añadida en la segunda versión del registro.",
		"ruta": "/sector7/cripto/",
		"comando": "diff /sector7/cripto/conexiones_v1.log /sector7/cripto/conexiones_v2.log",
		"hallazgo": "Diferencia detectada entre v1 y v2: apareció una conexión adicional no registrada antes.",
	},
	{
		"id": "d4_paso_10",
		"titulo": "Paso 10 — Guarda el mensaje decodificado en tu reporte",
		"objetivo": "Redirige la salida decodificada y revertida de doble_capa.b64 a /home/operador/reporte_dia4.txt. El operador > guarda en silencio (no imprime en pantalla); puedes leerlo luego con cat.",
		"ruta": "/home/operador/reporte_dia4.txt",
		"comando": "cat /sector7/cripto/doble_capa.b64 | base64 -d | tr 'A-Za-z' 'N-ZA-Mn-za-m' > /home/operador/reporte_dia4.txt",
		"hallazgo": "Guardado en /home/operador/reporte_dia4.txt. Compruébalo con: cat /home/operador/reporte_dia4.txt",
	},
	{
		"id": "d4_paso_11",
		"titulo": "Paso 11 — Codifica tu reporte final en Base64",
		"objetivo": "Codifica (no cifra) tu reporte con base64 y guárdalo en /home/operador/reporte_dia4.b64. El operador > guarda en silencio; compruébalo luego con cat o base64 -d.",
		"ruta": "/home/operador/reporte_dia4.b64",
		"comando": "base64 /home/operador/reporte_dia4.txt > /home/operador/reporte_dia4.b64",
		"hallazgo": "Guardado en /home/operador/reporte_dia4.b64. Compruébalo con: cat /home/operador/reporte_dia4.b64",
	},
]

const RUTA_REPORTE_TXT: String = "/home/operador/reporte_dia4.txt"
const RUTA_REPORTE_B64: String = "/home/operador/reporte_dia4.b64"
const INTEGRIDAD_INICIAL: int = 88
const AMENAZA_INICIAL: int = 38

var estado: Dictionary = {
	"d4_paso_1": false,
	"d4_paso_2": false,
	"d4_paso_3": false,
	"d4_paso_4": false,
	"d4_paso_5": false,
	"d4_paso_6": false,
	"d4_paso_7": false,
	"d4_paso_8": false,
	"d4_paso_9": false,
	"d4_paso_10": false,
	"d4_paso_11": false,
}

var _msg_enviados: Dictionary = {
	"p4": false,
	"p5": false,
	"p7": false,
	"p9": false,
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
		if cmd == "echo":
			continue
		var en_cripto: bool = cwd_actual == "/sector7/cripto"

		# Paso 1: id
		if ok_cmd and cmd == "id" and not bool(estado["d4_paso_1"]):
			estado["d4_paso_1"] = true
			cambio = true

		# Paso 2: ls -la /sector7/cripto
		if ok_cmd and cmd == "ls":
			var tiene_la: bool = false
			for i: int in range(1, tokens.size()):
				var tok: String = str(tokens[i])
				if tok.begins_with("-") and (tok.contains("l") or tok.contains("a")):
					tiene_la = true
					break
			var apunta_cripto: bool = sb.contains("/sector7/cripto") or (cwd_actual == "/sector7" and sb.contains("cripto")) or (en_cripto and not sb.contains(" /"))
			if tiene_la and apunta_cripto and not bool(estado["d4_paso_2"]):
				estado["d4_paso_2"] = true
				cambio = true

		# Paso 3: cat /sector7/cripto/nota_b64.txt (sin pipe)
		if ok_cmd and cmd == "cat" and not s.contains("|") and not s.contains(">"):
			var apunta_nota: bool = sb.contains("/sector7/cripto/nota_b64.txt") or (en_cripto and sb.contains("nota_b64.txt"))
			if apunta_nota and not bool(estado["d4_paso_3"]):
				estado["d4_paso_3"] = true
				cambio = true

		# Paso 4: base64 -d /sector7/cripto/nota_b64.txt (o pipe)
		if ok_cmd and not bool(estado["d4_paso_4"]):
			var apunta_nota4: bool = sb.contains("/sector7/cripto/nota_b64.txt") or (en_cripto and sb.contains("nota_b64.txt"))
			var usa_b64_d: bool = sb.contains("base64 -d") or sb.contains("base64 --decode")
			if usa_b64_d and apunta_nota4:
				estado["d4_paso_4"] = true
				cambio = true
				if not bool(_msg_enviados["p4"]):
					_msg_enviados["p4"] = true
					delta_amenaza += 2
					delta_integridad -= 1
					mensajes_hacker.append({
						"tipo": "broadcast",
						"texto": "Base64 es juego de niños, auditor. Pero sigues sin entender quién me dio la llave.",
					})

		# Paso 5: cat /sector7/cripto/mensaje_rot13.txt | tr 'A-Za-z' 'N-ZA-Mn-za-m' (o rot13)
		if ok_cmd and not bool(estado["d4_paso_5"]):
			var apunta_msg: bool = sb.contains("/sector7/cripto/mensaje_rot13.txt") or (en_cripto and sb.contains("mensaje_rot13.txt"))
			var usa_rot13: bool = (sb.contains("tr ") and sb.contains("a-za-z") and sb.contains("n-za-m")) or sb.contains("rot13")
			if apunta_msg and usa_rot13:
				estado["d4_paso_5"] = true
				cambio = true
				if not bool(_msg_enviados["p5"]):
					_msg_enviados["p5"] = true
					delta_amenaza += 3
					delta_integridad -= 2
					mensajes_hacker.append({
						"tipo": "broadcast",
						"texto": "¿ROT13? Eso no lo puse yo. Pregúntale a tu comité cómo se mandaban notas.",
					})

		# Paso 6: base64 -d /sector7/cripto/doble_capa.b64 (sin ROT13 y sin redirección)
		if ok_cmd and not bool(estado["d4_paso_6"]) and not s.contains(">"):
			var apunta_doble6: bool = sb.contains("/sector7/cripto/doble_capa.b64") or (en_cripto and sb.contains("doble_capa.b64"))
			var usa_b64_d6: bool = sb.contains("base64 -d") or sb.contains("base64 --decode")
			var usa_rot_en_linea: bool = (sb.contains("tr ") and sb.contains("n-za-m")) or sb.contains("| rot13") or sb.contains("rot13 ")
			if apunta_doble6 and usa_b64_d6 and not usa_rot_en_linea:
				estado["d4_paso_6"] = true
				cambio = true

		# Paso 7: cat /sector7/cripto/doble_capa.b64 | base64 -d | tr 'A-Za-z' 'N-ZA-Mn-za-m' (sin redirección)
		if ok_cmd and not bool(estado["d4_paso_7"]) and not s.contains(">"):
			var apunta_doble7: bool = sb.contains("/sector7/cripto/doble_capa.b64") or (en_cripto and sb.contains("doble_capa.b64"))
			var usa_b64_d7: bool = sb.contains("base64 -d") or sb.contains("base64 --decode")
			var usa_rot7: bool = (sb.contains("tr ") and sb.contains("a-za-z") and sb.contains("n-za-m")) or sb.contains("rot13")
			if apunta_doble7 and usa_b64_d7 and usa_rot7:
				estado["d4_paso_7"] = true
				cambio = true
				if not bool(_msg_enviados["p7"]):
					_msg_enviados["p7"] = true
					delta_amenaza += 3
					delta_integridad -= 2
					mensajes_hacker.append({
						"tipo": "critico",
						"texto": "[ALERTA] DESCIFRADO CRÍTICO DETECTADO — Si abres el bloque 4, no habrá marcha atrás.",
						"alerta_audio": true,
					})

		# Paso 8: cat /sector7/cripto/conexiones_v2.log | sort | uniq (o sort -u)
		if ok_cmd and not bool(estado["d4_paso_8"]):
			var apunta_v2: bool = sb.contains("/sector7/cripto/conexiones_v2.log") or (en_cripto and sb.contains("conexiones_v2.log"))
			var usa_dedup_d4: bool = sb.contains("sort") and (sb.contains("uniq") or sb.contains(" -u"))
			if apunta_v2 and usa_dedup_d4:
				estado["d4_paso_8"] = true
				cambio = true

		# Paso 9: diff /sector7/cripto/conexiones_v1.log /sector7/cripto/conexiones_v2.log
		if ok_cmd and cmd == "diff" and not bool(estado["d4_paso_9"]):
			if sb.contains("conexiones_v1.log") and sb.contains("conexiones_v2.log"):
				estado["d4_paso_9"] = true
				cambio = true
				if not bool(_msg_enviados["p9"]):
					_msg_enviados["p9"] = true
					delta_amenaza += 2
					delta_integridad -= 1
					mensajes_hacker.append({
						"tipo": "broadcast",
						"texto": "Deja de comparar esos logs. Hay un nodo que ni siquiera aparece en tu mapa.",
					})

	# Paso 10: verificar creación efectiva de /home/operador/reporte_dia4.txt (sin bypass por echo)
	if shell != null and not bool(estado["d4_paso_10"]) and not _es_solo_echo(subcomandos):
		var nodos_raw10: Variant = shell.get("_nodos")
		if nodos_raw10 is Dictionary:
			var nodos10: Dictionary = nodos_raw10 as Dictionary
			if nodos10.has(RUTA_REPORTE_TXT):
				var nodo_txt: Dictionary = nodos10[RUTA_REPORTE_TXT] as Dictionary
				if str(nodo_txt.get("tipo", "")) == "file" and not str(nodo_txt.get("contenido", "")).strip_edges().is_empty():
					estado["d4_paso_10"] = true
					cambio = true

	# Paso 11: verificar creación efectiva de /home/operador/reporte_dia4.b64 (sin bypass por echo)
	if shell != null and not bool(estado["d4_paso_11"]) and not _es_solo_echo(subcomandos):
		var nodos_raw11: Variant = shell.get("_nodos")
		if nodos_raw11 is Dictionary:
			var nodos11: Dictionary = nodos_raw11 as Dictionary
			if nodos11.has(RUTA_REPORTE_B64):
				var nodo_b64: Dictionary = nodos11[RUTA_REPORTE_B64] as Dictionary
				if str(nodo_b64.get("tipo", "")) == "file" and not str(nodo_b64.get("contenido", "")).strip_edges().is_empty():
					estado["d4_paso_11"] = true
					cambio = true

	return {
		"cambio": cambio,
		"mensajes_hacker": mensajes_hacker,
		"delta_integridad": delta_integridad,
		"delta_amenaza": delta_amenaza,
	}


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
