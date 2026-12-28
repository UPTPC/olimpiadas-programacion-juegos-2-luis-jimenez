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

	# 1b. Pruebas anti-bypass con echo y ausencia de referencias meta
	var m7_bypass: MisionesDia7Script = MisionesDia7Script.new()
	var res_b_ps: Dictionary = {"ok": true, "stdout": "7701 /root/.demonio_quimera --watch"}
	_assert(not bool(m7_bypass.evaluar_comando("echo ps aux | grep quimera", res_b_ps, "/root", shell).get("cambio", false)), "Anti-bypass: echo ps aux | grep quimera NO completa Paso 3")
	var res_b_cut: Dictionary = {"ok": true, "stdout": "d_castellanos,AUTORIZACION_QPROJECT"}
	_assert(not bool(m7_bypass.evaluar_comando("echo cut -d',' -f1,4 /root/firmas_comite.csv", res_b_cut, "/root", shell).get("cambio", false)), "Anti-bypass: echo cut firmas_comite.csv NO completa Paso 7")
	var res_b_b64: Dictionary = {"ok": true, "stdout": "PROYECTO QUIMERA"}
	_assert(not bool(m7_bypass.evaluar_comando("echo base64 -d /root/manifiesto_quimera.b64 | tr 'A-Za-z' 'N-ZA-Mn-za-m'", res_b_b64, "/root", shell).get("cambio", false)), "Anti-bypass: echo base64 -d | tr NO completa Paso 9")
	_assert(m7_bypass.contar_completados() == 0, "Anti-bypass: ningún paso completado con comandos falsos de echo")

	var sin_meta: bool = true
	for p_meta: Dictionary in MisionesDia7Script.PASOS:
		var txt_meta: String = (str(p_meta.get("titulo", "")) + " " + str(p_meta.get("objetivo", "")) + " " + str(p_meta.get("hallazgo", ""))).to_lower()
		if txt_meta.contains("linux real") or txt_meta.contains("el juego") or txt_meta.contains("simulado") or txt_meta.contains("20 pasos"):
			sin_meta = false
			printerr("[FAIL] Texto meta detectado en ", p_meta.get("id", ""))
	_assert(sin_meta, "Sin referencias meta / cuarta pared en los textos del Día 7")

	# 2. Ejecutar los 14 pasos exactos del Día 7
	var m7: MisionesDia7Script = MisionesDia7Script.new()
	var total_pasos: int = MisionesDia7Script.PASOS.size()
	_assert(total_pasos == 14, "Día 7 compactado a 14 pasos (obtenido %d)" % total_pasos)
	var integridad: int = MisionesDia7Script.INTEGRIDAD_INICIAL
	var amenaza: int = MisionesDia7Script.AMENAZA_INICIAL
	_assert(integridad == 72 and amenaza == 65, "Barras respaldo Día 7: integridad=72, amenaza=65")

	var total_msgs: int = 0
	var hubo_audio_p9: bool = false
	for i: int in range(total_pasos):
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
		if i == 2:
			_assert(out.contains("7701") and out.contains("/root/.demonio_quimera --watch"), "Paso 3 muestra PID 7701 vigilante")
		elif i == 3:
			shell.configurar_permisos_dia(7, false)
			var ps_post: Dictionary = shell.ejecutar_linea("ps aux | grep quimera")
			_assert(not str(ps_post.get("stdout", "")).contains("7701"), "PID 7701 permanece terminado tras refrescar permisos del Día 7")
		elif i == 4:
			_assert(out.contains("Author") and out.contains("Comment") and out.contains("d_castellanos"), "Paso 5 exiftool muestra Author y Comment")
		elif i == 5:
			_assert(out.contains("Q_STAGE=FINAL") and out.contains("COMITE_ELYSIUM_AUTORIZADO") and out.contains("10.7.0.15=SEÑUELO_INTERNO"), "Paso 6 strings muestra etiquetas clave de nucleo_q.bin")
		elif i == 6:
			_assert(out.contains("d_castellanos,AUTORIZACION_QPROJECT"), "Paso 7 cut extrae usuario y acción")
		elif i == 7:
			_assert(out.contains("EXPUESTA_EN_ROOT") and out.contains("RESTRINGIDA"), "Paso 8 diff revela alteración entre v1 y v2")
		elif i == 8:
			_assert(out.contains("PROYECTO QUIMERA") and out.contains("Q-PROJECT") and out.contains("10.7.0.15"), "Paso 9 (Clímax) Base64+ROT13 revela la verdad de Proyecto Quimera")
		elif i == 10:
			var cont_m: String = str((shell._nodos["/home/operador/boveda_d6/manifiesto_quimera.txt"] as Dictionary).get("contenido", ""))
			_assert(cont_m.contains("PROYECTO QUIMERA") and cont_m.contains("Q_STAGE=FINAL"), "Paso 11 >> conserva manifiesto y anexa cadenas de nucleo_q.bin")
		elif i == 11:
			var cont_m2: String = str((shell._nodos["/home/operador/boveda_d6/manifiesto_quimera.txt"] as Dictionary).get("contenido", ""))
			_assert(out.contains(cont_m2.sha256_text()), "Paso 12 sha256sum coincide con el contenido sellado")
		elif i == 13:
			_assert(out.contains("manifiesto_quimera.txt") and out.contains("-r--------"), "Paso 14 ls -la muestra manifiesto_quimera.txt en modo -r--------")

	_assert(m7.esta_completo() and m7.contar_completados() == 14, "14/14 pasos del Día 7 completados")
	_assert(total_msgs == 6, "6 interrupciones del hacker disparadas")
	_assert(hubo_audio_p9, "Paso 9 (Clímax) dispara alerta_audio=true")
	_assert(integridad == 71 and amenaza == 67, "Barras respaldo tras 6 interrupciones: integridad=71, amenaza=67 (obtenido %d/%d)" % [integridad, amenaza])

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
	var btn_corp: Button = cierre_inst.get("_boton_corporativo") as Button
	var btn_hacker: Button = cierre_inst.get("_boton_hacker") as Button
	var txt_resumen: RichTextLabel = cierre_inst.get("texto_resumen") as RichTextLabel
	_assert(btn_corp != null and btn_corp.visible and btn_corp.text == "[ BLINDAR Y SELLAR · CORPORATIVO ]", "cierre_dia.tscn Día 7 muestra [ BLINDAR Y SELLAR · CORPORATIVO ]")
	_assert(btn_hacker != null and btn_hacker.visible and btn_hacker.text == "[ LIBERAR Y PUBLICAR · HACKER ]", "cierre_dia.tscn Día 7 muestra [ LIBERAR Y PUBLICAR · HACKER ]")
	_assert(btn_cierre != null and not btn_cierre.visible, "cierre_dia.tscn Día 7 oculta boton_continuar hasta elegir final")
	_assert(txt_resumen != null and txt_resumen.text.contains("Integridad: 68%") and txt_resumen.text.contains("Amenaza: 70%"), "cierre_dia.tscn muestra barras finales reales 68% / 70%")
	var cierre_const: Dictionary = (cierre_inst.get_script() as GDScript).get_script_constant_map()
	_assert(str(cierre_const.get("ESCENA_FINAL_CORPORATIVO", "")) == "res://scenes/final_corporativo.tscn" and ResourceLoader.exists("res://scenes/final_corporativo.tscn"), "Final corporativo apunta a final_corporativo.tscn y existe")
	_assert(str(cierre_const.get("ESCENA_FINAL_HACKER", "")) == "res://scenes/final_hacker.tscn" and ResourceLoader.exists("res://scenes/final_hacker.tscn"), "Final hacker apunta a final_hacker.tscn y existe")
	_assert(str(cierre_const.get("ESCENA_CREDITOS", "")) == "res://scenes/creditos.tscn", "Destino final apunta a creditos.tscn")
	_assert(str(cierre_const.get("ESCENA_MENU_PRINCIPAL", "")) == "res://scenes/menu_principal.tscn", "ESCENA_MENU_PRINCIPAL apunta a menu_principal.tscn")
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
