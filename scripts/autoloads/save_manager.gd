extends Node

const SAVE_DIR = "user://saves"
const SAVE_VERSION = 1


func save_game(slot_id, state):
	if state == null:
		EventBus.notice_requested.emit("当前没有可保存的游戏。")
		return false
	slot_id = _sanitize_slot_id(slot_id)
	var absolute_dir = ProjectSettings.globalize_path(SAVE_DIR)
	DirAccess.make_dir_recursive_absolute(absolute_dir)
	var path = _get_slot_path(slot_id)
	var file = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_error("Cannot write save file: %s" % path)
		EventBus.notice_requested.emit("保存失败。")
		return false
	file.store_string(JSON.stringify(state.to_dictionary()))
	EventBus.save_completed.emit(slot_id)
	EventBus.notice_requested.emit("游戏已保存。")
	return true


func load_game(slot_id):
	slot_id = _sanitize_slot_id(slot_id)
	var path = _get_slot_path(slot_id)
	if not FileAccess.file_exists(path):
		EventBus.notice_requested.emit("没有找到存档。")
		return null
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		EventBus.notice_requested.emit("读取存档失败。")
		return null
	var parsed = JSON.parse_string(file.get_as_text())
	if not (parsed is Dictionary):
		EventBus.notice_requested.emit("存档格式错误。")
		return null
	var migrated = _migrate_save(parsed)
	var world_state_script = load("res://scripts/core/world_state.gd")
	var loaded_state = world_state_script.from_dictionary(migrated)
	EventBus.load_completed.emit(slot_id)
	EventBus.notice_requested.emit("存档已读取。")
	return loaded_state


func has_save(slot_id):
	slot_id = _sanitize_slot_id(slot_id)
	return FileAccess.file_exists(_get_slot_path(slot_id))


func delete_save(slot_id):
	slot_id = _sanitize_slot_id(slot_id)
	var path = _get_slot_path(slot_id)
	if not FileAccess.file_exists(path):
		EventBus.notice_requested.emit("存档不存在。")
		return false
	var err = DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if err != OK:
		EventBus.notice_requested.emit("删除存档失败。")
		return false
	EventBus.notice_requested.emit("存档已删除。")
	return true


func list_saves():
	var result = []
	var absolute_dir = ProjectSettings.globalize_path(SAVE_DIR)
	DirAccess.make_dir_recursive_absolute(absolute_dir)
	var dir = DirAccess.open(absolute_dir)
	if dir == null:
		return result
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".json"):
			var slot_id = file_name.get_basename()
			var path = "%s/%s" % [SAVE_DIR, file_name]
			var display_name = slot_id
			var file = FileAccess.open(path, FileAccess.READ)
			if file != null:
				var parsed = JSON.parse_string(file.get_as_text())
				if parsed is Dictionary:
					var year = int(parsed.get("current_year", 0))
					var month = int(parsed.get("current_month", 0))
					var day = int(parsed.get("current_day", 0))
					var player_name = String(parsed.get("player_name", ""))
					display_name = "%s｜%d年%d月%d日｜%s" % [slot_id, year, month, day, player_name]
			result.append({"slot_id": slot_id, "display_name": display_name})
		file_name = dir.get_next()
	dir.list_dir_end()
	return result


func _get_slot_path(slot_id):
	return "%s/%s.json" % [SAVE_DIR, slot_id]


func _sanitize_slot_id(slot_id):
	var text = String(slot_id).strip_edges()
	if text == "":
		text = "save_001"
	var output = ""
	for i in range(text.length()):
		var code = text.unicode_at(i)
		if code == 32 or code == 34 or code == 42 or code == 47 or code == 58 or code == 60 or code == 62 or code == 63 or code == 92 or code == 124:
			output += "_"
		else:
			output += text.substr(i, 1)
	if output == "":
		output = "save_001"
	return output


func _migrate_save(data):
	var save_version = int(data.get("version", 0))
	if save_version < SAVE_VERSION:
		data["version"] = SAVE_VERSION
	return data
