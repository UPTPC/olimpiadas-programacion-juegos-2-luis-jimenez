class_name VentanaBase
extends PanelContainer

signal enfocada(id_ventana: String)
signal minimizada(id_ventana: String)
signal maximizada_cambiada(id_ventana: String, esta_maximizada: bool)
signal cerrada(id_ventana: String)

@export var id_ventana: String = "ventana"
@export var titulo_ventana: String = "Aplicación"
@export var tamano_minimo_ventana: Vector2 = Vector2(420, 260)
@export var permitir_redimensionar: bool = true

const GestorSnapScript: GDScript = preload("res://scripts/gestor_snap_ventanas.gd")
const DispositivoHelperScript: GDScript = preload("res://scripts/dispositivo_helper.gd")
const GROSOR_BORDE_RESIZE: float = 8.0
const TAMANO_GRIP_ESQUINA: float = 18.0
const UMBRAL_DESPEJAR_SNAP: float = 6.0

var _arrastrando: bool = false
var _offset_arrastre: Vector2 = Vector2.ZERO
var _inicio_arrastre_global: Vector2 = Vector2.ZERO
var _modo_resize: int = 0 # 0=ninguno, 1=derecho, 2=inferior, 3=esq_der, 4=izquierdo, 5=esq_izq
var _inicio_mouse_global: Vector2 = Vector2.ZERO
var _inicio_rect: Rect2 = Rect2()
var _maximizada: bool = false
var _estado_snap: int = 0 # 0=flotante, 1=izq, 2=der, 3=max
var _zona_snap_preview: int = 0
var _rect_previo: Rect2 = Rect2()

var _barra_titulo: Control = null
var _lbl_titulo: Label = null
var _btn_min: Button = null
var _btn_max: Button = null
var _btn_cerrar: Button = null
var _handle_der: Control = null
var _handle_izq: Control = null
var _handle_inf: Control = null
var _handle_esq: Control = null
var _handle_esq_izq: Control = null


class GripEsquina extends Control:
	func _init() -> void:
		mouse_default_cursor_shape = Control.CURSOR_FDIAGSIZE
		mouse_filter = Control.MOUSE_FILTER_STOP
		tooltip_text = "Redimensionar ventana"

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var col: Color = Color(0.32, 0.78, 0.86, 0.68)
		draw_line(Vector2(w - 3.0, h - 13.0), Vector2(w - 13.0, h - 3.0), col, 1.5, true)
		draw_line(Vector2(w - 3.0, h - 8.5), Vector2(w - 8.5, h - 3.0), col, 1.5, true)
		draw_line(Vector2(w - 3.0, h - 4.0), Vector2(w - 4.0, h - 3.0), col, 1.5, true)


func _ready() -> void:
	custom_minimum_size = tamano_minimo_ventana
	clip_contents = true
	gui_input.connect(_on_ventana_gui_input)
	_resolver_controles_titulo()
	if _lbl_titulo != null and _lbl_titulo.text.is_empty():
		_lbl_titulo.text = titulo_ventana
	if _btn_min != null:
		_btn_min.pressed.connect(minimizar)
	if _btn_max != null:
		_btn_max.pressed.connect(alternar_maximizar)
	if _btn_cerrar != null:
		_btn_cerrar.pressed.connect(cerrar)
	if _barra_titulo != null:
		_barra_titulo.gui_input.connect(_on_barra_titulo_gui_input)
	if DispositivoHelperScript.es_movil():
		permitir_redimensionar = false
		_aplicar_ergonomia_movil()
		call_deferred("_maximizar_por_defecto_movil")
	if permitir_redimensionar:
		_crear_handles_resize()
	_asegurar_en_limites()


func _aplicar_ergonomia_movil() -> void:
	var botones_cabecera: Array[Button] = [_btn_min, _btn_max, _btn_cerrar]
	for btn: Button in botones_cabecera:
		if btn != null:
			btn.custom_minimum_size = Vector2(44.0, 44.0)
			btn.tooltip_text = ""
	if _barra_titulo != null:
		_barra_titulo.custom_minimum_size = Vector2(_barra_titulo.custom_minimum_size.x, maxf(_barra_titulo.custom_minimum_size.y, 48.0))


func _maximizar_por_defecto_movil() -> void:
	if not DispositivoHelperScript.es_movil() or _maximizada:
		return
	alternar_maximizar()


func _resolver_controles_titulo() -> void:
	_barra_titulo = find_child("BarraTituloVentana", true, false) as Control
	_lbl_titulo = find_child("TituloWin", true, false) as Label
	_btn_min = find_child("BtnMinimizarVentana", true, false) as Button
	_btn_max = find_child("BtnMaximizarVentana", true, false) as Button
	_btn_cerrar = find_child("BtnCerrarVentana", true, false) as Button


func _crear_handles_resize() -> void:
	var capa_handles: Control = Control.new()
	capa_handles.name = "CapaResizeHandles"
	capa_handles.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	capa_handles.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa_handles.top_level = false
	add_child(capa_handles)

	_handle_der = Control.new()
	_handle_der.name = "HandleDerecho"
	_handle_der.anchor_left = 1.0
	_handle_der.anchor_right = 1.0
	_handle_der.anchor_top = 0.0
	_handle_der.anchor_bottom = 1.0
	_handle_der.offset_left = -GROSOR_BORDE_RESIZE
	_handle_der.offset_top = 34.0
	_handle_der.offset_bottom = -TAMANO_GRIP_ESQUINA
	_handle_der.mouse_default_cursor_shape = Control.CURSOR_HSIZE
	_handle_der.mouse_filter = Control.MOUSE_FILTER_STOP
	_handle_der.gui_input.connect(func(ev: InputEvent) -> void: _on_handle_gui_input(ev, 1))
	capa_handles.add_child(_handle_der)

	_handle_izq = Control.new()
	_handle_izq.name = "HandleIzquierdo"
	_handle_izq.anchor_left = 0.0
	_handle_izq.anchor_right = 0.0
	_handle_izq.anchor_top = 0.0
	_handle_izq.anchor_bottom = 1.0
	_handle_izq.offset_right = GROSOR_BORDE_RESIZE
	_handle_izq.offset_top = 34.0
	_handle_izq.offset_bottom = -TAMANO_GRIP_ESQUINA
	_handle_izq.mouse_default_cursor_shape = Control.CURSOR_HSIZE
	_handle_izq.mouse_filter = Control.MOUSE_FILTER_STOP
	_handle_izq.gui_input.connect(func(ev: InputEvent) -> void: _on_handle_gui_input(ev, 4))
	capa_handles.add_child(_handle_izq)

	_handle_inf = Control.new()
	_handle_inf.name = "HandleInferior"
	_handle_inf.anchor_left = 0.0
	_handle_inf.anchor_right = 1.0
	_handle_inf.anchor_top = 1.0
	_handle_inf.anchor_bottom = 1.0
	_handle_inf.offset_left = TAMANO_GRIP_ESQUINA
	_handle_inf.offset_top = -GROSOR_BORDE_RESIZE
	_handle_inf.offset_right = -TAMANO_GRIP_ESQUINA
	_handle_inf.mouse_default_cursor_shape = Control.CURSOR_VSIZE
	_handle_inf.mouse_filter = Control.MOUSE_FILTER_STOP
	_handle_inf.gui_input.connect(func(ev: InputEvent) -> void: _on_handle_gui_input(ev, 2))
	capa_handles.add_child(_handle_inf)

	_handle_esq_izq = Control.new()
	_handle_esq_izq.name = "HandleEsquinaIzq"
	_handle_esq_izq.anchor_left = 0.0
	_handle_esq_izq.anchor_right = 0.0
	_handle_esq_izq.anchor_top = 1.0
	_handle_esq_izq.anchor_bottom = 1.0
	_handle_esq_izq.offset_right = TAMANO_GRIP_ESQUINA
	_handle_esq_izq.offset_top = -TAMANO_GRIP_ESQUINA
	_handle_esq_izq.mouse_default_cursor_shape = Control.CURSOR_BDIAGSIZE
	_handle_esq_izq.mouse_filter = Control.MOUSE_FILTER_STOP
	_handle_esq_izq.gui_input.connect(func(ev: InputEvent) -> void: _on_handle_gui_input(ev, 5))
	capa_handles.add_child(_handle_esq_izq)

	_handle_esq = GripEsquina.new()
	_handle_esq.name = "HandleEsquina"
	_handle_esq.anchor_left = 1.0
	_handle_esq.anchor_right = 1.0
	_handle_esq.anchor_top = 1.0
	_handle_esq.anchor_bottom = 1.0
	_handle_esq.offset_left = -TAMANO_GRIP_ESQUINA
	_handle_esq.offset_top = -TAMANO_GRIP_ESQUINA
	_handle_esq.gui_input.connect(func(ev: InputEvent) -> void: _on_handle_gui_input(ev, 3))
	capa_handles.add_child(_handle_esq)


func _obtener_area_util() -> Vector2:
	var padre: Control = get_parent() as Control
	if padre != null and padre.size.x > 10.0 and padre.size.y > 10.0:
		return padre.size
	return get_viewport_rect().size


func traer_al_frente() -> void:
	move_to_front()
	enfocada.emit(id_ventana)


func abrir_o_restaurar() -> void:
	visible = true
	_asegurar_en_limites()
	traer_al_frente()


func minimizar() -> void:
	visible = false
	minimizada.emit(id_ventana)


func cerrar() -> void:
	_maximizada = false
	_estado_snap = GestorSnapScript.ZONA_NINGUNA
	_zona_snap_preview = GestorSnapScript.ZONA_NINGUNA
	GestorSnapScript.ocultar_preview(get_parent() as Control)
	_actualizar_estado_handles()
	visible = false
	cerrada.emit(id_ventana)


func esta_maximizada() -> bool:
	return _maximizada


func alternar_maximizar() -> void:
	var area: Vector2 = _obtener_area_util()
	if not _maximizada:
		if _estado_snap == GestorSnapScript.ZONA_NINGUNA:
			_rect_previo = Rect2(position, size)
		_maximizada = true
		_estado_snap = GestorSnapScript.ZONA_MAXIMIZAR
		position = Vector2.ZERO
		size = area.max(tamano_minimo_ventana)
		if _btn_max != null:
			_btn_max.text = "❐"
			_btn_max.tooltip_text = "" if DispositivoHelperScript.es_movil() else "Restaurar ventana"
	else:
		_maximizada = false
		_estado_snap = GestorSnapScript.ZONA_NINGUNA
		if _rect_previo.size.x >= tamano_minimo_ventana.x and _rect_previo.size.y >= tamano_minimo_ventana.y:
			position = _rect_previo.position
			size = _rect_previo.size
		if _btn_max != null:
			_btn_max.text = "□"
			_btn_max.tooltip_text = "" if DispositivoHelperScript.es_movil() else "Maximizar ventana"
		_asegurar_en_limites()
	_actualizar_estado_handles()
	traer_al_frente()
	maximizada_cambiada.emit(id_ventana, _maximizada)


func _aplicar_snap(zona: int) -> void:
	var area: Vector2 = _obtener_area_util()
	if zona == GestorSnapScript.ZONA_NINGUNA:
		return
	if _estado_snap == GestorSnapScript.ZONA_NINGUNA:
		_rect_previo = Rect2(position, size)
	var rect: Rect2 = GestorSnapScript.calcular_rect_snap(zona, area)
	_estado_snap = zona
	_maximizada = (zona == GestorSnapScript.ZONA_MAXIMIZAR)
	position = rect.position
	size = rect.size.max(tamano_minimo_ventana)
	if _btn_max != null:
		_btn_max.text = "❐" if _maximizada else "□"
		if DispositivoHelperScript.es_movil():
			_btn_max.tooltip_text = ""
		else:
			_btn_max.tooltip_text = "Restaurar ventana" if _maximizada else "Maximizar ventana"
	_actualizar_estado_handles()
	maximizada_cambiada.emit(id_ventana, _maximizada)


func _actualizar_estado_handles() -> void:
	var visibles: bool = permitir_redimensionar and not _maximizada and not DispositivoHelperScript.es_movil()
	if _handle_der != null:
		_handle_der.visible = visibles
	if _handle_izq != null:
		_handle_izq.visible = visibles
	if _handle_inf != null:
		_handle_inf.visible = visibles
	if _handle_esq != null:
		_handle_esq.visible = visibles
	if _handle_esq_izq != null:
		_handle_esq_izq.visible = visibles


func _asegurar_en_limites() -> void:
	var area: Vector2 = _obtener_area_util()
	if area.x < tamano_minimo_ventana.x or area.y < tamano_minimo_ventana.y:
		return
	var nuevo_w: float = clampf(size.x, tamano_minimo_ventana.x, area.x)
	var nuevo_h: float = clampf(size.y, tamano_minimo_ventana.y, area.y)
	size = Vector2(nuevo_w, nuevo_h)
	var max_x: float = maxf(0.0, area.x - size.x)
	var max_y: float = maxf(0.0, area.y - size.y)
	position = Vector2(clampf(position.x, 0.0, max_x), clampf(position.y, 0.0, max_y))


func _on_ventana_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			traer_al_frente()


func _on_barra_titulo_gui_input(event: InputEvent) -> void:
	var padre: Control = get_parent() as Control
	if padre == null:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				traer_al_frente()
				if mb.double_click:
					alternar_maximizar()
					return
				_arrastrando = true
				_inicio_arrastre_global = mb.global_position
				_offset_arrastre = global_position - mb.global_position
				_zona_snap_preview = GestorSnapScript.ZONA_NINGUNA
			else:
				if _arrastrando and _zona_snap_preview != GestorSnapScript.ZONA_NINGUNA:
					_aplicar_snap(_zona_snap_preview)
				_arrastrando = false
				_zona_snap_preview = GestorSnapScript.ZONA_NINGUNA
				GestorSnapScript.ocultar_preview(padre)
	elif event is InputEventMouseMotion and _arrastrando:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		var area: Vector2 = _obtener_area_util()
		# Despegar automáticamente de snap/maximizado al arrastrar fuera del borde
		if _estado_snap != GestorSnapScript.ZONA_NINGUNA:
			if mm.global_position.distance_to(_inicio_arrastre_global) < UMBRAL_DESPEJAR_SNAP:
				return
			var frac_x: float = clampf((mm.global_position.x - global_position.x) / maxf(1.0, size.x), 0.1, 0.9)
			var era_max: bool = _maximizada
			_maximizada = false
			_estado_snap = GestorSnapScript.ZONA_NINGUNA
			if _rect_previo.size.x >= tamano_minimo_ventana.x and _rect_previo.size.y >= tamano_minimo_ventana.y:
				size = _rect_previo.size
			_offset_arrastre = Vector2(-size.x * frac_x, -16.0)
			if _btn_max != null:
				_btn_max.text = "□"
				_btn_max.tooltip_text = "" if DispositivoHelperScript.es_movil() else "Maximizar ventana"
			_actualizar_estado_handles()
			if era_max:
				maximizada_cambiada.emit(id_ventana, false)
		var max_x: float = maxf(0.0, area.x - size.x)
		var max_y: float = maxf(0.0, area.y - size.y)
		var local_pos: Vector2 = mm.global_position + _offset_arrastre - padre.global_position
		position = Vector2(clampf(local_pos.x, 0.0, max_x), clampf(local_pos.y, 0.0, max_y))
		var mouse_local_padre: Vector2 = mm.global_position - padre.global_position
		_zona_snap_preview = GestorSnapScript.detectar_zona(mouse_local_padre, area)
		GestorSnapScript.actualizar_preview(padre, _zona_snap_preview, area, self)


func _on_handle_gui_input(event: InputEvent, modo: int) -> void:
	if _maximizada or not permitir_redimensionar or DispositivoHelperScript.es_movil():
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				traer_al_frente()
				_modo_resize = modo
				_inicio_mouse_global = mb.global_position
				_inicio_rect = Rect2(position, size)
				if _estado_snap != GestorSnapScript.ZONA_NINGUNA:
					_estado_snap = GestorSnapScript.ZONA_NINGUNA
			else:
				_modo_resize = 0
	elif event is InputEventMouseMotion and _modo_resize == modo:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		var delta: Vector2 = mm.global_position - _inicio_mouse_global
		var area: Vector2 = _obtener_area_util()
		var nueva_pos: Vector2 = _inicio_rect.position
		var nuevo_w: float = _inicio_rect.size.x
		var nuevo_h: float = _inicio_rect.size.y
		if modo == 1 or modo == 3:
			var max_w_der: float = maxf(tamano_minimo_ventana.x, area.x - _inicio_rect.position.x)
			nuevo_w = clampf(_inicio_rect.size.x + delta.x, tamano_minimo_ventana.x, max_w_der)
		if modo == 4 or modo == 5:
			var derecha_fija: float = _inicio_rect.position.x + _inicio_rect.size.x
			var max_w_izq: float = maxf(tamano_minimo_ventana.x, derecha_fija)
			nuevo_w = clampf(_inicio_rect.size.x - delta.x, tamano_minimo_ventana.x, max_w_izq)
			nueva_pos.x = derecha_fija - nuevo_w
		if modo == 2 or modo == 3 or modo == 5:
			var max_h: float = maxf(tamano_minimo_ventana.y, area.y - _inicio_rect.position.y)
			nuevo_h = clampf(_inicio_rect.size.y + delta.y, tamano_minimo_ventana.y, max_h)
		position = nueva_pos
		size = Vector2(nuevo_w, nuevo_h)
