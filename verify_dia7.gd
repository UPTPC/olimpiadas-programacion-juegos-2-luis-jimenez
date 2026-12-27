extends SceneTree

const ShellLinuxScript = preload("res://scripts/shell_linux.gd")
const MisionesDia7Script = preload("res://scripts/misiones_dia7.gd")
const AppTerminalScript = preload("res://scripts/app_terminal.gd")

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
	print("=== VERIFICACIÓN HEADLESS DÍA 7 ===")

	# 1. Confirmar que PID 7701 NO aparece en Día 6 y SÍ aparece en Día 7
	var shell_d6: ShellLinuxScript = ShellLinuxScript.new("auditor", "elysium-s7-node01", "/home/operador")
	shell_d6.configurar_permisos_dia(6, false)
	var ps_d6: Dictionary = shell_d6.ejecutar_linea("ps aux")
	_assert(not str(ps_d6.get("stdout", "")).contains("7701"), "PID 7701 NO aparece durante el Día 6")

	var shell: ShellLinuxScript = ShellLinuxScript.new("soporte", "elysium-s7-node01", "/home/operador")
	shell.configurar_permisos_dia(7, false)
	_assert(shell.usuario_actual == "root", "Usuario elevado a root en Día 7")
	_assert(
		shell.grupos_actuales == ["root", "auditor", "sector7", "operador", "soporte"],
		"Grupos exactos en Día 7: %s" % str(shell.grupos_actuales)
	)
	_assert(shell.tiene_permiso_ruta("/root", "r") and shell.tiene_permiso_ruta("/root", "w") and shell.tiene_permiso_ruta("/root", "x"), "Acceso completo rwx en /root incluso sin modo_prueba_sin_restricciones")

	var term_test: AppTerminalScript = AppTerminalScript.new(shell)
	var prompt_root: String = term_test._formatear_prompt()
	_assert(prompt_root.begins_with("root@elysium-s7:") and prompt_root.ends_with("# "), "Prompt de Konsole en Día 7: %s" % prompt_root)
	term_test.free()

	# 2. Ejecutar los 20 pasos exactos del Día 7
	var m7: MisionesDia7Script = MisionesDia7Script.new()
	var integridad: int = MisionesDia7Script.INTEGRIDAD_INICIAL
	var amenaza: int = MisionesDia7Script.AMENAZA_INICIAL
	_assert(integridad == 72 and amenaza == 65, "Barras respaldo Día 7: integridad=72, amenaza=65")

	var total_msgs: int = 0
	var hubo_audio_p9: bool = false
	for i: int in range(MisionesDia7Script.PASOS.size()):
		var paso: Dictionary = MisionesDia7Script.PASOS[i]
		var cmd_paso: String = str(paso["comando"])
		var res_cmd: Dictionary = shell.ejecutar_linea(cmd_paso)
		_assert(bool(res_cmd.get("ok", false)), "Paso %d comando OK: %s" % [i + 1, cmd_paso])
		var ev: Dictionary = m7.evaluar_comando(cmd_paso, res_cmd, shell.cwd, shell)
		_assert(bool(ev.get("cambio", false)), "Paso %d detectado por misiones_dia7" % (i + 1))
		integridad = clampi(integridad + int(ev.get("delta_integridad", 0)), 0, 100)
		amenaza = clampi(amenaza + int(ev.get("delta_amenaza", 0)), 0, 100)
		var msgs: Array = ev.get("mensajes_hacker", []) as Array
		total_msgs += msgs.size()
		for m_raw: Variant in msgs:
			if m_raw is Dictionary and bool((m_raw as Dictionary).get("alerta_audio", false)) and i == 8:
				hubo_audio_p9 = true

		var out: String = str(res_cmd.get("stdout", ""))
		if i == 0:
			_assert(out.contains("uid=0(root)"), "Paso 1 id muestra uid=0(root)")
		elif i == 2:
			_assert(out.contains("/root/nucleo_q.bin"), "Paso 3 find encuentra /root/nucleo_q.bin")
		elif i == 4:
			_assert(out.contains("7701") and out.contains("/root/.demonio_quimera --watch"), "Paso 5 muestra PID 7701 vigilante")
		elif i == 5:
			shell.configurar_permisos_dia(7, false)
			var ps_post: Dictionary = shell.ejecutar_linea("ps aux | grep quimera")
			_assert(not str(ps_post.get("stdout", "")).contains("7701"), "PID 7701 permanece terminado tras refrescar permisos del Día 7")
		elif i == 8:
			_assert(out.contains("PROYECTO QUIMERA") and out.contains("Q-PROJECT") and out.contains("10.7.0.15"), "Paso 9 Base64+ROT13 revela la verdad de Proyecto Quimera")
		elif i == 10:
			_assert(out.contains("Author") and out.contains("Comment") and out.contains("d_castellanos"), "Paso 11 exiftool muestra Author y Comment")
		elif i == 11:
			_assert(out.contains("Q_STAGE=FINAL") and out.contains("COMITE_ELYSYIUM_AUTORIZADO") and out.contains("10.7.0.15=SEÑUELO_INTERNO"), "Paso 12 strings muestra etiquetas clave de nucleo_q.bin")
		elif i == 12:
			_assert(out.contains("[DÍA 7]") and out.contains("[DÍA 6]"), "Paso 13 tail muestra cierre de evidencia_final.log")
		elif i == 13:
			_assert(out.contains("d_castellanos,AUTORIZACION_QPROJECT"), "Paso 14 cut extrae usuario y acción")
		elif i == 14:
			_assert(out.count("integrity_check=OK") == 1, "Paso 15 sort | uniq elimina duplicados en auditoria_v2.log")
		elif i == 15:
			_assert(out.contains("EXPUESTA_EN_ROOT") and out.contains("RESTRINGIDA"), "Paso 16 diff revela alteración entre v1 y v2")
		elif i == 16:
			var cont_m: String = str((shell._nodos["/home/operador/boveda_d6/manifiesto_quimera.txt"] as Dictionary).get("contenido", ""))
			_assert(cont_m.contains("PROYECTO QUIMERA") and cont_m.contains("Q_STAGE=FINAL"), "Paso 17 >> conserva manifiesto y anexa cadenas de nucleo_q.bin")
		elif i == 17:
			var cont_m2: String = str((shell._nodos["/home/operador/boveda_d6/manifiesto_quimera.txt"] as Dictionary).get("contenido", ""))
			_assert(out.contains(cont_m2.sha256_text()), "Paso 18 sha256sum coincide con el contenido sellado")
		elif i == 19:
			_assert(out.contains("manifiesto_quimera.txt") and out.contains("-r--------"), "Paso 20 ls -la muestra manifiesto_quimera.txt en modo -r--------")

	_assert(m7.esta_completo() and m7.contar_completados() == 20, "20/20 pasos del Día 7 completados")
	_assert(total_msgs == 5, "5 interrupciones del hacker disparadas")
	_assert(hubo_audio_p9, "Paso 9 dispara alerta_audio=true")
	_assert(integridad == 71 and amenaza == 67, "Barras respaldo tras 5 interrupciones: integridad=71, amenaza=67 (obtenido %d/%d)" % [integridad, amenaza])

	# 3. Intro y cierre final del Día 7
	var intro_script: GDScript = load("res://scripts/intro_dia.gd") as GDScript
	var cierre_scene: PackedScene = load("res://scenes/cierre_dia.tscn") as PackedScene
	var intro_d7: Dictionary = (intro_script.get_script_constant_map()["DATOS_INTRO"] as Dictionary).get(7, {}) as Dictionary
	_assert((intro_d7.get("bloques", []) as Array).size() == 3, "intro_dia.gd tiene 3 bloques para Día 7")

	set_meta("dia_completado", 7)
	set_meta("integridad_final", 68)
	set_meta("amenaza_final", 70)
	var cierre_inst: Control = cierre_scene.instantiate() as Control
	root.add_child(cierre_inst)
	await process_frame
	var btn_cierre: Button = cierre_inst.get("boton_continuar") as Button
	var txt_resumen: RichTextLabel = cierre_inst.get("texto_resumen") as RichTextLabel
	_assert(btn_cierre != null and btn_cierre.text == "[ VOLVER AL MENÚ PRINCIPAL ]", "cierre_dia.tscn Día 7 muestra [ VOLVER AL MENÚ PRINCIPAL ]")
	_assert(txt_resumen != null and txt_resumen.text.contains("Integridad: 68%") and txt_resumen.text.contains("Amenaza: 70%"), "cierre_dia.tscn muestra barras finales reales 68% / 70%")
	var cierre_const: Dictionary = (cierre_inst.get_script() as GDScript).get_script_constant_map()
	_assert(str(cierre_const.get("ESCENA_MENU_PRINCIPAL", "")) == "res://scenes/menu_principal.tscn", "Destino final apunta a menu_principal.tscn")
	cierre_inst.queue_free()
	await process_frame

	# 4. Persistencia de barras heredadas y visibilidad de BtnDia7 en EscritorioOS
	var gp: Node = root.get_node_or_null("GestorProgreso")
	var escritorio_scene: PackedScene = load("res://scenes/escritorio_os.tscn") as PackedScene
	_assert(gp != null and escritorio_scene != null, "GestorProgreso y escritorio_os.tscn disponibles")
	if gp != null and escritorio_scene != null:
		gp.call("guardar_estado_heredado", 68, 70)
		set_meta("dia_campana", 7)
		var esc_heredado: Control = escritorio_scene.instantiate() as Control
		root.add_child(esc_heredado)
		await process_frame
		_assert(int(esc_heredado.get("integridad_actual")) == 68 and int(esc_heredado.get("amenaza_actual")) == 70, "Día 7 hereda barras exactas 68/70 cuando tiene_estado_heredado=true (obtenido %s/%s)" % [str(esc_heredado.get("integridad_actual")), str(esc_heredado.get("amenaza_actual"))])
		var b7: Button = esc_heredado.get("btn_dia_7") as Button
		var b6: Button = esc_heredado.get("btn_dia_6") as Button
		_assert(b7 != null and b7.visible and b7.text == "• Día 7: Quimera" and b6 != null and not b6.visible, "Sidebar muestra únicamente BtnDia7 (• Día 7: Quimera)")
		esc_heredado.queue_free()
		await process_frame

		gp.call("reiniciar_estado_heredado")
		set_meta("dia_campana", 7)
		var esc_respaldo: Control = escritorio_scene.instantiate() as Control
		root.add_child(esc_respaldo)
		await process_frame
		_assert(int(esc_respaldo.get("integridad_actual")) == 72 and int(esc_respaldo.get("amenaza_actual")) == 65, "Día 7 usa respaldo 72/65 cuando tiene_estado_heredado=false (obtenido %s/%s)" % [str(esc_respaldo.get("integridad_actual")), str(esc_respaldo.get("amenaza_actual"))])
		esc_respaldo.queue_free()
		await process_frame

	if _fallos == 0:
		print("=== TODO OK: 0 fallos ===")
		quit(0)
	else:
		printerr("=== FALLOS DETECTADOS: %d ===" % _fallos)
		quit(1)
