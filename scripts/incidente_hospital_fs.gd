class_name IncidenteHospitalFS
extends RefCounted

const RUTA_HOME: String = "/home/medico"
const RUTA_ESCRITORIO: String = "/home/medico/escritorio"
const RUTA_CORREO: String = "/home/medico/correo"
const RUTA_REGISTROS: String = "/home/medico/registros"
const RUTA_PAPELERA: String = "/home/medico/papelera"
const RUTA_LISTA_COMANDOS: String = "/home/medico/escritorio/lista_comandos.txt"
const TOKEN_ESPERADO: String = "SL-UCI-4829-OK"
const TOKEN_BASE64: String = "U0wtVUNJLTQ4MjktT0s="
const B64_CHARS: String = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

var ruta_actual: String = RUTA_HOME
var sistema_desbloqueado: bool = false

var _directorios: Dictionary = {}
var _archivos: Dictionary = {}
var _origen_papelera: Dictionary = {}
var _shell: ShellLinux = null
var _autocompletado: AutocompletadoTerminal = AutocompletadoTerminal.new()
var _ev_abrir_archivo: String = ""
var _ev_token_valido: bool = false
var _ev_audio: String = ""
var _ev_fs_cambiado: bool = false
const COMANDOS_AUTOCOMPLETADO: Array[String] = [
	"help", "ayuda", "clear", "limpiar", "pwd", "whoami", "id", "hostname", "uname", "date", "env", "history",
	"ls", "cd", "tree", "cat", "head", "tail", "abrir", "open", "grep", "find", "echo", "awk", "cut", "sort", "uniq", "wc",
	"papelera", "trash", "restaurar", "mv", "cp", "rm", "mkdir", "touch",
	"base64", "decodificar", "desencriptar", "rot13", "sha256sum", "md5sum", "diff", "validar", "desbloquear",
]


func _init() -> void:
	reiniciar()


func reiniciar() -> void:
	ruta_actual = RUTA_HOME
	sistema_desbloqueado = false
	_directorios = {
		RUTA_HOME: true,
		RUTA_ESCRITORIO: true,
		RUTA_CORREO: true,
		RUTA_REGISTROS: true,
		RUTA_PAPELERA: true,
	}
	_origen_papelera = {
		"token_respaldo.b64": RUTA_REGISTROS,
		"borrador_turnos.txt": RUTA_ESCRITORIO,
	}
	_archivos = {
		RUTA_LISTA_COMANDOS: _contenido_lista_comandos(),
		RUTA_ESCRITORIO + "/aviso_bloqueo.txt": _contenido_aviso_bloqueo(),
		RUTA_CORREO + "/factura_proveedor.eml": _contenido_factura_phishing(),
		RUTA_CORREO + "/nota_soporte_ti.txt": _contenido_nota_soporte(),
		RUTA_REGISTROS + "/red_clinica.log": _contenido_red_clinica(),
		RUTA_REGISTROS + "/.sesion_auditoria.log": _contenido_sesion_auditoria(),
		RUTA_PAPELERA + "/borrador_turnos.txt": _contenido_borrador_turnos(),
		RUTA_PAPELERA + "/token_respaldo.b64": _contenido_token_respaldo(),
	}
	_shell = ShellLinux.new("medico", "estacion-04", RUTA_HOME)
	_shell.comandos_extra_handler = Callable(self, "_manejar_comando_extra_shell")
	_sincronizar_hacia_shell()
	_autocompletado.reiniciar_estado()


func _mapa_protegidos_shell() -> Dictionary:
	var m: Dictionary = {}
	for k: Variant in _archivos.keys():
		var rk: String = str(k)
		var nom: String = rk.get_file()
		if nom == "token_respaldo.b64":
			m[rk] = "rm_only"
		elif nom == "lista_comandos.txt":
			m[rk] = true
	return m


func _asegurar_token_respaldo_integro() -> bool:
	var esperado: String = _contenido_token_respaldo()
	for k: Variant in _archivos.keys():
		var rk: String = str(k)
		if rk.get_file() == "token_respaldo.b64":
			if str(_archivos[rk]) == esperado:
				return false
			_archivos[rk] = esperado
			return true
	_archivos[RUTA_PAPELERA + "/token_respaldo.b64"] = esperado
	_origen_papelera["token_respaldo.b64"] = RUTA_REGISTROS
	return true


func _sincronizar_hacia_shell() -> void:
	if _shell == null:
		return
	var dirs_arr: Array[String] = []
	for d: Variant in _directorios.keys():
		dirs_arr.append(str(d))
	_shell.reiniciar_vfs_aislado(dirs_arr, _archivos, "medico", "estacion-04", RUTA_HOME, _mapa_protegidos_shell())
	_shell.cwd = ruta_actual
	_shell.entorno["PWD"] = ruta_actual


func _sincronizar_desde_shell() -> void:
	if _shell == null:
		return
	_directorios.clear()
	_archivos.clear()
	for k: Variant in _shell._nodos.keys():
		var rk: String = str(k)
		var nodo: Dictionary = _shell._nodos[k] as Dictionary
		if str(nodo.get("tipo", "file")) == "dir":
			_directorios[rk] = true
		else:
			_archivos[rk] = str(nodo.get("contenido", ""))
	if not _directorios.has(RUTA_HOME):
		_directorios[RUTA_HOME] = true
	ruta_actual = _shell.cwd


func autocompletar(texto: String, caret: int) -> Dictionary:
	var cmds: Array[String] = COMANDOS_AUTOCOMPLETADO.duplicate()
	return _autocompletado.completar(
		texto,
		caret,
		cmds,
		func(dir_abs: String, mostrar_ocultos: bool) -> Array[Dictionary]:
			return _shell.listar_hijos(dir_abs, mostrar_ocultos) if _shell != null else [],
		ruta_actual,
		RUTA_HOME
	)


func reiniciar_autocompletado() -> void:
	_autocompletado.reiniciar_estado()


func obtener_ruta_corta(ruta: String = "") -> String:
	var objetivo: String = ruta_actual if ruta.is_empty() else _normalizar_ruta(ruta)
	if objetivo == RUTA_HOME:
		return "~"
	if objetivo.begins_with(RUTA_HOME + "/"):
		return "~" + objetivo.substr(RUTA_HOME.length())
	return objetivo


func resolver_ruta(ruta_raw: String) -> String:
	var entrada: String = ruta_raw.strip_edges()
	if entrada.is_empty() or entrada == "~":
		return RUTA_HOME
	if entrada == "/":
		return "/"
	var base: String = RUTA_HOME if entrada.begins_with("~/") or entrada.begins_with("/") else ruta_actual
	if entrada.begins_with("~/"):
		entrada = entrada.substr(2)
	elif entrada.begins_with("/"):
		return _normalizar_ruta(entrada)
	return _normalizar_ruta(base + "/" + entrada)


func listar_directorio(ruta_dir: String, incluir_ocultos: bool = false) -> Dictionary:
	var dir_norm: String = resolver_ruta(ruta_dir)
	var dirs: Array[String] = []
	var files: Array[String] = []
	if not _directorios.has(dir_norm):
		return {"ok": false, "directorios": dirs, "archivos": files}

	var prefijo: String = dir_norm + "/"
	for d: Variant in _directorios.keys():
		var d_str: String = str(d)
		if d_str.begins_with(prefijo):
			var resto: String = d_str.substr(prefijo.length())
			if not resto.is_empty() and not resto.contains("/"):
				if incluir_ocultos or not resto.begins_with("."):
					dirs.append(resto)

	for f: Variant in _archivos.keys():
		var f_str: String = str(f)
		if f_str.begins_with(prefijo):
			var resto_f: String = f_str.substr(prefijo.length())
			if not resto_f.is_empty() and not resto_f.contains("/"):
				if incluir_ocultos or not resto_f.begins_with("."):
					files.append(resto_f)

	dirs.sort()
	files.sort()
	return {"ok": true, "directorios": dirs, "archivos": files}


func leer_archivo(ruta_raw: String) -> Dictionary:
	var ruta: String = resolver_ruta(ruta_raw)
	if _directorios.has(ruta):
		return {"ok": false, "ruta": ruta, "contenido": "", "error": "La ruta es una carpeta, no un archivo."}
	if not _archivos.has(ruta):
		return {"ok": false, "ruta": ruta, "contenido": "", "error": "No existe el archivo: " + obtener_ruta_corta(ruta)}
	return {"ok": true, "ruta": ruta, "contenido": str(_archivos[ruta]), "error": ""}


func _bbcode_a_texto_plano(texto: String) -> String:
	var re: RegEx = RegEx.new()
	re.compile("\\[/?(color|b|i|u|code|url)[^\\]]*\\]")
	return re.sub(texto, "", true).replace("[lb]", "[")


func _convertir_res_a_shell(res: Dictionary) -> Dictionary:
	var ok_r: bool = bool(res.get("ok", false))
	var sal: String = str(res.get("salida", ""))
	if bool(res.get("token_valido", false)):
		_ev_token_valido = true
	var abrir: String = str(res.get("abrir_archivo", ""))
	if not abrir.is_empty():
		_ev_abrir_archivo = abrir
	if bool(res.get("fs_cambiado", false)):
		_ev_fs_cambiado = true
	var aud: String = str(res.get("audio", ""))
	if not aud.is_empty():
		_ev_audio = aud
	return {
		"ok": ok_r,
		"stdout": sal if ok_r else "",
		"stderr": "" if ok_r else sal,
		"clear": bool(res.get("limpiar", false)),
		"eventos": [],
		"ya_bbcode": true,
	}


func _manejar_comando_extra_shell(cmd: String, args: Array[String], _stdin: String, viene_de_pipe: bool, _es_sudo: bool) -> Dictionary:
	match cmd:
		"help", "ayuda":
			return _convertir_res_a_shell(_cmd_help())
		"limpiar":
			return {"ok": true, "stdout": "", "stderr": "", "clear": true, "eventos": []}
		"abrir", "open":
			_sincronizar_desde_shell()
			return _convertir_res_a_shell(_cmd_abrir(args))
		"papelera", "trash":
			_sincronizar_desde_shell()
			return _convertir_res_a_shell(_cmd_papelera())
		"restaurar":
			_sincronizar_desde_shell()
			var r_rest: Dictionary = _cmd_restaurar(args)
			_sincronizar_hacia_shell()
			return _convertir_res_a_shell(r_rest)
		"rm":
			_sincronizar_desde_shell()
			var r_rm: Dictionary = _cmd_rm(args)
			_sincronizar_hacia_shell()
			return _convertir_res_a_shell(r_rm)
		"decodificar", "desencriptar":
			_sincronizar_desde_shell()
			return _convertir_res_a_shell(_cmd_decodificar(args))
		"validar", "desbloquear":
			_sincronizar_desde_shell()
			return _convertir_res_a_shell(_cmd_validar(args))
		"base64":
			var tiene_flag_d: bool = false
			var obj_b64: String = ""
			var flag_invalido: bool = false
			for a_b64: String in args:
				if a_b64 == "-d" or a_b64 == "--decode":
					tiene_flag_d = true
				elif a_b64.begins_with("-"):
					flag_invalido = true
					break
				elif obj_b64.is_empty():
					obj_b64 = a_b64
			if tiene_flag_d and not flag_invalido:
				if viene_de_pipe and obj_b64.is_empty():
					if _stdin.contains("TOKEN_CODIFICADO=") or _stdin.contains("TOKEN_CIFRADO=") or _stdin.strip_edges().begins_with("#"):
						var limpio_pipe: String = _extraer_payload_texto(_stdin)
						var res_pipe: Dictionary = _decodificar_base64_seguro(limpio_pipe)
						if bool(res_pipe["ok"]):
							var txt_pipe: String = str(res_pipe["texto"])
							return _convertir_res_a_shell(_res(
								true,
								"[color=#6ce6a8]Resultado Base64:[/color] [color=#ffffff][b]%s[/b][/color]\n[color=#8fb3c9]Si es el token de recuperación, ejecútalo con: validar %s[/color]\n" % [_esc(txt_pipe), _esc(txt_pipe)],
								"exito"
							))
						return _convertir_res_a_shell(_res(false, "[color=#ff7b72]Error Base64: %s[/color]\n" % _esc(str(res_pipe["error"])), "error"))
				elif not obj_b64.is_empty():
					_sincronizar_desde_shell()
					var ruta_b64: String = _shell.normalizar_ruta(obj_b64)
					if ruta_b64.ends_with("token_respaldo.b64") and _archivos.has(ruta_b64):
						return _convertir_res_a_shell(_cmd_base64(args))
			return {}
		"nmap", "ssh", "ping", "curl", "wget", "bloquear", "cortar", "aislar", "netstat", "iptables":
			return _convertir_res_a_shell(_res(
				false,
				"[color=#ffd166]med-os: '%s' no aplica en esta estación clínica aislada.[/color] Usa [color=#7ee7ff]help[/color] o abre [color=#7ee7ff]lista_comandos.txt[/color].\n" % _esc(cmd),
				"error"
			))
		_:
			return {}


func ejecutar_comando(linea: String) -> Dictionary:
	var limpia: String = linea.strip_edges()
	if limpia.is_empty():
		return _res(true, "", "")
	if _shell == null:
		_sincronizar_hacia_shell()

	_ev_abrir_archivo = ""
	_ev_token_valido = false
	_ev_audio = ""
	_ev_fs_cambiado = false
	var cwd_prev: String = _shell.cwd
	var cant_prev: int = _shell._nodos.size()

	var r_sh: Dictionary = _shell.ejecutar_linea(limpia)
	_sincronizar_desde_shell()
	if _asegurar_token_respaldo_integro():
		_ev_fs_cambiado = true
		_sincronizar_hacia_shell()

	var fs_cambio: bool = _ev_fs_cambiado or (_shell.cwd != cwd_prev) or (_shell._nodos.size() != cant_prev)
	var ok_r: bool = bool(r_sh.get("ok", false))
	var out_s: String = str(r_sh.get("stdout", ""))
	var err_s: String = str(r_sh.get("stderr", ""))
	var texto_final: String = ""
	if not out_s.is_empty():
		texto_final += out_s if out_s.contains("[color=") else ("[color=#c9d8e6]%s[/color]" % _esc(out_s))
	if not err_s.is_empty():
		texto_final += err_s if err_s.contains("[color=") else ("[color=#ff7b72]%s[/color]" % _esc(err_s))
	var audio_final: String = _ev_audio if not _ev_audio.is_empty() else ("exito" if _ev_token_valido else ("tecleo" if ok_r else "error"))
	return _res(
		ok_r,
		texto_final,
		audio_final,
		bool(r_sh.get("clear", false)),
		_ev_abrir_archivo,
		_ev_token_valido,
		fs_cambio
	)


func _cmd_help() -> Dictionary:
	var texto: String = """[color=#7ee7ff]=== COMANDOS DISPONIBLES (MED-OS 4.2) ===[/color]
[color=#c9d8e6]  Navegación:  pwd | ls [-a] [-l] [ruta] | cd <carpeta> | tree [-a]
  Lectura:     cat <archivo> | head [-n N] <archivo> | tail [-n N] <archivo> | abrir <archivo>
  Búsqueda:    grep [-i] [-r] <texto> [ruta] | find [ruta] [-name <patrón>]
  Papelera:    papelera | restaurar <archivo> | mv <orig> <dest> | cp <orig> <dest> | rm <archivo>
  Codificación: base64 -d <texto_o_archivo> | decodificar <texto_o_archivo> | rot13 <texto_o_archivo> (nota: Base64/ROT13 NO son cifrado real)
  Desbloqueo:  validar <token>
  Utilidad:    mkdir <carpeta> | touch <archivo> | clear | help[/color]
[color=#8fb3c9]Tip: También puedes abrir [b]lista_comandos.txt[/b] desde el escritorio.[/color]
"""
	return _res(true, texto, "tecleo")


func _cmd_uname(args: Array[String]) -> Dictionary:
	if args.size() == 1 and args[0] == "-a":
		return _res(true, "[color=#c9d8e6]MED-OS sanlucas-est04 4.2.8-clinico #1 SMP x86_64 GNU/Linux[/color]\n", "tecleo")
	if not args.is_empty():
		return _res(false, "[color=#ffd166]Uso: uname [-a][/color]\n", "error")
	return _res(true, "[color=#c9d8e6]MED-OS[/color]\n", "tecleo")


func _cmd_ls(args: Array[String]) -> Dictionary:
	var incluir_ocultos: bool = false
	var formato_largo: bool = false
	var ruta_objetivo: String = ruta_actual

	for arg: String in args:
		if arg.begins_with("-"):
			if arg == "-a":
				incluir_ocultos = true
			elif arg == "-l":
				formato_largo = true
			elif arg in ["-la", "-al"]:
				incluir_ocultos = true
				formato_largo = true
			else:
				return _res(false, "[color=#ffd166]ls: opción no soportada '%s'. Usa -a, -l o -la.[/color]\n" % _esc(arg), "error")
		else:
			ruta_objetivo = resolver_ruta(arg)

	if _archivos.has(ruta_objetivo):
		var nombre_unico: String = ruta_objetivo.get_file()
		var linea: String = "-rw-r--r--  medico  %4d  %s" % [str(_archivos[ruta_objetivo]).length(), _esc(nombre_unico)] if formato_largo else _esc(nombre_unico)
		return _res(true, "[color=#c9d8e6]%s[/color]\n" % linea, "tecleo")

	var listado: Dictionary = listar_directorio(ruta_objetivo, incluir_ocultos)
	if not bool(listado.get("ok", false)):
		return _res(false, "[color=#ff7b72]ls: no se encuentra '%s'.[/color]\n" % _esc(obtener_ruta_corta(ruta_objetivo)), "error")

	var dirs: Array[String] = listado["directorios"]
	var files: Array[String] = listado["archivos"]
	if dirs.is_empty() and files.is_empty():
		return _res(true, "[color=#8fb3c9](carpeta vacía)[/color]\n", "tecleo")

	var salida: String = ""
	if formato_largo:
		for d: String in dirs:
			salida += "[color=#7ee7ff]drwxr-xr-x  medico     -  %s/[/color]\n" % _esc(d)
		for f: String in files:
			var ruta_f: String = ruta_objetivo + "/" + f
			var tam: int = str(_archivos.get(ruta_f, "")).length()
			salida += "[color=#c9d8e6]-rw-r--r--  medico  %4d  %s[/color]\n" % [tam, _esc(f)]
	else:
		var partes: Array[String] = []
		for d: String in dirs:
			partes.append("[color=#7ee7ff]%s/[/color]" % _esc(d))
		for f: String in files:
			partes.append("[color=#c9d8e6]%s[/color]" % _esc(f))
		salida = "  ".join(partes) + "\n"
	return _res(true, salida, "tecleo")


func _cmd_cd(args: Array[String]) -> Dictionary:
	var destino_raw: String = "~" if args.is_empty() else args[0]
	var destino: String = resolver_ruta(destino_raw)
	if _archivos.has(destino):
		return _res(false, "[color=#ff7b72]cd: '%s' es un archivo, no una carpeta.[/color]\n" % _esc(destino_raw), "error")
	if not _directorios.has(destino):
		return _res(false, "[color=#ff7b72]cd: no existe la carpeta '%s'.[/color]\n" % _esc(destino_raw), "error")
	ruta_actual = destino
	return _res(true, "[color=#8fb3c9]Directorio actual: %s[/color]\n" % _esc(obtener_ruta_corta()), "tecleo", false, "", false, true)


func _cmd_tree(args: Array[String]) -> Dictionary:
	var incluir_ocultos: bool = false
	var raiz: String = ruta_actual
	for arg: String in args:
		if arg == "-a":
			incluir_ocultos = true
		elif arg.begins_with("-"):
			return _res(false, "[color=#ffd166]Uso: tree [-a] [ruta][/color]\n", "error")
		else:
			raiz = resolver_ruta(arg)

	if not _directorios.has(raiz):
		return _res(false, "[color=#ff7b72]tree: carpeta no encontrada '%s'.[/color]\n" % _esc(obtener_ruta_corta(raiz)), "error")

	var lineas: Array[String] = ["[color=#7ee7ff]%s[/color]" % _esc(obtener_ruta_corta(raiz))]
	_construir_arbol(raiz, "", incluir_ocultos, lineas)
	return _res(true, "\n".join(lineas) + "\n", "tecleo")


func _construir_arbol(dir_actual: String, prefijo: String, incluir_ocultos: bool, lineas: Array[String]) -> void:
	var listado: Dictionary = listar_directorio(dir_actual, incluir_ocultos)
	var dirs: Array[String] = listado["directorios"]
	var files: Array[String] = listado["archivos"]
	var total: int = dirs.size() + files.size()
	var idx: int = 0

	for d: String in dirs:
		idx += 1
		var ultimo: bool = idx == total
		var rama: String = "└── " if ultimo else "├── "
		lineas.append("%s%s[color=#7ee7ff]%s/[/color]" % [prefijo, rama, _esc(d)])
		var sub_prefijo: String = prefijo + ("    " if ultimo else "│   ")
		_construir_arbol(dir_actual + "/" + d, sub_prefijo, incluir_ocultos, lineas)

	for f: String in files:
		idx += 1
		var ultimo_f: bool = idx == total
		var rama_f: String = "└── " if ultimo_f else "├── "
		lineas.append("%s%s[color=#c9d8e6]%s[/color]" % [prefijo, rama_f, _esc(f)])


func _cmd_cat(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#ffd166]Uso: cat <archivo>[/color]\n", "error")
	var lectura: Dictionary = leer_archivo(args[0])
	if not bool(lectura["ok"]):
		return _res(false, "[color=#ff7b72]cat: %s[/color]\n" % _esc(str(lectura["error"])), "error")
	var ruta: String = str(lectura["ruta"])
	var contenido: String = str(lectura["contenido"])
	var encabezado: String = "[color=#7ee7ff]--- %s ---[/color]\n" % _esc(obtener_ruta_corta(ruta))
	return _res(true, encabezado + "[color=#dce8f2]%s[/color]\n" % _esc(contenido), "tecleo")


func _cmd_head_tail(args: Array[String], es_head: bool) -> Dictionary:
	var nombre_cmd: String = "head" if es_head else "tail"
	if args.is_empty():
		return _res(false, "[color=#ffd166]Uso: %s [-n N] <archivo>[/color]\n" % nombre_cmd, "error")

	var cantidad: int = 5
	var ruta_arg: String = ""
	var i: int = 0
	while i < args.size():
		var a: String = args[i]
		if a == "-n":
			if i + 1 >= args.size() or not args[i + 1].is_valid_int():
				return _res(false, "[color=#ffd166]Uso: %s [-n N] <archivo>[/color]\n" % nombre_cmd, "error")
			cantidad = clampi(int(args[i + 1]), 1, 100)
			i += 2
			continue
		elif a.begins_with("-") and a.substr(1).is_valid_int():
			cantidad = clampi(int(a.substr(1)), 1, 100)
		elif ruta_arg.is_empty():
			ruta_arg = a
		i += 1

	if ruta_arg.is_empty():
		return _res(false, "[color=#ffd166]Uso: %s [-n N] <archivo>[/color]\n" % nombre_cmd, "error")

	var lectura: Dictionary = leer_archivo(ruta_arg)
	if not bool(lectura["ok"]):
		return _res(false, "[color=#ff7b72]%s: %s[/color]\n" % [nombre_cmd, _esc(str(lectura["error"]))], "error")

	var lineas: PackedStringArray = str(lectura["contenido"]).split("\n")
	var seleccion: PackedStringArray = lineas.slice(0, mini(cantidad, lineas.size())) if es_head else lineas.slice(maxi(0, lineas.size() - cantidad), lineas.size())
	return _res(true, "[color=#dce8f2]%s[/color]\n" % _esc("\n".join(seleccion)), "tecleo")


func _cmd_abrir(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#ffd166]Uso: abrir <archivo>[/color]\n", "error")
	var lectura: Dictionary = leer_archivo(args[0])
	if not bool(lectura["ok"]):
		return _res(false, "[color=#ff7b72]abrir: %s[/color]\n" % _esc(str(lectura["error"])), "error")
	var ruta: String = str(lectura["ruta"])
	return _res(true, "[color=#6ce6a8]Abriendo en visor: %s[/color]\n" % _esc(obtener_ruta_corta(ruta)), "exito", false, ruta)


func _cmd_grep(args: Array[String]) -> Dictionary:
	var ignorar_mayus: bool = false
	var posicionales: Array[String] = []
	for a: String in args:
		if a in ["-i", "-r", "-ri", "-ir"]:
			if a.contains("i"):
				ignorar_mayus = true
		elif a.begins_with("-"):
			return _res(false, "[color=#ffd166]grep: opción no soportada '%s'. Usa -i o -r.[/color]\n" % _esc(a), "error")
		else:
			posicionales.append(a)

	if posicionales.is_empty():
		return _res(false, "[color=#ffd166]Uso: grep [-i] [-r] <texto> [archivo_o_carpeta][/color]\n", "error")

	var patron: String = posicionales[0]
	var ruta_objetivo: String = ruta_actual if posicionales.size() < 2 else resolver_ruta(posicionales[1])
	var objetivos: Array[String] = []

	if _archivos.has(ruta_objetivo):
		objetivos.append(ruta_objetivo)
	elif _directorios.has(ruta_objetivo):
		for f: Variant in _archivos.keys():
			var f_str: String = str(f)
			if f_str == ruta_objetivo or f_str.begins_with(ruta_objetivo + "/"):
				objetivos.append(f_str)
		objetivos.sort()
	else:
		return _res(false, "[color=#ff7b72]grep: ruta no encontrada '%s'.[/color]\n" % _esc(obtener_ruta_corta(ruta_objetivo)), "error")

	var coincidencias: Array[String] = []
	for ruta_f: String in objetivos:
		var lineas: PackedStringArray = str(_archivos[ruta_f]).split("\n")
		for idx: int in range(lineas.size()):
			var linea: String = lineas[idx]
			var cumple: bool = linea.containsn(patron) if ignorar_mayus else linea.contains(patron)
			if cumple:
				coincidencias.append("[color=#7ee7ff]%s:%d:[/color] [color=#dce8f2]%s[/color]" % [_esc(obtener_ruta_corta(ruta_f)), idx + 1, _esc(linea)])

	if coincidencias.is_empty():
		return _res(true, "[color=#8fb3c9]Sin coincidencias para '%s'.[/color]\n" % _esc(patron), "tecleo")
	return _res(true, "\n".join(coincidencias) + "\n", "tecleo")


func _cmd_find(args: Array[String]) -> Dictionary:
	var ruta_base: String = ruta_actual
	var patron: String = "*"
	var i: int = 0
	while i < args.size():
		var a: String = args[i]
		if a == "-name":
			if i + 1 >= args.size():
				return _res(false, "[color=#ffd166]Uso: find [ruta] [-name <patrón>][/color]\n", "error")
			patron = args[i + 1]
			i += 2
			continue
		elif a.begins_with("-"):
			return _res(false, "[color=#ffd166]find: opción no soportada '%s'. Usa -name <patrón>.[/color]\n" % _esc(a), "error")
		else:
			ruta_base = resolver_ruta(a)
		i += 1

	if not _directorios.has(ruta_base):
		return _res(false, "[color=#ff7b72]find: carpeta no encontrada '%s'.[/color]\n" % _esc(obtener_ruta_corta(ruta_base)), "error")

	var resultados: Array[String] = []
	var todas_rutas: Array[String] = []
	for d: Variant in _directorios.keys():
		var ds: String = str(d)
		if ds == ruta_base or ds.begins_with(ruta_base + "/"):
			todas_rutas.append(ds)
	for f: Variant in _archivos.keys():
		var fs: String = str(f)
		if fs.begins_with(ruta_base + "/"):
			todas_rutas.append(fs)
	todas_rutas.sort()

	for r: String in todas_rutas:
		var nombre: String = r.get_file() if r != RUTA_HOME else "~"
		if patron == "*" or nombre.matchn(patron):
			var sufijo: String = "/" if _directorios.has(r) and r != RUTA_HOME else ""
			resultados.append("[color=#c9d8e6]%s%s[/color]" % [_esc(obtener_ruta_corta(r)), sufijo])

	if resultados.is_empty():
		return _res(true, "[color=#8fb3c9]Sin resultados para '%s'.[/color]\n" % _esc(patron), "tecleo")
	return _res(true, "\n".join(resultados) + "\n", "tecleo")


func _cmd_papelera() -> Dictionary:
	var listado: Dictionary = listar_directorio(RUTA_PAPELERA, true)
	var files: Array[String] = listado["archivos"]
	if files.is_empty():
		return _res(true, "[color=#8fb3c9]La papelera está vacía.[/color]\n", "tecleo")
	var lineas: Array[String] = ["[color=#ffd166]=== PAPELERA DEL SISTEMA (~/papelera) ===[/color]"]
	for f: String in files:
		var origen: String = str(_origen_papelera.get(f, RUTA_ESCRITORIO))
		lineas.append("  [color=#c9d8e6]%s[/color]  [color=#8fb3c9](origen: %s)[/color]" % [_esc(f), _esc(obtener_ruta_corta(origen))])
	lineas.append("[color=#8fb3c9]Usa 'restaurar <archivo>' para devolverlo o 'cat ~/papelera/<archivo>' para leerlo.[/color]")
	return _res(true, "\n".join(lineas) + "\n", "tecleo")


func _cmd_restaurar(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#ffd166]Uso: restaurar <archivo_en_papelera>[/color]\n", "error")
	var nombre: String = args[0].get_file()
	var ruta_en_papelera: String = RUTA_PAPELERA + "/" + nombre
	if not _archivos.has(ruta_en_papelera):
		return _res(false, "[color=#ff7b72]restaurar: '%s' no está en la papelera.[/color]\n" % _esc(nombre), "error")

	var dir_destino: String = str(_origen_papelera.get(nombre, RUTA_ESCRITORIO))
	if not _directorios.has(dir_destino):
		dir_destino = RUTA_ESCRITORIO
	var ruta_destino: String = dir_destino + "/" + nombre
	_archivos[ruta_destino] = _archivos[ruta_en_papelera]
	_archivos.erase(ruta_en_papelera)
	_origen_papelera.erase(nombre)
	return _res(
		true,
		"[color=#6ce6a8]Archivo restaurado en %s[/color]\n" % _esc(obtener_ruta_corta(ruta_destino)),
		"exito",
		false,
		"",
		false,
		true
	)


func _cmd_mv(args: Array[String]) -> Dictionary:
	if args.size() < 2:
		return _res(false, "[color=#ffd166]Uso: mv <archivo_origen> <destino>[/color]\n", "error")
	var origen: String = resolver_ruta(args[0])
	var destino_raw: String = resolver_ruta(args[1])
	if not _archivos.has(origen):
		return _res(false, "[color=#ff7b72]mv: no existe el archivo '%s'.[/color]\n" % _esc(args[0]), "error")

	var destino_final: String = destino_raw
	if _directorios.has(destino_raw):
		destino_final = destino_raw + "/" + origen.get_file()
	elif not _directorios.has(destino_raw.get_base_dir()):
		return _res(false, "[color=#ff7b72]mv: carpeta destino inexistente.[/color]\n", "error")

	if origen == destino_final:
		return _res(true, "[color=#8fb3c9]mv: origen y destino coinciden.[/color]\n", "tecleo")

	_archivos[destino_final] = _archivos[origen]
	_archivos.erase(origen)
	if destino_final.get_base_dir() == RUTA_PAPELERA:
		_origen_papelera[destino_final.get_file()] = origen.get_base_dir()
	elif origen.get_base_dir() == RUTA_PAPELERA:
		_origen_papelera.erase(origen.get_file())

	return _res(true, "[color=#6ce6a8]Movido a %s[/color]\n" % _esc(obtener_ruta_corta(destino_final)), "tecleo", false, "", false, true)


func _cmd_cp(args: Array[String]) -> Dictionary:
	if args.size() < 2:
		return _res(false, "[color=#ffd166]Uso: cp <archivo_origen> <destino>[/color]\n", "error")
	var origen: String = resolver_ruta(args[0])
	var destino_raw: String = resolver_ruta(args[1])
	if not _archivos.has(origen):
		return _res(false, "[color=#ff7b72]cp: no existe el archivo '%s'.[/color]\n" % _esc(args[0]), "error")

	var destino_final: String = destino_raw
	if _directorios.has(destino_raw):
		destino_final = destino_raw + "/" + origen.get_file()
	elif not _directorios.has(destino_raw.get_base_dir()):
		return _res(false, "[color=#ff7b72]cp: carpeta destino inexistente.[/color]\n", "error")

	_archivos[destino_final] = _archivos[origen]
	return _res(true, "[color=#6ce6a8]Copiado en %s[/color]\n" % _esc(obtener_ruta_corta(destino_final)), "tecleo", false, "", false, true)


func _cmd_rm(args: Array[String]) -> Dictionary:
	var force: bool = false
	var rutas: Array[String] = []
	for a: String in args:
		if a == "--force" or a == "--recursive" or a == "--verbose" or a == "--interactive":
			if a == "--force":
				force = true
			continue
		if a.begins_with("-") and a.length() > 1 and not a.begins_with("--"):
			if a.contains("f"):
				force = true
			continue
		rutas.append(a)
	if rutas.is_empty():
		return _res(false, "[color=#ffd166]Uso: rm [-f|-r|-rf|-v] <archivo...>[/color]\n", "error")

	var salidas: PackedStringArray = PackedStringArray()
	var protegidos: Array[String] = ["token_respaldo.b64", "lista_comandos.txt"]
	for r_raw: String in rutas:
		var objetivo: String = resolver_ruta(r_raw)
		if _directorios.has(objetivo):
			return _res(false, "[color=#ff7b72]rm: '%s' es una carpeta; esta estación clínica solo permite mover archivos a papelera.[/color]\n" % _esc(r_raw), "error")
		if not _archivos.has(objetivo):
			if force:
				continue
			return _res(false, "[color=#ff7b72]rm: no existe el archivo '%s'.[/color]\n" % _esc(r_raw), "error")
		var nombre: String = objetivo.get_file()
		if protegidos.has(nombre):
			return _res(
				false,
				"[color=#ffd166]Política de auditoría clínica: '%s' es un archivo protegido y no puede eliminarse.[/color]\n" % _esc(nombre),
				"error"
			)
		if objetivo.get_base_dir() == RUTA_PAPELERA:
			return _res(
				false,
				"[color=#ffd166]Política de auditoría clínica: los archivos en papelera no pueden eliminarse de forma permanente durante el bloqueo.[/color]\n",
				"error"
			)
		_origen_papelera[nombre] = objetivo.get_base_dir()
		_archivos[RUTA_PAPELERA + "/" + nombre] = _archivos[objetivo]
		_archivos.erase(objetivo)
		salidas.append("[color=#ffd166]Archivo enviado a ~/papelera/%s[/color]" % _esc(nombre))
	return _res(true, ("\n".join(salidas) + "\n") if not salidas.is_empty() else "", "tecleo", false, "", false, not salidas.is_empty())


func _cmd_mkdir(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#ffd166]Uso: mkdir <nombre_carpeta>[/color]\n", "error")
	var ruta_nueva: String = resolver_ruta(args[0])
	if _directorios.has(ruta_nueva) or _archivos.has(ruta_nueva):
		return _res(false, "[color=#ff7b72]mkdir: ya existe '%s'.[/color]\n" % _esc(obtener_ruta_corta(ruta_nueva)), "error")
	if not _directorios.has(ruta_nueva.get_base_dir()):
		return _res(false, "[color=#ff7b72]mkdir: carpeta padre inexistente.[/color]\n", "error")
	_directorios[ruta_nueva] = true
	return _res(true, "[color=#6ce6a8]Carpeta creada: %s[/color]\n" % _esc(obtener_ruta_corta(ruta_nueva)), "tecleo", false, "", false, true)


func _cmd_touch(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#ffd166]Uso: touch <archivo>[/color]\n", "error")
	var ruta_nueva: String = resolver_ruta(args[0])
	if _directorios.has(ruta_nueva):
		return _res(false, "[color=#ff7b72]touch: '%s' es una carpeta.[/color]\n" % _esc(obtener_ruta_corta(ruta_nueva)), "error")
	if not _directorios.has(ruta_nueva.get_base_dir()):
		return _res(false, "[color=#ff7b72]touch: carpeta destino inexistente.[/color]\n", "error")
	if not _archivos.has(ruta_nueva):
		_archivos[ruta_nueva] = ""
	return _res(true, "[color=#6ce6a8]Archivo registrado: %s[/color]\n" % _esc(obtener_ruta_corta(ruta_nueva)), "tecleo", false, "", false, true)


func _cmd_base64(args: Array[String]) -> Dictionary:
	var modo_decodificar: bool = false
	var entrada: String = ""
	for a: String in args:
		if a in ["-d", "--decode"]:
			modo_decodificar = true
		elif a.begins_with("-"):
			return _res(false, "[color=#ffd166]Uso: base64 -d <texto_o_archivo>[/color]\n", "error")
		else:
			entrada = a

	if not modo_decodificar or entrada.is_empty():
		return _res(false, "[color=#ffd166]Uso: base64 -d <texto_o_archivo>[/color]\n", "error")
	return _ejecutar_decodificacion_b64(entrada)


func _cmd_decodificar(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#ffd166]Uso: decodificar [--b64|--rot13] <texto_o_archivo>[/color]\n", "error")
	var metodo: String = "b64"
	var entrada: String = ""
	for a: String in args:
		if a == "--b64":
			metodo = "b64"
		elif a == "--rot13":
			metodo = "rot13"
		elif a.begins_with("-"):
			return _res(false, "[color=#ffd166]Uso: decodificar [--b64|--rot13] <texto_o_archivo>[/color]\n", "error")
		else:
			entrada = a
	if entrada.is_empty():
		return _res(false, "[color=#ffd166]Falta el texto o archivo a decodificar.[/color]\n", "error")
	if metodo == "rot13":
		return _cmd_rot13([entrada])
	return _ejecutar_decodificacion_b64(entrada)


func _cmd_rot13(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#ffd166]Uso: rot13 <texto_o_archivo>[/color]\n", "error")
	var payload: String = _extraer_payload(args[0])
	var decodificado: String = _aplicar_rot13(payload)
	return _res(true, "[color=#6ce6a8]Resultado ROT13:[/color] [color=#ffffff][b]%s[/b][/color]\n" % _esc(decodificado), "exito")


func _ejecutar_decodificacion_b64(objetivo: String) -> Dictionary:
	var ruta_candidata: String = resolver_ruta(objetivo)
	if not _archivos.has(ruta_candidata) and (objetivo.ends_with(".b64") or objetivo.ends_with(".txt") or objetivo.contains("/")):
		return _res(false, "[color=#ff7b72]base64: no se encontró el archivo '%s' en la carpeta actual.[/color]\n" % _esc(objetivo), "error")
	var payload: String = _extraer_payload(objetivo)
	var resultado: Dictionary = _decodificar_base64_seguro(payload)
	if not bool(resultado["ok"]):
		return _res(false, "[color=#ff7b72]Error Base64: %s[/color]\n" % _esc(str(resultado["error"])), "error")
	var texto_claro: String = str(resultado["texto"])
	return _res(
		true,
		"[color=#6ce6a8]Resultado Base64:[/color] [color=#ffffff][b]%s[/b][/color]\n[color=#8fb3c9]Si es el token de recuperación, ejecútalo con: validar %s[/color]\n" % [_esc(texto_claro), _esc(texto_claro)],
		"exito"
	)


func _cmd_validar(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#ffd166]Uso: validar <token_recuperacion>[/color]\n", "error")
	var intento: String = args[0].strip_edges()
	if intento == TOKEN_BASE64:
		return _res(
			false,
			"[color=#ffd166]Ese valor sigue codificado en Base64.[/color] Decodifícalo primero con [color=#7ee7ff]base64 -d %s[/color].\n" % _esc(intento),
			"error"
		)
	if intento.to_upper() == TOKEN_ESPERADO:
		sistema_desbloqueado = true
		return _res(
			true,
			"[color=#6ce6a8][b]TOKEN ACEPTADO:[/b] Estación Clínica 04 desbloqueada y sesión phishing contenida.[/color]\n",
			"exito",
			false,
			"",
			true
		)
	return _res(
		false,
		"[color=#ff7b72]Token incorrecto ('%s').[/color] Revisa correo, registros y papelera.\n" % _esc(intento),
		"error"
	)


func _extraer_payload_texto(contenido: String) -> String:
	for linea: String in contenido.split("\n"):
		var limpia: String = linea.strip_edges()
		if limpia.is_empty() or limpia.begins_with("#"):
			continue
		if limpia.begins_with("TOKEN_CODIFICADO=") or limpia.begins_with("TOKEN_CIFRADO="):
			return limpia.get_slice("=", 1).strip_edges()
		return limpia
	return ""


func _extraer_payload(entrada: String) -> String:
	var ruta: String = resolver_ruta(entrada)
	if _archivos.has(ruta):
		return _extraer_payload_texto(str(_archivos[ruta]))
	var bruto: String = entrada.strip_edges()
	if bruto.begins_with("TOKEN_CODIFICADO=") or bruto.begins_with("TOKEN_CIFRADO="):
		return bruto.get_slice("=", 1).strip_edges()
	return bruto


func _decodificar_base64_seguro(cadena: String) -> Dictionary:
	var limpia: String = cadena.strip_edges().replace(" ", "").replace("\n", "")
	if limpia.is_empty():
		return {"ok": false, "texto": "", "error": "cadena vacía."}
	while limpia.length() % 4 != 0:
		limpia += "="
	var cuerpo: String = limpia.trim_suffix("=")
	if limpia.length() - cuerpo.length() > 2 or cuerpo.is_empty():
		return {"ok": false, "texto": "", "error": "formato Base64 inválido."}
	for idx: int in range(cuerpo.length()):
		if not B64_CHARS.contains(cuerpo[idx]):
			return {"ok": false, "texto": "", "error": "contiene caracteres fuera del alfabeto Base64."}

	var bytes: PackedByteArray = Marshalls.base64_to_raw(limpia)
	if bytes.is_empty():
		return {"ok": false, "texto": "", "error": "no se pudo decodificar la cadena."}
	var texto: String = bytes.get_string_from_utf8()
	if texto.is_empty():
		return {"ok": false, "texto": "", "error": "los bytes resultantes no son texto UTF-8 válido."}
	return {"ok": true, "texto": texto, "error": ""}


func _aplicar_rot13(texto: String) -> String:
	var resultado: String = ""
	for idx: int in range(texto.length()):
		var code: int = texto.unicode_at(idx)
		if code >= 65 and code <= 90:
			resultado += String.chr(((code - 65 + 13) % 26) + 65)
		elif code >= 97 and code <= 122:
			resultado += String.chr(((code - 97 + 13) % 26) + 97)
		else:
			resultado += texto[idx]
	return resultado


func _normalizar_ruta(ruta: String) -> String:
	var segmentos: Array[String] = []
	for parte: String in ruta.split("/", false):
		if parte == "." or parte.is_empty():
			continue
		if parte == "..":
			if segmentos.size() > 2:
				segmentos.pop_back()
			continue
		segmentos.append(parte)
	var unida: String = "/" + "/".join(segmentos)
	if unida == "/" or not unida.begins_with(RUTA_HOME):
		return RUTA_HOME
	return unida


func _tokenizar(linea: String) -> Array[String]:
	var resultado: Array[String] = []
	var actual: String = ""
	var en_comillas: String = ""
	for idx: int in range(linea.length()):
		var ch: String = linea[idx]
		if en_comillas.is_empty():
			if ch == "\"" or ch == "'":
				en_comillas = ch
			elif ch == " " or ch == "\t":
				if not actual.is_empty():
					resultado.append(actual)
					actual = ""
			else:
				actual += ch
		else:
			if ch == en_comillas:
				en_comillas = ""
			else:
				actual += ch
	if not actual.is_empty():
		resultado.append(actual)
	return resultado


func _res(
	ok: bool,
	salida: String,
	audio: String,
	limpiar: bool = false,
	abrir_archivo: String = "",
	token_valido: bool = false,
	fs_cambiado: bool = false
) -> Dictionary:
	return {
		"ok": ok,
		"salida": salida,
		"audio": audio,
		"limpiar": limpiar,
		"abrir_archivo": abrir_archivo,
		"token_valido": token_valido,
		"fs_cambiado": fs_cambiado,
	}


func _esc(texto: String) -> String:
	return texto.replace("[", "[lb]")


func _contenido_lista_comandos() -> String:
	return """MED-OS 4.2 :: GUÍA RÁPIDA DE COMANDOS (HOSPITAL SAN LUCAS)
================================================================

1. NAVEGACIÓN Y LISTADO
   pwd                     Muestra la ruta actual
   ls [-a] [-l] [ruta]     Lista carpetas y archivos (-a muestra ocultos)
   cd <carpeta>            Cambia de carpeta (cd .. sube, cd ~ vuelve a inicio)
   tree [-a] [ruta]        Muestra el árbol compacto de carpetas

2. LECTURA Y BÚSQUEDA
   cat <archivo>           Muestra el contenido completo en terminal
   head [-n N] <archivo>   Muestra las primeras N líneas
   tail [-n N] <archivo>   Muestra las últimas N líneas
   abrir <archivo>         Abre el archivo en el visor gráfico
   grep [-i] [-r] <txt> [ruta]   Busca texto dentro de archivos
   find [ruta] [-name <patrón>]  Busca por nombre (ej. find -name *.b64)

3. PAPELERA Y ARCHIVOS
   papelera                Lista los archivos enviados a ~/papelera
   restaurar <archivo>     Devuelve un archivo desde ~/papelera a su origen
   mv <origen> <destino>   Mueve o renombra archivos
   cp <origen> <destino>   Copia un archivo
   rm <archivo>            Envía un archivo a ~/papelera
   mkdir <carpeta>         Crea una carpeta nueva
   touch <archivo>         Crea un archivo vacío

4. DECODIFICACIÓN Y DESBLOQUEO
   base64 -d <texto_o_archivo>   Decodifica texto o archivo Base64
   decodificar <texto_o_archivo> Alias de decodificación (--b64 / --rot13)
   rot13 <texto_o_archivo>       Decodifica texto con desplazamiento ROT13
   validar <token>               Valida el token para desbloquear el equipo
"""


func _contenido_aviso_bloqueo() -> String:
	return """[ALERTA MED-OS :: ESTACIÓN CLÍNICA 04 BLOQUEADA]
Centro:   Hospital San Lucas — Área de UCI
Estado:   Bloqueo preventivo tras ejecución de adjunto sospechoso.

Qué ocurrió:
Se abrió un correo fraudulento en ~/correo/ y un script local desplazó
los respaldos de acceso hacia la papelera antes de cerrar la sesión.

Qué debes hacer:
1. Inspecciona ~/correo/, ~/registros/ (incluidos archivos ocultos) y ~/papelera/.
2. Recupera y decodifica el token de respaldo de emergencia.
3. Valídalo con el comando 'validar <TOKEN>' o desde el panel superior derecho.
"""


func _contenido_factura_phishing() -> String:
	return """De: facturacion@proveed0r-medico.net
Para: turno.uci@sanlucas.med
Asunto: URGENTE - Factura vencida #88412 (Abrir adjunto)
Adjunto: factura_urgente.pdf.sh  [EJECUTADO]

Estimado personal médico:
Su suministro de bombas de infusión será suspendido hoy si no valida
el comprobante adjunto antes de las 14:00.

[REGISTRO DEL ADJUNTO]
El archivo 'factura_urgente.pdf.sh' no era un PDF: intentó bloquear el
escritorio y movió archivos *.b64 del sistema hacia ~/papelera/.
"""


func _contenido_nota_soporte() -> String:
	return """NOTA INTERNA - SOPORTE TI HOSPITAL SAN LUCAS
--------------------------------------------
Equipo: Estación Clínica 04

Antes de activar la política de bloqueo, dejamos guardado un respaldo
de emergencia del token de desbloqueo en formato Base64.

Revisa la carpeta ~/registros/ (puede haber archivos ocultos con punto)
y verifica qué movió el adjunto hacia ~/papelera/.
"""


func _contenido_red_clinica() -> String:
	return """[14:02:11] AUTH_LOCAL usuario=medico sesion=est04-uci estado=OK
[14:05:44] MAIL_OPEN archivo=/home/medico/correo/factura_proveedor.eml
[14:05:49] SCRIPT_WARN ejecutado=factura_urgente.pdf.sh origen=adjunto_phishing
[14:05:50] FS_MOVE origen=/home/medico/registros/token_respaldo.b64 destino=/home/medico/papelera/token_respaldo.b64
[14:05:52] LOCK_POLICY estacion_bloqueada=true motivo=actividad_phishing_local
[14:05:53] AUDIT_NOTE detalle completo registrado en /home/medico/registros/.sesion_auditoria.log (usa ls -a)
"""


func _contenido_sesion_auditoria() -> String:
	return """[AUDITORÍA INTERNA MED-OS // ARCHIVO OCULTO]
Respaldo desplazado: token_respaldo.b64 -> /home/medico/papelera/token_respaldo.b64
Formato de codificación: Base64 estándar (no ROT13).

Procedimiento recomendado:
1. Puedes leerlo directo en ~/papelera/ o restaurarlo con: restaurar token_respaldo.b64
2. Decodifica su contenido con: base64 -d ~/papelera/token_respaldo.b64 (o pasando la cadena)
3. Ingresa el token obtenido en: validar <TOKEN>
"""


func _contenido_borrador_turnos() -> String:
	return """BORRADOR DE GUARDIA - ENFERMERÍA UCI (ARCHIVO DESCARTADO)
- Turno Mañana: Enf. C. Morales / Enf. R. Díaz
- Turno Tarde:  Enf. L. Herrera / Enf. M. Paz
(Archivo antiguo enviado a papelera sin relación con el bloqueo).
"""


func _contenido_token_respaldo() -> String:
	return """# RESPALDO DE EMERGENCIA - HOSPITAL SAN LUCAS (ESTACIÓN 04)
# CODIFICACIÓN: BASE64
TOKEN_CODIFICADO=U0wtVUNJLTQ4MjktT0s=
"""
