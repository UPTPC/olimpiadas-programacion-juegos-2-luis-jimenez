extends SceneTree

const ShellLinuxScript = preload("res://scripts/shell_linux.gd")
const MisionesDia5Script = preload("res://scripts/misiones_dia5.gd")
const AutocompletadoScript = preload("res://scripts/autocompletado_terminal.gd")

var _fallos: int = 0


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_fallos += 1
		printerr("[FAIL] ", msg)
	else:
		print("[OK] ", msg)


func _init() -> void:
	print("=== VERIFICACIÓN HEADLESS DÍA 5 ===")

	var shell: ShellLinuxScript = ShellLinuxScript.new("auditor", "elysium-s7-node01", "/home/operador")
	shell.configurar_permisos_dia(5, true)
	var m5: MisionesDia5Script = MisionesDia5Script.new()

	# 1. Autocompletado
	var auto: AutocompletadoScript = AutocompletadoScript.new()
	var cmds: Array[String] = ShellLinuxScript.listar_comandos_linux()
	var ac_sha: Dictionary = auto.completar("sha256", 6, cmds, Callable(shell, "_listar_hijos"), shell.cwd, shell.home_dir)
	_assert(bool(ac_sha.get("modificado", false)) and str(ac_sha.get("nuevo_texto", "")).strip_edges() == "sha256sum", "Autocompletado sha256 -> sha256sum")
	var ac_md5: Dictionary = auto.completar("md5", 3, cmds, Callable(shell, "_listar_hijos"), shell.cwd, shell.home_dir)
	_assert(bool(ac_md5.get("modificado", false)) and str(ac_md5.get("nuevo_texto", "")).strip_edges() == "md5sum", "Autocompletado md5 -> md5sum")
	var ac_cut: Dictionary = auto.completar("cu", 2, cmds, Callable(shell, "_listar_hijos"), shell.cwd, shell.home_dir)
	_assert(bool(ac_cut.get("modificado", false)) and str(ac_cut.get("nuevo_texto", "")).strip_edges() == "cut", "Autocompletado cu -> cut")

	# 2. Comprobar sha256sum / md5sum formato y valor real
	var r_hash_resp: Dictionary = shell.ejecutar_linea("sha256sum /sector7/respaldo_oficial.txt")
	var r_hash_cfg: Dictionary = shell.ejecutar_linea("sha256sum /sector7/config_activa.txt")
	var r_md5_resp: Dictionary = shell.ejecutar_linea("md5sum /sector7/respaldo_oficial.txt")
	var contenido_resp: String = str((shell._nodos["/sector7/respaldo_oficial.txt"] as Dictionary)["contenido"])
	var contenido_cfg: String = str((shell._nodos["/sector7/config_activa.txt"] as Dictionary)["contenido"])
	_assert(str(r_hash_resp.get("stdout", "")) == "%s  /sector7/respaldo_oficial.txt\n" % contenido_resp.sha256_text(), "sha256sum respaldo_oficial coincide con sha256_text()")
	_assert(str(r_hash_cfg.get("stdout", "")) == "%s  /sector7/config_activa.txt\n" % contenido_cfg.sha256_text(), "sha256sum config_activa coincide con sha256_text()")
	_assert(str(r_md5_resp.get("stdout", "")) == "%s  /sector7/respaldo_oficial.txt\n" % contenido_resp.md5_text(), "md5sum respaldo_oficial coincide con md5_text()")
	_assert(contenido_resp.sha256_text() != contenido_cfg.sha256_text(), "Hashes de respaldo_oficial y config_activa son distintos")

	# 3. Comprobar cut con -d':' -f1,3 y por tubería
	var r_cut_pipe: Dictionary = shell.ejecutar_linea("cat /etc/passwd | cut -d':' -f1,3")
	var out_cut_pipe: String = str(r_cut_pipe.get("stdout", ""))
	_assert(bool(r_cut_pipe.get("ok", false)) and out_cut_pipe.contains("root:0") and out_cut_pipe.contains("auditor:1003"), "cut por pipe -d':' -f1,3 funciona")

	# 4. Ejecutar los 12 pasos exactos del Día 5
	var integridad: int = MisionesDia5Script.INTEGRIDAD_INICIAL
	var amenaza: int = MisionesDia5Script.AMENAZA_INICIAL
	_assert(integridad == 82 and amenaza == 48, "Barras iniciales Día 5: integridad=82, amenaza=48")

	var total_msgs: int = 0
	for i: int in range(MisionesDia5Script.PASOS.size()):
		var paso: Dictionary = MisionesDia5Script.PASOS[i]
		var cmd_paso: String = str(paso["comando"])
		var res_cmd: Dictionary = shell.ejecutar_linea(cmd_paso)
		_assert(bool(res_cmd.get("ok", false)), "Paso %d comando OK: %s" % [i + 1, cmd_paso])
		var ev: Dictionary = m5.evaluar_comando(cmd_paso, res_cmd, shell.cwd, shell)
		_assert(bool(ev.get("cambio", false)), "Paso %d detectado por misiones_dia5" % (i + 1))
		integridad = clampi(integridad + int(ev.get("delta_integridad", 0)), 0, 100)
		amenaza = clampi(amenaza + int(ev.get("delta_amenaza", 0)), 0, 100)
		var msgs: Array = ev.get("mensajes_hacker", []) as Array
		total_msgs += msgs.size()
		if i == 11:
			var rep_out: String = str(res_cmd.get("stdout", ""))
			_assert(rep_out.contains("limpiador_qproject") and rep_out.contains("BORRADO_LOG_QPROJECT"), "reporte_dia5.txt conserva cron y anexo BORRADO con >>")

	_assert(m5.esta_completo() and m5.contar_completados() == 12, "12/12 pasos del Día 5 completados")
	_assert(total_msgs == 4, "4 interrupciones del hacker disparadas")
	_assert(integridad == 77 and amenaza == 57, "Barras finales Día 5: integridad=77 (esperado 77), amenaza=57 (esperado 57)")

	if _fallos == 0:
		print("=== TODO OK: 0 fallos ===")
		quit(0)
	else:
		printerr("=== FALLOS DETECTADOS: %d ===" % _fallos)
		quit(1)
