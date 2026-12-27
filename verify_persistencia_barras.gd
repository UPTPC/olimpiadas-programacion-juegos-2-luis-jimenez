extends SceneTree

var _fallos: int = 0


func _assert(cond: bool, msg: String) -> void:
	if not cond:
		_fallos += 1
		printerr("[FAIL] ", msg)
	else:
		print("[OK] ", msg)


func _init() -> void:
	print("=== VERIFICACIÓN PERSISTENCIA BARRAS ENTRE DÍAS ===")
	call_deferred("_ejecutar")


func _ejecutar() -> void:
	var gp: Node = root.get_node_or_null("GestorProgreso")
	_assert(gp != null, "Autoload GestorProgreso disponible")
	if gp == null:
		quit(1)
		return
	var escritorio_scene: PackedScene = load("res://scenes/escritorio_os.tscn") as PackedScene
	_assert(escritorio_scene != null, "Escena escritorio_os.tscn cargada")

	# 1. Simular cierre del Día 3 con 92 / 32
	gp.guardar_estado_heredado(92, 32)
	_assert(bool(gp.tiene_estado_heredado) == true, "tiene_estado_heredado == true tras guardar")
	_assert(int(gp.integridad_heredada) == 92 and int(gp.amenaza_heredada) == 32, "Valores guardados 92 / 32")

	# 2. Simular avance de intro_dia (establecer_dia(4)) — NO debe borrar estado heredado
	gp.establecer_dia(4)
	_assert(bool(gp.tiene_estado_heredado) == true, "establecer_dia(4) conserva tiene_estado_heredado")
	_assert(int(gp.integridad_heredada) == 92 and int(gp.amenaza_heredada) == 32, "establecer_dia(4) conserva 92 / 32")

	# 3. Instanciar escritorio_os en Día 4 y verificar herencia exacta
	set_meta("dia_campana", 4)
	var esc_d4: Node = escritorio_scene.instantiate()
	root.add_child(esc_d4)
	await process_frame
	_assert(int(esc_d4.integridad_actual) == 92, "Día 4 hereda integridad_actual == 92 (obtenido: %d)" % int(esc_d4.integridad_actual))
	_assert(int(esc_d4.amenaza_actual) == 32, "Día 4 hereda amenaza_actual == 32 (obtenido: %d)" % int(esc_d4.amenaza_actual))
	esc_d4.queue_free()
	await process_frame

	# 4. Simular cierre de Día 4 con 79 / 51 y salto a Día 5
	gp.guardar_estado_heredado(79, 51)
	gp.establecer_dia(5)
	set_meta("dia_campana", 5)
	var esc_d5: Node = escritorio_scene.instantiate()
	root.add_child(esc_d5)
	await process_frame
	_assert(int(esc_d5.integridad_actual) == 79, "Día 5 hereda integridad_actual == 79 (obtenido: %d)" % int(esc_d5.integridad_actual))
	_assert(int(esc_d5.amenaza_actual) == 51, "Día 5 hereda amenaza_actual == 51 (obtenido: %d)" % int(esc_d5.amenaza_actual))
	esc_d5.queue_free()
	await process_frame

	# 5. Simular Nueva Partida (reinicio) y salto directo a Día 4 -> respaldo 88 / 38
	gp.reiniciar_estado_heredado()
	_assert(bool(gp.tiene_estado_heredado) == false, "reiniciar_estado_heredado deja flag en false")
	_assert(int(gp.integridad_heredada) == 100 and int(gp.amenaza_heredada) == 0, "reiniciar_estado_heredado deja 100 / 0")
	gp.establecer_dia(4)
	set_meta("dia_campana", 4)
	var esc_respaldo: Node = escritorio_scene.instantiate()
	root.add_child(esc_respaldo)
	await process_frame
	_assert(int(esc_respaldo.integridad_actual) == 88 and int(esc_respaldo.amenaza_actual) == 38, "Sin estado heredado, Día 4 usa respaldo 88 / 38 (obtenido: %d / %d)" % [int(esc_respaldo.integridad_actual), int(esc_respaldo.amenaza_actual)])
	esc_respaldo.queue_free()
	await process_frame

	if _fallos == 0:
		print("=== TODO OK: 0 fallos ===")
		quit(0)
	else:
		printerr("=== FALLOS DETECTADOS: %d ===" % _fallos)
		quit(1)
