class_name CiberarenaUITheme
extends RefCounted

# Paleta oficial Elysium OS // Sector Siete
const COL_BG_TOP: Color = Color("141a22")
const COL_BG_BOTTOM: Color = Color("0d1117")
const COL_SURFACE: Color = Color("1b212a")
const COL_SURFACE_ALT: Color = Color("161b22")
const COL_SURFACE_HOVER: Color = Color("1e2938")
const COL_SLATE: Color = Color("30363d")
const COL_TEXT: Color = Color("e6edf3")
const COL_TEXT_MUTED: Color = Color("8b949e")

# Acentos por modo
const COL_LIGA: Color = Color("3daee9")
const COL_LIGA_HOVER: Color = Color("58c0f5")
const COL_LIGA_PRESSED: Color = Color("2b95cf")
const COL_LIGA_SOFT: Color = Color(0.239, 0.682, 0.914, 0.42)
const COL_LIGA_BG: Color = Color(0.239, 0.682, 0.914, 0.12)

const COL_BRECHA: Color = Color("f0b849")
const COL_BRECHA_HOVER: Color = Color("ffd479")
const COL_BRECHA_PRESSED: Color = Color("d19a2e")
const COL_BRECHA_SOFT: Color = Color(0.941, 0.722, 0.286, 0.38)
const COL_BRECHA_BG: Color = Color(0.941, 0.722, 0.286, 0.12)

# Estados de conexión y resultado
const COL_OK: Color = Color("3fb950")
const COL_WARN: Color = Color("f0b849")
const COL_DANGER: Color = Color("f85149")
const COL_OFFLINE: Color = Color("8b949e")

const RUTA_SFX_TECLEO: String = "res://assets/audio/sfx/tecleo.wav"
const RUTA_SFX_EXITO: String = "res://assets/audio/sfx/exito.wav"
const RUTA_SFX_ERROR: String = "res://assets/audio/sfx/error.wav"
const RUTA_SFX_CORREO: String = "res://assets/audio/sfx/correo.wav"

const _SFX_PLAYER_NAME: String = "__CiberarenaSFXPlayer"


static func crear_stylebox(
	bg: Color,
	border: Color,
	borde_px: int = 1,
	radio: int = 4,
	pad_x: int = 14,
	pad_y: int = 8
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(borde_px)
	sb.set_corner_radius_all(radio)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


static func aplicar_panel_tarjeta(
	panel: PanelContainer,
	border_color: Color = COL_SLATE,
	borde_px: int = 1,
	radio: int = 12,
	pad_x: int = 24,
	pad_y: int = 20
) -> void:
	if not is_instance_valid(panel):
		return
	panel.add_theme_stylebox_override("panel", crear_stylebox(COL_SURFACE, border_color, borde_px, radio, pad_x, pad_y))


static func aplicar_badge(
	panel: PanelContainer,
	accent: Color,
	alpha_bg: float = 0.12,
	alpha_border: float = 0.42,
	radio: int = 5,
	pad_x: int = 8,
	pad_y: int = 2
) -> void:
	if not is_instance_valid(panel):
		return
	var bg: Color = Color(accent.r, accent.g, accent.b, alpha_bg)
	var border: Color = Color(accent.r, accent.g, accent.b, alpha_border)
	panel.add_theme_stylebox_override("panel", crear_stylebox(bg, border, 1, radio, pad_x, pad_y))


static func aplicar_boton_primario(
	btn: Button,
	accent: Color = COL_LIGA,
	hover: Color = COL_LIGA_HOVER,
	pressed: Color = COL_LIGA_PRESSED,
	text_color: Color = COL_BG_BOTTOM,
	pad_x: int = 16,
	pad_y: int = 12
) -> void:
	if not is_instance_valid(btn):
		return
	btn.add_theme_stylebox_override("normal", crear_stylebox(accent, accent, 0, 6, pad_x, pad_y))
	btn.add_theme_stylebox_override("hover", crear_stylebox(hover, hover, 0, 6, pad_x, pad_y))
	btn.add_theme_stylebox_override("pressed", crear_stylebox(pressed, hover, 0, 6, pad_x, pad_y))
	btn.add_theme_stylebox_override("focus", crear_stylebox(hover, hover, 0, 6, pad_x, pad_y))
	btn.add_theme_stylebox_override("disabled", crear_stylebox(COL_SURFACE_ALT, COL_SLATE, 1, 6, pad_x, pad_y))
	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", text_color)
	btn.add_theme_color_override("font_focus_color", text_color)
	btn.add_theme_color_override("font_pressed_color", text_color)
	btn.add_theme_color_override("font_disabled_color", COL_TEXT_MUTED)


static func aplicar_boton_secundario(
	btn: Button,
	border_color: Color = COL_SLATE,
	hover_border: Color = COL_LIGA,
	text_color: Color = COL_TEXT,
	hover_text: Color = Color("ffffff"),
	pad_x: int = 18,
	pad_y: int = 8
) -> void:
	if not is_instance_valid(btn):
		return
	var hover_bg: Color = Color(hover_border.r, hover_border.g, hover_border.b, 0.14)
	var pressed_bg: Color = Color(hover_border.r, hover_border.g, hover_border.b, 0.24)
	btn.add_theme_stylebox_override("normal", crear_stylebox(COL_SURFACE_ALT, border_color, 1, 6, pad_x, pad_y))
	btn.add_theme_stylebox_override("hover", crear_stylebox(hover_bg, hover_border, 1, 6, pad_x, pad_y))
	btn.add_theme_stylebox_override("focus", crear_stylebox(hover_bg, hover_border, 1, 6, pad_x, pad_y))
	btn.add_theme_stylebox_override("pressed", crear_stylebox(pressed_bg, hover_border, 1, 6, pad_x, pad_y))
	btn.add_theme_stylebox_override("disabled", crear_stylebox(COL_SURFACE_ALT, COL_SLATE, 1, 6, pad_x, pad_y))
	btn.add_theme_color_override("font_color", text_color)
	btn.add_theme_color_override("font_hover_color", hover_text)
	btn.add_theme_color_override("font_focus_color", hover_text)
	btn.add_theme_color_override("font_pressed_color", hover_text)
	btn.add_theme_color_override("font_disabled_color", COL_TEXT_MUTED)


static func aplicar_fondo_elysium(
	rect: ColorRect,
	glow_color: Color = COL_LIGA,
	glow_strength: float = 0.09
) -> void:
	if not is_instance_valid(rect):
		return
	if rect.material is ShaderMaterial:
		var mat: ShaderMaterial = rect.material as ShaderMaterial
		mat.set_shader_parameter("color_top", COL_BG_TOP)
		mat.set_shader_parameter("color_bottom", COL_BG_BOTTOM)
		mat.set_shader_parameter("color_glow", glow_color)
		mat.set_shader_parameter("glow_strength", glow_strength)


static func reproducir_sfx(owner: Node, tipo: String, volume_db: float = -10.0) -> void:
	if not is_instance_valid(owner) or not owner.is_inside_tree():
		return
	var ruta: String = ""
	match tipo:
		"tecleo", "click", "ui":
			ruta = RUTA_SFX_TECLEO
		"exito", "ok", "victoria":
			ruta = RUTA_SFX_EXITO
		"error", "dano", "derrota":
			ruta = RUTA_SFX_ERROR
		"correo", "aviso":
			ruta = RUTA_SFX_CORREO
		_:
			return
	var stream: AudioStream = load(ruta) as AudioStream
	if stream == null:
		return
	var player: AudioStreamPlayer = owner.get_node_or_null(_SFX_PLAYER_NAME) as AudioStreamPlayer
	if not is_instance_valid(player):
		player = AudioStreamPlayer.new()
		player.name = _SFX_PLAYER_NAME
		owner.add_child(player)
	player.stream = stream
	player.volume_db = volume_db
	player.play()
