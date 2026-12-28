extends RefCounted

# Helper visual tipo fish shell para la terminal Konsole de Elysium OS.
# Solo afecta sugerencias (ghost text) y resaltado de sintaxis en vivo;
# NO modifica la lógica de ejecución ni la política case-sensitive de shell_linux.gd.

const ShellLinuxScript: GDScript = preload("res://scripts/shell_linux.gd")
const ComandosArchDataScript: GDScript = preload("res://scripts/comandos_arch_data.gd")

const COLOR_CMD_OK: String = "#22d3a6"
const COLOR_CMD_ERR: String = "#ff5f56"
const COLOR_FLAG: String = "#3daee9"
const COLOR_RUTA: String = "#f5b971"
const COLOR_STRING: String = "#c8e67e"
const COLOR_OPERADOR: String = "#7dd3fc"
const COLOR_ARG: String = "#eff0f1"
const COLOR_GHOST: String = "#64748b"

var _comandos_validos: Dictionary = {}
var _lista_comandos: Array[String] = []


func _init() -> void:
	_construir_indice_comandos()


func _construir_indice_comandos() -> void:
	_comandos_validos.clear()
	_lista_comandos.clear()

	for c: String in ShellLinuxScript.listar_comandos_linux():
		_registrar_comando(c)
	for c: String in ComandosArchDataScript.COMANDOS_NATIVOS:
		_registrar_comando(c)
	for c: String in ComandosArchDataScript.COMANDOS_PRIORITARIOS:
		_registrar_comando(c)
	for k: Variant in ComandosArchDataScript.CATALOGO_ARCH.keys():
		_registrar_comando(str(k))

	_lista_comandos.sort()


func _registrar_comando(nombre: String) -> void:
	if nombre.is_empty():
		return
	if not _comandos_validos.has(nombre):
		_comandos_validos[nombre] = true
		_lista_comandos.append(nombre)


func registrar_comandos(lista: Array) -> void:
	for item: Variant in lista:
		_registrar_comando(str(item))
	_lista_comandos.sort()


func es_comando_valido(nombre: String) -> bool:
	return _comandos_validos.has(nombre)


func buscar_sugerencia(texto: String, historial: Array[String]) -> String:
	if texto.is_empty():
		return ""

	# 1. Prioridad: historial de la sesión (más reciente primero, coincidencia por prefijo exacta)
	for i: int in range(historial.size() - 1, -1, -1):
		var entry: String = historial[i]
		if entry.length() > texto.length() and entry.begins_with(texto):
			return entry.substr(texto.length())

	# 2. Fallback: comandos reales conocidos (solo si el usuario escribe el primer token)
	if texto.find(" ") == -1 and texto.find("\t") == -1:
		for cmd: String in _lista_comandos:
			if cmd.length() > texto.length() and cmd.begins_with(texto):
				return cmd.substr(texto.length())

	return ""


func formatear_bbcode_linea(texto: String, sugerencia: String = "") -> String:
	if texto.is_empty() and sugerencia.is_empty():
		return ""

	var resultado: String = ""
	var n: int = texto.length()
	var i: int = 0
	var espera_comando: bool = true

	while i < n:
		var ch: String = texto[i]

		# Espacios en blanco: preservar exactos para alineación con el cursor del LineEdit
		if ch == " " or ch == "\t":
			var start_ws: int = i
			while i < n and (texto[i] == " " or texto[i] == "\t"):
				i += 1
			resultado += _escapar(texto.substr(start_ws, i - start_ws))
			continue

		# Texto entre comillas ("..." o '...')
		if ch == "\"" or ch == "'":
			var q: String = ch
			var start_q: int = i
			i += 1
			while i < n:
				if texto[i] == "\\" and i + 1 < n and q == "\"":
					i += 2
					continue
				if texto[i] == q:
					i += 1
					break
				i += 1
			var tok_q: String = texto.substr(start_q, i - start_q)
			resultado += "[color=%s]%s[/color]" % [COLOR_STRING, _escapar(tok_q)]
			espera_comando = false
			continue

		# Operadores de pipe / redirección / encadenado
		if ch == "|" or ch == "&" or ch == ";" or ch == ">" or ch == "<":
			var start_op: int = i
			if i + 1 < n and ((ch == "|" and texto[i + 1] == "|") or (ch == "&" and texto[i + 1] == "&") or (ch == ">" and texto[i + 1] == ">")):
				i += 2
			else:
				i += 1
			var op_txt: String = texto.substr(start_op, i - start_op)
			resultado += "[color=%s]%s[/color]" % [COLOR_OPERADOR, _escapar(op_txt)]
			if op_txt in ["|", "&&", "||", ";"]:
				espera_comando = true
			continue

		# Token normal
		var start_tok: int = i
		while i < n:
			var c: String = texto[i]
			if c == " " or c == "\t" or c == "\"" or c == "'" or c == "|" or c == "&" or c == ";" or c == ">" or c == "<":
				break
			i += 1
		var tok: String = texto.substr(start_tok, i - start_tok)

		var color: String = COLOR_ARG
		if espera_comando:
			color = COLOR_CMD_OK if es_comando_valido(tok) else COLOR_CMD_ERR
			espera_comando = false
		elif tok.begins_with("-"):
			color = COLOR_FLAG
		elif tok.begins_with("/") or tok.begins_with("./") or tok.begins_with("../") or tok == "~" or tok.begins_with("~/"):
			color = COLOR_RUTA

		resultado += "[color=%s]%s[/color]" % [color, _escapar(tok)]

	if not sugerencia.is_empty():
		resultado += "[color=%s]%s[/color]" % [COLOR_GHOST, _escapar(sugerencia)]

	return resultado


func _escapar(txt: String) -> String:
	return txt.replace("[", "[lb]")
