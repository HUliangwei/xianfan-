class_name GameParamRegistry
extends RefCounted

const DEFAULT_PARAMS_PATH := "res://data/foundation/game_params/default_game_params.json"
const SCHEMA_PATH := "res://data/foundation/game_params/game_param_schema.json"


static func load_defaults() -> Dictionary:
	return _read_json_dictionary(DEFAULT_PARAMS_PATH)


static func load_schema() -> Dictionary:
	var raw: Dictionary = _read_json_dictionary(SCHEMA_PATH)
	var result: Dictionary = {}
	for key in raw:
		var item = raw[key]
		if item is Dictionary:
			result[str(key)] = item
	return result


static func _read_json_dictionary(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK:
		push_error("Failed to parse JSON: %s" % path)
		return {}
	var data = json.get_data()
	if data is Dictionary:
		return data
	return {}
