# Proyecto Quimera - Sistema de Analisis Forense
# Copyright (C) 2026 Luis Jimenez
# Licencia: GNU GPL v3.0 (ver LICENSE)

class_name IncidenteAeroespacialFS
extends RefCounted

const RUTA_HOME: String = "/home/vuelo"
const RUTA_ORBITA: String = "/home/vuelo/orbita"
const RUTA_EFEMERIDES: String = "/home/vuelo/efemerides"
const RUTA_TELEMETRIA_RF: String = "/home/vuelo/telemetria_rf"
const RUTA_RESPALDOS: String = "/home/vuelo/respaldos"
const RUTA_PAPELERA: String = "/home/vuelo/papelera"
const RUTA_CUARENTENA: String = "/home/vuelo/cuarentena"

const RUTA_SPOOF: String = "/home/vuelo/orbita/spoof_portadora.sh"
const NOMBRE_SPOOF: String = "spoof_portadora.sh"
const RUTA_MANUAL: String = "/home/vuelo/orbita/manual_control_orbital.txt"
const RUTA_EFEMERIDE_ACTIVA: String = "/home/vuelo/efemerides/bloque_orbital_activo.eph"
const RUTA_FIRMAS: String = "/home/vuelo/efemerides/firmas_orbitales.sha256"
const NOMBRE_BLOQUE_DESFASADO: String = "bloque_orbita_2025_desfasado.eph"
const NOMBRE_BLOQUE_FIRMADO_BAK: String = "bloque_orbital_firmado_2026.eph.bak"
const RUTA_LOG_DERIVA: String = "/home/vuelo/telemetria_rf/deriva_orbital.log"
const RUTA_LOG_ECOS: String = "/home/vuelo/telemetria_rf/ecos_portadora.log"
const RUTA_LOG_VENTANA: String = "/home/vuelo/telemetria_rf/ventana_enlace.log"

const AZIMUT_OBJETIVO: float = 142.5
const TOLERANCIA_AZIMUT: float = 1.5
const AZIMUT_INICIAL: float = 214.0
const AZIMUT_DESFASADO: float = 168.0

var ruta_actual: String = RUTA_HOME
var azimut_actual: float = AZIMUT_INICIAL
var senal_pct: int = 24
var deriva_deg: float = 71.5
var enlace_resincronizado: bool = false
var incidente_resuelto: bool = false

var _directorios: Dictionary = {}
var _archivos: Dictionary = {}
var _origen_papelera: Dictionary = {}
var _log_deriva: Array[String] = []
var _log_ecos: Array[String] = []
var _log_ventana: Array[String] = []

var _contenido_bloque_oficial: String = ""
var _contenido_bloque_desfasado: String = ""
var _hash_bloque_oficial: String = ""
var _hash_bloque_desfasado: String = ""
var _hash_spoof: String = ""

var _archivos_protegidos: Array[String] = [
	"firmas_orbitales.sha256",
	"manual_control_orbital.txt",
]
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
	"papelera", "restaurar", "aislar", "cuarentena", "azimut", "resincronizar", "estado", "verificar_enlace",
]


func _init() -> void:
	reiniciar()


func reiniciar() -> void:
	ruta_actual = RUTA_HOME
	azimut_actual = AZIMUT_INICIAL
	enlace_resincronizado = false
	incidente_resuelto = false

	_directorios = {
		RUTA_HOME: true,
		RUTA_ORBITA: true,
		RUTA_EFEMERIDES: true,
		RUTA_TELEMETRIA_RF: true,
		RUTA_RESPALDOS: true,
		RUTA_PAPELERA: true,
	}

	_origen_papelera = {
		NOMBRE_BLOQUE_FIRMADO_BAK: RUTA_EFEMERIDES,
		"nota_turno_vuelo.txt": RUTA_ORBITA,
		"paquete_telemetria_prueba.tmp": RUTA_TELEMETRIA_RF,
	}

	_contenido_bloque_oficial = _crear_bloque_oficial()
	_contenido_bloque_desfasado = _crear_bloque_desfasado()
	_hash_bloque_oficial = _contenido_bloque_oficial.sha256_text()
	_hash_bloque_desfasado = _contenido_bloque_desfasado.sha256_text()

	var cfg_antena: String = _crear_cfg_antena()
	var cfg_sat: String = _crear_cfg_sat()

	_archivos = {
		RUTA_MANUAL: _crear_manual_orbital(),
		RUTA_SPOOF: _crear_script_spoof(),
		RUTA_ORBITA + "/control_antena.cfg": cfg_antena,
		RUTA_EFEMERIDE_ACTIVA: _crear_bloque_alterado(),
		RUTA_EFEMERIDES + "/sat_andes4_param.cfg": cfg_sat,
		RUTA_FIRMAS: _crear_firmas_oficiales(
			_hash_bloque_oficial,
			cfg_antena.sha256_text(),
			cfg_sat.sha256_text()
		),
		RUTA_RESPALDOS + "/" + NOMBRE_BLOQUE_DESFASADO: _contenido_bloque_desfasado,
		RUTA_RESPALDOS + "/control_antena.cfg.bak": cfg_antena,
		RUTA_RESPALDOS + "/sat_andes4_param.cfg.bak": cfg_sat,
		RUTA_PAPELERA + "/" + NOMBRE_BLOQUE_FIRMADO_BAK: _contenido_bloque_oficial,
		RUTA_PAPELERA + "/nota_turno_vuelo.txt": _crear_nota_turno(),
		RUTA_PAPELERA + "/paquete_telemetria_prueba.tmp": "# Captura de prueba Band-X 2025 - descartar.\n",
	}

	_log_deriva = [
		"[01:58 UTC] [NOMINAL] SAT-ANDES 4 enganchado en 142.5° | deriva=0.0° | SNR=+22.2 dB",
		"[02:04 UTC] [ALERTA] Ejecución no autorizada detectada: ~/orbita/spoof_portadora.sh",
		"[02:06 UTC] [DERIVA] Azimut forzado a 214.0° (+71.5° fuera de ventana orbital)",
		"[02:08 UTC] [INTEGRIDAD] bloque_orbital_activo.eph no coincide con el manifiesto SHA-256 firmas_orbitales.sha256",
	]
	_log_ecos = [
		"[02:04 UTC] ECO_RF freq=8421.5MHz origen=INTERNO script=spoof_portadora.sh",
		"[02:07 UTC] PORTADORA=INESTABLE ruido=+18.4dB desplazamiento_doppler=ALTO",
	]
	_log_ventana = [
		"[02:00 UTC] VENTANA_ACTUAL=SAT-ANDES 4 ELEV=51.2° AZ_OBJ=142.5°",
		"[02:10 UTC] TOLERANCIA_ENGANCHE=±1.5° BANDA=X",
	]

	_hash_spoof = _crear_script_spoof().sha256_text()
	_recalcular_telemetria_rf(false)
	_shell = ShellLinux.new("vuelo", "orbit-t09", RUTA_HOME)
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
		elif nom == NOMBRE_BLOQUE_FIRMADO_BAK:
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
	_shell.reiniciar_vfs_aislado(dirs_arr, _archivos, "vuelo", "orbit-t09", RUTA_HOME, _mapa_protegidos_shell())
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
			var nom_d: String = d.get_file()
			if incluir_ocultos or not nom_d.begins_with("."):
				dirs.append(nom_d)

	for a_var: Variant in _archivos.keys():
		var a: String = str(a_var)
		if a.get_base_dir() == dir_norm:
			var nom_a: String = a.get_file()
			if incluir_ocultos or not nom_a.begins_with("."):
				files.append(nom_a)

	dirs.sort()
	files.sort()
	return {"ok": true, "directorios": dirs, "archivos": files}


func leer_archivo(ruta_raw: String) -> Dictionary:
	var ruta: String = resolver_ruta(ruta_raw)
	if not _archivos.has(ruta):
		return {"ok": false, "ruta": ruta, "contenido": "", "error": "Archivo no encontrado: " + obtener_ruta_corta(ruta)}
	return {"ok": true, "ruta": ruta, "contenido": str(_archivos[ruta]), "error": ""}


func ajustar_azimut(delta_deg: float) -> Dictionary:
	azimut_actual = snappedf(fposmod(azimut_actual + delta_deg, 360.0), 0.1)
	if _distancia_angular(azimut_actual, AZIMUT_OBJETIVO) > TOLERANCIA_AZIMUT:
		enlace_resincronizado = false
	_recalcular_telemetria_rf(true)
	return {
		"ok": true,
		"mensaje": "Antena orientada a %.1f° (deriva %.1f° | SNR %+.1f dB)." % [azimut_actual, deriva_deg, _senal_a_snr_db(senal_pct)],
		"audio": "tecleo",
	}


func fijar_azimut(valor_deg: float) -> Dictionary:
	azimut_actual = snappedf(fposmod(valor_deg, 360.0), 0.1)
	if _distancia_angular(azimut_actual, AZIMUT_OBJETIVO) > TOLERANCIA_AZIMUT:
		enlace_resincronizado = false
	_recalcular_telemetria_rf(true)
	return {
		"ok": true,
		"mensaje": "Azimut ajustado a %.1f° (deriva %.1f° | SNR %+.1f dB)." % [azimut_actual, deriva_deg, _senal_a_snr_db(senal_pct)],
		"audio": "tecleo",
	}


func alinear_con_efemerides() -> Dictionary:
	var tipo: String = _obtener_tipo_bloque_activo()
	if tipo == "oficial":
		azimut_actual = AZIMUT_OBJETIVO
		_log_deriva.append("[ALINEACIÓN] Antena orientada desde efemérides firmadas 2026-Q4 -> %.1f°." % azimut_actual)
		_recalcular_telemetria_rf(true)
		return {
			"ok": true,
			"mensaje": "Antena alineada al bloque oficial (%.1f° | SNR %+.1f dB)." % [azimut_actual, _senal_a_snr_db(senal_pct)],
			"audio": "tecleo",
		}
	elif tipo == "desfasado":
		azimut_actual = AZIMUT_DESFASADO
		enlace_resincronizado = false
		_log_deriva.append("[ALERTA DERIVA] Bloque orbital desfasado (época 2025-Q2, 168.0° vs objetivo 142.5°, deriva +25.5°). Restaura el paquete firmado vigente desde ~/papelera/.")
		_recalcular_telemetria_rf(true)
		return {
			"ok": false,
			"mensaje": "Alerta de deriva: el bloque activo (2025-Q2) apunta a 168.0° (+25.5° de error).",
			"audio": "error",
		}
	else:
		azimut_actual = AZIMUT_INICIAL
		enlace_resincronizado = false
		_log_deriva.append("[ALERTA DERIVA] Efemérides alteradas o ausentes -> orientación desviada a %.1f°." % azimut_actual)
		_recalcular_telemetria_rf(true)
		return {
			"ok": false,
			"mensaje": "Bloque orbital no válido: la antena continúa desviada en %.1f°." % azimut_actual,
			"audio": "error",
		}


func _spoof_activo() -> bool:
	if _archivos.has(RUTA_SPOOF):
		return true
	for k: Variant in _archivos.keys():
		var rk: String = str(k)
		var base_dir: String = rk.get_base_dir()
		if base_dir == RUTA_CUARENTENA or base_dir == RUTA_PAPELERA:
			continue
		if rk.get_file() == NOMBRE_SPOOF:
			return true
		if not _hash_spoof.is_empty() and str(_archivos[k]).sha256_text() == _hash_spoof:
			return true
	return false


func resincronizar_enlace() -> Dictionary:
	var spoof_ok: bool = not _spoof_activo()
	var tipo: String = _obtener_tipo_bloque_activo()
	var efem_ok: bool = tipo == "oficial"
	var az_ok: bool = _distancia_angular(azimut_actual, AZIMUT_OBJETIVO) <= TOLERANCIA_AZIMUT

	if not spoof_ok:
		enlace_resincronizado = false
		_log_deriva.append("[FALLO RESINC] Portadora suplantada: %s sigue activo." % NOMBRE_SPOOF)
		_recalcular_telemetria_rf(false)
		return {
			"ok": false,
			"mensaje": "Resincronización rechazada: elimina o aísla %s primero (renombrarlo no lo detiene)." % NOMBRE_SPOOF,
			"audio": "error",
		}

	if not efem_ok:
		enlace_resincronizado = false
		if tipo == "desfasado":
			_log_deriva.append("[ALERTA DERIVA] Resincronización fallida: bloque desfasado 2025-Q2 activo (deriva +25.5°).")
			_recalcular_telemetria_rf(false)
			return {
				"ok": false,
				"mensaje": "Alerta de deriva: restaura el bloque firmado 2026-Q4 en ~/efemerides/bloque_orbital_activo.eph.",
				"audio": "error",
			}
		_log_deriva.append("[FALLO RESINC] Efemérides activas no coinciden con firmas_orbitales.sha256.")
		_recalcular_telemetria_rf(false)
		return {
			"ok": false,
			"mensaje": "Efemérides sin firma válida. Restaura bloque_orbital_firmado_2026.eph.bak.",
			"audio": "error",
		}

	if not az_ok:
		enlace_resincronizado = false
		_log_deriva.append("[FALLO RESINC] Antena fuera de tolerancia: %.1f° (objetivo %.1f° ±%.1f°)." % [azimut_actual, AZIMUT_OBJETIVO, TOLERANCIA_AZIMUT])
		_recalcular_telemetria_rf(false)
		return {
			"ok": false,
			"mensaje": "Orienta la antena hacia %.1f° (±%.1f°) antes de resincronizar." % [AZIMUT_OBJETIVO, TOLERANCIA_AZIMUT],
			"audio": "error",
		}

	enlace_resincronizado = true
	_log_deriva.append("[RESINC OK] Enlace RF Band-X sincronizado en %.1f° | SNR=%+.1f dB." % [azimut_actual, _senal_a_snr_db(senal_pct)])
	_recalcular_telemetria_rf(true)
	return {
		"ok": true,
		"mensaje": "Enlace RF resincronizado correctamente en %.1f° (SNR %+.1f dB)." % [azimut_actual, _senal_a_snr_db(senal_pct)],
		"audio": "exito",
	}


func _senal_a_snr_db(pct: int) -> float:
	return snappedf((float(pct) / 100.0) * 30.0 - 6.0, 0.1)


func obtener_estado_orbital() -> Dictionary:
	var spoof_ok: bool = not _spoof_activo()
	var tipo: String = _obtener_tipo_bloque_activo()
	var az_ok: bool = _distancia_angular(azimut_actual, AZIMUT_OBJETIVO) <= TOLERANCIA_AZIMUT
	if not az_ok:
		enlace_resincronizado = false
	return {
		"azimut_actual": azimut_actual,
		"azimut_objetivo": AZIMUT_OBJETIVO,
		"deriva_deg": deriva_deg,
		"senal_pct": senal_pct,
		"snr_db": _senal_a_snr_db(senal_pct),
		"spoof_neutralizado": spoof_ok,
		"efemerides_integras": tipo == "oficial",
		"efemerides_desfasadas": tipo == "desfasado",
		"azimut_alineado": az_ok,
		"enlace_resincronizado": enlace_resincronizado,
		"tipo_bloque": tipo,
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
		"azimut":
			_sincronizar_desde_shell()
			var r_az: Dictionary = _cmd_azimut(args)
			_sincronizar_hacia_shell()
			return _convertir_res_a_shell(r_az)
		"resincronizar":
			_sincronizar_desde_shell()
			var res_sync: Dictionary = resincronizar_enlace()
			_sincronizar_hacia_shell()
			var col_s: String = "#34d399" if bool(res_sync["ok"]) else "#fbbf24"
			return _convertir_res_a_shell(_res(bool(res_sync["ok"]), "[color=%s]%s[/color]" % [col_s, _esc(str(res_sync["mensaje"]))], str(res_sync["audio"]), false, "", false, true))
		"estado":
			_sincronizar_desde_shell()
			return _convertir_res_a_shell(_cmd_estado())
		"verificar_enlace":
			_sincronizar_desde_shell()
			return _convertir_res_a_shell(_cmd_verificar_enlace())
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
	var eph_prev: String = str(_archivos.get(RUTA_EFEMERIDE_ACTIVA, ""))
	var bak_hash_prev: String = _hash_primer_archivo_por_nombre(NOMBRE_BLOQUE_FIRMADO_BAK)
	var spoof_prev: bool = _archivos.has(RUTA_SPOOF)

	var r_sh: Dictionary = _shell.ejecutar_linea(limpia)
	_sincronizar_desde_shell()

	var eph_act: String = str(_archivos.get(RUTA_EFEMERIDE_ACTIVA, ""))
	var bak_hash_act: String = _hash_primer_archivo_por_nombre(NOMBRE_BLOQUE_FIRMADO_BAK)
	var spoof_act: bool = _archivos.has(RUTA_SPOOF)
	var bak_corrupto_o_cambio: bool = (bak_hash_act != bak_hash_prev) or (bak_hash_act != _hash_bloque_oficial and _obtener_tipo_bloque_activo() != "oficial")
	if eph_act != eph_prev or spoof_act != spoof_prev or _shell._nodos.size() != cant_prev or bak_corrupto_o_cambio:
		_procesar_efectos_archivo(RUTA_SPOOF if (spoof_prev and not spoof_act) else "", RUTA_EFEMERIDE_ACTIVA if (eph_act != eph_prev) else "")
		_sincronizar_hacia_shell()

	var est_obj: Dictionary = obtener_estado_orbital()
	if bool(est_obj.get("incidente_resuelto", false)):
		incidente_resuelto = true
		_ev_incidente_resuelto = true

	var fs_cambio: bool = _ev_fs_cambiado or (_shell.cwd != cwd_prev) or (_shell._nodos.size() != cant_prev) or (eph_act != eph_prev) or (spoof_act != spoof_prev) or (bak_hash_act != bak_hash_prev)
	var ok_r: bool = bool(r_sh.get("ok", false))
	var out_s: String = str(r_sh.get("stdout", ""))
	var err_s: String = str(r_sh.get("stderr", ""))
	var texto_final: String = ""
	if not out_s.is_empty():
		texto_final += out_s if out_s.contains("[color=") else ("[color=#66e3ff]%s[/color]" % _esc(out_s))
	if not err_s.is_empty():
		texto_final += err_s if err_s.contains("[color=") else ("[color=#fb7185]%s[/color]" % _esc(err_s))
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
		"[color=#66e3ff]=== COMANDOS ORBIT-CTRL 6.0 (ESTACIÓN TERRENA T-09) ===[/color]\n" +
		"  [color=#a78bfa]ls [-a|-l|-la] [ruta][/color]   Listar directorios y archivos\n" +
		"  [color=#a78bfa]cd <carpeta>[/color]             Cambiar de directorio\n" +
		"  [color=#a78bfa]pwd | tree [-a][/color]          Mostrar ruta actual o árbol\n" +
		"  [color=#a78bfa]cat | head | tail <arch>[/color] Leer efemérides o logs RF\n" +
		"  [color=#a78bfa]abrir <archivo>[/color]          Abrir archivo en el visor RF\n" +
		"  [color=#a78bfa]grep [-i|-r] <txt> [rut][/color] Buscar texto en telemetría y config\n" +
		"  [color=#a78bfa]find [ruta] [-name pat][/color]  Localizar archivos por patrón\n" +
		"  [color=#a78bfa]diff <a1> <a2>[/color]           Comparar bloques orbitales\n" +
		"  [color=#a78bfa]sha256sum <archivo>[/color]      Verificar integridad SHA-256\n" +
		"  [color=#a78bfa]mv <orig> <dest>[/color]         Mover o reemplazar archivo\n" +
		"  [color=#a78bfa]cp <orig> <dest>[/color]         Copiar bloque o respaldo\n" +
		"  [color=#a78bfa]rm [-f] <archivo>[/color]        Eliminar script de suplantación\n" +
		"  [color=#a78bfa]restaurar <archivo>[/color]      Restaurar archivo desde papelera\n" +
		"  [color=#a78bfa]aislar <archivo>[/color]         Mover archivo a cuarentena\n" +
		"  [color=#a78bfa]azimut <grados>[/color]          Orientar antena al ángulo indicado\n" +
		"  [color=#a78bfa]resincronizar[/color]            Enganchar enlace RF Band-X\n" +
		"  [color=#a78bfa]estado[/color]                   Mostrar resumen orbital/RF\n" +
		"  [color=#34d399]verificar_enlace[/color]         Comprobar cierre del incidente"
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
				return _res(false, "[color=#fbbf24]ls: opción no soportada '%s'.[/color]" % _esc(a), "error")
		else:
			objetivo = resolver_ruta(a)

	if _archivos.has(objetivo):
		var nom: String = objetivo.get_file()
		var out_u: String = "-rw-r--r-- vuelo %5d %s" % [str(_archivos[objetivo]).length(), _esc(nom)] if largo else _esc(nom)
		return _res(true, out_u, "tecleo")

	var res_dir: Dictionary = listar_directorio(objetivo, incluir_ocultos)
	if not bool(res_dir.get("ok", false)):
		return _res(false, "[color=#fb7185]ls: no existe '%s'.[/color]" % _esc(obtener_ruta_corta(objetivo)), "error")

	var dirs: Array[String] = res_dir["directorios"]
	var files: Array[String] = res_dir["archivos"]
	if dirs.is_empty() and files.is_empty():
		return _res(true, "[color=#94a3b8](carpeta vacía)[/color]", "tecleo")

	var lineas: Array[String] = []
	if largo:
		for d: String in dirs:
			lineas.append("[color=#66e3ff]drwxr-xr-x vuelo     - %s/[/color]" % _esc(d))
		for f: String in files:
			var rf: String = objetivo + "/" + f
			lineas.append("-rw-r--r-- vuelo %5d %s" % [str(_archivos[rf]).length(), _esc(f)])
		return _res(true, "\n".join(lineas), "tecleo")

	for d: String in dirs:
		lineas.append("[color=#66e3ff]%s/[/color]" % _esc(d))
	for f: String in files:
		lineas.append(_esc(f))
	return _res(true, "  ".join(lineas), "tecleo")


func _cmd_cd(args: Array[String]) -> Dictionary:
	var raw: String = "~" if args.is_empty() else args[0]
	var destino: String = resolver_ruta(raw)
	if _archivos.has(destino):
		return _res(false, "[color=#fb7185]cd: '%s' es un archivo.[/color]" % _esc(raw), "error")
	if not _directorios.has(destino):
		return _res(false, "[color=#fb7185]cd: no existe la carpeta '%s'.[/color]" % _esc(raw), "error")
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
			out.append(prefijo + rama + "[color=#66e3ff]%s/[/color]" % _esc(nom))
			_construir_tree(dir + "/" + nom, sig_pref, ocultos, out)
		else:
			out.append(prefijo + rama + _esc(nom))


func _cmd_cat(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#fbbf24]Uso: cat <archivo>[/color]", "error")
	var lectura: Dictionary = leer_archivo(args[0])
	if not bool(lectura["ok"]):
		return _res(false, "[color=#fb7185]%s[/color]" % _esc(str(lectura["error"])), "error")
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
		return _res(false, "[color=#fbbf24]Uso: %s [-n N] <archivo>[/color]" % ("head" if es_head else "tail"), "error")
	var lectura: Dictionary = leer_archivo(ruta_arg)
	if not bool(lectura["ok"]):
		return _res(false, "[color=#fb7185]%s[/color]" % _esc(str(lectura["error"])), "error")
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
		return _res(false, "[color=#fbbf24]Uso: abrir <archivo>[/color]", "error")
	var ruta: String = resolver_ruta(args[0])
	if not _archivos.has(ruta):
		return _res(false, "[color=#fb7185]abrir: no existe '%s'.[/color]" % _esc(args[0]), "error")
	return _res(true, "[color=#34d399]Abierto en visor RF: %s[/color]" % _esc(obtener_ruta_corta(ruta)), "tecleo", false, ruta)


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
		return _res(false, "[color=#fbbf24]Uso: grep [-i] [-r] <texto> [ruta][/color]", "error")

	var patron: String = posicionales[0]
	var clave_p: String = patron.to_lower() if ignorar_mayus else patron
	var objetivo: String = ruta_actual if posicionales.size() < 2 else resolver_ruta(posicionales[1])
	var candidatos: Array[String] = []

	if _archivos.has(objetivo):
		candidatos.append(objetivo)
	elif _directorios.has(objetivo):
		var pref: String = objetivo + "/"
		for r_var: Variant in _archivos.keys():
			var r: String = str(r_var)
			if r.begins_with(pref):
				if recursivo or posicionales.size() < 2 or r.get_base_dir() == objetivo:
					candidatos.append(r)
	else:
		return _res(false, "[color=#fb7185]grep: ruta no encontrada '%s'.[/color]" % _esc(obtener_ruta_corta(objetivo)), "error")

	candidatos.sort()
	var hits: Array[String] = []
	for rf: String in candidatos:
		var lineas: PackedStringArray = str(_archivos[rf]).split("\n")
		for idx: int in range(lineas.size()):
			var l: String = lineas[idx]
			var comp: String = l.to_lower() if ignorar_mayus else l
			if comp.find(clave_p) != -1:
				hits.append("[color=#66e3ff]%s:%d[/color]: %s" % [_esc(obtener_ruta_corta(rf)), idx + 1, _esc(l)])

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
		return _res(false, "[color=#fb7185]find: carpeta no existe '%s'.[/color]" % _esc(obtener_ruta_corta(raiz)), "error")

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
		return _res(false, "[color=#fbbf24]Uso: diff <archivo1> <archivo2>[/color]", "error")
	var r1: String = resolver_ruta(args[0])
	var r2: String = resolver_ruta(args[1])
	if not _archivos.has(r1):
		return _res(false, "[color=#fb7185]diff: no existe '%s'.[/color]" % _esc(args[0]), "error")
	if not _archivos.has(r2):
		return _res(false, "[color=#fb7185]diff: no existe '%s'.[/color]" % _esc(args[1]), "error")

	var l1: PackedStringArray = str(_archivos[r1]).strip_edges().split("\n")
	var l2: PackedStringArray = str(_archivos[r2]).strip_edges().split("\n")
	var out: Array[String] = []
	var max_n: int = maxi(l1.size(), l2.size())
	for i: int in range(max_n):
		var a: String = l1[i] if i < l1.size() else ""
		var b: String = l2[i] if i < l2.size() else ""
		if a != b:
			if i < l1.size():
				out.append("[color=#fb7185]- %s[/color]" % _esc(a))
			if i < l2.size():
				out.append("[color=#34d399]+ %s[/color]" % _esc(b))
	if out.is_empty():
		return _res(true, "[color=#34d399]Sin diferencias: ambos archivos son idénticos.[/color]", "tecleo")
	return _res(true, "\n".join(out), "tecleo")


func _cmd_sha256sum(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#fbbf24]Uso: sha256sum <archivo>[/color]", "error")
	var out: Array[String] = []
	for a: String in args:
		var r: String = resolver_ruta(a)
		if not _archivos.has(r):
			return _res(false, "[color=#fb7185]sha256sum: no existe '%s'.[/color]" % _esc(a), "error")
		var digest: String = str(_archivos[r]).sha256_text()
		out.append("[color=#a78bfa]%s[/color]  %s" % [digest, _esc(obtener_ruta_corta(r))])
	return _res(true, "\n".join(out), "tecleo")


func _cmd_mv(args: Array[String]) -> Dictionary:
	if args.size() < 2:
		return _res(false, "[color=#fbbf24]Uso: mv <origen> <destino>[/color]", "error")
	var orig: String = resolver_ruta(args[0])
	if not _archivos.has(orig):
		return _res(false, "[color=#fb7185]mv: no existe '%s'.[/color]" % _esc(args[0]), "error")
	var dest: String = resolver_ruta(args[1])
	if _directorios.has(dest):
		dest = dest + "/" + orig.get_file()
	elif not _directorios.has(dest.get_base_dir()):
		return _res(false, "[color=#fb7185]mv: carpeta destino no existe '%s'.[/color]" % _esc(obtener_ruta_corta(dest.get_base_dir())), "error")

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
		return _res(false, "[color=#fbbf24]Uso: cp <origen> <destino>[/color]", "error")
	var orig: String = resolver_ruta(args[0])
	if not _archivos.has(orig):
		return _res(false, "[color=#fb7185]cp: no existe '%s'.[/color]" % _esc(args[0]), "error")
	var dest: String = resolver_ruta(args[1])
	if _directorios.has(dest):
		dest = dest + "/" + orig.get_file()
	elif not _directorios.has(dest.get_base_dir()):
		return _res(false, "[color=#fb7185]cp: carpeta destino no existe '%s'.[/color]" % _esc(obtener_ruta_corta(dest.get_base_dir())), "error")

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
		return _res(false, "[color=#fbbf24]Uso: rm [-f] <archivo>[/color]", "error")

	var orig: String = resolver_ruta(rutas[0])
	if not _archivos.has(orig):
		return _res(false, "[color=#fb7185]rm: no existe '%s'.[/color]" % _esc(rutas[0]), "error")

	var nom: String = orig.get_file()
	if _archivos_protegidos.has(nom):
		return _res(false, "[color=#fbbf24]rm: '%s' está protegido por la política de vuelo.[/color]" % _esc(nom), "error")
	if nom == NOMBRE_BLOQUE_FIRMADO_BAK and orig.get_base_dir() == RUTA_PAPELERA:
		return _res(false, "[color=#fbbf24]rm: no elimines el bloque oficial '%s'; restáuralo en ~/efemerides/bloque_orbital_activo.eph.[/color]" % _esc(nom), "error")

	_archivos.erase(orig)
	if orig == RUTA_SPOOF:
		_log_deriva.append("[CONTENCIÓN] Script de suplantación %s eliminado de ~/orbita/." % NOMBRE_SPOOF)
		_recalcular_telemetria_rf(false)
		return _res(
			true,
			"[color=#34d399]Eliminado: %s.[/color]\n[color=#66e3ff]Siguiente paso: restaura el bloque firmado en ~/efemerides/bloque_orbital_activo.eph y resincroniza.[/color]" % _esc(obtener_ruta_corta(orig)),
			"tecleo",
			false,
			"",
			false,
			true
		)

	_recalcular_telemetria_rf(false)
	return _res(true, "[color=#34d399]Eliminado: %s[/color]" % _esc(obtener_ruta_corta(orig)), "tecleo", false, "", false, true)


func _cmd_restaurar(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#fbbf24]Uso: restaurar <archivo_en_papelera>[/color]", "error")
	var nom: String = args[0].get_file()
	var orig: String = RUTA_PAPELERA + "/" + nom
	if not _archivos.has(orig):
		return _res(false, "[color=#fb7185]restaurar: '%s' no está en ~/papelera/.[/color]" % _esc(nom), "error")

	var dest: String = str(_origen_papelera.get(nom, RUTA_RESPALDOS)) + "/" + nom
	if nom == NOMBRE_BLOQUE_FIRMADO_BAK:
		dest = RUTA_EFEMERIDE_ACTIVA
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
		return _res(false, "[color=#fbbf24]Uso: aislar <archivo>[/color]", "error")
	var orig: String = resolver_ruta(args[0])
	if not _archivos.has(orig):
		return _res(false, "[color=#fb7185]aislar: no existe '%s'.[/color]" % _esc(args[0]), "error")
	if _archivos_protegidos.has(orig.get_file()):
		return _res(false, "[color=#fbbf24]aislar: '%s' es un archivo crítico protegido y no puede moverse a cuarentena.[/color]" % _esc(orig.get_file()), "error")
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


func _cmd_azimut(args: Array[String]) -> Dictionary:
	if args.is_empty():
		return _res(false, "[color=#fbbf24]Uso: azimut <grados> (ej. azimut 142.5)[/color]", "error")
	if not args[0].is_valid_float():
		return _res(false, "[color=#fb7185]azimut: valor numérico inválido '%s'.[/color]" % _esc(args[0]), "error")
	var res_az: Dictionary = fijar_azimut(float(args[0]))
	return _res(true, "[color=#66e3ff]%s[/color]" % _esc(str(res_az["mensaje"])), "tecleo", false, "", false, true)


func _cmd_estado() -> Dictionary:
	var est: Dictionary = obtener_estado_orbital()
	var col_s: String = "#34d399" if bool(est["azimut_alineado"]) else "#fbbf24"
	var txt: String = (
		"[color=#66e3ff]=== TELEMETRÍA ORBITAL EN VIVO (SAT-ANDES 4) ===[/color]\n" +
		"  Azimut actual:     [color=%s]%.1f°[/color] (objetivo: %.1f° ±%.1f°)\n" % [col_s, float(est["azimut_actual"]), AZIMUT_OBJETIVO, TOLERANCIA_AZIMUT] +
		"  Deriva angular:    %.1f°\n" % float(est["deriva_deg"]) +
		"  Señal RF Band-X:   %+.1f dB SNR\n" % float(est["snr_db"]) +
		"  Suplantación:      %s\n" % ("NEUTRALIZADA" if bool(est["spoof_neutralizado"]) else "ACTIVA en ~/orbita/") +
		"  Efemérides activas:%s\n" % (" " + str(est["tipo_bloque"]).to_upper()) +
		"  Enlace RF:         %s" % ("RESINCRONIZADO" if bool(est["enlace_resincronizado"]) else "DESINCRONIZADO")
	)
	return _res(true, txt, "tecleo")


func _cmd_verificar_enlace() -> Dictionary:
	var est: Dictionary = obtener_estado_orbital()
	var ok_spoof: bool = bool(est["spoof_neutralizado"])
	var ok_efem: bool = bool(est["efemerides_integras"])
	var ok_sync: bool = bool(est["enlace_resincronizado"])

	if ok_spoof and ok_efem and ok_sync:
		incidente_resuelto = true
		_log_deriva.append("[RESUELTO] Telemetría orbital SAT-ANDES 4 verificada: %.1f° | SNR=%+.1f dB." % [azimut_actual, _senal_a_snr_db(senal_pct)])
		_recalcular_telemetria_rf(false)
		return _res(
			true,
			"[color=#34d399][OK] ENLACE SATELITAL VERIFICADO Y RESINCRONIZADO.[/color]\nSuplantación aislada, efemérides firmadas restauradas y portadora enganchada en %.1f°." % azimut_actual,
			"exito",
			false,
			"",
			true,
			true
		)

	var pend: Array[String] = ["[color=#fbbf24][!] Verificación de enlace incompleta:[/color]"]
	if not ok_spoof:
		pend.append("  - Elimina o aísla ~/orbita/%s." % NOMBRE_SPOOF)
	if not ok_efem:
		if bool(est["efemerides_desfasadas"]):
			pend.append("  - ALERTA DERIVA: bloque 2025-Q2 desfasado activo. Revisa deriva_orbital.log y restaura bloque_orbital_firmado_2026.eph.bak.")
		else:
			pend.append("  - Restaura el bloque oficial firmado en ~/efemerides/bloque_orbital_activo.eph (verifica con sha256sum).")
	if not ok_sync:
		pend.append("  - Orienta la antena hacia %.1f° (±%.1f°) y pulsa [RESINCRONIZAR ENLACE RF] o ejecuta 'resincronizar'." % [AZIMUT_OBJETIVO, TOLERANCIA_AZIMUT])

	return _res(false, "\n".join(pend), "error", false, "", false, true)


func _procesar_efectos_archivo(orig: String, dest: String) -> void:
	if orig == RUTA_SPOOF and dest != RUTA_SPOOF:
		_log_deriva.append("[CONTENCIÓN] %s aislado en %s." % [NOMBRE_SPOOF, obtener_ruta_corta(dest)])

	var tipo_ahora: String = _obtener_tipo_bloque_activo()
	if dest == RUTA_EFEMERIDE_ACTIVA:
		enlace_resincronizado = false
		if tipo_ahora == "desfasado":
			_log_deriva.append("[ALERTA DERIVA] Bloque orbital desfasado (época 2025-Q2, 168.0° vs objetivo 142.5°, deriva +25.5°). Restaura el paquete firmado vigente desde ~/papelera/.")
		elif tipo_ahora == "oficial":
			_log_deriva.append("[INTEGRIDAD OK] Efemérides firmadas 2026-Q4 restauradas en ~/efemerides/bloque_orbital_activo.eph.")

	# Anti-bloqueo: conservar copia recuperable del bloque firmado 2026
	var existe_oficial: bool = false
	for r_var: Variant in _archivos.keys():
		if str(_archivos[r_var]) == _contenido_bloque_oficial:
			existe_oficial = true
			break
	if not existe_oficial:
		_archivos[RUTA_PAPELERA + "/" + NOMBRE_BLOQUE_FIRMADO_BAK] = _contenido_bloque_oficial
		_log_deriva.append("[RESPALDO AUTO] Copia de seguridad %s disponible nuevamente en ~/papelera/." % NOMBRE_BLOQUE_FIRMADO_BAK)

	_recalcular_telemetria_rf(true)


func _obtener_tipo_bloque_activo() -> String:
	if not _archivos.has(RUTA_EFEMERIDE_ACTIVA):
		return "faltante"
	var h: String = str(_archivos[RUTA_EFEMERIDE_ACTIVA]).sha256_text()
	if h == _hash_bloque_oficial:
		return "oficial"
	if h == _hash_bloque_desfasado:
		return "desfasado"
	return "alterado"


func _distancia_angular(a: float, b: float) -> float:
	var diff: float = absf(fposmod(a - b + 180.0, 360.0) - 180.0)
	return diff


func _recalcular_telemetria_rf(registrar_muestra: bool) -> void:
	deriva_deg = snappedf(_distancia_angular(azimut_actual, AZIMUT_OBJETIVO), 0.1)
	var spoof_activo: bool = _spoof_activo()
	var base_senal: float = clampf(98.0 - deriva_deg * 1.15, 8.0, 98.0)
	if spoof_activo:
		base_senal = minf(base_senal, 46.0)
	var tipo: String = _obtener_tipo_bloque_activo()
	if tipo != "oficial":
		base_senal = minf(base_senal, 68.0)
	senal_pct = int(roundf(base_senal))

	if registrar_muestra:
		var est_tag: String = "ENGANCHADO" if enlace_resincronizado else "DERIVA"
		_log_ventana.append("[02:14 UTC] AZ=%.1f° OBJ=%.1f° DERIVA=%.1f° SNR=%+.1f dB [%s]" % [azimut_actual, AZIMUT_OBJETIVO, deriva_deg, _senal_a_snr_db(senal_pct), est_tag])
		if _log_ventana.size() > 10:
			_log_ventana.pop_front()
		var eco_tag: String = "PORTADORA_SUPLANTADA" if spoof_activo else "PORTADORA_LIMPIA"
		_log_ecos.append("[02:14 UTC] SNR=%+.1f dB ESTADO=%s BLOQUE=%s" % [_senal_a_snr_db(senal_pct), eco_tag, tipo.to_upper()])
		if _log_ecos.size() > 10:
			_log_ecos.pop_front()

	_archivos[RUTA_LOG_DERIVA] = (
		"=== BITÁCORA DE DERIVA ORBITAL (T-09) ===\n" +
		"\n".join(_log_deriva) + "\n" +
		"ACTUAL: AZIMUT=%.1f° | DERIVA=%.1f° | BLOQUE=%s\n" % [azimut_actual, deriva_deg, tipo.to_upper()]
	)
	_archivos[RUTA_LOG_ECOS] = (
		"=== ECOS DE PORTADORA BAND-X ===\n" +
		"\n".join(_log_ecos) + "\n"
	)
	_archivos[RUTA_LOG_VENTANA] = (
		"=== VENTANA DE ENLACE SAT-ANDES 4 ===\n" +
		"\n".join(_log_ventana) + "\n" +
		"ACTUAL: AZ=%.1f° / OBJ=%.1f° ±%.1f° | SNR=%+.1f dB\n" % [azimut_actual, AZIMUT_OBJETIVO, TOLERANCIA_AZIMUT, _senal_a_snr_db(senal_pct)]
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


func _crear_manual_orbital() -> String:
	return """MANUAL DE ESTACIÓN TERRENA T-09 — ORBIT-CTRL 6.0
==================================================
Satélite: SAT-ANDES 4 | Banda: X (8421.5 MHz) | Azimut objetivo: 142.5° ±1.5°

Procedimiento de recuperación:
  1. Revisa ~/telemetria_rf/ (deriva_orbital.log, ecos_portadora.log, ventana_enlace.log).
  2. Inspecciona ~/orbita/, ~/efemerides/, ~/respaldos/ y ~/papelera/nota_turno_vuelo.txt.
  3. Verifica la integridad SHA-256 con: sha256sum ~/efemerides/bloque_orbital_activo.eph
     y compara contra el manifiesto confiable ~/efemerides/firmas_orbitales.sha256
     (nota: SHA-256 verifica integridad; la autenticidad real requiere firma asimétrica Ed25519/RSA/GPG).
  4. Elimina o aísla ~/orbita/spoof_portadora.sh (rm / aislar).
  5. Restaura bloque_orbital_firmado_2026.eph.bak sobre ~/efemerides/bloque_orbital_activo.eph.
     (Cargar bloque_orbita_2025_desfasado.eph genera alerta de deriva en el log.)
  6. Orienta la antena a 142.5° en el Panel de Azimut/Señal (o con 'azimut 142.5'),
     resincroniza el enlace RF y ejecuta: verificar_enlace.
"""


func _crear_script_spoof() -> String:
	return """#!/bin/sh
# SCRIPT DE SUPLANTACIÓN NO AUTORIZADO — BAND-X
TARGET_SAT=SAT-ANDES 4
INJECT_FREQ_MHZ=8421.5
FORCE_AZIMUT_DEG=214.0
SPOOF_CARRIER=true
"""


func _crear_cfg_antena() -> String:
	return """[antena_t09]
banda=X
frecuencia_mhz=8421.5
tolerancia_grados=1.5
azimut_nominal=142.5
"""


func _crear_cfg_sat() -> String:
	return """[satelite]
nombre=SAT-ANDES 4
orbita=LEO_SINCRONICA
epoca_vigente=2026-Q4
azimut_referencia=142.5
"""


func _crear_bloque_oficial() -> String:
	return """# BLOQUE DE EFEMÉRIDES ORBITALES — OFICIAL 2026-Q4
satelite=SAT-ANDES 4
epoca=2026-Q4
azimut_objetivo_deg=142.5
elevacion_deg=51.2
frecuencia_mhz=8421.5
integridad_estado=VERIFICADA_CTRL_VUELO
"""


func _crear_bloque_alterado() -> String:
	return """# BLOQUE DE EFEMÉRIDES ORBITALES — MODIFICADO
satelite=SAT-ANDES 4
epoca=ALTERADA
azimut_objetivo_deg=214.0
elevacion_deg=19.8
frecuencia_mhz=8421.5
integridad_estado=NO_VALIDA
"""


func _crear_bloque_desfasado() -> String:
	return """# BLOQUE DE EFEMÉRIDES ORBITALES — EXPIRADO 2025-Q2
satelite=SAT-ANDES 4
epoca=2025-Q2
azimut_objetivo_deg=168.0
elevacion_deg=34.6
frecuencia_mhz=8421.5
nota=DESFASADO_DERIVA_25_5_GRADOS
"""


func _crear_firmas_oficiales(h_oficial: String, h_ant: String, h_sat: String) -> String:
	return (
		"%s  /home/vuelo/efemerides/bloque_orbital_activo.eph\n" % h_oficial +
		"%s  /home/vuelo/orbita/control_antena.cfg\n" % h_ant +
		"%s  /home/vuelo/efemerides/sat_andes4_param.cfg\n" % h_sat
	)


func _crear_nota_turno() -> String:
	return """NOTA DE TURNO — CONTROL DE VUELO (02:09 UTC)
=============================================
Antes del corte detectamos ~/orbita/spoof_portadora.sh desviando la portadora.
El bloque vigente bloque_orbital_firmado_2026.eph.bak terminó en ~/papelera/.

No uses bloque_orbita_2025_desfasado.eph: corresponde a 2025-Q2 y desvía
la antena +25.5° (168.0°). Verifica los hashes SHA-256 de integridad antes de resincronizar.
"""
