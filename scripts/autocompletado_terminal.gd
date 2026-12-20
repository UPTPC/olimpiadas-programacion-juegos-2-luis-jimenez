class_name AutocompletadoTerminal
extends RefCounted

# Motor puro de autocompletado Tab (comandos y rutas VFS) sin dependencias de nodos UI.

var _ultimo_texto: String = ""
var _ultimo_caret: int = -1
var _conteo_tab: int = 0


func reiniciar_estado() -> void:
	_ultimo_texto = ""
	_ultimo_caret = -1
	_conteo_tab = 0


static func normalizar_ruta(ruta_raw: String, ruta_actual: String, ruta_home: String) -> String:
	var r: String = ruta_raw.strip_edges()
	if r.is_empty():
		return ruta_actual
	if r == "~":
		r = ruta_home
	elif r.begins_with("~/"):
		r = ruta_home + r.substr(1)
	if not r.begins_with("/"):
		r = ("" if ruta_actual == "/" else ruta_actual) + "/" + r
	var pila: Array[String] = []
	for seg: String in r.split("/", false):
		if seg == ".":
			continue
		if seg == "..":
			if not pila.is_empty():
				pila.pop_back()
		else:
			pila.append(seg)
	return "/" if pila.is_empty() else ("/" + "/".join(pila))


static func _calcular_lcp(lista: Array[String]) -> String:
	if lista.is_empty():
		return ""
	var pref: String = lista[0]
	for i: int in range(1, lista.size()):
		var s: String = lista[i]
		var max_len: int = mini(pref.length(), s.length())
		var k: int = 0
		while k < max_len and pref[k] == s[k]:
			k += 1
		pref = pref.substr(0, k)
		if pref.is_empty():
			break
	return pref


static func _encontrar_inicio_segmento(antes_caret: String) -> Dictionary:
	var en_simple: bool = false
	var en_doble: bool = false
	var escape: bool = false
	var inicio: int = 0
	var es_redireccion: bool = false
	var i: int = 0
	while i < antes_caret.length():
		var ch: String = antes_caret[i]
		if escape:
			escape = false
			i += 1
			continue
		if ch == "\\" and not en_simple:
			escape = true
			i += 1
			continue
		if ch == "'" and not en_doble:
			en_simple = not en_simple
			i += 1
			continue
		if ch == "\"" and not en_simple:
			en_doble = not en_doble
			i += 1
			continue
		if not en_simple and not en_doble:
			if ch == "|" or ch == ";":
				inicio = i + 1
				es_redireccion = false
			elif ch == "&" and i + 1 < antes_caret.length() and antes_caret[i + 1] == "&":
				inicio = i + 2
				es_redireccion = false
				i += 2
				continue
			elif ch == ">":
				es_redireccion = true
				if i + 1 < antes_caret.length() and antes_caret[i + 1] == ">":
					inicio = i + 2
					i += 2
					continue
				inicio = i + 1
		i += 1
	return {"inicio": inicio, "es_redireccion": es_redireccion}


static func _dividir_contexto_token(segmento: String) -> Dictionary:
	var en_simple: bool = false
	var en_doble: bool = false
	var escape: bool = false
	var pos_inicio_seg: int = 0
	while pos_inicio_seg < segmento.length() and (segmento[pos_inicio_seg] == " " or segmento[pos_inicio_seg] == "\t"):
		pos_inicio_seg += 1

	var tokens_previos: Array[String] = []
	var inicio_tok: int = pos_inicio_seg
	var en_tok: bool = false
	var actual: String = ""

	for i: int in range(pos_inicio_seg, segmento.length()):
		var ch: String = segmento[i]
		if escape:
			actual += ch
			escape = false
			en_tok = true
			continue
		if ch == "\\" and not en_simple:
			escape = true
			if not en_tok:
				inicio_tok = i
				en_tok = true
			continue
		if ch == "'" and not en_doble:
			en_simple = not en_simple
			if not en_tok:
				inicio_tok = i
				en_tok = true
			continue
		if ch == "\"" and not en_simple:
			en_doble = not en_doble
			if not en_tok:
				inicio_tok = i
				en_tok = true
			continue
		if not en_simple and not en_doble and (ch == " " or ch == "\t"):
			if en_tok:
				tokens_previos.append(actual)
				actual = ""
				en_tok = false
			continue
		if not en_tok:
			inicio_tok = i
			en_tok = true
		actual += ch

	var prefijo: String = actual if en_tok else ""
	var rel_inicio: int = inicio_tok if en_tok else segmento.length()
	var es_comando: bool = tokens_previos.is_empty() or (tokens_previos.size() == 1 and tokens_previos[0] == "sudo")
	var cmd_actual: String = tokens_previos[0].to_lower() if not tokens_previos.is_empty() else ""
	if cmd_actual == "sudo" and tokens_previos.size() >= 2:
		cmd_actual = tokens_previos[1].to_lower()
	return {
		"es_comando": es_comando,
		"cmd_actual": cmd_actual,
		"prefijo": prefijo,
		"inicio_rel": rel_inicio,
	}


func completar(
	texto: String,
	caret: int,
	comandos: Array[String],
	listar_dir_cb: Callable,
	ruta_actual: String = "/",
	ruta_home: String = "/home/soporte"
) -> Dictionary:
	var caret_limpio: int = clampi(caret, 0, texto.length())
	var es_tab_repetido: bool = (texto == _ultimo_texto and caret_limpio == _ultimo_caret and _conteo_tab >= 1)
	if es_tab_repetido:
		_conteo_tab += 1
	else:
		_conteo_tab = 1

	var antes: String = texto.substr(0, caret_limpio)
	var despues: String = texto.substr(caret_limpio)
	var seg_info: Dictionary = _encontrar_inicio_segmento(antes)
	var inicio_seg: int = int(seg_info["inicio"])
	var es_redir: bool = bool(seg_info["es_redireccion"])
	var seg: String = antes.substr(inicio_seg)
	var ctx: Dictionary = _dividir_contexto_token(seg)
	var inicio_abs: int = inicio_seg + int(ctx["inicio_rel"])
	var prefijo: String = str(ctx["prefijo"])

	var es_cmd: bool = bool(ctx["es_comando"]) and not es_redir
	if es_cmd:
		return _completar_comando(texto, caret_limpio, antes, despues, inicio_abs, prefijo, comandos, es_tab_repetido)
	var solo_dirs: bool = str(ctx["cmd_actual"]) in ["cd", "rmdir"]
	return _completar_ruta(texto, caret_limpio, antes, despues, inicio_abs, prefijo, solo_dirs, listar_dir_cb, ruta_actual, ruta_home, es_tab_repetido)


func _completar_comando(
	texto: String,
	caret_limpio: int,
	_antes: String,
	despues: String,
	inicio_abs: int,
	prefijo: String,
	comandos: Array[String],
	es_tab_repetido: bool
) -> Dictionary:
	var vistos: Dictionary = {}
	var matches: Array[String] = []
	var pref_lower: String = prefijo.to_lower()
	for raw: String in comandos:
		var cmd: String = raw.strip_edges()
		if cmd.is_empty() or vistos.has(cmd):
			continue
		if cmd.to_lower().begins_with(pref_lower):
			vistos[cmd] = true
			matches.append(cmd)
	matches.sort()

	if matches.is_empty():
		_ultimo_texto = texto
		_ultimo_caret = caret_limpio
		return {"modificado": false, "nuevo_texto": texto, "nuevo_caret": caret_limpio, "mostrar_sugerencias": false, "sugerencias": [], "candidatos": []}

	if matches.size() == 1:
		var sufijo: String = "" if despues.begins_with(" ") else " "
		var reemplazo: String = matches[0] + sufijo
		var nuevo_txt: String = texto.substr(0, inicio_abs) + reemplazo + despues
		var nuevo_car: int = inicio_abs + reemplazo.length()
		reiniciar_estado()
		return {"modificado": true, "nuevo_texto": nuevo_txt, "nuevo_caret": nuevo_car, "mostrar_sugerencias": false, "sugerencias": [], "candidatos": matches}

	var lcp: String = _calcular_lcp(matches)
	if lcp.length() > prefijo.length():
		var nuevo_txt_lcp: String = texto.substr(0, inicio_abs) + lcp + despues
		var nuevo_car_lcp: int = inicio_abs + lcp.length()
		_ultimo_texto = nuevo_txt_lcp
		_ultimo_caret = nuevo_car_lcp
		_conteo_tab = 1
		return {"modificado": true, "nuevo_texto": nuevo_txt_lcp, "nuevo_caret": nuevo_car_lcp, "mostrar_sugerencias": false, "sugerencias": [], "candidatos": matches}

	_ultimo_texto = texto
	_ultimo_caret = caret_limpio
	return {
		"modificado": false,
		"nuevo_texto": texto,
		"nuevo_caret": caret_limpio,
		"mostrar_sugerencias": es_tab_repetido,
		"sugerencias": matches if es_tab_repetido else [],
		"candidatos": matches,
	}


func _completar_ruta(
	texto: String,
	caret_limpio: int,
	_antes: String,
	despues: String,
	inicio_abs: int,
	prefijo: String,
	solo_dirs: bool,
	listar_dir_cb: Callable,
	ruta_actual: String,
	ruta_home: String,
	es_tab_repetido: bool
) -> Dictionary:
	if not listar_dir_cb.is_valid():
		return {"modificado": false, "nuevo_texto": texto, "nuevo_caret": caret_limpio, "mostrar_sugerencias": false, "sugerencias": [], "candidatos": []}

	var last_slash: int = prefijo.rfind("/")
	var dir_prefijo: String = prefijo.substr(0, last_slash + 1) if last_slash != -1 else ""
	var base_prefijo: String = prefijo.substr(last_slash + 1) if last_slash != -1 else prefijo
	var dir_abs: String = normalizar_ruta(dir_prefijo, ruta_actual, ruta_home) if not dir_prefijo.is_empty() else ruta_actual
	var mostrar_ocultos: bool = base_prefijo.begins_with(".")

	var raw_lista: Variant = listar_dir_cb.call(dir_abs, mostrar_ocultos)
	if not (raw_lista is Array):
		return {"modificado": false, "nuevo_texto": texto, "nuevo_caret": caret_limpio, "mostrar_sugerencias": false, "sugerencias": [], "candidatos": []}

	var nombres: Array[String] = []
	var tipos: Dictionary = {}
	for entry: Variant in (raw_lista as Array):
		if not (entry is Dictionary):
			continue
		var d: Dictionary = entry as Dictionary
		var nom: String = str(d.get("nombre", ""))
		var tipo: String = str(d.get("tipo", "file"))
		if nom.is_empty():
			continue
		if (nom == "." or nom == "..") and not mostrar_ocultos:
			continue
		if solo_dirs and tipo != "dir":
			continue
		if not nom.begins_with(base_prefijo):
			continue
		nombres.append(nom)
		tipos[nom] = tipo
	nombres.sort()

	if nombres.is_empty():
		_ultimo_texto = texto
		_ultimo_caret = caret_limpio
		return {"modificado": false, "nuevo_texto": texto, "nuevo_caret": caret_limpio, "mostrar_sugerencias": false, "sugerencias": [], "candidatos": []}

	if nombres.size() == 1:
		var unico: String = nombres[0]
		var es_dir: bool = str(tipos.get(unico, "file")) == "dir"
		var sufijo: String = "/" if es_dir else ("" if despues.begins_with(" ") else " ")
		var reemplazo: String = dir_prefijo + unico + sufijo
		var nuevo_txt: String = texto.substr(0, inicio_abs) + reemplazo + despues
		var nuevo_car: int = inicio_abs + reemplazo.length()
		if es_dir:
			_ultimo_texto = nuevo_txt
			_ultimo_caret = nuevo_car
			_conteo_tab = 0
		else:
			reiniciar_estado()
		return {"modificado": true, "nuevo_texto": nuevo_txt, "nuevo_caret": nuevo_car, "mostrar_sugerencias": false, "sugerencias": [], "candidatos": nombres}

	var lcp: String = _calcular_lcp(nombres)
	if lcp.length() > base_prefijo.length():
		var reemplazo_lcp: String = dir_prefijo + lcp
		var nuevo_txt_lcp: String = texto.substr(0, inicio_abs) + reemplazo_lcp + despues
		var nuevo_car_lcp: int = inicio_abs + reemplazo_lcp.length()
		_ultimo_texto = nuevo_txt_lcp
		_ultimo_caret = nuevo_car_lcp
		_conteo_tab = 1
		return {"modificado": true, "nuevo_texto": nuevo_txt_lcp, "nuevo_caret": nuevo_car_lcp, "mostrar_sugerencias": false, "sugerencias": [], "candidatos": nombres}

	var formateadas: Array[String] = []
	for nom_f: String in nombres:
		formateadas.append(nom_f + ("/" if str(tipos.get(nom_f, "file")) == "dir" else ""))

	_ultimo_texto = texto
	_ultimo_caret = caret_limpio
	return {
		"modificado": false,
		"nuevo_texto": texto,
		"nuevo_caret": caret_limpio,
		"mostrar_sugerencias": es_tab_repetido,
		"sugerencias": formateadas if es_tab_repetido else [],
		"candidatos": formateadas,
	}
