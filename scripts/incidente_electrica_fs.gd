# Proyecto Quimera - Sistema de Analisis Forense
# Copyright (C) 2026 Luis Jimenez
# Licencia: GNU GPL v3.0 (ver LICENSE)

class_name IncidenteElectricaFS
extends RefCounted

const RUTA_HOME: String = "/home/despachador"
const RUTA_DESPACHO: String = "/home/despachador/despacho"
const RUTA_SUBESTACIONES: String = "/home/despachador/subestaciones"
const RUTA_TELEMETRIA: String = "/home/despachador/telemetria"
const RUTA_RESPALDOS: String = "/home/despachador/respaldos"
const RUTA_PAPELERA: String = "/home/despachador/papelera"
const RUTA_CUARENTENA: String = "/home/despachador/cuarentena"

const RUTA_PERFIL_ACTIVO: String = "/home/despachador/despacho/perfil_balanceo.cfg"
const RUTA_REGLA_DESVIO: String = "/home/despachador/despacho/regla_desvio_nocturno.cfg"
const NOMBRE_REGLA_DESVIO: String = "regla_desvio_nocturno.cfg"
const RUTA_MANUAL: String = "/home/despachador/despacho/manual_despacho.txt"
const RUTA_LOG_MW: String = "/home/despachador/telemetria/mw_actual.log"
const RUTA_LOG_HZ: String = "/home/despachador/telemetria/frecuencia_hz.log"
const RUTA_LOG_ALERTA: String = "/home/despachador/telemetria/alerta_desvio.log"

const NOMBRE_PERFIL_PICO_BAK: String = "perfil_balanceo_pico.cfg.bak"
const NOMBRE_PERFIL_BAJA: String = "perfil_temporada_baja.cfg"
const RUTA_HASHES: String = "/home/despachador/respaldos/hashes_despacho.sha256"

const FRECUENCIA_NOMINAL: float = 60.0
const FRECUENCIA_MIN_ESTABLE: float = 59.85
const FRECUENCIA_MAX_ESTABLE: float = 60.15
const DESVIO_MW_CARGA: int = 240
const ORDEN_NODOS: Array[String] = ["norte", "centro", "occidente", "sur"]

var ruta_actual: String = RUTA_HOME
var incidente_resuelto: bool = false
var desvio_fisico_activo: bool = true

var _directorios: Dictionary = {}
var _archivos: Dictionary = {}
var _origen_papelera: Dictionary = {}
var _subestaciones: Dictionary = {}
var _log_alertas: Array[String] = []
var _log_mw_hist: Array[String] = []
var _log_hz_hist: Array[String] = []

var _contenido_perfil_pico: String = ""
var _contenido_perfil_baja: String = ""
var _hash_perfil_pico: String = ""
var _hash_perfil_baja: String = ""
var _hash_regla_desvio: String = ""
var _ultimo_perfil_detectado: String = ""
var _archivos_protegidos: Array[String] = [
	"hashes_despacho.sha256",
	"manual_despacho.txt",
]

var _demanda_total_mw: int = 0
var _generacion_total_mw: int = 0
var _frecuencia_hz: float = FRECUENCIA_NOMINAL
var _shell: ShellLinux = null
var _autocompletado: AutocompletadoTerminal = AutocompletadoTerminal.new()
var _ev_abrir_archivo: String = ""
var _ev_incidente_resuelto: bool = false
var _ev_audio: String = ""
var _ev_fs_cambiado: bool = false
const COMANDOS_AUTOCOMPLETADO: Array[String] = [
	"help", "ayuda", "clear", "cls", "pwd", "whoami", "id", "hostname", "uname", "date", "env", "history",
	"ls", "cd", "tree", "cat", "head", "tail", "abrir", "grep", "find", "echo", "awk", "cut", "sort", "uniq", "wc",
	"diff", "sha256sum", "md5sum", "mv", "cp", "rm", "mkdir", "touch",
	"papelera", "restaurar", "aislar", "cuarentena", "estado", "verificar_despacho",
]


func _init() -> void:
	reiniciar()


func reiniciar() -> void:
	ruta_actual = RUTA_HOME
	incidente_resuelto = false
	desvio_fisico_activo = true
	_ultimo_perfil_detectado = "alterado"

	_directorios = {
		RUTA_HOME: true,
		RUTA_DESPACHO: true,
		RUTA_SUBESTACIONES: true,
		RUTA_TELEMETRIA: true,
		RUTA_RESPALDOS: true,
		RUTA_PAPELERA: true,
	}

	_origen_papelera = {
		NOMBRE_PERFIL_PICO_BAK: RUTA_RESPALDOS,
		"nota_turno_tarde.txt": RUTA_DESPACHO,
		"prueba_subestacion_2025.tmp": RUTA_SUBESTACIONES,
	}

	_subestaciones = {
		"norte": {
			"id": "norte",
			"nombre": "Subestación Norte",
			"activa": true,
			"demanda_mw": 290,
			"capacidad_mw": 330,
			"carga_real_mw": 290,
			"gen_pico_mw": 310,
			"gen_alterada_mw": 220,
			"gen_baja_mw": 220,
			"gen_actual_mw": 220,
			"sobrecarga": false,
		},
		"centro": {
			"id": "centro",
			"nombre": "Subestación Centro",
			"activa": true,
			"demanda_mw": 340,
			"capacidad_mw": 380,
			"carga_real_mw": 340,
			"gen_pico_mw": 350,
			"gen_alterada_mw": 280,
			"gen_baja_mw": 250,
			"gen_actual_mw": 280,
			"sobrecarga": false,
		},
		"occidente": {
			"id": "occidente",
			"nombre": "Subestación Occidente",
			"activa": true,
			"demanda_mw": 280,
			"capacidad_mw": 340,
			"carga_real_mw": 520,
			"gen_pico_mw": 280,
			"gen_alterada_mw": 210,
			"gen_baja_mw": 210,
			"gen_actual_mw": 210,
			"sobrecarga": true,
		},
		"sur": {
			"id": "sur",
			"nombre": "Subestación Sur",
			"activa": false,
			"demanda_mw": 240,
			"capacidad_mw": 300,
			"carga_real_mw": 0,
			"gen_pico_mw": 210,
			"gen_alterada_mw": 150,
			"gen_baja_mw": 180,
			"gen_actual_mw": 0,
			"sobrecarga": false,
		},
	}

	_contenido_perfil_pico = _crear_contenido_perfil_pico()
	_contenido_perfil_baja = _crear_contenido_perfil_baja()
	_hash_perfil_pico = _contenido_perfil_pico.sha256_text()
	_hash_perfil_baja = _contenido_perfil_baja.sha256_text()

	var cfg_norte: String = _crear_cfg_norte()
	var cfg_centro: String = _crear_cfg_centro()
	var cfg_occidente: String = _crear_cfg_occidente()
	var cfg_sur: String = _crear_cfg_sur()

	_archivos = {
		RUTA_MANUAL: _crear_manual_despacho(),
		RUTA_PERFIL_ACTIVO: _crear_contenido_perfil_alterado(),
		RUTA_REGLA_DESVIO: _crear_regla_desvio(),
		RUTA_SUBESTACIONES + "/norte.cfg": cfg_norte,
		RUTA_SUBESTACIONES + "/centro.cfg": cfg_centro,
		RUTA_SUBESTACIONES + "/occidente.cfg": cfg_occidente,
		RUTA_SUBESTACIONES + "/sur.cfg": cfg_sur,
		RUTA_SUBESTACIONES + "/transformadores_t1_t4.log": _crear_log_transformadores(),
		RUTA_RESPALDOS + "/hashes_despacho.sha256": _crear_hashes_oficiales(
			_hash_perfil_pico,
			cfg_norte.sha256_text(),
			cfg_centro.sha256_text(),
			cfg_occidente.sha256_text(),
			cfg_sur.sha256_text()
		),
		RUTA_RESPALDOS + "/" + NOMBRE_PERFIL_BAJA: _contenido_perfil_baja,
		RUTA_RESPALDOS + "/norte.cfg.bak": cfg_norte,
		RUTA_RESPALDOS + "/centro.cfg.bak": cfg_centro,
		RUTA_RESPALDOS + "/sur.cfg.bak": cfg_sur,
		RUTA_PAPELERA + "/" + NOMBRE_PERFIL_PICO_BAK: _contenido_perfil_pico,
		RUTA_PAPELERA + "/nota_turno_tarde.txt": _crear_nota_turno(),
		RUTA_PAPELERA + "/prueba_subestacion_2025.tmp": "# Archivo temporal de calibracion marzo 2025 - descartar.\n",
	}

	_log_alertas = [
		"[19:18] [CRÍTICO] Regla no autorizada detectada en ~/despacho/regla_desvio_nocturno.cfg",
		"[19:21] [SOBRECARGA] Subestación Occidente recibe ramal DESVÍO-AUX (+240 MW sobre nominal)",
		"[19:24] [DISPARO] Subestación Sur aislada por relé de baja frecuencia (< 58.80 Hz)",
		"[19:26] [AUDITORÍA] perfil_balanceo.cfg no coincide con SHA-256 oficial de hora pico",
	]
	_log_mw_hist = [
		"[19:10] DEMANDA=1150 MW | GEN=1150 MW | MARGEN=0 MW (Normal)",
		"[19:18] DEMANDA=1390 MW | GEN=860 MW  | DESVÍO=+240 MW (Occidente)",
	]
	_log_hz_hist = [
		"[19:10] FREC=60.01 Hz | ESTADO=ESTABLE",
		"[19:18] FREC=58.11 Hz | ESTADO=BAJA_FRECUENCIA_CRÍTICA",
	]

	_hash_regla_desvio = _crear_regla_desvio().sha256_text()
	_recalcular_telemetria(false)
	_shell = ShellLinux.new("despachador", "sin-01", RUTA_HOME)
	_shell.comandos_extra_handler = Callable(self, "_manejar_comando_extra_shell")
	_sincronizar_hacia_shell()
	_autocompletado.reiniciar_estado()


func _mapa_protegidos_shell() -> Dictionary:
	var m: Dictionary = {}
	for k: Variant in _archivos.keys():
		var rk: String = str(k)
		var nom: String = rk.get_file()
		if _archivos_protegidos.has(nom):
			m[rk] = true
		elif nom == NOMBRE_PERFIL_PICO_BAK:
			m[rk] = "rm_only"
	return m


func _hash_primer_archivo_por_nombre(nombre: String) -> String:
	for k: Variant in _archivos.keys():
		var rk: String = str(k)
		if rk.get_file() == nombre:
			return str(_archivos[rk]).sha256_text()
	return ""


func _sincronizar_hacia_shell() -> void:
	if _shell == null:
		return
	var dirs_arr: Array[String] = []
	for d: Variant in _directorios.keys():
		dirs_arr.append(str(d))
	_shell.reiniciar_vfs_aislado(dirs_arr, _archivos, "despachador", "sin-01", RUTA_HOME, _mapa_protegidos_shell())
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
	if entrada.begins_with("~/"):
		return _normalizar_ruta(RUTA_HOME + "/" + entrada.substr(2))
	if entrada.begins_with("/"):
		return _normalizar_ruta(entrada)
	return _normalizar_ruta(ruta_actual + "/" + entrada)


func listar_directorio(ruta_dir: String, incluir_ocultos: bool = false) -> Dictionary:
	var dir_norm: String = resolver_ruta(ruta_dir)
	var dirs: Array[String] = []
	var files: Array[String] = []
	if not _directorios.has(dir_norm):
		return {"ok": false, "directorios": dirs, "archivos": files}

	for d_var: Variant in _directorios.keys():
		var d: String = str(d_var)
		if d == dir_norm:
			continue
		if d.get_base_dir() == dir_norm:
			var nombre_d: String = d.get_file()
			if incluir_ocultos or not nombre_d.begins_with("."):
				dirs.append(nombre_d)

	for a_var: Variant in _archivos.keys():
		var a: String = str(a_var)
		if a.get_base_dir() == dir_norm:
			var nombre_a: String = a.get_file()
			if incluir_ocultos or not nombre_a.begins_with("."):
				files.append(nombre_a)

	dirs.sort()
	files.sort()
	return {"ok": true, "directorios": dirs, "archivos": files}


func leer_archivo(ruta_raw: String) -> Dictionary:
	var ruta: String = resolver_ruta(ruta_raw)
	if not _archivos.has(ruta):
		return {"ok": false, "ruta": ruta, "contenido": "", "error": "Archivo no encontrado: " + obtener_ruta_corta(ruta)}
	return {"ok": true, "ruta": ruta, "contenido": str(_archivos[ruta]), "error": ""}


func _regla_desvio_activa() -> bool:
	if _archivos.has(RUTA_REGLA_DESVIO):
		return true
	for k: Variant in _archivos.keys():
		var rk: String = str(k)
		var base_dir: String = rk.get_base_dir()
		if base_dir == RUTA_CUARENTENA or base_dir == RUTA_PAPELERA:
			continue
		if rk.get_file() == NOMBRE_REGLA_DESVIO:
			return true
		if not _hash_regla_desvio.is_empty() and str(_archivos[k]).sha256_text() == _hash_regla_desvio:
			return true
	return false


func cambiar_estado_subestacion(id_nodo: String, activar: bool) -> Dictionary:
	var clave: String = id_nodo.strip_edges().to_lower()
	if not _subestaciones.has(clave):
		return {"ok": false, "mensaje": "Subestación desconocida: " + id_nodo, "audio": "error"}

	var nodo: Dictionary = _subestaciones[clave]
	var nombre: String = str(nodo["nombre"])
	var ya_activa: bool = bool(nodo["activa"])
	if ya_activa == activar:
		var estado_txt: String = "en línea" if activar else "aislada"
		return {"ok": true, "mensaje": "%s ya se encuentra %s." % [nombre, estado_txt], "audio": "tecleo"}

	nodo["activa"] = activar
	var regla_fuera: bool = not _regla_desvio_activa()

	if clave == "occidente" and activar and regla_fuera and desvio_fisico_activo:
		desvio_fisico_activo = false
		_log_alertas.append("[CONTENCIÓN] Occidente reconectada sin regla de desvío: ramal DESVÍO-AUX despejado.")
	elif activar:
		_log_alertas.append("[MANIOBRA] %s reconectada a la Barra Nacional." % nombre)
	else:
		_log_alertas.append("[MANIOBRA] %s aislada de la Barra Nacional." % nombre)

	_recalcular_telemetria(true)
	var accion_txt: String = "reconectada" if activar else "aislada"
	return {
		"ok": true,
		"mensaje": "%s %s | Carga: %d MW | Frecuencia: %.2f Hz" % [nombre, accion_txt, _demanda_total_mw, _frecuencia_hz],
		"audio": "tecleo",
	}


func aislar_desvio_fisico() -> Dictionary:
	if not desvio_fisico_activo:
		return {"ok": true, "mensaje": "El ramal DESVÍO-AUX ya está aislado permanentemente.", "audio": "tecleo"}

	if _regla_desvio_activa():
		_log_alertas.append("[ALERTA REINYECCIÓN] Intento de aislar DESVÍO-AUX fallido: la regla %s sigue activa y reconecta el desvío." % NOMBRE_REGLA_DESVIO)
		_recalcular_telemetria(false)
		_sincronizar_hacia_shell()
		return {
			"ok": false,
			"mensaje": "No se pudo sostener el corte: elimina o aísla %s primero (renombrarla no la desactiva)." % NOMBRE_REGLA_DESVIO,
			"audio": "error",
		}

	desvio_fisico_activo = false
	_log_alertas.append("[CONTENCIÓN] Ramal DESVÍO-AUX desconectado permanentemente (+240 MW eliminados).")
	_recalcular_telemetria(true)
	return {
		"ok": true,
		"mensaje": "Ramal DESVÍO-AUX aislado permanentemente. Carga Occidente normalizada.",
		"audio": "exito",
	}


func obtener_estado_despacho() -> Dictionary:
	var regla_eliminada: bool = not _regla_desvio_activa()
	var desvio_neutralizado: bool = regla_eliminada and not desvio_fisico_activo
	var perfil_tipo: String = _obtener_tipo_perfil_activo()
	var perfil_pico_integro: bool = perfil_tipo == "pico"
	var perfil_baja_activo: bool = perfil_tipo == "baja"

	var todas_activas: bool = true
	var sin_sobrecargas: bool = true
	var lista_nodos: Array[Dictionary] = []

	for id_nodo: String in ORDEN_NODOS:
		var n: Dictionary = _subestaciones[id_nodo]
		if not bool(n["activa"]):
			todas_activas = false
		if bool(n["sobrecarga"]):
			sin_sobrecargas = false
		lista_nodos.append(n.duplicate(true))

	var frec_estable: bool = _frecuencia_hz >= FRECUENCIA_MIN_ESTABLE and _frecuencia_hz <= FRECUENCIA_MAX_ESTABLE
	var carga_y_frec_estables: bool = todas_activas and sin_sobrecargas and frec_estable

	return {
		"demanda_total_mw": _demanda_total_mw,
		"generacion_total_mw": _generacion_total_mw,
		"frecuencia_hz": _frecuencia_hz,
		"regla_desvio_eliminada": regla_eliminada,
		"desvio_fisico_activo": desvio_fisico_activo,
		"desvio_neutralizado": desvio_neutralizado,
		"perfil_tipo": perfil_tipo,
		"perfil_pico_integro": perfil_pico_integro,
		"perfil_temporada_baja_activo": perfil_baja_activo,
		"todas_subestaciones_activas": todas_activas,
		"sin_sobrecargas": sin_sobrecargas,
		"frecuencia_estable": frec_estable,
		"carga_y_frecuencia_estables": carga_y_frec_estables,
		"subestaciones": lista_nodos,
		"incidente_resuelto": incidente_resuelto,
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
		"cls":
			return {"ok": true, "stdout": "", "stderr": "", "clear": true, "eventos": []}
		"abrir", "open":
			_sincronizar_desde_shell()
			return _convertir_res_a_shell(_cmd_abrir(args))
		"papelera", "trash":
			_sincronizar_desde_shell()
			return _convertir_res_a_shell(_cmd_ls([RUTA_PAPELERA]))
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
		"aislar", "cuarentena":
			_sincronizar_desde_shell()
			var r_ais: Dictionary = _cmd_aislar(args)
			_sincronizar_hacia_shell()
			return _convertir_res_a_shell(r_ais)
		"estado":
			_sincronizar_desde_shell()
			return _convertir_res_a_shell(_cmd_estado())
		"verificar_despacho":
			_sincronizar_desde_shell()
			return _convertir_res_a_shell(_cmd_verificar_despacho())
		_:
			return {}


func ejecutar_comando(linea_raw: String) -> Dictionary:
	var limpia: String = linea_raw.strip_edges()
	if limpia.is_empty():
		return _res(true, "", "tecleo")
	if _shell == null:
		_sincronizar_hacia_shell()

	_ev_abrir_archivo = ""
	_ev_incidente_resuelto = false
	_ev_audio = ""
	_ev_fs_cambiado = false
	var cwd_prev: String = _shell.cwd
	var cant_prev: int = _shell._nodos.size()
	var perfil_prev: String = str(_archivos.get(RUTA_PERFIL_ACTIVO, ""))
	var bak_hash_prev: String = _hash_primer_archivo_por_nombre(NOMBRE_PERFIL_PICO_BAK)
	var regla_prev: bool = _archivos.has(RUTA_REGLA_DESVIO)

	var r_sh: Dictionary = _shell.ejecutar_linea(limpia)
	_sincronizar_desde_shell()

	var perfil_act: String = str(_archivos.get(RUTA_PERFIL_ACTIVO, ""))
	var bak_hash_act: String = _hash_primer_archivo_por_nombre(NOMBRE_PERFIL_PICO_BAK)
	var regla_act: bool = _archivos.has(RUTA_REGLA_DESVIO)
	var bak_corrupto_o_cambio: bool = (bak_hash_act != bak_hash_prev) or (bak_hash_act != _hash_perfil_pico and _obtener_tipo_perfil_activo() != "pico")
	if perfil_act != perfil_prev or regla_act != regla_prev or _shell._nodos.size() != cant_prev or bak_corrupto_o_cambio:
		_procesar_efectos_archivo(RUTA_REGLA_DESVIO if (regla_prev and not regla_act) else "", RUTA_PERFIL_ACTIVO if (perfil_act != perfil_prev) else "")
		_sincronizar_hacia_shell()

	var est_obj: Dictionary = obtener_estado_despacho()
	if bool(est_obj.get("incidente_resuelto", false)):
		incidente_resuelto = true
		_ev_incidente_resuelto = true

	var fs_cambio: bool = _ev_fs_cambiado or (_shell.cwd != cwd_prev) or (_shell._nodos.size() != cant_prev) or (perfil_act != perfil_prev) or (regla_act != regla_prev) or (bak_hash_act != bak_hash_prev)
	var ok_r: bool = bool(r_sh.get("ok", false))
	var out_s: String = str(r_sh.get("stdout", ""))
	var err_s: String = str(r_sh.get("stderr", ""))
	var texto_final: String = ""
	if not out_s.is_empty():
		texto_final += out_s if out_s.contains("[color=") else ("[color=#9bdbf0]%s[/color]" % _esc(out_s))
	if not err_s.is_empty():
		texto_final += err_s if err_s.contains("[color=") else ("[color=#ef4444]%s[/color]" % _esc(err_s))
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
	var txt: String = (
		"[color=#f5a623]=== COMANDOS SCADA-RED 9.1 (CENTRO DE DESPACHO) ===[/color]\n" +
		"  [color=#38bdf8]ls [-a|-l|-la] [ruta][/color]   Listar directorios y archivos\n" +
		"  [color=#38bdf8]cd <carpeta>[/color]             Cambiar de directorio\n" +
		"  [color=#38bdf8]pwd | tree [-a][/color]          Mostrar ruta actual o árbol\n" +
		"  [color=#38bdf8]cat | head | tail <arch>[/color] Leer archivos o logs de telemetría\n" +
		"  [color=#38bdf8]abrir <archivo>[/color]          Abrir archivo en el visor derecho\n" +
		"  [color=#38bdf8]grep [-i|-r] <txt> [rut][/color] Buscar texto en logs y configuraciones\n" +
		"  [color=#38bdf8]find [ruta] [-name pat][/color]  Localizar archivos por patrón\n" +
		"  [color=#38bdf8]diff <a1> <a2>[/color]           Comparar dos archivos de despacho\n" +
		"  [color=#38bdf8]sha256sum <archivo>[/color]      Calcular firma SHA-256\n" +
		"  [color=#38bdf8]mv <orig> <dest>[/color]         Mover o renombrar archivos\n" +
		"  [color=#38bdf8]cp <orig> <dest>[/color]         Copiar archivo o respaldo\n" +
		"  [color=#38bdf8]rm [-f] <archivo>[/color]        Eliminar regla o archivo malicioso\n" +
		"  [color=#38bdf8]restaurar <archivo>[/color]      Restaurar archivo desde papelera\n" +
		"  [color=#38bdf8]aislar <regla|desvio>[/color]    Mover regla a cuarentena o cortar desvío\n" +
		"  [color=#38bdf8]estado[/color]                   Ver resumen MW / Hz / subestaciones\n" +
		"  [color=#34d399]verificar_despacho[/color]       Validar cierre del incidente"
	)
	return _res(true, txt, "tecleo")


func _cmd_ls(args: Array[String]) -> Dictionary:
	var incluir_ocultos: bool = false
	var largo: bool = false
	var objetivo: String = ruta_actual

	for a: String in args:
		if a.begins_with("-"):
			if a == "-a":
				incluir_ocultos = true
			elif a == "-l":
				largo = true
			elif a == "-la" or a == "-al":
				incluir_ocultos = true
				largo = true
			else:
				return _res(false, "[color=#f5a623]ls: opción no soportada '%s'.[/color]" % _esc(a), "error")
		else:
			objetivo = resolver_ruta(a)

	if _archivos.has(objetivo):
		var nom: String = objetivo.get_file()
		var out_unico: String = "-rw-r--r-- desp %5d %s" % [str(_archivos[objetivo]).length(), _esc(nom)] if largo else _esc(nom)
		return _res(true, out_unico, "tecleo")

	var res_dir: Dictionary = listar_directorio(objetivo, incluir_ocultos)
	if not bool(res_dir.get("ok", false)):
		return _res(false, "[color=#ef4444]ls: no existe '%s'.[/color]" % _esc(obtener_ruta_corta(objetivo)), "error")

	var dirs: Array[String] = res_dir["directorios"]
	var files: Array[String] = res_dir["archivos"]
	if dirs.is_empty() and files.is_empty():
		return _res(true, "[color=#94a3b8](carpeta vacía)[/color]", "tecleo")

	var lineas: Array[String] = []
	if largo:
		for d: String in dirs:
			lineas.append("[color=#38bdf8]drwxr-xr-x desp     - %s/[/color]" % _esc(d))
		for f: String in files:
			var rf: String = objetivo + "/" + f
			lineas.append("-rw-r--r-- desp %5d %s" % [str(_archivos[rf]).length(), _esc(f)])
		return _res(true, "\n".join(lineas), "tecleo")

	for d: String in dirs:
		lineas.append("[color=#38bdf8]%s/[/color]" % _esc(d))
	for f: String in files:
		lineas.append(_esc(f))
	return _res(true, "  ".join(lineas), "tecleo")


func _cmd_cd(args: Array[String]) -> Dictionary:
	var raw: String = "~" if args.is_empty() else args[0]
	var destino: String = resolver_ruta(raw)
	if _archivos.has(destino):
		return _res(false, "[color=#ef4444]cd: '%s' es un archivo.[/color]" % _esc(raw), "error")
	if not _directorios.has(destino):
		return _res(false, "[color=#ef4444]cd: no existe la carpeta '%s'.[/color]" % _esc(raw), "error")
	ruta_actual = destino
	return _res(true, "[color=#94a3b8]Directorio actual: %s[/color]" % _esc(obtener_ruta_corta()), "tecleo", false, "", false, true)


func _cmd_tree(args: Array[String]) -> Dictionary:
	var ocultos: bool = args.has("-a")
	var lineas: Array[String] = [obtener_ruta_corta(ruta_actual)]
	_construir_tree(ruta_actual, "", ocultos, lineas)
	return _res(true, "\n".join(lineas), "tecleo")


func _construir_tree(dir: String, prefijo: String, ocultos: bool, out: Array[String]) -> void:
	var listado: Dictionary = listar_directorio(dir, ocultos)
	if not bool(listado["ok"]):
		return
	var entradas: Array[String] = []
	for d: String in listado["directorios"]:
		entradas.append("D:" + d)
	for f: String in listado["archivos"]:
		entradas.append("F:" + f)
	for i: int in range(entradas.size()):
		var ult: bool = i == entradas.size() - 1
		var rama: String = "└── " if ult else "├── "
		var sig_pref: String = prefijo + ("    " if ult else "│   ")
		var item: String = entradas[i]
		var nom: String = item.substr(2)
		if item.begins_with("D:"):
			out.append(prefijo + rama + "[color=#38bdf8]%s/[/color]" % _esc(nom))
			_construir_tree(dir + "/" + nom, sig_pref, ocultos, out)
		else:
			out.append(prefijo + rama + _esc(nom))


func _cmd_cat(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#f5a623]Uso: cat <archivo>[/color]", "error")
	var lectura: Dictionary = leer_archivo(args[0])
	if not bool(lectura["ok"]):
		return _res(false, "[color=#ef4444]%s[/color]" % _esc(str(lectura["error"])), "error")
	return _res(true, _esc(str(lectura["contenido"])).strip_edges(), "tecleo")


func _cmd_head_tail(args: Array[String], es_head: bool) -> Dictionary:
	var cantidad: int = 6
	var ruta_arg: String = ""
	var i: int = 0
	while i < args.size():
		if args[i] == "-n" and i + 1 < args.size():
			cantidad = clampi(int(args[i + 1]), 1, 50)
			i += 2
			continue
		ruta_arg = args[i]
		i += 1
	if ruta_arg.is_empty():
		return _res(false, "[color=#f5a623]Uso: %s [-n N] <archivo>[/color]" % ("head" if es_head else "tail"), "error")
	var lectura: Dictionary = leer_archivo(ruta_arg)
	if not bool(lectura["ok"]):
		return _res(false, "[color=#ef4444]%s[/color]" % _esc(str(lectura["error"])), "error")
	var todas: PackedStringArray = str(lectura["contenido"]).split("\n")
	var slice: Array[String] = []
	if es_head:
		for idx: int in range(mini(cantidad, todas.size())):
			slice.append(_esc(todas[idx]))
	else:
		var inicio: int = maxi(0, todas.size() - cantidad)
		for idx: int in range(inicio, todas.size()):
			slice.append(_esc(todas[idx]))
	return _res(true, "\n".join(slice), "tecleo")


func _cmd_abrir(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#f5a623]Uso: abrir <archivo>[/color]", "error")
	var ruta: String = resolver_ruta(args[0])
	if not _archivos.has(ruta):
		return _res(false, "[color=#ef4444]abrir: no existe '%s'.[/color]" % _esc(args[0]), "error")
	return _res(true, "[color=#34d399]Abierto en visor: %s[/color]" % _esc(obtener_ruta_corta(ruta)), "tecleo", false, ruta)


func _cmd_grep(args: Array[String]) -> Dictionary:
	var ignorar_mayus: bool = false
	var recursivo: bool = false
	var posicionales: Array[String] = []
	for a: String in args:
		if a == "-i":
			ignorar_mayus = true
		elif a == "-r":
			recursivo = true
		elif a == "-ir" or a == "-ri":
			ignorar_mayus = true
			recursivo = true
		else:
			posicionales.append(a)

	if posicionales.is_empty():
		return _res(false, "[color=#f5a623]Uso: grep [-i] [-r] <texto> [archivo_o_carpeta][/color]", "error")

	var patron: String = posicionales[0]
	var clave_patron: String = patron.to_lower() if ignorar_mayus else patron
	var objetivo: String = ruta_actual if posicionales.size() < 2 else resolver_ruta(posicionales[1])
	var candidatos: Array[String] = []

	if _archivos.has(objetivo):
		candidatos.append(objetivo)
	elif _directorios.has(objetivo):
		var prefijo: String = objetivo + "/"
		for r_var: Variant in _archivos.keys():
			var r: String = str(r_var)
			if r.begins_with(prefijo):
				if recursivo or posicionales.size() < 2 or r.get_base_dir() == objetivo:
					candidatos.append(r)
	else:
		return _res(false, "[color=#ef4444]grep: ruta no encontrada '%s'.[/color]" % _esc(obtener_ruta_corta(objetivo)), "error")

	candidatos.sort()
	var hits: Array[String] = []
	for ruta_f: String in candidatos:
		var lineas: PackedStringArray = str(_archivos[ruta_f]).split("\n")
		for idx: int in range(lineas.size()):
			var l: String = lineas[idx]
			var comp: String = l.to_lower() if ignorar_mayus else l
			if comp.find(clave_patron) != -1:
				hits.append("[color=#38bdf8]%s:%d[/color]: %s" % [_esc(obtener_ruta_corta(ruta_f)), idx + 1, _esc(l)])

	if hits.is_empty():
		return _res(true, "[color=#94a3b8]Sin coincidencias para '%s'.[/color]" % _esc(patron), "tecleo")
	return _res(true, "\n".join(hits), "tecleo")


func _cmd_find(args: Array[String]) -> Dictionary:
	var raiz: String = ruta_actual
	var patron: String = ""
	var i: int = 0
	while i < args.size():
		if args[i] == "-name" and i + 1 < args.size():
			patron = args[i + 1].to_lower()
			i += 2
			continue
		raiz = resolver_ruta(args[i])
		i += 1
	if not _directorios.has(raiz):
		return _res(false, "[color=#ef4444]find: carpeta no existe '%s'.[/color]" % _esc(obtener_ruta_corta(raiz)), "error")

	var hallados: Array[String] = []
	var pref: String = raiz + "/"
	for r_var: Variant in _archivos.keys():
		var r: String = str(r_var)
		if not r.begins_with(pref):
			continue
		var nom: String = r.get_file().to_lower()
		if patron.is_empty() or nom.match(patron):
			hallados.append(obtener_ruta_corta(r))
	hallados.sort()
	if hallados.is_empty():
		return _res(true, "[color=#94a3b8](sin resultados)[/color]", "tecleo")
	return _res(true, "\n".join(hallados), "tecleo")


func _cmd_diff(args: Array[String]) -> Dictionary:
	if args.size() < 2:
		return _res(false, "[color=#f5a623]Uso: diff <archivo1> <archivo2>[/color]", "error")
	var r1: String = resolver_ruta(args[0])
	var r2: String = resolver_ruta(args[1])
	if not _archivos.has(r1):
		return _res(false, "[color=#ef4444]diff: no existe '%s'.[/color]" % _esc(args[0]), "error")
	if not _archivos.has(r2):
		return _res(false, "[color=#ef4444]diff: no existe '%s'.[/color]" % _esc(args[1]), "error")

	var l1: PackedStringArray = str(_archivos[r1]).strip_edges().split("\n")
	var l2: PackedStringArray = str(_archivos[r2]).strip_edges().split("\n")
	var out: Array[String] = []
	var max_n: int = maxi(l1.size(), l2.size())
	for i: int in range(max_n):
		var a: String = l1[i] if i < l1.size() else ""
		var b: String = l2[i] if i < l2.size() else ""
		if a != b:
			if i < l1.size():
				out.append("[color=#ef4444]- %s[/color]" % _esc(a))
			if i < l2.size():
				out.append("[color=#34d399]+ %s[/color]" % _esc(b))
	if out.is_empty():
		return _res(true, "[color=#34d399]Sin diferencias: ambos archivos son idénticos.[/color]", "tecleo")
	return _res(true, "\n".join(out), "tecleo")


func _cmd_sha256sum(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#f5a623]Uso: sha256sum <archivo>[/color]", "error")
	var out: Array[String] = []
	for a: String in args:
		var r: String = resolver_ruta(a)
		if not _archivos.has(r):
			return _res(false, "[color=#ef4444]sha256sum: no existe '%s'.[/color]" % _esc(a), "error")
		var digest: String = str(_archivos[r]).sha256_text()
		out.append("[color=#f5a623]%s[/color]  %s" % [digest, _esc(obtener_ruta_corta(r))])
	return _res(true, "\n".join(out), "tecleo")


func _cmd_mv(args: Array[String]) -> Dictionary:
	if args.size() < 2:
		return _res(false, "[color=#f5a623]Uso: mv <origen> <destino>[/color]", "error")
	var orig: String = resolver_ruta(args[0])
	if not _archivos.has(orig):
		return _res(false, "[color=#ef4444]mv: no existe '%s'.[/color]" % _esc(args[0]), "error")
	var dest: String = resolver_ruta(args[1])
	if _directorios.has(dest):
		dest = dest + "/" + orig.get_file()
	elif not _directorios.has(dest.get_base_dir()):
		return _res(false, "[color=#ef4444]mv: carpeta destino no existe '%s'.[/color]" % _esc(obtener_ruta_corta(dest.get_base_dir())), "error")

	if orig == dest:
		return _res(true, "[color=#94a3b8]Origen y destino son iguales.[/color]", "tecleo")

	_archivos[dest] = _archivos[orig]
	_archivos.erase(orig)
	_procesar_efectos_archivo(orig, dest)
	return _res(
		true,
		"[color=#34d399]Movido: %s -> %s[/color]" % [_esc(obtener_ruta_corta(orig)), _esc(obtener_ruta_corta(dest))],
		"tecleo",
		false,
		"",
		false,
		true
	)


func _cmd_cp(args: Array[String]) -> Dictionary:
	if args.size() < 2:
		return _res(false, "[color=#f5a623]Uso: cp <origen> <destino>[/color]", "error")
	var orig: String = resolver_ruta(args[0])
	if not _archivos.has(orig):
		return _res(false, "[color=#ef4444]cp: no existe '%s'.[/color]" % _esc(args[0]), "error")
	var dest: String = resolver_ruta(args[1])
	if _directorios.has(dest):
		dest = dest + "/" + orig.get_file()
	elif not _directorios.has(dest.get_base_dir()):
		return _res(false, "[color=#ef4444]cp: carpeta destino no existe '%s'.[/color]" % _esc(obtener_ruta_corta(dest.get_base_dir())), "error")

	_archivos[dest] = _archivos[orig]
	_procesar_efectos_archivo(orig, dest)
	return _res(
		true,
		"[color=#34d399]Copiado: %s -> %s[/color]" % [_esc(obtener_ruta_corta(orig)), _esc(obtener_ruta_corta(dest))],
		"tecleo",
		false,
		"",
		false,
		true
	)


func _cmd_rm(args: Array[String]) -> Dictionary:
	var rutas: Array[String] = []
	for a: String in args:
		if a == "-f" or a == "-r" or a == "-rf" or a == "-fr":
			continue
		rutas.append(a)
	if rutas.is_empty():
		return _res(false, "[color=#f5a623]Uso: rm [-f] <archivo>[/color]", "error")

	var orig: String = resolver_ruta(rutas[0])
	if not _archivos.has(orig):
		return _res(false, "[color=#ef4444]rm: no existe '%s'.[/color]" % _esc(rutas[0]), "error")

	var nom: String = orig.get_file()
	if _archivos_protegidos.has(nom):
		return _res(false, "[color=#f5a623]rm: '%s' está protegido por la política de despacho.[/color]" % _esc(nom), "error")
	if nom == NOMBRE_PERFIL_PICO_BAK and orig.get_base_dir() == RUTA_PAPELERA:
		return _res(false, "[color=#f5a623]rm: no elimines el respaldo oficial '%s'; restáuralo en ~/despacho/perfil_balanceo.cfg.[/color]" % _esc(nom), "error")

	_archivos.erase(orig)
	if orig == RUTA_REGLA_DESVIO:
		_log_alertas.append("[CONTENCIÓN] Regla no autorizada eliminada de ~/despacho/. Falta aislar ramal DESVÍO-AUX en el simulador si sigue activo.")
		_recalcular_telemetria(false)
		_sincronizar_hacia_shell()
		return _res(
			true,
			"[color=#34d399]Eliminado: %s.[/color]\n[color=#f5a623]Siguiente paso: usa 'aislar desvio' o el botón [AISLAR DESVÍO] en el Simulador de Subestaciones.[/color]" % _esc(obtener_ruta_corta(orig)),
			"tecleo",
			false,
			"",
			false,
			true
		)

	_recalcular_telemetria(false)
	_sincronizar_hacia_shell()
	return _res(true, "[color=#34d399]Eliminado: %s[/color]" % _esc(obtener_ruta_corta(orig)), "tecleo", false, "", false, true)


func _cmd_restaurar(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#f5a623]Uso: restaurar <archivo_en_papelera>[/color]", "error")
	var nom: String = args[0].get_file()
	var orig: String = RUTA_PAPELERA + "/" + nom
	if not _archivos.has(orig):
		return _res(false, "[color=#ef4444]restaurar: '%s' no se encuentra en ~/papelera/.[/color]" % _esc(nom), "error")

	var dest: String = str(_origen_papelera.get(nom, RUTA_RESPALDOS)) + "/" + nom
	if nom == NOMBRE_PERFIL_PICO_BAK:
		dest = RUTA_PERFIL_ACTIVO
	_archivos[dest] = _archivos[orig]
	_archivos.erase(orig)
	_procesar_efectos_archivo(orig, dest)
	return _res(
		true,
		"[color=#34d399]Restaurado: %s -> %s[/color]" % [_esc(nom), _esc(obtener_ruta_corta(dest))],
		"tecleo",
		false,
		"",
		false,
		true
	)


func _cmd_aislar(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#f5a623]Uso: aislar <desvio | regla_desvio_nocturno.cfg | ruta>[/color]", "error")
	var arg_low: String = args[0].to_lower()
	if arg_low == "desvio" or arg_low == "desvio-aux" or arg_low == "desvío":
		var res_iso: Dictionary = aislar_desvio_fisico()
		var col: String = "#34d399" if bool(res_iso["ok"]) else "#f5a623"
		return _res(bool(res_iso["ok"]), "[color=%s]%s[/color]" % [col, _esc(str(res_iso["mensaje"]))], str(res_iso["audio"]), false, "", false, true)

	var orig: String = resolver_ruta(args[0])
	if not _archivos.has(orig):
		return _res(false, "[color=#ef4444]aislar: no existe '%s'.[/color]" % _esc(args[0]), "error")
	if _archivos_protegidos.has(orig.get_file()):
		return _res(false, "[color=#f5a623]aislar: '%s' es un archivo crítico protegido y no puede moverse a cuarentena.[/color]" % _esc(orig.get_file()), "error")
	if not _directorios.has(RUTA_CUARENTENA):
		_directorios[RUTA_CUARENTENA] = true
	var dest: String = RUTA_CUARENTENA + "/" + orig.get_file()
	_archivos[dest] = _archivos[orig]
	_archivos.erase(orig)
	_procesar_efectos_archivo(orig, dest)
	return _res(
		true,
		"[color=#34d399]Aislado en cuarentena: %s -> %s[/color]" % [_esc(obtener_ruta_corta(orig)), _esc(obtener_ruta_corta(dest))],
		"tecleo",
		false,
		"",
		false,
		true
	)


func _cmd_estado() -> Dictionary:
	var est: Dictionary = obtener_estado_despacho()
	var col_f: String = "#34d399" if bool(est["frecuencia_estable"]) else "#ef4444"
	var txt: String = (
		"[color=#f5a623]=== TELEMETRÍA EN VIVO (SIN-01) ===[/color]\n" +
		"  Demanda total:    %d MW\n" % int(est["demanda_total_mw"]) +
		"  Generación total: %d MW\n" % int(est["generacion_total_mw"]) +
		"  Frecuencia:       [color=%s]%.2f Hz[/color] (meta: 59.85–60.15 Hz)\n" % [col_f, float(est["frecuencia_hz"])] +
		"  Regla desvío:     %s\n" % ("ELIMINADA/AISLADA" if bool(est["regla_desvio_eliminada"]) else "ACTIVA en ~/despacho/") +
		"  Ramal DESVÍO-AUX: %s\n" % ("AISLADO" if not bool(est["desvio_fisico_activo"]) else "CONECTADO (+240 MW)") +
		"  Perfil balanceo:  %s" % str(est["perfil_tipo"]).to_upper()
	)
	return _res(true, txt, "tecleo")


func _cmd_verificar_despacho() -> Dictionary:
	var est: Dictionary = obtener_estado_despacho()
	var ok_desvio: bool = bool(est["desvio_neutralizado"])
	var ok_perfil: bool = bool(est["perfil_pico_integro"])
	var ok_estab: bool = bool(est["carga_y_frecuencia_estables"])

	if ok_desvio and ok_perfil and ok_estab:
		incidente_resuelto = true
		_log_alertas.append("[RESUELTO] Despacho Nacional verificado: %.2f Hz | %d/%d MW | sin sobrecargas." % [
			float(est["frecuencia_hz"]),
			int(est["generacion_total_mw"]),
			int(est["demanda_total_mw"]),
		])
		_recalcular_telemetria(false)
		_sincronizar_hacia_shell()
		return _res(
			true,
			"[color=#34d399][OK] DESPACHO NACIONAL ESTABILIZADO Y VERIFICADO.[/color]\nCarga equilibrada, desvío aislado y perfil hora pico íntegro (SHA-256 validado).",
			"exito",
			false,
			"",
			true,
			true
		)

	var pendientes: Array[String] = ["[color=#f5a623][!] Verificación incompleta:[/color]"]
	if not ok_desvio:
		if not bool(est["regla_desvio_eliminada"]):
			pendientes.append("  - Elimina o aísla ~/despacho/%s." % NOMBRE_REGLA_DESVIO)
		if bool(est["desvio_fisico_activo"]):
			pendientes.append("  - Aísla el ramal DESVÍO-AUX (usa 'aislar desvio' o el botón del Simulador).")
	if not ok_perfil:
		if bool(est["perfil_temporada_baja_activo"]):
			pendientes.append("  - ALERTA DESEQUILIBRIO: perfil_temporada_baja.cfg activo en hora pico. Revisa ~/telemetria/alerta_desvio.log y restaura perfil_balanceo_pico.cfg.bak.")
		else:
			pendientes.append("  - Restaura el respaldo íntegro de hora pico en ~/despacho/perfil_balanceo.cfg (verifica con sha256sum).")
	if not ok_estab:
		if not bool(est["todas_subestaciones_activas"]):
			pendientes.append("  - Reconecta las subestaciones aisladas (ej. Subestación Sur) en el Simulador.")
		if not bool(est["sin_sobrecargas"]):
			pendientes.append("  - Persiste sobrecarga regional en la red.")
		if not bool(est["frecuencia_estable"]):
			pendientes.append("  - Frecuencia fuera de rango: %.2f Hz (requiere 59.85–60.15 Hz)." % float(est["frecuencia_hz"]))

	return _res(false, "\n".join(pendientes), "error", false, "", false, true)


func _procesar_efectos_archivo(orig: String, dest: String) -> void:
	if orig == RUTA_REGLA_DESVIO and dest != RUTA_REGLA_DESVIO:
		_log_alertas.append("[CONTENCIÓN] Regla %s retirada de ~/despacho/ hacia %s." % [NOMBRE_REGLA_DESVIO, obtener_ruta_corta(dest)])

	var perfil_ahora: String = _obtener_tipo_perfil_activo()
	if dest == RUTA_PERFIL_ACTIVO:
		if perfil_ahora == "baja":
			_log_alertas.append(
				"[ALERTA DESEQUILIBRIO] Perfil temporada baja cargado en hora pico 19:30 -> déficit de generación (cap. 860 MW). Restaura perfil_balanceo_pico.cfg.bak."
			)
		elif perfil_ahora == "pico":
			_log_alertas.append("[INTEGRIDAD OK] Perfil oficial de hora pico (1150 MW) restaurado en ~/despacho/perfil_balanceo.cfg.")

	# Anti-bloqueo: asegurar que el respaldo pico oficial no se pierda si el usuario sobrescribe perfil_balanceo.cfg
	var existe_copia_pico: bool = false
	for r_var: Variant in _archivos.keys():
		if str(_archivos[r_var]) == _contenido_perfil_pico:
			existe_copia_pico = true
			break
	if not existe_copia_pico:
		_archivos[RUTA_PAPELERA + "/" + NOMBRE_PERFIL_PICO_BAK] = _contenido_perfil_pico
		_log_alertas.append("[RESPALDO AUTO] Copia de seguridad %s disponible nuevamente en ~/papelera/." % NOMBRE_PERFIL_PICO_BAK)

	_ultimo_perfil_detectado = perfil_ahora
	_recalcular_telemetria(true)


func _obtener_tipo_perfil_activo() -> String:
	if not _archivos.has(RUTA_PERFIL_ACTIVO):
		return "faltante"
	var h: String = str(_archivos[RUTA_PERFIL_ACTIVO]).sha256_text()
	if h == _hash_perfil_pico:
		return "pico"
	if h == _hash_perfil_baja:
		return "baja"
	return "alterado"


func _recalcular_telemetria(registrar_muestra: bool) -> void:
	var perfil: String = _obtener_tipo_perfil_activo()
	var demanda_sum: int = 0
	var gen_sum: int = 0

	for id_nodo: String in ORDEN_NODOS:
		var nodo: Dictionary = _subestaciones[id_nodo]
		if not bool(nodo["activa"]):
			nodo["carga_real_mw"] = 0
			nodo["gen_actual_mw"] = 0
			nodo["sobrecarga"] = false
			continue

		var carga_nodo: int = int(nodo["demanda_mw"])
		if id_nodo == "occidente" and desvio_fisico_activo:
			carga_nodo += DESVIO_MW_CARGA

		var gen_nodo: int = int(nodo["gen_alterada_mw"])
		if perfil == "pico":
			gen_nodo = int(nodo["gen_pico_mw"])
		elif perfil == "baja":
			gen_nodo = int(nodo["gen_baja_mw"])
		elif perfil == "faltante":
			gen_nodo = 0

		nodo["carga_real_mw"] = carga_nodo
		nodo["gen_actual_mw"] = gen_nodo
		nodo["sobrecarga"] = carga_nodo > int(nodo["capacidad_mw"])
		demanda_sum += carga_nodo
		gen_sum += gen_nodo

	_demanda_total_mw = demanda_sum
	_generacion_total_mw = gen_sum
	if demanda_sum == 0 and gen_sum == 0:
		_frecuencia_hz = 0.0
	else:
		_frecuencia_hz = clampf(FRECUENCIA_NOMINAL + float(gen_sum - demanda_sum) / 280.0, 57.50, 61.50)

	if registrar_muestra:
		_log_mw_hist.append("[19:30] DEMANDA=%d MW | GEN=%d MW | PERFIL=%s" % [demanda_sum, gen_sum, perfil.to_upper()])
		if _log_mw_hist.size() > 10:
			_log_mw_hist.pop_front()
		var tag_hz: String = "ESTABLE" if (_frecuencia_hz >= FRECUENCIA_MIN_ESTABLE and _frecuencia_hz <= FRECUENCIA_MAX_ESTABLE) else "FUERA_RANGO"
		_log_hz_hist.append("[19:30] FREC=%.2f Hz | ESTADO=%s" % [_frecuencia_hz, tag_hz])
		if _log_hz_hist.size() > 10:
			_log_hz_hist.pop_front()

	_archivos[RUTA_LOG_MW] = (
		"=== TELEMETRÍA DE CARGA REGIONAL (MW) ===\n" +
		"\n".join(_log_mw_hist) + "\n" +
		"ACTUAL: DEMANDA=%d MW | GENERACIÓN=%d MW | DIF=%+d MW\n" % [demanda_sum, gen_sum, gen_sum - demanda_sum]
	)
	_archivos[RUTA_LOG_HZ] = (
		"=== TELEMETRÍA DE FRECUENCIA NACIONAL (Hz) ===\n" +
		"\n".join(_log_hz_hist) + "\n" +
		"ACTUAL: %.2f Hz (Nominal: 60.00 Hz | Banda estable: 59.85–60.15 Hz)\n" % _frecuencia_hz
	)
	_archivos[RUTA_LOG_ALERTA] = (
		"=== BITÁCORA DE ALERTAS Y DESVÍOS (SIN-01) ===\n" +
		"\n".join(_log_alertas) + "\n"
	)


func _normalizar_ruta(ruta: String) -> String:
	var partes: PackedStringArray = ruta.replace("\\", "/").split("/")
	var pila: Array[String] = []
	for p: String in partes:
		if p.is_empty() or p == ".":
			continue
		if p == "..":
			if not pila.is_empty():
				pila.pop_back()
		else:
			pila.append(p)
	if pila.is_empty():
		return "/"
	return "/" + "/".join(pila)


func _tokenizar(linea: String) -> Array[String]:
	var tokens: Array[String] = []
	var actual: String = ""
	var en_comillas: bool = false
	var comilla: String = ""
	for i: int in range(linea.length()):
		var ch: String = linea[i]
		if en_comillas:
			if ch == comilla:
				en_comillas = false
			else:
				actual += ch
		elif ch == "\"" or ch == "'":
			en_comillas = true
			comilla = ch
		elif ch == " " or ch == "\t":
			if not actual.is_empty():
				tokens.append(actual)
				actual = ""
		else:
			actual += ch
	if not actual.is_empty():
		tokens.append(actual)
	return tokens


func _esc(txt: String) -> String:
	return txt.replace("[", "[lb]")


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


func _crear_manual_despacho() -> String:
	return """MANUAL RÁPIDO — CENTRO DE DESPACHO NACIONAL (SCADA-RED 9.1)
===============================================================
Situación: Hora pico 19:30 | Demanda nominal esperada: 1150 MW
Frecuencia nominal: 60.00 Hz (banda estable: 59.85 – 60.15 Hz)

Procedimiento sugerido:
  1. Inspecciona ~/telemetria/ (mw_actual.log, frecuencia_hz.log, alerta_desvio.log).
  2. Revisa ~/despacho/, ~/subestaciones/ y ~/papelera/nota_turno_tarde.txt.
  3. Verifica integridad con: sha256sum ~/despacho/perfil_balanceo.cfg
     y compara contra ~/respaldos/hashes_despacho.sha256.
  4. Elimina o aísla ~/despacho/regla_desvio_nocturno.cfg (rm / aislar).
  5. Aísla el ramal físico DESVÍO-AUX desde el Simulador o con: aislar desvio.
  6. Restaura el respaldo íntegro de hora pico en ~/despacho/perfil_balanceo.cfg.
     (Cargar perfil_temporada_baja.cfg genera déficit de frecuencia en hora pico.)
  7. Reconecta Subestación Sur en el Simulador y ejecuta: verificar_despacho.
"""


func _crear_contenido_perfil_pico() -> String:
	return """# PERFIL DE BALANCEO ELÉCTRICO — HORA PICO (OFICIAL)
perfil=HORA_PICO_1930
generacion_norte_mw=310
generacion_centro_mw=350
generacion_occidente_mw=280
generacion_sur_mw=210
capacidad_total_mw=1150
desvio_auxiliar_habilitado=false
estado=CERTIFICADO_CEN_2026
"""


func _crear_contenido_perfil_alterado() -> String:
	return """# PERFIL DE BALANCEO ELÉCTRICO — MODIFICADO
perfil=ALTERADO_DESVIO
generacion_norte_mw=220
generacion_centro_mw=280
generacion_occidente_mw=210
generacion_sur_mw=150
capacidad_total_mw=860
desvio_auxiliar_habilitado=true
estado=NO_AUTORIZADO
"""


func _crear_contenido_perfil_baja() -> String:
	return """# PERFIL DE BALANCEO ELÉCTRICO — TEMPORADA BAJA (MADRUGADA)
perfil=TEMPORADA_BAJA_0300
generacion_norte_mw=220
generacion_centro_mw=250
generacion_occidente_mw=210
generacion_sur_mw=180
capacidad_total_mw=860
desvio_auxiliar_habilitado=false
nota=INSUFICIENTE_PARA_HORA_PICO_1930
"""


func _crear_regla_desvio() -> String:
	return """# REGLA DE REDIRECCIÓN NO AUTORIZADA
origen=BARRA_OCCIDENTE_T3
destino=ENLACE_DESVIO_AUX
carga_inyectada_mw=240
reinyeccion_automatica=true
responsable=DESCONOCIDO_1918
"""


func _crear_cfg_norte() -> String:
	return """[subestacion]
id=norte
nombre=Subestación Norte
demanda_nominal_mw=290
capacidad_max_mw=330
enlace_aux=INACTIVO
"""


func _crear_cfg_centro() -> String:
	return """[subestacion]
id=centro
nombre=Subestación Centro
demanda_nominal_mw=340
capacidad_max_mw=380
enlace_aux=INACTIVO
"""


func _crear_cfg_occidente() -> String:
	return """[subestacion]
id=occidente
nombre=Subestación Occidente
demanda_nominal_mw=280
capacidad_max_mw=340
enlace_aux=DESVIO-AUX (+240 MW)
alerta=SOBRECARGA_TERMICA_TRANSFORMADOR_T3
"""


func _crear_cfg_sur() -> String:
	return """[subestacion]
id=sur
nombre=Subestación Sur
demanda_nominal_mw=240
capacidad_max_mw=300
rele_baja_frecuencia=DISPARADO (< 58.80 Hz)
estado_inicial=AISLADA
"""


func _crear_log_transformadores() -> String:
	return """=== REGISTRO DE TRANSFORMADORES T1–T4 ===
[19:15] T1-NORTE     TEMP=64C  CARGA=87%   ESTADO=OK
[19:15] T2-CENTRO    TEMP=68C  CARGA=89%   ESTADO=OK
[19:21] T3-OCCIDENTE TEMP=98C  CARGA=153%  ESTADO=SOBRECARGA (DESVIO-AUX +240 MW)
[19:24] T4-SUR       TEMP=52C  CARGA=0%    ESTADO=DISPARO_RELE_BAJA_FRECUENCIA
"""


func _crear_hashes_oficiales(h_pico: String, h_norte: String, h_centro: String, h_occ: String, h_sur: String) -> String:
	return (
		"%s  /home/despachador/despacho/perfil_balanceo.cfg\n" % h_pico +
		"%s  /home/despachador/subestaciones/norte.cfg\n" % h_norte +
		"%s  /home/despachador/subestaciones/centro.cfg\n" % h_centro +
		"%s  /home/despachador/subestaciones/occidente.cfg\n" % h_occ +
		"%s  /home/despachador/subestaciones/sur.cfg\n" % h_sur
	)


func _crear_nota_turno() -> String:
	return """NOTA DE CAMBIO DE TURNO — 19:28 (HORA PICO)
=============================================
Antes del incidente alguien borró perfil_balanceo_pico.cfg.bak (debería seguir
en ~/papelera/) y dejó una regla extraña en ~/despacho/regla_desvio_nocturno.cfg.

NO cargues perfil_temporada_baja.cfg en hora pico: solo cubre 860 MW y provocará
déficit de frecuencia. Verifica siempre con sha256sum contra hashes_despacho.sha256.
"""
