class_name DatosEvidencia

const ARCHIVOS: Dictionary[String, String] = {
	"ayuda": """--- MANUAL DE COMANDOS DE TERMINAL ---
Aquí tienes los comandos disponibles para proteger el sistema. Puedes hacer clic en las palabras resaltadas para auto-completar el comando (deshabilitado en Modo Auditor).

[COMANDOS BASE (INDUCCIÓN DESDE DÍA 1)]
- [url=ayuda][color=#00ff00]ayuda[/color][/url]: Muestra este manual.
- [url=ls][color=#00ff00]ls[/color][/url] / [url=archivos][color=#00ff00]archivos[/color][/url]: Lista los archivos del servidor.
- [url=pwd][color=#00ff00]pwd[/color][/url]: Muestra el directorio de trabajo actual.
- [url=leer 1][color=#00ff00]leer <num|nombre>[/color][/url] / [url=cat 1][color=#00ff00]cat <num|nombre>[/color][/url]: Abre un archivo. Ej: leer 1.
- [url=grep -n WARN estado_impresoras.log][color=#00ff00]grep [-n|-c|-v] <patron> [archivo][/color][/url]: Filtra líneas en logs y configuraciones.
- [url=base64 -d Q2hyZWdiIHFyIHZ6Y2VyZmJlbiA2MzEgaXJldnN2cG5xYg==][color=#00ff00]base64[/color][/url] / [url=rot13][color=#00ff00]rot13[/color][/url]: Decodificadores de evidencias.
- [url=exiftool captura_s7.png][color=#00ff00]exiftool <archivo>[/color][/url] / [url=metadatos captura_s7.png][color=#00ff00]metadatos <archivo>[/color][/url] / [url=leer_exif captura_s7.png][color=#00ff00]leer_exif <archivo>[/color][/url]: Inspecciona metadatos EXIF de imágenes.
- [url=ping][color=#00ff00]ping[/color][/url]: Diagnóstico de conectividad (-2% amenaza, +2% integridad en intrusión).
- [url=nmap 192.168.10.55][color=#00ff00]nmap <ip|host>[/color][/url]: Escáner de puertos locales (Día 1) y mapeo de red (Día 2+).
- [url=limpiar][color=#00ff00]limpiar[/color][/url]: Vacía la terminal.

[CONTENCIÓN E INVESTIGACIÓN (JORNADAS DE INTRUSIÓN DESDE DÍA 2)]
- [url=analizar foto_servidor.jpg][color=#00ff00]analizar <archivo>[/color][/url] / [url=file foto_servidor.jpg][color=#00ff00]file <archivo>[/color][/url]: Extrae metadatos ocultos. Ej: analizar foto_servidor.jpg.
- [url=traza][color=#00ff00]traza[/color][/url]: Traza de ruta rápida (-2% amenaza, +2% integridad).
- [url=aislar][color=#00ff00]aislar[/color][/url]: Desconecta un nodo (-5% amenaza, +5% integridad).
- [url=bloquear][color=#00ff00]bloquear[/color][/url] / [url=cortar][color=#00ff00]cortar[/color][/url] <objetivo>: Cortafuegos pesado (-5% amenaza, +5% integridad).
- [url=descifrar admin123][color=#00ff00]descifrar <clave>[/color][/url] / [url=parchear admin123][color=#00ff00]parchear <clave>[/color][/url]: Contramedida mayor (-10% amenaza, +10% integridad). Ej: descifrar root.
- [url=sellar][color=#00ff00]sellar[/color][/url] / [url=correlacionar][color=#00ff00]correlacionar[/color][/url]: Retos de autorización y cruce de logs.
- [url=validar elysium][color=#00ff00]validar <token>[/color][/url]: Autentica credenciales directivas de emergencia.
- [url=blindar][color=#00ff00]blindar[/color][/url] / [url=liberar][color=#00ff00]liberar[/color][/url]: Decisión corporativa o hacker al descubrir la verdad.

[COMANDOS AVANZADOS DE RED Y PRIVILEGIOS (PROGRESIÓN DESDE DÍA 2)]
- [url=nmap sector7-core.internal][color=#00ff00]nmap <ip|host>[/color][/url]: Escáner progresivo de puertos y servicios en subredes de Sector 7.
- [url=whoami][color=#00ff00]whoami[/color][/url]: Consulta usuario efectivo, UID/GID y sesión SSH activa (básico en Día 1).
- [url=ssh operador@sector7-core.internal][color=#00ff00]ssh <usuario@host>[/color][/url] / [url=exit][color=#00ff00]exit[/color][/url]: Conexión remota cifrada a nodos autorizados y cierre de sesión.
- [url=enum4linux sector7-core.internal][color=#00ff00]enum4linux <ip|host>[/color][/url]: Enumeración progresiva de recursos SMB/RPC y cuentas en nodos de red.
- [url=sudo -l][color=#00ff00]sudo <comando>[/color][/url]: Ejecuta diagnósticos auditados o consulta permisos (`sudo -l`) bajo Directiva Sector 7.""",

	"correo_rrhh": """+----------------------------------------------+
|   ELYSIUM GROUP :: RECURSOS HUMANOS (RRHH)   |
|     [ DIRECTIVA DE SILENCIO OPERATIVO ]      |
+----------------------------------------------+
DE: Recursos Humanos - Elysium Corp.
ASUNTO: DIRECTIVA DE SILENCIO OPERATIVO

Bienvenido al turno de noche en el Sector 7. Su única labor es mantener la integridad de los servidores por encima del umbral crítico. Tiene estrictamente prohibido indagar en directorios ajenos a su nivel de seguridad.

El operador anterior hizo preguntas innecesarias y su contrato fue rescindido. Si el sistema solicita validación de emergencia, utilice el nombre de nuestra corporación como token de acceso y continúe con su rutina.""",

	"manual_elysium": """MANUAL DE OPERACIONES BÁSICAS - ELYSIUM GROUP
1. Nunca abandone su puesto.
2. Si detecta actividad sospechosa, utilice el protocolo de contención.
3. No intente comunicarse con entidades externas.
4. Reporte cualquier anomalía visual o auditiva al supervisor de turno.""",

	"manual_comandos": """--- MANUAL DE COMANDOS DEL SISTEMA (ELYSIUM OS v1.0) ---

[COMANDOS BASE (INDUCCIÓN DESDE DÍA 1)]
- [url=ayuda][color=#00ff00]ayuda[/color][/url]: Despliega la guía rápida de sintaxis en terminal.
- [url=ls][color=#00ff00]ls[/color][/url] / [url=archivos][color=#00ff00]archivos[/color][/url]: Lista los archivos activos en el directorio del servidor.
- [url=pwd][color=#00ff00]pwd[/color][/url]: Muestra el directorio actual.
- [url=leer 1][color=#00ff00]leer <num|nombre>[/color][/url] / [url=cat 1][color=#00ff00]cat <num|nombre>[/color][/url]: Imprime el contenido de un archivo.
- [url=grep -n WARN estado_impresoras.log][color=#00ff00]grep [-n|-c|-v] <patron> [archivo][/color][/url]: Filtra líneas en registros y configuraciones.
- [url=base64 -d Q2hyZWdiIHFyIHZ6Y2VyZmJlbiA2MzEgaXJldnN2cG5xYg==][color=#00ff00]base64[/color][/url] / [url=rot13][color=#00ff00]rot13[/color][/url]: Decodifica cadenas de texto en evidencias.
- [url=exiftool captura_s7.png][color=#00ff00]exiftool <archivo>[/color][/url] / [url=metadatos captura_s7.png][color=#00ff00]metadatos <archivo>[/color][/url] / [url=leer_exif captura_s7.png][color=#00ff00]leer_exif <archivo>[/color][/url]: Extrae metadatos EXIF completos de evidencias de imagen.
- [url=ping][color=#00ff00]ping[/color][/url]: Diagnóstico rápido de tráfico (-2% amenaza, +2% integridad en intrusión).
- [url=nmap 192.168.10.55][color=#00ff00]nmap <ip|host>[/color][/url]: Escáner de puertos locales en Día 1 y topologías desde Día 2.
- [url=limpiar][color=#00ff00]limpiar[/color][/url]: Limpia la pantalla de la terminal.

[CONTENCIÓN E INVESTIGACIÓN (JORNADAS DE INTRUSIÓN DESDE DÍA 2)]
- [url=analizar foto_servidor.jpg][color=#00ff00]analizar <archivo>[/color][/url] / [url=file foto_servidor.jpg][color=#00ff00]file <archivo>[/color][/url]: Extrae metadatos ocultos de un archivo.
- [url=traza][color=#00ff00]traza[/color][/url]: Traza de ruta rápida (-2% amenaza, +2% integridad).
- [url=aislar][color=#00ff00]aislar[/color][/url]: Aísla el nodo comprometido (-5% amenaza, +5% integridad).
- [url=bloquear][color=#00ff00]bloquear[/color][/url] / [url=cortar][color=#00ff00]cortar[/color][/url] <IP|puerto>: Cierra conexiones entrantes sospechosas.
- [url=descifrar admin123][color=#00ff00]descifrar <clave>[/color][/url] / [url=parchear admin123][color=#00ff00]parchear <clave>[/color][/url]: Aplica parches de contención (-10% amenaza, +10% integridad).
- [url=sellar][color=#00ff00]sellar[/color][/url] / [url=correlacionar][color=#00ff00]correlacionar[/color][/url]: Protocolos de autorización y cruce de logs.
- [url=validar elysium][color=#00ff00]validar <token>[/color][/url]: Autentica credenciales directivas de emergencia.
- [url=blindar][color=#00ff00]blindar[/color][/url] / [url=liberar][color=#00ff00]liberar[/color][/url]: Protocolos maestros de resolución crítica.

[COMANDOS AVANZADOS DE RED Y PRIVILEGIOS (PROGRESIÓN DESDE DÍA 2)]
- [url=nmap sector7-core.internal][color=#00ff00]nmap <ip|host>[/color][/url]: Escáner de puertos y servicios en red para mapear nodos de Sector 7.
- [url=whoami][color=#00ff00]whoami[/color][/url]: Muestra usuario efectivo, UID/GID, contexto de privilegios y sesión SSH.
- [url=ssh operador@sector7-core.internal][color=#00ff00]ssh <usuario@host>[/color][/url] / [url=exit][color=#00ff00]exit[/color][/url]: Conexión segura a nodos internos autorizados y cierre de sesión.
- [url=enum4linux sector7-core.internal][color=#00ff00]enum4linux <ip|host>[/color][/url]: Enumera recursos SMB/RPC y cuentas expuestas en nodos internos.
- [url=sudo -l][color=#00ff00]sudo <comando>[/color][/url]: Elevación auditada de red/diagnóstico según Directiva Sector 7 (ej. `sudo -l`, `sudo estado`, `sudo nmap <ip>`).""",

	"log_borrado": """--- REGISTRO DE RED PARCIALMENTE CORRUPTO ---
[ERROR: SECTOR DE MEMORIA DAÑADO]
...El proyecto Quimera no es lo que...
...sujetos de prueba en el ala este...
Última IP registrada antes del borrado: [url=bloquear 10.24.88.105][color=red]10.24.88.105[/color][/url]
[DATOS PERDIDOS]""",

	"log_acceso_01": """[REGISTRO DE RED - 03:14 AM]
Conexión entrante desde IP: [url=bloquear 192.168.1.50][color=red]192.168.1.50[/color][/url]
Protocolo: SSH
Estado: ACCESO CONCEDIDO (Bypass de seguridad detectado).""",

	"log_puerto_443": """[REGISTRO DE RED - 03:16 AM]
El intruso está escaneando el puerto [url=cortar 443][color=red]443[/color][/url].
Flujo de extracción detectado hacia el exterior. Cortar este puerto retrasará la brecha de seguridad.""",

	"foto_servidor.jpg": """[ERROR: Formato de imagen no soportado por la terminal. El archivo parece corrupto o disfrazado.]""",

	"captura_s7.png": """+----------------------------------------+
|  CAPTURA DE TERMINAL :: NODO SECTOR 7  |
|  .----------------------------------.  |
|  | root@s7-node:~# ./sync --silent  |  |
|  | [OK] canal cifrado -> /mnt/sec7  |  |
|  | [!] sesion remota sin registro   |  |
|  '----------------------------------'  |
+----------------------------------------+
[AVISO]: Esta imagen puede ocultar metadatos EXIF.
Ejecuta 'exiftool captura_s7.png' o 'metadatos captura_s7.png' para inspeccionarlos.""",

	"camara_s7.jpg": """+----------------------------------------+
|  CCTV CAM-07 :: PASILLO ESTE (03:11)   |
|    _______________________________     |
|   |  |  [PUERTA SERVIDORES]  |  |      |
|   |  |   __    (( * ))       |  |      |
|   |  |  |  |   ACCESO        |  |      |
|   |__|__|__|_________________|__|      |
+----------------------------------------+
[AVISO]: Esta imagen puede ocultar metadatos EXIF.
Ejecuta 'exiftool camara_s7.jpg' o 'metadatos camara_s7.jpg' para inspeccionarlos.""",

	"metadatos_foto": """[EXIF DATA EXTRACTED] -> El archivo original era un ejecutable .sh. Contraseña oculta encontrada: 'admin_root'.""",

	"log_respaldo_9999": """[REGISTRO DE RED - 03:11 AM]
Transferencia cifrada saliente detectada en puerto 9999 hacia elysium-backup.local.
Servicio asociado: respaldo rutinario de caché (ventana programada: 04:00 AM). Estado: COMPLETADO.""",

	"log_ssh_nodo_s7": """[REGISTRO SSH - 03:13 AM]
Sesión interna abierta hacia nodo sector7-core.internal desde IP 10.7.4.19 (puerto 22).
Estado: ENLACE PERSISTENTE ACTIVO — lectura secuencial en ráfagas sobre partición restringida.""",

	"log_cron_respaldo": """[CRON / TAREA PROGRAMADA - 03:11 AM]
Proceso: sync_cache_s7.sh (PID 4812) | Usuario: svc_backup
Destino: /var/tmp/.sync_buf -> túnel saliente [puerto 9999]
Estado: EJECUTADO FUERA DE VENTANA (horario autorizado: 04:00 AM).""",

	"correo_cientifico_1": """DE: Dr. Aris (Depto. Quimera)
PARA: Dirección
ASUNTO: Sujetos de prueba Fase 2

El presupuesto no alcanza para los contenedores. Necesitamos más sujetos o el Proyecto Quimera colapsará. No quiero saber de dónde los sacan, pero necesitamos resultados. La integridad de los sujetos está bajando.""",

	"correo_cientifico_2": """DE: Soporte de Subsuelo
PARA: Dr. Aris (Depto. Quimera)
ASUNTO: Parche de contención neuronal

Dr. Aris, los servidores biométricos están sobrecargados. Si necesita aplicar un parche de emergencia en la consola, utilice la credencial [url=descifrar root][color=red]root[/color][/url] o el acceso secundario [url=descifrar admin][color=red]admin[/color][/url] para estabilizar el sistema.""",

	"correo_urgente_jefe": """DE: Supervisor de Turno
ASUNTO: INTRUSIÓN EN CURSO

Operador, el sistema de seguridad principal está fallando. No confíe en los protocolos automatizados. Si encuentra la IP del atacante, bloquéela de inmediato.""",

	"reporte_sujetos": """REPORTE CLASIFICADO: EXPERIMENTOS QUIMERA
Los sujetos presentan una degradación neuronal acelerada. Se sugiere usar el token [url=descifrar admin123][color=red]admin123[/color][/url] para purgar los registros médicos antes de que la auditoría llegue el lunes.""",

	"log_corrupto_02": """[ERROR: CIFRADO AES-256]
Archivo bloqueado. Para descifrar el contenido y acceder al registro oculto, escribe: [url=descifrar root][color=red]descifrar root[/color][/url]""",

	"chat_interceptado": """--- CANAL P2P INTERCEPTADO // SESION #09-X ---

[INFORMANTE]: ¿Estás seguro de que esto expondrá a Elysium? Si filtramos esto sin pruebas sólidas, nos borran del mapa antes del amanecer.
[HACKER]: Sí, el Proyecto Quimera no es lo que creen. No es un simple algoritmo ni un entorno de simulación.
[INFORMANTE]: ¿Entonces qué es? En los pasillos del Sector 7 solo hablan de retención de datos y pruebas cognitivas.
[HACKER]: Están probando con personas reales. Usan las sesiones del sistema para reescribir y podar recuerdos sin que el sujeto lo note.
[INFORMANTE]: ¿Y los que ya pasaron por ahí?
[HACKER]: Quedan vacíos o moldeados a medida. Revisa los registros del operador anterior antes de que purguen el historial.""",

	"expediente_borrado": """--- EXPEDIENTE RECUPERADO: SUJETO_OP_00 // ESTADO: PURGADO ---

NOMBRE EN CLAVE: Operador Anterior (ID_OP_00)
ÚLTIMA ASIGNACIÓN: Consola Principal — Sector 7 / Proyecto Quimera
ESTADO ACTUAL: Borrado de memoria inducido / Reasignación de identidad completada

REGISTRO DE INCIDENCIA:
El operador comenzó a detectar anomalías en los paquetes de sincronización y en las notas personales de despedida_operador. Tras reportar inconsistencias internas, Elysium Group ejecutó el protocolo de limpieza cognitiva y sobreescribió su historial operativo.
Los rastros de acceso administrativo quedaron fragmentados en los registros del sistema; solo un análisis completo de los sujetos permitirá reconstruir la ruta hacia el token admin123.""",

	"quimera_maestro": """--- ARCHIVO MAESTRO: PROYECTO QUIMERA ---
Quimera no es un software. Es un programa de reescritura de conciencia. Elysium Group ha estado borrando la memoria de personas para crear operadores perfectos. Tú eres el siguiente.
El intruso no es un criminal. Es un ex-operador que logró escapar.
Tienes el control total. Decide: ¿[url=blindar][color=red]Blindas el sistema[/color][/url] o [url=liberar][color=red]dejas que la verdad salga a la luz[/color][/url]?""",

	"correo_direccion": """DE: Dirección Ejecutiva
ASUNTO: Falla en el Sector 7

Si el intruso llega a los archivos maestros, active el protocolo de contención letal. No podemos permitir que la verdad salga de este edificio.""",

	"mensaje_hacker_1": """[INTRUSO]: ¿Sabes qué es el Proyecto Quimera realmente? Pregúntale a tu jefe. Ah, no, que te tiene prohibido hacer preguntas.
Rastreé una IP sospechosa desde un nodo interno: [url=bloquear 172.16.0.99][color=red]172.16.0.99[/color][/url]. ¿O será otro señuelo de Elysium?""",

	"despedida_operador": """[NOTA PERSONAL]
Si estás leyendo esto, eres el nuevo operador. Huye. No hagas preguntas. Yo lo hice y ahora no recuerdo a mi familia.""",

	"audio_transcrito": """TRANSCRIPCIÓN DE AUDIO - REUNIÓN DIRECTIVA
"...el operador del Sector 7 será el próximo sujeto. Prepare la inyección para las 6 AM..."
""",

	"log_sistema_1": """[SISTEMA] Anomalía en la red interna.
Se ha detectado un intento de escalada de privilegios en el nodo principal. El tráfico parece originarse desde la IP interna [url=bloquear 172.16.0.99][color=red]172.16.0.99[/color][/url], pero podría tratarse de una suplantación.""",

	"alerta_ruido": """[ALERTA] Ruido de red excesivo en el puerto 8080.
Los paquetes de datos no tienen firma válida. Parece que el intruso está intentando saturar el servidor para ocultar sus movimientos reales.""",
	
	"memo_cafeteria": """[MEMO INTERNO]
A todos los empleados: Por favor, laven sus tazas después de usarlas. La acumulación de moho en el fregadero del tercer piso es inaceptable.""",
	
	"log_mantenimiento": """[REGISTRO DE MANTENIMIENTO]
Reinicio programado del servidor de respaldo. Tiempo de inactividad estimado: 5 minutos. Personal no autorizado no debe interrumpir el proceso.""",
	
	"manual_impresora": """[MANUAL DE USUARIO - IMPRESORA HP]
Paso 1: Abra la cubierta frontal.
Paso 2: Retire el tóner vacío.
Paso 3: Inserte el nuevo tóner y presione hasta que encaje. Si parpadea en rojo, no es problema nuestro.""",
	
	"audio_estatica": """[TRANSMISIÓN DE AUDIO INTERCEPTADA]
*skshhhhhhhhhh* ...el... *bzzzt* ...no puede... *estática* ...huir... *clic*""",
	
	"correo_vacaciones": """DE: Gerencia de Operaciones
ASUNTO: Aviso de vacaciones

Recuerden que el periodo vacacional inicia el próximo mes. Envíen sus solicitudes al departamento de RRHH antes del viernes. No aceptaremos excusas de "emergencias en el servidor"."""
}


const METADATOS_EVIDENCIAS: Dictionary = {
	"log_respaldo_9999": {
		"origen_ruta": "/var/log/net/respaldo_9999.log",
		"timestamp": "03:11",
		"usuario_actor": "svc_backup",
		"hash_firma": "e4d909c290d0fb1c",
		"fuente_log": "red",
		"relevancia": "alta"
	},
	"log_cron_respaldo": {
		"origen_ruta": "/var/log/cron/sync_cache_s7.log",
		"timestamp": "03:11",
		"usuario_actor": "svc_backup",
		"hash_firma": "e4d909c290d0fb1c",
		"fuente_log": "sistema",
		"relevancia": "alta"
	},
	"log_ssh_nodo_s7": {
		"origen_ruta": "/var/log/auth/ssh_s7.log",
		"timestamp": "03:13",
		"usuario_actor": "root",
		"hash_firma": "7b2f44a819c03d11",
		"fuente_log": "autenticacion",
		"relevancia": "alta"
	},
	"captura_s7.png": {
		"origen_ruta": "/mnt/sec7/captura_s7.png",
		"timestamp": "03:13",
		"usuario_actor": "root",
		"hash_firma": "7b2f44a819c03d11",
		"fuente_log": "evidencia_visual",
		"relevancia": "critica"
	},
	"log_acceso_01": {
		"origen_ruta": "/var/log/auth/acceso_01.log",
		"timestamp": "03:14",
		"usuario_actor": "desconocido",
		"hash_firma": "19a0c31f82e54b09",
		"fuente_log": "autenticacion",
		"relevancia": "media"
	}
}


static func crear_metadatos(
	origen_ruta: String = "",
	timestamp: String = "",
	usuario_actor: String = "",
	hash_firma: String = "",
	fuente_log: String = "",
	relevancia: String = "media"
) -> Dictionary:
	return {
		"origen_ruta": origen_ruta,
		"timestamp": timestamp,
		"usuario_actor": usuario_actor,
		"hash_firma": hash_firma,
		"fuente_log": fuente_log,
		"relevancia": relevancia
	}


static func obtener_metadatos(id_evidencia: String, metadatos_extra: Dictionary = {}) -> Dictionary:
	var base: Dictionary = crear_metadatos()
	if METADATOS_EVIDENCIAS.has(id_evidencia):
		var registrados: Variant = METADATOS_EVIDENCIAS[id_evidencia]
		if registrados is Dictionary:
			base.merge(registrados, true)
	if not metadatos_extra.is_empty():
		base.merge(metadatos_extra, true)
	return base


## Valida el cruce entre dos evidencias comparando timestamp, actor, firma y fuentes distintas.
static func validar_cruce(id_a: String, id_b: String, tabla_personalizada: Dictionary = {}) -> Dictionary:
	if id_a.is_empty() or id_b.is_empty() or id_a == id_b:
		return {"valido": false, "coincidencias": [], "resumen": "Se requieren dos evidencias distintas para cruzar."}

	var meta_a: Dictionary = obtener_metadatos(id_a, tabla_personalizada.get(id_a, {}))
	var meta_b: Dictionary = obtener_metadatos(id_b, tabla_personalizada.get(id_b, {}))
	var coincidencias: Array[String] = []

	for campo: String in ["timestamp", "usuario_actor", "hash_firma"]:
		var val_a: String = str(meta_a.get(campo, "")).strip_edges()
		var val_b: String = str(meta_b.get(campo, "")).strip_edges()
		if not val_a.is_empty() and val_a == val_b:
			coincidencias.append(campo)

	var fuente_a: String = str(meta_a.get("fuente_log", ""))
	var fuente_b: String = str(meta_b.get("fuente_log", ""))
	var fuentes_distintas: bool = not fuente_a.is_empty() and not fuente_b.is_empty() and fuente_a != fuente_b
	var valido: bool = coincidencias.size() >= 2 or (coincidencias.size() >= 1 and fuentes_distintas)

	var resumen: String = "Cruce confirmado (%s)." % ", ".join(coincidencias) if valido else "Sin correlación suficiente entre evidencias."
	return {
		"valido": valido,
		"coincidencias": coincidencias,
		"resumen": resumen
	}


class Dia3:
	const VELOCIDAD_BASE: float = 0.75
	const MULTIPLICADOR_INICIAL: float = 0.75
	const ARCHIVOS_INICIALES: Array[String] = ["correo_rrhh", "manual_comandos"]
	const ARCHIVOS_PERSISTENTES: Array[String] = ["correo_rrhh", "manual_comandos"]
	const TOKEN_BASE64: String = "RjdPLUFIUFlSQg=="
	const TOKEN_ROT13: String = "F7O-AHPYRB"
	const TOKEN_CLAVE: String = "S7B-NUCLEO"
	const TOKENS_CANDIDATOS: Array[String] = ["S7B-ACCESO", "S7B-NUCLEO", "QUIMERA-00"]
	const IP_SENUELO: String = "10.24.88.105"

	const ARCHIVOS_DIA3: Dictionary = {
		"d3_barrido_lateral.log": """[IDS-PERÍMETRO :: DÍA 3 - 03:14:22 | TRAZA S7B-9C41]
ORIGEN_A : [url=nmap 10.24.88.105][color=orange]10.24.88.105[/color][/url] -> sector7-core.internal:80 (eco reflejado sospechoso)
ORIGEN_B : [url=nmap {{IP_REAL}}][color=orange]{{IP_REAL}}[/color][/url] -> sector7-core.internal:{{PUERTO_REAL}} (ráfaga SYN+ACK vinculada a sync_silencioso)
SMB_INT  : Recurso SMB 'sync_silencioso' activo en [url=enum4linux s7-node.internal][color=cyan]s7-node.internal[/color][/url] (enlace S7B-9C41)
ACCIÓN   : Enumera con 'enum4linux s7-node.internal', verifica IP real con 'nmap' y contén con 'bloquear <ip_real>' o 'cortar <puerto_real>'.""",

		"d3_enlace_interno.log": """[AUTH-S7B // NODO s7-node.internal | TRAZA S7B-9C41]
ALERTA   : Al cerrar el puerto {{PUERTO_REAL}}, el recurso SMB 'sync_silencioso' derivó su cola hacia pg-quimera:5432.
VÍNCULO  : Cuenta 'svc_quimera' (firma 9c41a8e07f12b305) manteniendo sesión persistente en Subnivel S7-B.
SELLO_L2 : [url=base64 -d %s][color=cyan]%s[/color][/url]  (Cifrado doble: Base64 -> ROT13)
ACCESO   : Audita el nodo por SSH con [url=ssh operador@s7-node.internal][color=cyan]ssh operador@s7-node.internal[/color][/url] ('exit' al terminar).
CLAVE    : Decodifica con [url=base64 -d %s][color=yellow]base64 -d %s[/color][/url] y luego 'rot13', y ejecuta 'sellar <clave>'.""" % ["RjdPLUFIUFlSQg==", "RjdPLUFIUFlSQg==", "RjdPLUFIUFlSQg==", "RjdPLUFIUFlSQg=="],

		"d3_pivote_ip.log": """[NETFLOW-S7B :: CORTE DE IP {{IP_REAL}} | TRAZA S7B-9C41]
EVENTO   : Al bloquear {{IP_REAL}}, el recurso 'sync_silencioso' en s7-node.internal conmutó a caché espejo local.
VÍNCULO  : Cuenta 'svc_quimera' (firma 9c41a8e07f12b305) enviando lotes 'calibracion_sensorial' hacia pg-quimera:5432.
SELLO_L2 : [url=base64 -d %s][color=cyan]%s[/color][/url]  (Cifrado doble: Base64 -> ROT13)
ACCESO   : Audita el nodo por SSH con [url=ssh operador@s7-node.internal][color=cyan]ssh operador@s7-node.internal[/color][/url] ('exit' al terminar).
CLAVE    : Decodifica con [url=base64 -d %s][color=yellow]base64 -d %s[/color][/url] y luego 'rot13', y ejecuta 'sellar <clave>'.""" % ["RjdPLUFIUFlSQg==", "RjdPLUFIUFlSQg==", "RjdPLUFIUFlSQg==", "RjdPLUFIUFlSQg=="],

		"d3_telemetria_s7b.log": """[SUBNIVEL S7-B :: TELEMETRÍA - 03:17 AM]
RUTA     : s7-node.internal -> pg-quimera:5432 (partición /mnt/quimera_vault)
CUENTA   : svc_quimera | FIRMA: 9c41a8e07f12b305
CARGA    : stream=calibracion_sensorial | linea_base_cognitiva | lote=OP_01..OP_03""",

		"d3_auditoria_turnos.log": """[AUDITORÍA DE TURNOS // SECTOR 7 - DÍA 3]
# HORA      SCRIPT                  CUENTA       FIRMA              ESTADO
  04:00 AM  sync_inventario.sh      svc_cron     7a02c1f882a1004e   NOMINAL (Inventario)
  03:17 AM  protocolo_retencion.sh  svc_quimera  9c41a8e07f12b305   ANÓMALO (Purga historial OP :: volcado S7B)
AUDITORÍA: Valida firma del kernel con [url=sudo logs][color=yellow]sudo logs[/color][/url] (o 'sudo estado').
ANÁLISIS : Filtra [url=grep -n 03:17 d3_auditoria_turnos.log][color=yellow]grep -n 03:17 d3_auditoria_turnos.log[/color][/url] y cruza ambos logs con [url=correlacionar d3_telemetria_s7b.log d3_auditoria_turnos.log][color=cyan]correlacionar[/color][/url].""",

		"d3_volcado_s7b.png": """+----------------------------------------+
|  VOLCADO DE SUBNIVEL :: S7-B / QUIMERA |
|  .----------------------------------.  |
|  | pg-quimera:5432 :: lote_OP_01..03|  |
|  | [SYNC] calibracion_sensorial     |  |
|  | [!] purga_historial_op armada    |  |
|  '----------------------------------'  |
+----------------------------------------+
FORENSE  : Extrae la firma de hardware con [url=exiftool d3_volcado_s7b.png][color=cyan]exiftool d3_volcado_s7b.png[/color][/url]."""
	}

	const METADATOS_DIA3: Dictionary = {
		"d3_telemetria_s7b.log": {
			"origen_ruta": "/var/log/quimera/d3_telemetria_s7b.log",
			"timestamp": "03:17",
			"usuario_actor": "svc_quimera",
			"hash_firma": "9c41a8e07f12b305",
			"fuente_log": "telemetria",
			"relevancia": "critica"
		},
		"d3_auditoria_turnos.log": {
			"origen_ruta": "/var/log/audit/d3_auditoria_turnos.log",
			"timestamp": "03:17",
			"usuario_actor": "svc_quimera",
			"hash_firma": "9c41a8e07f12b305",
			"fuente_log": "auditoria",
			"relevancia": "critica"
		}
	}

	static func tiene_archivo(clave: String) -> bool:
		return ARCHIVOS_DIA3.has(clave.strip_edges().to_lower())

	static func obtener_contenido(clave: String, ip_real: String = "", puerto_real: String = "") -> String:
		var key: String = clave.strip_edges().to_lower()
		if not ARCHIVOS_DIA3.has(key):
			return ""
		var ip_segura: String = ip_real if not ip_real.is_empty() else "192.168.1.50"
		var puerto_seguro: String = puerto_real if not puerto_real.is_empty() else "443"
		return str(ARCHIVOS_DIA3[key]).replace("{{IP_REAL}}", ip_segura).replace("{{PUERTO_REAL}}", puerto_seguro)

	static func obtener_paso_actual(
		tiene_red_y_enum: bool,
		sellar_resuelto: bool,
		logs_resuelto: bool,
		exif_resuelto: bool
	) -> int:
		if not tiene_red_y_enum:
			return 1
		if not sellar_resuelto:
			return 2
		if not logs_resuelto:
			return 3
		if not exif_resuelto:
			return 4
		return 5

	static func obtener_archivos_paso(paso: int, ruta_red: String = "puerto") -> Array[String]:
		var archivos: Array[String] = []
		match paso:
			1:
				archivos.append("d3_barrido_lateral.log")
			2:
				if ruta_red == "ip":
					archivos.append("d3_pivote_ip.log")
				else:
					archivos.append("d3_enlace_interno.log")
			3:
				archivos.append("d3_telemetria_s7b.log")
				archivos.append("d3_auditoria_turnos.log")
			4:
				archivos.append("d3_volcado_s7b.png")
		return archivos

	static func obtener_aviso_paso(paso: int, ruta_red: String = "puerto") -> String:
		match paso:
			1:
				return "[color=yellow]>>> [ALERTA S7-B]: Barrido lateral y SMB detectados en [url=leer d3_barrido_lateral.log][color=cyan]d3_barrido_lateral.log[/color][/url]. Enumera con enum4linux, valida IP con nmap y contén IP o puerto.[/color]\n"
			2:
				if ruta_red == "ip":
					return "[color=yellow]>>> [ALERTA S7-B]: IP bloqueada. Espejo local expuesto en [url=leer d3_pivote_ip.log][color=cyan]d3_pivote_ip.log[/color][/url] (SSH + Base64 + ROT13).[/color]\n"
				return "[color=yellow]>>> [ALERTA S7-B]: Puerto cerrado. Pivote interno activo en [url=leer d3_enlace_interno.log][color=cyan]d3_enlace_interno.log[/color][/url] (SSH + Base64 + ROT13).[/color]\n"
			3:
				return "[color=yellow]>>> [ALERTA S7-B]: Enlace sellado. Interceptados dos registros del Subnivel S7-B ([url=leer d3_telemetria_s7b.log][color=cyan]d3_telemetria_s7b.log[/color][/url] y [url=leer d3_auditoria_turnos.log][color=cyan]d3_auditoria_turnos.log[/color][/url]).[/color]\n"
			4:
				return "[color=yellow]>>> [ALERTA S7-B]: Correlación confirmada. Se aisló un volcado gráfico ([url=leer d3_volcado_s7b.png][color=cyan]d3_volcado_s7b.png[/color][/url]) pendiente de análisis EXIF.[/color]\n"
			_:
				return ""

	static func obtener_pista_progresion(fase: String) -> String:
		match fase:
			"fase_1":
				return "[color=cyan]>>> [ENUMERACIÓN]: Ejecuta [url=enum4linux s7-node.internal][color=yellow]enum4linux s7-node.internal[/color][/url] y verifica con 'nmap' qué IP mantiene el puerto hostil.[/color]\n\n"
			"fase_2":
				return "[color=cyan]>>> [AUDITORÍA SSH]: Conéctate primero con [url=ssh operador@s7-node.internal][color=yellow]ssh operador@s7-node.internal[/color][/url] para habilitar el sellado de doble capa.[/color]\n\n"
			"fase_3":
				return "[color=cyan]>>> [KERNEL]: Ejecuta [url=sudo logs][color=yellow]sudo logs[/color][/url], filtra con 'grep -n' y correlaciona los registros de S7-B.[/color]\n\n"
			"fase_4":
				return "[color=cyan]>>> [FORENSE]: Inspecciona el volcado capturado con [url=exiftool d3_volcado_s7b.png][color=yellow]exiftool d3_volcado_s7b.png[/color][/url].[/color]\n\n"
			_:
				return ""

	static func obtener_recordatorio_paso(paso: int, ip_real: String, puerto_real: String) -> String:
		var ip_segura: String = ip_real if not ip_real.is_empty() else "192.168.1.50"
		var puerto_seguro: String = puerto_real if not puerto_real.is_empty() else "443"
		match paso:
			1:
				return "\n[color=#ffaa00]>>> [RECORDATORIO S7-B]: Ejecuta 'enum4linux s7-node.internal', verifica con nmap y aplica 'bloquear %s' o 'cortar %s'.[/color]\n\n" % [ip_segura, puerto_seguro]
			2:
				return "\n[color=#ffaa00]>>> [RECORDATORIO S7-B]: Conéctate por SSH a 's7-node.internal', decodifica '%s' (base64 -> rot13) y ejecuta 'sellar <clave>'.[/color]\n\n" % TOKEN_BASE64
			3:
				return "\n[color=#ffaa00]>>> [RECORDATORIO S7-B]: Ejecuta 'sudo logs', filtra con 'grep -n 03:17 d3_auditoria_turnos.log' y ejecuta 'correlacionar d3_telemetria_s7b.log d3_auditoria_turnos.log'.[/color]\n\n"
			4:
				return "\n[color=#ffaa00]>>> [RECORDATORIO S7-B]: Analiza el volcado pendiente con 'exiftool d3_volcado_s7b.png'.[/color]\n\n"
			_:
				return ""

	static func obtener_rastro_contencion(paso_resuelto: int) -> String:
		match paso_resuelto:
			1:
				return "[color=#00ff99][RASTRO S7] Contención perimetral: Vector externo contenido y recursos SMB auditados.[/color]\n"
			2:
				return "[color=#00ff99][RASTRO S7] Contención interna: Enlace cifrado en s7-node.internal auditado y sellado.[/color]\n"
			3:
				return "[color=#00ff99][RASTRO S7] Contención de auditoría: Correlación entre telemetría S7-B y purga de turnos confirmada.[/color]\n"
			4:
				return "[color=#00ff99][RASTRO S7] Contención forense: Firma de hardware del Subnivel S7-B verificada.[/color]\n"
			_:
				return ""

	static func obtener_microsuceso_paso(paso_nuevo: int) -> String:
		match paso_nuevo:
			2:
				return "[color=#7da88d][SECTOR 7 :: TELEMETRÍA] Tráfico externo contenido; el demonio interno reintentó enlace hacia s7-node.internal y pg-quimera.[/color]\n"
			3:
				return "[color=#7da88d][SECTOR 7 :: TELEMETRÍA] Canal S7-B bloqueado; proceso oculto intentó purgar dos registros cruzados en /var/log/quimera/.[/color]\n"
			4:
				return "[color=#7da88d][SECTOR 7 :: TELEMETRÍA] Registros cruzados sellados; el nodo pg-quimera dejó un volcado visual residual en /mnt/quimera_vault.[/color]\n"
			_:
				return ""

	static func obtener_pista_quimera_bloqueo_ip() -> String:
		return "[color=#9ec4b0]>>> [ANOMALÍA QUIMERA :: NIVEL INTERMEDIO]: Al caer la IP externa, 'sync_silencioso' siguió operando sin red exterior: Quimera almacena telemetría local de los turnos nocturnos en un clúster oculto ('pg-quimera:5432').[/color]\n"

	static func obtener_pista_quimera_paso(paso_resuelto: int) -> String:
		match paso_resuelto:
			1:
				return "[color=#9ec4b0]>>> [ANOMALÍA QUIMERA :: NIVEL INTERMEDIO]: La traza S7B-9C41 enlaza el barrido externo con 'sync_silencioso' y un clúster oculto ('pg-quimera:5432') que consume 64% del enlace nocturno para registrar telemetría fuera de inventario.[/color]\n"
			2:
				return "[color=#9ec4b0]>>> [ANOMALÍA QUIMERA :: NIVEL INTERMEDIO]: Quimera no audita servidores: la cuenta 'svc_quimera' (firma 9c41a8e07f12b305) indexa 'calibracion_sensorial' y 'linea_base_cognitiva' ligada a operadores supuestamente rotados (OP_01..OP_03).[/color]\n"
			3:
				return "[color=#9ec4b0]>>> [ANOMALÍA QUIMERA :: NIVEL INTERMEDIO]: El cruce de las 03:17 confirma que 'protocolo_retencion.sh' ejecuta purgas automáticas de historial cada vez que un operador consulta particiones restringidas o sale de la línea base en S7-B.[/color]\n"
			4:
				return "[color=#9ec4b0]>>> [ANOMALÍA QUIMERA :: NIVEL INTERMEDIO]: El volcado S7-B revela la cadena completa: Quimera vigila al propio operador en tiempo real y activa un umbral de retención si investiga demasiado. El archivo maestro de S7-B queda pendiente para el turno final.[/color]\n\n"
			_:
				return ""

	static func obtener_reaccion_intruso(accion: String, objetivo: String = "", exito: bool = true, paso_actual: int = 1) -> String:
		var cmd: String = accion.strip_edges().to_lower()
		var obj: String = objetivo.strip_edges().to_lower()
		match cmd:
			"leer":
				match obj:
					"d3_barrido_lateral.log":
						return "[color=purple][INTRUSO]: Dos orígenes en pantalla y ya dudas cuál es el real. Hoy no basta con cerrar una sola puerta.[/color]\n\n"
					"d3_enlace_interno.log":
						return "[color=purple][INTRUSO]: ¿Asomándote al enlace hacia pg-quimera? Ese clúster ni siquiera figura en tus manuales.[/color]\n\n"
					"d3_pivote_ip.log":
						return "[color=purple][INTRUSO]: Cortaste mi IP externa y aun así viste el espejo local... esa caché no debería figurar en tu consola.[/color]\n\n"
					"d3_telemetria_s7b.log":
						return "[color=purple][INTRUSO]: No toques esa telemetría del Subnivel S7-B... si lees esos lotes entenderás por qué rotan tanto personal.[/color]\n\n"
					"d3_auditoria_turnos.log":
						return "[color=purple][INTRUSO]: ¿Comparando horarios de purga? Esa rutina a las 03:17 no limpia discos: limpia historiales enteros.[/color]\n\n"
					"d3_volcado_s7b.png":
						return "[color=purple][INTRUSO]: Ese volcado gráfico viene directo del nodo de calibración... no deberías tener acceso a S7-B.[/color]\n\n"
					"correo_rrhh":
						return "[color=purple][INTRUSO]: La misma directiva de silencio de ayer... ¿no te llama la atención que nunca veas al operador del turno anterior?[/color]\n\n"
					_:
						return ""
			"nmap":
				if obj == IP_SENUELO:
					return "[color=purple][INTRUSO]: Bien, detectaste el espejo en %s... pero el tiempo sigue corriendo sobre tu turno.[/color]\n\n" % IP_SENUELO
				var blanco_n: String = obj if not obj.is_empty() else "la subred"
				return "[color=purple][INTRUSO]: Escaneando %s otra vez. Cuidado con los servicios filtrados en 5432, operador.[/color]\n\n" % blanco_n
			"ssh":
				if exito:
					return "[color=purple][INTRUSO]: Entraste por SSH a %s. Mira bien qué procesos corren ahí antes de sellar el nodo.[/color]\n\n" % (obj if not obj.is_empty() else "s7-node")
				return "[color=purple][INTRUSO]: Ese túnel está restringido incluso para tu credencial nocturna.[/color]\n\n"
			"base64":
				return "[color=purple][INTRUSO]: Una capa menos... pero hoy la clave no viene en texto plano.[/color]\n\n"
			"rot13":
				if exito:
					return "[color=purple][INTRUSO]: Descifraste la segunda capa. Te estás volviendo demasiado rápido con esa consola.[/color]\n\n"
				return ""
			"sudo":
				if exito:
					return "[color=purple][INTRUSO]: Elevando privilegios con sudo... lástima que ni el kernel local tenga permiso para abrir el Subnivel S7-B.[/color]\n\n"
				return "[color=purple][INTRUSO]: La Directiva Sector 7 te corta las alas cada vez que pides acceso real.[/color]\n\n"
			"bloquear":
				if exito:
					return "[color=purple][INTRUSO]: Bloqueaste mi IP externa, pero el espejo local en s7-node.internal sigue sincronizando.[/color]\n\n"
				return "[color=purple][INTRUSO]: Caíste en el señuelo %s. Pierdes integridad mientras mi flujo sigue abierto.[/color]\n\n" % obj
			"cortar":
				if exito:
					return "[color=purple][INTRUSO]: Puerto %s cerrado... estás conteniendo el barrido dual más rápido de lo que calculé.[/color]\n\n" % obj
				return "[color=purple][INTRUSO]: Puerto equivocado. La telemetría sigue saliendo por otro socket.[/color]\n\n"
			"sellar":
				if exito:
					return "[color=purple][INTRUSO]: Sellaste s7-node.internal... pero las trazas de protocolo_retencion ya quedaron expuestas.[/color]\n\n"
				return "[color=purple][INTRUSO]: Sello inválido. Verifica la doble capa y tu sesión SSH.[/color]\n\n"
			"grep":
				if paso_actual >= 3:
					return "[color=purple][INTRUSO]: Filtraste las 03:17... ahora mira quién ejecuta esa purga de turnos.[/color]\n\n"
				return "[color=purple][INTRUSO]: Buscando patrones con grep... hay demasiadas coincidencias bajo la superficie.[/color]\n\n"
			"correlacionar", "verificar":
				if exito:
					return "[color=purple][INTRUSO]: Enlazaste la telemetría S7-B con la purga de turnos. Ya sabes que Quimera no es mantenimiento... mañana verás qué hay debajo.[/color]\n\n"
				return "[color=purple][INTRUSO]: Eso no coincide con la anomalía de las 03:17.[/color]\n\n"
			"aislar":
				return "[color=purple][INTRUSO]: Aíslas un nodo y la carga se replica en el subnivel inferior.[/color]\n\n"
			"ping", "traza":
				return "[color=purple][INTRUSO]: Midiendo saltos en la subred... el verdadero tráfico baja hacia S7-B.[/color]\n\n"
			"whoami":
				return "[color=purple][INTRUSO]: Operador de turno... al menos mientras sigas apareciendo en el registro.[/color]\n\n"
			"enum4linux":
				return "[color=purple][INTRUSO]: Enumerando recursos internos... fíjate en los nombres de los recursos compartidos.[/color]\n\n"
			"exiftool":
				return "[color=purple][INTRUSO]: Extrayendo metadatos de %s... estás atando demasiados cabos sobre el Subnivel S7-B.[/color]\n\n" % (obj if not obj.is_empty() else "ese volcado")
			_:
				return ""

	static func obtener_archivos_iniciales() -> Array[String]:
		return ARCHIVOS_INICIALES.duplicate()

	static func obtener_aviso_lectura_inicial(multiplicador: float) -> String:
		return """[color=#ff6633]>>> [DÍA 3 - LECTURA INICIAL :: CONSOLA INTERFERIDA][/color]
[color=#ff5555][HUELLA HOSTIL]: Sesión remota residual activa en s7-node.internal -> pg-quimera:5432.[/color]
[color=purple][INTRUSO]: "¿Revisando el correo de RRHH? Llegas tarde, operador: ya tengo ruta abierta dentro de Sector 7."[/color]
[color=#ffaa00]>>> Temporizador pausado (%.2fx). Lee 'correo_rrhh' / 'manual_comandos' y escribe 'cerrar' o 'operar' para iniciar el turno.[/color]\n\n""" % multiplicador

	static func obtener_encabezado_jornada_activa() -> String:
		return "[color=#ff6633]--- JORNADA ACTIVA :: DÍA 3 [TTY-0 COMPROMETIDO] ---[/color]\n[color=#ff7755]>>> [INTERFERENCIA DETECTADA]: El intruso dejó trazas activas sobre el entorno antes del arranque.[/color]\n"

	static func obtener_pasos_alerta_temprana(multiplicador: float) -> Array[Dictionary]:
		return [
			{
				"texto": "[font_size=17][b][color=#ff4444][!] ALERTA DÍA 3 :: CONSOLA INTERVENIDA (TTY-0)[/color][/b][/font_size]\n[color=#884466]▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒[/color]\n",
				"retardo": 0.0,
				"audio": "error"
			},
			{
				"texto": "[color=#ffaa00]  [NODO] s7-node.internal  [/color][color=#ff5555]:: SESIÓN REMOTA ACTIVA (SMB/SSH)[/color]\n[color=#ffaa00]  [RUTA] pg-quimera:5432   [/color][color=#ff8844]:: DESVÍO EN CURSO [███████░░░] 72%%[/color]\n[color=#ffaa00]  [RED ] perímetro-ext     [/color][color=orange]:: BARRIDO DUAL + SEÑUELOS[/color]\n\n",
				"retardo": 0.14,
				"audio": "tecleo"
			},
			{
				"texto": "[color=purple][b][INTRUSO :: /dev/pts/0][/b] > ./quimera_probe --espejo --persistir[/color]\n[color=#d288ff][i]\"Ya no estoy tocando la puerta, operador. Hoy comparto consola contigo.\"[/i][/color]\n\n",
				"retardo": 0.14,
				"audio": "tecleo"
			},
			{
				"texto": "[color=#b8d8be]Temporizador de extracción: [b]PAUSADO (0.0)[/b] durante esta inspección.[/color]\n[color=yellow]>>> Escribe [url=continuar][color=cyan]continuar[/color][/url] (o presiona Enter) para iniciar el turno operativo (flujo %.2fx).[/color]\n\n" % multiplicador,
				"retardo": 0.12,
				"audio": ""
			}
		]

	static func es_archivo_persistente(nombre: String) -> bool:
		return ARCHIVOS_PERSISTENTES.has(nombre)

	static func esta_jornada_completa(
		tiene_red_y_enum: bool,
		sellar_resuelto: bool,
		logs_resuelto: bool,
		exif_resuelto: bool
	) -> bool:
		return tiene_red_y_enum and sellar_resuelto and logs_resuelto and exif_resuelto

