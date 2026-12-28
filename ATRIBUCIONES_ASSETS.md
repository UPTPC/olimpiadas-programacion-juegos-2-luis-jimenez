# ATRIBUCIONES_ASSETS.md — Registro de Origen y Licencias de Recursos Visuales y Técnicos

Este documento complementa a [ATRIBUCIONES_AUDIO.md](ATRIBUCIONES_AUDIO.md) y registra la procedencia y licencia de las fuentes, gráficos vectoriales, iconos, imágenes y shaders incluidos en **Proyecto Quimera**, en conformidad con la licencia **GNU GPL v3.0** (`LICENSE`).

## Recursos gráficos, tipografías y shaders

| Archivo / Carpeta | Uso en el proyecto | Origen / Autor | Licencia | Estado |
| :--- | :--- | :--- | :--- | :--- |
| `assets/fonts/JetBrainsMono-VariableFont_wght.ttf` | Tipografía monoespaciada de la terminal, interfaces y HUD | JetBrains s.r.o. (JetBrains Mono) | **SIL Open Font License 1.1 (OFL-1.1)** | Confirmado |
| `assets/final_corporativo_iceberg.svg` | Ilustración vectorial del final corporativo | Creado para Proyecto Quimera | **GNU GPL v3.0** (propio del proyecto) | Confirmado |
| `assets/final_hacker_p2p.svg` | Ilustración vectorial del final hacker / P2P | Creado para Proyecto Quimera | **GNU GPL v3.0** (propio del proyecto) | Confirmado |
| `assets/logo.png` | Logotipo principal del juego | Creado para Proyecto Quimera | **GNU GPL v3.0** (propio del proyecto) | Confirmado *(revisar si incluye elementos de terceros antes de publicación comercial)* |
| `assets/icons/*.svg` | Iconos de aplicaciones de escritorio, soporte y bandeja del sistema (`archivos.svg`, `avatar_soporte.svg`, `bitacora.svg`, `cripto.svg`, `elysium_logo.svg`, `escaner_red.svg`, `movihistoria.svg`, `papelera.svg`, `seguridad.svg`, `terminal.svg`, `tray_avatar.svg`, `tray_bat.svg`, `tray_bell.svg`, `tray_vol.svg`, `tray_wifi.svg`) | Creados / adaptados para Proyecto Quimera | **GNU GPL v3.0** (propio del proyecto) | Confirmado |
| `assets/icons/dolphin/*.svg` | Iconos del explorador de archivos (`drive_root.svg`, `file_*.svg`, `folder*.svg`, `go-*.svg`, `view-*.svg`) | Creados / adaptados para Proyecto Quimera (estilo de escritorio tipo Dolphin) | **GNU GPL v3.0** (propio del proyecto) | Confirmado *(verificar si alguno deriva de paquetes externos antes de redistribución comercial)* |
| `assets/icons/sectors/*.svg` | Emblemas vectoriales de sectores (`aeroespacial.svg`, `electrica.svg`, `empresa.svg`, `hospital.svg`) | Creados para Proyecto Quimera | **GNU GPL v3.0** (propio del proyecto) | Confirmado |
| `assets/icons/ui/*.svg` | Iconos de estado y controles de ventana (`status_alert.svg`, `status_info.svg`, `status_lock.svg`, `status_ok.svg`, `status_partial.svg`, `status_pending.svg`, `win_close.svg`, `win_maximize.svg`, `win_minimize.svg`, `win_restore.svg`) | Creados / adaptados para Proyecto Quimera | **GNU GPL v3.0** (propio del proyecto) | Confirmado |
| `shaders/fondo_elysium.gdshader` | Shader de fondo con gradiente vertical y resplandor radial cian-azul | Escrito en GDShader para Proyecto Quimera | **GNU GPL v3.0** (propio del proyecto) | Confirmado |
| `assets/shaders/effect_crt.gdshader` | Shader de posprocesado CRT (curvatura, aberración cromática, scanlines, viñeta, parpadeo y ruido) | Escrito en GDShader para Proyecto Quimera | **GNU GPL v3.0** (propio del proyecto) | Confirmado |

## Protección de datos, ética de IA y seguridad

- **Gestión de secretos y variables de entorno**: el repositorio incluye únicamente la plantilla [`.env.example`](.env.example) sin credenciales reales. El archivo [`.gitignore`](.gitignore) bloquea explícitamente `.env`, `.env.*` (excepto `!.env.example`), bases de datos locales (`local.db`, `local.db-wal`, `local.db-shm`, `*.db`, `*.db-wal`, `*.db-shm`) y `cookies.txt`.
- **Cero secretos en prompts ni en el repositorio**: no se deben incluir tokens, contraseñas ni claves reales en prompts de asistencia con IA, código fuente ni commits (revisado en el historial de git).
- **Sesiones y cookies**: la API serverless utiliza la cookie `pq_session` (`HttpOnly`) definida en `api/_lib/security.ts` junto con `SESSION_PEPPER` obligatorio en producción para reforzar el hash SHA-256 de tokens de sesión e IPs.
- **Cabeceras de seguridad HTTP**: [`vercel.json`](vercel.json) configura en `/api/(.*)` las cabeceras `Content-Security-Policy` (`default-src 'none'; frame-ancestors 'none'`), `Strict-Transport-Security` (`max-age=31536000; includeSubDomains; preload`), `X-Frame-Options` (`DENY`), `Cache-Control` (`no-store`), `X-Content-Type-Options` (`nosniff`) y `Referrer-Policy` (`no-referrer`).
- **Licencia del proyecto**: todo el código y los recursos propios de **Proyecto Quimera** se distribuyen bajo la licencia obligatoria **GNU GPL v3.0** ([`LICENSE`](LICENSE)). Los recursos de terceros listados arriba (como JetBrains Mono bajo SIL OFL 1.1) conservan sus respectivas licencias compatibles.
