<div align="center">

# PROYECTO QUIMERA

### *Elysium OS // Sector Siete*

![Godot](https://img.shields.io/badge/Godot-4.8.stable-478CBF?style=for-the-badge&logo=godotengine&logoColor=white)
![Web Export](https://img.shields.io/badge/Build-Web%20(WASM)-00C853?style=for-the-badge&logo=webassembly&logoColor=white)
![Vercel](https://img.shields.io/badge/Backend-Vercel%20Serverless-000000?style=for-the-badge&logo=vercel&logoColor=white)
![Turso](https://img.shields.io/badge/DB-Turso%20%2F%20libSQL-4FF8D2?style=for-the-badge&logo=sqlite&logoColor=000000)
![Licencia](https://img.shields.io/badge/Licencia-GNU%20GPLv3-blue?style=for-the-badge)

**Thriller narrativo de investigación, deducción y ciberseguridad en consola Linux simulada.**

[Jugar en Producción](https://proyecto-quimera.vercel.app) · [Repositorio Oficial](https://github.com/UPTPC/olimpiadas-programacion-juegos-2-luis-jimenez)

</div>

---

## Descripción General

**Proyecto Quimera — Elysium OS // Sector Siete** es un juego narrativo de terminal y ciberseguridad desarrollado en **Godot 4.8.stable** con backend serverless en **Vercel** y base de datos **Turso / libSQL**.

- **Resolución base:** `1152x648` (adaptada a escritorio y exportación Web)
- **Despliegue en vivo:** https://proyecto-quimera.vercel.app
- **Competencia:** Olimpiadas de Programación de Juegos 2027
- **Rama de producción:** `produccion` · **Rama de evaluación:** `main` · **Desarrollo:** `avance`
- **Estado actual:** Campaña completa (Días 1–7), dos finales interactivos con escenas cinematográficas e ilustraciones SVG, pantalla de créditos, 4 escenarios en Modo Incidentes, Sistema de Trofeos v2 y sincronización multiusuario operativos.

---

## Lore y Premisa

Dentro de **Corporación Elysium**, asumes el turno de operador técnico en **NODE-S7 (Elysium OS)**. Lo que comienza como una rutina de soporte y auditoría Linux pronto revela registros alterados, accesos internos encubiertos y una intrusión fantasma que apunta a un programa clasificado: **Proyecto Quimera (`Q-PROJECT`)**.

A medida que avanzas por los 7 días de campaña —inspeccionando bitácoras, decodificando capas criptográficas, aislando procesos y sellando evidencias— descubres que Quimera no es una simple herramienta defensiva: detrás del velo corporativo se oculta una arquitectura clandestina de **control mental, reescritura de conciencia y poda de recuerdos** ejecutada sobre los propios operadores y sujetos de prueba de Elysium.

*(Sin spoilers de los desenlaces: el cierre del Día 7 te pone frente a la decisión final sobre el destino del expediente.)*

---

## Qué está listo y funcional

### 1. Modo Historia — Campaña (Días 1–7)
- Progresión estructurada en **7 días** dentro del entorno de escritorio **Elysium OS** (`scenes/escritorio_os.tscn`) con ventanas redimensionables, explorador de archivos y terminal Linux simulada (`scripts/shell_linux.gd`).
- Autocompletado con `Tab`, historial de comandos, sugerencias estilo *fish* (`scripts/fish_input_helper.gd`), permisos POSIX por día y sistema de archivos virtual en `data/vfs_elysium_base.json`.
- Persistencia automática al cerrar o avanzar de día, incluyendo pasos completados y estado heredado entre turnos (`integridad` / `amenaza`).
- Pantalla de inicio de sesión **Elysium OS** (`scenes/pantalla_login_so.tscn`) al comenzar el Día 1 y transiciones narrativas de entrada/cierre por jornada (`scenes/intro_dia.tscn`, `scenes/cierre_dia.tscn`).

### 2. Finales Múltiples y Créditos
- **Bifurcación en el Día 7** desde `cierre_dia.tscn` con dos decisiones excluyentes:
  - **Blindar y Sellar · Corporativo** → `scenes/final_corporativo.tscn`
  - **Liberar y Publicar · Hacker** → `scenes/final_hacker.tscn`
- **Dos escenas cinematográficas e interactivas** con secuencias *typewriter*, mini-protocolos interactivos en vivo e ilustraciones SVG vectoriales propias:
  - `assets/final_corporativo_iceberg.svg`
  - `assets/final_hacker_p2p.svg`
- **Pantalla de Créditos dedicada** (`scenes/creditos.tscn` + `scripts/creditos.gd`), cuyo encabezado, acento visual y mensaje final se adaptan al desenlace elegido (`corporativo`, `hacker` o `general`), accesible al finalizar la campaña desde los dos desenlaces del Día 7 (el botón directo en el Menú Principal fue retirado en el commit `2d60542`).

### 3. Modo Incidentes
Selector dedicado (`scenes/selector_incidentes.tscn`) con **4 escenarios aislados** de respuesta a incidentes y seguimiento de progreso:

| ID | Escenario | Escena |
| :--- | :--- | :--- |
| `incidente_01` | **Hospital San Lucas** — Bloqueo por Phishing | `scenes/incidente_hospital.tscn` |
| `incidente_02` | **Grupo Andina S.A.** — Fuga y Alteración Contable | `scenes/incidente_empresa.tscn` |
| `incidente_03` | **Red Eléctrica Nacional** — Despacho y Subestaciones | `scenes/incidente_electrica.tscn` |
| `incidente_04` | **Centro Aeroespacial** — Telemetría Orbital y Resincronización | `scenes/incidente_aeroespacial.tscn` |

### 4. Sistema de Trofeos v2
- **14 trofeos** por un total de **475 puntos** distribuidos entre **Historia** e **Incidentes** (`scripts/gestor_logros.gd` y `scenes/trofeos.tscn`).
- Seguimiento y desbloqueo persistido de forma aislada por cuenta.

### 5. Autenticación y Guardado Multiusuario
- Registro e inicio de sesión mediante cookies **`HttpOnly` (`pq_session`)** (`api/auth/*`, `api/session/me.ts`), además de soporte **local / invitado offline** desde `scenes/pantalla_acceso.tscn`.
- **Aislamiento total en disco por usuario** para evitar mezclas de partidas en el mismo equipo o navegador:
  - `user://progreso_u_<hash16>.cfg`
  - `user://trofeos_u_<hash16>.json`
  - `user://sync_queue_u_<hash16>.json`
- Sincronización atómica con control de concurrencia optimista (`revision`) hacia **Turso** mediante `PUT /api/progress/sync`.
- Panel de administración (`scenes/panel_admin.tscn`) y endpoints `api/admin/*` protegidos por rol `superadmin`.

### 6. Ciberarena *(en desarrollo en `avance`)*
- Los módulos `ciberarena.tscn`, `liga_sector7.tscn`, `liga_mision_runner.tscn`, `brecha_directa.tscn` y `brecha_duelo.tscn` están en desarrollo activo en la rama **`avance`**, controlados por el flag `CIBERARENA_ENABLED` en `scripts/menu_principal.gd`:
  - `avance`: `CIBERARENA_ENABLED = true`
  - `main` / `produccion`: `CIBERARENA_ENABLED = false`

---

## Arquitectura y Stack Técnico

| Capa | Tecnología / Detalle |
| :--- | :--- |
| **Motor de juego** | **Godot 4.8.stable** (GDScript, exportación Web/WASM) |
| **Frontend Web** | Build exportada en `public/` (`public/index.html`, `public/index.pck`, `public/index.wasm`) |
| **Backend Serverless** | **Vercel Serverless Functions** en TypeScript (`api/`, hasta **12 endpoints** en producción bajo plan Hobby) |
| **Base de Datos** | **Turso / libSQL** (`db/schema.sql`) |
| **Autenticación** | Sesiones en cookie `HttpOnly` (`pq_session`) + cliente offline-first (`scripts/ApiClient.gd`) |
| **Gráficos y UI** | SVGs propios (`assets/`), shaders propios (`shaders/fondo_elysium.gdshader`), tema Elysium OS |

### Estructura Principal del Repositorio

```text
├── api/          # Endpoints serverless (auth, session, progress/sync, admin, liga)
├── assets/       # Ilustraciones SVG (finales corporativo/hacker) y recursos visuales
├── data/         # Sistema de archivos virtual (vfs_elysium_base.json)
├── db/           # Esquema SQL de Turso / libSQL (schema.sql)
├── docs/         # Documentación técnica interna (CONTEXTO_RAPIDO, comandos, Ciberarena)
├── public/       # Build Web exportada de Godot para Vercel (en rama produccion)
├── scenes/       # Escenas .tscn (escritorio, campaña, finales, créditos, incidentes, menús)
├── scripts/      # Lógica GDScript (shell Linux, misiones, UI, ApiClient, persistencia, trofeos)
├── shaders/      # Shaders de interfaz Elysium OS
└── verify_*.gd   # Scripts de verificación headless (días 5–7 y persistencia)
```

---

## Impacto Sociotecnológico y Uso Educativo

- **Alfabetización práctica en terminal Linux:** introduce comandos reales de inspección, permisos POSIX, filtrado de registros y análisis de procesos dentro de una narrativa interactiva con autocompletado y retroalimentación inmediata.
- **Ética y criterio en ciberseguridad:** plantea dilemas sobre privacidad, manipulación de información, cadena de custodia de evidencias y responsabilidad profesional ante incidentes en infraestructuras críticas (hospitales, energía, finanzas y aeroespacial).
- **Acceso abierto en equipos modestos:** la exportación Web/WASM gratuita permite ejecutar el juego desde el navegador sin instalación ni hardware dedicado, reduciendo barreras para estudiantes y aulas.

---

## Manejo de Errores y Casos Borde

| Escenario | Estrategia implementada |
| :--- | :--- |
| **Modo offline / pérdida de red** | Encolado local en `user://sync_queue_u_<hash16>.json` con reintento al recuperar conectividad, manteniendo el juego operativo sin conexión. |
| **Timeouts diferenciados** | Gestión de tiempos de espera ajustados entre exportación **Web (WASM)** y ejecución **nativa** en `scripts/ApiClient.gd` para evitar bloqueos de UI. |
| **Respuestas HTTP `401` / `429`** | Manejo explícito de sesiones expiradas (`401`) y limitación de tasa (`429`) evitando sobrescrituras o bucles de reintento. |
| **Concurrencia en la nube (`Turso`)** | Control optimista mediante campo `revision` en `PUT /api/progress/sync` para impedir que una sesión antigua pise progreso más reciente. |
| **Valores fuera de rango en UI** | Uso de `clampf` en las barras de `integridad` y `amenaza` para garantizar visualización y persistencia siempre dentro de `[0, 100]`. |

---

## Ejecución Local y Despliegue

### Requisitos
- **Godot 4.8.stable** (con plantillas de exportación Web para generar `public/`).
- **Node.js** (para dependencias de TypeScript y CLI de Vercel en desarrollo local).
- **Turso CLI** (opcional, solo si se desea levantar una instancia propia de la base de datos con `db/schema.sql`).

### Ejecutar en local
1. Clona el repositorio y ubica la rama de trabajo:
   ```bash
   git clone https://github.com/UPTPC/olimpiadas-programacion-juegos-2-luis-jimenez.git
   cd olimpiadas-programacion-juegos-2-luis-jimenez
   git checkout avance
   ```
2. Abre `project.godot` en **Godot 4.8.stable** y presiona **F5** (o ejecuta desde consola):
   ```bash
   godot --path .
   ```
3. *(Opcional)* Si vas a levantar el backend serverless en local, copia `.env.example` a `.env.local`, configura las variables de Turso y aplica `db/schema.sql`.

### Pruebas Headless
```bash
godot --headless --path . --quit
godot --headless --path . --script verify_dia5.gd
godot --headless --path . --script verify_dia6.gd
godot --headless --path . --script verify_dia7.gd
godot --headless --path . --script verify_persistencia_barras.gd
```

### Exportación Web (Vercel)
Con las plantillas Web de Godot 4.8 instaladas, exporta el preset **Web** hacia `public/` (`public/index.html`, `public/index.pck`, `public/index.wasm`).

### Flujo de Ramas
```text
avance (desarrollo activo)  ──►  main (evaluación estable)  ──►  produccion (deploy Vercel)
```

> **Nota sobre `produccion`:** esta rama difiere en `api/` respecto a `main` y `avance` porque consolida/filtra endpoints para respetar el tope de **12 Serverless Functions** del plan **Vercel Hobby**, e incluye además los artefactos estáticos en `public/` generados por la exportación Web de Godot.

---

## Documentación, Gobernanza de IA y Licencias

- [Ingeniería de Prompts](docs/INGENIERIA_PROMPTS.md) — metodología y flujos de prompting utilizados durante el desarrollo.
- [Uso de IA y Decisiones Técnicas](docs/USO_IA_Y_DECISIONES.md) — registro de asistencia de IA, supervisión humana y decisiones de arquitectura.
- [Atribuciones de Assets](ATRIBUCIONES_ASSETS.md) — origen y licencias de recursos visuales y gráficos propios o de terceros.
- [Atribuciones de Audio](ATRIBUCIONES_AUDIO.md) — fuentes y licencias de pistas de música y efectos de sonido.

---

## Créditos del Equipo

- **Presenta:** LJ Studio — *Proyecto Quimera*
- **Desarrollo:** Luis Jiménez & DeepSync
- **Agradecimientos:** José Herrera & Equipo Ciencia y Tecnología
- **Motor:** Godot Engine 4.8.stable

---

## Licencia

Este proyecto se distribuye bajo la **Licencia Pública General de GNU v3.0 (GNU GPL v3.0)**. Consulta el archivo [LICENSE](LICENSE) para más detalles.
