class_name ComandosAvanzados
extends RefCounted

const ConsolaAnimadaScript = preload("res://scripts/consola_animada.gd")

const HOSTS_EXTERNOS: Array[String] = [
	"192.168.1.50", "10.0.0.45", "172.16.0.99", "192.168.4.77", "10.24.88.105"
]


static func _paso(texto: String, retardo: float = 0.09, audio: String = "") -> Dictionary:
	return {"texto": texto, "retardo": retardo, "audio": audio}


static func construir_secuencia_nmap(objetivo_raw: String, contexto: Dictionary) -> Dictionary:
	var limpio: String = objetivo_raw.strip_edges()
	if limpio.is_empty():
		var uso: Array[Dictionary] = [
			_paso("[color=gray]Uso: nmap <host_o_ip> (ej. nmap 192.168.10.55 o nmap sector7-core.internal)[/color]\n\n", 0.0, "error")
		]
		return {"ok": false, "pasos": uso, "marca_paso_dia1": false}

	var objetivo: String = limpio.to_lower()
	var es_dia1: bool = bool(contexto.get("es_dia1", false))
	var dia_actual: int = int(contexto.get("dia_actual", 1))
	var ip_real: String = str(contexto.get("ip_real", "")).to_lower()
	var puerto_real: String = str(contexto.get("puerto_real", "443"))
	var autocompletado: bool = bool(contexto.get("autocompletado", true))
	var es_sudo: bool = bool(contexto.get("es_sudo", false))

	var modo_escaneo: String = "SYN stealth [sudo]" if es_sudo else "TCP connect"
	var marca_paso_dia1: bool = false
	var tabla_resultado: String = ""

	if es_dia1 and objetivo in ["192.168.10.55", "lab-soporte.local"]:
		marca_paso_dia1 = true
		tabla_resultado = """[color=#b8d8be]PORT     STATE    SERVICE
22/tcp   open     ssh
80/tcp   open     http[/color]
[color=orange]2323/tcp open     telnet-expuesto [NO AUTORIZADO][/color]
[color=#88aa99]Nmap finalizado: 1 host activo (3 puertos abiertos).[/color]
"""
		if autocompletado:
			tabla_resultado += "[color=#00ff99]>>> [INSTRUCTOR]: Escaneo completado. Cierra el puerto expuesto con [url=cortar 2323][color=yellow]cortar 2323[/color][/url] o [url=bloquear 2323][color=yellow]bloquear 2323[/color][/url].[/color]\n"
		tabla_resultado += "\n"
	elif es_dia1 and objetivo in ["192.168.10.10", "fs-oficina.local"]:
		tabla_resultado = """[color=#b8d8be]PORT     STATE    SERVICE
22/tcp   open     ssh
445/tcp  open     smb-oficina
9100/tcp open     jetdirect[/color]
[color=#88aa99]Nmap finalizado: 1 host activo (sin puertos no autorizados).[/color]\n\n"""
	elif not es_dia1 and dia_actual >= 3 and objetivo in HOSTS_EXTERNOS and (ip_real.is_empty() or objetivo != ip_real):
		tabla_resultado = """[color=#b8d8be]PORT     STATE    SERVICE
22/tcp   filtered ssh
80/tcp   closed   http[/color]
[color=#7da88d]Nmap finalizado: 1 host externo (tráfico reflejado / señuelo sin puerto de extracción activo).[/color]\n\n"""
	elif not es_dia1 and ((not ip_real.is_empty() and objetivo == ip_real) or objetivo in HOSTS_EXTERNOS):
		var servicio_anomalo: String = _nombre_servicio_puerto(puerto_real)
		if dia_actual == 4:
			tabla_resultado = """[color=#b8d8be]PORT     STATE    SERVICE
22/tcp   open     ssh (filtrado)[/color]
[color=red]%s/tcp   open     %s [TRÁFICO HOSTIL][/color]
[color=#88aa99]Nmap finalizado: 1 host externo activo.[/color]\n\n""" % [puerto_real, servicio_anomalo]
		else:
			tabla_resultado = """[color=#b8d8be]PORT     STATE    SERVICE
22/tcp   open     ssh (filtrado)[/color]
[color=red]%s/tcp   open     %s [TRÁFICO HOSTIL][/color]
[color=yellow]>>> Sugerencia: [url=bloquear %s][color=cyan]bloquear %s[/color][/url] o [url=cortar %s][color=cyan]cortar %s[/color][/url][/color]
[color=#88aa99]Nmap finalizado: 1 host externo activo.[/color]\n\n""" % [puerto_real, servicio_anomalo, objetivo, objetivo, puerto_real, puerto_real]
	elif objetivo in ["sector7-core.internal", "10.7.4.19"]:
		tabla_resultado = """[color=#b8d8be]PORT     STATE    SERVICE
22/tcp   open     ssh (OpenSSH 8.9p1 Sector7)
443/tcp  open     https-interno
5432/tcp filtered pg-quimera[/color]
[color=#88aa99]Nmap finalizado: 1 host interno activo.[/color]\n\n"""
	elif objetivo in ["s7-node", "s7-node.internal"]:
		tabla_resultado = """[color=#b8d8be]PORT     STATE    SERVICE
22/tcp   open     ssh[/color]
[color=#ffaa00]8443/tcp open     sync-silent [SESIÓN SIN REGISTRO][/color]
[color=#88aa99]Nmap finalizado: 1 nodo interno activo.[/color]\n\n"""
	elif objetivo == "elysium-backup.local":
		tabla_resultado = """[color=#b8d8be]PORT     STATE    SERVICE
22/tcp   open     ssh[/color]
[color=#ffaa00]9999/tcp open     backup-cifrado [FLUJO SALIENTE][/color]
[color=#88aa99]Nmap finalizado: 1 host de respaldo activo.[/color]\n\n"""
	else:
		tabla_resultado = """[color=#b8d8be]PORT     STATE    SERVICE
22/tcp   open     ssh
80/tcp   open     http
443/tcp  filtered https[/color]
[color=#88aa99]Nmap finalizado: 1 host activo.[/color]\n\n"""

	var pasos: Array[Dictionary] = [
		_paso("[color=cyan]Iniciando Nmap 7.94 (%s) sobre %s...[/color]\n" % [modo_escaneo, objetivo], 0.0, "tecleo"),
		_paso("[color=#7da88d]  Sondeando puertos TCP   %s[/color]\n" % ConsolaAnimadaScript.barra_progreso(35), 0.10, "tecleo"),
		_paso("[color=#7da88d]  Analizando banners       %s[/color]\n" % ConsolaAnimadaScript.barra_progreso(78), 0.11, "tecleo"),
		_paso("[color=#7da88d]  Finalizando huella       %s[/color]\n" % ConsolaAnimadaScript.barra_progreso(100), 0.09, ""),
		_paso(tabla_resultado, 0.08, "exito")
	]
	return {"ok": true, "pasos": pasos, "marca_paso_dia1": marca_paso_dia1}


static func construir_secuencia_ssh(destino_raw: String, contexto: Dictionary) -> Dictionary:
	var limpio: String = destino_raw.strip_edges()
	if limpio.is_empty() or not limpio.contains("@"):
		var uso: Array[Dictionary] = [
			_paso("[color=gray]Uso: ssh <usuario@host> (ej. ssh operador@sector7-core.internal) | exit para cerrar[/color]\n\n", 0.0, "error")
		]
		return {"ok": false, "conectar": false, "usuario": "", "host": "", "pasos": uso}

	var partes: PackedStringArray = limpio.split("@", false, 1)
	if partes.size() != 2 or partes[0].strip_edges().is_empty() or partes[1].strip_edges().is_empty():
		var invalido: Array[Dictionary] = [
			_paso("[color=red]ssh: destino inválido '%s'. Formato esperado: usuario@host.[/color]\n\n" % limpio, 0.0, "error")
		]
		return {"ok": false, "conectar": false, "usuario": "", "host": "", "pasos": invalido}

	var usuario: String = partes[0].strip_edges().to_lower()
	var host: String = partes[1].strip_edges().to_lower()
	var es_dia1: bool = bool(contexto.get("es_dia1", false))
	var ip_real: String = str(contexto.get("ip_real", "")).to_lower()

	if (not ip_real.is_empty() and host == ip_real) or host in HOSTS_EXTERNOS:
		var pasos_externo: Array[Dictionary] = [
			_paso("[color=cyan]ssh: resolviendo %s:22...[/color]\n" % host, 0.0, "tecleo"),
			_paso("[color=#ffaa00]  Negociando canal con host externo %s...[/color]\n" % host, 0.12, "tecleo"),
			_paso("[color=red]ssh: conexión rechazada por el cortafuegos perimetral. No abras sesiones salientes hacia IPs hostiles; usa 'bloquear %s'.[/color]\n\n" % host, 0.12, "error")
		]
		return {"ok": false, "conectar": false, "usuario": "", "host": "", "pasos": pasos_externo}

	var hosts_dia1: Array[String] = ["lab-soporte.local", "192.168.10.55", "fs-oficina.local", "192.168.10.10"]
	var hosts_sector7: Array[String] = ["sector7-core.internal", "10.7.4.19", "s7-node", "s7-node.internal", "elysium-backup.local"]
	var host_valido: bool = (host in hosts_dia1) if es_dia1 else (host in hosts_sector7 or host in hosts_dia1)

	if not host_valido:
		var pasos_dns: Array[Dictionary] = [
			_paso("[color=cyan]ssh: resolviendo '%s'...[/color]\n" % host, 0.0, "tecleo"),
			_paso("[color=red]ssh: no se pudo resolver el host '%s' en el inventario de red autorizado.[/color]\n\n" % host, 0.14, "error")
		]
		return {"ok": false, "conectar": false, "usuario": "", "host": "", "pasos": pasos_dns}

	if usuario == "root":
		var pasos_root: Array[Dictionary] = [
			_paso("[color=cyan]ssh: conectando a %s:22 como root...[/color]\n" % host, 0.0, "tecleo"),
			_paso("[color=#7da88d]  Intercambiando claves SSH-2.0-OpenSSH_8.9p1...[/color]\n", 0.11, "tecleo"),
			_paso("[color=red]Permission denied (publickey): login directo como root bloqueado por Directiva Sector 7. Usa tu usuario de sesión.[/color]\n\n", 0.12, "error")
		]
		return {"ok": false, "conectar": false, "usuario": "", "host": "", "pasos": pasos_root}

	var dia_actual: int = int(contexto.get("dia_actual", 1))
	var banner_nodo: String = _obtener_banner_ssh(host)
	var pie_ssh: String = "" if dia_actual == 4 else "[color=gray]Usa 'whoami' para revisar tu contexto o 'exit' para volver a la terminal local.[/color]\n"
	var pasos_ok: Array[Dictionary] = [
		_paso("[color=cyan]ssh: conectando a %s:22 (%s)...[/color]\n" % [host, usuario], 0.0, "tecleo"),
		_paso("[color=#7da88d]  Negociando cifrado curve25519-sha256 / chacha20-poly1305...[/color]\n", 0.10, "tecleo"),
		_paso("[color=#7da88d]  Huella ED25519 verificada en /etc/ssh/ssh_known_hosts.[/color]\n", 0.10, ""),
		_paso("[color=#00ff99]>>> SESIÓN SSH ACTIVA: %s@%s[/color]\n%s%s\n" % [usuario, host, banner_nodo, pie_ssh], 0.10, "exito")
	]
	return {"ok": true, "conectar": true, "usuario": usuario, "host": host, "pasos": pasos_ok}


static func construir_secuencia_sudo(subpartes: Array[String], contexto: Dictionary) -> Dictionary:
	if subpartes.is_empty():
		var uso: Array[Dictionary] = [
			_paso("[color=gray]Uso: sudo <comando> | sudo -l (consulta reglas permitidas por Directiva Sector 7)[/color]\n\n", 0.0, "error")
		]
		return {"ok": false, "delegar": "", "delegar_args": [], "pasos": uso}

	var subcmd: String = subpartes[0].strip_edges().to_lower()
	var usuario_base: String = _obtener_usuario_local(contexto)
	var pasos: Array[Dictionary] = [
		_paso("[color=#ffaa00][sudo] Evaluando política de privilegios para '%s' (Directiva Sector 7)...[/color]\n" % usuario_base, 0.0, "tecleo"),
		_paso("[color=#7da88d]  Auditando '%s' en /etc/sudoers.d/sector7...[/color]\n" % subcmd, 0.10, "")
	]

	if subcmd == "-l":
		var lista_sudo: String = """[color=#00ff99]Entradas autorizadas para %s en DSI-OS-K-7.1:[/color]
[color=#b8d8be]  (root) NOPASSWD: whoami, estado, status, logs, dmesg
  (net)  NOPASSWD: nmap, ping, traza, enum4linux[/color]
[color=gray]Restringidos por Directiva Sector 7: rm, su, bash, modificación directa de kernel.[/color]\n\n""" % usuario_base
		pasos.append(_paso(lista_sudo, 0.10, "exito"))
		return {"ok": true, "delegar": "", "delegar_args": [], "pasos": pasos}

	if subcmd == "whoami":
		pasos.append(_paso("[color=#00ff99]root (privilegio temporal auditado; usuario real: %s)[/color]\n\n" % usuario_base, 0.10, "exito"))
		return {"ok": true, "delegar": "", "delegar_args": [], "pasos": pasos}

	if subcmd in ["estado", "status", "logs", "dmesg"]:
		var dia: int = int(contexto.get("dia_actual", 1))
		var estado_j: String = str(contexto.get("estado_jornada_nombre", "OPERACION_ACTIVA"))
		var amenaza: float = float(contexto.get("nivel_amenaza", 0.0))
		var integridad: float = float(contexto.get("nivel_integridad", 100.0))
		var ssh_act: bool = bool(contexto.get("sesion_ssh_activa", false))
		var sesion_txt: String = ("%s@%s" % [str(contexto.get("sesion_ssh_usuario", "")), str(contexto.get("sesion_ssh_host", ""))]) if ssh_act else "local (/sector7)"
		var resumen: String = """[color=#00ff99][AUDITORÍA KERNEL - DSI-OS-K-7.1][/color]
[color=#b8d8be]  Día de turno : %d | Estado: %s
  Sesión       : %s
  Amenaza      : %.1f%% | Integridad: %.1f%%
  Cortafuegos  : ACTIVO (Directiva Sector 7 vigente)[/color]\n\n""" % [dia, estado_j, sesion_txt, amenaza, integridad]
		pasos.append(_paso(resumen, 0.10, "exito"))
		return {"ok": true, "delegar": "", "delegar_args": [], "pasos": pasos}

	if subcmd in ["nmap", "ping", "traza", "enum4linux"]:
		var args_delegar: Array[String] = []
		for i: int in range(1, subpartes.size()):
			args_delegar.append(subpartes[i])
		pasos.append(_paso("[color=#00ff99][sudo: OK] Privilegio de diagnóstico de red concedido para '%s'.[/color]\n" % subcmd, 0.10, ""))
		return {"ok": true, "delegar": subcmd, "delegar_args": args_delegar, "pasos": pasos}

	pasos.append(_paso("[color=red]sudo: acceso denegado para '%s'. La Directiva de Sector 7 bloquea la ejecución arbitraria como root (usa 'sudo -l').[/color]\n\n" % subcmd, 0.11, "error"))
	return {"ok": false, "delegar": "", "delegar_args": [], "pasos": pasos}


static func construir_salida_whoami(contexto: Dictionary) -> String:
	var es_dia1: bool = bool(contexto.get("es_dia1", false))
	if es_dia1:
		return """[color=#00ff99]soporte[/color]
[color=#7da88d]  Sesión    : local (capacitación Día 1 - sin intrusión activa)
  Contexto  : comandos avanzados (ssh, sudo, enum4linux) disponibles desde el Día 2.[/color]\n\n"""

	var usuario_local: String = _obtener_usuario_local(contexto)
	var modo_auditor: bool = bool(contexto.get("modo_auditor", false))
	var ssh_activa: bool = bool(contexto.get("sesion_ssh_activa", false))
	var usuario_efectivo: String = str(contexto.get("sesion_ssh_usuario", usuario_local)) if ssh_activa else usuario_local
	var host_actual: String = str(contexto.get("sesion_ssh_host", "dsi-os-k7")) if ssh_activa else "dsi-os-k7"
	var tipo_sesion: String = ("SSH remota -> %s@%s" % [usuario_efectivo, host_actual]) if ssh_activa else ("local (%s)" % host_actual)
	var nivel_priv: String = "auditor (sin autocompletado)" if modo_auditor else "operador estándar (Directiva Sector 7)"
	var uid_gid: String = "uid=1001(%s) gid=1001(sector7) grupos=1001(sector7),27(auditoria)" % usuario_efectivo

	return """[color=#00ff99]%s[/color]
[color=#7da88d]  Identidad : %s
  Sesión    : %s
  Privilegio: %s[/color]\n\n""" % [usuario_efectivo, uid_gid, tipo_sesion, nivel_priv]


static func construir_secuencia_ping(objetivo_raw: String, es_traza: bool, contexto: Dictionary) -> Dictionary:
	var es_dia1: bool = bool(contexto.get("es_dia1", false))
	var limpio: String = objetivo_raw.strip_edges().to_lower()
	if es_dia1 and limpio.is_empty():
		var uso: Array[Dictionary] = [
			_paso("[color=gray]Uso: ping <host_o_ip> (ej. ping 192.168.10.10)[/color]\n\n", 0.0, "error")
		]
		return {"ok": false, "pasos": uso}

	var destino: String = limpio if not limpio.is_empty() else "sector7-core.internal"
	var pasos: Array[Dictionary] = []

	if es_traza:
		pasos = [
			_paso("[color=cyan]traceroute hacia %s (máx. 8 saltos)...[/color]\n" % destino, 0.0, "tecleo"),
			_paso("[color=#7da88d]  1  10.7.0.1 (gw-sector7)         1.2 ms[/color]\n", 0.10, "tecleo"),
			_paso("[color=#7da88d]  2  10.7.4.19 (sector7-core)      2.4 ms[/color]\n", 0.10, ""),
			_paso("[color=#b8d8be]  3  %s  [filtrado por cortafuegos][/color]\n" % destino, 0.10, "exito")
		]
		if not es_dia1 and bool(contexto.get("juego_iniciado", false)):
			pasos.append(_paso("[color=green]>>> TRAZA COMPLETADA: Tráfico filtrado (+2% integridad).[/color]\n\n", 0.06, ""))
		else:
			pasos.append(_paso("\n", 0.0, ""))
		return {"ok": true, "pasos": pasos}

	pasos = [
		_paso("[color=cyan]PING %s: 56 bytes de datos...[/color]\n" % destino, 0.0, "tecleo"),
		_paso("[color=#b8d8be]64 bytes desde %s: icmp_seq=1 ttl=64 tiempo=1.4 ms[/color]\n" % destino, 0.09, "tecleo"),
		_paso("[color=#b8d8be]64 bytes desde %s: icmp_seq=2 ttl=64 tiempo=1.2 ms[/color]\n" % destino, 0.09, ""),
		_paso("[color=#b8d8be]64 bytes desde %s: icmp_seq=3 ttl=64 tiempo=1.3 ms\n3 paquetes transmitidos, 3 recibidos, 0%% pérdida.[/color]\n" % destino, 0.09, "exito")
	]
	if not es_dia1 and bool(contexto.get("juego_iniciado", false)):
		pasos.append(_paso("[color=green]>>> PAQUETE DE CONTROL: Tráfico filtrado (+2% integridad).[/color]\n\n", 0.06, ""))
	else:
		pasos.append(_paso("\n", 0.0, ""))
	return {"ok": true, "pasos": pasos}


static func construir_secuencia_enum4linux(objetivo_raw: String, contexto: Dictionary) -> Dictionary:
	var limpio: String = objetivo_raw.strip_edges().to_lower()
	if limpio.is_empty():
		var uso: Array[Dictionary] = [
			_paso("[color=gray]Uso: enum4linux <host_o_ip> (ej. enum4linux sector7-core.internal)[/color]\n\n", 0.0, "error")
		]
		return {"ok": false, "pasos": uso}

	var ip_real: String = str(contexto.get("ip_real", "")).to_lower()
	var detalle_smb: String = ""
	if limpio in ["sector7-core.internal", "10.7.4.19"]:
		detalle_smb = """[color=#b8d8be]  Dominio   : ELYSIUM-SEC7
  Recursos  : IPC$ (restringido), auditoria_s7 (solo lectura)
  Cuentas   : operador, auditor, srv_respaldo[/color]\n\n"""
	elif limpio in ["s7-node", "s7-node.internal", "elysium-backup.local"]:
		detalle_smb = """[color=#ffaa00]  Dominio   : ELYSIUM-INT
  Recursos  : sync_silencioso (anomalía), respaldo_9999
  Aviso     : Sesión SMB sin firmar detectada.[/color]\n\n"""
	elif limpio in ["192.168.10.55", "lab-soporte.local", "192.168.10.10", "fs-oficina.local"]:
		detalle_smb = """[color=#b8d8be]  Dominio   : SOPORTE-LAB
  Recursos  : impresoras$ (puerto 631), docs_practica
  Cuentas   : soporte, tecnico_turno[/color]\n\n"""
	elif (not ip_real.is_empty() and limpio == ip_real) or limpio in HOSTS_EXTERNOS:
		detalle_smb = """[color=red]  [!] RPC/SMB externo bloqueado o sin firma válida en %s.
  Sugerencia: contiene el origen con [url=bloquear %s][color=cyan]bloquear %s[/color][/url].[/color]\n\n""" % [limpio, limpio, limpio]
	else:
		detalle_smb = """[color=#b8d8be]  Dominio   : ELYSIUM-RED
  Recursos  : IPC$ (sesión nula deshabilitada por política)[/color]\n\n"""

	var pasos: Array[Dictionary] = [
		_paso("[color=cyan]Iniciando enum4linux sobre %s...[/color]\n" % limpio, 0.0, "tecleo"),
		_paso("[color=#7da88d]  Consultando RPC/IPC$     %s[/color]\n" % ConsolaAnimadaScript.barra_progreso(30), 0.10, "tecleo"),
		_paso("[color=#7da88d]  Enumerando recursos SMB  %s[/color]\n" % ConsolaAnimadaScript.barra_progreso(70), 0.11, "tecleo"),
		_paso("[color=#7da88d]  Verificando cuentas      %s[/color]\n" % ConsolaAnimadaScript.barra_progreso(100), 0.09, ""),
		_paso(detalle_smb, 0.08, "exito")
	]
	return {"ok": true, "pasos": pasos}


static func _obtener_usuario_local(contexto: Dictionary) -> String:
	if bool(contexto.get("es_dia1", false)):
		return "soporte"
	return "auditor" if bool(contexto.get("modo_auditor", false)) else "operador"


static func _obtener_banner_ssh(host: String) -> String:
	match host:
		"sector7-core.internal", "10.7.4.19":
			return "[color=#b8d8be][BANNER s7-core]: Núcleo de autenticación Sector 7. Registro activo: /var/log/auth/ssh_s7.log.[/color]\n"
		"s7-node", "s7-node.internal":
			return "[color=#ffaa00][BANNER s7-node]: Alerta: proceso './sync --silent' montado sobre /mnt/sec7 sin firma de supervisor.[/color]\n"
		"elysium-backup.local":
			return "[color=#ffaa00][BANNER elysium-backup]: Puerto 9999 reportando transferencias cifradas fuera de horario.[/color]\n"
		"192.168.10.55", "lab-soporte.local":
			return "[color=#b8d8be][BANNER lab-soporte]: Host de laboratorio Día 1. Revisa servicios heredados en puerto 2323.[/color]\n"
		_:
			return "[color=#b8d8be][BANNER fs-oficina]: Servidor de archivos e impresión de prácticas (puerto 631 activo).[/color]\n"


static func _nombre_servicio_puerto(puerto: String) -> String:
	match puerto:
		"443":
			return "https-tunel"
		"80":
			return "http-proxy"
		"8080":
			return "http-alt-exfil"
		"22":
			return "ssh-anomalo"
		_:
			return "flujo-no-autorizado"
