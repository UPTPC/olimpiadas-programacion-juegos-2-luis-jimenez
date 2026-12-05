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

