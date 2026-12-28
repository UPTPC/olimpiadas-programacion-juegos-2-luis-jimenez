class_name ShellLinux
extends RefCounted

# Sistema de archivos virtual (VFS), tuberias (|) y redirecciones (>, >>) estilo Linux.

var cwd: String = "/home/soporte/practica_dia1"
var prev_cwd: String = "/home/soporte/practica_dia1"
var home_dir: String = "/home/soporte/practica_dia1"
var usuario: String = "soporte"
var usuario_actual: String = "soporte"
var grupos_actuales: Array[String] = ["soporte"]
var host: String = "lab-soporte"
var historial: Array[String] = []
var entorno: Dictionary = {}
var procesos: Array[Dictionary] = []
var reglas_firewall: Array[String] = []
var puertos_bloqueados_vfs: Array[String] = []
var dia_actual: int = 1
var modo_prueba_sin_restricciones: bool = false
var comandos_dev_habilitados: bool = false
var _nodos: Dictionary = {}

const RUTA_VFS_BASE: String = "res://data/vfs_elysium_base.json"

# Callbacks opcionales del juego para leer archivos narrativos o resolver objetivos.
var lector_archivo_externo: Callable = Callable()
var lista_archivos_externos: Callable = Callable()
var proveedor_nmap: Callable = Callable()
var proveedor_exif: Callable = Callable()
# Extensiones opcionales para escenarios aislados (ej. modo Incidentes).
const ComandosArchDataScript: GDScript = preload("res://scripts/comandos_arch_data.gd")
var comandos_extra_handler: Callable = Callable()
var rutas_protegidas: Dictionary = {}
var _arch_data: RefCounted = ComandosArchDataScript.new()


func _init(p_usuario: String = "soporte", p_host: String = "lab-soporte", p_home: String = "/home/soporte/practica_dia1") -> void:
	usuario = p_usuario
	usuario_actual = p_usuario
	grupos_actuales = [p_usuario]
	host = p_host
	home_dir = p_home
	cwd = p_home
	prev_cwd = p_home
	entorno = {
		"USER": usuario,
		"HOME": home_dir,
		"PWD": cwd,
		"OLDPWD": prev_cwd,
		"SHELL": "/bin/bash",
		"PATH": "/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin",
		"LANG": "es_ES.UTF-8",
		"HOSTNAME": host,
	}
	_inicializar_vfs()
	_inicializar_procesos()


func establecer_contexto_directorio(p_home: String, p_host: String) -> void:
	home_dir = p_home
	host = p_host
	entorno["HOME"] = p_home
	entorno["HOSTNAME"] = p_host
	_asegurar_dir(p_home)
	if cwd == "/home/soporte/practica_dia1" or cwd == "/sector7":
		cwd = p_home
		prev_cwd = p_home
		entorno["PWD"] = cwd
		entorno["OLDPWD"] = prev_cwd


func reiniciar_vfs_aislado(
	dirs: Array[String],
	archivos: Dictionary,
	p_usuario: String,
	p_host: String,
	p_home: String,
	p_protegidos: Dictionary = {}
) -> void:
	usuario = p_usuario
	usuario_actual = p_usuario
	grupos_actuales = [p_usuario]
	host = p_host
	home_dir = p_home
	cwd = p_home
	prev_cwd = p_home
	modo_prueba_sin_restricciones = true
	rutas_protegidas = p_protegidos.duplicate()
	entorno = {
		"USER": usuario,
		"HOME": home_dir,
		"PWD": cwd,
		"OLDPWD": prev_cwd,
		"SHELL": "/bin/bash",
		"PATH": "/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin",
		"LANG": "es_ES.UTF-8",
		"HOSTNAME": host,
	}
	_nodos.clear()
	_asegurar_dir("/")
	for d_raw: String in dirs:
		var d_abs: String = normalizar_ruta(d_raw, "/")
		_asegurar_dir(d_abs)
	for r_var: Variant in archivos.keys():
		var r_abs: String = normalizar_ruta(str(r_var), "/")
		var padre: String = r_abs.get_base_dir()
		if padre.is_empty():
			padre = "/"
		_asegurar_dir(padre)
		var val: Variant = archivos[r_var]
		var contenido: String = ""
		var solo_lectura: bool = false
		var permisos: String = "-rw-r--r--"
		var mtime: String = "dic 27 10:00"
		if val is Dictionary:
			var vd: Dictionary = val as Dictionary
			contenido = str(vd.get("contenido", ""))
			solo_lectura = bool(vd.get("readonly", false))
			permisos = str(vd.get("permisos", permisos))
			mtime = str(vd.get("mtime", mtime))
		else:
			contenido = str(val)
		_nodos[r_abs] = {
			"tipo": "file",
			"permisos": permisos,
			"owner": usuario_actual,
			"group": usuario_actual,
			"contenido": contenido,
			"mtime": mtime,
			"dia_minimo": 1,
			"readonly": solo_lectura,
		}
	_asegurar_archivos_arch_base()


func _asegurar_archivos_arch_base() -> void:
	var base_arch: Dictionary = _arch_data.obtener_archivos_base_vfs()
	for ruta_var: Variant in base_arch.keys():
		var ruta_abs: String = str(ruta_var)
		if _nodos.has(ruta_abs):
			continue
		var padre: String = ruta_abs.get_base_dir()
		if padre.is_empty():
			padre = "/"
		_asegurar_dir(padre)
		_crear_archivo_interno(ruta_abs, str(base_arch[ruta_var]), true)


const DIRECTORIOS_FHS_BASE: Array[String] = [
	"/",
	"/bin",
	"/boot",
	"/dev",
	"/etc",
	"/home",
	"/home/soporte",
	"/home/soporte/practica_dia1",
	"/home/operador",
	"/lib",
	"/media",
	"/opt",
	"/proc",
	"/root",
	"/sbin",
	"/srv",
	"/tmp",
	"/usr",
	"/usr/bin",
	"/usr/share",
	"/usr/local",
	"/var",
	"/var/log",
	"/var/backups",
	"/sector7",
]


func configurar_permisos_dia(dia: int, sin_restricciones: bool = false) -> void:
	dia_actual = maxi(1, dia)
	modo_prueba_sin_restricciones = sin_restricciones
	if dia_actual <= 1:
		usuario_actual = "soporte"
		grupos_actuales = ["soporte"]
	elif dia_actual == 2:
		usuario_actual = "operador"
		grupos_actuales = ["operador", "soporte"]
	elif dia_actual == 3:
		usuario_actual = "operador"
		grupos_actuales = ["operador", "soporte", "sector7"]
	elif dia_actual >= 7:
		usuario_actual = "root"
		grupos_actuales = ["root", "auditor", "sector7", "operador", "soporte"]
	else:
		usuario_actual = "auditor"
		grupos_actuales = ["auditor", "sector7", "operador", "soporte"]
	usuario = usuario_actual
	entorno["USER"] = usuario_actual
	for p: Dictionary in procesos:
		if int(p.get("pid", 0)) == 4201:
			p["user"] = usuario_actual
	if dia_actual >= 6 and not _nodos.has("/home/operador/reporte_dia5.txt"):
		_asegurar_dir("/home/operador")
		_nodos["/home/operador/reporte_dia5.txt"] = {
			"tipo": "file",
			"permisos": "-rw-r--r--",
			"owner": usuario_actual,
			"group": usuario_actual,
			"contenido": "# Expediente Día 5 — Evidencia interna asegurada\n30 3 * * * root /opt/elysium-suite/limpiador_qproject.sh --silencioso --purgar-rastros\nd_castellanos,Comite_S7,02:19,BORRADO_LOG_QPROJECT\n",
			"mtime": "dic 24 02:30",
			"dia_minimo": 6,
			"readonly": false,
		}
	if dia_actual >= 7:
		_asegurar_dir("/home/operador/boveda_d6")
		var tiene_7701: bool = false
		for p7: Dictionary in procesos:
			if int(p7.get("pid", 0)) == 7701:
				tiene_7701 = true
				break
		if not tiene_7701:
			procesos.append({
				"pid": 7701,
				"ppid": 1,
				"user": "root",
				"cpu": "2.4",
				"mem": "1.9",
				"stat": "Ss",
				"start": "00:01",
				"time": "0:18",
				"cmd": "/root/.demonio_quimera --watch",
				"terminado": false,
			})


func obtener_grupos_texto() -> String:
	return ", ".join(PackedStringArray(grupos_actuales))


func _obtener_uid_gid(nombre: String) -> int:
	match nombre:
		"root":
			return 0
		"soporte":
			return 1001
		"operador":
			return 1002
		"auditor":
			return 1003
		"adm":
			return 4
		"sector7":
			return 1007
		_:
			return 1001


func _tiene_permiso_posix(nodo: Dictionary, modo_req: String) -> bool:
	if modo_prueba_sin_restricciones:
		return true
	if usuario_actual == "root":
		return true
	var tipo_n: String = str(nodo.get("tipo", "file"))
	var permisos: String = str(nodo.get("permisos", "drwxr-xr-x" if tipo_n == "dir" else "-rw-r--r--"))
	if permisos.length() < 10:
		return true
	var owner_n: String = str(nodo.get("owner", "root"))
	var group_n: String = str(nodo.get("group", "root"))
	var offset: int = 7
	if usuario_actual == owner_n:
		offset = 1
	elif grupos_actuales.has(group_n):
		offset = 4
	match modo_req:
		"w":
			return permisos[offset + 1] == "w"
		"x":
			var ch_x: String = permisos[offset + 2]
			return ch_x == "x" or ch_x == "t" or ch_x == "s"
		_:
			return permisos[offset] == "r"


func tiene_permiso_ruta(ruta_abs: String, modo_req: String = "r") -> bool:
	return _tiene_permiso_acceso(ruta_abs, modo_req)


func obtener_nodo(ruta_abs: String) -> Dictionary:
	var norm: String = normalizar_ruta(ruta_abs)
	if _nodos.has(norm):
		return (_nodos[norm] as Dictionary).duplicate(true)
	return {}


func archivo_no_vacio(ruta_abs: String) -> bool:
	var norm: String = normalizar_ruta(ruta_abs)
	if not _nodos.has(norm):
		return false
	var n: Dictionary = _nodos[norm] as Dictionary
	return str(n.get("tipo", "")) == "file" and not str(n.get("contenido", "")).strip_edges().is_empty()


func listar_hijos(dir_abs: String, mostrar_ocultos: bool = false) -> Array[Dictionary]:
	return _listar_hijos(dir_abs, mostrar_ocultos)


func _tiene_permiso_acceso(ruta_abs: String, modo_req: String = "r") -> bool:
	if modo_prueba_sin_restricciones:
		return true
	var norm: String = normalizar_ruta(ruta_abs, "/")
	if norm == "/":
		return true
	var partes: PackedStringArray = norm.split("/", false)
	var acc: String = ""
	for i: int in range(partes.size()):
		acc += "/" + partes[i]
		if _nodos.has(acc):
			var nodo: Dictionary = _nodos[acc] as Dictionary
			var dia_min: int = int(nodo.get("dia_minimo", 1))
			if dia_actual < dia_min:
				return false
			var es_ultimo: bool = (i == partes.size() - 1)
			var req: String = modo_req if es_ultimo else "x"
			if not _tiene_permiso_posix(nodo, req):
				return false
	return true


func _inicializar_vfs() -> void:
	_nodos.clear()
	for d: String in DIRECTORIOS_FHS_BASE:
		var permisos: String = "drwxr-xr-x"
		if d == "/tmp":
			permisos = "drwxrwxrwt"
		elif d == "/root":
			permisos = "drwx------"
		elif d == "/home/operador":
			permisos = "drwxrwx---"
		elif d == "/sector7":
			permisos = "drwxr-x---"
		var propietario: String = "root"
		var grupo: String = "root"
		var dia_min_d: int = 1
		if d == "/home/operador":
			propietario = "operador"
			grupo = "operador"
			dia_min_d = 2
		elif d == "/sector7":
			propietario = "root"
			grupo = "sector7"
			dia_min_d = 3
		elif d == "/root":
			dia_min_d = 6
		elif d == "/home/soporte" or d == "/home/soporte/practica_dia1":
			propietario = usuario
			grupo = usuario
		_nodos[d] = {
			"tipo": "dir",
			"permisos": permisos,
			"owner": propietario,
			"group": grupo,
			"size": 4096,
			"contenido": "",
			"mtime": "dic 21 08:00",
			"dia_minimo": dia_min_d,
			"readonly": d in ["/etc"],
		}
	if not _cargar_vfs_desde_json(RUTA_VFS_BASE):
		_poblar_archivos_respaldo()
	_asegurar_archivos_arch_base()
	_asegurar_dir(home_dir)
	rutas_protegidas = {
		"/home/soporte/chequeo_red.log": true,
		"/opt/elysium-suite/limpiador_qproject.sh": true,
		"/sector7/evidencia_critica_d6.log": "rm_only",
		"/root/nucleo_q.bin": true,
	}


func _cargar_vfs_desde_json(ruta_json: String) -> bool:
	if not FileAccess.file_exists(ruta_json):
		return false
	var f: FileAccess = FileAccess.open(ruta_json, FileAccess.READ)
	if f == null:
		return false
	var texto: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(texto)
	if not (parsed is Dictionary):
		return false
	var nodos_json: Variant = (parsed as Dictionary).get("nodos", {})
	if not (nodos_json is Dictionary):
		return false
	for clave: Variant in (nodos_json as Dictionary).keys():
		var ruta_n: String = normalizar_ruta(str(clave), "/")
		var item: Variant = (nodos_json as Dictionary)[clave]
		if not (item is Dictionary):
			continue
		var d: Dictionary = item as Dictionary
		var tipo_n: String = str(d.get("tipo", "file"))
		if ruta_n != "/":
			var padre: String = ruta_n.get_base_dir()
			if padre.is_empty():
				padre = "/"
			_asegurar_dir(padre)
		var cont: String = str(d.get("contenido", ""))
		var tam_defecto: int = 4096 if tipo_n == "dir" else cont.length()
		var nodo_cargado: Dictionary = {
			"tipo": tipo_n,
			"permisos": str(d.get("permisos", "drwxr-xr-x" if tipo_n == "dir" else "-rw-r--r--")),
			"owner": str(d.get("propietario", d.get("owner", "root"))),
			"group": str(d.get("grupo", d.get("group", "root"))),
			"size": int(d.get("tamano", tam_defecto)),
			"contenido": cont,
			"mtime": str(d.get("fecha", d.get("mtime", "dic 21 08:00"))),
			"dia_minimo": int(d.get("dia_minimo", 1)),
			"readonly": bool(d.get("readonly", false)),
		}
		if d.has("tamano") and tipo_n != "dir":
			nodo_cargado["size_real"] = int(d["tamano"])
		if d.has("descripcion"):
			nodo_cargado["descripcion"] = str(d["descripcion"])
		if d.has("tipo_mime"):
			nodo_cargado["tipo_mime"] = str(d["tipo_mime"])
		if d.has("tipo_file"):
			nodo_cargado["tipo_file"] = str(d["tipo_file"])
		if d.has("strings"):
			if d["strings"] is Array:
				nodo_cargado["strings"] = (d["strings"] as Array).duplicate(true)
			elif d["strings"] is String:
				nodo_cargado["strings"] = str(d["strings"])
		if d.has("metadata") and d["metadata"] is Dictionary:
			nodo_cargado["metadata"] = (d["metadata"] as Dictionary).duplicate(true)
		_nodos[ruta_n] = nodo_cargado
	return true


func _poblar_archivos_respaldo() -> void:
	_crear_archivo_interno(
		"/var/log/auth.log",
		"Dec 20 03:11:04 lab-soporte sshd[1042]: Accepted publickey for soporte from 192.168.10.10 port 51234 ssh2\n"
		+ "Dec 20 03:12:18 lab-soporte telnetd[1088]: Connection attempt on port 23 from 192.168.10.55\n"
		+ "Dec 20 03:12:41 lab-soporte telnetd[1088]: Exposure detected on port 2323 (telnet-expuesto) from 192.168.10.55\n"
		+ "Dec 20 03:13:02 lab-soporte sudo: soporte : TTY=pts/0 ; PWD=/home/soporte ; COMMAND=/usr/bin/nmap\n",
		true
	)
	_crear_archivo_interno(
		"/var/log/syslog",
		"Dec 20 08:00:01 lab-soporte systemd[1]: Started Session Manager Sector 7.\n"
		+ "Dec 20 08:05:12 lab-soporte cupsd[3410]: Cola inicializada en puerto 631/IPP\n"
		+ "Dec 20 08:16:03 lab-soporte kernel: [WARN] HP-Laser-Piso3 toner=14%\n",
		true
	)
	_crear_archivo_interno("/etc/hostname", host + "\n", true)
	_crear_archivo_interno("/etc/passwd", "root:x:0:0:root:/root:/bin/bash\n%s:x:1001:1001:%s:%s:/bin/bash\nsvc_backup:x:1002:1002:Backup:/var/backups:/usr/sbin/nologin\n" % [usuario, usuario, home_dir], true)
	_crear_archivo_interno("/etc/crontab", "0 3 * * * root /usr/local/bin/backup_sector7.sh\n*/15 * * * * soporte /usr/local/bin/healthcheck.sh\n", true)


func _crear_archivo_interno(ruta: String, contenido: String, solo_lectura: bool = false) -> void:
	var padre: String = ruta.get_base_dir()
	if padre.is_empty():
		padre = "/"
	_asegurar_dir(padre)
	_nodos[ruta] = {
		"tipo": "file",
		"permisos": "-rw-r--r--",
		"owner": "root" if solo_lectura else usuario,
		"group": "root" if solo_lectura else usuario,
		"contenido": contenido,
		"mtime": Time.get_datetime_string_from_system().substr(0, 16).replace("T", " "),
		"readonly": solo_lectura,
	}


func _asegurar_dir(ruta: String) -> void:
	var norm: String = normalizar_ruta(ruta, "/")
	if norm == "/" or _nodos.has(norm):
		return
	var partes: PackedStringArray = norm.split("/", false)
	var acc: String = ""
	for p: String in partes:
		acc += "/" + p
		if not _nodos.has(acc):
			_nodos[acc] = {
				"tipo": "dir",
				"permisos": "drwxr-xr-x",
				"owner": usuario,
				"group": usuario,
				"contenido": "",
				"mtime": Time.get_datetime_string_from_system().substr(0, 16).replace("T", " "),
				"readonly": false,
			}


func _inicializar_procesos() -> void:
	procesos = [
		{"pid": 1, "ppid": 0, "user": "root", "cpu": "0.1", "mem": "0.4", "stat": "Ss", "start": "08:00", "time": "0:03", "cmd": "/sbin/init systemd", "terminado": false},
		{"pid": 412, "ppid": 1, "user": "root", "cpu": "0.0", "mem": "0.6", "stat": "Ss", "start": "08:00", "time": "0:01", "cmd": "/usr/sbin/sshd -D", "terminado": false},
		{"pid": 842, "ppid": 1, "user": "postgres", "cpu": "0.4", "mem": "2.3", "stat": "Ss", "start": "08:01", "time": "0:09", "cmd": "/usr/lib/postgresql/15/bin/postgres -D /var/lib/postgresql/15/main", "terminado": false},
		{"pid": 1088, "ppid": 1, "user": "root", "cpu": "0.2", "mem": "0.5", "stat": "Ss", "start": "08:02", "time": "0:02", "cmd": "/usr/sbin/telnetd -p 2323", "terminado": false},
		{"pid": 2190, "ppid": 1, "user": "elysium", "cpu": "1.2", "mem": "4.1", "stat": "Sl", "start": "08:05", "time": "0:24", "cmd": "/opt/elysium-suite/elysium-ui --node NODE-S7", "terminado": false},
		{"pid": 3410, "ppid": 1, "user": "lp", "cpu": "0.1", "mem": "1.1", "stat": "Ss", "start": "08:06", "time": "0:01", "cmd": "/usr/sbin/cupsd -l", "terminado": false},
		{"pid": 4127, "ppid": 1, "user": "root", "cpu": "3.8", "mem": "1.4", "stat": "R", "start": "03:30", "time": "0:12", "cmd": "/opt/elysium-suite/limpiador_qproject.sh --purge", "terminado": false},
		{"pid": 4201, "ppid": 412, "user": usuario, "cpu": "0.3", "mem": "1.8", "stat": "Ss", "start": "08:10", "time": "0:02", "cmd": "/bin/bash", "terminado": false},
	]


func normalizar_ruta(ruta_raw: String, base: String = "") -> String:
	var r: String = ruta_raw.strip_edges()
	if r.is_empty():
		return home_dir
	if r == "~":
		r = home_dir
	elif r.begins_with("~/"):
		r = home_dir + r.substr(1)
	var base_efectiva: String = cwd if base.is_empty() else base
	if not r.begins_with("/"):
		r = ("" if base_efectiva == "/" else base_efectiva) + "/" + r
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


func _obtener_archivos_externos() -> Array[String]:
	var out: Array[String] = []
	if lista_archivos_externos.is_valid():
		var res: Variant = lista_archivos_externos.call()
		if res is Array:
			for it: Variant in res:
				out.append(str(it))
	return out


func _leer_contenido_archivo(ruta_abs: String) -> Dictionary:
	if _nodos.has(ruta_abs):
		if not _tiene_permiso_acceso(ruta_abs):
			return {"ok": false, "error": "%s: Permission denied" % ruta_abs}
		var nodo: Dictionary = _nodos[ruta_abs] as Dictionary
		if str(nodo["tipo"]) == "dir":
			return {"ok": false, "error": "%s: Es un directorio" % ruta_abs}
		return {"ok": true, "contenido": str(nodo["contenido"]), "nodo": nodo}
	# Si esta en home_dir, consultar archivos de mision del juego.
	var dir_padre: String = ruta_abs.get_base_dir()
	var nombre: String = ruta_abs.get_file()
	if dir_padre == home_dir and lector_archivo_externo.is_valid():
		var res_ext: Variant = lector_archivo_externo.call(nombre)
		if res_ext is String and not (res_ext as String).is_empty():
			return {"ok": true, "contenido": str(res_ext), "externo": true}
	return {"ok": false, "error": "%s: No existe el fichero o el directorio" % ruta_abs}


func _listar_hijos(dir_abs: String, mostrar_ocultos: bool = false) -> Array[Dictionary]:
	var nombres_vistos: Dictionary = {}
	var resultado: Array[Dictionary] = []
	if mostrar_ocultos:
		var n_act: Dictionary = _nodos.get(dir_abs, {}) as Dictionary
		var padre_abs: String = "/" if dir_abs == "/" else dir_abs.get_base_dir()
		if padre_abs.is_empty():
			padre_abs = "/"
		var n_pad: Dictionary = _nodos.get(padre_abs, {}) as Dictionary
		resultado.append({
			"nombre": ".",
			"tipo": "dir",
			"enlaces": 2,
			"permisos": str(n_act.get("permisos", "drwxr-xr-x")),
			"owner": str(n_act.get("owner", usuario)),
			"group": str(n_act.get("group", usuario)),
			"size": int(n_act.get("size", 4096)),
			"mtime": str(n_act.get("mtime", "dic 21 08:00")),
		})
		resultado.append({
			"nombre": "..",
			"tipo": "dir",
			"enlaces": 2,
			"permisos": str(n_pad.get("permisos", "drwxr-xr-x")),
			"owner": str(n_pad.get("owner", "root")),
			"group": str(n_pad.get("group", "root")),
			"size": int(n_pad.get("size", 4096)),
			"mtime": str(n_pad.get("mtime", "dic 21 08:00")),
		})

	var prefijo: String = "/" if dir_abs == "/" else (dir_abs + "/")
	for clave: Variant in _nodos.keys():
		var ruta_k: String = str(clave)
		if ruta_k == dir_abs or not ruta_k.begins_with(prefijo):
			continue
		var resto: String = ruta_k.substr(prefijo.length())
		if resto.contains("/"):
			continue
		if not mostrar_ocultos and resto.begins_with("."):
			continue
		var nodo: Dictionary = _nodos[ruta_k] as Dictionary
		if not modo_prueba_sin_restricciones and dia_actual < int(nodo.get("dia_minimo", 1)):
			continue
		var es_dir: bool = str(nodo["tipo"]) == "dir"
		var tam_nodo: int = int(nodo.get("size", 4096)) if es_dir else int(nodo.get("size_real", str(nodo["contenido"]).length()))
		nombres_vistos[resto] = true
		resultado.append({
			"nombre": resto,
			"tipo": str(nodo["tipo"]),
			"enlaces": 2 if es_dir else 1,
			"permisos": str(nodo["permisos"]),
			"owner": str(nodo["owner"]),
			"group": str(nodo["group"]),
			"size": tam_nodo,
			"mtime": str(nodo["mtime"]),
		})

	if dir_abs == home_dir:
		for arch_ext: String in _obtener_archivos_externos():
			if nombres_vistos.has(arch_ext):
				continue
			if not mostrar_ocultos and arch_ext.begins_with("."):
				continue
			var tam_ext: int = 0
			if lector_archivo_externo.is_valid():
				var c: Variant = lector_archivo_externo.call(arch_ext)
				if c is String:
					tam_ext = (c as String).length()
			resultado.append({
				"nombre": arch_ext,
				"tipo": "file",
				"enlaces": 1,
				"permisos": "-rw-r--r--",
				"owner": usuario,
				"group": usuario,
				"size": tam_ext,
				"mtime": "dic 21 08:00",
			})
	resultado.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a["nombre"]) < str(b["nombre"])
	)
	return resultado


func _es_ruta_protegida_escritura(abs_r: String) -> bool:
	if rutas_protegidas.has(abs_r):
		return true
	var p: String = abs_r.get_base_dir()
	while not p.is_empty() and p != "/":
		if rutas_protegidas.has(p):
			return true
		var next_p: String = p.get_base_dir()
		if next_p == p:
			break
		p = next_p
	return false


func escribir_archivo(ruta_raw: String, contenido: String, modo_append: bool) -> Dictionary:
	var dest: String = normalizar_ruta(ruta_raw)
	if dest == "/":
		return {"ok": false, "error": "bash: /: Es un directorio"}
	if _es_ruta_protegida_escritura(dest):
		return {"ok": false, "error": "bash: %s: Archivo crítico protegido contra escritura" % ruta_raw}
	var padre: String = dest.get_base_dir()
	if padre.is_empty():
		padre = "/"
	if not _nodos.has(padre) or str((_nodos[padre] as Dictionary)["tipo"]) != "dir":
		return {"ok": false, "error": "bash: %s: No existe el fichero o el directorio" % ruta_raw}
	if bool((_nodos[padre] as Dictionary).get("readonly", false)) or not _tiene_permiso_acceso(padre, "w"):
		return {"ok": false, "error": "bash: %s: Permiso denegado" % ruta_raw}
	if _nodos.has(dest):
		var nodo_dest: Dictionary = _nodos[dest] as Dictionary
		if str(nodo_dest["tipo"]) == "dir":
			return {"ok": false, "error": "bash: %s: Es un directorio" % ruta_raw}
		if bool(nodo_dest.get("readonly", false)) or not _tiene_permiso_acceso(dest, "w"):
			return {"ok": false, "error": "bash: %s: Permiso denegado" % ruta_raw}
		var previo: String = str(nodo_dest["contenido"]) if modo_append else ""
		nodo_dest["contenido"] = previo + contenido
		nodo_dest["mtime"] = Time.get_datetime_string_from_system().substr(0, 16).replace("T", " ")
		_nodos[dest] = nodo_dest
		return {"ok": true, "ruta": dest}
	_crear_archivo_interno(dest, contenido, false)
	return {"ok": true, "ruta": dest}


static func tokenizar(cmd: String) -> Array[String]:
	var tokens: Array[String] = []
	var actual: String = ""
	var en_simple: bool = false
	var en_doble: bool = false
	var escape: bool = false
	var tiene_contenido: bool = false
	for i: int in range(cmd.length()):
		var ch: String = cmd[i]
		if escape:
			actual += ch
			escape = false
			tiene_contenido = true
			continue
		if ch == "\\" and not en_simple:
			escape = true
			continue
		if ch == "'" and not en_doble:
			en_simple = not en_simple
			tiene_contenido = true
			continue
		if ch == "\"" and not en_simple:
			en_doble = not en_doble
			tiene_contenido = true
			continue
		if not en_simple and not en_doble and (ch == " " or ch == "\t"):
			if tiene_contenido:
				tokens.append(actual)
				actual = ""
				tiene_contenido = false
			continue
		actual += ch
		tiene_contenido = true
	if tiene_contenido:
		tokens.append(actual)
	return tokens


static func dividir_tuberias(linea: String) -> Dictionary:
	var etapas: Array[String] = []
	var actual: String = ""
	var en_simple: bool = false
	var en_doble: bool = false
	var escape: bool = false
	for i: int in range(linea.length()):
		var ch: String = linea[i]
		if escape:
			actual += ch
			escape = false
			continue
		if ch == "\\" and not en_simple:
			escape = true
			actual += ch
			continue
		if ch == "'" and not en_doble:
			en_simple = not en_simple
			actual += ch
			continue
		if ch == "\"" and not en_simple:
			en_doble = not en_doble
			actual += ch
			continue
		if ch == "|" and not en_simple and not en_doble:
			var limpio: String = actual.strip_edges()
			if limpio.is_empty():
				return {"ok": false, "error": "bash: error de sintaxis cerca del elemento inesperado '|'"}
			etapas.append(limpio)
			actual = ""
			continue
		actual += ch
	var ultimo: String = actual.strip_edges()
	if ultimo.is_empty():
		return {"ok": false, "error": "bash: error de sintaxis cerca del elemento inesperado '|'"}
	etapas.append(ultimo)
	return {"ok": true, "etapas": etapas}


static func extraer_redireccion(segmento: String) -> Dictionary:
	var en_simple: bool = false
	var en_doble: bool = false
	var escape: bool = false
	var idx_redir: int = -1
	var modo: String = ""
	for i: int in range(segmento.length()):
		var ch: String = segmento[i]
		if escape:
			escape = false
			continue
		if ch == "\\" and not en_simple:
			escape = true
			continue
		if ch == "'" and not en_doble:
			en_simple = not en_simple
			continue
		if ch == "\"" and not en_simple:
			en_doble = not en_doble
			continue
		if not en_simple and not en_doble and ch == ">":
			idx_redir = i
			if i + 1 < segmento.length() and segmento[i + 1] == ">":
				modo = ">>"
			else:
				modo = ">"
			break
	if idx_redir == -1:
		return {"ok": true, "cmd": segmento.strip_edges(), "modo": "", "destino": ""}
	var cmd_parte: String = segmento.substr(0, idx_redir).strip_edges()
	var dest_raw: String = segmento.substr(idx_redir + modo.length()).strip_edges()
	var dest_tokens: Array[String] = tokenizar(dest_raw)
	if dest_tokens.is_empty():
		return {"ok": false, "error": "bash: error de sintaxis cerca del elemento inesperado 'newline'"}
	return {"ok": true, "cmd": cmd_parte, "modo": modo, "destino": dest_tokens[0]}


static func tiene_operadores_shell(linea: String) -> bool:
	var en_simple: bool = false
	var en_doble: bool = false
	var escape: bool = false
	for i: int in range(linea.length()):
		var ch: String = linea[i]
		if escape:
			escape = false
			continue
		if ch == "\\" and not en_simple:
			escape = true
			continue
		if ch == "'" and not en_doble:
			en_simple = not en_simple
			continue
		if ch == "\"" and not en_simple:
			en_doble = not en_doble
			continue
		if not en_simple and not en_doble and (ch == "|" or ch == ">"):
			return true
	return false


static func listar_comandos_linux() -> Array[String]:
	return [
		"pwd", "ls", "cd", "cat", "head", "tail", "find", "tree", "clear", "history",
		"echo", "touch", "mkdir", "rm", "cp", "mv",
		"grep", "wc", "sort", "uniq", "diff", "strings", "base64", "tr", "rot13", "md5sum", "sha256sum", "exiftool",
		"file", "cut", "stat", "date", "traceroute",
		"whoami", "id", "hostname", "uname", "ps", "kill", "ip", "ifconfig",
		"ping", "nmap", "netstat", "ss", "ufw", "iptables", "crontab", "env", "sudo", "chmod", "chown",
	]


static func es_comando_linux(nombre: String) -> bool:
	return listar_comandos_linux().has(nombre)


func ejecutar_linea(linea: String) -> Dictionary:
	var limpia: String = linea.strip_edges()
	if limpia.is_empty():
		return {"ok": true, "stdout": "", "stderr": "", "clear": false, "eventos": []}
	historial.append(limpia)
	if historial.size() > 200:
		historial.pop_front()

	var bloques: Array[Dictionary] = _dividir_encadenado(limpia)
	if bloques.size() > 1:
		var out_acc: String = ""
		var err_acc: String = ""
		var limpiar_acc: bool = false
		var ev_acc: Array[Dictionary] = []
		var ok_acc: bool = true
		var omitir_siguiente: bool = false
		for bloque: Dictionary in bloques:
			if omitir_siguiente:
				if str(bloque.get("sep_prev", ";")) == "&&":
					continue
				omitir_siguiente = false
			var r_b: Dictionary = _ejecutar_pipeline_simple(str(bloque.get("cmd", "")))
			out_acc += str(r_b.get("stdout", ""))
			err_acc += str(r_b.get("stderr", ""))
			if bool(r_b.get("clear", false)):
				limpiar_acc = true
			for ev: Variant in r_b.get("eventos", []):
				if ev is Dictionary:
					ev_acc.append(ev as Dictionary)
			var ok_b: bool = bool(r_b.get("ok", false))
			ok_acc = ok_b
			if not ok_b:
				omitir_siguiente = true
		return {"ok": ok_acc, "stdout": out_acc, "stderr": err_acc, "clear": limpiar_acc, "eventos": ev_acc}

	return _ejecutar_pipeline_simple(limpia)


func _dividir_encadenado(linea: String) -> Array[Dictionary]:
	var partes: Array[Dictionary] = []
	var actual: String = ""
	var sep_prev: String = ""
	var en_comilla: String = ""
	var escape: bool = false
	var i: int = 0
	var n: int = linea.length()
	while i < n:
		var ch: String = linea[i]
		if escape:
			actual += ch
			escape = false
			i += 1
			continue
		if ch == "\\" and en_comilla != "'":
			actual += ch
			escape = true
			i += 1
			continue
		if en_comilla.is_empty():
			if ch == "\"" or ch == "'":
				en_comilla = ch
				actual += ch
			elif ch == "&" and i + 1 < n and linea[i + 1] == "&":
				var seg: String = actual.strip_edges()
				if not seg.is_empty():
					partes.append({"cmd": seg, "sep_prev": sep_prev})
				actual = ""
				sep_prev = "&&"
				i += 1
			elif ch == ";":
				var seg_s: String = actual.strip_edges()
				if not seg_s.is_empty():
					partes.append({"cmd": seg_s, "sep_prev": sep_prev})
				actual = ""
				sep_prev = ";"
			else:
				actual += ch
		else:
			actual += ch
			if ch == en_comilla:
				en_comilla = ""
		i += 1
	var ultimo: String = actual.strip_edges()
	if not ultimo.is_empty():
		partes.append({"cmd": ultimo, "sep_prev": sep_prev})
	return partes


func _expandir_globs_args(cmd: String, args: Array[String]) -> Array[String]:
	if args.is_empty() or cmd in ["echo", "printf"]:
		return args
	var out: Array[String] = []
	var omitir_siguiente: bool = false
	var grep_vio_patron: bool = false
	for i: int in range(args.size()):
		var a: String = args[i]
		if omitir_siguiente:
			out.append(a)
			omitir_siguiente = false
			continue
		if cmd == "find" and a in ["-name", "-iname", "-path"]:
			out.append(a)
			omitir_siguiente = true
			continue
		if cmd == "grep" and not a.begins_with("-") and not grep_vio_patron:
			grep_vio_patron = true
			out.append(a)
			continue
		if cmd == "awk" and i == 0 and not a.begins_with("-"):
			out.append(a)
			continue
		if cmd == "awk" and a == "-F":
			out.append(a)
			omitir_siguiente = true
			continue
		if (a.contains("*") or a.contains("?")) and not a.begins_with("-"):
			var hits: Array[String] = _expandir_glob_token(a)
			if hits.is_empty():
				out.append(a)
			else:
				for h: String in hits:
					out.append(h)
		else:
			out.append(a)
	return out


func _expandir_glob_token(tok: String) -> Array[String]:
	var last_slash: int = tok.rfind("/")
	var dir_pref: String = tok.substr(0, last_slash + 1) if last_slash != -1 else ""
	var patron: String = tok.substr(last_slash + 1) if last_slash != -1 else tok
	var dir_abs: String = normalizar_ruta(dir_pref) if not dir_pref.is_empty() else cwd
	if not _nodos.has(dir_abs) or str((_nodos[dir_abs] as Dictionary).get("tipo", "")) != "dir":
		return []
	var incluir_ocultos: bool = patron.begins_with(".")
	var pref_abs: String = "/" if dir_abs == "/" else (dir_abs + "/")
	var hits: Array[String] = []
	for k: Variant in _nodos.keys():
		var rk: String = str(k)
		if not rk.begins_with(pref_abs):
			continue
		var resto: String = rk.substr(pref_abs.length())
		if resto.is_empty() or resto.contains("/"):
			continue
		if not incluir_ocultos and resto.begins_with("."):
			continue
		if resto.match(patron):
			hits.append(dir_pref + resto)
	hits.sort()
	return hits


func _ejecutar_pipeline_simple(limpia: String) -> Dictionary:
	var div: Dictionary = dividir_tuberias(limpia)
	if not bool(div["ok"]):
		return {"ok": false, "stdout": "", "stderr": str(div["error"]) + "\n", "clear": false, "eventos": []}

	var etapas: Array[String] = div["etapas"]
	var redir_modo: String = ""
	var redir_dest: String = ""
	var redir_final: Dictionary = extraer_redireccion(etapas[etapas.size() - 1])
	if not bool(redir_final["ok"]):
		return {"ok": false, "stdout": "", "stderr": str(redir_final["error"]) + "\n", "clear": false, "eventos": []}
	etapas[etapas.size() - 1] = str(redir_final["cmd"])
	redir_modo = str(redir_final["modo"])
	redir_dest = str(redir_final["destino"])

	var buffer_pipe: String = ""
	var stderr_total: String = ""
	var limpiar: bool = false
	var eventos: Array[Dictionary] = []
	var ok_total: bool = true

	for i: int in range(etapas.size()):
		var res_etapa: Dictionary = _ejecutar_comando_simple(etapas[i], buffer_pipe, i > 0)
		if bool(res_etapa.get("clear", false)):
			limpiar = true
		var err_e: String = str(res_etapa.get("stderr", ""))
		if not err_e.is_empty():
			stderr_total += err_e
		if not bool(res_etapa.get("ok", false)):
			ok_total = false
		buffer_pipe = str(res_etapa.get("stdout", ""))
		for ev: Variant in res_etapa.get("eventos", []):
			if ev is Dictionary:
				eventos.append(ev as Dictionary)

	if not redir_modo.is_empty():
		if not ok_total:
			return {"ok": false, "stdout": "", "stderr": stderr_total, "clear": limpiar, "eventos": eventos}
		var w_res: Dictionary = escribir_archivo(redir_dest, buffer_pipe, redir_modo == ">>")
		if not bool(w_res["ok"]):
			return {"ok": false, "stdout": "", "stderr": stderr_total + str(w_res["error"]) + "\n", "clear": limpiar, "eventos": eventos}
		eventos.append({"tipo": "archivo_escrito", "ruta": str(w_res["ruta"]), "modo": redir_modo})
		return {"ok": ok_total, "stdout": "", "stderr": stderr_total, "clear": limpiar, "eventos": eventos}

	return {"ok": ok_total, "stdout": buffer_pipe, "stderr": stderr_total, "clear": limpiar, "eventos": eventos}


func _ejecutar_comando_simple(cmd_str: String, stdin: String, viene_de_pipe: bool) -> Dictionary:
	var tokens: Array[String] = tokenizar(cmd_str)
	if tokens.is_empty():
		return {"ok": true, "stdout": "", "stderr": "", "clear": false, "eventos": []}
	var cmd: String = tokens[0]
	var args: Array[String] = []
	for i: int in range(1, tokens.size()):
		args.append(tokens[i])
	var es_sudo: bool = false
	if cmd == "sudo":
		if args.is_empty():
			return {"ok": false, "stdout": "", "stderr": "uso: sudo <comando> [argumentos]\n", "eventos": []}
		es_sudo = true
		cmd = args[0]
		args = args.slice(1)

	args = _expandir_globs_args(cmd, args)
	if comandos_extra_handler.is_valid():
		var res_extra: Variant = comandos_extra_handler.call(cmd, args, stdin, viene_de_pipe, es_sudo)
		if res_extra is Dictionary and not (res_extra as Dictionary).is_empty():
			return res_extra as Dictionary

	match cmd:
		"clear":
			return {"ok": true, "stdout": "", "stderr": "", "clear": true, "eventos": []}
		"pwd":
			return {"ok": true, "stdout": cwd + "\n", "stderr": "", "eventos": []}
		"history":
			return _cmd_history(args)
		"echo":
			return _cmd_echo(args)
		"cd":
			return _cmd_cd(args)
		"ls":
			return _cmd_ls(args)
		"cat":
			return _cmd_cat(args, stdin, viene_de_pipe)
		"head":
			return _cmd_head_tail(args, stdin, viene_de_pipe, true)
		"tail":
			return _cmd_head_tail(args, stdin, viene_de_pipe, false)
		"find":
			return _cmd_find(args)
		"tree":
			return _cmd_tree(args)
		"touch":
			return _cmd_touch(args)
		"mkdir":
			return _cmd_mkdir(args)
		"rm":
			return _cmd_rm(args, es_sudo)
		"cp":
			return _cmd_cp(args)
		"mv":
			return _cmd_mv(args)
		"grep":
			return _cmd_grep(args, stdin, viene_de_pipe)
		"wc":
			return _cmd_wc(args, stdin, viene_de_pipe)
		"sort":
			return _cmd_sort(args, stdin, viene_de_pipe)
		"uniq":
			return _cmd_uniq(args, stdin, viene_de_pipe)
		"diff":
			return _cmd_diff(args)
		"cut":
			return _cmd_cut(args, stdin, viene_de_pipe)
		"awk":
			return _cmd_awk(args, stdin, viene_de_pipe)
		"strings":
			return _cmd_strings(args, stdin, viene_de_pipe)
		"base64":
			return _cmd_base64(args, stdin, viene_de_pipe)
		"tr":
			return _cmd_tr(args, stdin, viene_de_pipe)
		"rot13":
			return _cmd_rot13(args, stdin, viene_de_pipe)
		"md5sum":
			return _cmd_hash(args, stdin, viene_de_pipe, HashingContext.HASH_MD5)
		"sha256sum":
			return _cmd_hash(args, stdin, viene_de_pipe, HashingContext.HASH_SHA256)
		"stat":
			return _cmd_stat(args)
		"file":
			return _cmd_file(args)
		"exiftool":
			return _cmd_exiftool(args)
		"whoami":
			return {"ok": true, "stdout": ("root" if es_sudo else usuario_actual) + "\n", "stderr": "", "eventos": []}
		"id":
			if es_sudo:
				return {"ok": true, "stdout": "uid=0(root) gid=0(root) grupos=0(root)\n", "stderr": "", "eventos": []}
			var uid_act: int = _obtener_uid_gid(usuario_actual)
			var partes_g: PackedStringArray = PackedStringArray()
			for g: String in grupos_actuales:
				partes_g.append("%d(%s)" % [_obtener_uid_gid(g), g])
			return {"ok": true, "stdout": "uid=%d(%s) gid=%d(%s) grupos=%s\n" % [uid_act, usuario_actual, uid_act, usuario_actual, ",".join(partes_g)], "stderr": "", "eventos": []}
		"hostname":
			return {"ok": true, "stdout": host + "\n", "stderr": "", "eventos": []}
		"uname":
			if args.has("-a"):
				return {"ok": true, "stdout": "Linux %s %s\n" % [host, ComandosArchDataScript.KERNEL_FULL], "stderr": "", "eventos": []}
			if args.has("-r"):
				return {"ok": true, "stdout": ComandosArchDataScript.KERNEL_VERSION + "\n", "stderr": "", "eventos": []}
			if args.has("-m"):
				return {"ok": true, "stdout": "x86_64\n", "stderr": "", "eventos": []}
			if args.has("-n"):
				return {"ok": true, "stdout": host + "\n", "stderr": "", "eventos": []}
			if args.has("-o"):
				return {"ok": true, "stdout": "GNU/Linux\n", "stderr": "", "eventos": []}
			return {"ok": true, "stdout": "Linux\n", "stderr": "", "eventos": []}
		"date":
			return {"ok": true, "stdout": Time.get_datetime_string_from_system().replace("T", " ") + " UTC\n", "stderr": "", "eventos": []}
		"env":
			var lineas_env: PackedStringArray = PackedStringArray()
			for k: Variant in entorno.keys():
				lineas_env.append("%s=%s" % [str(k), str(entorno[k])])
			return {"ok": true, "stdout": "\n".join(lineas_env) + "\n", "stderr": "", "eventos": []}
		"ps":
			return _cmd_ps(args)
		"kill":
			return _cmd_kill(args, es_sudo)
		"ip", "ifconfig":
			return _cmd_ip(cmd, args)
		"ping":
			return _cmd_ping(args)
		"traceroute":
			return _cmd_traceroute(args)
		"nmap":
			return _cmd_nmap(args, es_sudo)
		"netstat", "ss":
			return _cmd_netstat(cmd)
		"ufw":
			return _cmd_ufw(args, es_sudo)
		"iptables":
			return _cmd_iptables(args, es_sudo)
		"crontab":
			return _cmd_crontab(args)
		"chmod":
			return _cmd_chmod(args, es_sudo)
		"chown":
			return _cmd_chown(args, es_sudo)
		"test_dia":
			return _cmd_test_dia(args)
		"test_fin_dia", "test_maestro":
			return _cmd_test_fin_dia(args)
		"test_finales", "test_final":
			return _cmd_test_finales(args)
		_:
			var res_prio: Variant = _arch_data.ejecutar_prioritario(cmd, args, usuario_actual, host, es_sudo, procesos)
			if res_prio is Dictionary:
				return res_prio as Dictionary
			var res_cat: Variant = _arch_data.obtener_respuesta_catalogo(cmd, args)
			if res_cat is Dictionary:
				return res_cat as Dictionary
			var cmd_lower: String = cmd.to_lower()
			if cmd != cmd_lower and _arch_data.es_comando_conocido(cmd_lower):
				return {"ok": false, "stdout": "", "stderr": "bash: %s: orden no encontrada — Linux distingue mayúsculas y minúsculas; prueba con '%s'\n" % [cmd, cmd_lower], "eventos": []}
			return {"ok": false, "stdout": "", "stderr": "bash: %s: orden no encontrada\n" % cmd, "eventos": []}


func _cmd_history(args: Array[String]) -> Dictionary:
	if args.has("-c"):
		historial.clear()
		return {"ok": true, "stdout": "", "stderr": "", "eventos": []}
	var lines: PackedStringArray = PackedStringArray()
	for i: int in range(historial.size()):
		lines.append(" %4d  %s" % [i + 1, historial[i]])
	return {"ok": true, "stdout": "\n".join(lines) + "\n", "stderr": "", "eventos": []}


func _cmd_echo(args: Array[String]) -> Dictionary:
	var sin_salto: bool = false
	var start: int = 0
	if not args.is_empty() and args[0] == "-n":
		sin_salto = true
		start = 1
	var regex_var: RegEx = RegEx.new()
	regex_var.compile("\\$(?:\\{([A-Za-z_][A-Za-z0-9_]*)\\}|([A-Za-z_][A-Za-z0-9_]*))")
	var out_parts: PackedStringArray = PackedStringArray()
	for i: int in range(start, args.size()):
		var t: String = args[i]
		var res_str: String = ""
		var pos: int = 0
		for m: RegExMatch in regex_var.search_all(t):
			res_str += t.substr(pos, m.get_start() - pos)
			var var_name: String = m.get_string(1) if not m.get_string(1).is_empty() else m.get_string(2)
			res_str += str(entorno.get(var_name, ""))
			pos = m.get_end()
		res_str += t.substr(pos)
		out_parts.append(res_str)
	return {"ok": true, "stdout": " ".join(out_parts) + ("" if sin_salto else "\n"), "stderr": "", "eventos": []}


func _cmd_cd(args: Array[String]) -> Dictionary:
	var destino_raw: String = home_dir if args.is_empty() else args[0]
	var destino: String = prev_cwd if destino_raw == "-" else normalizar_ruta(destino_raw)
	if not _nodos.has(destino):
		return {"ok": false, "stdout": "", "stderr": "bash: cd: %s: No existe el fichero o el directorio\n" % destino_raw, "eventos": []}
	if str((_nodos[destino] as Dictionary)["tipo"]) != "dir":
		return {"ok": false, "stdout": "", "stderr": "bash: cd: %s: No es un directorio\n" % destino_raw, "eventos": []}
	if not _tiene_permiso_acceso(destino, "x"):
		return {"ok": false, "stdout": "", "stderr": "bash: cd: %s: Permission denied\n" % destino_raw, "eventos": []}
	prev_cwd = cwd
	cwd = destino
	entorno["PWD"] = cwd
	entorno["OLDPWD"] = prev_cwd
	return {"ok": true, "stdout": (cwd + "\n") if destino_raw == "-" else "", "stderr": "", "eventos": []}


func _cmd_ls(args: Array[String]) -> Dictionary:
	var largo: bool = false
	var ocultos: bool = false
	var humano: bool = false
	var rutas: Array[String] = []
	for a: String in args:
		if a.begins_with("-") and a.length() > 1:
			if a.contains("l"):
				largo = true
			if a.contains("a"):
				ocultos = true
			if a.contains("h"):
				humano = true
		else:
			rutas.append(a)
	if rutas.size() > 1:
		var out_multi: PackedStringArray = PackedStringArray()
		var err_multi: String = ""
		var ok_multi: bool = true
		for r_m: String in rutas:
			var sub_args: Array[String] = []
			if largo:
				sub_args.append("-l")
			if ocultos:
				sub_args.append("-a")
			if humano:
				sub_args.append("-h")
			sub_args.append(r_m)
			var r_sub: Dictionary = _cmd_ls(sub_args)
			if not bool(r_sub.get("ok", false)):
				ok_multi = false
				err_multi += str(r_sub.get("stderr", ""))
			else:
				var so_sub: String = str(r_sub.get("stdout", "")).trim_suffix("\n")
				if not so_sub.is_empty():
					out_multi.append(so_sub)
		return {"ok": ok_multi, "stdout": ("\n".join(out_multi) + "\n") if not out_multi.is_empty() else "", "stderr": err_multi, "eventos": []}
	var objetivo: String = cwd if rutas.is_empty() else normalizar_ruta(rutas[0])
	if not _nodos.has(objetivo):
		return {"ok": false, "stdout": "", "stderr": "ls: no se puede acceder a '%s': No existe el fichero o el directorio\n" % objetivo, "eventos": []}
	if not _tiene_permiso_acceso(objetivo, "r"):
		return {"ok": false, "stdout": "", "stderr": "ls: cannot open directory '%s': Permission denied\n" % objetivo, "eventos": []}
	if str((_nodos[objetivo] as Dictionary)["tipo"]) == "file":
		var n: Dictionary = _nodos[objetivo] as Dictionary
		if largo:
			return {
				"ok": true,
				"stdout": "%s 1 %-8s %-8s %5s %s %s\n" % [
					str(n["permisos"]),
					str(n["owner"]),
					str(n["group"]),
					_formatear_tam(str(n["contenido"]).length(), humano),
					str(n["mtime"]),
					objetivo.get_file(),
				],
				"stderr": "",
				"eventos": [],
			}
		return {"ok": true, "stdout": objetivo.get_file() + "\n", "stderr": "", "eventos": []}
	var hijos: Array[Dictionary] = _listar_hijos(objetivo, ocultos)
	var out: PackedStringArray = PackedStringArray()
	if largo:
		out.append("total %d" % hijos.size())
	for h: Dictionary in hijos:
		if largo:
			out.append("%s %d %-8s %-8s %5s %s %s" % [
				str(h["permisos"]),
				int(h.get("enlaces", 1)),
				str(h["owner"]),
				str(h["group"]),
				_formatear_tam(int(h["size"]), humano),
				str(h["mtime"]),
				str(h["nombre"]),
			])
		else:
			out.append(str(h["nombre"]) + ("/" if str(h["tipo"]) == "dir" else ""))
	return {"ok": true, "stdout": ("\n".join(out) + "\n") if not out.is_empty() else "", "stderr": "", "eventos": []}


func _formatear_tam(bytes: int, humano: bool) -> String:
	if not humano:
		return str(bytes)
	if bytes >= 1048576:
		return "%.1fM" % (float(bytes) / 1048576.0)
	if bytes >= 1024:
		return "%.1fK" % (float(bytes) / 1024.0)
	return "%dB" % bytes


func _cmd_cat(args: Array[String], stdin: String, viene_de_pipe: bool) -> Dictionary:
	var numerar: bool = false
	var rutas: Array[String] = []
	for a: String in args:
		if a == "-n":
			numerar = true
		else:
			rutas.append(a)
	var salida: String = ""
	var errores: String = ""
	var ok: bool = true
	if rutas.is_empty():
		if viene_de_pipe:
			salida = stdin
		else:
			return {"ok": false, "stdout": "", "stderr": "cat: falta un operando de archivo. Uso: cat <archivo>\n", "eventos": []}
	else:
		for r: String in rutas:
			var abs_r: String = normalizar_ruta(r)
			var lec: Dictionary = _leer_contenido_archivo(abs_r)
			if bool(lec["ok"]):
				salida += str(lec["contenido"])
			else:
				ok = false
				errores += "cat: %s\n" % str(lec["error"])
	if numerar and not salida.is_empty():
		var ls_arr: PackedStringArray = salida.trim_suffix("\n").split("\n")
		var num_arr: PackedStringArray = PackedStringArray()
		for i: int in range(ls_arr.size()):
			num_arr.append("%6d\t%s" % [i + 1, ls_arr[i]])
		salida = "\n".join(num_arr) + "\n"
	return {"ok": ok, "stdout": salida, "stderr": errores, "eventos": []}


func _cmd_head_tail(args: Array[String], stdin: String, viene_de_pipe: bool, es_head: bool) -> Dictionary:
	var n: int = 10
	var rutas: Array[String] = []
	var i: int = 0
	while i < args.size():
		var a: String = args[i]
		if a == "-n" and i + 1 < args.size() and args[i + 1].is_valid_int():
			n = clampi(args[i + 1].to_int(), 1, 500)
			i += 2
			continue
		if a.begins_with("-n") and a.length() > 2 and a.substr(2).is_valid_int():
			n = clampi(a.substr(2).to_int(), 1, 500)
			i += 1
			continue
		if a.begins_with("-") and a.substr(1).is_valid_int():
			n = clampi(a.substr(1).to_int(), 1, 500)
			i += 1
			continue
		rutas.append(a)
		i += 1
	var contenido: String = stdin if (rutas.is_empty() and viene_de_pipe) else ""
	if not rutas.is_empty():
		var lec: Dictionary = _leer_contenido_archivo(normalizar_ruta(rutas[0]))
		if not bool(lec["ok"]):
			return {"ok": false, "stdout": "", "stderr": "%s: %s\n" % ["head" if es_head else "tail", str(lec["error"])], "eventos": []}
		contenido = str(lec["contenido"])
	var lineas: PackedStringArray = contenido.trim_suffix("\n").split("\n") if not contenido.is_empty() else PackedStringArray()
	var corte: PackedStringArray = PackedStringArray()
	if es_head:
		for k: int in range(mini(n, lineas.size())):
			corte.append(lineas[k])
	else:
		var ini: int = maxi(0, lineas.size() - n)
		for k: int in range(ini, lineas.size()):
			corte.append(lineas[k])
	return {"ok": true, "stdout": ("\n".join(corte) + "\n") if not corte.is_empty() else "", "stderr": "", "eventos": []}


func _cmd_find(args: Array[String]) -> Dictionary:
	var base: String = cwd
	var patron: String = ""
	var tipo_filtro: String = ""
	var i: int = 0
	if i < args.size() and not args[i].begins_with("-"):
		base = normalizar_ruta(args[i])
		i += 1
	while i < args.size():
		if args[i] == "-name" and i + 1 < args.size():
			patron = args[i + 1]
			i += 2
		elif args[i] == "-type" and i + 1 < args.size():
			tipo_filtro = args[i + 1]
			i += 2
		else:
			i += 1
	if not _nodos.has(base):
		return {"ok": false, "stdout": "", "stderr": "find: '%s': No existe el fichero o el directorio\n" % base, "eventos": []}
	if not _tiene_permiso_acceso(base, "r"):
		return {"ok": false, "stdout": "", "stderr": "find: '%s': Permission denied\n" % base, "eventos": []}
	var prefijo: String = "/" if base == "/" else (base + "/")
	var hits: Array[String] = []
	for k: Variant in _nodos.keys():
		var r: String = str(k)
		if r != base and not r.begins_with(prefijo):
			continue
		if not _tiene_permiso_acceso(r, "r"):
			continue
		var tipo_n: String = str((_nodos[r] as Dictionary)["tipo"])
		if tipo_filtro == "f" and tipo_n != "file":
			continue
		if tipo_filtro == "d" and tipo_n != "dir":
			continue
		if not patron.is_empty() and not r.get_file().matchn(patron):
			continue
		hits.append(r)
	if base == home_dir or home_dir.begins_with(prefijo):
		for arch_ext: String in _obtener_archivos_externos():
			if tipo_filtro == "d":
				continue
			if not patron.is_empty() and not arch_ext.matchn(patron):
				continue
			var r_ext: String = home_dir + "/" + arch_ext
			if not hits.has(r_ext):
				hits.append(r_ext)
	hits.sort()
	return {"ok": true, "stdout": ("\n".join(hits) + "\n") if not hits.is_empty() else "", "stderr": "", "eventos": []}


func _cmd_tree(args: Array[String]) -> Dictionary:
	var base: String = cwd if args.is_empty() else normalizar_ruta(args[0])
	if not _nodos.has(base) or str((_nodos[base] as Dictionary)["tipo"]) != "dir":
		return {"ok": false, "stdout": "", "stderr": "%s [error al abrir el directorio]\n" % base, "eventos": []}
	if not _tiene_permiso_acceso(base, "r"):
		return {"ok": false, "stdout": "", "stderr": "tree: %s: Permission denied\n" % base, "eventos": []}
	var lineas: PackedStringArray = PackedStringArray([base])
	_construir_tree(base, "", lineas)
	return {"ok": true, "stdout": "\n".join(lineas) + "\n", "stderr": "", "eventos": []}


func _construir_tree(dir_abs: String, prefijo: String, lineas: PackedStringArray) -> void:
	var hijos: Array[Dictionary] = _listar_hijos(dir_abs, false)
	for i: int in range(hijos.size()):
		var h: Dictionary = hijos[i]
		var ultimo: bool = i == hijos.size() - 1
		var rama: String = "└── " if ultimo else "├── "
		lineas.append(prefijo + rama + str(h["nombre"]))
		if str(h["tipo"]) == "dir":
			var sub_ruta: String = ("/" if dir_abs == "/" else dir_abs + "/") + str(h["nombre"])
			_construir_tree(sub_ruta, prefijo + ("    " if ultimo else "│   "), lineas)


func _cmd_touch(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return {"ok": false, "stdout": "", "stderr": "touch: falta un operando de archivo\n", "eventos": []}
	for a: String in args:
		var abs_r: String = normalizar_ruta(a)
		if _nodos.has(abs_r):
			(_nodos[abs_r] as Dictionary)["mtime"] = Time.get_datetime_string_from_system().substr(0, 16).replace("T", " ")
		else:
			var w: Dictionary = escribir_archivo(a, "", false)
			if not bool(w["ok"]):
				return {"ok": false, "stdout": "", "stderr": str(w["error"]) + "\n", "eventos": []}
	return {"ok": true, "stdout": "", "stderr": "", "eventos": []}


func _cmd_mkdir(args: Array[String]) -> Dictionary:
	var padres: bool = false
	var rutas: Array[String] = []
	for a: String in args:
		if a == "-p":
			padres = true
		else:
			rutas.append(a)
	if rutas.is_empty():
		return {"ok": false, "stdout": "", "stderr": "mkdir: falta un operando\n", "eventos": []}
	for r: String in rutas:
		var abs_r: String = normalizar_ruta(r)
		if _nodos.has(abs_r):
			if not padres:
				return {"ok": false, "stdout": "", "stderr": "mkdir: no se puede crear el directorio '%s': El fichero ya existe\n" % r, "eventos": []}
			continue
		var padre: String = abs_r.get_base_dir()
		if padre.is_empty():
			padre = "/"
		if not padres and (not _nodos.has(padre) or str((_nodos[padre] as Dictionary)["tipo"]) != "dir"):
			return {"ok": false, "stdout": "", "stderr": "mkdir: no se puede crear el directorio '%s': No existe el fichero o el directorio\n" % r, "eventos": []}
		if _nodos.has(padre) and bool((_nodos[padre] as Dictionary).get("readonly", false)):
			return {"ok": false, "stdout": "", "stderr": "mkdir: '%s': Permiso denegado\n" % r, "eventos": []}
		_asegurar_dir(abs_r)
	return {"ok": true, "stdout": "", "stderr": "", "eventos": []}


func _cmd_rm(args: Array[String], es_sudo: bool) -> Dictionary:
	var recursivo: bool = false
	var force: bool = false
	var verbose: bool = false
	var rutas: Array[String] = []
	for a: String in args:
		if a == "--force":
			force = true
		elif a == "--recursive":
			recursivo = true
		elif a == "--verbose":
			verbose = true
		elif a == "--interactive":
			pass
		elif a.begins_with("-") and a.length() > 1 and not a.begins_with("--"):
			if a.contains("r") or a.contains("R"):
				recursivo = true
			if a.contains("f"):
				force = true
			if a.contains("v"):
				verbose = true
		else:
			rutas.append(a)
	if rutas.is_empty():
		return {"ok": false, "stdout": "", "stderr": "rm: falta un operando\n", "eventos": []}
	var salida_v: PackedStringArray = PackedStringArray()
	var tiene_privilegios_root: bool = es_sudo or usuario_actual == "root"
	for r: String in rutas:
		var abs_r: String = normalizar_ruta(r)
		if abs_r in ["/", "/etc", "/var", "/home"]:
			return {"ok": false, "stdout": "", "stderr": "rm: operación bloqueada sobre '%s'\n" % abs_r, "eventos": []}
		if rutas_protegidas.has(abs_r):
			return {"ok": false, "stdout": "", "stderr": "rm: '%s': archivo crítico protegido contra eliminación\n" % r, "eventos": []}
		if not _nodos.has(abs_r):
			if not force:
				return {"ok": false, "stdout": "", "stderr": "rm: no se puede borrar '%s': No existe el fichero o el directorio\n" % r, "eventos": []}
			continue
		var n: Dictionary = _nodos[abs_r] as Dictionary
		var padre_rm: String = abs_r.get_base_dir()
		if padre_rm.is_empty():
			padre_rm = "/"
		if not tiene_privilegios_root:
			if bool(n.get("readonly", false)) or not _tiene_permiso_acceso(abs_r, "w") or not _tiene_permiso_acceso(padre_rm, "w"):
				return {"ok": false, "stdout": "", "stderr": "rm: '%s': Permission denied\n" % r, "eventos": []}
		if str(n["tipo"]) == "dir" and not recursivo:
			return {"ok": false, "stdout": "", "stderr": "rm: no se puede borrar '%s': Es un directorio\n" % r, "eventos": []}
		if str(n["tipo"]) == "dir":
			var pref: String = abs_r + "/"
			var borrar: Array[String] = []
			for k: Variant in _nodos.keys():
				var ks: String = str(k)
				if ks == abs_r or ks.begins_with(pref):
					if rutas_protegidas.has(ks):
						return {"ok": false, "stdout": "", "stderr": "rm: '%s': contiene un archivo crítico protegido\n" % r, "eventos": []}
					if not tiene_privilegios_root:
						var nk: Dictionary = _nodos[ks] as Dictionary
						if bool(nk.get("readonly", false)) or not _tiene_permiso_acceso(ks, "w"):
							return {"ok": false, "stdout": "", "stderr": "rm: '%s': Permission denied\n" % ks, "eventos": []}
					borrar.append(ks)
			for bk: String in borrar:
				_nodos.erase(bk)
				if verbose:
					salida_v.append("eliminado '%s'" % bk)
		else:
			_nodos.erase(abs_r)
			if verbose:
				salida_v.append("eliminado '%s'" % r)
	return {"ok": true, "stdout": ("\n".join(salida_v) + "\n") if not salida_v.is_empty() else "", "stderr": "", "eventos": []}


func _cmd_cp(args: Array[String]) -> Dictionary:
	var rutas: Array[String] = []
	for a: String in args:
		if not a.begins_with("-"):
			rutas.append(a)
	if rutas.size() < 2:
		return {"ok": false, "stdout": "", "stderr": "cp: falta el archivo de destino\n", "eventos": []}
	var orig: String = normalizar_ruta(rutas[0])
	var lec: Dictionary = _leer_contenido_archivo(orig)
	if not bool(lec["ok"]):
		return {"ok": false, "stdout": "", "stderr": "cp: %s\n" % str(lec["error"]), "eventos": []}
	var dest: String = normalizar_ruta(rutas[1])
	if _nodos.has(dest) and str((_nodos[dest] as Dictionary)["tipo"]) == "dir":
		dest = ("/" if dest == "/" else dest + "/") + orig.get_file()
	if _es_ruta_protegida_escritura(dest):
		return {"ok": false, "stdout": "", "stderr": "cp: '%s': archivo crítico protegido contra sobrescritura\n" % rutas[1], "eventos": []}
	var w: Dictionary = escribir_archivo(dest, str(lec["contenido"]), false)
	if not bool(w["ok"]):
		return {"ok": false, "stdout": "", "stderr": str(w["error"]) + "\n", "eventos": []}
	if _nodos.has(orig) and _nodos.has(dest):
		var nodo_orig: Dictionary = _nodos[orig] as Dictionary
		var nodo_dest: Dictionary = _nodos[dest] as Dictionary
		for meta_k: String in ["permisos", "readonly", "strings", "metadata", "size_real", "tipo_file", "tipo_mime", "descripcion"]:
			if nodo_orig.has(meta_k):
				var val: Variant = nodo_orig[meta_k]
				nodo_dest[meta_k] = val.duplicate(true) if (val is Dictionary or val is Array) else val
		_nodos[dest] = nodo_dest
	return {"ok": true, "stdout": "", "stderr": "", "eventos": [{"tipo": "archivo_copiado", "origen": orig, "destino": dest}]}


func _cmd_mv(args: Array[String]) -> Dictionary:
	var rutas: Array[String] = []
	for a: String in args:
		if not a.begins_with("-"):
			rutas.append(a)
	if rutas.size() < 2:
		return {"ok": false, "stdout": "", "stderr": "mv: falta el archivo de destino\n", "eventos": []}
	var orig: String = normalizar_ruta(rutas[0])
	if not _nodos.has(orig):
		return {"ok": false, "stdout": "", "stderr": "mv: no se puede efectuar `stat' sobre '%s': No existe el fichero o el directorio\n" % rutas[0], "eventos": []}
	if rutas_protegidas.has(orig) and str(rutas_protegidas[orig]) != "rm_only":
		return {"ok": false, "stdout": "", "stderr": "mv: '%s': archivo crítico protegido contra traslado o renombre\n" % rutas[0], "eventos": []}
	var nodo_orig: Dictionary = (_nodos[orig] as Dictionary).duplicate(true)
	if bool(nodo_orig.get("readonly", false)) or not _tiene_permiso_acceso(orig, "w"):
		return {"ok": false, "stdout": "", "stderr": "mv: '%s': Permiso denegado\n" % rutas[0], "eventos": []}
	var dest: String = normalizar_ruta(rutas[1])
	if _nodos.has(dest) and str((_nodos[dest] as Dictionary)["tipo"]) == "dir":
		dest = ("/" if dest == "/" else dest + "/") + orig.get_file()
	if orig == dest:
		return {"ok": true, "stdout": "", "stderr": "", "eventos": []}
	if str(nodo_orig.get("tipo", "file")) == "dir":
		if dest.begins_with(orig + "/"):
			return {"ok": false, "stdout": "", "stderr": "mv: no se puede mover '%s' a un subdirectorio de sí mismo '%s'\n" % [rutas[0], rutas[1]], "eventos": []}
		var padre_dest: String = dest.get_base_dir()
		if padre_dest.is_empty():
			padre_dest = "/"
		if not _nodos.has(padre_dest) or str((_nodos[padre_dest] as Dictionary)["tipo"]) != "dir":
			return {"ok": false, "stdout": "", "stderr": "mv: no se puede mover '%s' a '%s': No existe el fichero o el directorio\n" % [rutas[0], rutas[1]], "eventos": []}
		if bool((_nodos[padre_dest] as Dictionary).get("readonly", false)) or not _tiene_permiso_acceso(padre_dest, "w"):
			return {"ok": false, "stdout": "", "stderr": "mv: '%s': Permiso denegado\n" % rutas[1], "eventos": []}
		var pref_orig: String = orig + "/"
		var a_mover: Array[String] = []
		for k: Variant in _nodos.keys():
			var ks: String = str(k)
			if ks == orig or ks.begins_with(pref_orig):
				if rutas_protegidas.has(ks) and str(rutas_protegidas[ks]) != "rm_only":
					return {"ok": false, "stdout": "", "stderr": "mv: '%s': contiene un archivo crítico protegido\n" % rutas[0], "eventos": []}
				a_mover.append(ks)
		var copia_nodos: Dictionary = {}
		for km: String in a_mover:
			var nm: Dictionary = (_nodos[km] as Dictionary).duplicate(true)
			var nuevo_k: String = dest + km.substr(orig.length())
			copia_nodos[nuevo_k] = nm
			_nodos.erase(km)
		for nk: Variant in copia_nodos.keys():
			_nodos[str(nk)] = copia_nodos[nk]
		return {"ok": true, "stdout": "", "stderr": "", "eventos": [{"tipo": "archivo_movido", "origen": orig, "destino": dest}]}
	var cp_r: Dictionary = _cmd_cp(rutas)
	if not bool(cp_r["ok"]):
		return cp_r
	if _nodos.has(dest):
		var nodo_dest: Dictionary = _nodos[dest] as Dictionary
		nodo_dest["owner"] = str(nodo_orig.get("owner", usuario))
		nodo_dest["group"] = str(nodo_orig.get("group", usuario))
		for meta_k: String in ["permisos", "readonly", "strings", "metadata", "size_real", "tipo_file", "tipo_mime", "descripcion"]:
			if nodo_orig.has(meta_k):
				var val: Variant = nodo_orig[meta_k]
				nodo_dest[meta_k] = val.duplicate(true) if (val is Dictionary or val is Array) else val
		_nodos[dest] = nodo_dest
	_nodos.erase(orig)
	return {"ok": true, "stdout": "", "stderr": "", "eventos": [{"tipo": "archivo_movido", "origen": orig, "destino": dest}]}


func _cmd_grep(args: Array[String], stdin: String, viene_de_pipe: bool) -> Dictionary:
	var insensitive: bool = false
	var recursivo: bool = false
	var numerar: bool = false
	var invertir: bool = false
	var contar: bool = false
	var solo_archivos: bool = false
	var regex_mode: bool = false
	var posicionales: Array[String] = []
	for a: String in args:
		if a == "--ignore-case":
			insensitive = true
		elif a == "--recursive":
			recursivo = true
		elif a == "--line-number":
			numerar = true
		elif a == "--invert-match":
			invertir = true
		elif a == "--count":
			contar = true
		elif a == "--files-with-matches":
			solo_archivos = true
		elif a == "--extended-regexp":
			regex_mode = true
		elif a.begins_with("-") and a.length() > 1 and not a.begins_with("--"):
			if a.contains("i"):
				insensitive = true
			if a.contains("r") or a.contains("R"):
				recursivo = true
			if a.contains("n"):
				numerar = true
			if a.contains("v"):
				invertir = true
			if a.contains("c"):
				contar = true
			if a.contains("l"):
				solo_archivos = true
			if a.contains("E"):
				regex_mode = true
		else:
			posicionales.append(a)
	if posicionales.is_empty():
		return {"ok": false, "stdout": "", "stderr": "uso: grep [-i|-r|-n|-v|-c|-l|-E] <patron> [archivo...]\n", "eventos": []}

	var patron: String = posicionales[0]
	var pat_cmp: String = patron.to_lower() if insensitive else patron
	var regex: RegEx = null
	if regex_mode:
		regex = RegEx.new()
		var expr: String = ("(?i)" if insensitive else "") + patron
		var re_err: int = regex.compile(expr)
		if re_err != OK:
			return {"ok": false, "stdout": "", "stderr": "grep: expresión regular inválida '%s'\n" % patron, "eventos": []}
	var fuentes: Array[Dictionary] = []
	var eventos: Array[Dictionary] = []

	if posicionales.size() == 1:
		if viene_de_pipe:
			fuentes.append({"nombre": "", "contenido": stdin})
		else:
			return {"ok": false, "stdout": "", "stderr": "grep: falta archivo o entrada por tubería (|)\n", "eventos": []}
	else:
		var rutas: Array[String] = posicionales.slice(1)
		for r: String in rutas:
			var abs_r: String = normalizar_ruta(r)
			if recursivo and _nodos.has(abs_r) and str((_nodos[abs_r] as Dictionary)["tipo"]) == "dir":
				if not _tiene_permiso_acceso(abs_r, "r"):
					return {"ok": false, "stdout": "", "stderr": "grep: %s: Permission denied\n" % abs_r, "eventos": []}
				var pref: String = "/" if abs_r == "/" else (abs_r + "/")
				for k: Variant in _nodos.keys():
					var rk: String = str(k)
					if rk.begins_with(pref) and str((_nodos[rk] as Dictionary)["tipo"]) == "file":
						if not _tiene_permiso_acceso(rk, "r"):
							continue
						fuentes.append({"nombre": rk, "contenido": str((_nodos[rk] as Dictionary)["contenido"])})
				if abs_r == home_dir:
					for ext: String in _obtener_archivos_externos():
						var c_ext: Variant = lector_archivo_externo.call(ext) if lector_archivo_externo.is_valid() else ""
						if c_ext is String:
							fuentes.append({"nombre": ext, "contenido": str(c_ext)})
			else:
				var lec: Dictionary = _leer_contenido_archivo(abs_r)
				if not bool(lec["ok"]):
					return {"ok": false, "stdout": "", "stderr": "grep: %s\n" % str(lec["error"]), "eventos": []}
				fuentes.append({"nombre": r if (rutas.size() > 1 or solo_archivos) else "", "contenido": str(lec["contenido"])})
				eventos.append({"tipo": "grep", "archivo": abs_r.get_file(), "patron": patron})

	if posicionales.size() == 1 and viene_de_pipe:
		eventos.append({"tipo": "grep_pipe", "patron": patron})

	var out: PackedStringArray = PackedStringArray()
	var total_hits: int = 0
	for f: Dictionary in fuentes:
		var nombre_f: String = str(f["nombre"])
		var lines: PackedStringArray = str(f["contenido"]).trim_suffix("\n").split("\n") if not str(f["contenido"]).is_empty() else PackedStringArray()
		var hits_f: int = 0
		for idx: int in range(lines.size()):
			var ln: String = lines[idx]
			var coincide: bool = false
			if regex != null:
				coincide = regex.search(ln) != null
			else:
				var ln_cmp: String = ln.to_lower() if insensitive else ln
				coincide = ln_cmp.contains(pat_cmp)
			if invertir:
				coincide = not coincide
			if coincide:
				hits_f += 1
				total_hits += 1
				if solo_archivos:
					out.append(nombre_f if not nombre_f.is_empty() else "(entrada estándar)")
					break
				if not contar:
					var pref_f: String = (nombre_f + ":") if (not nombre_f.is_empty() and (recursivo or fuentes.size() > 1)) else ""
					var pref_n: String = ("%d:" % (idx + 1)) if numerar else ""
					out.append(pref_f + pref_n + ln)
		if contar and not solo_archivos and fuentes.size() > 1:
			out.append("%s:%d" % [nombre_f, hits_f])
	if contar and not solo_archivos and fuentes.size() <= 1:
		out.append(str(total_hits))
	return {"ok": true, "stdout": ("\n".join(out) + "\n") if not out.is_empty() else "", "stderr": "", "eventos": eventos}


func _cmd_wc(args: Array[String], stdin: String, viene_de_pipe: bool) -> Dictionary:
	var solo_l: bool = args.has("-l")
	var solo_w: bool = args.has("-w")
	var solo_c: bool = args.has("-c")
	var rutas: Array[String] = []
	for a: String in args:
		if not a.begins_with("-"):
			rutas.append(a)
	var contenido: String = stdin
	var etiqueta: String = ""
	if not rutas.is_empty():
		var lec: Dictionary = _leer_contenido_archivo(normalizar_ruta(rutas[0]))
		if not bool(lec["ok"]):
			return {"ok": false, "stdout": "", "stderr": "wc: %s\n" % str(lec["error"]), "eventos": []}
		contenido = str(lec["contenido"])
		etiqueta = " " + rutas[0]
	elif not viene_de_pipe:
		return {"ok": false, "stdout": "", "stderr": "wc: falta un archivo o entrada por tubería\n", "eventos": []}

	var num_l: int = contenido.count("\n")
	if not contenido.is_empty() and not contenido.ends_with("\n"):
		num_l += 1
	var texto_ws: String = contenido.strip_edges().replace("\r", " ").replace("\n", " ").replace("\t", " ")
	var num_w: int = texto_ws.split(" ", false).size() if not texto_ws.is_empty() else 0
	var num_c: int = contenido.to_utf8_buffer().size()
	if solo_l:
		return {"ok": true, "stdout": "%d%s\n" % [num_l, etiqueta], "stderr": "", "eventos": []}
	if solo_w:
		return {"ok": true, "stdout": "%d%s\n" % [num_w, etiqueta], "stderr": "", "eventos": []}
	if solo_c:
		return {"ok": true, "stdout": "%d%s\n" % [num_c, etiqueta], "stderr": "", "eventos": []}
	return {"ok": true, "stdout": " %d %d %d%s\n" % [num_l, num_w, num_c, etiqueta], "stderr": "", "eventos": []}


func _cmd_sort(args: Array[String], stdin: String, viene_de_pipe: bool) -> Dictionary:
	var rev: bool = args.has("-r")
	var uniq: bool = args.has("-u")
	var numerico: bool = args.has("-n")
	var rutas: Array[String] = []
	for a: String in args:
		if not a.begins_with("-"):
			rutas.append(a)
	var contenido: String = stdin if (rutas.is_empty() and viene_de_pipe) else ""
	if not rutas.is_empty():
		var lec: Dictionary = _leer_contenido_archivo(normalizar_ruta(rutas[0]))
		if not bool(lec["ok"]):
			return {"ok": false, "stdout": "", "stderr": "sort: %s\n" % str(lec["error"]), "eventos": []}
		contenido = str(lec["contenido"])
	var arr: Array[String] = []
	for ln: String in contenido.trim_suffix("\n").split("\n"):
		if not ln.is_empty() or not arr.is_empty():
			arr.append(ln)
	arr.sort_custom(func(a: String, b: String) -> bool:
		var cmp: bool = (a.to_float() < b.to_float()) if (numerico and a.is_valid_float() and b.is_valid_float()) else (a < b)
		return (not cmp) if rev else cmp
	)
	if uniq:
		var filtrado: Array[String] = []
		for s: String in arr:
			if filtrado.is_empty() or filtrado[filtrado.size() - 1] != s:
				filtrado.append(s)
		arr = filtrado
	return {"ok": true, "stdout": ("\n".join(arr) + "\n") if not arr.is_empty() else "", "stderr": "", "eventos": []}


func _cmd_uniq(args: Array[String], stdin: String, viene_de_pipe: bool) -> Dictionary:
	var contar: bool = args.has("-c")
	var rutas: Array[String] = []
	for a: String in args:
		if not a.begins_with("-"):
			rutas.append(a)
	var contenido: String = stdin if (rutas.is_empty() and viene_de_pipe) else ""
	if not rutas.is_empty():
		var lec: Dictionary = _leer_contenido_archivo(normalizar_ruta(rutas[0]))
		if not bool(lec["ok"]):
			return {"ok": false, "stdout": "", "stderr": "uniq: %s\n" % str(lec["error"]), "eventos": []}
		contenido = str(lec["contenido"])
	var lineas: PackedStringArray = contenido.trim_suffix("\n").split("\n") if not contenido.is_empty() else PackedStringArray()
	var out: PackedStringArray = PackedStringArray()
	var i: int = 0
	while i < lineas.size():
		var ln: String = lineas[i]
		var rep: int = 1
		while i + rep < lineas.size() and lineas[i + rep] == ln:
			rep += 1
		out.append(("%4d %s" % [rep, ln]) if contar else ln)
		i += rep
	return {"ok": true, "stdout": ("\n".join(out) + "\n") if not out.is_empty() else "", "stderr": "", "eventos": []}


func _cmd_diff(args: Array[String]) -> Dictionary:
	var unificado: bool = false
	var rutas: Array[String] = []
	for a: String in args:
		if a == "-u" or a == "--unified":
			unificado = true
		elif not a.begins_with("-"):
			rutas.append(a)
	if rutas.size() < 2:
		return {"ok": false, "stdout": "", "stderr": "uso: diff [-u] <archivo1> <archivo2>\n", "eventos": []}
	var lec1: Dictionary = _leer_contenido_archivo(normalizar_ruta(rutas[0]))
	if not bool(lec1["ok"]):
		return {"ok": false, "stdout": "", "stderr": "diff: %s\n" % str(lec1["error"]), "eventos": []}
	var lec2: Dictionary = _leer_contenido_archivo(normalizar_ruta(rutas[1]))
	if not bool(lec2["ok"]):
		return {"ok": false, "stdout": "", "stderr": "diff: %s\n" % str(lec2["error"]), "eventos": []}
	var c1: String = str(lec1["contenido"]).replace("\r\n", "\n")
	var c2: String = str(lec2["contenido"]).replace("\r\n", "\n")
	var l1: PackedStringArray = c1.trim_suffix("\n").split("\n") if not c1.is_empty() else PackedStringArray()
	var l2: PackedStringArray = c2.trim_suffix("\n").split("\n") if not c2.is_empty() else PackedStringArray()
	var out: PackedStringArray = PackedStringArray()
	if unificado:
		var cambios_u: PackedStringArray = PackedStringArray()
		var i_u: int = 0
		var j_u: int = 0
		while i_u < l1.size() or j_u < l2.size():
			if i_u < l1.size() and j_u < l2.size() and l1[i_u] == l2[j_u]:
				cambios_u.append(" " + l1[i_u])
				i_u += 1
				j_u += 1
			elif j_u < l2.size() and (i_u >= l1.size() or not l1.slice(i_u).has(l2[j_u])):
				cambios_u.append("+" + l2[j_u])
				j_u += 1
			elif i_u < l1.size():
				cambios_u.append("-" + l1[i_u])
				i_u += 1
		var hay_dif: bool = false
		for ch_ln: String in cambios_u:
			if ch_ln.begins_with("+") or ch_ln.begins_with("-"):
				hay_dif = true
				break
		if hay_dif:
			out.append("--- " + rutas[0])
			out.append("+++ " + rutas[1])
			out.append("@@ -1,%d +1,%d @@" % [l1.size(), l2.size()])
			out.append_array(cambios_u)
	else:
		var i: int = 0
		var j: int = 0
		while i < l1.size() or j < l2.size():
			if i < l1.size() and j < l2.size() and l1[i] == l2[j]:
				i += 1
				j += 1
			elif j < l2.size() and (i >= l1.size() or not l1.slice(i).has(l2[j])):
				out.append("%da%d" % [i, j + 1])
				out.append("> " + l2[j])
				j += 1
			elif i < l1.size():
				out.append("%dd%d" % [i + 1, j])
				out.append("< " + l1[i])
				i += 1
	return {
		"ok": true,
		"stdout": ("\n".join(out) + "\n") if not out.is_empty() else "",
		"stderr": "",
		"eventos": [{"tipo": "diff", "archivos": [rutas[0].get_file(), rutas[1].get_file()]}],
	}


func _cmd_cut(args: Array[String], stdin: String, viene_de_pipe: bool) -> Dictionary:
	var delim: String = "\t"
	var campos: Array[int] = []
	var campos_spec: String = ""
	var rutas: Array[String] = []
	var i: int = 0
	while i < args.size():
		var a: String = args[i]
		if a == "-d" and i + 1 < args.size():
			delim = args[i + 1]
			i += 2
		elif a.begins_with("-d") and a.length() > 2:
			delim = a.substr(2)
			i += 1
		elif a == "-f" and i + 1 < args.size():
			campos_spec = args[i + 1]
			i += 2
		elif a.begins_with("-f") and a.length() > 2:
			campos_spec = a.substr(2)
			i += 1
		else:
			rutas.append(a)
			i += 1
	if delim.is_empty():
		delim = "\t"
	var contenido: String = stdin if (rutas.is_empty() and viene_de_pipe) else ""
	if not rutas.is_empty():
		var lec: Dictionary = _leer_contenido_archivo(normalizar_ruta(rutas[0]))
		if not bool(lec["ok"]):
			return {"ok": false, "stdout": "", "stderr": "cut: %s\n" % str(lec["error"]), "eventos": []}
		contenido = str(lec["contenido"])
	if not campos_spec.is_empty():
		var max_col: int = 1
		for ln_c: String in contenido.trim_suffix("\n").split("\n"):
			if not ln_c.is_empty():
				max_col = maxi(max_col, ln_c.split(delim).size())
		campos = _parsear_campos_cut(campos_spec, max_col)
	if campos.is_empty():
		campos.append(1)
	var out: PackedStringArray = PackedStringArray()
	for ln: String in contenido.trim_suffix("\n").split("\n"):
		if ln.is_empty():
			continue
		var parts: PackedStringArray = ln.split(delim)
		var seleccion: PackedStringArray = PackedStringArray()
		for c: int in campos:
			if c - 1 >= 0 and c - 1 < parts.size():
				seleccion.append(parts[c - 1])
		if not seleccion.is_empty():
			out.append(delim.join(seleccion))
	return {"ok": true, "stdout": ("\n".join(out) + "\n") if not out.is_empty() else "", "stderr": "", "eventos": []}


func _parsear_campos_cut(spec: String, max_col: int = 64) -> Array[int]:
	var resultado: Array[int] = []
	for parte_raw: String in spec.split(",", false):
		var parte: String = parte_raw.strip_edges()
		if parte.contains("-"):
			var extremos: PackedStringArray = parte.split("-", true)
			if extremos.size() == 2:
				var ini_s: String = extremos[0].strip_edges()
				var fin_s: String = extremos[1].strip_edges()
				if ini_s.is_empty() and fin_s.is_valid_int():
					var fin_a: int = maxi(1, fin_s.to_int())
					for n: int in range(1, fin_a + 1):
						if not resultado.has(n):
							resultado.append(n)
				elif fin_s.is_empty() and ini_s.is_valid_int():
					var ini_a: int = maxi(1, ini_s.to_int())
					for n: int in range(ini_a, maxi(ini_a, max_col) + 1):
						if not resultado.has(n):
							resultado.append(n)
				elif ini_s.is_valid_int() and fin_s.is_valid_int():
					var ini: int = maxi(1, ini_s.to_int())
					var fin: int = maxi(ini, fin_s.to_int())
					for n: int in range(ini, fin + 1):
						if not resultado.has(n):
							resultado.append(n)
		elif parte.is_valid_int():
			var num_c: int = maxi(1, parte.to_int())
			if not resultado.has(num_c):
				resultado.append(num_c)
	resultado.sort()
	return resultado


func _cmd_strings(args: Array[String], stdin: String, viene_de_pipe: bool) -> Dictionary:
	var min_len: int = 4
	var rutas: Array[String] = []
	var i: int = 0
	while i < args.size():
		if args[i] == "-n" and i + 1 < args.size() and args[i + 1].is_valid_int():
			min_len = maxi(1, args[i + 1].to_int())
			i += 2
		else:
			rutas.append(args[i])
			i += 1
	var contenido: String = stdin if (rutas.is_empty() and viene_de_pipe) else ""
	var lineas_fuente: PackedStringArray = PackedStringArray()
	if not rutas.is_empty():
		var lec: Dictionary = _leer_contenido_archivo(normalizar_ruta(rutas[0]))
		if not bool(lec["ok"]):
			return {"ok": false, "stdout": "", "stderr": "strings: %s\n" % str(lec["error"]), "eventos": []}
		var nodo: Dictionary = lec.get("nodo", {}) as Dictionary
		if nodo.has("strings"):
			var raw_s: Variant = nodo["strings"]
			if raw_s is Array:
				for item: Variant in (raw_s as Array):
					lineas_fuente.append(str(item))
			elif raw_s is String:
				lineas_fuente = str(raw_s).split("\n")
		else:
			contenido = str(lec["contenido"])
			lineas_fuente = contenido.split("\n")
	else:
		lineas_fuente = contenido.split("\n")
	var out: PackedStringArray = PackedStringArray()
	for ln: String in lineas_fuente:
		var limpio: String = ln.strip_edges()
		if limpio.length() >= min_len:
			out.append(limpio)
	return {"ok": true, "stdout": ("\n".join(out) + "\n") if not out.is_empty() else "", "stderr": "", "eventos": [{"tipo": "strings", "archivo": rutas[0].get_file() if not rutas.is_empty() else ""}]}


func _cmd_base64(args: Array[String], stdin: String, viene_de_pipe: bool) -> Dictionary:
	var decodificar: bool = args.has("-d") or args.has("--decode")
	var resto: Array[String] = []
	for a: String in args:
		if a != "-d" and a != "--decode":
			resto.append(a)
	var entrada: String = ""
	var archivo_ev: String = ""
	if not resto.is_empty():
		var tok_obj: String = resto[0]
		var pos_ruta: String = normalizar_ruta(tok_obj)
		var lec: Dictionary = _leer_contenido_archivo(pos_ruta)
		if bool(lec["ok"]):
			entrada = str(lec["contenido"])
			archivo_ev = pos_ruta.get_file()
		elif tok_obj.begins_with("/") or tok_obj.begins_with("./") or tok_obj.begins_with("../") or tok_obj.begins_with("~/"):
			return {"ok": false, "stdout": "", "stderr": "base64: %s\n" % str(lec["error"]), "eventos": []}
		else:
			entrada = " ".join(resto)
	elif viene_de_pipe:
		entrada = stdin
	else:
		return {"ok": false, "stdout": "", "stderr": "uso: base64 [-d|--decode] <archivo|cadena>\n", "eventos": []}

	if decodificar:
		var limpio: String = entrada.strip_edges().replace("\r", "").replace("\n", "").replace(" ", "")
		if limpio.is_empty():
			return {"ok": true, "stdout": "", "stderr": "", "eventos": [{"tipo": "base64_decode", "archivo": archivo_ev, "salida": ""}]}
		var dec: String = Marshalls.base64_to_utf8(limpio)
		if dec.is_empty():
			return {"ok": false, "stdout": "", "stderr": "base64: entrada no válida\n", "eventos": []}
		return {"ok": true, "stdout": dec + ("" if dec.ends_with("\n") else "\n"), "stderr": "", "eventos": [{"tipo": "base64_decode", "archivo": archivo_ev, "salida": dec}]}
	var enc: String = Marshalls.raw_to_base64(entrada.to_utf8_buffer())
	return {"ok": true, "stdout": enc + "\n", "stderr": "", "eventos": [{"tipo": "base64_encode", "archivo": archivo_ev, "salida": enc}]}


func _aplicar_rot13(texto: String) -> String:
	var out: String = ""
	for i: int in range(texto.length()):
		var c: int = texto.unicode_at(i)
		if c >= 65 and c <= 90:
			out += String.chr(((c - 65 + 13) % 26) + 65)
		elif c >= 97 and c <= 122:
			out += String.chr(((c - 97 + 13) % 26) + 97)
		else:
			out += texto[i]
	return out


func _cmd_rot13(args: Array[String], stdin: String, viene_de_pipe: bool) -> Dictionary:
	var entrada: String = ""
	var archivo_ev: String = ""
	if not args.is_empty():
		var tok_obj: String = args[0]
		var pos_ruta: String = normalizar_ruta(tok_obj)
		var lec: Dictionary = _leer_contenido_archivo(pos_ruta)
		if bool(lec["ok"]):
			entrada = str(lec["contenido"])
			archivo_ev = pos_ruta.get_file()
		elif tok_obj.begins_with("/") or tok_obj.begins_with("./") or tok_obj.begins_with("../") or tok_obj.begins_with("~/"):
			return {"ok": false, "stdout": "", "stderr": "rot13: %s\n" % str(lec["error"]), "eventos": []}
		else:
			entrada = " ".join(args)
	elif viene_de_pipe:
		entrada = stdin
	else:
		return {"ok": false, "stdout": "", "stderr": "uso: rot13 <archivo|cadena> o <comando> | rot13\n", "eventos": []}
	var dec: String = _aplicar_rot13(entrada)
	return {"ok": true, "stdout": dec + ("" if dec.ends_with("\n") or dec.is_empty() else "\n"), "stderr": "", "eventos": [{"tipo": "rot13", "archivo": archivo_ev, "salida": dec.strip_edges()}]}


func _expandir_rango_tr(spec: String) -> String:
	var res: String = ""
	var i: int = 0
	while i < spec.length():
		if i + 2 < spec.length() and spec[i + 1] == "-":
			var a: int = spec.unicode_at(i)
			var b: int = spec.unicode_at(i + 2)
			var paso: int = 1 if b >= a else -1
			var c: int = a
			while true:
				res += String.chr(c)
				if c == b:
					break
				c += paso
			i += 3
		else:
			res += spec[i]
			i += 1
	return res


func _cmd_tr(args: Array[String], stdin: String, viene_de_pipe: bool) -> Dictionary:
	var borrar: bool = false
	var sets: Array[String] = []
	var ruta_in: String = ""
	var i: int = 0
	while i < args.size():
		var a: String = args[i]
		if a == "-d":
			borrar = true
		elif a == "<" and i + 1 < args.size():
			ruta_in = args[i + 1]
			i += 1
		elif a.begins_with("<") and a.length() > 1:
			ruta_in = a.substr(1)
		else:
			sets.append(a)
		i += 1
	var entrada: String = stdin
	if not ruta_in.is_empty():
		var lec: Dictionary = _leer_contenido_archivo(normalizar_ruta(ruta_in))
		if not bool(lec["ok"]):
			return {"ok": false, "stdout": "", "stderr": "tr: %s\n" % str(lec["error"]), "eventos": []}
		entrada = str(lec["contenido"])
	elif not viene_de_pipe:
		return {"ok": false, "stdout": "", "stderr": "uso: <comando> | tr [-d] <SET1> [SET2]\n", "eventos": []}
	if sets.is_empty() or (not borrar and sets.size() < 2):
		return {"ok": false, "stdout": "", "stderr": "uso: tr [-d] <SET1> [SET2]\n", "eventos": []}
	var s1: String = _expandir_rango_tr(sets[0])
	var s2: String = "" if borrar else _expandir_rango_tr(sets[1])
	var out: String = ""
	for k: int in range(entrada.length()):
		var ch: String = entrada[k]
		var idx: int = s1.find(ch)
		if idx != -1:
			if borrar:
				continue
			out += s2[mini(idx, s2.length() - 1)] if not s2.is_empty() else ch
		else:
			out += ch
	var evs: Array[Dictionary] = [{"tipo": "tr", "salida": out.strip_edges()}]
	return {"ok": true, "stdout": out, "stderr": "", "eventos": evs}


func _cmd_awk(args: Array[String], stdin: String, viene_de_pipe: bool) -> Dictionary:
	var sep: String = ""
	var posicionales: Array[String] = []
	var i: int = 0
	while i < args.size():
		var a: String = args[i]
		if a == "-F" and i + 1 < args.size():
			sep = args[i + 1]
			i += 2
			continue
		if a.begins_with("-F") and a.length() > 2:
			sep = a.substr(2)
			i += 1
			continue
		posicionales.append(a)
		i += 1
	if posicionales.is_empty():
		return {"ok": false, "stdout": "", "stderr": "uso: awk [-F <sep>] '<programa>' [archivo...]\n", "eventos": []}
	var prog: String = posicionales[0].strip_edges()
	var rutas: Array[String] = posicionales.slice(1)
	var contenido: String = ""
	if not rutas.is_empty():
		for r: String in rutas:
			var lec: Dictionary = _leer_contenido_archivo(normalizar_ruta(r))
			if not bool(lec["ok"]):
				return {"ok": false, "stdout": "", "stderr": "awk: %s\n" % str(lec["error"]), "eventos": []}
			contenido += str(lec["contenido"])
	elif viene_de_pipe:
		contenido = stdin
	else:
		return {"ok": false, "stdout": "", "stderr": "awk: falta archivo o entrada por tubería (|)\n", "eventos": []}

	var filtro_pat: String = ""
	var cuerpo: String = prog
	if prog.begins_with("/"):
		var fin_pat: int = prog.find("/", 1)
		if fin_pat != -1:
			filtro_pat = prog.substr(1, fin_pat - 1)
			cuerpo = prog.substr(fin_pat + 1).strip_edges()
	var campos: Array[int] = []
	var imprimir_linea: bool = false
	if cuerpo.is_empty():
		imprimir_linea = true
	else:
		var inner: String = cuerpo.trim_prefix("{").trim_suffix("}").strip_edges()
		if inner.begins_with("print"):
			var expr: String = inner.substr(5).strip_edges()
			if expr.is_empty() or expr == "$0":
				imprimir_linea = true
			else:
				for p_tok: String in expr.split(",", false):
					var tk: String = p_tok.strip_edges()
					if tk.begins_with("$") and tk.substr(1).is_valid_int():
						campos.append(tk.substr(1).to_int())
		else:
			imprimir_linea = true

	var lineas: PackedStringArray = contenido.trim_suffix("\n").split("\n") if not contenido.is_empty() else PackedStringArray()
	var out: PackedStringArray = PackedStringArray()
	for ln: String in lineas:
		if not filtro_pat.is_empty() and not ln.contains(filtro_pat):
			continue
		if imprimir_linea or campos.is_empty():
			out.append(ln)
			continue
		var cols: Array[String] = []
		if sep.is_empty():
			for part: String in ln.replace("\t", " ").split(" ", false):
				cols.append(part)
		else:
			for part_s: String in ln.split(sep):
				cols.append(part_s)
		var sel: PackedStringArray = PackedStringArray()
		for c_idx: int in campos:
			if c_idx == 0:
				sel.append(ln)
			elif c_idx >= 1 and c_idx <= cols.size():
				sel.append(cols[c_idx - 1])
			else:
				sel.append("")
		out.append(" ".join(sel))
	return {"ok": true, "stdout": ("\n".join(out) + "\n") if not out.is_empty() else "", "stderr": "", "eventos": []}


func _cmd_hash(args: Array[String], stdin: String, viene_de_pipe: bool, algo: HashingContext.HashType) -> Dictionary:
	var nombre_cmd: String = "md5sum" if algo == HashingContext.HASH_MD5 else "sha256sum"
	var modo_check: bool = false
	var rutas: Array[String] = []
	for a: String in args:
		if a == "-c" or a == "--check":
			modo_check = true
		elif a.begins_with("-") and a != "-":
			return {"ok": false, "stdout": "", "stderr": "%s: opción no reconocida '%s'\n" % [nombre_cmd, a], "eventos": []}
		else:
			rutas.append(a)

	if modo_check:
		var manifiesto: String = ""
		var base_dir: String = cwd
		if not rutas.is_empty():
			var abs_m: String = normalizar_ruta(rutas[0])
			var lec_m: Dictionary = _leer_contenido_archivo(abs_m)
			if not bool(lec_m["ok"]):
				return {"ok": false, "stdout": "", "stderr": "%s: %s\n" % [nombre_cmd, str(lec_m["error"])], "eventos": []}
			manifiesto = str(lec_m["contenido"])
			base_dir = abs_m.get_base_dir()
			if base_dir.is_empty():
				base_dir = "/"
		elif viene_de_pipe:
			manifiesto = stdin
		else:
			return {"ok": false, "stdout": "", "stderr": "%s: falta archivo de manifiesto para -c\n" % nombre_cmd, "eventos": []}
		var out_c: PackedStringArray = PackedStringArray()
		var fallos: int = 0
		var evaluados: int = 0
		for raw_ln: String in manifiesto.split("\n"):
			var ln: String = raw_ln.strip_edges()
			if ln.is_empty() or ln.begins_with("#"):
				continue
			var sep_idx: int = ln.find(" ")
			if sep_idx == -1:
				continue
			var hash_esp: String = ln.substr(0, sep_idx).strip_edges().to_lower()
			var ruta_entry: String = ln.substr(sep_idx).strip_edges()
			if ruta_entry.begins_with("*"):
				ruta_entry = ruta_entry.substr(1)
			var abs_e: String = normalizar_ruta(ruta_entry, base_dir)
			var lec_e: Dictionary = _leer_contenido_archivo(abs_e)
			evaluados += 1
			if not bool(lec_e["ok"]):
				out_c.append("%s: FALLO (no se pudo leer)" % ruta_entry)
				fallos += 1
				continue
			var ctx_c: HashingContext = HashingContext.new()
			ctx_c.start(algo)
			ctx_c.update(str(lec_e["contenido"]).to_utf8_buffer())
			var hash_act: String = ctx_c.finish().hex_encode().to_lower()
			if hash_act == hash_esp:
				out_c.append("%s: OK" % ruta_entry)
			else:
				out_c.append("%s: FAILED" % ruta_entry)
				fallos += 1
		if evaluados == 0:
			return {"ok": false, "stdout": "", "stderr": "%s: no se encontraron sumas de verificación válidas\n" % nombre_cmd, "eventos": []}
		var err_c: String = ("%s: ATENCIÓN: %d suma(s) calculada(s) NO coincide(n)\n" % [nombre_cmd, fallos]) if fallos > 0 else ""
		return {"ok": fallos == 0, "stdout": "\n".join(out_c) + "\n", "stderr": err_c, "eventos": []}

	if not rutas.is_empty():
		var out_h: PackedStringArray = PackedStringArray()
		var err_h: String = ""
		var ok_h: bool = true
		for r: String in rutas:
			var lec: Dictionary = _leer_contenido_archivo(normalizar_ruta(r))
			if not bool(lec["ok"]):
				err_h += "%s: %s\n" % [nombre_cmd, str(lec["error"])]
				ok_h = false
				continue
			var ctx: HashingContext = HashingContext.new()
			ctx.start(algo)
			ctx.update(str(lec["contenido"]).to_utf8_buffer())
			out_h.append("%s  %s" % [ctx.finish().hex_encode(), r])
		return {"ok": ok_h, "stdout": ("\n".join(out_h) + "\n") if not out_h.is_empty() else "", "stderr": err_h, "eventos": []}
	elif viene_de_pipe:
		var ctx_p: HashingContext = HashingContext.new()
		ctx_p.start(algo)
		ctx_p.update(stdin.to_utf8_buffer())
		return {"ok": true, "stdout": "%s  -\n" % ctx_p.finish().hex_encode(), "stderr": "", "eventos": []}
	return {"ok": false, "stdout": "", "stderr": "falta operando de archivo o entrada por tubería\n", "eventos": []}


func _cmd_stat(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return {"ok": false, "stdout": "", "stderr": "stat: falta un operando\n", "eventos": []}
	var abs_r: String = normalizar_ruta(args[0])
	if _nodos.has(abs_r):
		if not _tiene_permiso_acceso(abs_r, "r"):
			return {"ok": false, "stdout": "", "stderr": "stat: %s: Permission denied\n" % args[0], "eventos": []}
		var n: Dictionary = _nodos[abs_r] as Dictionary
		var tam_stat: int = int(n.get("size_real", str(n["contenido"]).length()))
		if str(n["tipo"]) == "dir":
			tam_stat = int(n.get("size", 4096))
		return {
			"ok": true,
			"stdout": "  Fichero: %s\n   Tipo: %s | Tamaño: %d bytes\n  Acceso: %s  Uid: %s  Gid: %s\n  Modificado: %s\n" % [
				abs_r,
				str(n["tipo"]),
				tam_stat,
				str(n["permisos"]),
				str(n["owner"]),
				str(n["group"]),
				str(n["mtime"]),
			],
			"stderr": "",
			"eventos": [],
		}
	var lec: Dictionary = _leer_contenido_archivo(abs_r)
	if not bool(lec["ok"]):
		return {"ok": false, "stdout": "", "stderr": "stat: %s\n" % str(lec["error"]), "eventos": []}
	return {
		"ok": true,
		"stdout": "  Fichero: %s\n   Tipo: file | Tamaño: %d bytes\n  Acceso: -rw-r--r--  Uid: %s\n" % [abs_r, str(lec["contenido"]).length(), usuario],
		"stderr": "",
		"eventos": [],
	}


func _cmd_file(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return {"ok": false, "stdout": "", "stderr": "uso: file <archivo>\n", "eventos": []}
	var r: String = args[0]
	var abs_r: String = normalizar_ruta(r)
	if _nodos.has(abs_r) and str((_nodos[abs_r] as Dictionary)["tipo"]) == "dir":
		return {"ok": true, "stdout": "%s: directory\n" % r, "stderr": "", "eventos": []}
	var lec: Dictionary = _leer_contenido_archivo(abs_r)
	if not bool(lec["ok"]):
		return {"ok": false, "stdout": "", "stderr": "%s: cannot open (%s)\n" % [r, str(lec["error"])], "eventos": []}
	var nodo: Dictionary = lec.get("nodo", {}) as Dictionary
	var desc: String = "UTF-8 Unicode text"
	if nodo.has("tipo_file") and not str(nodo["tipo_file"]).is_empty():
		desc = str(nodo["tipo_file"])
	else:
		var nombre_arch: String = r.get_file()
		var ext: String = "" if (nombre_arch.begins_with(".") and nombre_arch.count(".") == 1) else nombre_arch.get_extension().to_lower()
		match ext:
			"bin":
				desc = "ELF 64-bit LSB data, binary memory dump (application/octet-stream)"
			"enc":
				desc = "data (encoded / encrypted archive)"
			"tmp":
				desc = "data, partial temporary dump"
			"jpg", "jpeg":
				desc = "JPEG image data, Exif standard"
			"png":
				desc = "PNG image data"
			"log":
				desc = "ASCII text, log data"
			"md":
				desc = "UTF-8 Unicode text, Markdown"
			"sh":
				desc = "Bourne-Again shell script, ASCII text executable"
			"zip":
				desc = "Zip archive data"
			"mp3":
				desc = "Audio file with ID3, MPEG ADTS, layer III"
			"ogg":
				desc = "Ogg data, Vorbis audio"
			"wav":
				desc = "RIFF (little-endian) data, WAVE audio"
			"mp4":
				desc = "ISO Media, MP4 Base Media v1"
			"webm":
				desc = "WebM"
			"desktop":
				desc = "ASCII text, Desktop Entry"
			"cfg", "rules", "conf":
				desc = "ASCII text, configuration file"
			_:
				if nodo.has("tipo_mime") and not str(nodo["tipo_mime"]).is_empty():
					desc = str(nodo["tipo_mime"])
	return {"ok": true, "stdout": "%s: %s\n" % [r, desc], "stderr": "", "eventos": [{"tipo": "file", "archivo": r.get_file()}]}


func _cmd_exiftool(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return {"ok": false, "stdout": "", "stderr": "Uso: exiftool <archivo>\n", "eventos": []}
	var ruta_raw: String = args[0]
	var ruta_abs: String = normalizar_ruta(ruta_raw)
	if _nodos.has(ruta_abs) and not _tiene_permiso_acceso(ruta_abs, "r"):
		return {"ok": false, "stdout": "", "stderr": "Error: %s: Permission denied\n" % ruta_abs, "eventos": []}
	if proveedor_exif.is_valid():
		var res: Variant = proveedor_exif.call(ruta_raw.get_file().to_lower())
		if res is String and not (res as String).is_empty():
			return {"ok": true, "stdout": str(res), "stderr": "", "eventos": [{"tipo": "exiftool", "archivo": ruta_raw.get_file().to_lower()}]}
	var lec: Dictionary = _leer_contenido_archivo(ruta_abs)
	if not bool(lec["ok"]):
		var err_txt: String = str(lec["error"])
		if err_txt.contains("No existe"):
			return {"ok": false, "stdout": "", "stderr": "Error: File not found - %s\n" % ruta_raw, "eventos": []}
		return {"ok": false, "stdout": "", "stderr": "Error: %s\n" % err_txt, "eventos": []}
	var nodo: Dictionary = lec.get("nodo", {}) as Dictionary
	var meta_raw: Variant = nodo.get("metadata", {})
	if meta_raw is Dictionary and not (meta_raw as Dictionary).is_empty():
		var meta: Dictionary = meta_raw as Dictionary
		var lineas_meta: PackedStringArray = PackedStringArray()
		for clave: Variant in meta.keys():
			lineas_meta.append("%-31s : %s" % [str(clave), str(meta[clave])])
		return {
			"ok": true,
			"stdout": "\n".join(lineas_meta) + "\n",
			"stderr": "",
			"eventos": [{"tipo": "exiftool", "archivo": ruta_abs.get_file().to_lower()}],
		}
	return {
		"ok": true,
		"stdout": "File Name                       : %s\nFile Size                       : %d bytes\nMIME Type                       : text/plain\n" % [ruta_abs.get_file(), str(lec["contenido"]).length()],
		"stderr": "",
		"eventos": [{"tipo": "exiftool", "archivo": ruta_abs.get_file().to_lower()}],
	}


func _cmd_ps(args: Array[String]) -> Dictionary:
	var formato_ef: bool = args.has("-ef") or (args.has("-e") and args.has("-f"))
	var out: PackedStringArray = PackedStringArray()
	if formato_ef:
		out.append("UID        PID  PPID  C STIME TTY          TIME CMD")
		for p: Dictionary in procesos:
			if bool(p.get("terminado", false)):
				continue
			out.append("%-9s %4d  %4d  0 %5s ?        %8s %s" % [
				str(p["user"]),
				int(p["pid"]),
				int(p.get("ppid", 1)),
				str(p.get("start", "08:00")),
				str(p.get("time", "0:00")),
				str(p["cmd"]),
			])
	else:
		out.append("USER       PID %CPU %MEM STAT START   TIME COMMAND")
		for p: Dictionary in procesos:
			if bool(p.get("terminado", false)):
				continue
			out.append("%-9s %4d %4s %4s %-4s %5s %6s %s" % [
				str(p["user"]),
				int(p["pid"]),
				str(p["cpu"]),
				str(p["mem"]),
				str(p.get("stat", "Ss")),
				str(p.get("start", "08:00")),
				str(p.get("time", "0:00")),
				str(p["cmd"]),
			])
	return {"ok": true, "stdout": "\n".join(out) + "\n", "stderr": "", "eventos": []}


func _cmd_kill(args: Array[String], es_sudo: bool) -> Dictionary:
	var pid_str: String = ""
	for a: String in args:
		if not a.begins_with("-"):
			pid_str = a
			break
	if not pid_str.is_valid_int():
		return {"ok": false, "stdout": "", "stderr": "uso: kill [-9] <PID>\n", "eventos": []}
	var pid: int = pid_str.to_int()
	if pid == 1:
		return {"ok": false, "stdout": "", "stderr": "kill: (1) - Operación no permitida\n", "eventos": []}
	for i: int in range(procesos.size()):
		if bool(procesos[i].get("terminado", false)):
			continue
		if int(procesos[i]["pid"]) == pid:
			if str(procesos[i]["user"]) == "root" and not es_sudo and usuario_actual != "root" and pid != 1088 and pid != 4127:
				return {"ok": false, "stdout": "", "stderr": "kill: (%d) - Permiso denegado (usa sudo)\n" % pid, "eventos": []}
			var cmd_matado: String = str(procesos[i]["cmd"])
			procesos[i]["terminado"] = true
			var evs: Array[Dictionary] = [{"tipo": "proceso_terminado", "pid": pid, "cmd": cmd_matado}]
			if cmd_matado.contains("2323"):
				puertos_bloqueados_vfs.append("2323")
				evs.append({"tipo": "cerrar_puerto", "puerto": "2323"})
			return {"ok": true, "stdout": "Proceso %d (%s) finalizado.\n" % [pid, cmd_matado], "stderr": "", "eventos": evs}
	return {"ok": false, "stdout": "", "stderr": "bash: kill: (%d) - No such process\n" % pid, "eventos": []}


func _cmd_ip(cmd: String, args: Array[String]) -> Dictionary:
	if cmd == "ip" and not args.is_empty() and args[0] == "route":
		return {"ok": true, "stdout": "default via 192.168.10.1 dev eth0 proto static\n192.168.10.0/24 dev eth0 proto kernel scope link src 192.168.10.20\n", "stderr": "", "eventos": []}
	return {
		"ok": true,
		"stdout": "1: lo: <LOOPBACK,UP> mtu 65536\n    inet 127.0.0.1/8 scope host lo\n2: eth0: <BROADCAST,MULTICAST,UP> mtu 1500\n    inet 192.168.10.20/24 brd 192.168.10.255 scope global eth0\n",
		"stderr": "",
		"eventos": [],
	}


func _cmd_ping(args: Array[String]) -> Dictionary:
	var host_obj: String = ""
	for a: String in args:
		if not a.begins_with("-") and not a.is_valid_int():
			host_obj = a
			break
	if host_obj.is_empty():
		return {"ok": false, "stdout": "", "stderr": "uso: ping [-c N] <host_o_ip>\n", "eventos": []}
	var out: String = "PING %s (%s) 56(84) bytes of data.\n64 bytes from %s: icmp_seq=1 ttl=64 time=1.4 ms\n64 bytes from %s: icmp_seq=2 ttl=64 time=1.3 ms\n--- %s ping statistics ---\n2 packets transmitted, 2 received, 0%% packet loss\n" % [host_obj, host_obj, host_obj, host_obj, host_obj]
	return {"ok": true, "stdout": out, "stderr": "", "eventos": [{"tipo": "ping", "objetivo": host_obj}]}


func _cmd_traceroute(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return {"ok": false, "stdout": "", "stderr": "uso: traceroute <host_o_ip>\n", "eventos": []}
	var obj: String = args[0]
	var out: String = "traceroute to %s, 30 hops max\n 1  192.168.10.1 (192.168.10.1)  0.8 ms\n 2  %s (%s)  1.9 ms\n" % [obj, obj, obj]
	return {"ok": true, "stdout": out, "stderr": "", "eventos": [{"tipo": "traceroute", "objetivo": obj}]}


func _cmd_nmap(args: Array[String], es_sudo: bool) -> Dictionary:
	var objetivo: String = "localhost"
	for a: String in args:
		if not a.begins_with("-"):
			objetivo = a
			break
	if proveedor_nmap.is_valid():
		var res_ext: Variant = proveedor_nmap.call(objetivo, es_sudo)
		if res_ext is String and not (res_ext as String).is_empty():
			return {"ok": true, "stdout": str(res_ext), "stderr": "", "eventos": [{"tipo": "nmap", "objetivo": objetivo}]}
	var estado_2323: String = "filtered" if puertos_bloqueados_vfs.has("2323") else "open"
	var out: String = "Starting Nmap 7.94 ( https://nmap.org )\nNmap scan report for %s\nHost is up (0.0014s latency).\nPORT     STATE    SERVICE\n22/tcp   open     ssh\n80/tcp   open     http\n2323/tcp %-8s telnet-expuesto\nNmap done: 1 IP address (1 host up)\n" % [objetivo, estado_2323]
	return {"ok": true, "stdout": out, "stderr": "", "eventos": [{"tipo": "nmap", "objetivo": objetivo}]}


func _cmd_netstat(_cmd: String) -> Dictionary:
	var l_2323: String = "" if puertos_bloqueados_vfs.has("2323") else "tcp   0   0 0.0.0.0:2323   0.0.0.0:*   LISTEN   1088/telnetd\n"
	var out: String = "Proto Recv-Q Send-Q Local Address   Foreign Address State    PID/Program\ntcp   0   0 0.0.0.0:22     0.0.0.0:*   LISTEN   412/sshd\ntcp   0   0 0.0.0.0:80     0.0.0.0:*   LISTEN   3410/nginx\n" + l_2323
	return {"ok": true, "stdout": out, "stderr": "", "eventos": []}


func _cmd_ufw(args: Array[String], _es_sudo: bool) -> Dictionary:
	if args.is_empty() or args[0] == "status":
		var cuerpo: String = "Estado: activo\n\nHasta        Acción      Desde\n-----        ------      -----\n22/tcp       ALLOW       Anywhere\n80/tcp       ALLOW       Anywhere\n"
		for r: String in reglas_firewall:
			cuerpo += r + "\n"
		return {"ok": true, "stdout": cuerpo, "stderr": "", "eventos": []}
	if args[0] == "enable":
		return {"ok": true, "stdout": "El cortafuegos está activo y habilitado en el arranque del sistema\n", "stderr": "", "eventos": []}
	if args[0] == "deny" and args.size() >= 2:
		var puerto: String = args[1].split("/")[0]
		reglas_firewall.append("%s/tcp       DENY        Anywhere" % puerto)
		if not puertos_bloqueados_vfs.has(puerto):
			puertos_bloqueados_vfs.append(puerto)
		return {"ok": true, "stdout": "Regla añadida: DENY %s/tcp\n" % puerto, "stderr": "", "eventos": [{"tipo": "cerrar_puerto", "puerto": puerto}]}
	if args[0] == "allow" and args.size() >= 2:
		var puerto_a: String = args[1].split("/")[0]
		reglas_firewall.append("%s/tcp       ALLOW       Anywhere" % puerto_a)
		return {"ok": true, "stdout": "Regla añadida: ALLOW %s/tcp\n" % puerto_a, "stderr": "", "eventos": []}
	return {"ok": false, "stdout": "", "stderr": "uso: ufw status | enable | allow <puerto> | deny <puerto>\n", "eventos": []}


func _cmd_iptables(args: Array[String], _es_sudo: bool) -> Dictionary:
	if args.has("-L"):
		var body: String = "Chain INPUT (policy ACCEPT)\ntarget  prot opt source     destination\n"
		for r: String in reglas_firewall:
			body += r + "\n"
		return {"ok": true, "stdout": body, "stderr": "", "eventos": []}
	var idx_dp: int = args.find("--dport")
	if idx_dp != -1 and idx_dp + 1 < args.size():
		var puerto: String = args[idx_dp + 1]
		var accion: String = "DROP" if (args.has("DROP") or args.has("REJECT")) else "ACCEPT"
		reglas_firewall.append("%s    tcp  --  0.0.0.0/0  0.0.0.0/0  tcp dpt:%s" % [accion, puerto])
		var evs: Array[Dictionary] = []
		if accion == "DROP":
			if not puertos_bloqueados_vfs.has(puerto):
				puertos_bloqueados_vfs.append(puerto)
			evs.append({"tipo": "cerrar_puerto", "puerto": puerto})
		return {"ok": true, "stdout": "Regla iptables aplicada (%s tcp dpt:%s).\n" % [accion, puerto], "stderr": "", "eventos": evs}
	return {"ok": false, "stdout": "", "stderr": "uso: iptables -L | iptables -A INPUT -p tcp --dport <puerto> -j DROP\n", "eventos": []}


func _cmd_crontab(args: Array[String]) -> Dictionary:
	if args.has("-l"):
		var lec: Dictionary = _leer_contenido_archivo("/etc/crontab")
		return {"ok": bool(lec["ok"]), "stdout": str(lec.get("contenido", "")), "stderr": "", "eventos": []}
	return {"ok": false, "stdout": "", "stderr": "uso: crontab -l\n", "eventos": []}


func _aplicar_modo_chmod(perm_actual: String, modo: String) -> String:
	var p: String = perm_actual if perm_actual.length() >= 10 else "-rw-r--r--"
	var tipo_ch: String = p[0]
	var bits: PackedStringArray = PackedStringArray()
	for idx: int in range(1, 10):
		bits.append(p[idx])

	if modo.length() == 3 or modo.length() == 4:
		var es_octal: bool = true
		for ch_o: String in modo:
			if not ch_o in ["0", "1", "2", "3", "4", "5", "6", "7"]:
				es_octal = false
				break
		if es_octal:
			var octal3: String = modo.substr(modo.length() - 3)
			var tri: String = ""
			for i: int in range(3):
				var d: int = octal3[i].to_int()
				tri += "r" if (d & 4) != 0 else "-"
				tri += "w" if (d & 2) != 0 else "-"
				tri += "x" if (d & 1) != 0 else "-"
			return tipo_ch + tri

	var clausulas: PackedStringArray = modo.split(",", true)
	for clausula_raw: String in clausulas:
		var clausula: String = clausula_raw.strip_edges()
		if clausula.is_empty():
			return ""
		var idx_op: int = -1
		var op: String = ""
		for i: int in range(clausula.length()):
			if clausula[i] == "+" or clausula[i] == "-" or clausula[i] == "=":
				idx_op = i
				op = clausula[i]
				break
		if idx_op == -1 or (op != "=" and idx_op == clausula.length() - 1):
			return ""
		var quien: String = clausula.substr(0, idx_op)
		var que: String = clausula.substr(idx_op + 1)
		if quien.is_empty():
			quien = "a"
		var offsets: Array[int] = []
		for ch_q: String in quien:
			if ch_q == "a":
				offsets = [0, 3, 6]
				break
			elif ch_q == "u" and not offsets.has(0):
				offsets.append(0)
			elif ch_q == "g" and not offsets.has(3):
				offsets.append(3)
			elif ch_q == "o" and not offsets.has(6):
				offsets.append(6)
			else:
				return ""
		if op == "=":
			for off: int in offsets:
				bits[off] = "-"
				bits[off + 1] = "-"
				bits[off + 2] = "-"
		for ch_p: String in que:
			var pos_rel: int = -1
			if ch_p == "r":
				pos_rel = 0
			elif ch_p == "w":
				pos_rel = 1
			elif ch_p == "x":
				pos_rel = 2
			else:
				return ""
			for off: int in offsets:
				bits[off + pos_rel] = "-" if op == "-" else ch_p
	return tipo_ch + "".join(bits)


func _cmd_chmod(args: Array[String], es_sudo: bool) -> Dictionary:
	if args.size() < 2:
		return {"ok": false, "stdout": "", "stderr": "uso: chmod <modo> <archivo>\n", "eventos": []}
	var modo: String = args[0]
	var abs_r: String = normalizar_ruta(args[1])
	if not _nodos.has(abs_r):
		return {"ok": false, "stdout": "", "stderr": "chmod: no se puede acceder a '%s': No existe el fichero o el directorio\n" % args[1], "eventos": []}
	var n: Dictionary = _nodos[abs_r] as Dictionary
	if bool(n.get("readonly", false)) and not es_sudo and usuario_actual != "root":
		return {"ok": false, "stdout": "", "stderr": "chmod: '%s': Permiso denegado\n" % args[1], "eventos": []}
	var perm_previo: String = str(n.get("permisos", "drwxr-xr-x" if str(n.get("tipo", "file")) == "dir" else "-rw-r--r--"))
	var perm_nuevo: String = _aplicar_modo_chmod(perm_previo, modo)
	if perm_nuevo.is_empty():
		return {"ok": false, "stdout": "", "stderr": "chmod: modo no válido: '%s'\n" % modo, "eventos": []}
	n["permisos"] = perm_nuevo
	_nodos[abs_r] = n
	return {"ok": true, "stdout": "", "stderr": "", "eventos": [{"tipo": "permisos_cambiados", "ruta": abs_r, "modo": modo, "permisos": perm_nuevo}]}


func _cmd_chown(args: Array[String], es_sudo: bool) -> Dictionary:
	if args.size() < 2:
		return {"ok": false, "stdout": "", "stderr": "uso: chown <usuario[:grupo]> <archivo>\n", "eventos": []}
	if not es_sudo and usuario_actual != "root":
		return {"ok": false, "stdout": "", "stderr": "chown: cambiando el propietario de '%s': Operación no permitida (usa sudo)\n" % args[1], "eventos": []}
	var abs_r: String = normalizar_ruta(args[1])
	if not _nodos.has(abs_r):
		return {"ok": false, "stdout": "", "stderr": "chown: no se puede acceder a '%s': No existe el fichero o el directorio\n" % args[1], "eventos": []}
	var partes: PackedStringArray = args[0].split(":")
	var n: Dictionary = _nodos[abs_r] as Dictionary
	n["owner"] = partes[0]
	if partes.size() > 1 and not partes[1].is_empty():
		n["group"] = partes[1]
	_nodos[abs_r] = n
	return {"ok": true, "stdout": "", "stderr": "", "eventos": []}


func _cmd_test_dia(args: Array[String]) -> Dictionary:
	if not comandos_dev_habilitados:
		return {"ok": false, "stdout": "", "stderr": "bash: test_dia: orden no encontrada\n", "eventos": []}
	var dia_obj: int = dia_actual
	if not args.is_empty() and args[0].is_valid_int():
		dia_obj = clampi(args[0].to_int(), 1, 7)
	configurar_permisos_dia(dia_obj, modo_prueba_sin_restricciones)
	return {
		"ok": true,
		"stdout": "[DEV] Día cambiado a %d | usuario=%s | grupos=%s\n" % [dia_obj, usuario_actual, obtener_grupos_texto()],
		"stderr": "",
		"eventos": [{"tipo": "test_dia", "dia": dia_obj}],
	}


func _cmd_test_fin_dia(args: Array[String]) -> Dictionary:
	if not comandos_dev_habilitados:
		return {"ok": false, "stdout": "", "stderr": "bash: test_fin_dia: orden no encontrada\n", "eventos": []}
	var dia_obj: int = dia_actual
	if not args.is_empty() and args[0].is_valid_int():
		dia_obj = clampi(args[0].to_int(), 1, 7)
	return {
		"ok": true,
		"stdout": "[DEV] Fin de Día %d ejecutado. Usuario actual: %s (%s)\n" % [dia_obj, usuario_actual, obtener_grupos_texto()],
		"stderr": "",
		"eventos": [{"tipo": "test_fin_dia", "dia": dia_obj}],
	}


func _cmd_test_finales(args: Array[String]) -> Dictionary:
	if not comandos_dev_habilitados:
		return {"ok": false, "stdout": "", "stderr": "bash: test_finales: orden no encontrada\n", "eventos": []}
	var modo: String = "decision"
	if not args.is_empty():
		var arg0: String = args[0].to_lower()
		if arg0 in ["corp", "corporativo", "sellar", "blindar"]:
			modo = "corporativo"
		elif arg0 in ["hacker", "liberar", "publicar", "p2p"]:
			modo = "hacker"
	var msg: String = "[DEV] Saltando directo a la decisión de los dos finales (Día 7)...\n"
	if modo == "corporativo":
		msg = "[DEV] Saltando directo al Final Corporativo (Sector Omega)...\n"
	elif modo == "hacker":
		msg = "[DEV] Saltando directo al Final Hacker (ALFA-6 P2P)...\n"
	return {
		"ok": true,
		"stdout": msg,
		"stderr": "",
		"eventos": [{"tipo": "test_finales", "modo": modo}],
	}
