extends "res://scripts/mision_dia_base.gd"

# Lógica pura de seguimiento para el Día 3 (Forense y archivos ocultos — 10 pasos).
# Usuario: operador | Grupos: operador, soporte, sector7.

const PASOS: Array[Dictionary] = [
	{
		"id": "d3_paso_1",
		"titulo": "Paso 1 — Confirma tu nuevo grupo",
		"objetivo": "Hoy subiste de nivel y necesitas comprobar que ya tienes acceso al área restringida de sector7. El comando id muestra tu usuario y los grupos a los que perteneces.",
		"ruta": "Sesión actual",
		"comando": "id",
		"hallazgo": "Confirmado: ya perteneces al grupo sector7 y puedes explorar sus archivos.",
	},
	{
		"id": "d3_paso_2",
		"titulo": "Paso 2 — Lista archivos ocultos en /sector7",
		"objetivo": "Alguien escondió notas en /sector7 usando nombres que empiezan con punto. El comando ls -la lista todos los archivos, incluidos los ocultos.",
		"ruta": "/sector7",
		"comando": "ls -la /sector7",
		"hallazgo": "Detectados archivos ocultos (como .oculto_q3) y dump_memoria.bin en /sector7.",
	},
	{
		"id": "d3_paso_3",
		"titulo": "Paso 3 — Localiza logs ocultos en /tmp",
		"objetivo": "Revisa si dejaron registros escondidos dentro de la carpeta temporal /tmp. El comando find busca archivos por nombre; las comillas y el comodín * en \"*.log\" significan \"cualquier archivo que termine en .log\".",
		"ruta": "/tmp",
		"comando": "find /tmp -name \"*.log\"",
		"hallazgo": "Apareció /tmp/.rastros_d3/sesion_fantasma.log — una charla secreta entre interno_04 y 10.7.0.15.",
	},
	{
		"id": "d3_paso_4",
		"titulo": "Paso 4 — Inspecciona el principio del manifiesto",
		"objetivo": "Revisa cómo arranca el registro de turno para comprobar que parece normal. El comando head lee solo el principio de un archivo (aquí, las primeras 8 líneas).",
		"ruta": "/sector7/manifiesto_s7.txt",
		"comando": "head -n 8 /sector7/manifiesto_s7.txt",
		"hallazgo": "El inicio del manifiesto parece rutinario: la anomalía no está en la cabecera.",
	},
	{
		"id": "d3_paso_5",
		"titulo": "Paso 5 — Revisa el final del manifiesto",
		"objetivo": "Sospechamos que alguien dejó una advertencia escondida al cierre del registro. El comando tail lee solo el final de un archivo (aquí, las últimas 6 líneas).",
		"ruta": "/sector7/manifiesto_s7.txt",
		"comando": "tail -n 6 /sector7/manifiesto_s7.txt",
		"hallazgo": "Una orden [REDACTADO] prohíbe buscar en /tmp/.rastros_d3 para silenciar un proyecto heredado.",
	},
	{
		"id": "d3_paso_6",
		"titulo": "Paso 6 — Cuenta las líneas del manifiesto",
		"objetivo": "Anota el tamaño del registro para que nadie pueda recortarlo después sin que se note. El comando wc -l (-l de lines/líneas) cuenta cuántas líneas tiene un archivo.",
		"ruta": "/sector7/manifiesto_s7.txt",
		"comando": "wc -l /sector7/manifiesto_s7.txt",
		"hallazgo": "Conteo de líneas registrado como referencia para detectar si alguien recorta el archivo.",
	},
	{
		"id": "d3_paso_7",
		"titulo": "Paso 7 — Lee la nota oculta en /sector7",
		"objetivo": "Ahora abre la nota oculta .oculto_q3 que encontraste al listar la carpeta. El comando cat muestra todo el texto contenido en un archivo.",
		"ruta": "/sector7/.oculto_q3",
		"comando": "cat /sector7/.oculto_q3",
		"hallazgo": "No es un virus: alguien aprobó una llave temporal llamada Q-SEED antes de tu turno.",
	},
	{
		"id": "d3_paso_8",
		"titulo": "Paso 8 — Identifica qué es dump_memoria.bin",
		"objetivo": "Antes de abrir un archivo desconocido, conviene confirmar su formato real. El comando file te dice qué tipo de archivo es sin dañarlo ni llenarte la pantalla de símbolos.",
		"ruta": "/sector7/dump_memoria.bin",
		"comando": "file /sector7/dump_memoria.bin",
		"hallazgo": "Confirmado que dump_memoria.bin es un archivo binario; conviene inspeccionarlo con strings.",
	},
	{
		"id": "d3_paso_9",
		"titulo": "Paso 9 — Extrae el texto escondido del binario",
		"objetivo": "La memoria capturada guarda frases ocultas entre datos ilegibles. El comando strings saca el texto escondido dentro de un archivo binario.",
		"ruta": "/sector7/dump_memoria.bin",
		"comando": "strings /sector7/dump_memoria.bin",
		"hallazgo": "NO_ES_UN_ATAQUE_EXTERNO — El rastro sigue en el archivo cifrado (acceso Nivel 3+).",
	},
	{
		"id": "d3_paso_10",
		"titulo": "Paso 10 — Guarda tu evidencia forense",
		"objetivo": "Resguarda las frases que rescataste de dump_memoria.bin antes de que intenten borrarlas. El símbolo > guarda la salida de un comando dentro de un archivo.",
		"ruta": "/home/operador/evidencia_dia3.txt",
		"comando": "strings /sector7/dump_memoria.bin > /home/operador/evidencia_dia3.txt",
		"hallazgo": "Evidencia forense guardada en /home/operador/evidencia_dia3.txt.",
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
	"p1": false,
	"p3": false,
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

		# Paso 1: id
		if ok_cmd and cmd == "id" and not bool(estado["d3_paso_1"]):
			estado["d3_paso_1"] = true
			cambio = true
			if not bool(_msg_enviados["p1"]):
				_msg_enviados["p1"] = true
				delta_amenaza += 1
				mensajes_hacker.append({
					"tipo": "broadcast",
					"texto": "Así que te dieron permiso de sector7... Felicidades, acabas de entrar a la jaula.",
				})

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

		# Paso 3: find /tmp -name "*.log"
		if ok_cmd and cmd == "find":
			var apunta_tmp: bool = sb.contains("/tmp") or cwd_actual == "/tmp"
			if apunta_tmp and sb.contains(".log") and not bool(estado["d3_paso_3"]):
				estado["d3_paso_3"] = true
				cambio = true
				if not bool(_msg_enviados["p3"]):
					_msg_enviados["p3"] = true
					delta_amenaza += 2
					delta_integridad -= 1
					mensajes_hacker.append({
						"tipo": "pts",
						"texto": "[pts/2] Epa, deja de escarbar en /tmp. Esa sesión fantasma no era para tus ojos.",
					})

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
					delta_amenaza += 2
					delta_integridad -= 1
					mensajes_hacker.append({
						"tipo": "pts",
						"texto": "[pts/2] ¿Viste ese [REDACTADO] al final? Ahora entiendes por qué no te cuentan todo en la inducción.",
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
						"tipo": "pts",
						"texto": "[pts/2] Q-SEED... ¿Te suena? Te lo dije ayer: el problema nació dentro de tu propio edificio.",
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
					delta_amenaza += 3
					delta_integridad -= 2
					mensajes_hacker.append({
						"tipo": "critico",
						"texto": "[ALERTA] Intruso intentando cortar tu sesión — 'Nos vemos en los archivos cifrados del Ciclo 03, si es que te atreves a abrir /sector7/cripto.'",
						"alerta_audio": true,
					})

	# Paso 10: verificar creación efectiva de /home/operador/evidencia_dia3.txt (sin bypass por echo)
	if shell != null and not bool(estado["d3_paso_10"]) and not _es_solo_echo(subcomandos):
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
