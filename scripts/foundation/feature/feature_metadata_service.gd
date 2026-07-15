## 功能元数据服务
## 从 data/foundation/features/ 加载 feature.json
class_name FeatureMetadataService
extends RefCounted

## 缓存已加载的 feature 元数据
var _metadata_cache: Dictionary = {}
var _is_loaded: bool = false


## 加载所有 feature.json
func load_all() -> void:
	if _is_loaded:
		return
	var base_path = "res://data/foundation/features"
	_load_directory(base_path)
	_is_loaded = true


## 从目录递归加载所有 feature.json
func _load_directory(dir_path: String) -> void:
	if not DirAccess.dir_exists_absolute(dir_path):
		return
	var dir = DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		var full_path = dir_path + "/" + file_name
		if dir.current_is_dir():
			# 检查是否是 feature 目录（包含 feature.json）
			_load_directory(full_path)
		elif file_name == "feature.json":
			_load_feature_json(dir_path, full_path)
		file_name = dir.get_next()
	dir.list_dir_end()


## 加载单个 feature.json
func _load_feature_json(feature_dir: String, json_path: String) -> void:
	if not FileAccess.file_exists(json_path):
		return
	var file = FileAccess.open(json_path, FileAccess.READ)
	if file == null:
		return
	var json_text = file.get_as_text()
	file.close()
	var json = JSON.new()
	if json.parse(json_text) != OK:
		return
	var data = json.get_data()
	if data == null or not data is Dictionary:
		return
	var full_id: String = data.get("full_id", data.get("id", data.get("route", "")))
	if full_id == "":
		return
	data["feature_dir"] = feature_dir
	_metadata_cache[full_id] = data


## 通过 full_id 获取元数据
func get_metadata(full_id: String) -> Dictionary:
	load_all()
	return _metadata_cache.get(full_id, {})


## 获取所有元数据
func get_all_metadata() -> Dictionary:
	load_all()
	return _metadata_cache


## 获取指定系统中所有元数据
func get_metadata_by_system(system_id: String) -> Dictionary:
	load_all()
	var result: Dictionary = {}
	var prefix = system_id + "."
	for full_id in _metadata_cache:
		if full_id.begins_with(prefix):
			result[full_id] = _metadata_cache[full_id]
	return result


## 获取所有 visible_in_concept 为 true 的功能
func get_visible_features() -> Dictionary:
	load_all()
	var result: Dictionary = {}
	for full_id in _metadata_cache:
		var meta = _metadata_cache[full_id]
		if meta.get("visible_in_concept", true):
			result[full_id] = meta
	return result


## 获取所有已实现的功能
func get_implemented_features() -> Dictionary:
	load_all()
	var result: Dictionary = {}
	for full_id in _metadata_cache:
		var meta = _metadata_cache[full_id]
		if meta.get("implemented", false):
			result[full_id] = meta
	return result
