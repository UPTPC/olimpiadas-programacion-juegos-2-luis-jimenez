class_name ComandosArchData
extends RefCounted

## Catálogo modular de Arch Linux / Elysium OS (Sector Siete) x86_64 para scripts/shell_linux.gd.
## Mantiene shell_linux.gd compacto y centraliza identidad, comandos prioritarios
## (Sección B) y referencia de comandos Arch / Coreutils / Redes / Ciberseguridad (Sección C).

const OS_NOMBRE: String = "Elysium OS (Sector Siete)"
const OS_PRETTY: String = "Elysium OS (Sector Siete) 2.4 LTS (Arch Linux x86_64)"
const KERNEL_VERSION: String = "6.12.6-arch1-1"
const KERNEL_FULL: String = "6.12.6-arch1-1 #1 SMP PREEMPT_DYNAMIC x86_64 GNU/Linux"
const DE_NOMBRE: String = "KDE Plasma 6.2.4"
const WM_NOMBRE: String = "KWin (Wayland)"
const SHELL_NOMBRE: String = "bash 5.2.37"
const CPU_MODELO: String = "Intel Core i5-10400 (4) @ 2.90 GHz"
const RAM_USADA_GIB: String = "3.2"
const RAM_TOTAL_GIB: String = "8.0"
const TOTAL_PAQUETES: int = 842

const COMANDOS_NATIVOS: Array[String] = [
	"clear", "pwd", "history", "echo", "cd", "ls", "cat", "head", "tail",
	"find", "tree", "touch", "mkdir", "rm", "cp", "mv", "grep", "wc",
	"sort", "uniq", "diff", "cut", "awk", "strings", "base64", "tr", "rot13",
	"md5sum", "sha256sum", "stat", "file", "exiftool", "whoami", "id",
	"hostname", "uname", "date", "env", "ps", "kill", "ip", "ifconfig",
	"ping", "traceroute", "nmap", "netstat", "ss", "ufw", "iptables",
	"crontab", "chmod", "chown", "test_dia", "test_fin_dia", "test_maestro",
]

const COMANDOS_PRIORITARIOS: Array[String] = [
	"fastfetch", "screenfetch", "neofetch", "pacman", "yay", "paru",
	"elysium-update", "elysium",
	"lsb_release", "inxi", "lscpu", "free", "df", "htop",
]

## Estado de actualizaciones para pacman / yay / paru.
## Mientras sea false, `pacman -Syu` informa que el sistema está actualizado.
var _actualizacion_pendiente: bool = false
var _paquetes_pendientes: Array[String] = []
var _paquetes_instalados: Dictionary = {
	"linux": "6.12.6.arch1-1",
	"pacman": "7.0.0.r3-1",
	"bash": "5.2.037-1",
	"coreutils": "9.5-2",
	"systemd": "257.1-1",
	"plasma-desktop": "6.2.4-1",
	"kwin": "6.2.4-1",
	"dolphin": "24.08.3-1",
	"konsole": "24.08.3-1",
	"openssh": "9.9p1-2",
	"nmap": "7.95-1",
	"iproute2": "6.12.0-1",
	"curl": "8.11.1-1",
	"jq": "1.7.1-2",
	"fastfetch": "2.31.0-1",
	"htop": "3.3.0-3",
	"git": "2.47.1-1",
	"python": "3.13.1-1",
}


func configurar_actualizacion(pendiente: bool, paquetes: Array[String] = []) -> void:
	_actualizacion_pendiente = pendiente
	_paquetes_pendientes = paquetes.duplicate()


func tiene_actualizacion_pendiente() -> bool:
	return _actualizacion_pendiente


func obtener_archivos_base_vfs() -> Dictionary:
	return {
		"/etc/os-release": (
			"NAME=\"%s\"\n" % OS_NOMBRE +
			"PRETTY_NAME=\"%s\"\n" % OS_PRETTY +
			"ID=arch\n" +
			"ID_LIKE=arch\n" +
			"BUILD_ID=rolling\n" +
			"ANSI_COLOR=\"38;2;23;147;209\"\n" +
			"HOME_URL=\"https://elysium-s7.internal/\"\n" +
			"DOCUMENTATION_URL=\"https://wiki.archlinux.org/\"\n" +
			"SUPPORT_URL=\"https://bbs.archlinux.org/\"\n"
		),
		"/etc/pacman.conf": (
			"#\n# /etc/pacman.conf — Elysium OS (Sector Siete) (Arch Linux x86_64)\n#\n" +
			"[options]\nHoldPkg = pacman glibc\nArchitecture = auto\nColor\nParallelDownloads = 5\n\n" +
			"[core]\nInclude = /etc/pacman.d/mirrorlist\n\n" +
			"[extra]\nInclude = /etc/pacman.d/mirrorlist\n\n" +
			"[multilib]\nInclude = /etc/pacman.d/mirrorlist\n"
		),
		"/etc/fstab": (
			"# /etc/fstab: static file system information.\n" +
			"# <file system>        <dir>    <type>  <options>             <dump> <pass>\n" +
			"UUID=qmr-root-2026     /        ext4    rw,relatime           0      1\n" +
			"UUID=qmr-efi-2026      /boot    vfat    rw,relatime,fmask=0022 0     2\n" +
			"UUID=qmr-home-2026     /home    ext4    rw,relatime           0      2\n"
		),
		"/proc/cpuinfo": (
			"processor\t: 0\n" +
			"vendor_id\t: GenuineIntel\n" +
			"model name\t: Intel(R) Core(TM) i5-10400 CPU @ 2.90GHz\n" +
			"cpu MHz\t\t: 2904.000\n" +
			"cache size\t: 12288 KB\n" +
			"cpu cores\t: 4\n" +
			"siblings\t: 4\n"
		),
		"/proc/meminfo": (
			"MemTotal:        8388608 kB\n" +
			"MemFree:         2949120 kB\n" +
			"MemAvailable:    5033164 kB\n" +
			"Buffers:          245760 kB\n" +
			"Cached:          1835008 kB\n" +
			"SwapTotal:       2097152 kB\n" +
			"SwapFree:        2097152 kB\n"
		),
	}


func es_comando_conocido(cmd_lower: String) -> bool:
	return (
		COMANDOS_NATIVOS.has(cmd_lower)
		or COMANDOS_PRIORITARIOS.has(cmd_lower)
		or CATALOGO_ARCH.has(cmd_lower)
	)


func ejecutar_prioritario(
	cmd: String,
	args: Array[String],
	usuario: String,
	host: String,
	es_sudo: bool,
	procesos: Array[Dictionary]
) -> Variant:
	match cmd:
		"fastfetch", "neofetch":
			return _res_ok(_texto_fastfetch(usuario, host))
		"screenfetch":
			return _res_ok(_texto_screenfetch(usuario, host))
		"pacman":
			return _cmd_pacman(args, es_sudo)
		"yay", "paru":
			return _cmd_aur_helper(cmd, args)
		"elysium-update":
			return _cmd_elysium_update(args)
		"elysium":
			return _cmd_elysium(args)
		"lsb_release":
			return _cmd_lsb_release(args)
		"inxi":
			return _cmd_inxi(args, host)
		"lscpu":
			return _res_ok(_texto_lscpu())
		"free":
			return _cmd_free(args)
		"df":
			return _cmd_df(args)
		"htop":
			return _res_ok(_texto_htop(procesos))
	return null


func obtener_respuesta_catalogo(cmd: String, args: Array[String]) -> Variant:
	if not CATALOGO_ARCH.has(cmd):
		return null
	var info: Dictionary = CATALOGO_ARCH[cmd] as Dictionary
	var paquete: String = str(info.get("pkg", "core"))
	var desc: String = str(info.get("desc", "Utilidad de sistema Arch Linux"))
	var uso: String = str(info.get("uso", cmd + " [opciones]"))
	if args.has("--version") or args.has("-V"):
		return _res_ok("%s (%s) — %s\n" % [cmd, paquete, OS_PRETTY])
	if args.has("--help") or args.has("-h"):
		return _res_ok("Uso: %s\n%s\nPaquete Arch: %s\n" % [uso, desc, paquete])
	var salida: String = (
		"[Elysium OS (Sector Siete) / %s] %s — %s\n" % [paquete, cmd, desc] +
		"Uso: %s\n" % uso +
		"(Ejecución simulada en entorno sandbox de Elysium OS (Sector Siete); usa --help para referencia.)\n"
	)
	return _res_ok(salida)


func _res_ok(stdout: String) -> Dictionary:
	return {"ok": true, "stdout": stdout, "stderr": "", "eventos": []}


func _res_err(stderr: String) -> Dictionary:
	return {"ok": false, "stdout": "", "stderr": stderr, "eventos": []}


func _texto_fastfetch(usuario: String, host: String) -> String:
	var arte: PackedStringArray = PackedStringArray([
		"       /\\         %s@%s" % [usuario, host],
		"      /  \\        -------------------------",
		"     /\\   \\       OS: %s" % OS_PRETTY,
		"    /      \\      Host: Elysium OS (Sector Siete) Workstation",
		"   /   ,,   \\     Kernel: Linux %s" % KERNEL_VERSION,
		"  /   |  |  -\\    Packages: %d (pacman)" % TOTAL_PAQUETES,
		" /_-''    ''-_\\   Shell: %s" % SHELL_NOMBRE,
		"                  DE: %s" % DE_NOMBRE,
		"                  WM: %s" % WM_NOMBRE,
		"                  CPU: %s" % CPU_MODELO,
		"                  Memory: %s GiB / %s GiB (40%%)" % [RAM_USADA_GIB, RAM_TOTAL_GIB],
		"                  Disk (/): 18.4 GiB / 64.0 GiB (29%) - ext4",
	])
	return "\n".join(arte) + "\n"


func _texto_screenfetch(usuario: String, host: String) -> String:
	var arte: PackedStringArray = PackedStringArray([
		"         /\\          %s@%s" % [usuario, host],
		"        /  \\         OS: %s" % OS_NOMBRE,
		"       /\\   \\        Kernel: x86_64 Linux %s" % KERNEL_VERSION,
		"      /      \\       Packages: %d" % TOTAL_PAQUETES,
		"     /   ,,   \\      Shell: %s" % SHELL_NOMBRE,
		"    /   |  |   \\     DE: %s" % DE_NOMBRE,
		"   /_-''    ''-_\\    WM: %s" % WM_NOMBRE,
		"                     CPU: %s" % CPU_MODELO,
		"                     RAM: 3276MiB / 8192MiB",
	])
	return "\n".join(arte) + "\n"


func _cmd_pacman(args: Array[String], es_sudo: bool) -> Dictionary:
	if args.is_empty():
		return _res_err("error: no se especificó ninguna operación (use -h para ayuda)\n")
	var op: String = args[0]
	if op == "-h" or op == "--help":
		return _res_ok(
			"uso: pacman <operación> [...]\n" +
			"operaciones:\n" +
			"  pacman -Syu          sincronizar y actualizar el sistema\n" +
			"  pacman -Sy           sincronizar bases de datos\n" +
			"  pacman -S <paquete>  instalar paquete\n" +
			"  pacman -R <paquete>  eliminar paquete\n" +
			"  pacman -Q [paquete]  consultar paquetes instalados\n" +
			"  pacman -Qi <paquete> información de paquete instalado\n" +
			"  pacman -Ss <texto>   buscar en repositorios\n"
		)
	if op in ["-Q", "-Qe"]:
		var lineas: PackedStringArray = PackedStringArray()
		for k: Variant in _paquetes_instalados.keys():
			lineas.append("%s %s" % [str(k), str(_paquetes_instalados[k])])
		return _res_ok("\n".join(lineas) + "\n")
	if op == "-Qi":
		if args.size() < 2:
			return _res_err("error: indique un nombre de paquete\n")
		var pkg_i: String = args[1]
		if not _paquetes_instalados.has(pkg_i):
			return _res_err("error: no se encontró el paquete «%s»\n" % pkg_i)
		return _res_ok(
			"Nombre           : %s\n" % pkg_i +
			"Versión          : %s\n" % str(_paquetes_instalados[pkg_i]) +
			"Arquitectura     : x86_64\n" +
			"Repositorio      : core/extra (Elysium OS (Sector Siete))\n" +
			"Estado           : Instalado\n"
		)
	if op in ["-Qs", "-Ss"]:
		var filtro: String = args[1].to_lower() if args.size() >= 2 else ""
		var hallados: PackedStringArray = PackedStringArray()
		for k: Variant in _paquetes_instalados.keys():
			var ks: String = str(k)
			if filtro.is_empty() or ks.to_lower().contains(filtro):
				hallados.append("extra/%s %s [instalado]" % [ks, str(_paquetes_instalados[k])])
		if hallados.is_empty():
			return _res_ok("")
		return _res_ok("\n".join(hallados) + "\n")

	var requiere_root: bool = op.begins_with("-S") or op.begins_with("-R")
	if requiere_root and not es_sudo:
		return _res_err("error: no se puede realizar esta operación a menos que sea root (pruebe con `sudo pacman %s`).\n" % " ".join(args))

	if op == "-Sy":
		return _res_ok(
			":: Sincronizando las bases de datos de los paquetes...\n" +
			" core está actualizado\n" +
			" extra está actualizado\n" +
			" multilib está actualizado\n"
		)
	if op in ["-Syu", "-Su", "-Syyu"]:
		var salida: String = (
			":: Sincronizando las bases de datos de los paquetes...\n" +
			" core está actualizado\n" +
			" extra está actualizado\n" +
			" multilib está actualizado\n" +
			":: Iniciando actualización completa del sistema...\n"
		)
		if not _actualizacion_pendiente or _paquetes_pendientes.is_empty():
			salida += " no hay nada que hacer (el sistema operativo está actualizado)\n"
			return _res_ok(salida)
		salida += "resolviendo dependencias...\n"
		salida += "buscando conflictos entre paquetes...\n\n"
		salida += "Paquetes (%d) %s\n" % [_paquetes_pendientes.size(), "  ".join(_paquetes_pendientes)]
		salida += ":: ¿Continuar con la instalación? [S/n] S\n"
		for p: String in _paquetes_pendientes:
			salida += " descargando %s...\n instalando %s...\n" % [p, p]
		_actualizacion_pendiente = false
		_paquetes_pendientes.clear()
		salida += ":: Actualización completada correctamente.\n"
		return _res_ok(salida)
	if op == "-S":
		if args.size() < 2:
			return _res_err("error: no se especificaron objetivos\n")
		var pkg: String = args[1]
		if _paquetes_instalados.has(pkg):
			return _res_ok("advertencia: %s-%s está actualizado -- reinstalándolo\n:: No se realizaron cambios.\n" % [pkg, str(_paquetes_instalados[pkg])])
		_paquetes_instalados[pkg] = "1.0.0-1"
		return _res_ok("resolviendo dependencias...\n:: Instalando %s (1.0.0-1)...\n:: Transacción completada.\n" % pkg)
	if op == "-R" or op == "-Rs":
		if args.size() < 2:
			return _res_err("error: no se especificaron objetivos\n")
		var pkg_r: String = args[1]
		if not _paquetes_instalados.has(pkg_r):
			return _res_err("error: no se encontró el objetivo: %s\n" % pkg_r)
		_paquetes_instalados.erase(pkg_r)
		return _res_ok(":: Eliminando %s...\n:: Transacción completada.\n" % pkg_r)
	return _res_err("error: opción no reconocida «%s»\n" % op)


func _cmd_elysium(args: Array[String]) -> Dictionary:
	if not args.is_empty() and args[0] == "update":
		var resto: Array[String] = []
		for i: int in range(1, args.size()):
			resto.append(args[i])
		return _cmd_elysium_update(resto)
	if args.is_empty() or args.has("--help") or args.has("-h"):
		return _res_ok(
			"uso: elysium <subcomando> [opciones]\n" +
			"subcomandos:\n" +
			"  update    verifica e instala actualizaciones del sistema (alias: elysium-update)\n"
		)
	return _res_err("elysium: subcomando no reconocido «%s» (usa: elysium update)\n" % args[0])


func _cmd_elysium_update(args: Array[String]) -> Dictionary:
	if args.has("--help") or args.has("-h"):
		return _res_ok(
			"uso: elysium-update [--help]\n" +
			"alias: elysium update\n" +
			"Verifica e instala actualizaciones del sistema Elysium OS (envuelve pacman -Syu).\n"
		)
	var cabecera: String = ":: [Elysium OS] Verificando actualizaciones del sistema (core, extra, multilib)...\n"
	var habia_pendientes: bool = _actualizacion_pendiente and not _paquetes_pendientes.is_empty()
	var res: Dictionary = _cmd_pacman(["-Syu"], true)
	var salida: String = cabecera + str(res.get("stdout", ""))
	if not habia_pendientes:
		salida += ":: No hay actualizaciones pendientes. El sistema operativo está actualizado.\n"
	res["stdout"] = salida
	return res


func _cmd_aur_helper(cmd: String, args: Array[String]) -> Dictionary:
	if args.is_empty() or args.has("-Syu") or args.has("-Su"):
		var res: Dictionary = _cmd_pacman(["-Syu"], true)
		var out: String = str(res["stdout"]) + ":: Buscando actualizaciones en AUR...\n no hay nada que hacer\n"
		res["stdout"] = out
		return res
	if args[0] == "-Ss":
		return _cmd_pacman(args, false)
	return _res_ok("[%s] Helper AUR de Arch Linux simulado en %s. Usa `%s -Syu` o `pacman -h`.\n" % [cmd, OS_PRETTY, cmd])


func _cmd_lsb_release(args: Array[String]) -> Dictionary:
	if args.has("-i"):
		return _res_ok("Distributor ID:\t%s\n" % OS_NOMBRE)
	if args.has("-d"):
		return _res_ok("Description:\t%s\n" % OS_PRETTY)
	if args.has("-r"):
		return _res_ok("Release:\trolling\n")
	if args.has("-c"):
		return _res_ok("Codename:\tquimera\n")
	return _res_ok(
		"LSB Version:\t1.4\n" +
		"Distributor ID:\t%s\n" % OS_NOMBRE +
		"Description:\t%s\n" % OS_PRETTY +
		"Release:\trolling\n" +
		"Codename:\tquimera\n"
	)


func _cmd_inxi(args: Array[String], host: String) -> Dictionary:
	var corto: bool = args.has("-b") and not args.has("-F")
	if corto:
		return _res_ok(
			"System:    Host: %s Kernel: %s arch: x86_64 bits: 64 Desktop: %s\n" % [host, KERNEL_VERSION, DE_NOMBRE] +
			"CPU:       Info: quad core Intel Core i5-10400 speed: 2904 MHz\n" +
			"Memory:    total: 8.00 GiB available: 4.80 GiB used: 3.20 GiB (40.0%)\n"
		)
	return _res_ok(
		"System:\n" +
		"  Host: %s Kernel: %s arch: x86_64 bits: 64\n" % [host, KERNEL_VERSION] +
		"  Desktop: %s wm: %s Distro: %s\n" % [DE_NOMBRE, WM_NOMBRE, OS_PRETTY] +
		"CPU:\n" +
		"  Info: quad core model: Intel Core i5-10400 bits: 64 speed: 2904 MHz\n" +
		"Memory:\n" +
		"  System RAM: total: 8.00 GiB available: 4.80 GiB used: 3.20 GiB (40.0%)\n" +
		"Drives:\n" +
		"  Local Storage: total: 64.00 GiB used: 18.40 GiB (28.8%)\n"
	)


func _texto_lscpu() -> String:
	return (
		"Architecture:            x86_64\n" +
		"CPU op-mode(s):          32-bit, 64-bit\n" +
		"CPU(s):                  4\n" +
		"Model name:              Intel(R) Core(TM) i5-10400 CPU @ 2.90GHz\n" +
		"Thread(s) per core:      1\n" +
		"Core(s) per socket:      4\n" +
		"CPU MHz:                 2904.000\n" +
		"L3 cache:                12 MiB\n"
	)


func _cmd_free(args: Array[String]) -> Dictionary:
	if args.has("-m"):
		return _res_ok(
			"               total        used        free      shared  buff/cache   available\n" +
			"Mem:            8192        3276        2880         210        2036        4916\n" +
			"Swap:           2048           0        2048\n"
		)
	if args.has("-b"):
		return _res_ok(
			"               total        used        free      shared  buff/cache   available\n" +
			"Mem:      8589934592  3435973836  3019898880   220200960  2134061876  5153960756\n" +
			"Swap:     2147483648           0  2147483648\n"
		)
	return _res_ok(
		"               total        used        free      shared  buff/cache   available\n" +
		"Mem:           8.0Gi       3.2Gi       2.8Gi       210Mi       2.0Gi       4.8Gi\n" +
		"Swap:          2.0Gi          0B       2.0Gi\n"
	)


func _cmd_df(args: Array[String]) -> Dictionary:
	if args.has("-T") or args.has("-Th"):
		return _res_ok(
			"S.ficheros     Tipo     Tamaño Usados  Disp Uso% Montado en\n" +
			"/dev/sda2      ext4        64G    19G   45G  29% /\n" +
			"/dev/sda1      vfat       512M    64M  448M  13% /boot\n" +
			"tmpfs          tmpfs      4.0G   120M  3.9G   3% /tmp\n"
		)
	return _res_ok(
		"S.ficheros     Tamaño Usados  Disp Uso% Montado en\n" +
		"/dev/sda2         64G    19G   45G  29% /\n" +
		"/dev/sda1        512M    64M  448M  13% /boot\n" +
		"tmpfs            4.0G   120M  3.9G   3% /tmp\n"
	)


func _texto_htop(procesos: Array[Dictionary]) -> String:
	var out: PackedStringArray = PackedStringArray([
		"  CPU[||||||                      18.4%]   Mem[|||||||||||||         3.2G/8.0G]",
		"  Swp[                             0K/2.0G]  Tasks: %d, 1 running" % maxi(procesos.size(), 4),
		"  PID   USER      CPU%   MEM%  COMMAND",
	])
	if procesos.is_empty():
		out.append("    1   root       0.1    0.2  /sbin/init")
		out.append("  412   root       0.8    1.9  /usr/bin/kwin_wayland")
		out.append("  518   soporte    1.4    3.6  /usr/bin/plasmashell")
		out.append("  842   soporte    0.3    0.4  /bin/bash")
	else:
		var limite: int = mini(procesos.size(), 12)
		for i: int in range(limite):
			var p: Dictionary = procesos[i]
			out.append("  %5s %-9s %4s   %4s  %s" % [
				str(p.get("pid", 100 + i)),
				str(p.get("user", "root")),
				str(p.get("cpu", "0.2")),
				str(p.get("mem", "0.5")),
				str(p.get("cmd", "/usr/bin/daemon")),
			])
	return "\n".join(out) + "\n"


## Catálogo Sección C: Arch / Coreutils / Texto / Compresión / Sistema / Redes / Ciberseguridad
const CATALOGO_ARCH: Dictionary = {
	# C.1 Arch Linux, pacman y AUR
	"makepkg": {"pkg": "pacman", "desc": "Construye paquetes Arch a partir de un PKGBUILD", "uso": "makepkg [-si]"},
	"pacman-key": {"pkg": "pacman", "desc": "Administra el llavero GPG de pacman", "uso": "pacman-key [--init|--populate]"},
	"pacman-mirrors": {"pkg": "pacman-contrib", "desc": "Gestiona espejos de repositorios", "uso": "pacman-mirrors --status"},
	"pacman-db-upgrade": {"pkg": "pacman", "desc": "Actualiza el formato de la base local de pacman", "uso": "pacman-db-upgrade"},
	"pactree": {"pkg": "pacman-contrib", "desc": "Muestra el árbol de dependencias de un paquete", "uso": "pactree <paquete>"},
	"pacdiff": {"pkg": "pacman-contrib", "desc": "Utilidad para fusionar archivos .pacnew/.pacsave", "uso": "pacdiff"},
	"paclist": {"pkg": "pacman-contrib", "desc": "Lista paquetes instalados de un repositorio", "uso": "paclist <repo>"},
	"paclog": {"pkg": "pacutils", "desc": "Consulta el registro /var/log/pacman.log", "uso": "paclog"},
	"pacsearch": {"pkg": "pacman-contrib", "desc": "Busca paquetes con colores en repositorios", "uso": "pacsearch <texto>"},
	"pacsort": {"pkg": "pacman-contrib", "desc": "Ordena nombres y versiones de paquetes Arch", "uso": "pacsort"},
	"checkupdates": {"pkg": "pacman-contrib", "desc": "Comprueba actualizaciones sin modificar la BD local", "uso": "checkupdates"},
	"rankmirrors": {"pkg": "pacman-contrib", "desc": "Ordena mirrors por velocidad de respuesta", "uso": "rankmirrors <archivo>"},
	"paccache": {"pkg": "pacman-contrib", "desc": "Limpia la caché de paquetes de pacman", "uso": "paccache -r"},
	"pkgfile": {"pkg": "pkgfile", "desc": "Busca qué paquete contiene un archivo específico", "uso": "pkgfile <archivo>"},
	"namcap": {"pkg": "namcap", "desc": "Analizador estático de PKGBUILD y paquetes .pkg.tar", "uso": "namcap <PKGBUILD>"},
	"reflector": {"pkg": "reflector", "desc": "Obtiene y filtra el mirrorlist oficial de Arch", "uso": "reflector --latest 10"},
	"mkinitcpio": {"pkg": "mkinitcpio", "desc": "Genera la imagen initramfs en Arch Linux", "uso": "mkinitcpio -P"},
	"arch-chroot": {"pkg": "arch-install-scripts", "desc": "Chroot preparado para instalación/rescate Arch", "uso": "arch-chroot <dir>"},
	"pacstrap": {"pkg": "arch-install-scripts", "desc": "Instala paquetes base en un nuevo sistema Arch", "uso": "pacstrap /mnt base"},
	"genfstab": {"pkg": "arch-install-scripts", "desc": "Genera /etc/fstab a partir de montajes activos", "uso": "genfstab -U /mnt"},
	"archlinux-java": {"pkg": "java-runtime-common", "desc": "Gestiona la versión activa de Java en Arch", "uso": "archlinux-java status"},
	"downgrade": {"pkg": "downgrade", "desc": "Revierte un paquete a una versión anterior", "uso": "downgrade <paquete>"},
	"expac": {"pkg": "expac", "desc": "Extrae información formateada de la BD de pacman", "uso": "expac '%n %v'"},

	# C.2 GNU Coreutils y utilidades de archivo / shell
	"basename": {"pkg": "coreutils", "desc": "Elimina el directorio y sufijo de una ruta", "uso": "basename <ruta>"},
	"dirname": {"pkg": "coreutils", "desc": "Extrae la ruta del directorio padre", "uso": "dirname <ruta>"},
	"readlink": {"pkg": "coreutils", "desc": "Muestra el destino de un enlace simbólico", "uso": "readlink -f <ruta>"},
	"realpath": {"pkg": "coreutils", "desc": "Imprime la ruta absoluta resuelta", "uso": "realpath <ruta>"},
	"ln": {"pkg": "coreutils", "desc": "Crea enlaces duros o simbólicos", "uso": "ln -s <origen> <destino>"},
	"read": {"pkg": "bash", "desc": "Lee una línea de entrada estándar en variables", "uso": "read <var>"},
	"printf": {"pkg": "coreutils", "desc": "Imprime datos formateados en consola", "uso": "printf <fmt> [args]"},
	"tee": {"pkg": "coreutils", "desc": "Lee stdin y escribe en stdout y archivos", "uso": "tee [-a] <archivo>"},
	"seq": {"pkg": "coreutils", "desc": "Imprime una secuencia numérica", "uso": "seq [inicio] <fin>"},
	"yes": {"pkg": "coreutils", "desc": "Emite repetidamente una cadena", "uso": "yes [texto]"},
	"true": {"pkg": "coreutils", "desc": "Devuelve estado de salida 0", "uso": "true"},
	"false": {"pkg": "coreutils", "desc": "Devuelve estado de salida 1", "uso": "false"},
	"sleep": {"pkg": "coreutils", "desc": "Retrasa la ejecución por el tiempo indicado", "uso": "sleep <seg>"},
	"test": {"pkg": "coreutils", "desc": "Evalúa expresiones condicionales", "uso": "test <expresión>"},
	"[": {"pkg": "coreutils", "desc": "Alias sintáctico de test", "uso": "[ <expresión> ]"},
	"expr": {"pkg": "coreutils", "desc": "Evalúa expresiones aritméticas o de cadena", "uso": "expr <expr>"},
	"bc": {"pkg": "bc", "desc": "Calculadora de precisión arbitraria", "uso": "bc [-l]"},
	"dc": {"pkg": "bc", "desc": "Calculadora en notación polaca inversa", "uso": "dc"},
	"shuf": {"pkg": "coreutils", "desc": "Genera permutaciones aleatorias", "uso": "shuf <archivo>"},
	"split": {"pkg": "coreutils", "desc": "Divide un archivo en partes más pequeñas", "uso": "split -l 100 <archivo>"},
	"csplit": {"pkg": "coreutils", "desc": "Divide un archivo según líneas de contexto", "uso": "csplit <archivo> <patrón>"},
	"paste": {"pkg": "coreutils", "desc": "Une líneas de archivos en columnas", "uso": "paste <f1> <f2>"},
	"join": {"pkg": "coreutils", "desc": "Combina líneas por un campo común", "uso": "join <f1> <f2>"},
	"comm": {"pkg": "coreutils", "desc": "Compara dos archivos ordenados línea a línea", "uso": "comm <f1> <f2>"},
	"cmp": {"pkg": "diffutils", "desc": "Compara dos archivos byte a byte", "uso": "cmp <f1> <f2>"},
	"fold": {"pkg": "coreutils", "desc": "Ajusta el ancho de línea de un texto", "uso": "fold -w 80 <archivo>"},
	"fmt": {"pkg": "coreutils", "desc": "Reformatea párrafos de texto plano", "uso": "fmt <archivo>"},
	"nl": {"pkg": "coreutils", "desc": "Numera las líneas de un archivo", "uso": "nl <archivo>"},
	"od": {"pkg": "coreutils", "desc": "Volcado octal/hexadecimal de archivos", "uso": "od -tx1 <archivo>"},
	"hexdump": {"pkg": "util-linux", "desc": "Muestra contenido de archivos en hexadecimal", "uso": "hexdump -C <archivo>"},
	"xxd": {"pkg": "vim", "desc": "Crea o revierte un volcado hexadecimal", "uso": "xxd <archivo>"},
	"rev": {"pkg": "util-linux", "desc": "Invierte los caracteres de cada línea", "uso": "rev <archivo>"},
	"tac": {"pkg": "coreutils", "desc": "Concatena e imprime archivos en orden inverso", "uso": "tac <archivo>"},
	"iconv": {"pkg": "glibc", "desc": "Convierte codificación de caracteres", "uso": "iconv -f <orig> -t <dest>"},
	"dos2unix": {"pkg": "dos2unix", "desc": "Convierte saltos de línea CRLF a LF", "uso": "dos2unix <archivo>"},
	"unix2dos": {"pkg": "dos2unix", "desc": "Convierte saltos de línea LF a CRLF", "uso": "unix2dos <archivo>"},
	"expand": {"pkg": "coreutils", "desc": "Convierte tabuladores en espacios", "uso": "expand <archivo>"},
	"unexpand": {"pkg": "coreutils", "desc": "Convierte espacios en tabuladores", "uso": "unexpand <archivo>"},
	"truncate": {"pkg": "coreutils", "desc": "Reduce o extiende el tamaño de un archivo", "uso": "truncate -s 0 <archivo>"},
	"shred": {"pkg": "coreutils", "desc": "Sobrescribe un archivo para dificultar recuperación", "uso": "shred -u <archivo>"},
	"install": {"pkg": "coreutils", "desc": "Copia archivos y establece permisos", "uso": "install -m 755 <orig> <dest>"},
	"mktemp": {"pkg": "coreutils", "desc": "Crea un archivo o directorio temporal seguro", "uso": "mktemp"},
	"sync": {"pkg": "coreutils", "desc": "Sincroniza cachés de escritura con el disco", "uso": "sync"},
	"dir": {"pkg": "coreutils", "desc": "Lista contenido de directorios (similar a ls)", "uso": "dir [ruta]"},
	"vdir": {"pkg": "coreutils", "desc": "Lista contenido detallado (similar a ls -l)", "uso": "vdir [ruta]"},
	"pathchk": {"pkg": "coreutils", "desc": "Comprueba validez y portabilidad de rutas", "uso": "pathchk <ruta>"},
	"nproc": {"pkg": "coreutils", "desc": "Muestra el número de unidades de CPU disponibles", "uso": "nproc"},
	"users": {"pkg": "coreutils", "desc": "Lista usuarios con sesión iniciada", "uso": "users"},
	"who": {"pkg": "coreutils", "desc": "Muestra quién está conectado al sistema", "uso": "who"},
	"w": {"pkg": "procps-ng", "desc": "Muestra usuarios activos y su proceso actual", "uso": "w"},
	"last": {"pkg": "util-linux", "desc": "Historial de inicios de sesión recientes", "uso": "last"},
	"lastb": {"pkg": "util-linux", "desc": "Historial de intentos fallidos de inicio de sesión", "uso": "lastb"},
	"groups": {"pkg": "coreutils", "desc": "Muestra los grupos a los que pertenece un usuario", "uso": "groups [usuario]"},
	"getent": {"pkg": "glibc", "desc": "Consulta entradas de bases NSS (passwd, group, hosts)", "uso": "getent <db> [clave]"},
	"su": {"pkg": "util-linux", "desc": "Cambia de usuario en la sesión actual", "uso": "su - [usuario]"},
	"sudo": {"pkg": "sudo", "desc": "Ejecuta una orden con privilegios de otro usuario", "uso": "sudo <comando>"},
	"passwd": {"pkg": "shadow", "desc": "Cambia la contraseña de un usuario", "uso": "passwd [usuario]"},
	"chpasswd": {"pkg": "shadow", "desc": "Actualiza contraseñas en lote", "uso": "chpasswd"},
	"useradd": {"pkg": "shadow", "desc": "Crea un nuevo usuario del sistema", "uso": "useradd -m <usuario>"},
	"userdel": {"pkg": "shadow", "desc": "Elimina una cuenta de usuario", "uso": "userdel <usuario>"},
	"usermod": {"pkg": "shadow", "desc": "Modifica atributos de un usuario existente", "uso": "usermod -aG <grupo> <usuario>"},
	"groupadd": {"pkg": "shadow", "desc": "Crea un nuevo grupo del sistema", "uso": "groupadd <grupo>"},
	"groupdel": {"pkg": "shadow", "desc": "Elimina un grupo existente", "uso": "groupdel <grupo>"},
	"groupmod": {"pkg": "shadow", "desc": "Modifica un grupo existente", "uso": "groupmod <grupo>"},
	"visudo": {"pkg": "sudo", "desc": "Edita /etc/sudoers con validación de sintaxis", "uso": "visudo"},
	"umask": {"pkg": "bash", "desc": "Muestra o define la máscara de permisos por defecto", "uso": "umask [valor]"},
	"chroot": {"pkg": "coreutils", "desc": "Ejecuta un comando con otro directorio raíz", "uso": "chroot <dir> [cmd]"},
	"nohup": {"pkg": "coreutils", "desc": "Ejecuta un comando inmune a señales HUP", "uso": "nohup <cmd> &"},
	"nice": {"pkg": "coreutils", "desc": "Ejecuta un proceso con prioridad modificada", "uso": "nice -n 10 <cmd>"},
	"renice": {"pkg": "util-linux", "desc": "Altera la prioridad de procesos activos", "uso": "renice <prio> -p <pid>"},
	"timeout": {"pkg": "coreutils", "desc": "Ejecuta un comando con límite de tiempo", "uso": "timeout 5s <cmd>"},
	"watch": {"pkg": "procps-ng", "desc": "Ejecuta periódicamente un comando mostrando cambios", "uso": "watch -n 2 <cmd>"},
	"xargs": {"pkg": "findutils", "desc": "Construye y ejecuta comandos desde stdin", "uso": "xargs <cmd>"},
	"which": {"pkg": "which", "desc": "Muestra la ruta completa de un ejecutable", "uso": "which <cmd>"},
	"whereis": {"pkg": "util-linux", "desc": "Localiza binarios, fuentes y páginas man", "uso": "whereis <cmd>"},
	"type": {"pkg": "bash", "desc": "Indica cómo interpreta bash un comando", "uso": "type <cmd>"},
	"command": {"pkg": "bash", "desc": "Ejecuta un comando ignorando funciones o alias", "uso": "command -v <cmd>"},
	"alias": {"pkg": "bash", "desc": "Define o lista alias de la shell", "uso": "alias [nombre=valor]"},
	"unalias": {"pkg": "bash", "desc": "Elimina un alias definido", "uso": "unalias <nombre>"},
	"export": {"pkg": "bash", "desc": "Exporta variables al entorno de subprocesos", "uso": "export VAR=valor"},
	"unset": {"pkg": "bash", "desc": "Elimina variables o funciones de la shell", "uso": "unset <VAR>"},
	"source": {"pkg": "bash", "desc": "Ejecuta comandos de un archivo en la shell actual", "uso": "source <archivo>"},
	"man": {"pkg": "man-db", "desc": "Muestra manuales de referencia del sistema", "uso": "man <comando>"},
	"info": {"pkg": "texinfo", "desc": "Lee documentación en formato GNU Info", "uso": "info <tema>"},
	"whatis": {"pkg": "man-db", "desc": "Muestra descripciones breves de páginas man", "uso": "whatis <cmd>"},
	"apropos": {"pkg": "man-db", "desc": "Busca páginas man por palabra clave", "uso": "apropos <texto>"},
	"help": {"pkg": "bash", "desc": "Muestra ayuda sobre comandos internos de bash", "uso": "help [builtin]"},

	# C.3 Texto, datos y scripting
	"sed": {"pkg": "sed", "desc": "Editor de flujo para filtrar y transformar texto", "uso": "sed 's/a/b/g' <archivo>"},
	"jq": {"pkg": "jq", "desc": "Procesador ligero de JSON por línea de comandos", "uso": "jq '.' <archivo.json>"},
	"yq": {"pkg": "yq", "desc": "Procesador de YAML/JSON/XML en consola", "uso": "yq '.' <archivo.yaml>"},
	"egrep": {"pkg": "grep", "desc": "Búsqueda con expresiones regulares extendidas", "uso": "egrep <patrón> <archivo>"},
	"fgrep": {"pkg": "grep", "desc": "Búsqueda de cadenas literales fijas", "uso": "fgrep <texto> <archivo>"},
	"rg": {"pkg": "ripgrep", "desc": "Buscador recursivo ultrarrápido (ripgrep)", "uso": "rg <patrón> [ruta]"},
	"ag": {"pkg": "the_silver_searcher", "desc": "Buscador rápido de código (Silver Searcher)", "uso": "ag <patrón>"},
	"fd": {"pkg": "fd", "desc": "Alternativa rápida y simple a find", "uso": "fd <patrón>"},
	"bat": {"pkg": "bat", "desc": "Clon de cat con resaltado de sintaxis", "uso": "bat <archivo>"},
	"fzf": {"pkg": "fzf", "desc": "Buscador difuso interactivo en terminal", "uso": "fzf"},
	"less": {"pkg": "less", "desc": "Paginador para visualizar texto extenso", "uso": "less <archivo>"},
	"more": {"pkg": "util-linux", "desc": "Paginador clásico de archivos de texto", "uso": "more <archivo>"},
	"most": {"pkg": "most", "desc": "Paginador avanzado con soporte multi-ventana", "uso": "most <archivo>"},
	"vim": {"pkg": "vim", "desc": "Editor modal de texto en terminal", "uso": "vim <archivo>"},
	"vi": {"pkg": "vi", "desc": "Editor clásico estándar POSIX", "uso": "vi <archivo>"},
	"nano": {"pkg": "nano", "desc": "Editor de texto simple y amigable", "uso": "nano <archivo>"},
	"emacs": {"pkg": "emacs", "desc": "Editor extensible GNU Emacs", "uso": "emacs [archivo]"},
	"nvim": {"pkg": "neovim", "desc": "Editor modal moderno basado en Vim", "uso": "nvim <archivo>"},
	"micro": {"pkg": "micro", "desc": "Editor de terminal con atajos modernos", "uso": "micro <archivo>"},
	"python": {"pkg": "python", "desc": "Intérprete Python 3 de Arch Linux", "uso": "python [script.py]"},
	"python3": {"pkg": "python", "desc": "Intérprete Python 3", "uso": "python3 [script.py]"},
	"perl": {"pkg": "perl", "desc": "Intérprete de lenguaje Perl", "uso": "perl [script.pl]"},
	"ruby": {"pkg": "ruby", "desc": "Intérprete de lenguaje Ruby", "uso": "ruby [script.rb]"},
	"node": {"pkg": "nodejs", "desc": "Entorno de ejecución JavaScript Node.js", "uso": "node [script.js]"},
	"bash": {"pkg": "bash", "desc": "Intérprete Bourne-Again SHell", "uso": "bash [script.sh]"},
	"sh": {"pkg": "bash", "desc": "Shell estándar POSIX", "uso": "sh [script.sh]"},
	"zsh": {"pkg": "zsh", "desc": "Shell interactiva avanzada", "uso": "zsh"},
	"fish": {"pkg": "fish", "desc": "Shell interactiva con autocompletado nativo", "uso": "fish"},
	"lua": {"pkg": "lua", "desc": "Intérprete ligero Lua", "uso": "lua [script.lua]"},
	"git": {"pkg": "git", "desc": "Control de versiones distribuido", "uso": "git <status|log|diff|...>"},
	"patch": {"pkg": "patch", "desc": "Aplica diferencias (diff) a archivos fuente", "uso": "patch < archivo.patch"},

	# C.4 Compresión y empaquetado
	"tar": {"pkg": "tar", "desc": "Archiva y extrae archivos .tar/.tar.gz/.tar.zst", "uso": "tar -xf <archivo>"},
	"gzip": {"pkg": "gzip", "desc": "Comprime archivos en formato .gz", "uso": "gzip <archivo>"},
	"gunzip": {"pkg": "gzip", "desc": "Descomprime archivos .gz", "uso": "gunzip <archivo.gz>"},
	"zcat": {"pkg": "gzip", "desc": "Muestra contenido de archivos .gz sin descomprimir", "uso": "zcat <archivo.gz>"},
	"zgrep": {"pkg": "gzip", "desc": "Busca texto dentro de archivos .gz", "uso": "zgrep <patrón> <archivo.gz>"},
	"bzip2": {"pkg": "bzip2", "desc": "Comprime archivos en formato .bz2", "uso": "bzip2 <archivo>"},
	"bunzip2": {"pkg": "bzip2", "desc": "Descomprime archivos .bz2", "uso": "bunzip2 <archivo.bz2>"},
	"xz": {"pkg": "xz", "desc": "Compresión de alta ratio en formato .xz", "uso": "xz <archivo>"},
	"unxz": {"pkg": "xz", "desc": "Descomprime archivos .xz", "uso": "unxz <archivo.xz>"},
	"zstd": {"pkg": "zstd", "desc": "Compresión rápida usada por Arch Linux (.zst)", "uso": "zstd <archivo>"},
	"unzstd": {"pkg": "zstd", "desc": "Descomprime archivos .zst", "uso": "unzstd <archivo.zst>"},
	"zip": {"pkg": "zip", "desc": "Empaqueta y comprime en formato .zip", "uso": "zip <salida.zip> <archivos>"},
	"unzip": {"pkg": "unzip", "desc": "Extrae archivos .zip", "uso": "unzip <archivo.zip>"},
	"7z": {"pkg": "7zip", "desc": "Archivador multiformato de alta compresión", "uso": "7z x <archivo>"},
	"rar": {"pkg": "rar", "desc": "Comprime en formato .rar", "uso": "rar a <salida.rar> <archivos>"},
	"unrar": {"pkg": "unrar", "desc": "Extrae archivos .rar", "uso": "unrar x <archivo.rar>"},
	"cpio": {"pkg": "cpio", "desc": "Copia archivos hacia/desde archivos cpio", "uso": "cpio -id < <archivo>"},
	"ar": {"pkg": "binutils", "desc": "Crea, modifica y extrae archivos binarios .a", "uso": "ar -t <archivo>"},

	# C.5 Sistema, hardware y systemd
	"systemctl": {"pkg": "systemd", "desc": "Controla servicios y unidades de systemd", "uso": "systemctl status <unidad>"},
	"journalctl": {"pkg": "systemd", "desc": "Consulta registros del diario de systemd", "uso": "journalctl -u <unidad>"},
	"hostnamectl": {"pkg": "systemd", "desc": "Consulta o cambia el hostname del sistema", "uso": "hostnamectl"},
	"timedatectl": {"pkg": "systemd", "desc": "Gestiona fecha, hora y zona horaria", "uso": "timedatectl"},
	"localectl": {"pkg": "systemd", "desc": "Consulta o cambia configuración regional y teclado", "uso": "localectl"},
	"loginctl": {"pkg": "systemd", "desc": "Inspecciona sesiones y usuarios en systemd-logind", "uso": "loginctl list-sessions"},
	"coredumpctl": {"pkg": "systemd", "desc": "Recupera volcados de memoria de procesos", "uso": "coredumpctl list"},
	"systemd-analyze": {"pkg": "systemd", "desc": "Analiza tiempos de arranque de systemd", "uso": "systemd-analyze blame"},
	"systemd-escape": {"pkg": "systemd", "desc": "Escapa nombres de rutas para unidades systemd", "uso": "systemd-escape <texto>"},
	"udevadm": {"pkg": "systemd", "desc": "Herramienta de diagnóstico y reglas udev", "uso": "udevadm info"},
	"lsblk": {"pkg": "util-linux", "desc": "Lista dispositivos de bloque y particiones", "uso": "lsblk -f"},
	"blkid": {"pkg": "util-linux", "desc": "Muestra UUID y tipo de sistema de archivos", "uso": "blkid"},
	"fdisk": {"pkg": "util-linux", "desc": "Gestiona tablas de particiones MBR/GPT", "uso": "fdisk -l"},
	"parted": {"pkg": "parted", "desc": "Editor de particiones de disco", "uso": "parted -l"},
	"gdisk": {"pkg": "gptfdisk", "desc": "Editor interactivo de tablas GPT", "uso": "gdisk -l <disco>"},
	"mkfs": {"pkg": "util-linux", "desc": "Crea un sistema de archivos en una partición", "uso": "mkfs.ext4 <disp>"},
	"fsck": {"pkg": "util-linux", "desc": "Verifica y repara sistemas de archivos", "uso": "fsck <disp>"},
	"mount": {"pkg": "util-linux", "desc": "Monta un sistema de archivos", "uso": "mount <disp> <dir>"},
	"umount": {"pkg": "util-linux", "desc": "Desmonta un sistema de archivos", "uso": "umount <dir>"},
	"findmnt": {"pkg": "util-linux", "desc": "Muestra el árbol de puntos de montaje", "uso": "findmnt"},
	"du": {"pkg": "coreutils", "desc": "Estima el espacio ocupado por archivos/carpetas", "uso": "du -sh <ruta>"},
	"lsusb": {"pkg": "usbutils", "desc": "Lista buses y dispositivos USB conectados", "uso": "lsusb"},
	"lspci": {"pkg": "pciutils", "desc": "Lista dispositivos PCI del sistema", "uso": "lspci"},
	"lshw": {"pkg": "lshw", "desc": "Informe detallado de hardware del equipo", "uso": "lshw -short"},
	"dmidecode": {"pkg": "dmidecode", "desc": "Lee tablas SMBIOS/DMI del firmware", "uso": "dmidecode -t system"},
	"hwinfo": {"pkg": "hwinfo", "desc": "Sondeo detallado de componentes de hardware", "uso": "hwinfo --short"},
	"dmesg": {"pkg": "util-linux", "desc": "Muestra mensajes del buffer del kernel", "uso": "dmesg | tail"},
	"uptime": {"pkg": "procps-ng", "desc": "Tiempo encendido y carga media del sistema", "uso": "uptime"},
	"top": {"pkg": "procps-ng", "desc": "Monitor clásico de procesos en tiempo real", "uso": "top"},
	"btop": {"pkg": "btop", "desc": "Monitor de recursos moderno en terminal", "uso": "btop"},
	"atop": {"pkg": "atop", "desc": "Monitor avanzado de carga y procesos", "uso": "atop"},
	"glances": {"pkg": "glances", "desc": "Monitor integral de sistema escrito en Python", "uso": "glances"},
	"vmstat": {"pkg": "procps-ng", "desc": "Estadísticas de memoria virtual, CPU e I/O", "uso": "vmstat"},
	"iostat": {"pkg": "sysstat", "desc": "Estadísticas de entrada/salida de discos y CPU", "uso": "iostat"},
	"mpstat": {"pkg": "sysstat", "desc": "Estadísticas por procesador", "uso": "mpstat"},
	"sar": {"pkg": "sysstat", "desc": "Recolección e informes de actividad del sistema", "uso": "sar"},
	"pidof": {"pkg": "procps-ng", "desc": "Devuelve el PID de un proceso por nombre", "uso": "pidof <nombre>"},
	"pgrep": {"pkg": "procps-ng", "desc": "Busca procesos por nombre u atributos", "uso": "pgrep -a <patrón>"},
	"pkill": {"pkg": "procps-ng", "desc": "Envía señales a procesos por nombre", "uso": "pkill <nombre>"},
	"killall": {"pkg": "psmisc", "desc": "Termina procesos coincidentes por nombre exacto", "uso": "killall <nombre>"},
	"jobs": {"pkg": "bash", "desc": "Lista tareas en segundo plano de la shell", "uso": "jobs"},
	"bg": {"pkg": "bash", "desc": "Reanuda una tarea detenida en segundo plano", "uso": "bg [%n]"},
	"fg": {"pkg": "bash", "desc": "Trae una tarea al primer plano", "uso": "fg [%n]"},
	"disown": {"pkg": "bash", "desc": "Desvincula tareas activas de la shell", "uso": "disown"},
	"strace": {"pkg": "strace", "desc": "Rastrea llamadas al sistema de un proceso", "uso": "strace <cmd>"},
	"ltrace": {"pkg": "ltrace", "desc": "Rastrea llamadas a librerías dinámicas", "uso": "ltrace <cmd>"},
	"lsof": {"pkg": "lsof", "desc": "Lista archivos y sockets abiertos por procesos", "uso": "lsof -i"},
	"fuser": {"pkg": "psmisc", "desc": "Identifica procesos usando un archivo o puerto", "uso": "fuser -v <ruta>"},
	"at": {"pkg": "at", "desc": "Programa una tarea única para ejecutarse luego", "uso": "at <hora>"},
	"atq": {"pkg": "at", "desc": "Lista tareas pendientes en la cola de at", "uso": "atq"},
	"atrm": {"pkg": "at", "desc": "Elimina una tarea programada con at", "uso": "atrm <id>"},
	"shutdown": {"pkg": "systemd", "desc": "Programa apagado o reinicio del sistema", "uso": "shutdown -h now"},
	"reboot": {"pkg": "systemd", "desc": "Reinicia el sistema", "uso": "reboot"},
	"poweroff": {"pkg": "systemd", "desc": "Apaga el equipo de forma segura", "uso": "poweroff"},
	"halt": {"pkg": "systemd", "desc": "Detiene el sistema operativo", "uso": "halt"},
	"modprobe": {"pkg": "kmod", "desc": "Carga o descarga módulos del kernel Linux", "uso": "modprobe <módulo>"},
	"lsmod": {"pkg": "kmod", "desc": "Lista módulos cargados actualmente en el kernel", "uso": "lsmod"},
	"rmmod": {"pkg": "kmod", "desc": "Descarga un módulo del kernel", "uso": "rmmod <módulo>"},
	"insmod": {"pkg": "kmod", "desc": "Inserta un módulo .ko en el kernel", "uso": "insmod <archivo.ko>"},
	"sysctl": {"pkg": "procps-ng", "desc": "Lee o modifica parámetros del kernel en caliente", "uso": "sysctl -a"},
	"ulimit": {"pkg": "bash", "desc": "Controla límites de recursos para la shell", "uso": "ulimit -a"},
	"locale": {"pkg": "glibc", "desc": "Muestra configuración regional activa", "uso": "locale"},
	"cal": {"pkg": "util-linux", "desc": "Muestra un calendario en la terminal", "uso": "cal"},
	"sensors": {"pkg": "lm_sensors", "desc": "Muestra temperaturas y voltajes del hardware", "uso": "sensors"},
	"acpi": {"pkg": "acpi", "desc": "Consulta estado de batería y energía ACPI", "uso": "acpi -V"},
	"powertop": {"pkg": "powertop", "desc": "Diagnostica y optimiza el consumo energético", "uso": "powertop"},

	# C.6 Redes y conectividad
	"curl": {"pkg": "curl", "desc": "Transfiere datos desde/hacia URLs", "uso": "curl -I <url>"},
	"wget": {"pkg": "wget", "desc": "Descarga archivos desde HTTP/HTTPS/FTP", "uso": "wget <url>"},
	"dig": {"pkg": "bind", "desc": "Herramienta avanzada de consultas DNS", "uso": "dig <dominio>"},
	"nslookup": {"pkg": "bind", "desc": "Consulta registros DNS de forma simple", "uso": "nslookup <dominio>"},
	"host": {"pkg": "bind", "desc": "Resuelve nombres de host a direcciones IP", "uso": "host <dominio>"},
	"whois": {"pkg": "whois", "desc": "Consulta datos de registro de dominios/IPs", "uso": "whois <dominio>"},
	"mtr": {"pkg": "mtr", "desc": "Combina ping y traceroute en tiempo real", "uso": "mtr <host>"},
	"tracepath": {"pkg": "iputils", "desc": "Traza ruta de red descubriendo el MTU", "uso": "tracepath <host>"},
	"arp": {"pkg": "net-tools", "desc": "Consulta la tabla caché ARP local", "uso": "arp -a"},
	"route": {"pkg": "net-tools", "desc": "Muestra o edita la tabla de rutas IP", "uso": "route -n"},
	"ethtool": {"pkg": "ethtool", "desc": "Consulta/ajusta parámetros de red Ethernet", "uso": "ethtool <iface>"},
	"iw": {"pkg": "iw", "desc": "Configura interfaces inalámbricas nl80211", "uso": "iw dev"},
	"iwconfig": {"pkg": "wireless_tools", "desc": "Configuración clásica de interfaces Wi-Fi", "uso": "iwconfig"},
	"nmcli": {"pkg": "networkmanager", "desc": "CLI oficial de NetworkManager", "uso": "nmcli device status"},
	"nmtui": {"pkg": "networkmanager", "desc": "Interfaz de texto para NetworkManager", "uso": "nmtui"},
	"resolvectl": {"pkg": "systemd", "desc": "Inspecciona resolución DNS en systemd-resolved", "uso": "resolvectl status"},
	"ssh": {"pkg": "openssh", "desc": "Cliente de consola remota cifrada SSH", "uso": "ssh usuario@host"},
	"scp": {"pkg": "openssh", "desc": "Copia segura de archivos sobre SSH", "uso": "scp <orig> usuario@host:<dest>"},
	"sftp": {"pkg": "openssh", "desc": "Transferencia interactiva segura sobre SSH", "uso": "sftp usuario@host"},
	"rsync": {"pkg": "rsync", "desc": "Sincronización incremental rápida de archivos", "uso": "rsync -av <orig> <dest>"},
	"nc": {"pkg": "openbsd-netcat", "desc": "Utilidad de red TCP/UDP multipropósito (netcat)", "uso": "nc -lvnp <puerto>"},
	"netcat": {"pkg": "openbsd-netcat", "desc": "Alias de nc para conexiones TCP/UDP", "uso": "netcat <host> <puerto>"},
	"socat": {"pkg": "socat", "desc": "Relé bidireccional avanzado de flujos y sockets", "uso": "socat -h"},
	"telnet": {"pkg": "inetutils", "desc": "Cliente de terminal/puertos sin cifrado", "uso": "telnet <host> <puerto>"},
	"ftp": {"pkg": "inetutils", "desc": "Cliente clásico de transferencia FTP", "uso": "ftp <host>"},
	"tcpdump": {"pkg": "tcpdump", "desc": "Analizador y captura de paquetes en terminal", "uso": "tcpdump -i any"},
	"tshark": {"pkg": "wireshark-cli", "desc": "Versión CLI de Wireshark para captura/análisis", "uso": "tshark -r <pcap>"},
	"wireshark": {"pkg": "wireshark-qt", "desc": "Analizador gráfico de protocolos de red", "uso": "wireshark"},
	"iperf3": {"pkg": "iperf3", "desc": "Mide ancho de banda entre dos extremos de red", "uso": "iperf3 -c <host>"},
	"nft": {"pkg": "nftables", "desc": "Administra el firewall moderno nftables", "uso": "nft list ruleset"},
	"firewall-cmd": {"pkg": "firewalld", "desc": "CLI de gestión para firewalld", "uso": "firewall-cmd --state"},
	"fail2ban-client": {"pkg": "fail2ban", "desc": "Administra cárceles y bloqueos de fail2ban", "uso": "fail2ban-client status"},
	"openssl": {"pkg": "openssl", "desc": "Suite criptográfica TLS, certificados y cifrado", "uso": "openssl version"},
	"ssh-keygen": {"pkg": "openssh", "desc": "Genera y gestiona pares de claves SSH", "uso": "ssh-keygen -t ed25519"},
	"ssh-copy-id": {"pkg": "openssh", "desc": "Instala clave pública SSH en un servidor remoto", "uso": "ssh-copy-id usuario@host"},

	# C.7 Ciberseguridad, hashes y auditoría
	"sha1sum": {"pkg": "coreutils", "desc": "Calcula o verifica hashes SHA-1", "uso": "sha1sum <archivo>"},
	"sha512sum": {"pkg": "coreutils", "desc": "Calcula o verifica hashes SHA-512", "uso": "sha512sum <archivo>"},
	"b2sum": {"pkg": "coreutils", "desc": "Calcula o verifica hashes BLAKE2", "uso": "b2sum <archivo>"},
	"cksum": {"pkg": "coreutils", "desc": "Calcula suma CRC32 y tamaño de archivos", "uso": "cksum <archivo>"},
	"sum": {"pkg": "coreutils", "desc": "Calcula suma de verificación clásica", "uso": "sum <archivo>"},
	"gpg": {"pkg": "gnupg", "desc": "Cifrado, firma y gestión de claves OpenPGP", "uso": "gpg --list-keys"},
	"age": {"pkg": "age", "desc": "Herramienta moderna y simple de cifrado", "uso": "age -e <archivo>"},
	"hydra": {"pkg": "hydra", "desc": "Auditoría de autenticación por fuerza bruta", "uso": "hydra -h"},
	"john": {"pkg": "john", "desc": "Auditoría y recuperación de hashes (John the Ripper)", "uso": "john <hashes>"},
	"hashcat": {"pkg": "hashcat", "desc": "Recuperación avanzada de hashes por CPU/GPU", "uso": "hashcat -h"},
	"nikto": {"pkg": "nikto", "desc": "Escáner de vulnerabilidades de servidores web", "uso": "nikto -h <url>"},
	"gobuster": {"pkg": "gobuster", "desc": "Enumeración de rutas/subdominios por diccionario", "uso": "gobuster dir -u <url>"},
	"dirb": {"pkg": "dirb", "desc": "Escáner de directorios web por diccionario", "uso": "dirb <url>"},
	"ffuf": {"pkg": "ffuf", "desc": "Fuzzer web rápido en Go", "uso": "ffuf -u <url>/FUZZ -w <dict>"},
	"sqlmap": {"pkg": "sqlmap", "desc": "Detección y auditoría de inyección SQL", "uso": "sqlmap -u <url>"},
	"metasploit": {"pkg": "metasploit", "desc": "Framework de auditoría y pruebas de penetración", "uso": "msfconsole"},
	"msfconsole": {"pkg": "metasploit", "desc": "Consola interactiva de Metasploit", "uso": "msfconsole"},
	"binwalk": {"pkg": "binwalk", "desc": "Analiza y extrae firmware y archivos embebidos", "uso": "binwalk <archivo>"},
	"foremost": {"pkg": "foremost", "desc": "Recuperación forense de archivos (carving)", "uso": "foremost -i <img/bin>"},
	"steghide": {"pkg": "steghide", "desc": "Oculta/extrae datos mediante esteganografía", "uso": "steghide info <archivo>"},
	"volatility": {"pkg": "volatility3", "desc": "Análisis forense de volcados de memoria RAM", "uso": "volatility -h"},
	"lynis": {"pkg": "lynis", "desc": "Auditoría de seguridad y hardening Linux", "uso": "lynis audit system"},
	"chkrootkit": {"pkg": "chkrootkit", "desc": "Comprueba indicios de rootkits conocidos", "uso": "chkrootkit"},
	"rkhunter": {"pkg": "rkhunter", "desc": "Escáner de rootkits y puertas traseras", "uso": "rkhunter --check"},
	"clamscan": {"pkg": "clamav", "desc": "Escáner antivirus ClamAV", "uso": "clamscan -r <ruta>"},
	"aide": {"pkg": "aide", "desc": "Comprobador de integridad de archivos", "uso": "aide --check"},
	"auditctl": {"pkg": "audit", "desc": "Configura reglas de auditoría del kernel (auditd)", "uso": "auditctl -l"},
	"ausearch": {"pkg": "audit", "desc": "Busca eventos en los logs de auditd", "uso": "ausearch -m avc"},
	"aureport": {"pkg": "audit", "desc": "Genera resúmenes de eventos de auditoría", "uso": "aureport"},
	"capsh": {"pkg": "libcap", "desc": "Utilidad para inspeccionar capacidades Linux", "uso": "capsh --print"},
	"getcap": {"pkg": "libcap", "desc": "Muestra capacidades POSIX asignadas a binarios", "uso": "getcap -r /"},
	"setcap": {"pkg": "libcap", "desc": "Asigna capacidades POSIX a un ejecutable", "uso": "setcap <cap> <bin>"},
	"lsattr": {"pkg": "e2fsprogs", "desc": "Lista atributos extendidos ext2/ext3/ext4", "uso": "lsattr <archivo>"},
	"chattr": {"pkg": "e2fsprogs", "desc": "Cambia atributos extendidos (ej. +i inmutable)", "uso": "chattr +i <archivo>"},
}
