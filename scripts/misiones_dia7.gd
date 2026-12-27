extends RefCounted

# Lógica pura de seguimiento para el Día 7 (La verdad de Quimera — 20 pasos).
# Usuario: root | Grupos: root, auditor, sector7, operador, soporte.

const PASOS: Array[Dictionary] = [
	# Fase A — Acceso y reconocimiento en /root (Pasos 1–5)
	{
		"id": "d7_paso_1",
		"titulo": "Paso 1 — Confirma tu elevación final a root",
		"objetivo": "Ejecuta id para verificar tu identidad uid=0(root) y todos tus grupos activos.",
		"ruta": "Sesión actual",
		"comando": "id",
		"hallazgo": "Confirmado: uid=0(root) con acceso total a /root/ y todos los grupos del sistema.",
	},
	{
		"id": "d7_paso_2",
		"titulo": "Paso 2 — Lista todo el contenido de /root",
		"objetivo": "Usa ls -la /root para mostrar archivos normales y ocultos dentro del directorio maestro.",
		"ruta": "/root",
		"comando": "ls -la /root",
		"hallazgo": "Localizados .llave_maestra, manifiesto_quimera.b64, imagen_quimera.jpg, nucleo_q.bin y registros finales.",
	},
	{
		"id": "d7_paso_3",
		"titulo": "Paso 3 — Busca archivos binarios en /root",
		"objetivo": "Usa find /root -name \"*.bin\" para ubicar el binario principal de Q-PROJECT.",
		"ruta": "/root",
		"comando": "find /root -name \"*.bin\"",
		"hallazgo": "Binario maestro localizado en /root/nucleo_q.bin.",
	},
	{
		"id": "d7_paso_4",
		"titulo": "Paso 4 — Lee la nota oculta .llave_maestra",
		"objetivo": "Inspecciona /root/.llave_maestra con cat para conocer el mensaje dejado por pts/2.",
		"ruta": "/root/.llave_maestra",
		"comando": "cat /root/.llave_maestra",
		"hallazgo": "pts/2 dejó la puerta abierta a propósito para que soporte descubriera Q-PROJECT.",
	},
	{
		"id": "d7_paso_5",
		"titulo": "Paso 5 — Verifica procesos vigilantes activos",
		"objetivo": "Ejecuta ps aux | grep quimera para detectar si queda algún demonio vigilante del comité.",
		"ruta": "NODE-S7 (procesos)",
		"comando": "ps aux | grep quimera",
		"hallazgo": "Proceso vigilante activo: PID 7701 (/root/.demonio_quimera --watch).",
	},
	# Fase B — Neutralización y descifrado maestro (Pasos 6–10)
	{
		"id": "d7_paso_6",
		"titulo": "Paso 6 — Detén el proceso vigilante del comité",
		"objetivo": "Ejecuta kill -9 7701 para cerrar el demonio /root/.demonio_quimera --watch.",
		"ruta": "PID 7701",
		"comando": "kill -9 7701",
		"hallazgo": "Proceso vigilante (PID 7701) finalizado en memoria.",
	},
	{
		"id": "d7_paso_7",
		"titulo": "Paso 7 — Inspecciona el manifiesto cifrado",
		"objetivo": "Usa cat sobre /root/manifiesto_quimera.b64 para ver el bloque codificado original.",
		"ruta": "/root/manifiesto_quimera.b64",
		"comando": "cat /root/manifiesto_quimera.b64",
		"hallazgo": "Contenido codificado en Base64 listo para descifrar.",
	},
	{
		"id": "d7_paso_8",
		"titulo": "Paso 8 — Descifra la primera capa (Base64)",
		"objetivo": "Ejecuta base64 -d /root/manifiesto_quimera.b64 para retirar la capa exterior Base64.",
		"ruta": "/root/manifiesto_quimera.b64",
		"comando": "base64 -d /root/manifiesto_quimera.b64",
		"hallazgo": "Primera capa retirada; el texto aún está ofuscado con ROT13.",
	},
	{
		"id": "d7_paso_9",
		"titulo": "Paso 9 — Rompe la doble capa (Base64 + ROT13)",
		"objetivo": "Encadena cat, base64 -d y tr para descifrar por completo el manifiesto maestro de Quimera.",
		"ruta": "/root/manifiesto_quimera.b64",
		"comando": "cat /root/manifiesto_quimera.b64 | base64 -d | tr 'A-Za-z' 'N-ZA-Mn-za-m'",
		"hallazgo": "Verdad expuesta: Quimera (Q-PROJECT) es un sistema de vigilancia interno; 10.7.0.15 fue un señuelo.",
	},
	{
		"id": "d7_paso_10",
		"titulo": "Paso 10 — Guarda el manifiesto descifrado en tu bóveda",
		"objetivo": "Redirige con > el manifiesto descifrado hacia /home/operador/boveda_d6/manifiesto_quimera.txt.",
		"ruta": "/home/operador/boveda_d6/manifiesto_quimera.txt",
		"comando": "cat /root/manifiesto_quimera.b64 | base64 -d | tr 'A-Za-z' 'N-ZA-Mn-za-m' > /home/operador/boveda_d6/manifiesto_quimera.txt",
		"hallazgo": "Manifiesto descifrado resguardado en /home/operador/boveda_d6/manifiesto_quimera.txt.",
	},
	# Fase C — Forense cruzado y responsables (Pasos 11–16)
	{
		"id": "d7_paso_11",
		"titulo": "Paso 11 — Extrae metadatos EXIF de imagen_quimera.jpg",
		"objetivo": "Usa exiftool para leer Author, Comment y Create Date ocultos en la imagen maestra.",
		"ruta": "/root/imagen_quimera.jpg",
		"comando": "exiftool /root/imagen_quimera.jpg",
		"hallazgo": "Metadatos confirman autoría de d_castellanos — Comite_S7 (2026-11-02).",
	},
	{
		"id": "d7_paso_12",
		"titulo": "Paso 12 — Extrae cadenas legibles de nucleo_q.bin",
		"objetivo": "Usa strings /root/nucleo_q.bin para revelar etiquetas internas compiladas en el núcleo.",
		"ruta": "/root/nucleo_q.bin",
		"comando": "strings /root/nucleo_q.bin",
		"hallazgo": "Confirmado: Q_STAGE=FINAL, COMITE_ELYSYIUM_AUTORIZADO y 10.7.0.15=SEÑUELO_INTERNO.",
	},
	{
		"id": "d7_paso_13",
		"titulo": "Paso 13 — Lee el cierre de evidencia_final.log",
		"objetivo": "Usa tail -n 10 para revisar las últimas 10 líneas de la cronología de la semana.",
		"ruta": "/root/evidencia_final.log",
		"comando": "tail -n 10 /root/evidencia_final.log",
		"hallazgo": "Cronología unificada del Día 1 al Día 7 confirmando la autoría interna.",
	},
	{
		"id": "d7_paso_14",
		"titulo": "Paso 14 — Extrae usuario y acción de firmas_comite.csv",
		"objetivo": "Usa cut -d',' -f1,4 sobre /root/firmas_comite.csv para aislar responsables y órdenes.",
		"ruta": "/root/firmas_comite.csv",
		"comando": "cut -d',' -f1,4 /root/firmas_comite.csv",
		"hallazgo": "d_castellanos firmó AUTORIZACION_QPROJECT, ACTIVACION_SENUELO y DESPLIEGUE_LIMPIADOR_D6.",
	},
	{
		"id": "d7_paso_15",
		"titulo": "Paso 15 — Limpia duplicados en auditoria_v2.log",
		"objetivo": "Encadena cat, sort y uniq para obtener las líneas únicas del registro v2.",
		"ruta": "/root/auditoria_v2.log",
		"comando": "cat /root/auditoria_v2.log | sort | uniq",
		"hallazgo": "Registro v2 deduplicado: qproject_visibility figura como EXPUESTA_EN_ROOT.",
	},
	{
		"id": "d7_paso_16",
		"titulo": "Paso 16 — Compara auditoria_v1.log y auditoria_v2.log",
		"objetivo": "Ejecuta diff entre ambos registros para detectar la alteración final del estado.",
		"ruta": "/root/",
		"comando": "diff /root/auditoria_v1.log /root/auditoria_v2.log",
		"hallazgo": "Visibilidad pasó de RESTRINGIDA a EXPUESTA_EN_ROOT y export_blocked de TRUE a FALSE.",
	},
	# Fase D — Sellado y cierre del expediente (Pasos 17–20)
	{
		"id": "d7_paso_17",
		"titulo": "Paso 17 — Anexa las cadenas de nucleo_q.bin al manifiesto",
		"objetivo": "Usa >> para agregar las cadenas forenses al final de manifiesto_quimera.txt sin sobrescribirlo.",
		"ruta": "/home/operador/boveda_d6/manifiesto_quimera.txt",
		"comando": "strings /root/nucleo_q.bin >> /home/operador/boveda_d6/manifiesto_quimera.txt",
		"hallazgo": "Pruebas binarias anexadas correctamente al expediente maestro.",
	},
	{
		"id": "d7_paso_18",
		"titulo": "Paso 18 — Sella el expediente con SHA-256",
		"objetivo": "Calcula el hash sha256sum del manifiesto final para garantizar su integridad antes de publicarlo.",
		"ruta": "/home/operador/boveda_d6/manifiesto_quimera.txt",
		"comando": "sha256sum /home/operador/boveda_d6/manifiesto_quimera.txt",
		"hallazgo": "Hash SHA-256 registrado: expediente maestro sellado y verificable.",
	},
	{
		"id": "d7_paso_19",
		"titulo": "Paso 19 — Protege el manifiesto en solo lectura (400)",
		"objetivo": "Aplica chmod 400 para restringir manifiesto_quimera.txt a solo lectura para root (-r--------).",
		"ruta": "/home/operador/boveda_d6/manifiesto_quimera.txt",
		"comando": "chmod 400 /home/operador/boveda_d6/manifiesto_quimera.txt",
		"hallazgo": "Permisos fijados en -r-------- (solo lectura para root).",
	},
	{
		"id": "d7_paso_20",
		"titulo": "Paso 20 — Confirma tu expediente maestro en boveda_d6",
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
	"d7_paso_15": false,
	"d7_paso_16": false,
	"d7_paso_17": false,
	"d7_paso_18": false,
	"d7_paso_19": false,
	"d7_paso_20": false,
}

var _msg_enviados: Dictionary = {
	"p4": false,
	"p6": false,
	"p9": false,
	"p12": false,
	"p18": false,
}


func reiniciar() -> void:
	for p: Dictionary in PASOS:
		estado[str(p["id"])] = false
	for k: String in _msg_enviados.keys():
		_msg_enviados[k] = false


func completar_todos() -> void:
	for p: Dictionary in PASOS:
		estado[str(p["id"])] = true


func contar_completados() -> int:
	var total: int = 0
	for p: Dictionary in PASOS:
		if bool(estado.get(str(p["id"]), false)):
			total += 1
	return total


func esta_completo() -> bool:
	return contar_completados() == PASOS.size()


func obtener_resumen() -> Dictionary:
	return {
		"completados": contar_completados(),
		"total": PASOS.size(),
		"pasos": estado.duplicate(),
		"completo": esta_completo(),
	}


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
		var en_root: bool = cwd_actual == "/root"
		var en_boveda: bool = cwd_actual == RUTA_BOVEDA

		# Paso 1: id
		if ok_cmd and cmd == "id" and not bool(estado["d7_paso_1"]):
			if out_cmd.contains("root"):
				estado["d7_paso_1"] = true
				cambio = true

		# Paso 2: ls -la /root
		if ok_cmd and cmd == "ls" and not bool(estado["d7_paso_2"]):
			var tiene_la: bool = false
			for i: int in range(1, tokens.size()):
				var tok: String = str(tokens[i])
				if tok.begins_with("-") and (tok.contains("l") or tok.contains("a")):
					tiene_la = true
					break
			var apunta_root: bool = sb.contains("/root") or (en_root and not sb.contains(" /"))
			if tiene_la and apunta_root:
				estado["d7_paso_2"] = true
				cambio = true

		# Paso 3: find /root -name "*.bin"
		if ok_cmd and cmd == "find" and not bool(estado["d7_paso_3"]):
			if sb.contains("*.bin") and (sb.contains("/root") or en_root) and out_cmd.contains("nucleo_q.bin"):
				estado["d7_paso_3"] = true
				cambio = true

		# Paso 4: cat /root/.llave_maestra
		if ok_cmd and cmd == "cat" and not s.contains("|") and not s.contains(">") and not bool(estado["d7_paso_4"]):
			if sb.contains("/root/.llave_maestra") or (en_root and sb.contains(".llave_maestra")):
				estado["d7_paso_4"] = true
				cambio = true
				if not bool(_msg_enviados["p4"]):
					_msg_enviados["p4"] = true
					delta_amenaza += 1
					mensajes_hacker.append({
						"tipo": "pts",
						"texto": "[pts/2] Al fin eres root. Ya no te estoy frenando; abre el manifiesto y mira quién era el verdadero intruso.",
					})

		# Paso 5: ps aux | grep quimera
		if ok_cmd and sb.contains("ps") and sb.contains("grep") and sb.contains("quimera") and not bool(estado["d7_paso_5"]):
			if out_cmd.contains("7701") or out_cmd.contains("demonio_quimera"):
				estado["d7_paso_5"] = true
				cambio = true

		# Paso 6: kill -9 7701
		if ok_cmd and cmd == "kill" and sb.contains("7701") and not bool(estado["d7_paso_6"]):
			estado["d7_paso_6"] = true
			cambio = true
			if not bool(_msg_enviados["p6"]):
				_msg_enviados["p6"] = true
				delta_amenaza += 2
				delta_integridad -= 1
				mensajes_hacker.append({
					"tipo": "critico",
					"texto": "[ALERTA] Vigilante finalizado — 'Bien hecho. Nos quitaste los ojos de encima por unos minutos.'",
				})

		# Paso 7: cat /root/manifiesto_quimera.b64 (sin pipe ni redirección)
		if ok_cmd and cmd == "cat" and not s.contains("|") and not s.contains(">") and not bool(estado["d7_paso_7"]):
			if sb.contains("/root/manifiesto_quimera.b64") or (en_root and sb.contains("manifiesto_quimera.b64")):
				estado["d7_paso_7"] = true
				cambio = true

		# Paso 8: base64 -d /root/manifiesto_quimera.b64 (sin tr ni redirección)
		if ok_cmd and sb.contains("base64") and sb.contains("-d") and sb.contains("manifiesto_quimera.b64") and not sb.contains("tr ") and not s.contains(">") and not bool(estado["d7_paso_8"]):
			estado["d7_paso_8"] = true
			cambio = true

		# Paso 9: Base64 + ROT13 (sin redirección)
		if ok_cmd and sb.contains("base64") and sb.contains("-d") and (sb.contains("tr ") or sb.contains("rot13")) and sb.contains("manifiesto_quimera.b64") and not s.contains(">") and not bool(estado["d7_paso_9"]):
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

		# Paso 11: exiftool /root/imagen_quimera.jpg
		if ok_cmd and cmd == "exiftool" and not bool(estado["d7_paso_11"]):
			if sb.contains("imagen_quimera.jpg"):
				estado["d7_paso_11"] = true
				cambio = true

		# Paso 12: strings /root/nucleo_q.bin (sin redirección)
		if ok_cmd and cmd == "strings" and not s.contains(">") and not bool(estado["d7_paso_12"]):
			if sb.contains("nucleo_q.bin") and out_cmd.contains("Q_STAGE=FINAL"):
				estado["d7_paso_12"] = true
				cambio = true
				if not bool(_msg_enviados["p12"]):
					_msg_enviados["p12"] = true
					delta_amenaza += 2
					delta_integridad -= 1
					mensajes_hacker.append({
						"tipo": "pts",
						"texto": "[pts/2] ¿10.7.0.15 era solo un señuelo? Siempre lo fue. Bienvenido al comité real.",
					})

		# Paso 13: tail -n 10 /root/evidencia_final.log
		if ok_cmd and cmd == "tail" and not bool(estado["d7_paso_13"]):
			if sb.contains("evidencia_final.log"):
				estado["d7_paso_13"] = true
				cambio = true

		# Paso 14: cut -d',' -f1,4 /root/firmas_comite.csv
		if ok_cmd and sb.contains("cut") and sb.contains("firmas_comite.csv") and not bool(estado["d7_paso_14"]):
			if sb.contains("-f1,4") or sb.contains("-f 1,4"):
				estado["d7_paso_14"] = true
				cambio = true

		# Paso 15: cat /root/auditoria_v2.log | sort | uniq
		if ok_cmd and sb.contains("auditoria_v2.log") and sb.contains("sort") and sb.contains("uniq") and not bool(estado["d7_paso_15"]):
			estado["d7_paso_15"] = true
			cambio = true

		# Paso 16: diff /root/auditoria_v1.log /root/auditoria_v2.log
		if ok_cmd and cmd == "diff" and not bool(estado["d7_paso_16"]):
			if sb.contains("auditoria_v1.log") and sb.contains("auditoria_v2.log"):
				estado["d7_paso_16"] = true
				cambio = true

		# Paso 18: sha256sum /home/operador/boveda_d6/manifiesto_quimera.txt
		if ok_cmd and cmd == "sha256sum" and not bool(estado["d7_paso_18"]):
			var apunta_manif_sha: bool = sb.contains(RUTA_MANIFIESTO_BOVEDA) or (en_boveda and sb.contains("manifiesto_quimera.txt"))
			if apunta_manif_sha and bool(estado["d7_paso_17"]):
				estado["d7_paso_18"] = true
				cambio = true
				if not bool(_msg_enviados["p18"]):
					_msg_enviados["p18"] = true
					delta_amenaza -= 6
					delta_integridad += 3
					mensajes_hacker.append({
						"tipo": "pts",
						"texto": "[pts/2] Hash registrado. Mi parte termina aquí, operador. Nos vemos fuera de Elysium.",
					})

		# Paso 19: chmod 400 /home/operador/boveda_d6/manifiesto_quimera.txt
		if ok_cmd and cmd == "chmod" and sb.contains("400") and not bool(estado["d7_paso_19"]):
			var apunta_manif_ch: bool = sb.contains(RUTA_MANIFIESTO_BOVEDA) or (en_boveda and sb.contains("manifiesto_quimera.txt"))
			var es_400: bool = true
			if nodos.has(RUTA_MANIFIESTO_BOVEDA):
				es_400 = str((nodos[RUTA_MANIFIESTO_BOVEDA] as Dictionary).get("permisos", "")) == "-r--------"
			if apunta_manif_ch and es_400:
				estado["d7_paso_19"] = true
				cambio = true

		# Paso 20: ls -la /home/operador/boveda_d6
		if ok_cmd and cmd == "ls" and not bool(estado["d7_paso_20"]):
			var tiene_la20: bool = false
			for i20: int in range(1, tokens.size()):
				var tok20: String = str(tokens[i20])
				if tok20.begins_with("-") and (tok20.contains("l") or tok20.contains("a")):
					tiene_la20 = true
					break
			var apunta_bov20: bool = sb.contains(RUTA_BOVEDA) or (en_boveda and not sb.contains(" /"))
			if tiene_la20 and apunta_bov20 and bool(estado["d7_paso_19"]):
				estado["d7_paso_20"] = true
				cambio = true

	# Paso 10 & Paso 17: verificar escritura y anexo en /home/operador/boveda_d6/manifiesto_quimera.txt
	if ok_cmd and nodos.has(RUTA_MANIFIESTO_BOVEDA):
		var nodo_m: Dictionary = nodos[RUTA_MANIFIESTO_BOVEDA] as Dictionary
		var cont_m: String = str(nodo_m.get("contenido", ""))
		if str(nodo_m.get("tipo", "")) == "file" and not cont_m.strip_edges().is_empty():
			if not bool(estado["d7_paso_10"]) and linea.contains(">") and not linea.contains(">>"):
				if cont_m.to_upper().contains("PROYECTO QUIMERA"):
					estado["d7_paso_10"] = true
					cambio = true
			if bool(estado["d7_paso_10"]) and not bool(estado["d7_paso_17"]) and linea.contains(">>"):
				if cont_m.to_upper().contains("PROYECTO QUIMERA") and cont_m.contains("Q_STAGE=FINAL"):
					estado["d7_paso_17"] = true
					cambio = true

	return {
		"cambio": cambio,
		"mensajes_hacker": mensajes_hacker,
		"delta_integridad": delta_integridad,
		"delta_amenaza": delta_amenaza,
	}


func _dividir_subcomandos(linea: String) -> Array[String]:
	var salida: Array[String] = []
	for bloque_and: String in linea.split("&&", false):
		for bloque_pc: String in bloque_and.split(";", false):
			var limpio: String = bloque_pc.strip_edges()
			if not limpio.is_empty():
				salida.append(limpio)
	return salida
