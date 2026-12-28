extends Control

const ESCENA_MENU_PRINCIPAL: String = "res://scenes/menu_principal.tscn"
const VELOCIDAD_SCROLL_AUTO: float = 22.0
const PAUSA_INICIAL_SCROLL: float = 1.6

@onready var badge_izq: PanelContainer = $BadgeSuperiorIzq
@onready var label_badge_izq: Label = %LabelBadgeIzq
@onready var badge_der: PanelContainer = $BadgeSuperiorDer
@onready var label_badge_der: Label = %LabelBadgeDer
@onready var marco_creditos: PanelContainer = %MarcoCreditos
@onready var etiqueta_titulo: Label = %EtiquetaTitulo
@onready var separador_top: ColorRect = %SeparadorTop
@onready var scroll_creditos: ScrollContainer = %ScrollCreditos
@onready var etiqueta_ascii: RichTextLabel = %EtiquetaASCII
@onready var bloque_narrativo: RichTextLabel = %BloqueNarrativo
@onready var bloque_creditos: RichTextLabel = %BloqueCreditos
@onready var etiqueta_cierre: Label = %EtiquetaCierre
@onready var boton_volver: Button = %BotonVolver
@onready var capa_transicion: ColorRect = %CapaTransicion

var tipo_final: String = "general"
var transicion_en_curso: bool = false
var _scroll_auto_activo: bool = true
var _tiempo_espera_scroll: float = PAUSA_INICIAL_SCROLL
var _posicion_scroll: float = 0.0

const ASCII_CORPORATIVO: String = """        /\\
       /  \\
      / /\\ \\
     / /__\\ \\
    /_/____\\_\\
    \\        /
     \\  ()  /
      \\____/"""

const ASCII_HACKER: String = """     _________
    |  _____  |
    | |     | |
    | |   o | |   [ PUERTA ABIERTA :: LIBERTAD ]
    |_|_____|_|"""

const ASCII_GENERAL: String = """        ⬡
    ⬡       ⬡
   ELYSIUM  OS
    ⬡       ⬡
        ⬡"""


func _ready() -> void:
	tipo_final = str(get_tree().get_meta("creditos_tipo_final", "general")).to_lower().strip_edges()
	if tipo_final != "corporativo" and tipo_final != "hacker":
		tipo_final = "general"

	var gestor_musica: Node = get_node_or_null("/root/GestorMusica")
	if gestor_musica != null and gestor_musica.has_method("reproducir_musica"):
		gestor_musica.reproducir_musica("menu")

	boton_volver.pressed.connect(_volver_al_menu)
	scroll_creditos.gui_input.connect(_on_scroll_gui_input)

	_configurar_contenido_y_estilo()

	# Fade-in suave de entrada
	if is_instance_valid(capa_transicion):
		capa_transicion.visible = true
		capa_transicion.modulate.a = 1.0
		var tween: Tween = create_tween()
		tween.tween_property(capa_transicion, "modulate:a", 0.0, 0.35).set_trans(Tween.TRANS_SINE)

	boton_volver.grab_focus()


func _process(delta: float) -> void:
	if not _scroll_auto_activo or transicion_en_curso:
		return
	if not is_instance_valid(scroll_creditos):
		return

	var vbar: VScrollBar = scroll_creditos.get_v_scroll_bar()
	if vbar == null or vbar.max_value <= vbar.page:
		return

	if _tiempo_espera_scroll > 0.0:
		_tiempo_espera_scroll -= delta
		return

	_posicion_scroll += VELOCIDAD_SCROLL_AUTO * delta
	var max_scroll: float = maxf(0.0, vbar.max_value - vbar.page)
	if _posicion_scroll >= max_scroll:
		_posicion_scroll = max_scroll
		_scroll_auto_activo = false
	scroll_creditos.scroll_vertical = int(_posicion_scroll)


func _on_scroll_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton or event is InputEventPanGesture:
		_scroll_auto_activo = false


func _unhandled_input(event: InputEvent) -> void:
	if transicion_en_curso:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var tecla: InputEventKey = event as InputEventKey
		match tecla.keycode:
			KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_ESCAPE:
				get_viewport().set_input_as_handled()
				_volver_al_menu()


func _volver_al_menu() -> void:
	if transicion_en_curso:
		return
	transicion_en_curso = true
	boton_volver.disabled = true

	if is_instance_valid(capa_transicion):
		var tween: Tween = create_tween()
		tween.tween_property(capa_transicion, "modulate:a", 1.0, 0.28).set_trans(Tween.TRANS_SINE)
		await tween.finished

	get_tree().change_scene_to_file(ESCENA_MENU_PRINCIPAL)


func _crear_stylebox(bg: Color, border: Color, borde_px: int = 1, radio: int = 6, pad_x: int = 16, pad_y: int = 6) -> StyleBoxFlat:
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


func _configurar_contenido_y_estilo() -> void:
	var acento: Color = Color("3daee9")
	var acento_hover: Color = Color("5fc2f4")
	var acento_pressed: Color = Color("2b95cf")
	var hex_acento: String = "#3daee9"
	var hex_ascii: String = "#5fc2f4"
	var hex_secundario: String = "#b8d7e8"
	var badge_izq_texto: String = "⬡  ELYSIUM OS // CRÉDITOS"
	var badge_der_texto: String = "PROYECTO QUIMERA"
	var titulo: String = "PROYECTO QUIMERA — CRÉDITOS"
	var ascii_arte: String = ASCII_GENERAL
	var narrativa_bbcode: String = ""
	var motor_estado_bbcode: String = ""
	var mensaje_cierre: String = "Gracias por jugar Proyecto Quimera."

	match tipo_final:
		"corporativo":
			acento = Color("f0b849")
			acento_hover = Color("f7cc74")
			acento_pressed = Color("d19a2e")
			hex_acento = "#f0b849"
			hex_ascii = "#d9a441"
			hex_secundario = "#e8dfc8"
			badge_izq_texto = "⬡  ELYSIUM GROUP // SECTOR OMEGA"
			badge_der_texto = "FINAL: CORPORATIVO"
			titulo = "¡FELICITACIONES! — ASCENSO A NIVEL 5 APROBADO"
			ascii_arte = ASCII_CORPORATIVO
			narrativa_bbcode = """[center][color=%s]>>>[/color] [color=#cccccc][ ELYSIUM GROUP ] SECTOR OMEGA - INFRAESTRUCTURA OCULTA[/color][/center]
[center][color=%s]>>>[/color] [color=#aaaaaa]ACCESO TOTAL CONCEDIDO // PROYECTO PROMETEO ACTIVO[/color][/center]
[center][color=#8b949e]"Elysium Group: Esto es solo la punta del iceberg."[/color][/center]""" % [hex_acento, hex_acento]
			motor_estado_bbcode = """[center][color=%s]Motor Gráfico: GODOT 4  |  Sistema Operativo Terminal v5.0
Estado: Purgando Servidores[/color][/center]""" % hex_secundario
			mensaje_cierre = "Blindaje corporativo completado. Bienvenido al Nivel 5."

		"hacker":
			acento = Color("00e676")
			acento_hover = Color("4dff9f")
			acento_pressed = Color("00b85c")
			hex_acento = "#00e676"
			hex_ascii = "#00aa55"
			hex_secundario = "#b8e6c8"
			badge_izq_texto = "⬡  RED P2P // ACCESO LIBRE"
			badge_der_texto = "FINAL: LIBERACIÓN"
			titulo = "¡SISTEMA ELYSIUM COMPROMETIDO! — ACCESO P2P LIBRE"
			ascii_arte = ASCII_HACKER
			narrativa_bbcode = """[center][color=%s]>>> [ MODO LIBRE ] RED P2P DESCENTRALIZADA >>>[/color][/center]
[center][color=#8b949e]"La verdad ha sido transmitida. El exterior te espera."[/color][/center]""" % hex_acento
			motor_estado_bbcode = """[center][color=%s]GODOT 4  |  Terminal OS v5.0
Estado: Encriptación P2P Estable[/color][/center]""" % hex_secundario
			mensaje_cierre = "Has liberado la red. El protocolo Quimera ahora pertenece a todos."

		_:
			narrativa_bbcode = """[center][color=%s]SISTEMA OPERATIVO DE DEFENSA COGNITIVA // SECTOR 7[/color][/center]
[center][color=#8b949e]LJ STUDIO // BUILD 2026.04 // ELYSIUM GROUP[/color][/center]""" % hex_acento
			motor_estado_bbcode = """[center][color=%s]Motor Gráfico: GODOT 4  |  Terminal OS v5.0[/color][/center]""" % hex_secundario
			mensaje_cierre = "Gracias por formar parte de Proyecto Quimera."

	# Badges superiores
	label_badge_izq.text = badge_izq_texto
	label_badge_izq.add_theme_color_override("font_color", Color(acento.r, acento.g, acento.b, 0.95))
	badge_izq.add_theme_stylebox_override("panel", _crear_stylebox(
		Color(0.105882, 0.129412, 0.164706, 0.92),
		Color(acento.r, acento.g, acento.b, 0.42),
		1, 6, 12, 6
	))

	label_badge_der.text = badge_der_texto
	label_badge_der.add_theme_color_override("font_color", Color(acento.r, acento.g, acento.b, 0.95))
	badge_der.add_theme_stylebox_override("panel", _crear_stylebox(
		Color(0.105882, 0.129412, 0.164706, 0.92),
		Color(acento.r, acento.g, acento.b, 0.42),
		1, 6, 12, 6
	))

	# Marco central
	var sb_marco: StyleBoxFlat = _crear_stylebox(
		Color(0.106, 0.129, 0.165, 0.94),
		Color(acento.r, acento.g, acento.b, 0.42),
		1, 12, 32, 22
	)
	sb_marco.shadow_color = Color(acento.r, acento.g, acento.b, 0.10)
	sb_marco.shadow_size = 14
	marco_creditos.add_theme_stylebox_override("panel", sb_marco)

	etiqueta_titulo.text = titulo
	etiqueta_titulo.add_theme_color_override("font_color", acento)
	separador_top.color = Color(acento.r, acento.g, acento.b, 0.35)

	# ASCII y textos
	etiqueta_ascii.clear()
	etiqueta_ascii.append_text("[center][color=%s]%s[/color][/center]" % [hex_ascii, ascii_arte])

	bloque_narrativo.clear()
	bloque_narrativo.append_text(narrativa_bbcode)

	var creditos_bbcode: String = """[center][font_size=19][b][color=#e6edf3]LJ STUDIO PRESENTA: PROYECTO QUIMERA[/color][/b][/font_size][/center]

[center][font_size=16][color=#d0d7de]Desarrollo: LUIS JIMÉNEZ & DEEPSYNC[/color][/font_size][/center]
[center][font_size=15][color=#b1bac4]Agradecimientos: JOSÉ HERRERA & EQUIPO CIENCIA Y TECNOLOGÍA[/color][/font_size][/center]

%s""" % motor_estado_bbcode

	bloque_creditos.clear()
	bloque_creditos.append_text(creditos_bbcode)

	etiqueta_cierre.text = mensaje_cierre
	etiqueta_cierre.add_theme_color_override("font_color", Color(acento.r, acento.g, acento.b, 0.90))

	# Botón primario con el acento del final
	var sb_btn_norm: StyleBoxFlat = _crear_stylebox(acento, acento, 0, 6, 20, 8)
	sb_btn_norm.shadow_color = Color(acento.r, acento.g, acento.b, 0.25)
	sb_btn_norm.shadow_size = 8
	var sb_btn_hov: StyleBoxFlat = _crear_stylebox(acento_hover, acento_hover, 0, 6, 20, 8)
	sb_btn_hov.shadow_color = Color(acento.r, acento.g, acento.b, 0.35)
	sb_btn_hov.shadow_size = 10
	boton_volver.add_theme_stylebox_override("normal", sb_btn_norm)
	boton_volver.add_theme_stylebox_override("hover", sb_btn_hov)
	boton_volver.add_theme_stylebox_override("pressed", _crear_stylebox(acento_pressed, acento_hover, 0, 6, 20, 8))
	boton_volver.add_theme_stylebox_override("focus", sb_btn_hov)
	boton_volver.add_theme_stylebox_override("disabled", _crear_stylebox(Color("2d3748"), Color("2d3748"), 0, 6, 20, 8))
	boton_volver.add_theme_color_override("font_color", Color("0d1117"))
	boton_volver.add_theme_color_override("font_hover_color", Color("0d1117"))
	boton_volver.add_theme_color_override("font_focus_color", Color("0d1117"))
	boton_volver.add_theme_color_override("font_disabled_color", Color("8b949e"))
