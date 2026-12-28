class_name LigaCtfFs
extends RefCounted

## Sistema de archivos virtual aislado para retos CTF de Liga Sector 7.
## Diseñado para añadir futuras oleadas agregando una entrada en OLEADAS_VFS
## sin modificar el runner ni depender de otros entornos.

const DEFAULT_USER: String = "operador"
const DEFAULT_HOME: String = "/home/operador"
const DEFAULT_HOST: String = "sector7-node-01"

const OLEADAS_VFS: Dictionary = {
	"ctf_forense_01": {
		"hostname": "sector7-node-01",
		"user": "operador",
		"home": "/home/operador",
		"briefing": "Se interceptó tráfico anómalo en este nodo aislado. Explora el sistema de archivos con la terminal (ls, cd, find, grep, cat), localiza el vector de rastreo codificado en Base64 y decodifícalo para obtener la bandera en formato S7{...}.",
		"pista": "Revisa tu directorio personal y los subdirectorios de capturas o registros del sistema. Usa pipes con base64 -d para decodificar.",
		"expected_flag": "S7{forense_s7_01}",
		"evidence_paths": ["/home/operador/capturas/pkt_042.raw"],
		"evidence_tokens": ["X-Sector7-Trace", "Uzd7Zm9yZW5zZV9zN18wMX0="],
		"files": {
			# --- Raíz ---
			"/.sector7_release": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 28 09:00",
				"content": "ELYSIUM_NODE=sector7-node-01\nPROFILE=LIGA_SECTOR7_AUDIT\nFS_MODE=READ_ONLY\nBUILD=2026.12.28-s7\n",
			},
			# --- /bin ---
			"/bin/sh": {
				"mode": "-rwxr-xr-x",
				"owner": "root",
				"mtime": "Dec 01 00:00",
				"content": "#!/bin/sh\n# wrapper de entorno de consola sector7-node-01\n",
			},
			"/bin/ls": {
				"mode": "-rwxr-xr-x",
				"owner": "root",
				"mtime": "Dec 01 00:00",
				"content": "# utilidad de listado de directorios (emulada en Elysium OS)\n",
			},
			"/bin/cat": {
				"mode": "-rwxr-xr-x",
				"owner": "root",
				"mtime": "Dec 01 00:00",
				"content": "# utilidad de lectura de archivos (emulada en Elysium OS)\n",
			},
			"/bin/grep": {
				"mode": "-rwxr-xr-x",
				"owner": "root",
				"mtime": "Dec 01 00:00",
				"content": "# utilidad de filtrado por patrones (emulada en Elysium OS)\n",
			},
			# --- /boot ---
			"/boot/config-6.6.0-s7": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 12 04:15",
				"content": "CONFIG_ELYSIUM_KERNEL=y\nCONFIG_SECTOR7_AUDIT=y\nCONFIG_NET_CAPTURE_RING=m\nCONFIG_SECURITY_READONLY_ROOT=y\n",
			},
			"/boot/grub.cfg": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 12 04:16",
				"content": "set default=0\nset timeout=2\nmenuentry \"Elysium OS // Sector 7 (sector7-node-01)\" {\n    linux /boot/vmlinuz-6.6.0-s7 ro quiet audit=1\n}\n",
			},
			# --- /dev ---
			"/dev/null": {
				"mode": "crw-rw-rw-",
				"owner": "root",
				"mtime": "Dec 28 09:00",
				"content": "",
			},
			"/dev/tty0": {
				"mode": "crw--w----",
				"owner": "root",
				"mtime": "Dec 28 09:00",
				"content": "tty0 active: operador@sector7-node-01\n",
			},
			"/dev/eth0": {
				"mode": "crw-r-----",
				"owner": "root",
				"mtime": "Dec 28 11:13",
				"content": "iface=eth0 state=UP mtu=1500 ip=10.7.0.14/24 rx_frames=429 tx_frames=388\n",
			},
			# --- /etc ---
			"/etc/hostname": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 28 09:00",
				"content": "sector7-node-01\n",
			},
			"/etc/os-release": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 28 09:00",
				"content": "NAME=\"Elysium OS\"\nVARIANT=\"Sector 7 Audit Node\"\nID=elysium-s7\nVERSION_ID=\"2026.12\"\nPRETTY_NAME=\"Elysium OS // Liga Sector 7 (sector7-node-01)\"\n",
			},
			"/etc/hosts": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 28 09:02",
				"content": "127.0.0.1\tlocalhost\n10.7.0.1\tgw.sector7.local relay.sector7.local\n10.7.0.14\tsector7-node-01\n10.7.42.9\tsector7-edge-09\n",
			},
			"/etc/resolv.conf": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 28 09:02",
				"content": "nameserver 10.7.0.1\nsearch sector7.local\noptions timeout:2 attempts:2\n",
			},
			"/etc/passwd": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 28 09:00",
				"content": "root:x:0:0:root:/root:/bin/sh\nsyslog:x:104:110::/var/log:/usr/sbin/nologin\noperador:x:1000:1000:Operador Liga Sector 7:/home/operador:/bin/sh\n",
			},
			# --- /home ---
			"/home/.nodemap": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 28 09:00",
				"content": "operador:/home/operador:audit-ro\n",
			},
			# --- /home/operador ---
			"/home/operador/README.txt": {
				"mode": "-rw-r--r--",
				"owner": "operador",
				"mtime": "Dec 28 11:40",
				"content": "=== ELYSIUM OS // SECTOR 7 // BOLETÍN OPERATIVO ===\n\nReto:      CTF-FOR-01 (Operación Bandera Fantasma)\nNodo:      operador@sector7-node-01\nEstado:    Entorno forense aislado en solo lectura\n\nObjetivo:\n  1. Inspecciona los artefactos almacenados en este nodo para\n     encontrar la cabecera de rastreo oculta.\n  2. Decodifica el valor codificado en Base64 usando la terminal\n     (ej: echo \"<TOKEN>\" | base64 -d).\n  3. Valida y envía la bandera con formato S7{...} en el panel derecho.\n\nComandos útiles: ls -la, cd, pwd, find, grep, cat, base64 -d\nNota: Esta sesión opera sobre un nodo aislado de Liga Sector 7.\n",
			},
			"/home/operador/.bashrc": {
				"mode": "-rw-r--r--",
				"owner": "operador",
				"mtime": "Dec 28 10:02",
				"content": "# ~/.bashrc — perfil aislado Liga Sector 7\nexport TERM=xterm-256color\nexport NODE_ROLE=audit-forense\nexport PS1='operador@sector7-node-01:\\w$ '\n",
			},
			"/home/operador/.profile": {
				"mode": "-rw-r--r--",
				"owner": "operador",
				"mtime": "Dec 28 10:00",
				"content": "# ~/.profile — entorno inicial de operador\nif [ -f \"$HOME/.bashrc\" ]; then\n    . \"$HOME/.bashrc\"\nfi\n",
			},
			# --- /home/operador/Escritorio ---
			"/home/operador/Escritorio/LEEME_AUDITORIA.md": {
				"mode": "-rw-r--r--",
				"owner": "operador",
				"mtime": "Dec 28 11:35",
				"content": "# Panel de Auditoría — sector7-node-01\n\nBienvenido, **operador**.\n\n- Las capturas recientes de `eth0` se almacenan en `~/capturas/`.\n- Los registros del sistema se encuentran en `/var/log/`.\n- La configuración del agente local reside en `/opt/sector7/`.\n\nRecuerda enviar únicamente la bandera decodificada con formato `S7{...}`.\n",
			},
			# --- /home/operador/Documentos ---
			"/home/operador/Documentos/notas_auditoria.md": {
				"mode": "-rw-r--r--",
				"owner": "operador",
				"mtime": "Dec 28 11:20",
				"content": "# Notas de turno — Nodo sector7-node-01\n\n- 11:12 UTC: tráfico TLS normal hacia `gw.sector7.local:443`.\n- 11:13 UTC: ráfaga HTTP anómala hacia `relay.sector7.local:8080` registrada por el colector.\n- 11:14 UTC: verificar los encabezados personalizados del paquete capturado en solo lectura.\n",
			},
			"/home/operador/Documentos/politica_retencion.txt": {
				"mode": "-rw-r--r--",
				"owner": "operador",
				"mtime": "Dec 28 09:30",
				"content": "POLÍTICA DE RETENCIÓN — LIGA SECTOR 7\n1. Las capturas crudas (.raw) se conservan sin alterar en ~/capturas.\n2. Los registros de autenticación se rotan diariamente en /var/log.\n3. No almacenar credenciales ni banderas en texto plano.\n",
			},
			# --- /home/operador/Descargas ---
			"/home/operador/Descargas/checklist_red.txt": {
				"mode": "-rw-r--r--",
				"owner": "operador",
				"mtime": "Dec 28 10:45",
				"content": "[ ] Confirmar estado de interfaz eth0\n[ ] Revisar logs en /var/log/auth.log y /var/log/net_capture.log\n[ ] Inspeccionar archivos .raw en /home/operador/capturas\n[ ] Decodificar cabeceras codificadas con base64 -d\n",
			},
			"/home/operador/Descargas/herramientas_s7.sh": {
				"mode": "-rwxr-xr-x",
				"owner": "operador",
				"mtime": "Dec 28 10:48",
				"content": "#!/bin/sh\n# Guía rápida de inspección forense (solo lectura)\necho \"Sugerencia: find /home/operador -name '*.raw'\"\necho \"Sugerencia: grep -rn 'Encoding' /home/operador/capturas\"\n",
			},
			# --- /home/operador/capturas ---
			"/home/operador/capturas/pkt_041.raw": {
				"mode": "-rw-r--r--",
				"owner": "operador",
				"mtime": "Dec 28 11:12",
				"content": "[PKT #041] 11:12:04.219  10.7.0.14:51822 -> 10.7.0.1:443  TLSv1.3  len=184\n  Flags: [ACK] seq=1042 ack=889 win=65535\n  GET /health HTTP/1.1\n  Host: gw.sector7.local\n  User-Agent: elysium-probe/2.4\n  Response: 200 OK (sin anomalias)\n",
			},
			"/home/operador/capturas/pkt_042.raw": {
				"mode": "-rw-r--r--",
				"owner": "operador",
				"mtime": "Dec 28 11:13",
				"content": "[PKT #042] 11:13:19.884  10.7.42.9:49104 -> 10.7.0.1:8080  HTTP/1.1  len=412\n  Flags: [PSH, ACK] seq=2110 ack=1304 win=32120\n  POST /relay/telemetry HTTP/1.1\n  Host: relay.sector7.local\n  Content-Type: application/octet-stream\n  X-Node-Origin: sector7-edge-09\n  X-Sector7-Trace: Uzd7Zm9yZW5zZV9zN18wMX0=\n  X-Encoding: Base64\n  X-Format: S7{...}\n  Connection: close\n  0x0040: 4f 50 45 52 41 43 49 4f 4e 2d 53 37 00 00 1f 8b\n  [END OF CAPTURE]\n",
			},
			"/home/operador/capturas/pkt_043.raw": {
				"mode": "-rw-r--r--",
				"owner": "operador",
				"mtime": "Dec 28 11:14",
				"content": "[PKT #043] 11:14:02.071  10.7.0.14:51829 -> 10.7.0.1:443  TLSv1.3  len=96\n  Flags: [FIN, ACK] seq=1226 ack=1073 win=65535\n  Note: Cierre de sesion de monitoreo rutinario\n",
			},
			# --- /lib ---
			"/lib/libsector7.conf": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 15 08:20",
				"content": "# Registro de bibliotecas de inspección\nlibcapture_s7.so.1 => /lib/libcapture_s7.so.1 (loaded)\nlibbase64_util.so.2 => /lib/libbase64_util.so.2 (loaded)\n",
			},
			# --- /media ---
			"/media/README_MEDIA.txt": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 28 09:00",
				"content": "No hay unidades extraíbles montadas en sector7-node-01.\n",
			},
			# --- /opt ---
			"/opt/manifest.json": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 28 09:05",
				"content": "{\n  \"node\": \"sector7-node-01\",\n  \"packages\": [\"sector7-agent\", \"net-capture-lite\"]\n}\n",
			},
			# --- /opt/sector7 ---
			"/opt/sector7/node.conf": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 28 09:10",
				"content": "[node]\nid = sector7-node-01\nzone = liga-sector7\nmode = forensic-readonly\n\n[capture]\ninterface = eth0\noutput_dir = /home/operador/capturas\nring_limit = 64\n",
			},
			"/opt/sector7/collect_trace.sh": {
				"mode": "-rwxr-xr-x",
				"owner": "root",
				"mtime": "Dec 28 09:12",
				"content": "#!/bin/sh\n# Colector pasivo de tramas en sector7-node-01\n# Salida configurada en /home/operador/capturas/\necho \"[sector7-agent] captura pasiva activa en eth0\"\n",
			},
			"/opt/sector7/README.md": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 28 09:15",
				"content": "# Agente Sector 7\n\nServicio local de captura y auditoría para `sector7-node-01`.\nConsulta `/var/log/net_capture.log` para el resumen de tramas.\n",
			},
			# --- /proc ---
			"/proc/version": {
				"mode": "-r--r--r--",
				"owner": "root",
				"mtime": "Dec 28 09:00",
				"content": "Linux version 6.6.0-s7-elysium (build@sector7.local) #1 SMP PREEMPT_DYNAMIC Dec 2026\n",
			},
			"/proc/uptime": {
				"mode": "-r--r--r--",
				"owner": "root",
				"mtime": "Dec 28 11:40",
				"content": "9614.28 18422.11\n",
			},
			"/proc/meminfo": {
				"mode": "-r--r--r--",
				"owner": "root",
				"mtime": "Dec 28 11:40",
				"content": "MemTotal:        4096000 kB\nMemFree:         2841200 kB\nMemAvailable:    3310480 kB\n",
			},
			"/proc/net_dev": {
				"mode": "-r--r--r--",
				"owner": "root",
				"mtime": "Dec 28 11:40",
				"content": "Inter-|   Receive                                                |  Transmit\n face |bytes    packets errs drop |bytes    packets errs drop\n   lo:   14200     112    0    0 |  14200     112    0    0\n eth0:  194880     429    0    0 | 142310     388    0    0\n",
			},
			# --- /root ---
			"/root/.node_owner": {
				"mode": "-rw-------",
				"owner": "root",
				"mtime": "Dec 28 09:00",
				"content": "owner=sector7-ops\naudit_user=operador\n",
			},
			# --- /run ---
			"/run/sector7-agent.pid": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 28 09:01",
				"content": "312\n",
			},
			"/run/sshd.pid": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 28 09:01",
				"content": "412\n",
			},
			# --- /sbin ---
			"/sbin/ip": {
				"mode": "-rwxr-xr-x",
				"owner": "root",
				"mtime": "Dec 01 00:00",
				"content": "# utilidad de administración de interfaces (solo lectura en este nodo)\n",
			},
			"/sbin/sysctl": {
				"mode": "-rwxr-xr-x",
				"owner": "root",
				"mtime": "Dec 01 00:00",
				"content": "# parámetros del kernel (solo lectura)\n",
			},
			"/sbin/iptables": {
				"mode": "-rwxr-xr-x",
				"owner": "root",
				"mtime": "Dec 01 00:00",
				"content": "# reglas de filtrado pasivo de eth0\n",
			},
			# --- /sector7 ---
			"/sector7/sector7.conf": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 28 09:05",
				"content": "NODE_ID=sector7-node-01\nEDITION=LIGA_SECTOR7\nCAPTURE_DIR=/home/operador/capturas\nLOG_DIR=/var/log\n",
			},
			"/sector7/boletin_nodo.md": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 28 11:00",
				"content": "# Boletín Sector 7 — Nodo 01\n\nEste nodo permanece aislado para ejercicios forenses de solo lectura.\nTodos los artefactos autorizados están disponibles para el usuario `operador`.\n",
			},
			# --- /srv ---
			"/srv/relay_status.json": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 28 11:13",
				"content": "{\n  \"relay\": \"relay.sector7.local\",\n  \"port\": 8080,\n  \"last_origin\": \"10.7.42.9\",\n  \"status\": \"monitored\"\n}\n",
			},
			# --- /sys ---
			"/sys/hostname": {
				"mode": "-r--r--r--",
				"owner": "root",
				"mtime": "Dec 28 09:00",
				"content": "sector7-node-01\n",
			},
			"/sys/net_eth0_state": {
				"mode": "-r--r--r--",
				"owner": "root",
				"mtime": "Dec 28 11:13",
				"content": "up\n",
			},
			# --- /tmp ---
			"/tmp/session_check.tmp": {
				"mode": "-rw-r--r--",
				"owner": "operador",
				"mtime": "Dec 28 11:15",
				"content": "session=7 user=operador status=ok\n",
			},
			"/tmp/probe_042.log": {
				"mode": "-rw-r--r--",
				"owner": "operador",
				"mtime": "Dec 28 11:13",
				"content": "[11:13:19] probe detected unusual HTTP POST header on frame #042\n[11:13:20] raw dump saved to operador home capture directory\n",
			},
			# --- /usr ---
			"/usr/MANIFEST.txt": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 01 00:00",
				"content": "Elysium OS // Sector 7 usr tree\nSubdirectories: bin, local, share\n",
			},
			# --- /usr/bin ---
			"/usr/bin/find": {
				"mode": "-rwxr-xr-x",
				"owner": "root",
				"mtime": "Dec 01 00:00",
				"content": "# utilidad de búsqueda en árbol de directorios\n",
			},
			"/usr/bin/base64": {
				"mode": "-rwxr-xr-x",
				"owner": "root",
				"mtime": "Dec 01 00:00",
				"content": "# codificador/decodificador Base64 (soporta -d)\n",
			},
			"/usr/bin/strings": {
				"mode": "-rwxr-xr-x",
				"owner": "root",
				"mtime": "Dec 01 00:00",
				"content": "# extractor de cadenas legibles\n",
			},
			"/usr/bin/stat": {
				"mode": "-rwxr-xr-x",
				"owner": "root",
				"mtime": "Dec 01 00:00",
				"content": "# metadatos de archivo\n",
			},
			# --- /usr/local ---
			"/usr/local/README.txt": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 01 00:00",
				"content": "Herramientas locales instaladas en /opt/sector7.\n",
			},
			# --- /usr/share ---
			"/usr/share/sector7_motd.txt": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 28 09:00",
				"content": "Elysium OS // Liga Sector 7 — Nodo de auditoría aislado (sector7-node-01)\n",
			},
			# --- /var ---
			"/var/estado_nodo.txt": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 28 11:15",
				"content": "status=READY\naudit_active=true\ncapture_files=3\n",
			},
			# --- /var/log ---
			"/var/log/auth.log": {
				"mode": "-rw-r-----",
				"owner": "root",
				"mtime": "Dec 28 11:14",
				"content": "Dec 28 11:01:08 sector7-node-01 sshd[412]: Server listening on 0.0.0.0 port 22.\nDec 28 11:09:44 sector7-node-01 sshd[518]: Failed password for invalid user guest from 10.7.42.9 port 49012 ssh2\nDec 28 11:13:19 sector7-node-01 kernel: [ 791.884] net_trace: captured anomaly frame #042 on eth0\nDec 28 11:15:02 sector7-node-01 systemd-logind[209]: New session 7 of user operador.\n",
			},
			"/var/log/syslog": {
				"mode": "-rw-r-----",
				"owner": "root",
				"mtime": "Dec 28 11:16",
				"content": "Dec 28 09:00:02 sector7-node-01 systemd[1]: Started Elysium OS Sector 7 Audit Target.\nDec 28 09:01:10 sector7-node-01 sector7-agent[312]: Passive ring buffer attached to eth0.\nDec 28 11:12:04 sector7-node-01 sector7-agent[312]: Stored frame #041 (TLSv1.3).\nDec 28 11:13:19 sector7-node-01 sector7-agent[312]: Stored frame #042 (HTTP POST anomaly).\nDec 28 11:14:02 sector7-node-01 sector7-agent[312]: Stored frame #043 (TLSv1.3 FIN).\n",
			},
			"/var/log/net_capture.log": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 28 11:14",
				"content": "11:12:04.219 eth0 PKT#041 10.7.0.14 -> 10.7.0.1:443 OK\n11:13:19.884 eth0 PKT#042 10.7.42.9 -> 10.7.0.1:8080 ANOMALY_HEADER\n11:14:02.071 eth0 PKT#043 10.7.0.14 -> 10.7.0.1:443 OK\n",
			},
			# --- /var/backups ---
			"/var/backups/hosts.bak": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 27 23:55",
				"content": "127.0.0.1\tlocalhost\n10.7.0.1\tgw.sector7.local\n10.7.0.14\tsector7-node-01\n",
			},
			"/var/backups/relay_20261228.conf.bak": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Dec 28 00:00",
				"content": "relay_host = relay.sector7.local\nrelay_port = 8080\nallow_edge_debug = false\n",
			},
		},
	},
	"scada_red_01": {
		"hostname": "sector7-scada-01",
		"user": "operador",
		"home": "/home/operador",
		"briefing": "Oleada histórica SCADA-RED. Revisa los registros disponibles e introduce una bandera válida en formato S7{...}.",
		"pista": "Inspecciona /var/log para verificar los pulsos remotos registrados.",
		"expected_flag": "",
		"evidence_paths": ["/var/log/scada.log"],
		"evidence_tokens": ["10.7.42.9", "PLC-02"],
		"files": {
			"/home/operador/README.txt": {
				"mode": "-rw-r--r--",
				"owner": "operador",
				"mtime": "Jan 01 08:00",
				"content": "Oleada histórica de referencia (SCADA-RED).\nRevisa /var/log/scada.log para consultar el registro de eventos.\n",
			},
			"/var/log/scada.log": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Jan 03 14:22",
				"content": "[WARN] Pulso remoto desde 10.7.42.9 -> PLC-02\n[INFO] Canal de respaldo auditado: tcp/502\n[HINT] Formato requerido: S7{...}\n",
			},
			"/etc/hostname": {
				"mode": "-rw-r--r--",
				"owner": "root",
				"mtime": "Jan 01 00:00",
				"content": "sector7-scada-01\n",
			},
		},
	},
}

var _oleada_id: String = "ctf_forense_01"
var _hostname: String = DEFAULT_HOST
var _user: String = DEFAULT_USER
var _home: String = DEFAULT_HOME
var _cwd: String = DEFAULT_HOME
var _files: Dictionary = {}
var _dirs: Array[String] = []
var _briefing: String = ""
var _pista: String = ""
var _expected_flag: String = ""
var _evidence_paths: Array[String] = []
var _evidence_tokens: Array[String] = []


func cargar_oleada(oleada_id: String) -> void:
	_oleada_id = oleada_id if OLEADAS_VFS.has(oleada_id) else "ctf_forense_01"
	var cfg: Dictionary = OLEADAS_VFS.get(_oleada_id, {}) as Dictionary
	_hostname = str(cfg.get("hostname", DEFAULT_HOST))
	_user = str(cfg.get("user", DEFAULT_USER))
	_home = str(cfg.get("home", DEFAULT_HOME))
	_cwd = _home
	_briefing = str(cfg.get("briefing", "Explora el nodo aislado para encontrar la bandera S7{...}."))
	_pista = str(cfg.get("pista", "Usa ls, cd, find, grep, cat y base64 -d."))
	_expected_flag = str(cfg.get("expected_flag", "")).strip_edges()

	_evidence_paths.clear()
	for p: Variant in cfg.get("evidence_paths", []) as Array:
		_evidence_paths.append(str(p))

	_evidence_tokens.clear()
	for t: Variant in cfg.get("evidence_tokens", []) as Array:
		_evidence_tokens.append(str(t))

	_files = (cfg.get("files", {}) as Dictionary).duplicate(true)
	_reconstruir_directorios()


func _reconstruir_directorios() -> void:
	var set_dirs: Dictionary = {"/": true}
	for ruta_v: Variant in _files.keys():
		var ruta: String = str(ruta_v)
		var partes: PackedStringArray = ruta.split("/", false)
		var acum: String = ""
		for i: int in range(partes.size() - 1):
			acum += "/" + partes[i]
			set_dirs[acum] = true
	_dirs.clear()
	for d_v: Variant in set_dirs.keys():
		_dirs.append(str(d_v))
	_dirs.sort()


func obtener_conteo_vfs() -> Dictionary:
	return {
		"dirs": _dirs.size(),
		"files": _files.size(),
	}


func get_hostname() -> String:
	return _hostname


func get_user() -> String:
	return _user


func get_home() -> String:
	return _home


func get_cwd() -> String:
	return _cwd


func get_cwd_display() -> String:
	if _cwd == _home:
		return "~"
	if _cwd.begins_with(_home + "/"):
		return "~" + _cwd.substr(_home.length())
	return _cwd


func get_briefing() -> String:
	return _briefing


func get_pista() -> String:
	return _pista


func get_expected_flag() -> String:
	return _expected_flag


func get_evidence_paths() -> Array[String]:
	return _evidence_paths.duplicate()


func get_evidence_tokens() -> Array[String]:
	return _evidence_tokens.duplicate()


func normalizar_ruta(ruta_raw: String) -> String:
	var r: String = ruta_raw.strip_edges()
	if r.is_empty() or r == "~":
		return _home
	if r.begins_with("~/"):
		r = _home + r.substr(1)
	if not r.begins_with("/"):
		if _cwd == "/":
			r = "/" + r
		else:
			r = _cwd + "/" + r
	var partes: PackedStringArray = r.split("/", false)
	var pila: Array[String] = []
	for p: String in partes:
		if p == "." or p.is_empty():
			continue
		if p == "..":
			if not pila.is_empty():
				pila.pop_back()
		else:
			pila.append(p)
	if pila.is_empty():
		return "/"
	return "/" + "/".join(pila)


func es_directorio(ruta_abs: String) -> bool:
	return _dirs.has(ruta_abs)


func es_archivo(ruta_abs: String) -> bool:
	return _files.has(ruta_abs)


func cambiar_directorio(destino: String) -> Dictionary:
	var target: String = normalizar_ruta(destino)
	if not es_directorio(target):
		if es_archivo(target):
			return {"ok": false, "error": "cd: %s: No es un directorio" % destino}
		return {"ok": false, "error": "cd: %s: No existe el archivo o el directorio" % destino}
	_cwd = target
	return {"ok": true, "cwd": _cwd}


func leer_archivo(ruta_raw: String) -> Dictionary:
	var abs_path: String = normalizar_ruta(ruta_raw)
	if es_directorio(abs_path):
		return {"ok": false, "error": "cat: %s: Es un directorio" % ruta_raw}
	if not es_archivo(abs_path):
		return {"ok": false, "error": "cat: %s: No existe el archivo o el directorio" % ruta_raw}
	var meta: Dictionary = _files[abs_path] as Dictionary
	return {
		"ok": true,
		"path": abs_path,
		"content": str(meta.get("content", "")),
	}


func obtener_metadatos_archivo(ruta_raw: String) -> Dictionary:
	var abs_path: String = normalizar_ruta(ruta_raw)
	if es_directorio(abs_path):
		var owner_dir: String = _user if abs_path == _home or abs_path.begins_with(_home + "/") else "root"
		return {
			"ok": true,
			"path": abs_path,
			"size": 4096,
			"mode": "drwxr-xr-x",
			"owner": owner_dir,
			"mtime": "Dec 28 11:13",
			"is_dir": true,
		}
	if not es_archivo(abs_path):
		return {"ok": false, "error": "stat: '%s': No existe el archivo o el directorio" % ruta_raw}
	var meta: Dictionary = _files[abs_path] as Dictionary
	var size_bytes: int = str(meta.get("content", "")).to_utf8_buffer().size()
	return {
		"ok": true,
		"path": abs_path,
		"size": size_bytes,
		"mode": str(meta.get("mode", "-rw-r--r--")),
		"owner": str(meta.get("owner", _user)),
		"mtime": str(meta.get("mtime", "Dec 28 11:00")),
		"is_dir": false,
	}


func listar_directorio(ruta_raw: String, mostrar_ocultos: bool, formato_largo: bool) -> Dictionary:
	var target: String = _cwd if ruta_raw.is_empty() else normalizar_ruta(ruta_raw)
	if es_archivo(target):
		var meta: Dictionary = _files[target] as Dictionary
		var nombre: String = target.get_file()
		if formato_largo:
			var tam: int = str(meta.get("content", "")).to_utf8_buffer().size()
			var linea: String = "%s 1 %s %s %5d %s %s" % [
				str(meta.get("mode", "-rw-r--r--")),
				str(meta.get("owner", _user)),
				str(meta.get("owner", _user)),
				tam,
				str(meta.get("mtime", "Dec 28 11:00")),
				nombre,
			]
			return {"ok": true, "entries": [{"name": nombre, "is_dir": false, "line": linea}]}
		return {"ok": true, "entries": [{"name": nombre, "is_dir": false, "line": nombre}]}

	if not es_directorio(target):
		return {"ok": false, "error": "ls: no se puede acceder a '%s': No existe el archivo o el directorio" % ruta_raw}

	var prefijo: String = "/" if target == "/" else target + "/"
	var hijos_dirs: Array[String] = []
	var hijos_files: Array[String] = []

	for d: String in _dirs:
		if d == target or not d.begins_with(prefijo):
			continue
		var resto: String = d.substr(prefijo.length())
		if not resto.contains("/"):
			hijos_dirs.append(resto)

	for f_v: Variant in _files.keys():
		var f: String = str(f_v)
		if not f.begins_with(prefijo):
			continue
		var resto: String = f.substr(prefijo.length())
		if not resto.contains("/"):
			hijos_files.append(resto)

	hijos_dirs.sort()
	hijos_files.sort()

	var entries: Array[Dictionary] = []
	if mostrar_ocultos:
		if formato_largo:
			entries.append({"name": ".", "is_dir": true, "line": "drwxr-xr-x 2 %s %s  4096 Dec 28 11:40 ." % [_user, _user]})
			entries.append({"name": "..", "is_dir": true, "line": "drwxr-xr-x 2 root     root      4096 Dec 28 09:00 .."})
		else:
			entries.append({"name": ".", "is_dir": true, "line": "."})
			entries.append({"name": "..", "is_dir": true, "line": ".."})

	for dname: String in hijos_dirs:
		if not mostrar_ocultos and dname.begins_with("."):
			continue
		var linea_d: String = "drwxr-xr-x 2 %s %s  4096 Dec 28 11:13 %s" % [_user, _user, dname] if formato_largo else dname
		entries.append({"name": dname, "is_dir": true, "line": linea_d})

	for fname: String in hijos_files:
		if not mostrar_ocultos and fname.begins_with("."):
			continue
		var abs_f: String = prefijo + fname
		var meta_f: Dictionary = _files[abs_f] as Dictionary
		var tam_f: int = str(meta_f.get("content", "")).to_utf8_buffer().size()
		var linea_f: String = "%s 1 %s %s %5d %s %s" % [
			str(meta_f.get("mode", "-rw-r--r--")),
			str(meta_f.get("owner", _user)),
			str(meta_f.get("owner", _user)),
			tam_f,
			str(meta_f.get("mtime", "Dec 28 11:00")),
			fname,
		] if formato_largo else fname
		entries.append({"name": fname, "is_dir": false, "line": linea_f})

	return {"ok": true, "entries": entries}


func buscar_find(ruta_raw: String, patron_nombre: String) -> Dictionary:
	var base: String = _cwd if ruta_raw.is_empty() else normalizar_ruta(ruta_raw)
	if not es_directorio(base) and not es_archivo(base):
		return {"ok": false, "error": "find: '%s': No existe el archivo o el directorio" % ruta_raw}
	var resultados: Array[String] = []
	var pat: String = patron_nombre.strip_edges()
	var prefijo: String = "/" if base == "/" else base + "/"

	for d: String in _dirs:
		if d == base or d.begins_with(prefijo):
			if pat.is_empty() or _coincide_glob(d.get_file(), pat):
				resultados.append(d)

	for f_v: Variant in _files.keys():
		var f: String = str(f_v)
		if f == base or f.begins_with(prefijo):
			if pat.is_empty() or _coincide_glob(f.get_file(), pat):
				resultados.append(f)

	resultados.sort()
	return {"ok": true, "paths": resultados}


func listar_todos_archivos() -> Array[String]:
	var out: Array[String] = []
	for f_v: Variant in _files.keys():
		out.append(str(f_v))
	out.sort()
	return out


func _coincide_glob(texto: String, patron: String) -> bool:
	return texto.matchn(patron)
