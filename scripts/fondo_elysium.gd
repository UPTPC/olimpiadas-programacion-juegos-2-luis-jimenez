extends Control

# Capa procedural ligera (trazas PCB, blueprint y emblema central) sobre el degradado petróleo.

const COLOR_HALO_TEAL: Color = Color(0.133, 0.827, 0.651, 0.11)
const COLOR_HALO_CYAN: Color = Color(0.220, 0.741, 0.973, 0.09)
const COLOR_TRAZA: Color = Color(0.175, 0.445, 0.545, 0.34)
const COLOR_TRAZA_SUAVE: Color = Color(0.145, 0.335, 0.425, 0.20)
const COLOR_NODO: Color = Color(0.220, 0.741, 0.973, 0.48)
const COLOR_ESCUDO_TEAL: Color = Color(0.133, 0.827, 0.651, 0.94)
const COLOR_ESCUDO_CYAN: Color = Color(0.220, 0.741, 0.973, 0.84)
const COLOR_ESCUDO_FONDO: Color = Color(0.043, 0.129, 0.176, 0.86)
const COLOR_TEXTO_CREST: Color = Color(0.886, 0.941, 0.973, 0.96)
const COLOR_SUBTEXTO_CREST: Color = Color(0.569, 0.769, 0.835, 0.86)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w <= 0.0 or h <= 0.0:
		return

	# Centro óptico del emblema entre la rejilla izquierda (20..284) y la ventana derecha (562..1130)
	var centro_emblema: Vector2 = Vector2(w * 0.366, h * 0.49)
	draw_circle(centro_emblema, minf(w, h) * 0.34, Color(0.086, 0.259, 0.310, 0.28))
	draw_circle(Vector2(w * 0.82, h * 0.20), minf(w, h) * 0.28, Color(0.075, 0.212, 0.278, 0.20))

	_dibujar_trazas_pcb(w, h)
	_dibujar_blueprint_isometrico(Vector2(centro_emblema.x, h * 0.20), 0.86)
	_dibujar_emblema_elysium(centro_emblema)


func _dibujar_trazas_pcb(w: float, h: float) -> void:
	var paso: float = 64.0
	var col_rejilla: Color = Color(0.20, 0.46, 0.56, 0.055)
	var x: float = paso
	while x < w:
		draw_line(Vector2(x, 0.0), Vector2(x, h), col_rejilla, 1.0)
		x += paso
	var y: float = paso
	while y < h:
		draw_line(Vector2(0.0, y), Vector2(w, y), col_rejilla, 1.0)
		y += paso

	var rutas: Array = [
		[Vector2(0.0, h * 0.11), Vector2(w * 0.18, h * 0.11), Vector2(w * 0.24, h * 0.19), Vector2(w * 0.30, h * 0.19)],
		[Vector2(0.0, h * 0.85), Vector2(w * 0.16, h * 0.85), Vector2(w * 0.22, h * 0.74), Vector2(w * 0.40, h * 0.74), Vector2(w * 0.45, h * 0.82)],
		[Vector2(w * 0.20, h), Vector2(w * 0.20, h * 0.88), Vector2(w * 0.27, h * 0.78), Vector2(w * 0.27, h * 0.63)],
		[Vector2(w * 0.09, h * 0.52), Vector2(w * 0.24, h * 0.52), Vector2(w * 0.29, h * 0.46)],
		[Vector2(w, h * 0.12), Vector2(w * 0.85, h * 0.12), Vector2(w * 0.79, h * 0.22), Vector2(w * 0.68, h * 0.22)],
		[Vector2(w, h * 0.28), Vector2(w * 0.89, h * 0.28), Vector2(w * 0.83, h * 0.38)],
		[Vector2(w, h * 0.79), Vector2(w * 0.87, h * 0.79), Vector2(w * 0.80, h * 0.89), Vector2(w * 0.68, h * 0.89)],
		[Vector2(w * 0.56, 0.0), Vector2(w * 0.56, h * 0.09), Vector2(w * 0.62, h * 0.15), Vector2(w * 0.72, h * 0.15)],
	]
	for idx: int in range(rutas.size()):
		var pts: Array = rutas[idx]
		var col: Color = COLOR_TRAZA if idx % 2 == 0 else COLOR_TRAZA_SUAVE
		var ancho: float = 1.6 if idx % 2 == 0 else 1.1
		for i: int in range(pts.size() - 1):
			draw_line(pts[i] as Vector2, pts[i + 1] as Vector2, col, ancho, true)
		var fin: Vector2 = pts[pts.size() - 1] as Vector2
		draw_circle(fin, 3.0, COLOR_NODO)
		draw_arc(fin, 6.2, 0.0, TAU, 16, col, 1.0, true)


func _dibujar_blueprint_isometrico(centro: Vector2, escala: float) -> void:
	var c: Color = Color(0.28, 0.66, 0.82, 0.28)
	var c_suave: Color = Color(0.22, 0.56, 0.72, 0.14)
	var dx: float = 54.0 * escala
	var dy: float = 28.0 * escala
	var alt: float = 42.0 * escala

	var top_n: Vector2 = centro + Vector2(0.0, -dy - alt * 0.5)
	var top_e: Vector2 = centro + Vector2(dx, -alt * 0.5)
	var top_s: Vector2 = centro + Vector2(0.0, dy - alt * 0.5)
	var top_w: Vector2 = centro + Vector2(-dx, -alt * 0.5)
	var bot_e: Vector2 = top_e + Vector2(0.0, alt)
	var bot_s: Vector2 = top_s + Vector2(0.0, alt)
	var bot_w: Vector2 = top_w + Vector2(0.0, alt)

	draw_polyline(PackedVector2Array([top_n, top_e, top_s, top_w, top_n]), c, 1.3, true)
	draw_line(top_w, bot_w, c, 1.2, true)
	draw_line(top_s, bot_s, c, 1.2, true)
	draw_line(top_e, bot_e, c, 1.2, true)
	draw_polyline(PackedVector2Array([bot_w, bot_s, bot_e]), c, 1.2, true)
	draw_circle(centro + Vector2(0.0, -alt * 0.5), 14.0 * escala, c_suave)
	draw_arc(centro + Vector2(0.0, -alt * 0.5), 18.0 * escala, 0.0, TAU, 24, c, 1.0, true)
	draw_line(top_w - Vector2(26.0, 12.0), top_w, c_suave, 1.0, true)
	draw_line(top_e + Vector2(26.0, -10.0), top_e, c_suave, 1.0, true)


func _dibujar_emblema_elysium(centro: Vector2) -> void:
	var r_ext: float = 64.0
	# Halo verde-cian multicapa
	draw_circle(centro, r_ext + 36.0, COLOR_HALO_TEAL)
	draw_circle(centro, r_ext + 18.0, COLOR_HALO_CYAN)
	draw_circle(centro, r_ext + 6.0, Color(0.133, 0.827, 0.651, 0.14))

	var escudo: PackedVector2Array = PackedVector2Array([
		centro + Vector2(0.0, -r_ext),
		centro + Vector2(r_ext * 0.86, -r_ext * 0.42),
		centro + Vector2(r_ext * 0.72, r_ext * 0.46),
		centro + Vector2(0.0, r_ext * 0.96),
		centro + Vector2(-r_ext * 0.72, r_ext * 0.46),
		centro + Vector2(-r_ext * 0.86, -r_ext * 0.42),
	])
	draw_colored_polygon(escudo, COLOR_ESCUDO_FONDO)
	var escudo_cerrado: PackedVector2Array = escudo.duplicate()
	escudo_cerrado.append(escudo[0])
	draw_polyline(escudo_cerrado, COLOR_ESCUDO_TEAL, 2.6, true)

	var r_int: float = 50.0
	var escudo_int: PackedVector2Array = PackedVector2Array([
		centro + Vector2(0.0, -r_int),
		centro + Vector2(r_int * 0.86, -r_int * 0.42),
		centro + Vector2(r_int * 0.72, r_int * 0.46),
		centro + Vector2(0.0, r_int * 0.96),
		centro + Vector2(-r_int * 0.72, r_int * 0.46),
		centro + Vector2(-r_int * 0.86, -r_int * 0.42),
		centro + Vector2(0.0, -r_int),
	])
	draw_polyline(escudo_int, COLOR_ESCUDO_CYAN, 1.4, true)

	# Alas y núcleo geométrico Elysium / Quimera
	draw_colored_polygon(PackedVector2Array([
		centro + Vector2(-34.0, -18.0),
		centro + Vector2(-10.0, -30.0),
		centro + Vector2(-3.0, -2.0),
		centro + Vector2(-23.0, 9.0),
	]), COLOR_ESCUDO_TEAL)
	draw_colored_polygon(PackedVector2Array([
		centro + Vector2(34.0, -18.0),
		centro + Vector2(10.0, -30.0),
		centro + Vector2(3.0, -2.0),
		centro + Vector2(23.0, 9.0),
	]), COLOR_ESCUDO_CYAN)
	draw_colored_polygon(PackedVector2Array([
		centro + Vector2(0.0, -22.0),
		centro + Vector2(11.0, 10.0),
		centro + Vector2(0.0, 35.0),
		centro + Vector2(-11.0, 10.0),
	]), Color(0.87, 0.99, 0.96, 0.96))

	var fuente: Font = ThemeDB.fallback_font
	if fuente != null:
		var t1: String = "CORPORACIÓN ELYSIUM"
		var s1: int = 17
		var w1: float = fuente.get_string_size(t1, HORIZONTAL_ALIGNMENT_LEFT, -1, s1).x
		draw_string(fuente, centro + Vector2(-w1 * 0.5, 90.0), t1, HORIZONTAL_ALIGNMENT_LEFT, -1, s1, COLOR_TEXTO_CREST)
		var t2: String = "PROYECTO QUIMERA —"
		var s2: int = 10
		var w2: float = fuente.get_string_size(t2, HORIZONTAL_ALIGNMENT_LEFT, -1, s2).x
		draw_string(fuente, centro + Vector2(-w2 * 0.5, 108.0), t2, HORIZONTAL_ALIGNMENT_LEFT, -1, s2, COLOR_SUBTEXTO_CREST)
		var t3: String = "SISTEMA OPERATIVO DE SEGURIDAD"
		var w3: float = fuente.get_string_size(t3, HORIZONTAL_ALIGNMENT_LEFT, -1, s2).x
		draw_string(fuente, centro + Vector2(-w3 * 0.5, 122.0), t3, HORIZONTAL_ALIGNMENT_LEFT, -1, s2, COLOR_SUBTEXTO_CREST)
