extends RefCounted

# Clase base compartida para los módulos de misiones de Proyecto Quimera (Días 1–7).
# Centraliza seguimiento de progreso, reinicio y utilidades comunes sin duplicar boilerplate.


func _obtener_pasos_base() -> Array:
	var raw: Variant = get("PASOS")
	return raw as Array if raw is Array else []


func _obtener_estado_base() -> Dictionary:
	var raw: Variant = get("estado")
	return raw as Dictionary if raw is Dictionary else {}


func _reiniciar_estado_y_mensajes() -> void:
	var est: Dictionary = _obtener_estado_base()
	for p_raw: Variant in _obtener_pasos_base():
		if p_raw is Dictionary:
			est[str((p_raw as Dictionary)["id"])] = false
	var msgs_raw: Variant = get("_msg_enviados")
	if msgs_raw is Dictionary:
		var msgs: Dictionary = msgs_raw as Dictionary
		for k: Variant in msgs.keys():
			msgs[k] = false


func reiniciar() -> void:
	_reiniciar_estado_y_mensajes()


func completar_todos() -> void:
	var est: Dictionary = _obtener_estado_base()
	for p_raw: Variant in _obtener_pasos_base():
		if p_raw is Dictionary:
			est[str((p_raw as Dictionary)["id"])] = true


func contar_completados() -> int:
	var est: Dictionary = _obtener_estado_base()
	var total: int = 0
	for p_raw: Variant in _obtener_pasos_base():
		if p_raw is Dictionary and bool(est.get(str((p_raw as Dictionary)["id"]), false)):
			total += 1
	return total


func esta_completo() -> bool:
	var pasos: Array = _obtener_pasos_base()
	return not pasos.is_empty() and contar_completados() == pasos.size()


func obtener_resumen() -> Dictionary:
	var pasos: Array = _obtener_pasos_base()
	var est: Dictionary = _obtener_estado_base()
	return {
		"completados": contar_completados(),
		"total": pasos.size(),
		"pasos": est.duplicate(),
		"completo": esta_completo(),
	}


func _dividir_subcomandos(linea: String) -> Array[String]:
	var salida: Array[String] = []
	for bloque_and: String in linea.split("&&", false):
		for bloque_pc: String in bloque_and.split(";", false):
			var limpio: String = bloque_pc.strip_edges()
			if not limpio.is_empty():
				salida.append(limpio)
	return salida


func _archivo_no_vacio_en_shell(shell: Object, ruta: String) -> bool:
	if shell == null:
		return false
	if shell.has_method("archivo_no_vacio"):
		return bool(shell.call("archivo_no_vacio", ruta))
	return false
