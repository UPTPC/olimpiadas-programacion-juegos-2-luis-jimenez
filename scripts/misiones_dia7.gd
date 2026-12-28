extends "res://scripts/mision_dia_base.gd"

# Lógica pura de seguimiento para el Día 7 (La verdad de Quimera — 14 pasos).
# Usuario: root | Grupos: root, auditor, sector7, operador, soporte.

const PASOS: Array[Dictionary] = [
	# Fase A — Acceso y neutralización en /root (Pasos 1–4)
	{
		"id": "d7_paso_1",
		"titulo": "Paso 1 — Lista todo el contenido de /root",
		"objetivo": "Usa ls -la /root para mostrar archivos normales y ocultos dentro del directorio maestro.",
		"ruta": "/root",
		"comando": "ls -la /root",
		"hallazgo": "Localizados .llave_maestra, manifiesto_quimera.b64, imagen_quimera.jpg, nucleo_q.bin y firmas_comite.csv.",
	},
	{
		"id": "d7_paso_2",
		"titulo": "Paso 2 — Lee la nota oculta .llave_maestra",
		"objetivo": "Inspecciona /root/.llave_maestra con cat para conocer el mensaje dejado por pts/2.",
		"ruta": "/root/.llave_maestra",
		"comando": "cat /root/.llave_maestra",
		"hallazgo": "pts/2 dejó la puerta abierta a propósito para que soporte descubriera Q-PROJECT.",
	},
	{
		"id": "d7_paso_3",
		"titulo": "Paso 3 — Verifica procesos vigilantes activos",
		"objetivo": "Ejecuta ps aux | grep quimera para detectar si queda algún demonio vigilante del comité.",
		"ruta": "NODE-S7 (procesos)",
		"comando": "ps aux | grep quimera",
		"hallazgo": "Proceso vigilante activo: PID 7701 (/root/.demonio_quimera --watch).",
	},
	{
		"id": "d7_paso_4",
		"titulo": "Paso 4 — Detén el proceso vigilante del comité",
		"objetivo": "Ejecuta kill -9 7701 (-9 envía SIGKILL: cierre forzado inmediato por PID) para detener /root/.demonio_quimera --watch.",
		"ruta": "PID 7701",
		"comando": "kill -9 7701",
		"hallazgo": "Proceso vigilante (PID 7701) finalizado en memoria.",
	},
	# Fase B — Forense cruzado y responsables (Pasos 5–8)
	{
		"id": "d7_paso_5",
		"titulo": "Paso 5 — Extrae metadatos EXIF de imagen_quimera.jpg",
		"objetivo": "Usa exiftool para leer Author, Comment y Create Date ocultos en la imagen maestra.",
		"ruta": "/root/imagen_quimera.jpg",
		"comando": "exiftool /root/imagen_quimera.jpg",
		"hallazgo": "Metadatos confirman autoría de d_castellanos — Comite_S7 (2026-11-02).",
	},
	{
		"id": "d7_paso_6",
		"titulo": "Paso 6 — Extrae cadenas legibles de nucleo_q.bin",
		"objetivo": "Usa strings /root/nucleo_q.bin para revelar etiquetas internas compiladas en el núcleo.",
		"ruta": "/root/nucleo_q.bin",
		"comando": "strings /root/nucleo_q.bin",
		"hallazgo": "Confirmado: Q_STAGE=FINAL, COMITE_ELYSIUM_AUTORIZADO y 10.7.0.15=SEÑUELO_INTERNO.",
	},
	{
		"id": "d7_paso_7",
		"titulo": "Paso 7 — Extrae usuario y acción de firmas_comite.csv",
		"objetivo": "Usa cut -d',' -f1,4 sobre /root/firmas_comite.csv para aislar responsables y órdenes.",
		"ruta": "/root/firmas_comite.csv",
		"comando": "cut -d',' -f1,4 /root/firmas_comite.csv",
		"hallazgo": "d_castellanos firmó AUTORIZACION_QPROJECT, ACTIVACION_SENUELO y DESPLIEGUE_LIMPIADOR_D6.",
	},
	{
		"id": "d7_paso_8",
		"titulo": "Paso 8 — Compara auditoria_v1.log y auditoria_v2.log",
		"objetivo": "Ejecuta diff entre ambos registros para detectar la alteración final del estado.",
		"ruta": "/root/",
		"comando": "diff /root/auditoria_v1.log /root/auditoria_v2.log",
		"hallazgo": "Visibilidad pasó de RESTRINGIDA a EXPUESTA_EN_ROOT y export_blocked de TRUE a FALSE.",
	},
	# Fase C — Clímax: la verdad de Quimera (Pasos 9–10)
	{
		"id": "d7_paso_9",
		"titulo": "Paso 9 — Revela el manifiesto maestro (Base64 + ROT13)",
		"objetivo": "Encadena cat, base64 -d y tr ROT13 sobre /root/manifiesto_quimera.b64 para retirar ambas capas de ofuscación.",
		"ruta": "/root/manifiesto_quimera.b64",
		"comando": "cat /root/manifiesto_quimera.b64 | base64 -d | tr 'A-Za-z' 'N-ZA-Mn-za-m'",
		"hallazgo": "Verdad expuesta: Quimera (Q-PROJECT) es un programa de reescritura de conciencia y poda de recuerdos; 10.7.0.15 fue un señuelo.",
	},
	{
		"id": "d7_paso_10",
		"titulo": "Paso 10 — Guarda el manifiesto decodificado en tu bóveda",
		"objetivo": "Redirige con > el manifiesto decodificado y revertido hacia /home/operador/boveda_d6/manifiesto_quimera.txt.",
		"ruta": "/home/operador/boveda_d6/manifiesto_quimera.txt",
		"comando": "cat /root/manifiesto_quimera.b64 | base64 -d | tr 'A-Za-z' 'N-ZA-Mn-za-m' > /home/operador/boveda_d6/manifiesto_quimera.txt",
		"hallazgo": "Manifiesto decodificado resguardado en /home/operador/boveda_d6/manifiesto_quimera.txt.",
	},
	# Fase D — Sellado y cierre del expediente (Pasos 11–14)
	{
		"id": "d7_paso_11",
		"titulo": "Paso 11 — Anexa las cadenas de nucleo_q.bin al manifiesto",
		"objetivo": "Usa >> para agregar las cadenas forenses al final de manifiesto_quimera.txt sin sobrescribirlo.",
		"ruta": "/home/operador/boveda_d6/manifiesto_quimera.txt",
		"comando": "strings /root/nucleo_q.bin >> /home/operador/boveda_d6/manifiesto_quimera.txt",
		"hallazgo": "Pruebas binarias anexadas correctamente al expediente maestro.",
	},
	{
		"id": "d7_paso_12",
		"titulo": "Paso 12 — Sella el expediente con SHA-256",
		"objetivo": "Calcula el hash sha256sum del manifiesto final para garantizar su integridad antes de publicarlo.",
		"ruta": "/home/operador/boveda_d6/manifiesto_quimera.txt",
		"comando": "sha256sum /home/operador/boveda_d6/manifiesto_quimera.txt",
		"hallazgo": "Hash SHA-256 registrado: expediente maestro sellado y verificable.",
	},
	{
		"id": "d7_paso_13",
		"titulo": "Paso 13 — Protege el manifiesto en solo lectura (400)",
		"objetivo": "Aplica chmod 400 (4 = solo lectura para el dueño, 00 = nadie más) para dejar manifiesto_quimera.txt en -r--------.",
		"ruta": "/home/operador/boveda_d6/manifiesto_quimera.txt",
		"comando": "chmod 400 /home/operador/boveda_d6/manifiesto_quimera.txt",
		"hallazgo": "Permisos fijados en -r-------- (solo lectura para el dueño).",
	},
	{
		"id": "d7_paso_14",
		"titulo": "Paso 14 — Confirma tu expediente maestro en boveda_d6",
		"objetivo": "Ejecuta ls -la /home/operador/boveda_d6 para verificar contenido y permisos finales.",
		"ruta": "/home/operador/boveda_d6",
		"comando": "ls -la /home/operador/boveda_d6",
		"hallazgo": "Expediente maestro verificado y listo para cerrar la investigación de Proyecto Quimera.",
	},
]

const RUTA_BOVEDA: String = "/home/operador/boveda_d6"
const RUTA_MANIFIESTO_BOVEDA: String = "/home/operador/boveda_d6/manifiesto_quimera.txt"
const INTEGRIDAD_INICIAL: int = 72
const AMENAZA_INICIAL: int = 65

var estado: Dictionary = {
	"d7_paso_1": false,
	"d7_paso_2": false,
	"d7_paso_3": false,
	"d7_paso_4": false,
	"d7_paso_5": false,
	"d7_paso_6": false,
	"d7_paso_7": false,
	"d7_paso_8": false,
	"d7_paso_9": false,
	"d7_paso_10": false,
	"d7_paso_11": false,
	"d7_paso_12": false,
	"d7_paso_13": false,
	"d7_paso_14": false,
}

var _msg_enviados: Dictionary = {
	"p2": false,
	"p4": false,
	"p6": false,
	"p7": false,
	"p9": false,
	"p12": false,
}


func _etapas_pipe(sub: String) -> Array[PackedStringArray]:
	var etapas: Array[PackedStringArray] = []
	for parte: String in sub.split("|", false):
		var toks: PackedStringArray = parte.strip_edges().split(" ", false)
		if not toks.is_empty():
			etapas.append(toks)
	return etapas


func _etapa_tiene_cmd(etapas: Array[PackedStringArray], nombre: String) -> bool:
	for toks: PackedStringArray in etapas:
		if str(toks[0]).to_lower() == nombre:
			return true
	return false


func _etapa_base64_decode(etapas: Array[PackedStringArray]) -> bool:
	for toks: PackedStringArray in etapas:
		if str(toks[0]).to_lower() == "base64":
			for i: int in range(1, toks.size()):
				var flag: String = str(toks[i]).to_lower()
				if flag == "-d" or flag == "--decode":
					return true
	return false


func evaluar_comando(linea_raw: String, resultado: Dictionary, cwd_actual: String, shell: Object = null) -> Dictionary:
	var cambio: bool = false
	var mensajes_hacker: Array[Dictionary] = []
	var delta_integridad: int = 0
	var delta_amenaza: int = 0
	var ok_cmd: bool = bool(resultado.get("ok", false))
	var out_cmd: String = str(resultado.get("stdout", ""))
	var linea: String = linea_raw.strip_edges()

	var nodos: Dictionary = {}
	if shell != null:
		var nodos_raw: Variant = shell.get("_nodos")
		if nodos_raw is Dictionary:
			nodos = nodos_raw as Dictionary

	var subcomandos: Array[String] = _dividir_subcomandos(linea)
	for sub: String in subcomandos:
		var s: String = sub.strip_edges()
		var sb: String = s.to_lower()
		var tokens: PackedStringArray = s.split(" ", false)
		if tokens.is_empty():
			continue
		var cmd: String = str(tokens[0]).to_lower()
		var etapas: Array[PackedStringArray] = _etapas_pipe(s)
		var primer_cmd: String = str(etapas[0][0]).to_lower() if not etapas.is_empty() else ""
		var en_root: bool = cwd_actual == "/root"
		var en_boveda: bool = cwd_actual == RUTA_BOVEDA

		# Paso 1: ls -la /root
		if ok_cmd and cmd == "ls" and not bool(estado["d7_paso_1"]):
			var tiene_la: bool = false
			for i: int in range(1, tokens.size()):
				var tok: String = str(tokens[i])
				if tok.begins_with("-") and (tok.contains("l") or tok.contains("a")):
					tiene_la = true
					break
			var apunta_root: bool = sb.contains("/root") or (en_root and not sb.contains(" /"))
			if tiene_la and apunta_root:
				estado["d7_paso_1"] = true
				cambio = true

		# Paso 2: cat /root/.llave_maestra
		if ok_cmd and cmd == "cat" and not s.contains("|") and not s.contains(">") and not bool(estado["d7_paso_2"]):
			if sb.contains("/root/.llave_maestra") or (en_root and sb.contains(".llave_maestra")):
				estado["d7_paso_2"] = true
				cambio = true
				if not bool(_msg_enviados["p2"]):
					_msg_enviados["p2"] = true
					delta_amenaza += 1
					mensajes_hacker.append({
						"tipo": "pts",
						"texto": "[pts/2] Al fin eres root. Ya no te estoy frenando; sigue el rastro y abre el manifiesto.",
					})

		# Paso 3: ps aux | grep quimera (cerrado contra bypass con echo)
		if ok_cmd and primer_cmd == "ps" and _etapa_tiene_cmd(etapas, "grep") and sb.contains("quimera") and not bool(estado["d7_paso_3"]):
			if out_cmd.contains("7701") or out_cmd.contains("demonio_quimera"):
				estado["d7_paso_3"] = true
				cambio = true

		# Paso 4: kill -9 7701
		if ok_cmd and cmd == "kill" and sb.contains("7701") and not bool(estado["d7_paso_4"]):
			estado["d7_paso_4"] = true
			cambio = true
			if not bool(_msg_enviados["p4"]):
				_msg_enviados["p4"] = true
				delta_amenaza += 2
				delta_integridad -= 1
				mensajes_hacker.append({
					"tipo": "critico",
					"texto": "[ALERTA] Vigilante finalizado — 'Bien hecho. Nos quitaste los ojos de encima por unos minutos.'",
				})

		# Paso 5: exiftool /root/imagen_quimera.jpg
		if ok_cmd and cmd == "exiftool" and not bool(estado["d7_paso_5"]):
			if sb.contains("imagen_quimera.jpg"):
				estado["d7_paso_5"] = true
				cambio = true

		# Paso 6: strings /root/nucleo_q.bin (sin redirección)
		if ok_cmd and cmd == "strings" and not s.contains(">") and not bool(estado["d7_paso_6"]):
			if sb.contains("nucleo_q.bin") and out_cmd.contains("Q_STAGE=FINAL"):
				estado["d7_paso_6"] = true
				cambio = true
				if not bool(_msg_enviados["p6"]):
					_msg_enviados["p6"] = true
					delta_amenaza += 2
					delta_integridad -= 1
					mensajes_hacker.append({
						"tipo": "pts",
						"texto": "[pts/2] ¿10.7.0.15 era solo un señuelo? Siempre lo fue. Bienvenido al comité real.",
					})

		# Paso 7: cut -d',' -f1,4 /root/firmas_comite.csv (cerrado contra bypass con echo)
		var usa_cut_real: bool = primer_cmd != "echo" and _etapa_tiene_cmd(etapas, "cut")
		if ok_cmd and usa_cut_real and sb.contains("firmas_comite.csv") and not bool(estado["d7_paso_7"]):
			if sb.contains("-f1,4") or sb.contains("-f 1,4"):
				estado["d7_paso_7"] = true
				cambio = true
				if not bool(_msg_enviados["p7"]):
					_msg_enviados["p7"] = true
					mensajes_hacker.append({
						"tipo": "pts",
						"texto": "[pts/2] d_castellanos... ya tienes el nombre y la firma. Ahora abre el manifiesto maestro.",
					})

		# Paso 8: diff /root/auditoria_v1.log /root/auditoria_v2.log
		if ok_cmd and cmd == "diff" and not bool(estado["d7_paso_8"]):
			if sb.contains("auditoria_v1.log") and sb.contains("auditoria_v2.log"):
				estado["d7_paso_8"] = true
				cambio = true

		# Paso 9 (Clímax): Base64 + ROT13 sobre manifiesto_quimera.b64 (sin redirección, sin echo)
		var usa_b64_dec_real: bool = primer_cmd != "echo" and _etapa_base64_decode(etapas)
		var usa_rot13_real: bool = _etapa_tiene_cmd(etapas, "tr") or _etapa_tiene_cmd(etapas, "rot13")
		if ok_cmd and usa_b64_dec_real and usa_rot13_real and sb.contains("manifiesto_quimera.b64") and not s.contains(">") and not bool(estado["d7_paso_9"]):
			if out_cmd.to_upper().contains("PROYECTO QUIMERA"):
				estado["d7_paso_9"] = true
				cambio = true
				if not bool(_msg_enviados["p9"]):
					_msg_enviados["p9"] = true
					delta_amenaza += 3
					delta_integridad -= 2
					mensajes_hacker.append({
						"tipo": "critico",
						"texto": "[ALERTA] MANIFIESTO QUIMERA EXPUESTO — 'Ahora sabes la verdad. Sella la prueba antes de que corten la red.'",
						"alerta_audio": true,
					})

		# Paso 10: Guardar manifiesto decodificado con > (sin bypass con echo)
		if ok_cmd and not bool(estado["d7_paso_10"]) and usa_b64_dec_real and usa_rot13_real and sb.contains("manifiesto_quimera.b64") and s.contains(">") and not s.contains(">>"):
			if nodos.has(RUTA_MANIFIESTO_BOVEDA):
				var nodo_m10: Dictionary = nodos[RUTA_MANIFIESTO_BOVEDA] as Dictionary
				var cont_m10: String = str(nodo_m10.get("contenido", ""))
				if str(nodo_m10.get("tipo", "")) == "file" and cont_m10.to_upper().contains("PROYECTO QUIMERA"):
					estado["d7_paso_10"] = true
					cambio = true

		# Paso 11: Anexar cadenas de nucleo_q.bin con >> (sin bypass con echo)
		if ok_cmd and bool(estado["d7_paso_10"]) and not bool(estado["d7_paso_11"]) and cmd == "strings" and sb.contains("nucleo_q.bin") and s.contains(">>"):
			if nodos.has(RUTA_MANIFIESTO_BOVEDA):
				var nodo_m11: Dictionary = nodos[RUTA_MANIFIESTO_BOVEDA] as Dictionary
				var cont_m11: String = str(nodo_m11.get("contenido", ""))
				if str(nodo_m11.get("tipo", "")) == "file" and cont_m11.to_upper().contains("PROYECTO QUIMERA") and cont_m11.contains("Q_STAGE=FINAL"):
					estado["d7_paso_11"] = true
					cambio = true

		# Paso 12: sha256sum /home/operador/boveda_d6/manifiesto_quimera.txt
		if ok_cmd and cmd == "sha256sum" and not bool(estado["d7_paso_12"]):
			var apunta_manif_sha: bool = sb.contains(RUTA_MANIFIESTO_BOVEDA) or (en_boveda and sb.contains("manifiesto_quimera.txt"))
			if apunta_manif_sha and bool(estado["d7_paso_11"]):
				estado["d7_paso_12"] = true
				cambio = true
				if not bool(_msg_enviados["p12"]):
					_msg_enviados["p12"] = true
					delta_amenaza -= 6
					delta_integridad += 3
					mensajes_hacker.append({
						"tipo": "pts",
						"texto": "[pts/2] Hash registrado. Mi parte termina aquí, operador. Nos vemos fuera de Elysium.",
					})

		# Paso 13: chmod 400 (o equivalente simbólico u=r,go=) /home/operador/boveda_d6/manifiesto_quimera.txt
		if ok_cmd and cmd == "chmod" and not bool(estado["d7_paso_13"]):
			var apunta_manif_ch: bool = sb.contains(RUTA_MANIFIESTO_BOVEDA) or (en_boveda and sb.contains("manifiesto_quimera.txt"))
			var es_400: bool = false
			if shell != null and shell.has_method("obtener_nodo"):
				var n_m13: Dictionary = shell.call("obtener_nodo", RUTA_MANIFIESTO_BOVEDA) as Dictionary
				if not n_m13.is_empty():
					es_400 = str(n_m13.get("permisos", "")) == "-r--------"
			elif nodos.has(RUTA_MANIFIESTO_BOVEDA):
				es_400 = str((nodos[RUTA_MANIFIESTO_BOVEDA] as Dictionary).get("permisos", "")) == "-r--------"
			if apunta_manif_ch and es_400:
				estado["d7_paso_13"] = true
				cambio = true

		# Paso 14: ls -la /home/operador/boveda_d6
		if ok_cmd and cmd == "ls" and not bool(estado["d7_paso_14"]):
			var tiene_la14: bool = false
			for i14: int in range(1, tokens.size()):
				var tok14: String = str(tokens[i14])
				if tok14.begins_with("-") and (tok14.contains("l") or tok14.contains("a")):
					tiene_la14 = true
					break
			var apunta_bov14: bool = sb.contains(RUTA_BOVEDA) or (en_boveda and not sb.contains(" /"))
			if tiene_la14 and apunta_bov14 and bool(estado["d7_paso_13"]):
				estado["d7_paso_14"] = true
				cambio = true

	return {
		"cambio": cambio,
		"mensajes_hacker": mensajes_hacker,
		"delta_integridad": delta_integridad,
		"delta_amenaza": delta_amenaza,
	}
