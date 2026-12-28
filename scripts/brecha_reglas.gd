class_name BrechaReglas
extends RefCounted

# Motor táctico local 100% aislado de liga_telemetria.gd e incident_progress.

const MIN_INTEGRIDAD: int = 0
const MAX_INTEGRIDAD: int = 100
const MAX_RONDAS: int = 20

const ACCION_ATACAR: String = "atacar"
const ACCION_DEFENDER: String = "defender"
const ACCION_ESCANEAR: String = "escanear"

const DANO_BASE: int = 18
const BONO_ESCANEO: int = 8
const CURACION_PARCHE: int = 10
const REDUCCION_ESCUDO: float = 0.5

var ronda: int = 1
var jugador_integridad: int = MAX_INTEGRIDAD
var ia_integridad: int = MAX_INTEGRIDAD

var jugador_escudo: bool = false
var ia_escudo: bool = false

var jugador_escaneo_activo: bool = false
var ia_escaneo_activo: bool = false

var _ia_defendio_ultimo: bool = false
var terminado: bool = false
var ganador: String = "" # "", "jugador", "ia", "empate"
var historial: Array[String] = []


func _init() -> void:
	reiniciar()


func reiniciar() -> void:
	ronda = 1
	jugador_integridad = MAX_INTEGRIDAD
	ia_integridad = MAX_INTEGRIDAD
	jugador_escudo = false
	ia_escudo = false
	jugador_escaneo_activo = false
	ia_escaneo_activo = false
	_ia_defendio_ultimo = false
	terminado = false
	ganador = ""
	historial.clear()
	historial.append("[SISTEMA] Enlace táctico iniciado. Integridad simétrica: 100 / 100.")


static func normalizar_integridad(valor: int) -> int:
	return clampi(valor, MIN_INTEGRIDAD, MAX_INTEGRIDAD)


func siguiente_accion_ia() -> String:
	# IA determinista basada en estado actual y número de ronda.
	if ia_integridad <= 30 and not _ia_defendio_ultimo:
		return ACCION_DEFENDER
	if not ia_escaneo_activo and (ronda % 3 == 1):
		return ACCION_ESCANEAR
	return ACCION_ATACAR


static func etiqueta_accion(accion: String) -> String:
	match accion:
		ACCION_ATACAR:
			return "ATACAR"
		ACCION_DEFENDER:
			return "DEFENDER / PARCHEAR"
		ACCION_ESCANEAR:
			return "ESCANEAR"
		_:
			return accion.to_upper()


func ejecutar_turno(accion_jugador: String) -> Dictionary:
	if terminado:
		return obtener_estado()

	var act_jug: String = accion_jugador.strip_edges().to_lower()
	if act_jug != ACCION_ATACAR and act_jug != ACCION_DEFENDER and act_jug != ACCION_ESCANEAR:
		act_jug = ACCION_ATACAR

	var act_ia: String = siguiente_accion_ia()
	var eventos: Array[String] = []
	eventos.append("--- RONDA %02d ---" % ronda)

	# 1. Preparar defensas y escaneos primero para que el escudo proteja en el mismo turno.
	var jugador_preparo_escudo: bool = false
	var ia_preparo_escudo: bool = false

	if act_jug == ACCION_DEFENDER:
		var antes_j: int = jugador_integridad
		jugador_integridad = normalizar_integridad(jugador_integridad + CURACION_PARCHE)
		jugador_escudo = true
		jugador_preparo_escudo = true
		eventos.append("[TÚ] Parche aplicado (+%d integridad, escudo activo 50%%)." % (jugador_integridad - antes_j))
	elif act_jug == ACCION_ESCANEAR:
		jugador_escaneo_activo = true
		eventos.append("[TÚ] Escaneo completado: próximo ataque +%d daño. Intención IA expuesta." % BONO_ESCANEO)

	if act_ia == ACCION_DEFENDER:
		var antes_i: int = ia_integridad
		ia_integridad = normalizar_integridad(ia_integridad + CURACION_PARCHE)
		ia_escudo = true
		ia_preparo_escudo = true
		_ia_defendio_ultimo = true
		eventos.append("[IA] Contramedida de parche (+%d integridad, escudo activo 50%%)." % (ia_integridad - antes_i))
	else:
		_ia_defendio_ultimo = false
		if act_ia == ACCION_ESCANEAR:
			ia_escaneo_activo = true
			eventos.append("[IA] Sondeo táctico ejecutado (+%d daño en próximo ataque)." % BONO_ESCANEO)

	# 2. Resolver ataques simultáneos.
	var dano_a_ia: int = 0
	if act_jug == ACCION_ATACAR:
		var bruto_j: int = DANO_BASE + (BONO_ESCANEO if jugador_escaneo_activo else 0)
		jugador_escaneo_activo = false
		if ia_escudo:
			dano_a_ia = int(ceil(float(bruto_j) * REDUCCION_ESCUDO))
			ia_escudo = false
			eventos.append("[TÚ] Exploit lanzado: %d daño (%d mitigado por escudo IA)." % [dano_a_ia, bruto_j - dano_a_ia])
		else:
			dano_a_ia = bruto_j
			eventos.append("[TÚ] Exploit lanzado: %d daño directo al nodo rival." % dano_a_ia)
		ia_integridad = normalizar_integridad(ia_integridad - dano_a_ia)

	var dano_a_jug: int = 0
	if act_ia == ACCION_ATACAR:
		var bruto_i: int = DANO_BASE + (BONO_ESCANEO if ia_escaneo_activo else 0)
		ia_escaneo_activo = false
		if jugador_escudo:
			dano_a_jug = int(ceil(float(bruto_i) * REDUCCION_ESCUDO))
			jugador_escudo = false
			eventos.append("[IA] Intrusión ejecutada: %d daño (%d mitigado por tu escudo)." % [dano_a_jug, bruto_i - dano_a_jug])
		else:
			dano_a_jug = bruto_i
			eventos.append("[IA] Intrusión ejecutada: %d daño directo a tu nodo." % dano_a_jug)
		jugador_integridad = normalizar_integridad(jugador_integridad - dano_a_jug)

	# El escudo dura solo el turno en que se activa.
	if jugador_preparo_escudo:
		jugador_escudo = false
	if ia_preparo_escudo:
		ia_escudo = false

	# 3. Comprobar victoria / derrota / empate.
	if jugador_integridad <= 0 and ia_integridad <= 0:
		terminado = true
		ganador = "empate"
		eventos.append("[RESULTADO] Colapso mutuo. Empate táctico.")
	elif ia_integridad <= 0:
		terminado = true
		ganador = "jugador"
		eventos.append("[RESULTADO] VICTORIA. Nodo rival neutralizado.")
	elif jugador_integridad <= 0:
		terminado = true
		ganador = "ia"
		eventos.append("[RESULTADO] DERROTA. Integridad de tu nodo agotada.")
	elif ronda >= MAX_RONDAS:
		terminado = true
		if jugador_integridad > ia_integridad:
			ganador = "jugador"
			eventos.append("[RESULTADO] Límite de rondas. VICTORIA por integridad.")
		elif ia_integridad > jugador_integridad:
			ganador = "ia"
			eventos.append("[RESULTADO] Límite de rondas. DERROTA por integridad.")
		else:
			ganador = "empate"
			eventos.append("[RESULTADO] Límite de rondas. EMPATE exacto.")
	else:
		ronda += 1

	for linea: String in eventos:
		historial.append(linea)

	var estado: Dictionary = obtener_estado()
	estado["ultima_accion_jugador"] = act_jug
	estado["ultima_accion_ia"] = act_ia
	estado["dano_a_ia"] = dano_a_ia
	estado["dano_a_jugador"] = dano_a_jug
	estado["eventos_turno"] = eventos
	return estado


func obtener_estado() -> Dictionary:
	return {
		"ronda": ronda,
		"max_rondas": MAX_RONDAS,
		"jugador_integridad": jugador_integridad,
		"ia_integridad": ia_integridad,
		"jugador_escaneo_activo": jugador_escaneo_activo,
		"ia_escaneo_activo": ia_escaneo_activo,
		"siguiente_ia": siguiente_accion_ia() if jugador_escaneo_activo and not terminado else "",
		"terminado": terminado,
		"ganador": ganador,
		"historial": historial.duplicate(),
	}
