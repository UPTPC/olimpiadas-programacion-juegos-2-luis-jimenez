class_name GestorSnapVentanas
extends RefCounted

# Helper ligero para Window Snap / Tiling magnético estilo KDE Plasma (KWin).
# Opera sobre el área útil del contenedor padre de las ventanas (capa_ventanas).

const UMBRAL_SNAP: float = 18.0
const ZONA_NINGUNA: int = 0
const ZONA_IZQUIERDA: int = 1
const ZONA_DERECHA: int = 2
const ZONA_MAXIMIZAR: int = 3
const NOMBRE_PREVIEW: String = "__SnapPreviewPanel"


static func detectar_zona(pos_mouse_local: Vector2, area: Vector2) -> int:
	if area.x <= 10.0 or area.y <= 10.0:
		return ZONA_NINGUNA
	if pos_mouse_local.x <= UMBRAL_SNAP:
		return ZONA_IZQUIERDA
	if pos_mouse_local.x >= area.x - UMBRAL_SNAP:
		return ZONA_DERECHA
	if pos_mouse_local.y <= UMBRAL_SNAP:
		return ZONA_MAXIMIZAR
	return ZONA_NINGUNA


static func calcular_rect_snap(zona: int, area: Vector2) -> Rect2:
	match zona:
		ZONA_IZQUIERDA:
			return Rect2(Vector2.ZERO, Vector2(floorf(area.x * 0.5), area.y))
		ZONA_DERECHA:
			var mitad: float = floorf(area.x * 0.5)
			return Rect2(Vector2(mitad, 0.0), Vector2(area.x - mitad, area.y))
		ZONA_MAXIMIZAR:
			return Rect2(Vector2.ZERO, area)
		_:
			return Rect2(Vector2.ZERO, area)


static func _obtener_o_crear_preview(padre: Control) -> Panel:
	if padre == null:
		return null
	var existente: Panel = padre.get_node_or_null(NOMBRE_PREVIEW) as Panel
	if existente != null:
		return existente
	var panel: Panel = Panel.new()
	panel.name = NOMBRE_PREVIEW
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.visible = false
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.239, 0.682, 0.914, 0.14)
	sb.border_color = Color(0.239, 0.682, 0.914, 0.78)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", sb)
	padre.add_child(panel)
	return panel


static func actualizar_preview(padre: Control, zona: int, area: Vector2, ventana_actual: Control = null) -> void:
	if padre == null:
		return
	var panel: Panel = _obtener_o_crear_preview(padre)
	if panel == null:
		return
	if zona == ZONA_NINGUNA:
		panel.visible = false
		return
	var rect: Rect2 = calcular_rect_snap(zona, area)
	var margen: float = 4.0
	panel.position = rect.position + Vector2(margen, margen)
	panel.size = (rect.size - Vector2(margen * 2.0, margen * 2.0)).max(Vector2(10.0, 10.0))
	panel.visible = true
	panel.move_to_front()
	if is_instance_valid(ventana_actual):
		ventana_actual.move_to_front()


static func ocultar_preview(padre: Control) -> void:
	if padre == null:
		return
	var existente: Panel = padre.get_node_or_null(NOMBRE_PREVIEW) as Panel
	if existente != null:
		existente.visible = false
