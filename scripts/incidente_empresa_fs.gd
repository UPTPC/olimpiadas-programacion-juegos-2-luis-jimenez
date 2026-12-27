class_name IncidenteEmpresaFS
extends RefCounted

const RUTA_HOME: String = "/home/analista"
const RUTA_ESCRITORIO: String = "/home/analista/escritorio"
const RUTA_FINANZAS: String = "/home/analista/finanzas"
const RUTA_ADMINISTRACION: String = "/home/analista/administracion"
const RUTA_RESPALDOS: String = "/home/analista/respaldos"
const RUTA_CORREO: String = "/home/analista/correo_interno"
const RUTA_PAPELERA: String = "/home/analista/papelera"
const RUTA_CUARENTENA: String = "/home/analista/cuarentena"
const RUTA_GUIA_COMANDOS: String = "/home/analista/escritorio/guia_comandos.txt"
const RUTA_PROTOCOLO: String = "/home/analista/escritorio/protocolo_respuesta.txt"
const RUTA_BALANCE: String = "/home/analista/finanzas/balance_q4_oficial.csv"
const NOMBRE_PAQUETE_FUGA: String = "paquete_exfiltracion.tar.enc"

var ruta_actual: String = RUTA_HOME
var incidente_resuelto: bool = false

var _directorios: Dictionary = {}
var _archivos: Dictionary = {}
var _origen_papelera: Dictionary = {}
var _hash_balance_oficial: String = ""
var _hash_balance_preliminar: String = ""
var _hash_paquete_fuga: String = ""
var _archivos_protegidos: Array[String] = [
	"balance_q4_oficial.csv.bak",
	"hashes_oficiales.sha256",
	"guia_comandos.txt"
]
var _shell: ShellLinux = null
var _autocompletado: AutocompletadoTerminal = AutocompletadoTerminal.new()
var _ev_abrir_archivo: String = ""
var _ev_incidente_resuelto: bool = false
var _ev_audio: String = ""
var _ev_fs_cambiado: bool = false
const COMANDOS_AUTOCOMPLETADO: Array[String] = [
	"help", "ayuda", "clear", "limpiar", "pwd", "whoami", "id", "hostname", "uname", "date", "env", "history",
	"ls", "cd", "tree", "cat", "head", "tail", "abrir", "open", "grep", "find", "echo", "awk", "cut", "sort", "uniq", "wc",
	"sha256sum", "md5sum", "diff", "papelera", "trash", "restaurar", "mv", "cp", "rm", "purgar", "aislar",
	"mkdir", "touch", "verificar_integridad", "verificar", "estado",
]


func _init() -> void:
	reiniciar()


func reiniciar() -> void:
	ruta_actual = RUTA_HOME
	incidente_resuelto = false
	_directorios = {
		RUTA_HOME: true,
		RUTA_ESCRITORIO: true,
		RUTA_FINANZAS: true,
		RUTA_ADMINISTRACION: true,
		RUTA_RESPALDOS: true,
		RUTA_CORREO: true,
		RUTA_PAPELERA: true,
	}
	_origen_papelera = {
		"balance_q4_oficial.csv.bak": RUTA_RESPALDOS,
		"borrador_acta_directorio.txt": RUTA_ADMINISTRACION,
		"export_prueba_2025.tmp": RUTA_FINANZAS,
	}

	var balance_integro: String = _contenido_balance_oficial_integro()
	var balance_preliminar: String = _contenido_balance_preliminar()
	var nomina: String = _contenido_nomina_enero()
	var presupuesto: String = _contenido_presupuesto_ti()
	var proveedores: String = _contenido_proveedores_nacionales()

	_hash_balance_oficial = balance_integro.sha256_text()
	_hash_balance_preliminar = balance_preliminar.sha256_text()
	_hash_paquete_fuga = _contenido_paquete_fuga().sha256_text()

	_archivos = {
		RUTA_GUIA_COMANDOS: _contenido_guia_comandos(),
		RUTA_PROTOCOLO: _contenido_protocolo_respuesta(),
		RUTA_CORREO + "/alerta_dlp_1845.eml": _contenido_alerta_dlp(),
		RUTA_CORREO + "/memo_cierre_q4.txt": _contenido_memo_cierre(),
		RUTA_CORREO + "/re_exportacion_urgente.eml": _contenido_correo_sospechoso(),
		RUTA_CORREO + "/boletin_rrhh_auditoria.txt": _contenido_boletin_rrhh(),
		RUTA_BALANCE: _contenido_balance_alterado(),
		RUTA_FINANZAS + "/nomina_enero.csv": nomina,
		RUTA_FINANZAS + "/presupuesto_ti_2026.csv": presupuesto,
		RUTA_FINANZAS + "/proveedores_nacionales.csv": proveedores,
		RUTA_FINANZAS + "/" + NOMBRE_PAQUETE_FUGA: _contenido_paquete_fuga(),
		RUTA_ADMINISTRACION + "/registro_accesos.log": _contenido_registro_accesos(),
		RUTA_ADMINISTRACION + "/inventario_estaciones.txt": _contenido_inventario_estaciones(),
		RUTA_ADMINISTRACION + "/politica_integridad.txt": _contenido_politica_integridad(),
		RUTA_ADMINISTRACION + "/.auditoria_respaldos.log": _contenido_auditoria_oculta(),
		RUTA_RESPALDOS + "/hashes_oficiales.sha256": _contenido_hashes_oficiales(
			_hash_balance_oficial,
			nomina.sha256_text(),
			presupuesto.sha256_text(),
			proveedores.sha256_text()
		),
		RUTA_RESPALDOS + "/balance_q4_preliminar.csv": balance_preliminar,
		RUTA_RESPALDOS + "/nomina_enero.csv.bak": nomina,
		RUTA_RESPALDOS + "/presupuesto_ti_2026.csv.bak": presupuesto,
		RUTA_PAPELERA + "/balance_q4_oficial.csv.bak": balance_integro,
		RUTA_PAPELERA + "/borrador_acta_directorio.txt": _contenido_borrador_acta(),
		RUTA_PAPELERA + "/export_prueba_2025.tmp": _contenido_export_prueba(),
	}
	_shell = ShellLinux.new("analista", "andina-fin12", RUTA_HOME)
	_shell.comandos_extra_handler = Callable(self, "_manejar_comando_extra_shell")
	_sincronizar_hacia_shell()
	_autocompletado.reiniciar_estado()


func _mapa_protegidos_shell() -> Dictionary:
	var m: Dictionary = {}
	for k: Variant in _archivos.keys():
		var rk: String = str(k)
		if _archivos_protegidos.has(rk.get_file()):
			m[rk] = true
	return m


func _sincronizar_hacia_shell() -> void:
	if _shell == null:
		return
	var dirs_arr: Array[String] = []
	for d: Variant in _directorios.keys():
		dirs_arr.append(str(d))
	_shell.reiniciar_vfs_aislado(dirs_arr, _archivos, "analista", "andina-fin12", RUTA_HOME, _mapa_protegidos_shell())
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


func obtener_estado_objetivos() -> Dictionary:
	var hash_actual: String = str(_archivos.get(RUTA_BALANCE, "")).sha256_text() if _archivos.has(RUTA_BALANCE) else ""
	var integridad_restaurada: bool = _archivos.has(RUTA_BALANCE) and hash_actual == _hash_balance_oficial
	var es_preliminar_erroneo: bool = _archivos.has(RUTA_BALANCE) and hash_actual == _hash_balance_preliminar

	var ubicaciones_fuga: Array[String] = []
	for ruta_v: Variant in _archivos.keys():
		var ruta_s: String = str(ruta_v)
		var cont_s: String = str(_archivos[ruta_v])
		var es_mismo_nombre: bool = ruta_s.get_file() == NOMBRE_PAQUETE_FUGA
		var es_mismo_hash: bool = not _hash_paquete_fuga.is_empty() and cont_s.sha256_text() == _hash_paquete_fuga
		if es_mismo_nombre or es_mismo_hash:
			ubicaciones_fuga.append(ruta_s)

	var fuga_en_papelera: bool = false
	var fuga_activa: bool = false
	for u: String in ubicaciones_fuga:
		if u.get_base_dir() == RUTA_PAPELERA:
			fuga_en_papelera = true
		elif u.get_base_dir() != RUTA_CUARENTENA:
			fuga_activa = true

	var fuga_neutralizada: bool = not fuga_activa and not fuga_en_papelera
	var resuelto: bool = integridad_restaurada and fuga_neutralizada
	return {
		"integridad_restaurada": integridad_restaurada,
		"es_preliminar_erroneo": es_preliminar_erroneo,
		"fuga_neutralizada": fuga_neutralizada,
		"fuga_en_papelera": fuga_en_papelera,
		"resuelto": resuelto,
	}


func _convertir_res_a_shell(res: Dictionary) -> Dictionary:
	var ok_r: bool = bool(res.get("ok", false))
	var sal: String = str(res.get("salida", ""))
	if bool(res.get("incidente_resuelto", false)):
		_ev_incidente_resuelto = true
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
	}


func _manejar_comando_extra_shell(cmd: String, args: Array[String], _stdin: String, _viene_de_pipe: bool, _es_sudo: bool) -> Dictionary:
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
		"purgar":
			_sincronizar_desde_shell()
			var r_purg: Dictionary = _cmd_purgar(args)
			_sincronizar_hacia_shell()
			return _convertir_res_a_shell(r_purg)
		"aislar", "cuarentena":
			_sincronizar_desde_shell()
			var r_ais: Dictionary = _cmd_aislar(args)
			_sincronizar_hacia_shell()
			return _convertir_res_a_shell(r_ais)
		"verificar_integridad", "verificar", "estado":
			_sincronizar_desde_shell()
			return _convertir_res_a_shell(_cmd_verificar_integridad())
		"validar", "desbloquear", "rot13", "decodificar", "desencriptar":
			return _convertir_res_a_shell(_res(
				false,
				"[color=#ffd166]andina-os: este incidente no utiliza tokens ni decodificación manual.[/color] Verifica integridad con [color=#92a8ff]sha256sum[/color], [color=#92a8ff]diff[/color], [color=#92a8ff]restaurar[/color], [color=#92a8ff]cp[/color], [color=#92a8ff]purgar[/color]/[color=#92a8ff]aislar[/color] y [color=#92a8ff]verificar_integridad[/color].\n",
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
	_ev_incidente_resuelto = false
	_ev_audio = ""
	_ev_fs_cambiado = false
	var cwd_prev: String = _shell.cwd
	var cant_prev: int = _shell._nodos.size()
	var bal_prev: String = str(_archivos.get(RUTA_BALANCE, ""))

	var r_sh: Dictionary = _shell.ejecutar_linea(limpia)
	_sincronizar_desde_shell()

	var est_obj: Dictionary = obtener_estado_objetivos()
	if bool(est_obj.get("resuelto", false)):
		incidente_resuelto = true
		_ev_incidente_resuelto = true

	var fs_cambio: bool = _ev_fs_cambiado or (_shell.cwd != cwd_prev) or (_shell._nodos.size() != cant_prev) or (str(_archivos.get(RUTA_BALANCE, "")) != bal_prev)
	var ok_r: bool = bool(r_sh.get("ok", false))
	var out_s: String = str(r_sh.get("stdout", ""))
	var err_s: String = str(r_sh.get("stderr", ""))
	var texto_final: String = ""
	if not out_s.is_empty():
		texto_final += out_s if out_s.contains("[color=") else ("[color=#dce4f4]%s[/color]" % _esc(out_s))
	if not err_s.is_empty():
		texto_final += err_s if err_s.contains("[color=") else ("[color=#f57375]%s[/color]" % _esc(err_s))
	var audio_final: String = _ev_audio if not _ev_audio.is_empty() else ("exito" if _ev_incidente_resuelto else ("tecleo" if ok_r else "error"))
	return _res(
		ok_r,
		texto_final,
		audio_final,
		bool(r_sh.get("clear", false)),
		_ev_abrir_archivo,
		_ev_incidente_resuelto,
		fs_cambio
	)


func _cmd_help() -> Dictionary:
	var texto: String = """[color=#92a8ff]=== COMANDOS DISPONIBLES (ANDINA-OS 7.4) ===[/color]
[color=#dce4f4]  Navegación:  pwd | ls [-a] [-l] [ruta] | cd <carpeta> | tree [-a]
  Lectura:     cat <archivo> | head [-n N] <archivo> | tail [-n N] <archivo> | abrir <archivo>
  Auditoría:   grep [-i] [-r] <texto> [ruta] | find [ruta] [-name <patrón>] | sha256sum <ruta> | diff <a1> <a2>
  Archivos:    papelera | restaurar <archivo> | cp <orig> <dest> | mv <orig> <dest>
  Contención:  rm [-f] <archivo> | purgar <archivo> | aislar <archivo> | mkdir <dir> | touch <arch>
  Objetivo:    verificar_integridad[/color]
"""
	return _res(true, texto, "tecleo")


func _cmd_uname(args: Array[String]) -> Dictionary:
	if args.size() == 1 and args[0] == "-a":
		return _res(true, "[color=#dce4f4]ANDINA-OS fin-12 7.4.2-corp #1 SMP x86_64 GNU/Linux[/color]\n", "tecleo")
	if not args.is_empty():
		return _res(false, "[color=#ffd166]Uso: uname [-a][/color]\n", "error")
	return _res(true, "[color=#dce4f4]ANDINA-OS[/color]\n", "tecleo")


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
		var linea: String = "-rw-r-----  analista  %4d  %s" % [str(_archivos[ruta_objetivo]).length(), _esc(nombre_unico)] if formato_largo else _esc(nombre_unico)
		return _res(true, "[color=#dce4f4]%s[/color]\n" % linea, "tecleo")

	var listado: Dictionary = listar_directorio(ruta_objetivo, incluir_ocultos)
	if not bool(listado.get("ok", false)):
		return _res(false, "[color=#f57375]ls: no se encuentra '%s'.[/color]\n" % _esc(obtener_ruta_corta(ruta_objetivo)), "error")

	var dirs: Array[String] = listado["directorios"]
	var files: Array[String] = listado["archivos"]
	if dirs.is_empty() and files.is_empty():
		return _res(true, "[color=#8c98b5](carpeta vacía)[/color]\n", "tecleo")

	var salida: String = ""
	if formato_largo:
		for d: String in dirs:
			salida += "[color=#92a8ff]drwxr-x---  analista     -  %s/[/color]\n" % _esc(d)
		for f: String in files:
			var ruta_f: String = ruta_objetivo + "/" + f
			var tam: int = str(_archivos.get(ruta_f, "")).length()
			salida += "[color=#dce4f4]-rw-r-----  analista  %4d  %s[/color]\n" % [tam, _esc(f)]
	else:
		var partes: Array[String] = []
		for d: String in dirs:
			partes.append("[color=#92a8ff]%s/[/color]" % _esc(d))
		for f: String in files:
			partes.append("[color=#dce4f4]%s[/color]" % _esc(f))
		salida = "  ".join(partes) + "\n"
	return _res(true, salida, "tecleo")


func _cmd_cd(args: Array[String]) -> Dictionary:
	var destino_raw: String = "~" if args.is_empty() else args[0]
	var destino: String = resolver_ruta(destino_raw)
	if _archivos.has(destino):
		return _res(false, "[color=#f57375]cd: '%s' es un archivo, no una carpeta.[/color]\n" % _esc(destino_raw), "error")
	if not _directorios.has(destino):
		return _res(false, "[color=#f57375]cd: no existe la carpeta '%s'.[/color]\n" % _esc(destino_raw), "error")
	ruta_actual = destino
	return _res(true, "[color=#8c98b5]Directorio actual: %s[/color]\n" % _esc(obtener_ruta_corta()), "tecleo", false, "", false, true)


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
		return _res(false, "[color=#f57375]tree: carpeta no encontrada '%s'.[/color]\n" % _esc(obtener_ruta_corta(raiz)), "error")

	var lineas: Array[String] = ["[color=#92a8ff]%s[/color]" % _esc(obtener_ruta_corta(raiz))]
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
		lineas.append("%s%s[color=#92a8ff]%s/[/color]" % [prefijo, rama, _esc(d)])
		_construir_arbol(dir_actual + "/" + d, prefijo + ("    " if ultimo else "│   "), incluir_ocultos, lineas)

	for f: String in files:
		idx += 1
		var ultimo_f: bool = idx == total
		var rama_f: String = "└── " if ultimo_f else "├── "
		lineas.append("%s%s[color=#dce4f4]%s[/color]" % [prefijo, rama_f, _esc(f)])


func _cmd_cat(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#ffd166]Uso: cat <archivo>[/color]\n", "error")
	var lectura: Dictionary = leer_archivo(args[0])
	if not bool(lectura["ok"]):
		return _res(false, "[color=#f57375]cat: %s[/color]\n" % _esc(str(lectura["error"])), "error")
	var ruta: String = str(lectura["ruta"])
	var contenido: String = str(lectura["contenido"])
	return _res(true, "[color=#92a8ff]--- %s ---[/color]\n[color=#dce4f4]%s[/color]\n" % [_esc(obtener_ruta_corta(ruta)), _esc(contenido)], "tecleo")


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
		return _res(false, "[color=#f57375]%s: %s[/color]\n" % [nombre_cmd, _esc(str(lectura["error"]))], "error")

	var lineas: PackedStringArray = str(lectura["contenido"]).split("\n")
	var seleccion: PackedStringArray = lineas.slice(0, mini(cantidad, lineas.size())) if es_head else lineas.slice(maxi(0, lineas.size() - cantidad), lineas.size())
	return _res(true, "[color=#dce4f4]%s[/color]\n" % _esc("\n".join(seleccion)), "tecleo")


func _cmd_abrir(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#ffd166]Uso: abrir <archivo>[/color]\n", "error")
	var lectura: Dictionary = leer_archivo(args[0])
	if not bool(lectura["ok"]):
		return _res(false, "[color=#f57375]abrir: %s[/color]\n" % _esc(str(lectura["error"])), "error")
	var ruta: String = str(lectura["ruta"])
	return _res(true, "[color=#38d694]Abriendo en visor: %s[/color]\n" % _esc(obtener_ruta_corta(ruta)), "exito", false, ruta)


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
			if f_str.begins_with(ruta_objetivo + "/"):
				objetivos.append(f_str)
		objetivos.sort()
	else:
		return _res(false, "[color=#f57375]grep: ruta no encontrada '%s'.[/color]\n" % _esc(obtener_ruta_corta(ruta_objetivo)), "error")

	var coincidencias: Array[String] = []
	for ruta_f: String in objetivos:
		var lineas: PackedStringArray = str(_archivos[ruta_f]).split("\n")
		for idx: int in range(lineas.size()):
			var linea: String = lineas[idx]
			var cumple: bool = linea.containsn(patron) if ignorar_mayus else linea.contains(patron)
			if cumple:
				coincidencias.append("[color=#92a8ff]%s:%d:[/color] [color=#dce4f4]%s[/color]" % [_esc(obtener_ruta_corta(ruta_f)), idx + 1, _esc(linea)])

	if coincidencias.is_empty():
		return _res(true, "[color=#8c98b5]Sin coincidencias para '%s'.[/color]\n" % _esc(patron), "tecleo")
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
		return _res(false, "[color=#f57375]find: carpeta no encontrada '%s'.[/color]\n" % _esc(obtener_ruta_corta(ruta_base)), "error")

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

	var resultados: Array[String] = []
	for r: String in todas_rutas:
		var nombre: String = r.get_file() if r != RUTA_HOME else "~"
		if patron == "*" or nombre.matchn(patron):
			var sufijo: String = "/" if _directorios.has(r) and r != RUTA_HOME else ""
			resultados.append("[color=#dce4f4]%s%s[/color]" % [_esc(obtener_ruta_corta(r)), sufijo])

	if resultados.is_empty():
		return _res(true, "[color=#8c98b5]Sin resultados para '%s'.[/color]\n" % _esc(patron), "tecleo")
	return _res(true, "\n".join(resultados) + "\n", "tecleo")


func _cmd_sha256sum(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#ffd166]Uso: sha256sum <archivo_o_carpeta>[/color]\n", "error")
	var objetivos: Array[String] = []
	for arg: String in args:
		var ruta: String = resolver_ruta(arg)
		if _archivos.has(ruta):
			objetivos.append(ruta)
		elif _directorios.has(ruta):
			var listado: Dictionary = listar_directorio(ruta, true)
			for f: String in listado["archivos"]:
				objetivos.append(ruta + "/" + f)
		else:
			return _res(false, "[color=#f57375]sha256sum: no existe '%s'.[/color]\n" % _esc(arg), "error")

	if objetivos.is_empty():
		return _res(true, "[color=#8c98b5]No hay archivos que calcular en la ruta indicada.[/color]\n", "tecleo")

	var lineas: Array[String] = []
	for r: String in objetivos:
		var hash_hex: String = str(_archivos[r]).sha256_text()
		lineas.append("[color=#92a8ff]%s[/color]  [color=#dce4f4]%s[/color]" % [hash_hex, _esc(obtener_ruta_corta(r))])
	return _res(true, "\n".join(lineas) + "\n", "tecleo")


func _cmd_diff(args: Array[String]) -> Dictionary:
	if args.size() < 2:
		return _res(false, "[color=#ffd166]Uso: diff <archivo1> <archivo2>[/color]\n", "error")
	var lec1: Dictionary = leer_archivo(args[0])
	if not bool(lec1["ok"]):
		return _res(false, "[color=#f57375]diff: %s[/color]\n" % _esc(str(lec1["error"])), "error")
	var lec2: Dictionary = leer_archivo(args[1])
	if not bool(lec2["ok"]):
		return _res(false, "[color=#f57375]diff: %s[/color]\n" % _esc(str(lec2["error"])), "error")

	var l1: PackedStringArray = str(lec1["contenido"]).split("\n")
	var l2: PackedStringArray = str(lec2["contenido"]).split("\n")
	var max_n: int = maxi(l1.size(), l2.size())
	var cambios: Array[String] = []
	for idx: int in range(max_n):
		var a: String = l1[idx] if idx < l1.size() else ""
		var b: String = l2[idx] if idx < l2.size() else ""
		if a != b:
			if idx < l1.size():
				cambios.append("[color=#f57375]- [L%d] %s[/color]" % [idx + 1, _esc(a)])
			if idx < l2.size():
				cambios.append("[color=#38d694]+ [L%d] %s[/color]" % [idx + 1, _esc(b)])

	if cambios.is_empty():
		return _res(true, "[color=#38d694]Los archivos son idénticos.[/color]\n", "tecleo")
	var cabecera: String = "[color=#92a8ff]Comparación %s vs %s:[/color]\n" % [_esc(obtener_ruta_corta(str(lec1["ruta"]))), _esc(obtener_ruta_corta(str(lec2["ruta"])))]
	return _res(true, cabecera + "\n".join(cambios) + "\n", "tecleo")


func _cmd_papelera() -> Dictionary:
	var listado: Dictionary = listar_directorio(RUTA_PAPELERA, true)
	var files: Array[String] = listado["archivos"]
	if files.is_empty():
		return _res(true, "[color=#8c98b5]La papelera está vacía.[/color]\n", "tecleo")
	var lineas: Array[String] = ["[color=#ffd166]=== PAPELERA CORPORATIVA (~/papelera) ===[/color]"]
	for f: String in files:
		var origen: String = str(_origen_papelera.get(f, RUTA_RESPALDOS))
		lineas.append("  [color=#dce4f4]%s[/color]  [color=#8c98b5](origen: %s)[/color]" % [_esc(f), _esc(obtener_ruta_corta(origen))])
	lineas.append("[color=#8c98b5]Usa 'restaurar <archivo>' para devolverlo a su carpeta o 'cp ~/papelera/<archivo> <destino>'.[/color]")
	return _res(true, "\n".join(lineas) + "\n", "tecleo")


func _cmd_restaurar(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#ffd166]Uso: restaurar <archivo_en_papelera>[/color]\n", "error")
	var nombre: String = args[0].get_file()
	var ruta_en_papelera: String = RUTA_PAPELERA + "/" + nombre
	if not _archivos.has(ruta_en_papelera):
		return _res(false, "[color=#f57375]restaurar: '%s' no está en la papelera.[/color]\n" % _esc(nombre), "error")

	var dir_destino: String = str(_origen_papelera.get(nombre, RUTA_RESPALDOS))
	if not _directorios.has(dir_destino):
		dir_destino = RUTA_RESPALDOS
	var ruta_destino: String = dir_destino + "/" + nombre
	_archivos[ruta_destino] = _archivos[ruta_en_papelera]
	_archivos.erase(ruta_en_papelera)
	_origen_papelera.erase(nombre)
	return _res(true, "[color=#38d694]Archivo restaurado en %s[/color]\n" % _esc(obtener_ruta_corta(ruta_destino)), "exito", false, "", false, true)


func _cmd_mv(args: Array[String]) -> Dictionary:
	if args.size() < 2:
		return _res(false, "[color=#ffd166]Uso: mv <archivo_origen> <destino>[/color]\n", "error")
	var origen: String = resolver_ruta(args[0])
	var destino_raw: String = resolver_ruta(args[1])
	if not _archivos.has(origen):
		return _res(false, "[color=#f57375]mv: no existe el archivo '%s'.[/color]\n" % _esc(args[0]), "error")

	var destino_final: String = destino_raw
	if _directorios.has(destino_raw):
		destino_final = destino_raw + "/" + origen.get_file()
	elif not _directorios.has(destino_raw.get_base_dir()):
		return _res(false, "[color=#f57375]mv: carpeta destino inexistente.[/color]\n", "error")

	if origen == destino_final:
		return _res(true, "[color=#8c98b5]mv: origen y destino coinciden.[/color]\n", "tecleo")

	_archivos[destino_final] = _archivos[origen]
	_archivos.erase(origen)
	if destino_final.get_base_dir() == RUTA_PAPELERA:
		_origen_papelera[destino_final.get_file()] = origen.get_base_dir()
	elif origen.get_base_dir() == RUTA_PAPELERA:
		_origen_papelera.erase(origen.get_file())

	return _res(true, "[color=#38d694]Movido a %s[/color]\n" % _esc(obtener_ruta_corta(destino_final)), "tecleo", false, "", false, true)


func _cmd_cp(args: Array[String]) -> Dictionary:
	if args.size() < 2:
		return _res(false, "[color=#ffd166]Uso: cp <archivo_origen> <destino>[/color]\n", "error")
	var origen: String = resolver_ruta(args[0])
	var destino_raw: String = resolver_ruta(args[1])
	if not _archivos.has(origen):
		return _res(false, "[color=#f57375]cp: no existe el archivo '%s'.[/color]\n" % _esc(args[0]), "error")

	var destino_final: String = destino_raw
	if _directorios.has(destino_raw):
		destino_final = destino_raw + "/" + origen.get_file()
	elif not _directorios.has(destino_raw.get_base_dir()):
		return _res(false, "[color=#f57375]cp: carpeta destino inexistente.[/color]\n", "error")

	_archivos[destino_final] = _archivos[origen]
	return _res(true, "[color=#38d694]Copiado en %s[/color]\n" % _esc(obtener_ruta_corta(destino_final)), "exito", false, "", false, true)


func _cmd_rm(args: Array[String]) -> Dictionary:
	var forzado: bool = false
	var rutas: Array[String] = []
	for a: String in args:
		if a == "--force" or a == "--recursive" or a == "--verbose" or a == "--interactive":
			if a == "--force":
				forzado = true
			continue
		if a.begins_with("-") and a.length() > 1 and not a.begins_with("--"):
			if a.contains("f"):
				forzado = true
			continue
		rutas.append(a)

	if rutas.is_empty():
		return _res(false, "[color=#ffd166]Uso: rm [-f|-r|-rf|-v] <archivo...>[/color]\n", "error")

	var salidas: PackedStringArray = PackedStringArray()
	for ruta_arg: String in rutas:
		var objetivo: String = resolver_ruta(ruta_arg)
		if not _archivos.has(objetivo):
			if _directorios.has(objetivo):
				return _res(false, "[color=#f57375]rm: '%s' es una carpeta.[/color]\n" % _esc(ruta_arg), "error")
			if forzado:
				continue
			return _res(false, "[color=#f57375]rm: no existe el archivo '%s'.[/color]\n" % _esc(ruta_arg), "error")
		var nombre: String = objetivo.get_file()
		if _archivos_protegidos.has(nombre):
			return _res(
				false,
				"[color=#ffd166]Protección de auditoría: '%s' es un respaldo o guía protegida y no puede eliminarse.[/color]\n" % _esc(nombre),
				"error"
			)
		if objetivo.get_base_dir() == RUTA_PAPELERA:
			if forzado:
				var r_p: Dictionary = _cmd_purgar([ruta_arg])
				if not bool(r_p.get("ok", false)):
					return r_p
				salidas.append(str(r_p.get("salida", "")).strip_edges())
				continue
			return _res(
				false,
				"[color=#ffd166]El archivo ya está en ~/papelera.[/color] Si deseas destruirlo definitivamente usa [color=#92a8ff]purgar %s[/color] o [color=#92a8ff]rm -f %s[/color].\n" % [_esc(nombre), _esc(ruta_arg)],
				"error"
			)
		_origen_papelera[nombre] = objetivo.get_base_dir()
		_archivos[RUTA_PAPELERA + "/" + nombre] = _archivos[objetivo]
		_archivos.erase(objetivo)
		salidas.append("[color=#ffd166]Enviado a ~/papelera/%s[/color] [color=#8c98b5](para borrado definitivo usa 'purgar' o 'rm -f').[/color]" % _esc(nombre))

	return _res(
		true,
		("\n".join(salidas) + "\n") if not salidas.is_empty() else "",
		"tecleo",
		false,
		"",
		false,
		not salidas.is_empty()
	)


func _cmd_purgar(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#ffd166]Uso: purgar <archivo>[/color]\n", "error")
	var objetivo: String = resolver_ruta(args[0])
	if not _archivos.has(objetivo) and not args[0].contains("/"):
		var en_papelera: String = RUTA_PAPELERA + "/" + args[0].get_file()
		if _archivos.has(en_papelera):
			objetivo = en_papelera
	if _directorios.has(objetivo):
		return _res(false, "[color=#f57375]purgar: '%s' es una carpeta.[/color]\n" % _esc(args[0]), "error")
	if not _archivos.has(objetivo):
		return _res(false, "[color=#f57375]purgar: no existe el archivo '%s'.[/color]\n" % _esc(args[0]), "error")

	var nombre: String = objetivo.get_file()
	if _archivos_protegidos.has(nombre):
		return _res(
			false,
			"[color=#ffd166]Protección de auditoría: '%s' es un respaldo o guía protegida y no puede eliminarse permanentemente.[/color]\n" % _esc(nombre),
			"error"
		)

	_archivos.erase(objetivo)
	if objetivo.get_base_dir() == RUTA_PAPELERA:
		_origen_papelera.erase(nombre)
	return _res(true, "[color=#38d694]Archivo eliminado permanentemente: %s[/color]\n" % _esc(obtener_ruta_corta(objetivo)), "exito", false, "", false, true)


func _cmd_aislar(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#ffd166]Uso: aislar <archivo>[/color]\n", "error")
	var objetivo: String = resolver_ruta(args[0])
	if _directorios.has(objetivo):
		return _res(false, "[color=#f57375]aislar: '%s' es una carpeta.[/color]\n" % _esc(args[0]), "error")
	if not _archivos.has(objetivo):
		return _res(false, "[color=#f57375]aislar: no existe el archivo '%s'.[/color]\n" % _esc(args[0]), "error")

	var nombre: String = objetivo.get_file()
	if _archivos_protegidos.has(nombre):
		return _res(
			false,
			"[color=#ffd166]Protección de auditoría: '%s' es un respaldo o guía protegida y no puede moverse a cuarentena.[/color]\n" % _esc(nombre),
			"error"
		)
	_directorios[RUTA_CUARENTENA] = true
	var destino: String = RUTA_CUARENTENA + "/" + nombre
	_archivos[destino] = _archivos[objetivo]
	_archivos.erase(objetivo)
	if objetivo.get_base_dir() == RUTA_PAPELERA:
		_origen_papelera.erase(nombre)
	return _res(true, "[color=#38d694]Archivo aislado en cuarentena: %s[/color]\n" % _esc(obtener_ruta_corta(destino)), "exito", false, "", false, true)


func _cmd_mkdir(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#ffd166]Uso: mkdir <nombre_carpeta>[/color]\n", "error")
	var ruta_nueva: String = resolver_ruta(args[0])
	if _directorios.has(ruta_nueva) or _archivos.has(ruta_nueva):
		return _res(false, "[color=#f57375]mkdir: ya existe '%s'.[/color]\n" % _esc(obtener_ruta_corta(ruta_nueva)), "error")
	if not _directorios.has(ruta_nueva.get_base_dir()):
		return _res(false, "[color=#f57375]mkdir: carpeta padre inexistente.[/color]\n", "error")
	_directorios[ruta_nueva] = true
	return _res(true, "[color=#38d694]Carpeta creada: %s[/color]\n" % _esc(obtener_ruta_corta(ruta_nueva)), "tecleo", false, "", false, true)


func _cmd_touch(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#ffd166]Uso: touch <archivo>[/color]\n", "error")
	var ruta_nueva: String = resolver_ruta(args[0])
	if _directorios.has(ruta_nueva):
		return _res(false, "[color=#f57375]touch: '%s' es una carpeta.[/color]\n" % _esc(obtener_ruta_corta(ruta_nueva)), "error")
	if not _directorios.has(ruta_nueva.get_base_dir()):
		return _res(false, "[color=#f57375]touch: carpeta destino inexistente.[/color]\n", "error")
	if not _archivos.has(ruta_nueva):
		_archivos[ruta_nueva] = ""
	return _res(true, "[color=#38d694]Archivo registrado: %s[/color]\n" % _esc(obtener_ruta_corta(ruta_nueva)), "tecleo", false, "", false, true)


func _cmd_verificar_integridad() -> Dictionary:
	var est: Dictionary = obtener_estado_objetivos()
	var ok_bal: bool = bool(est["integridad_restaurada"])
	var err_prelim: bool = bool(est["es_preliminar_erroneo"])
	var ok_fuga: bool = bool(est["fuga_neutralizada"])
	var en_pap: bool = bool(est["fuga_en_papelera"])

	var msg: String = "[color=#92a8ff]=== AUDITORÍA DE INTEGRIDAD DEL SISTEMA ===[/color]\n"
	if ok_bal:
		msg += "[color=#38d694]  [OK] ~/finanzas/balance_q4_oficial.csv coincide con el SHA-256 oficial.[/color]\n"
	elif err_prelim:
		msg += "[color=#ffd166]  [ATENCIÓN] ~/finanzas/balance_q4_oficial.csv tiene la versión preliminar desactualizada, no el respaldo oficial de ~/papelera/.[/color]\n"
	else:
		msg += "[color=#f57375]  [PENDIENTE] ~/finanzas/balance_q4_oficial.csv sigue alterado o ausente.[/color]\n"

	if ok_fuga:
		msg += "[color=#38d694]  [OK] %s fue eliminado definitivamente o aislado en cuarentena.[/color]\n" % NOMBRE_PAQUETE_FUGA
	elif en_pap:
		msg += "[color=#ffd166]  [PENDIENTE] %s solo fue movido a ~/papelera; elimínalo con 'purgar' / 'rm -f' o aíslalo con 'aislar'.[/color]\n" % NOMBRE_PAQUETE_FUGA
	else:
		msg += "[color=#f57375]  [PENDIENTE] %s continúa activo fuera de cuarentena.[/color]\n" % NOMBRE_PAQUETE_FUGA

	if bool(est["resuelto"]):
		incidente_resuelto = true
		msg += "[color=#38d694][b]INTEGRIDAD CORPORATIVA RESTAURADA:[/b] Fuga contenida y balance Q4 oficial restablecido.[/color]\n"
		return _res(true, msg, "exito", false, "", true, false)

	return _res(false, msg + "[color=#8c98b5]Completa ambos puntos y vuelve a ejecutar 'verificar_integridad'.[/color]\n", "error")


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
	resuelto: bool = false,
	fs_cambiado: bool = false
) -> Dictionary:
	return {
		"ok": ok,
		"salida": salida,
		"audio": audio,
		"limpiar": limpiar,
		"abrir_archivo": abrir_archivo,
		"incidente_resuelto": resuelto,
		"fs_cambiado": fs_cambiado,
	}


func _esc(texto: String) -> String:
	return texto.replace("[", "[lb]")


func _contenido_guia_comandos() -> String:
	return """ANDINA-OS 7.4 :: MANUAL OPERATIVO DE TERMINAL
=============================================================

1. EXPLORACIÓN Y COMPARACIÓN
   pwd                         Muestra ruta actual
   ls [-a] [-l] [ruta]         Lista contenido (-a incluye archivos ocultos)
   cd <carpeta>                Cambia de carpeta (cd .. sube, cd ~ inicio)
   tree [-a] [ruta]            Árbol completo de carpetas y archivos
   cat / head / tail / abrir   Lee o abre un documento en el visor
   grep [-i] [-r] <txt> [ruta] Busca cadenas dentro de los archivos
   find [ruta] [-name <pat>]   Busca archivos por nombre (ej. *.sha256)
   sha256sum <ruta>            Calcula el hash SHA-256 real del archivo
   diff <arch1> <arch2>        Compara diferencias línea por línea

2. PAPELERA, RESTAURACIÓN Y CONTENCIÓN
   papelera                    Muestra archivos en ~/papelera
   restaurar <archivo>         Devuelve un archivo desde papelera a su origen
   cp <origen> <destino>       Copia un archivo (ej. restaurar archivo clave)
   mv <origen> <destino>       Mueve o renombra un archivo
   rm <archivo>                Envía a ~/papelera
   rm -f / purgar <archivo>    Elimina definitivamente un archivo sospechoso
   aislar <archivo>            Mueve el archivo sospechoso a ~/cuarentena/
   verificar_integridad        Comprueba si el incidente quedó resuelto
"""


func _contenido_protocolo_respuesta() -> String:
	return """[SOP-SEG-02 :: PROTOCOLO DE RESPUESTA CORPORATIVA]
Empresa: Grupo Andina S.A. — Estación FIN-12

Objetivos obligatorios:
1. Identifica cuál archivo de ~/finanzas/ fue manipulado revisando correos,
   bitácoras (incluyendo archivos ocultos en ~/administracion/) y hashes.
2. Verifica con 'sha256sum' y 'diff' qué respaldo es el auténtico y restáuralo
   exactamente sobre el archivo afectado en ~/finanzas/.
3. Neutraliza el paquete preparado para exfiltración eliminándolo
   definitivamente ('purgar' / 'rm -f') o aislándolo ('aislar').
4. Ejecuta 'verificar_integridad' o pulsa VERIFICAR INTEGRIDAD.
"""


func _contenido_alerta_dlp() -> String:
	return """De: dlp-monitor@andina-corp.com
Para: e.vega@andina-corp.com
Asunto: [ALERTA DLP #409] Modificación anómala y empaquetado en FIN-12

Se detectó actividad inusual a las 18:42 desde una sesión delegada:
- Alteración de integridad en un archivo CSV dentro de ~/finanzas/.
- Empaquetado saliente detectado en formato .tar.enc dentro del equipo.

Revisa ~/administracion/registro_accesos.log y contrasta los archivos
contra ~/respaldos/hashes_oficiales.sha256.
"""


func _contenido_memo_cierre() -> String:
	return """MEMORÁNDUM INTERNO — DIRECCIÓN FINANCIERA
De: Marta Ríos (CFO)
Para: Equipo Contable y Auditoría

Recordatorio: el archivo definitivo de cierre del cuarto trimestre es
'balance_q4_oficial.csv'. Cualquier versión preliminar anterior debe
descartarse; ante dudas, validen siempre el hash publicado en
~/respaldos/hashes_oficiales.sha256.
"""


func _contenido_correo_sospechoso() -> String:
	return """De: soporte.ext@andina-corp.com
Para: finanzas-operaciones@andina-corp.com
Asunto: RE: Exportación urgente fuera de horario

Por favor no borren ni muevan el archivo paquete_exfiltracion.tar.enc
ubicado en ~/finanzas/. Auditoría externa lo recogerá esta noche.
Además debimos limpiar respaldos viejos hacia la papelera por espacio.
"""


func _contenido_boletin_rrhh() -> String:
	return """BOLETÍN DE TALENTO HUMANO — GRUPO ANDINA S.A.
Se recuerda al personal que la jornada de auditoría externa inicia el lunes
a las 08:30 en la sala de directorio. No requiere acciones en el sistema.
"""


func _contenido_balance_oficial_integro() -> String:
	return """CUENTA,CONCEPTO,MONTO_USD,ESTADO
1010,CAJA_PRINCIPAL,482500,VERIFICADO
2040,CUENTAS_POR_COBRAR,195300,VERIFICADO
3010,PROVEEDORES_NACIONALES,-112400,VERIFICADO
4020,RESERVA_OPERATIVA,210000,VERIFICADO
# FIRMA_CONTABLE: Q4_CIERRE_OFICIAL_ANDINA_SA
"""


func _contenido_balance_alterado() -> String:
	return """CUENTA,CONCEPTO,MONTO_USD,ESTADO
1010,CAJA_PRINCIPAL,182500,PENDIENTE
2040,CUENTAS_POR_COBRAR,195300,VERIFICADO
3010,PROVEEDORES_NACIONALES,-112400,VERIFICADO
9999,TRANSFERENCIA_OFFSHORE_KY9,-300000,NO_AUTORIZADO
# ALTERADO_SESION_18:42
"""


func _contenido_balance_preliminar() -> String:
	return """CUENTA,CONCEPTO,MONTO_USD,ESTADO
1010,CAJA_PRINCIPAL,470000,BORRADOR
2040,CUENTAS_POR_COBRAR,180000,BORRADOR
3010,PROVEEDORES_NACIONALES,-112400,BORRADOR
# BORRADOR_PRELIMINAR_NOVIEMBRE (NO USAR COMO OFICIAL)
"""


func _contenido_nomina_enero() -> String:
	return """DEPARTAMENTO,COLABORADORES,TOTAL_USD,ESTADO
FINANZAS,14,42800,VERIFICADO
ADMINISTRACION,11,31500,VERIFICADO
SISTEMAS,9,36900,VERIFICADO
"""


func _contenido_presupuesto_ti() -> String:
	return """PARTIDA,DESCRIPCION,ASIGNADO_USD,ESTADO
TI-01,LICENCIAS_SO,18400,APROBADO
TI-02,RESPALDOS_CINTA,9200,APROBADO
TI-03,FIREWALL_SEDE,14500,APROBADO
"""


func _contenido_proveedores_nacionales() -> String:
	return """RUC,RAZON_SOCIAL,SALDO_USD,ESTADO
20114488991,SERVICIOS_ANDES_SRL,48200,AL_DIA
20551900214,LOGISTICA_CENTRAL_SA,64200,AL_DIA
"""


func _contenido_paquete_fuga() -> String:
	return """[PAQUETE CIFRADO DE EXFILTRACIÓN NO AUTORIZADA]
ORIGEN=/home/analista/finanzas/balance_q4_oficial.csv
DESTINO_EXTERNO=185.220.101.44:8443
ESTADO=EN_COLA_PARA_ENVIO
NOTA: Eliminar definitivamente ('purgar' / 'rm -f') o aislar ('aislar').
"""


func _contenido_registro_accesos() -> String:
	return """[18:39:05] AUTH_OK usuario=e.vega origen=consola_local
[18:41:12] SSH_DELEGADO usuario=soporte.ext origen=10.44.8.19 estado=SOSPECHOSO
[18:42:08] WRITE /home/analista/finanzas/balance_q4_oficial.csv (hash modificado)
[18:43:19] UNLINK /home/analista/respaldos/balance_q4_oficial.csv.bak -> movido a ~/papelera/
[18:44:02] CREATE /home/analista/finanzas/paquete_exfiltracion.tar.enc
[18:44:30] AUDIT_HIDDEN detalle de respaldos en ~/administracion/.auditoria_respaldos.log (usa ls -a)
"""


func _contenido_inventario_estaciones() -> String:
	return """INVENTARIO CORPORATIVO — PISO 4 (FINANZAS)
FIN-10 | Analista Junior | Estado: OK
FIN-11 | Tesorería       | Estado: OK
FIN-12 | Analista Senior | Estado: REVISIÓN DE INTEGRIDAD
"""


func _contenido_politica_integridad() -> String:
	return """POLÍTICA DE INTEGRIDAD Y CONTENCIÓN — GRUPO ANDINA S.A.
1. Todo archivo restaurado en ~/finanzas/ debe validarse con 'sha256sum'
   contra ~/respaldos/hashes_oficiales.sha256.
2. Mover un paquete sospechoso a ~/papelera NO detiene la exfiltración:
   debe ser purgado ('purgar' / 'rm -f') o movido a ~/cuarentena/ ('aislar').
"""


func _contenido_auditoria_oculta() -> String:
	return """[BITÁCORA OCULTA DE RESPALDOS // ANDINA-OS]
- CUIDADO: ~/respaldos/balance_q4_preliminar.csv es una versión incompleta
  de noviembre. NO coincide con hashes_oficiales.sha256.
- El respaldo auténtico ('balance_q4_oficial.csv.bak') fue enviado a ~/papelera/.
- Flujo recomendado:
  1. restaurar balance_q4_oficial.csv.bak
  2. cp ~/respaldos/balance_q4_oficial.csv.bak ~/finanzas/balance_q4_oficial.csv
  3. purgar ~/finanzas/paquete_exfiltracion.tar.enc  (o aislarlo con 'aislar')
  4. verificar_integridad
"""


func _contenido_hashes_oficiales(h_bal: String, h_nom: String, h_pre: String, h_prov: String) -> String:
	return """# REGISTRO OFICIAL DE INTEGRIDAD SHA-256 (FINANZAS Q4)
%s  /home/analista/finanzas/balance_q4_oficial.csv
%s  /home/analista/finanzas/nomina_enero.csv
%s  /home/analista/finanzas/presupuesto_ti_2026.csv
%s  /home/analista/finanzas/proveedores_nacionales.csv
""" % [h_bal, h_nom, h_pre, h_prov]


func _contenido_borrador_acta() -> String:
	return """BORRADOR ACTA DIRECTORIO #18 (DESCARTADO)
Punto único: renovación de impresoras de piso 2. Sin datos sensibles.
"""


func _contenido_export_prueba() -> String:
	return """# Archivo temporal de prueba de exportación (2025) - Obsoleto
REGISTROS=0
"""
