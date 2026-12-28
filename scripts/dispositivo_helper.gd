extends RefCounted
class_name DispositivoHelper

## Helper único para aislar adaptaciones táctiles/móviles sin afectar escritorio (PC).

static var _cache_validado: bool = false
static var _es_movil_cache: bool = false


static func es_movil() -> bool:
	if _cache_validado:
		return _es_movil_cache
	_cache_validado = true

	if OS.has_feature("web_android") or OS.has_feature("web_ios") or OS.has_feature("mobile"):
		_es_movil_cache = true
		return true

	if OS.has_feature("web"):
		var resultado: Variant = JavaScriptBridge.eval("window.matchMedia('(pointer: coarse)').matches")
		if typeof(resultado) == TYPE_BOOL and resultado:
			_es_movil_cache = true
			return true

	_es_movil_cache = false
	return false
