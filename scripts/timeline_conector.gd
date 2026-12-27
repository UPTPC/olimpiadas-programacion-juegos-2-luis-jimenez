extends Control

# Dibuja la línea vertical conectora y los nodos circulares del timeline forense.

@export var ruta_lista: NodePath = NodePath("")

const COLORES_NODOS: Array[Color] = [
	Color(0.220, 0.741, 0.973, 1.0), # Evento 01 - cian
	Color(0.941, 0.722, 0.286, 1.0), # Evento 02 - ámbar
	Color(0.937, 0.373, 0.404, 1.0), # Evento 03 - rojo crítico
	Color(0.133, 0.827, 0.651, 1.0), # Evento 04 - esmeralda resuelto
]


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	var lista: Control = get_node_or_null(ruta_lista) as Control
	if lista != null:
		lista.sort_children.connect(queue_redraw)
	call_deferred("queue_redraw")


func _draw() -> void:
	var lista: Control = get_node_or_null(ruta_lista) as Control
	if lista == null:
		return
	var centros_y: Array[float] = []
	for hijo: Node in lista.get_children():
		var ctrl: Control = hijo as Control
		if ctrl != null and ctrl.visible:
			var y_global: float = ctrl.global_position.y + ctrl.size.y * 0.5
			centros_y.append(y_global - global_position.y)
	if centros_y.is_empty():
		return

	var x_centro: float = size.x * 0.5
	if centros_y.size() >= 2:
		var p_ini: Vector2 = Vector2(x_centro, centros_y[0])
		var p_fin: Vector2 = Vector2(x_centro, centros_y[centros_y.size() - 1])
		# Trazo de brillo exterior suave + línea nítida interior
		draw_line(p_ini, p_fin, Color(0.133, 0.827, 0.651, 0.20), 4.0, true)
		draw_line(p_ini, p_fin, Color(0.267, 0.620, 0.745, 0.85), 2.0, true)

	for idx: int in range(centros_y.size()):
		var pt: Vector2 = Vector2(x_centro, centros_y[idx])
		var col: Color = COLORES_NODOS[idx % COLORES_NODOS.size()]
		draw_circle(pt, 7.5, Color(col.r, col.g, col.b, 0.20))
		draw_circle(pt, 5.2, Color(0.043, 0.090, 0.125, 1.0))
		draw_arc(pt, 5.2, 0.0, TAU, 20, col, 1.8, true)
		draw_circle(pt, 2.5, col)
