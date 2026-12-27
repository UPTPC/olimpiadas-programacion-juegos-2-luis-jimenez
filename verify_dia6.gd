extends SceneTree

const ShellLinuxScript = preload("res://scripts/shell_linux.gd")
const MisionesDia6Script = preload("res://scripts/misiones_dia6.gd")
const AutocompletadoScript = preload("res://scripts/autocompletado_terminal.gd")

var _fallos: int = 0


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_fallos += 1
		printerr("[FAIL] ", msg)
	else:
		print("[OK] ", msg)


func _init() -> void:
	call_deferred("_ejecutar_pruebas")


func _ejecutar_pruebas() -> void:
	print("=== VERIFICACIÓN HEADLESS DÍA 6 ===")

	var shell: ShellLinuxScript = ShellLinuxScript.new("auditor", "elysium-s7-node01", "/home/operador")
	shell.configurar_permisos_dia(6, true)
	var m6: MisionesDia6Script = MisionesDia6Script.new()

	# 1. Autocompletado de comandos del Día 6
	var auto: AutocompletadoScript = AutocompletadoScript.new()
	var cmds: Array[String] = ShellLinuxScript.listar_comandos_linux()
	var ac_chm: Dictionary = auto.completar("chm", 3, cmds, Callable(shell, "_listar_hijos"), shell.cwd, shell.home_dir)
	_assert(bool(ac_chm.get("modificado", false)) and str(ac_chm.get("nuevo_texto", "")).strip_edges() == "chmod", "Autocompletado chm -> chmod")
	var ac_kil: Dictionary = auto.completar("ki", 2, cmds, Callable(shell, "_listar_hijos"), shell.cwd, shell.home_dir)
	_assert(bool(ac_kil.get("modificado", false)) and str(ac_kil.get("nuevo_texto", "")).strip_edges() == "kill", "Autocompletado ki -> kill")
	var ac_mkd: Dictionary = auto.completar("mkd", 3, cmds, Callable(shell, "_listar_hijos"), shell.cwd, shell.home_dir)
	_assert(bool(ac_mkd.get("modificado", false)) and str(ac_mkd.get("nuevo_texto", "")).strip_edges() == "mkdir", "Autocompletado mkd -> mkdir")
	_assert(cmds.has("ps") and cmds.has("cp") and cmds.has("mv"), "Autocompletado incluye ps, cp y mv")

	# 2. Comprobar ps / ps aux / ps -ef y kill inexistente
	var r_ps_simple: Dictionary = shell.ejecutar_linea("ps")
	var r_ps_ef: Dictionary = shell.ejecutar_linea("ps -ef")
	var out_ps_ef: String = str(r_ps_ef.get("stdout", ""))
	_assert(bool(r_ps_simple.get("ok", false)) and bool(r_ps_ef.get("ok", false)), "ps y ps -ef ejecutan OK")
	_assert(
		out_ps_ef.contains("systemd")
		and out_ps_ef.contains("sshd")
		and out_ps_ef.contains("elysium-ui")
		and out_ps_ef.contains("postgres")
		and out_ps_ef.contains("4127")
		and out_ps_ef.contains("/opt/elysium-suite/limpiador_qproject.sh --purge"),
		"ps -ef incluye systemd, sshd, elysium-ui, postgres y PID 4127 limpiador"
	)

	var r_kill_miss: Dictionary = shell.ejecutar_linea("kill 9999")
	_assert(not bool(r_kill_miss.get("ok", true)) and str(r_kill_miss.get("stderr", "")).contains("bash: kill: (9999) - No such process"), "kill 9999 devuelve No such process")

	# 3. Comprobar modos chmod octales y simbólicos sobre archivo temporal
	var r_tmp_touch: Dictionary = shell.ejecutar_linea("touch /tmp/test_perm_d6.sh")
	_assert(bool(r_tmp_touch.get("ok", false)), "touch temporal OK")
	for par: Array in [["700", "-rwx------"], ["755", "-rwxr-xr-x"], ["644", "-rw-r--r--"], ["600", "-rw-------"], ["444", "-r--r--r--"], ["400", "-r--------"], ["+x", "-r-x--x--x"], ["-x", "-r--------"]]:
		var rc: Dictionary = shell.ejecutar_linea("chmod %s /tmp/test_perm_d6.sh" % str(par[0]))
		var perm_res: String = str((shell._nodos["/tmp/test_perm_d6.sh"] as Dictionary).get("permisos", ""))
		_assert(bool(rc.get("ok", false)) and perm_res == str(par[1]), "chmod %s -> %s (obtenido %s)" % [str(par[0]), str(par[1]), perm_res])
	shell.ejecutar_linea("rm /tmp/test_perm_d6.sh")

	# 4. Verificar que ps aux | grep limpiador ANTES de kill no complete el Paso 7
	var integridad: int = MisionesDia6Script.INTEGRIDAD_INICIAL
	var amenaza: int = MisionesDia6Script.AMENAZA_INICIAL
	_assert(integridad == 77 and amenaza == 57, "Barras respaldo Día 6: integridad=77, amenaza=57")

	var total_msgs: int = 0
	var hubo_audio_critico: bool = false
	for i: int in range(MisionesDia6Script.PASOS.size()):
		var paso: Dictionary = MisionesDia6Script.PASOS[i]
		var cmd_paso: String = str(paso["comando"])
		var res_cmd: Dictionary = shell.ejecutar_linea(cmd_paso)
		_assert(bool(res_cmd.get("ok", false)), "Paso %d comando OK: %s" % [i + 1, cmd_paso])
		var ev: Dictionary = m6.evaluar_comando(cmd_paso, res_cmd, shell.cwd, shell)
		_assert(bool(ev.get("cambio", false)), "Paso %d detectado por misiones_dia6" % (i + 1))
		integridad = clampi(integridad + int(ev.get("delta_integridad", 0)), 0, 100)
		amenaza = clampi(amenaza + int(ev.get("delta_amenaza", 0)), 0, 100)
		var msgs: Array = ev.get("mensajes_hacker", []) as Array
		total_msgs += msgs.size()
		for m_raw: Variant in msgs:
			if m_raw is Dictionary and bool((m_raw as Dictionary).get("alerta_audio", false)):
				hubo_audio_critico = true
		if i == 2:
			_assert(not bool(m6.estado["d6_paso_7"]), "Paso 7 no se completa antes de matar PID 4127")
			_assert(str(res_cmd.get("stdout", "")).contains("4127"), "Paso 3 muestra PID 4127")
		elif i == 4:
			var perm_scr: String = str((shell._nodos["/opt/elysium-suite/limpiador_qproject.sh"] as Dictionary).get("permisos", ""))
			_assert(perm_scr == "-rw-r-----", "limpiador_qproject.sh queda en -rw-r----- (obtenido %s)" % perm_scr)
		elif i == 5:
			var r_kill_dup: Dictionary = shell.ejecutar_linea("kill -9 4127")
			_assert(not bool(r_kill_dup.get("ok", true)) and str(r_kill_dup.get("stderr", "")).contains("No such process"), "Segundo kill -9 4127 devuelve No such process")
		elif i == 6:
			_assert(not str(res_cmd.get("stdout", "")).contains("4127"), "Paso 7 confirma que PID 4127 ya no aparece en ps aux")
		elif i == 9:
			_assert(not shell._nodos.has("/sector7/evidencia_critica_d6.log") and shell._nodos.has("/home/operador/boveda_d6/evidencia_critica_d6.log"), "mv trasladó evidencia_critica_d6.log a boveda_d6")
		elif i == 11:
			var ls_out: String = str(res_cmd.get("stdout", ""))
			_assert(ls_out.contains("reporte_dia5.bak") and ls_out.contains("evidencia_critica_d6.log") and ls_out.contains("-r--------"), "ls -la boveda_d6 muestra ambos archivos y modo 400 (-r--------)")

	_assert(m6.esta_completo() and m6.contar_completados() == 12, "12/12 pasos del Día 6 completados")
	_assert(total_msgs == 3, "3 interrupciones del hacker disparadas")
	_assert(hubo_audio_critico, "Interrupción del Paso 6 incluye alerta_audio=true")
	_assert(integridad == 72 and amenaza == 65, "Barras respaldo tras 3 interrupciones: integridad=72, amenaza=65 (obtenido %d/%d)" % [integridad, amenaza])

	# 5. Intro y cierre del Día 6 (carga diferida tras registrar autoloads)
	var intro_script: GDScript = load("res://scripts/intro_dia.gd") as GDScript
	var cierre_script: GDScript = load("res://scripts/cierre_dia.gd") as GDScript
	var intro_d6: Dictionary = (intro_script.get_script_constant_map()["DATOS_INTRO"] as Dictionary).get(6, {}) as Dictionary
	_assert((intro_d6.get("bloques", []) as Array).size() == 3, "intro_dia.gd tiene 3 bloques para Día 6")
	var cierre_d6: Dictionary = (cierre_script.get_script_constant_map()["RESUMEN_DIAS"] as Dictionary).get(6, {}) as Dictionary
	_assert(str(cierre_d6.get("boton", "")) == "[ CONTINUAR AL DÍA 7 ]", "cierre_dia.gd tiene botón [ CONTINUAR AL DÍA 7 ]")

	# 6. Persistencia de barras heredadas y visibilidad de BtnDia6 en EscritorioOS
	var gp: Node = root.get_node_or_null("GestorProgreso")
	_assert(gp != null, "Autoload GestorProgreso disponible")
	var escritorio_scene: PackedScene = load("res://scenes/escritorio_os.tscn") as PackedScene
	_assert(escritorio_scene != null, "escritorio_os.tscn carga correctamente")
	if gp != null and escritorio_scene != null:
		gp.call("guardar_estado_heredado", 69, 64)
		set_meta("dia_campana", 6)
		var esc_heredado: Control = escritorio_scene.instantiate() as Control
		root.add_child(esc_heredado)
		await process_frame
		_assert(int(esc_heredado.get("integridad_actual")) == 69 and int(esc_heredado.get("amenaza_actual")) == 64, "Día 6 hereda barras exactas 69/64 cuando tiene_estado_heredado=true (obtenido %s/%s)" % [str(esc_heredado.get("integridad_actual")), str(esc_heredado.get("amenaza_actual"))])
		var b6: Button = esc_heredado.get("btn_dia_6") as Button
		var b5: Button = esc_heredado.get("btn_dia_5") as Button
		_assert(b6 != null and b6.visible and b6.text == "• Día 6: Contención" and b5 != null and not b5.visible, "Sidebar muestra únicamente BtnDia6 (• Día 6: Contención)")
		esc_heredado.queue_free()
		await process_frame

		gp.call("reiniciar_estado_heredado")
		set_meta("dia_campana", 6)
		var esc_respaldo: Control = escritorio_scene.instantiate() as Control
		root.add_child(esc_respaldo)
		await process_frame
		_assert(int(esc_respaldo.get("integridad_actual")) == 77 and int(esc_respaldo.get("amenaza_actual")) == 57, "Día 6 usa respaldo 77/57 cuando tiene_estado_heredado=false (obtenido %s/%s)" % [str(esc_respaldo.get("integridad_actual")), str(esc_respaldo.get("amenaza_actual"))])
		esc_respaldo.queue_free()
		await process_frame

	if _fallos == 0:
		print("=== TODO OK: 0 fallos ===")
		quit(0)
	else:
		printerr("=== FALLOS DETECTADOS: %d ===" % _fallos)
		quit(1)
