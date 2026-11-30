class_name DatosCapacitacionDia1

const ARCHIVOS_PRACTICA: Dictionary = {
	"nota_turno.txt": """--- NOTA DE RELEVO :: SOPORTE TÉCNICO ---
Turno: Mañana | Estación: DSI-01
Recordatorio:
1. Revisar la cola de impresión del piso 2 antes de las 09:00.
2. Verificar que los puertos locales de servicio respondan sin errores.
3. Practicar la decodificación básica y lectura de metadatos en archivos de prueba.""",

	"estado_impresoras.log": """[COLA DE IMPRESIÓN - 08:15]
Impresora: HP-Laser-Piso2 (IP local: 192.168.10.24 | Puerto: 631/IPP)
Estado: EN LÍNEA | Tóner: 78% | Trabajos en cola: 0
Último documento: planilla_asistencia.pdf (completado).""",

	"puertos_locales.cfg": """# CONFIGURACIÓN DE PUERTOS LOCALES (ENTORNO DE PRÁCTICA)
[servicios_activos]
http_local=80
ipp_impresion=631
ssh_administracion=22
base_datos_interna=5432""",

	"respaldo_diario.log": """[REGISTRO RUTINARIO - 07:30]
Tarea: copia_incremental_oficina.sh
Origen: /home/soporte/documentos -> Destino: /mnt/respaldo_local
Archivos verificados: 142 | Errores: 0 | Estado: COMPLETADO.""",

	"muestra_codificada.txt": """--- EJERCICIO DE CODIFICACIÓN BÁSICA (BASE64) ---
Cadena de prueba: Q2FwYWNpdGFjaW9uIERpYSAx
Pista de práctica: Usa el comando 'base64' o decodifica el texto para verificar la etiqueta de bienvenida.""",

	"credencial_practica.jpg": """--- ARCHIVO DE PRÁCTICA PARA METADATOS ---
Nombre: credencial_practica.jpg
Uso: Inspección de propiedades básicas (autor, fecha, resolución y comentario de prueba) mediante 'exiftool' o 'metadatos'."""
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
		"titulo": "Muestra Sencilla de Codificación",
		"objetivo": "Identificar y decodificar una cadena simple en Base64 dentro del entorno de práctica.",
		"archivos": ["muestra_codificada.txt"],
		"comandos_sugeridos": ["leer muestra_codificada.txt", "base64 Q2FwYWNpdGFjaW9uIERpYSAx"],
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
