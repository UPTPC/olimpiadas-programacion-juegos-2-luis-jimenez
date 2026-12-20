class_name LigaTelemetria
extends RefCounted

const RUTA_CATALOGO: String = "res://data/liga_oleadas.json"
const RUTA_PERSISTENCIA_LOCAL: String = "user://liga_sector7_local.json"
const VERSION_ESQUEMA: int = 1


static func cargar_oleadas(ruta: String = RUTA_CATALOGO) -> Array[Dictionary]:
	var resultado: Array[Dictionary] = []
	if not FileAccess.file_exists(ruta):
		return resultado
	var archivo: FileAccess = FileAccess.open(ruta, FileAccess.READ)
	if archivo == null:
		return resultado
	var texto: String = archivo.get_as_text()
	archivo.close()
	var parsed: Variant = JSON.parse_string(texto)
	if not (parsed is Dictionary):
		return resultado
	var dic: Dictionary = parsed as Dictionary
	var lista: Variant = dic.get("oleadas", [])
	if not (lista is Array):
		return resultado
	for item: Variant in lista:
		if item is Dictionary:
			resultado.append((item as Dictionary).duplicate(true))
	return resultado


static func evaluar_estado_ventana(oleada: Dictionary, ahora_unix: int = -1) -> Dictionary:
	var ventana: Dictionary = oleada.get("ventana", {}) as Dictionary
	var inicio_iso: String = str(ventana.get("inicio_utc", ""))
	var fin_iso: String = str(ventana.get("fin_utc", ""))
	var inicio_unix: int = int(Time.get_unix_time_from_datetime_string(inicio_iso)) if not inicio_iso.is_empty() else 0
	var fin_unix: int = int(Time.get_unix_time_from_datetime_string(fin_iso)) if not fin_iso.is_empty() else 0
	var ref_unix: int = ahora_unix if ahora_unix >= 0 else int(Time.get_unix_time_from_system())
	var activa: bool = fin_unix > inicio_unix and ref_unix >= inicio_unix and ref_unix <= fin_unix
	var restante_seg: int = maxi(0, fin_unix - ref_unix) if activa else 0
	return {
		"estado": "activa" if activa else "cerrada",
		"activa": activa,
		"inicio_unix": inicio_unix,
		"fin_unix": fin_unix,
		"restante_seg": restante_seg,
	}


static func obtener_checks_ordenados(oleada: Dictionary) -> Array[Dictionary]:
	var checks_out: Array[Dictionary] = []
	var crudos: Variant = oleada.get("checks", [])
	if not (crudos is Array):
		return checks_out
	for item: Variant in crudos:
		if item is Dictionary:
			checks_out.append((item as Dictionary).duplicate(true))
	checks_out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("orden", 0)) < int(b.get("orden", 0))
	)
	return checks_out


# Cálculo local determinista solo para simulación/UX; el ranking real debe validarse en backend.
static func calcular_puntaje(
	oleada: Dictionary,
	checks_completados: int,
	tiempo_seg: float,
	reintentos: int
) -> Dictionary:
	var checks: Array[Dictionary] = obtener_checks_ordenados(oleada)
	var total_checks: int = maxi(1, checks.size())
	var checks_ok: int = clampi(checks_completados, 0, checks.size())
	var precision: float = clampf(float(checks_ok) / float(total_checks), 0.0, 1.0)

	var puntos_base: int = maxi(0, int(oleada.get("puntos_base", 0)))
	var bono_max: int = maxi(0, int(oleada.get("bono_tiempo_max", 0)))
	var pen_reintento: int = maxi(0, int(oleada.get("penalizacion_reintento", 0)))
	var ventana: Dictionary = oleada.get("ventana", {}) as Dictionary
	var duracion_obj: float = maxf(1.0, float(ventana.get("duracion_objetivo_seg", 180)))

	var tiempo_limpio: float = maxf(0.0, tiempo_seg)
	var reintentos_limpios: int = maxi(0, reintentos)
	var factor_tiempo: float = clampf(1.0 - (tiempo_limpio / duracion_obj), 0.0, 1.0)

	var base_ganada: int = int(roundf(float(puntos_base) * precision))
	var bono_tiempo: int = int(roundf(float(bono_max) * factor_tiempo * precision))
	var penalizacion: int = clampi(reintentos_limpios * pen_reintento, 0, base_ganada + bono_tiempo)
	var total: int = clampi(base_ganada + bono_tiempo - penalizacion, 0, puntos_base + bono_max)

	return {
		"puntaje_total": total,
		"puntos_base_ganados": base_ganada,
		"bono_tiempo": bono_tiempo,
		"penalizacion_reintentos": penalizacion,
		"checks_completados": checks_ok,
		"total_checks": checks.size(),
		"precision_pct": int(roundf(precision * 100.0)),
		"tiempo_seg": snappedf(tiempo_limpio, 0.1),
		"reintentos": reintentos_limpios,
		"nota_autoridad": "simulacion_local",
	}


# Desempate determinista: puntaje -> checks -> reintentos -> tiempo -> timestamp -> operador_id.
static func comparar_resultados(a: Dictionary, b: Dictionary) -> bool:
	var pa: int = int(a.get("puntaje_total", 0))
	var pb: int = int(b.get("puntaje_total", 0))
	if pa != pb:
		return pa > pb
	var ca: int = int(a.get("checks_completados", 0))
	var cb: int = int(b.get("checks_completados", 0))
	if ca != cb:
		return ca > cb
	var ra: int = int(a.get("reintentos", 0))
	var rb: int = int(b.get("reintentos", 0))
	if ra != rb:
		return ra < rb
	var ta: float = float(a.get("tiempo_seg", 0.0))
	var tb: float = float(b.get("tiempo_seg", 0.0))
	if not is_equal_approx(ta, tb):
		return ta < tb
	var tsa: int = int(a.get("timestamp_unix", 0))
	var tsb: int = int(b.get("timestamp_unix", 0))
	if tsa != tsb:
		return tsa < tsb
	return str(a.get("operador_id", "")) < str(b.get("operador_id", ""))


static func crear_estado_vacio() -> Dictionary:
	return {
		"version": VERSION_ESQUEMA,
		"nota": "simulacion_local_aislada_de_incident_progress",
		"oleadas": {},
	}


static func cargar_estado_local(ruta: String = RUTA_PERSISTENCIA_LOCAL) -> Dictionary:
	if not FileAccess.file_exists(ruta):
		return crear_estado_vacio()
	var archivo: FileAccess = FileAccess.open(ruta, FileAccess.READ)
	if archivo == null:
		return crear_estado_vacio()
	var texto: String = archivo.get_as_text()
	archivo.close()
	var parsed: Variant = JSON.parse_string(texto)
	if not (parsed is Dictionary):
		return crear_estado_vacio()
	var dic: Dictionary = parsed as Dictionary
	if not (dic.get("oleadas", null) is Dictionary):
		dic["oleadas"] = {}
	dic["version"] = VERSION_ESQUEMA
	return dic


static func guardar_estado_local(estado: Dictionary, ruta: String = RUTA_PERSISTENCIA_LOCAL) -> bool:
	var archivo: FileAccess = FileAccess.open(ruta, FileAccess.WRITE)
	if archivo == null:
		return false
	archivo.store_string(JSON.stringify(estado, "\t"))
	archivo.close()
	return true


static func obtener_registro_oleada(estado: Dictionary, oleada_id: String) -> Dictionary:
	var mapa: Dictionary = estado.get("oleadas", {}) as Dictionary
	var raw: Variant = mapa.get(oleada_id, {})
	if raw is Dictionary:
		return {
			"checks_completados": clampi(int((raw as Dictionary).get("checks_completados", 0)), 0, 3),
			"tiempo_seg": maxf(0.0, float((raw as Dictionary).get("tiempo_seg", 0.0))),
			"reintentos": maxi(0, int((raw as Dictionary).get("reintentos", 0))),
			"puntaje_simulado": maxi(0, int((raw as Dictionary).get("puntaje_simulado", 0))),
			"actualizado_en": int((raw as Dictionary).get("actualizado_en", 0)),
		}
	return {
		"checks_completados": 0,
		"tiempo_seg": 0.0,
		"reintentos": 0,
		"puntaje_simulado": 0,
		"actualizado_en": 0,
	}


static func registrar_progreso_oleada(
	estado: Dictionary,
	oleada: Dictionary,
	checks_completados: int,
	tiempo_seg: float,
	reintentos: int
) -> Dictionary:
	var calculo: Dictionary = calcular_puntaje(oleada, checks_completados, tiempo_seg, reintentos)
	if not (estado.get("oleadas", null) is Dictionary):
		estado["oleadas"] = {}
	var mapa: Dictionary = estado["oleadas"] as Dictionary
	var oleada_id: String = str(oleada.get("id", ""))
	if not oleada_id.is_empty():
		mapa[oleada_id] = {
			"checks_completados": int(calculo["checks_completados"]),
			"tiempo_seg": float(calculo["tiempo_seg"]),
			"reintentos": int(calculo["reintentos"]),
			"puntaje_simulado": int(calculo["puntaje_total"]),
			"actualizado_en": int(Time.get_unix_time_from_system()),
		}
	return calculo
