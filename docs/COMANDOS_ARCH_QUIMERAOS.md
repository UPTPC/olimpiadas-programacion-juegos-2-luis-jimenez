# COMANDOS_ARCH_QUIMERAOS.md — Catálogo Maestro (Arch Linux / QuimeraOS)

> **Estado:** Fase A (solo documentación; `scripts/shell_linux.gd` no se modifica en esta fase).  
> **Rama:** `avance`

---

## 1. Ficha Oficial del Sistema Emulado

| Campo | Valor oficial |
|---|---|
| **SO** | `QuimeraOS` (basado en **Arch Linux x86_64**, rolling release) |
| **Kernel** | `6.8.0-quimera #1 SMP PREEMPT_DYNAMIC x86_64 GNU/Linux` |
| **Gestor de paquetes** | `pacman` (Arch Linux) |
| **Entorno de escritorio** | KDE Plasma (simulado en QuimeraOS) |
| **Shell** | `bash` (`scripts/shell_linux.gd`) |
| **Host por defecto** | `lab-soporte` (o dinámico según campaña/incidente) |

### `/etc/os-release` objetivo
```ini
NAME="QuimeraOS"
PRETTY_NAME="QuimeraOS (Arch Linux x86_64)"
ID=quimeraos
ID_LIKE=arch
BUILD_ID=rolling
ANSI_COLOR="38;2;23;147;209"
HOME_URL="https://archlinux.org/"
```

---

## 2. Política de Mayúsculas / Minúsculas (Case-Sensitive)

Linux distingue estrictamente entre mayúsculas y minúsculas (`LS` ≠ `ls`, `Cat` ≠ `cat`).
* **Regla:** Nunca ejecutar automáticamente un comando escrito en mayúsculas.
* **Respuesta educativa en `match cmd: _:` (Fase B):** si `cmd != cmd.to_lower()` y `cmd.to_lower()` existe en el catálogo de comandos soportados:
  ```text
  bash: LS: orden no encontrada — Linux distingue mayúsculas y minúsculas; prueba con `ls`
  ```

---

## A. Comandos ya implementados en `scripts/shell_linux.gd` (52 entradas)

Extraídos directamente de `match cmd:` (`L1017–L1139`) y `func _cmd_*`:

* **Shell y navegación (6):** `clear`, `pwd`, `history`, `echo`, `cd`, `ls`
* **Archivos y directorios (10):** `cat`, `head`, `tail`, `find`, `tree`, `touch`, `mkdir`, `rm`, `cp`, `mv`
* **Texto, filtrado y análisis (7):** `grep`, `wc`, `sort`, `uniq`, `diff`, `cut`, `awk`
* **Forense, codificación y metadatos (8):** `strings`, `base64`, `tr`, `rot13`, `md5sum`, `sha256sum`, `stat`, `file`, `exiftool` *(9 en total)*
* **Identidad y entorno (6):** `whoami`, `id`, `hostname`, `uname`, `date`, `env`
* **Procesos y tareas (3):** `ps`, `kill`, `crontab`
* **Red y firewall (9):** `ip`, `ifconfig` *(alias)*, `ping`, `traceroute`, `nmap`, `netstat`, `ss` *(alias)*, `ufw`, `iptables`
* **Permisos (2):** `chmod`, `chown`
* **Internos de prueba (3):** `test_dia`, `test_fin_dia`, `test_maestro` *(alias)*

---

## B. Prioridad inmediata (Profesor Herrera)

Comandos de alto impacto visual y coherencia con **Arch Linux / QuimeraOS**:

| Comando | Flags / Uso principal | Nota de implementación |
|---|---|---|
| `fastfetch` | sin flags | ASCII logo QuimeraOS/Arch + info de kernel, shell, CPU, RAM |
| `screenfetch` | sin flags | Similar a `fastfetch` (formato clásico) |
| `neofetch` | sin flags | Alias/formato compatible con `fastfetch` |
| `pacman` | `-Syu`, `-S <pkg>`, `-R <pkg>`, `-Q`, `-Qi`, `-Qs`, `-Ss <q>` | Simula gestor Arch con base local de paquetes |
| `sudo pacman -Syu` | actualización completa | Salida realista de repos `core`, `extra`, `quimera` |
| `uname -a` | `-a`, `-r`, `-m`, `-n`, `-s` | Ya existe en `L1094`; ampliar `-n`, `-s`, `-o` |
| `lsb_release` | `-a`, `-d`, `-r`, `-i` | Reporta `QuimeraOS` / `rolling` |
| `cat /etc/os-release` | archivo VFS | Añadir `/etc/os-release` en el VFS base |
| `inxi` | `-F`, `-b`, `-S`, `-C`, `-m` | Resumen compacto de hardware y SO |
| `lscpu` | sin flags | Arquitectura `x86_64`, núcleos, caché |
| `free` | `-h`, `-m`, `-b` | Memoria RAM y swap simulada |
| `df` | `-h`, `-T` | Uso de disco (`/`, `/home`, `/tmp`) |
| `htop` | sin flags / `-n` | Tabla estática snapshot de procesos y CPU/RAM |

---

## C. Ampliación masiva planificada (Arch / GNU Coreutils / Redes / Ciberseguridad / Sistema)

Catálogo de referencia sin duplicar los 52 ya implementados ni los de la sección B. En implementación se pueden agrupar en un módulo/diccionario de respuestas y stubs educativos (`scripts/comandos_arch_data.gd` o similar) para no inflar `shell_linux.gd`.

### C.1 Arch Linux, `pacman` y AUR
`makepkg`, `yay`, `paru`, `pacman-key`, `pacman-mirrors`, `pacman-db-upgrade`, `pactree`, `pacdiff`, `paclist`, `paclog`, `pacsearch`, `pacsort`, `checkupdates`, `rankmirrors`, `paccache`, `pkgfile`, `namcap`, `reflector`, `mkinitcpio`, `arch-chroot`, `pacstrap`, `genfstab`, `archlinux-java`, `downgrade`, `expac`.

### C.2 GNU Coreutils y utilidades de archivo
`basename`, `dirname`, `readlink`, `realpath`, `ln`, `read`, `printf`, `tee`, `seq`, `yes`, `true`, `false`, `sleep`, `test`, `[`, `expr`, `bc`, `dc`, `shuf`, `split`, `csplit`, `paste`, `join`, `comm`, `cmp`, `fold`, `fmt`, `nl`, `od`, `hexdump`, `xxd`, `rev`, `tac`, `iconv`, `dos2unix`, `unix2dos`, `expand`, `unexpand`, `truncate`, `shred`, `install`, `mktemp`, `sync`, `dir`, `vdir`, `pathchk`, `nproc`, `whoami`, `users`, `who`, `w`, `last`, `lastb`, `groups`, `getent`, `su`, `sudo`, `passwd`, `chpasswd`, `useradd`, `userdel`, `usermod`, `groupadd`, `groupdel`, `groupmod`, `visudo`, `umask`, `chroot`, `nohup`, `nice`, `renice`, `timeout`, `watch`, `xargs`, `which`, `whereis`, `type`, `command`, `alias`, `unalias`, `export`, `unset`, `source`, `.`, `man`, `info`, `whatis`, `apropos`, `help`.

### C.3 Texto, datos y scripting
`sed`, `jq`, `yq`, `egrep`, `fgrep`, `rg`, `ag`, `fd`, `bat`, `fzf`, `less`, `more`, `most`, `vim`, `vi`, `nano`, `emacs`, `nvim`, `micro`, `python`, `python3`, `perl`, `ruby`, `node`, `bash`, `sh`, `zsh`, `fish`, `lua`, `git`, `patch`.

### C.4 Compresión y empaquetado
`tar`, `gzip`, `gunzip`, `zcat`, `zgrep`, `bzip2`, `bunzip2`, `xz`, `unxz`, `zstd`, `unzstd`, `zip`, `unzip`, `7z`, `rar`, `unrar`, `cpio`, `ar`.

### C.5 Sistema, hardware y `systemd`
`systemctl`, `journalctl`, `hostnamectl`, `timedatectl`, `localectl`, `loginctl`, `coredumpctl`, `systemd-analyze`, `systemd-escape`, `udevadm`, `lsblk`, `blkid`, `fdisk`, `parted`, `gdisk`, `mkfs`, `fsck`, `mount`, `umount`, `findmnt`, `du`, `lsusb`, `lspci`, `lshw`, `dmidecode`, `hwinfo`, `dmesg`, `uptime`, `top`, `btop`, `atop`, `glances`, `vmstat`, `iostat`, `mpstat`, `sar`, `pidof`, `pgrep`, `pkill`, `killall`, `jobs`, `bg`, `fg`, `disown`, `strace`, `ltrace`, `lsof`, `fuser`, `at`, `atq`, `atrm`, `shutdown`, `reboot`, `poweroff`, `halt`, `modprobe`, `lsmod`, `rmmod`, `insmod`, `sysctl`, `ulimit`, `locale`, `cal`, `sensors`, `acpi`, `powertop`.

### C.6 Redes y conectividad
`curl`, `wget`, `dig`, `nslookup`, `host`, `whois`, `mtr`, `tracepath`, `arp`, `route`, `ethtool`, `iw`, `iwconfig`, `nmcli`, `nmtui`, `resolvectl`, `ssh`, `scp`, `sftp`, `rsync`, `nc`, `netcat`, `socat`, `telnet`, `ftp`, `tcpdump`, `tshark`, `wireshark`, `iperf3`, `nft`, `firewall-cmd`, `fail2ban-client`, `openssl`, `ssh-keygen`, `ssh-copy-id`.

### C.7 Ciberseguridad, hashes y auditoría
`sha1sum`, `sha512sum`, `b2sum`, `cksum`, `sum`, `gpg`, `age`, `hydra`, `john`, `hashcat`, `nikto`, `gobuster`, `dirb`, `ffuf`, `sqlmap`, `metasploit`, `msfconsole`, `binwalk`, `foremost`, `steghide`, `volatility`, `lynis`, `chkrootkit`, `rkhunter`, `clamscan`, `aide`, `auditctl`, `ausearch`, `aureport`, `capsh`, `getcap`, `setcap`, `lsattr`, `chattr`.

---

## Notas de arquitectura para Fase B
1. Mantener `scripts/shell_linux.gd` compacto delegando comandos informativos/de catálogo a un script auxiliar (`scripts/comandos_arch_data.gd` o diccionario cargado bajo demanda).
2. Priorizar primero **Sección B** (Profesor Herrera) + política **case-sensitive** + `/etc/os-release` en el VFS.
3. Verificar cada tanda con `godot --headless --quit` y la suite de campaña (`verify_dia5.gd`, `verify_dia6.gd`, `verify_dia7.gd`, `verify_persistencia_barras.gd`).
