extends Node

const DATA_FILES = {
	"locations": "res://data/locations/locations_base.json",
	"npcs": "res://data/npcs/npcs_base.json",
	"families": "res://data/families/families_base.json",
	"kingdoms": "res://data/kingdoms/kingdoms_base.json",
	"items": "res://data/items/items_base.json",
	"pet_capture": "res://data/pets/pet_capture_config.json",
	"soldiers": "res://data/soldiers/soldier_types.json",
	"appearance": "res://data/appearance/paperdoll_config.json",
	"portrait_model_map": "res://data/appearance/portrait_model_map.json",
	"sprite_sheet_config": "res://data/appearance/sprite_sheet_config.json",
	"character_presets": "res://data/characters/character_presets.json",
	"codex": "res://data/codex/codex_base.json",
	"industries": "res://data/industries/industry_templates.json",
	"status_bar": "res://data/ui/status_bar.json"
}

var datasets = {}
var _loaded = false


func load_all():
	if _loaded:
		return datasets.duplicate(true)
	datasets.clear()
	for key in DATA_FILES.keys():
		datasets[key] = load_json(DATA_FILES[key], [])
	_loaded = true
	return datasets.duplicate(true)


func reload():
	_loaded = false
	return load_all()


func get_status_bar_entries():
	if not datasets.has("status_bar"):
		datasets["status_bar"] = load_json(DATA_FILES["status_bar"], [])
	return datasets.get("status_bar", [])


func load_json(path, fallback):
	if not FileAccess.file_exists(path):
		push_warning("Missing data file: %s" % path)
		return fallback
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Cannot open data file: %s" % path)
		return fallback
	var text = file.get_as_text()
	var json = JSON.new()
	var error = json.parse(text)
	if error != OK:
		push_error("Cannot parse JSON file: %s (line %d: %s)" % [path, json.get_error_line(), json.get_error_message()])
		return fallback
	var parsed = json.get_data()
	return parsed
