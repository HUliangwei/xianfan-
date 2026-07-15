class_name GameParamService
extends RefCounted

const GameParamRegistry = preload("res://scripts/foundation/core_features/environment/game_param_registry.gd")

const OVERRIDE_PATH := "user://game_environment_overrides.json"

static var _defaults: Dictionary = {}
static var _schema: Dictionary = {}
static var _overrides: Dictionary = {}
static var _loaded: bool = false


static func get_value(key: String, fallback = null):
	_ensure_loaded()
	if _overrides.has(key):
		return _overrides[key]
	if _defaults.has(key):
		return _defaults[key]
	return fallback


static func get_int(key: String, fallback: int = 0) -> int:
	return int(get_value(key, fallback))


static func get_float(key: String, fallback: float = 0.0) -> float:
	return float(get_value(key, fallback))


static func get_bool(key: String, fallback: bool = false) -> bool:
	return bool(get_value(key, fallback))


static func get_string(key: String, fallback: String = "") -> String:
	return str(get_value(key, fallback))


static func set_override(key: String, value) -> void:
	_ensure_loaded()
	if not _schema.has(key):
		push_warning("Unknown game parameter: %s" % key)
		return
	var schema_item: Dictionary = _schema.get(key, {})
	if not bool(schema_item.get("editable", false)):
		push_warning("Game parameter is not editable: %s" % key)
		return
	_overrides[key] = _coerce_value(value, str(schema_item.get("type", "")))
	_save_overrides()


static func reset_override(key: String) -> void:
	_ensure_loaded()
	_overrides.erase(key)
	_save_overrides()


static func reset_all_overrides() -> void:
	_ensure_loaded()
	_overrides.clear()
	_save_overrides()


static func has_param(key: String) -> bool:
	_ensure_loaded()
	return _defaults.has(key) and _schema.has(key)


static func get_schema(key: String) -> Dictionary:
	_ensure_loaded()
	return _schema.get(key, {}).duplicate(true)


static func get_all_params() -> Dictionary:
	_ensure_loaded()
	var result: Dictionary = {}
	for key in _defaults:
		result[key] = {
			"default_value": _defaults[key],
			"current_value": get_value(key),
			"is_overridden": _overrides.has(key),
			"schema": get_schema(key),
		}
	return result


static func _ensure_loaded() -> void:
	if _loaded:
		return
	_defaults = GameParamRegistry.load_defaults()
	_schema = GameParamRegistry.load_schema()
	_overrides = _load_overrides()
	_loaded = true


static func _load_overrides() -> Dictionary:
	if not FileAccess.file_exists(OVERRIDE_PATH):
		return {}
	var file := FileAccess.open(OVERRIDE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK:
		return {}
	var data = json.get_data()
	if data is Dictionary:
		return data
	return {}


static func _save_overrides() -> void:
	var file := FileAccess.open(OVERRIDE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Cannot save game parameter overrides.")
		return
	file.store_string(JSON.stringify(_overrides, "\t"))
	file.close()


static func _coerce_value(value, value_type: String):
	match value_type:
		"int":
			return int(value)
		"float":
			return float(value)
		"bool":
			return bool(value)
		"string":
			return str(value)
		_:
			return value
