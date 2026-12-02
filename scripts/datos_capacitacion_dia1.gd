class_name DatosCapacitacionDia1

const VENTANA_ACTIVA_DIA1: int = 3
const ORDEN_ARCHIVOS_DIA1: Array[String] = [
	"nota_turno.txt",
	"chequeo_red.txt",
	"estado_impresoras.log",
	"auditoria_puertos.txt",
	"puertos_locales.cfg",
	"respaldo_diario.log",
	"muestra_codificada.txt",
	"credencial_practica.jpg"
]

const ARCHIVOS_PRACTICA: Dictionary = {
	"nota_turno.txt": """--- NOTA DE RELEVO :: SOPORTE TÉCNICO ---
Turno: Mañana | Estación: DSI-01 | Proceso activo: PID=2104
Recordatorio operativo:
1. Revisar la cola de impresión del piso 2 (192.168.10.24:631) y alertas WARN de tóner.
2. Verificar puertos locales activos en puertos_locales.cfg (80, 443, 631, 5432).
3. Practicar 'grep WARN estado_impresoras.log' para filtrar incidencias cotidianas.
4. Probar decodificación Base64/ROT13 en muestra_codificada.txt y metadatos con 'exiftool credencial_practica.jpg'.
[TAREA]: Filtra el proceso activo de esta nota con 'grep PID nota_turno.txt'.""",

	"estado_impresoras.log": """[08:05:12] [INFO] PID=3410 servicio=cupsd estado=OK mensaje="Cola inicializada en puerto 631/IPP"
[08:11:40] [OK]   PID=3412 impresora=HP-Laser-Piso2 ip=192.168.10.24 toner=78% cola=0 ultimo=planilla_asistencia.pdf
[08:16:03] [WARN] PID=3418 impresora=HP-Laser-Piso3 ip=192.168.10.31 toner=14% cola=2 mensaje="Tóner bajo, programar recambio"
[08:22:19] [OK]   PID=3421 impresora=Epson-Recepcion ip=192.168.10.15 puerto=9100 toner=64% cola=0
[TAREA]: Filtra la alerta de tóner bajo con 'grep WARN estado_impresoras.log'.""",

	"puertos_locales.cfg": """# CONFIGURACIÓN DE PUERTOS LOCALES (ENTORNO DE PRÁCTICA)
[servicios_activos]
http_local=80/tcp       # estado=OK servicio=nginx_local PID=1102
https_local=443/tcp     # estado=OK servicio=tls_interno PID=1105
ipp_impresion=631/ipp   # estado=OK servicio=cupsd PID=3410
jetdirect_imp=9100/tcp  # estado=OK servicio=spooler_red PID=3421
ssh_soporte=22/tcp      # estado=OK servicio=sshd_local PID=980
base_datos_local=5432/tcp # estado=WARN servicio=postgres_dev mensaje="Solo escucha en 127.0.0.1"
[TAREA]: Filtra el puerto 5432 o el estado WARN con 'grep 5432 puertos_locales.cfg'.""",

	"respaldo_diario.log": """[07:15:00] [INFO] PID=1840 tarea=copia_incremental_oficina.sh estado=INICIADO
[07:21:18] [OK]   PID=1840 origen=/home/soporte/documentos destino=/mnt/respaldo_local archivos=142
[07:24:02] [WARN] PID=1840 archivo=borrador_temporal.tmp mensaje="Archivo temporal omitido por regla de exclusión"
[07:30:05] [OK]   PID=1840 errores=0 duracion=15m05s estado=COMPLETADO
[TAREA]: Filtra el archivo omitido o el estado final con 'grep COMPLETADO respaldo_diario.log'.""",

	"muestra_codificada.txt": """--- EJERCICIO DE CODIFICACIÓN ESTÁNDAR (BASE64 Y ROT13) ---
[1] Cadena Base64: Q2FwYWNpdGFjaW9uIERpYSAx
    Prueba en consola: base64 Q2FwYWNpdGFjaW9uIERpYSAx
    Equivalente Linux: echo 'Q2FwYWNpdGFjaW9uIERpYSAx' | base64 -d

[2] Cadena ROT13: Chregn qr vzcerfben 631 irevsvpnqn
    Prueba en consola: rot13 Chregn qr vzcerfben 631 irevsvpnqn
    Equivalente Linux: echo 'Chregn qr vzcerfben 631 irevsvpnqn' | tr 'A-Za-z' 'N-ZA-Mn-za-m'""",

	"credencial_practica.jpg": """--- ARCHIVO DE PRÁCTICA PARA METADATOS ---
Nombre: credencial_practica.jpg
Uso: Inspección de propiedades básicas (autor, fecha, resolución y comentario de prueba) mediante 'exiftool' o 'metadatos'.""",

	"chequeo_red.txt": """--- VERIFICACIÓN DE CONECTIVIDAD :: RED INTERNA ---
Servidor de archivos local: 192.168.10.10 (fs-oficina.local)
Impresora piso 2: 192.168.10.24
[TAREA]: Comprueba la latencia y respuesta del servidor de archivos con 'ping 192.168.10.10'.""",

	"auditoria_puertos.txt": """--- REVISIÓN DE SERVICIOS EN ESTACIÓN DE PRUEBA ---
Host de laboratorio: 192.168.10.55 (lab-soporte.local)
Puertos autorizados: 22/tcp (ssh), 80/tcp (http)
[TAREA]: Escanea el host con 'nmap 192.168.10.55' para detectar el puerto expuesto no autorizado y ciérralo con 'cortar <puerto>' o 'bloquear <puerto>'."""
}

const RETOS_DIA1: Dictionary = {
	"nota_turno.txt": {
		"pregunta": "Filtra el PID activo ('grep PID nota_turno.txt') y luego envíalo con 'extraer <pid>' o 'capturar <pid>'.",
		"respuestas": ["2104", "pid=2104"],
		"detalle": "PID 2104 (Estación DSI-01) — Proceso de relevo verificado y activo para el turno.",
		"requiere_grep": true,
		"comando_previo": "grep PID nota_turno.txt"
	},
	"estado_impresoras.log": {
		"pregunta": "Filtra la alerta WARN ('grep WARN estado_impresoras.log') y luego envía la impresora o PID con 'extraer <dato>' o 'capturar <dato>'.",
		"respuestas": ["hp-laser-piso3", "14%", "3418", "pid=3418"],
		"detalle": "HP-Laser-Piso3 (PID=3418, tóner 14%) — Requiere recambio de tóner en piso 3.",
		"requiere_grep": true,
		"comando_previo": "grep WARN estado_impresoras.log"
	},
	"puertos_locales.cfg": {
		"pregunta": "Filtra el servicio en WARN ('grep WARN puertos_locales.cfg') y luego envía el puerto o servicio con 'extraer <dato>' o 'capturar <dato>'.",
		"respuestas": ["5432", "5432/tcp", "postgres_dev", "127.0.0.1"],
		"detalle": "postgres_dev en 5432/tcp (127.0.0.1) — Servicio restringido correctamente a localhost.",
		"requiere_grep": true,
		"comando_previo": "grep WARN puertos_locales.cfg"
	},
	"respaldo_diario.log": {
		"pregunta": "Filtra la advertencia WARN ('grep WARN respaldo_diario.log') y luego envía el archivo omitido con 'extraer <archivo>' o 'capturar <archivo>'.",
		"respuestas": ["borrador_temporal.tmp"],
		"detalle": "borrador_temporal.tmp (PID=1840) — Omitido por regla de exclusión; respaldo finalizado con 0 errores.",
		"requiere_grep": true,
		"comando_previo": "grep WARN respaldo_diario.log"
	},
	"muestra_codificada.txt": {
		"pregunta": "Decodifica Base64 o ROT13 ('base64 -d ...' o 'rot13 ...') y envía el texto con 'extraer <texto>' o 'capturar <texto>'.",
		"respuestas": ["capacitacion dia 1", "puerta de impresora 631 verificada"],
		"detalle": "Capacitacion Dia 1 — Cadena validada para etiquetado de práctica.",
		"requiere_grep": false,
		"comando_previo": "base64 -d Q2FwYWNpdGFjaW9uIERpYSAx"
	},
	"credencial_practica.jpg": {
		"pregunta": "Inspecciona los metadatos ('exiftool credencial_practica.jpg') y envía el comentario o autor con 'extraer <dato>' o 'capturar <dato>'.",
		"respuestas": ["muestra_entrenamiento_dia1", "equipo_capacitacion"],
		"detalle": "comentario='muestra_entrenamiento_dia1' | autor='equipo_capacitacion' — Metadatos de práctica verificados.",
		"requiere_grep": false,
		"comando_previo": "exiftool credencial_practica.jpg"
	},
	"chequeo_red.txt": {
		"pregunta": "Verifica la conectividad del servidor local ejecutando 'ping 192.168.10.10'.",
		"respuestas": ["192.168.10.10", "fs-oficina.local"],
		"detalle": "Conectividad con 192.168.10.10 verificada (latencia 1.4 ms, 0% pérdida de paquetes).",
		"requiere_grep": false,
		"comando_previo": "ping 192.168.10.10"
	},
	"auditoria_puertos.txt": {
		"pregunta": "Escanea 'nmap 192.168.10.55' para ubicar el puerto expuesto y ciérralo con 'cortar <puerto>' o 'bloquear <puerto>'.",
		"respuestas": [],
		"detalle": "Puerto expuesto 2323/tcp (telnet-expuesto) cerrado en 192.168.10.55; solo 22/tcp y 80/tcp permanecen activos.",
		"requiere_grep": false,
		"comando_previo": "nmap 192.168.10.55"
	}
}

const MODULOS_CAPACITACION: Array[Dictionary] = [
	{
		"id": "cap_notas",
		"titulo": "Lectura de Notas y Configuración",
		"objetivo": "Abrir archivos de texto cotidianos y revisar la configuración de puertos locales.",
		"archivos": ["nota_turno.txt", "puertos_locales.cfg"],
		"comandos_sugeridos": ["ls", "leer nota_turno.txt", "leer puertos_locales.cfg"],
		"ruta_imagen": "",
		"metadatos_imagen": {},
		"tiene_imagen_real": false
	},
	{
		"id": "cap_impresoras_logs",
		"titulo": "Consulta de Impresoras y Logs Rutinarios",
		"objetivo": "Verificar el estado normal de impresión y comprobar un respaldo programado sin incidencias.",
		"archivos": ["estado_impresoras.log", "respaldo_diario.log"],
		"comandos_sugeridos": ["leer estado_impresoras.log", "leer respaldo_diario.log"],
		"ruta_imagen": "",
		"metadatos_imagen": {},
		"tiene_imagen_real": false
	},
	{
		"id": "cap_codificacion",
		"titulo": "Muestra Sencilla de Codificación (Base64 y ROT13)",
		"objetivo": "Identificar y decodificar cadenas estándar en Base64 y ROT13 dentro del entorno de práctica.",
		"archivos": ["muestra_codificada.txt"],
		"comandos_sugeridos": [
			"leer muestra_codificada.txt",
			"base64 Q2FwYWNpdGFjaW9uIERpYSAx",
			"rot13 Chregn qr vzcerfben 631 irevsvpnqn"
		],
		"ruta_imagen": "",
		"metadatos_imagen": {},
		"tiene_imagen_real": false
	},
	{
		"id": "cap_metadatos",
		"titulo": "Lectura de Metadatos de Imagen",
		"objetivo": "Consultar propiedades básicas asociadas a un archivo gráfico de entrenamiento.",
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
