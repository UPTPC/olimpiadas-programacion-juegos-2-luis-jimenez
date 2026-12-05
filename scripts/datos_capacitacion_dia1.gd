class_name DatosCapacitacionDia1

const VENTANA_ACTIVA_DIA1: int = 3
const ORDEN_ARCHIVOS_DIA1: Array[String] = [
	"estado_impresoras.log",
	"chequeo_red.log",
	"muestra_codificada.ctf",
	"auditoria_puertos.ctf",
	"credencial_practica.jpg"
]

const ARCHIVOS_PRACTICA: Dictionary = {
	"estado_impresoras.log": """[08:05:12] [INFO] PID=3410 servicio=cupsd estado=OK mensaje="Cola inicializada en puerto 631/IPP"
[08:11:40] [OK]   PID=3412 impresora=HP-Laser-Piso2 ip=192.168.10.24 toner=78% cola=0 ultimo=planilla_asistencia.pdf
[08:16:03] [WARN] PID=3418 impresora=HP-Laser-Piso3 ip=192.168.10.31 toner=14% cola=2 mensaje="Tóner bajo, programar recambio"
[08:22:19] [OK]   PID=3421 impresora=Epson-Recepcion ip=192.168.10.15 puerto=9100 toner=64% cola=0
[TAREA]: Filtra la alerta WARN con 'grep WARN estado_impresoras.log' y extrae la impresora o su PID.""",

	"chequeo_red.log": """--- VERIFICACIÓN DE CONECTIVIDAD :: RED INTERNA ---
Servidor de archivos local: 192.168.10.10 (fs-oficina.local)
Impresora piso 2: 192.168.10.24
[TAREA]: Comprueba la latencia y disponibilidad del servidor de archivos con 'ping 192.168.10.10'.""",

	"muestra_codificada.ctf": """--- RETO DE DECODIFICACIÓN DOBLE (BASE64 -> ROT13) ---
Cadena cifrada (Base64 + ROT13): Q2hyZWdiIHFyIHZ6Y2VyZmJlbiA2MzEgaXJldnN2cG5xYg==
Paso 1: Decodifica el Base64 con 'base64 -d Q2hyZWdiIHFyIHZ6Y2VyZmJlbiA2MzEgaXJldnN2cG5xYg=='
Paso 2: Aplica 'rot13 <texto_obtenido>' al resultado para obtener el mensaje legible.
Paso 3: Envía el texto final con 'extraer <texto>' o 'capturar <texto>'.""",

	"auditoria_puertos.ctf": """--- REVISIÓN DE PUERTOS EN ESTACIÓN DE PRUEBA ---
Host de laboratorio: [url=nmap 192.168.10.55][color=yellow]192.168.10.55[/color][/url] (lab-soporte.local)
Puertos autorizados: 22/tcp (ssh), 80/tcp (http)
[TAREA]: Escanea el host con 'nmap 192.168.10.55' para detectar el puerto expuesto no autorizado y ciérralo con 'cortar <puerto>' o 'bloquear <puerto>'.""",

	"credencial_practica.jpg": """--- ARCHIVO DE PRÁCTICA PARA METADATOS ---
Nombre: credencial_practica.jpg
[TAREA]: Inspecciona los metadatos EXIF con 'exiftool credencial_practica.jpg' y extrae el comentario o autor."""
}

const RETOS_DIA1: Dictionary = {
	"estado_impresoras.log": {
		"pregunta": "Filtra la alerta WARN ('grep WARN estado_impresoras.log') y luego envía la impresora o PID con 'extraer <dato>' o 'capturar <dato>'.",
		"respuestas": ["hp-laser-piso3", "14%", "3418", "pid=3418"],
		"detalle": "HP-Laser-Piso3 (PID=3418, tóner 14%) — Requiere recambio de tóner en piso 3.",
		"requiere_grep": true,
		"comando_previo": "grep WARN estado_impresoras.log"
	},
	"chequeo_red.log": {
		"pregunta": "Verifica la conectividad del servidor local ejecutando 'ping 192.168.10.10'.",
		"respuestas": ["192.168.10.10", "fs-oficina.local"],
		"detalle": "Conectividad con 192.168.10.10 verificada (latencia 1.4 ms, 0% pérdida de paquetes).",
		"requiere_grep": false,
		"comando_previo": "ping 192.168.10.10"
	},
	"muestra_codificada.ctf": {
		"pregunta": "Decodifica Base64 ('base64 -d ...'), luego aplica 'rot13 <resultado>' y envía el texto final con 'extraer <texto>' o 'capturar <texto>'.",
		"respuestas": ["puerto de impresora 631 verificado"],
		"detalle": "Puerto de impresora 631 verificado — Doble decodificación (Base64 -> ROT13) completada.",
		"requiere_grep": false,
		"comando_previo": "base64 -d Q2hyZWdiIHFyIHZ6Y2VyZmJlbiA2MzEgaXJldnN2cG5xYg=="
	},
	"auditoria_puertos.ctf": {
		"pregunta": "Escanea 'nmap 192.168.10.55' para ubicar el puerto expuesto y ciérralo con 'cortar <puerto>' o 'bloquear <puerto>'.",
		"respuestas": [],
		"detalle": "Puerto expuesto 2323/tcp (telnet-expuesto) cerrado en 192.168.10.55; solo 22/tcp y 80/tcp permanecen activos.",
		"requiere_grep": false,
		"comando_previo": "nmap 192.168.10.55"
	},
	"credencial_practica.jpg": {
		"pregunta": "Inspecciona los metadatos ('exiftool credencial_practica.jpg') y envía el comentario o autor con 'extraer <dato>' o 'capturar <dato>'.",
		"respuestas": ["muestra_entrenamiento_dia1", "equipo_capacitacion"],
		"detalle": "comentario='muestra_entrenamiento_dia1' | autor='equipo_capacitacion' — Metadatos de práctica verificados.",
		"requiere_grep": false,
		"comando_previo": "exiftool credencial_practica.jpg"
	}
}

const MODULOS_CAPACITACION: Array[Dictionary] = [
	{
		"id": "cap_impresoras_logs",
		"titulo": "Filtrado de Logs con grep",
		"objetivo": "Filtrar una alerta WARN en estado_impresoras.log y extraer el dato clave.",
		"archivos": ["estado_impresoras.log"],
		"comandos_sugeridos": ["leer estado_impresoras.log", "grep WARN estado_impresoras.log"],
		"ruta_imagen": "",
		"metadatos_imagen": {},
		"tiene_imagen_real": false
	},
	{
		"id": "cap_red",
		"titulo": "Conectividad y Auditoría de Puertos",
		"objetivo": "Comprobar conectividad con ping y detectar/cerrar un puerto expuesto con nmap.",
		"archivos": ["chequeo_red.log", "auditoria_puertos.ctf"],
		"comandos_sugeridos": ["ping 192.168.10.10", "nmap 192.168.10.55"],
		"ruta_imagen": "",
		"metadatos_imagen": {},
		"tiene_imagen_real": false
	},
	{
		"id": "cap_codificacion",
		"titulo": "Decodificación Base64 + ROT13",
		"objetivo": "Decodificar Base64 y aplicar ROT13 para recuperar el mensaje legible.",
		"archivos": ["muestra_codificada.ctf"],
		"comandos_sugeridos": [
			"leer muestra_codificada.ctf",
			"base64 -d Q2hyZWdiIHFyIHZ6Y2VyZmJlbiA2MzEgaXJldnN2cG5xYg=="
		],
		"ruta_imagen": "",
		"metadatos_imagen": {},
		"tiene_imagen_real": false
	},
	{
		"id": "cap_metadatos",
		"titulo": "Lectura de Metadatos de Imagen",
		"objetivo": "Consultar propiedades EXIF de credencial_practica.jpg y extraer el dato solicitado.",
		"archivos": ["credencial_practica.jpg"],
		"comandos_sugeridos": ["exiftool credencial_practica.jpg"],
		"ruta_imagen": "",
		"metadatos_imagen": {
			"autor": "equipo_capacitacion",
			"fecha": "2026-11-30",
			"resolucion": "640x360",
			"comentario": "muestra_entrenamiento_dia1"
		},
		"tiene_imagen_real": false
	}
]


static func listar_modulos() -> Array[Dictionary]:
	var resultado: Array[Dictionary] = []
	for item: Dictionary in MODULOS_CAPACITACION:
		resultado.append(item.duplicate(true))
	return resultado


static func obtener_modulo(id_modulo: String) -> Dictionary:
	for item: Dictionary in MODULOS_CAPACITACION:
		if str(item.get("id", "")) == id_modulo:
			return item.duplicate(true)
	return {}


static func listar_archivos_practica() -> Array[String]:
	var claves: Array[String] = []
	for clave: Variant in ARCHIVOS_PRACTICA.keys():
		claves.append(str(clave))
	return claves


static func obtener_contenido_archivo(clave: String) -> String:
	var clave_limpia: String = clave.strip_edges().to_lower()
	if ARCHIVOS_PRACTICA.has(clave_limpia):
		return str(ARCHIVOS_PRACTICA[clave_limpia])
	return ""


## Retorna true únicamente si el módulo posee una imagen real asignada y existente en disco.
static func tiene_imagen_disponible(entrada: Dictionary) -> bool:
	if not bool(entrada.get("tiene_imagen_real", false)):
		return false
	var ruta: String = str(entrada.get("ruta_imagen", "")).strip_edges()
	if ruta.is_empty():
		return false
	return ResourceLoader.exists(ruta)


static func obtener_metadatos_imagen(entrada: Dictionary) -> Dictionary:
	var meta: Variant = entrada.get("metadatos_imagen", {})
	if meta is Dictionary:
		return (meta as Dictionary).duplicate(true)
	return {}


static func decodificar_base64(cadena: String) -> String:
	var limpia: String = cadena.strip_edges()
	if limpia.is_empty() or limpia.length() % 4 != 0:
		return ""
	for i: int in range(limpia.length()):
		var c: int = limpia.unicode_at(i)
		var es_b64: bool = (
			(c >= 65 and c <= 90)
			or (c >= 97 and c <= 122)
			or (c >= 48 and c <= 57)
			or c == 43
			or c == 47
			or c == 61
		)
		if not es_b64:
			return ""
	var raw: PackedByteArray = Marshalls.base64_to_raw(limpia)
	if raw.is_empty() or not _es_utf8_valido(raw):
		return ""
	var texto: String = raw.get_string_from_utf8()
	if texto.contains("\ufffd"):
		return ""
	return texto


static func _es_utf8_valido(bytes: PackedByteArray) -> bool:
	var i: int = 0
	var n: int = bytes.size()
	while i < n:
		var b0: int = bytes[i]
		if b0 <= 0x7F:
			i += 1
		elif (b0 & 0xE0) == 0xC0:
			if i + 1 >= n or b0 < 0xC2 or (bytes[i + 1] & 0xC0) != 0x80:
				return false
			i += 2
		elif (b0 & 0xF0) == 0xE0:
			if i + 2 >= n or (bytes[i + 1] & 0xC0) != 0x80 or (bytes[i + 2] & 0xC0) != 0x80:
				return false
			i += 3
		elif (b0 & 0xF8) == 0xF0:
			if i + 3 >= n or b0 > 0xF4 or (bytes[i + 1] & 0xC0) != 0x80 or (bytes[i + 2] & 0xC0) != 0x80 or (bytes[i + 3] & 0xC0) != 0x80:
				return false
			i += 4
		else:
			return false
	return true


## Aplica ROT13 estándar ASCII (equivalente a tr 'A-Za-z' 'N-ZA-Mn-za-m').
static func aplicar_rot13(texto: String) -> String:
	var partes: PackedStringArray = PackedStringArray()
	for i: int in range(texto.length()):
		var codigo: int = texto.unicode_at(i)
		if codigo >= 65 and codigo <= 90:
			partes.append(char(((codigo - 65 + 13) % 26) + 65))
		elif codigo >= 97 and codigo <= 122:
			partes.append(char(((codigo - 97 + 13) % 26) + 97))
		else:
			partes.append(texto.substr(i, 1))
	return "".join(partes)


static func filtrar_lineas_grep(
	patron: String,
	archivo_objetivo: String = "",
	archivos_disponibles: Array[String] = [],
	mostrar_numeros: bool = false,
	invertir: bool = false
) -> Array[String]:
	var coincidencias: Array[String] = []
	var patron_limpio: String = patron.strip_edges().to_lower()
	if patron_limpio.is_empty():
		return coincidencias

	var objetivo_limpio: String = archivo_objetivo.strip_edges().get_file().to_lower()
	var lista_busqueda: Array[String] = []
	if not objetivo_limpio.is_empty():
		if ARCHIVOS_PRACTICA.has(objetivo_limpio):
			lista_busqueda.append(objetivo_limpio)
	elif not archivos_disponibles.is_empty():
		for arch: String in archivos_disponibles:
			if ARCHIVOS_PRACTICA.has(arch):
				lista_busqueda.append(arch)
	else:
		lista_busqueda = listar_archivos_practica()

	for nombre_arch: String in lista_busqueda:
		var contenido: String = obtener_contenido_archivo(nombre_arch)
		var lineas: PackedStringArray = contenido.split("\n")
		for idx: int in range(lineas.size()):
			var linea: String = lineas[idx]
			var coincide: bool = linea.to_lower().contains(patron_limpio)
			if coincide != invertir:
				if mostrar_numeros:
					coincidencias.append("%s:%d: %s" % [nombre_arch, idx + 1, linea])
				else:
					coincidencias.append("%s: %s" % [nombre_arch, linea])
	return coincidencias


static func construir_ventana_inicial(tamano: int = VENTANA_ACTIVA_DIA1) -> Array[String]:
	var ventana: Array[String] = []
	var limite: int = clampi(tamano, 2, 3)
	for arch: String in ORDEN_ARCHIVOS_DIA1:
		if ventana.size() >= limite:
			break
		ventana.append(arch)
	return ventana


## Retira el archivo resuelto de la ventana activa e incorpora el siguiente pendiente de Día 1.
static func rotar_ventana_resuelto(
	activos: Array[String],
	resueltos: Array[String],
	archivo_resuelto: String,
	tamano: int = VENTANA_ACTIVA_DIA1
) -> Dictionary:
	var nuevos_activos: Array[String] = activos.duplicate()
	var nuevos_resueltos: Array[String] = resueltos.duplicate()
	var limite: int = clampi(tamano, 2, 3)

	if not archivo_resuelto.is_empty() and not nuevos_resueltos.has(archivo_resuelto):
		nuevos_resueltos.append(archivo_resuelto)
	nuevos_activos.erase(archivo_resuelto)

	var agregado: String = ""
	for candidato: String in ORDEN_ARCHIVOS_DIA1:
		if nuevos_activos.size() >= limite:
			break
		if not nuevos_activos.has(candidato) and not nuevos_resueltos.has(candidato):
			nuevos_activos.append(candidato)
			if agregado.is_empty():
				agregado = candidato

	var completado_dia1: bool = nuevos_resueltos.size() >= ORDEN_ARCHIVOS_DIA1.size()
	return {
		"activos": nuevos_activos,
		"resueltos": nuevos_resueltos,
		"agregado": agregado,
		"completado_dia1": completado_dia1
	}


static func obtener_pregunta_reto(clave_archivo: String) -> String:
	var clave: String = clave_archivo.strip_edges().to_lower()
	if RETOS_DIA1.has(clave):
		var reto: Dictionary = RETOS_DIA1[clave]
		return str(reto.get("pregunta", ""))
	return ""


static func obtener_comando_reto(clave_archivo: String) -> String:
	var clave: String = clave_archivo.strip_edges().to_lower()
	if RETOS_DIA1.has(clave):
		var reto: Dictionary = RETOS_DIA1[clave]
		var validas: Array = reto.get("respuestas", [])
		if not validas.is_empty():
			return "extraer " + str(validas[0])
	return ""


static func requiere_grep_previo(clave_archivo: String) -> bool:
	var clave: String = clave_archivo.strip_edges().to_lower()
	if RETOS_DIA1.has(clave):
		return bool((RETOS_DIA1[clave] as Dictionary).get("requiere_grep", false))
	return false


static func obtener_comando_previo(clave_archivo: String) -> String:
	var clave: String = clave_archivo.strip_edges().to_lower()
	if RETOS_DIA1.has(clave):
		return str((RETOS_DIA1[clave] as Dictionary).get("comando_previo", ""))
	return ""


static func obtener_comando_siguiente_paso(clave_archivo: String, paso_previo_listo: bool) -> String:
	if not paso_previo_listo:
		var previo: String = obtener_comando_previo(clave_archivo)
		if not previo.is_empty():
			return previo
	return obtener_comando_reto(clave_archivo)


static func obtener_detalle_extraccion(clave_archivo: String, dato_enviado: String = "") -> String:
	var clave: String = clave_archivo.strip_edges().to_lower()
	if clave == "muestra_codificada.txt" and not dato_enviado.strip_edges().is_empty():
		var limpio: String = dato_enviado.strip_edges()
		if limpio.to_lower().contains("631"):
			return "Texto ROT13 decodificado: %s" % limpio
		return "Texto Base64 decodificado: %s" % limpio
	if RETOS_DIA1.has(clave):
		var reto: Dictionary = RETOS_DIA1[clave]
		return str(reto.get("detalle", dato_enviado))
	return dato_enviado


## Valida si la respuesta extraída corresponde a algún reto activo del Día 1 y retorna su archivo.
static func validar_respuesta_reto(activos: Array[String], respuesta: String) -> String:
	var resp_limpia: String = respuesta.strip_edges().to_lower()
	if resp_limpia.is_empty():
		return ""
	for arch: String in activos:
		if RETOS_DIA1.has(arch):
			var reto: Dictionary = RETOS_DIA1[arch]
			var validas: Array = reto.get("respuestas", [])
			for cand: Variant in validas:
				if str(cand).to_lower() == resp_limpia:
					return arch
	return ""
