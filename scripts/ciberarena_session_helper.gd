class_name CiberarenaSessionHelper
extends RefCounted

const UITheme = preload("res://scripts/ciberarena_ui_theme.gd")

const ESCENA_MENU: String = "res://scenes/menu_principal.tscn"
const ESCENA_CIBERARENA: String = "res://scenes/ciberarena.tscn"
const ESCENA_LIGA: String = "res://scenes/liga_sector7.tscn"
const ESCENA_BRECHA: String = "res://scenes/brecha_directa.tscn"
const ESCENA_BRECHA_DUELO: String = "res://scenes/brecha_duelo.tscn"

# Valores alineados con ApiClient.AuthState
const ESTADO_UNKNOWN: int = 0
const ESTADO_UNAUTHENTICATED: int = 1
const ESTADO_AUTHENTICATED: int = 2
const ESTADO_OFFLINE: int = 3


static func obtener_api(ctx: Node) -> Node:
	if not is_instance_valid(ctx) or not ctx.is_inside_tree():
		return null
	return ctx.get_node_or_null("/root/ApiClient")


static func obtener_estado_auth(ctx: Node) -> int:
	var api: Node = obtener_api(ctx)
	if not is_instance_valid(api) or not api.has_method("get_auth_state"):
		return ESTADO_OFFLINE
	return int(api.call("get_auth_state"))


static func esta_autenticado(ctx: Node) -> bool:
	var api: Node = obtener_api(ctx)
	if not is_instance_valid(api) or not api.has_method("is_authenticated"):
		return false
	return bool(api.call("is_authenticated"))


static func obtener_alias(ctx: Node, fallback: String = "USER_LOCAL") -> String:
	var api: Node = obtener_api(ctx)
	if is_instance_valid(api) and api.has_method("is_authenticated") and bool(api.call("is_authenticated")):
		var user_raw: Variant = api.call("get_current_user")
		if user_raw is Dictionary:
			var uname: String = str((user_raw as Dictionary).get("username", "")).strip_edges()
			if not uname.is_empty():
				return uname
	var limpio: String = fallback.strip_edges()
	return limpio if not limpio.is_empty() else "USER_LOCAL"


static func describir_estado(estado: int) -> Dictionary:
	match estado:
		ESTADO_AUTHENTICATED:
			return {
				"code": "AUTHENTICATED",
				"entorno": "[ SESIÓN ACTIVA // ONLINE ]",
				"conexion": "CONEXIÓN: AUTENTICADO",
				"color": UITheme.COL_LIGA,
				"online": true,
			}
		ESTADO_UNAUTHENTICATED:
			return {
				"code": "UNAUTHENTICATED",
				"entorno": "[ SIN SESIÓN // MODO LOCAL ]",
				"conexion": "CONEXIÓN: SIN SESIÓN",
				"color": UITheme.COL_WARN,
				"online": false,
			}
		ESTADO_OFFLINE:
			return {
				"code": "OFFLINE",
				"entorno": "[ SIN CONEXIÓN // OFFLINE ]",
				"conexion": "CONEXIÓN: OFFLINE",
				"color": UITheme.COL_DANGER,
				"online": false,
			}
		_:
			return {
				"code": "UNKNOWN",
				"entorno": "[ VERIFICANDO ENLACE ]",
				"conexion": "CONEXIÓN: COMPROBANDO",
				"color": UITheme.COL_TEXT_MUTED,
				"online": false,
			}


static func conectar_auth_state(ctx: Node, callback: Callable) -> void:
	var api: Node = obtener_api(ctx)
	if is_instance_valid(api) and api.has_signal("auth_state_changed"):
		if not api.is_connected("auth_state_changed", callback):
			api.connect("auth_state_changed", callback)


static func desconectar_auth_state(ctx: Node, callback: Callable) -> void:
	var api: Node = obtener_api(ctx)
	if is_instance_valid(api) and api.has_signal("auth_state_changed"):
		if api.is_connected("auth_state_changed", callback):
			api.disconnect("auth_state_changed", callback)


static func ir_a_escena(ctx: Node, ruta_escena: String) -> void:
	if not is_instance_valid(ctx) or not ctx.is_inside_tree():
		return
	ctx.get_tree().change_scene_to_file(ruta_escena)
