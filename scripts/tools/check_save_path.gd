extends SceneTree

func _initialize() -> void:
	print("=== 存档路径检查 ===")
	
	var save_dir := "user://saves"
	var global_path := ProjectSettings.globalize_path(save_dir)
	print("存档目录 (user://saves): " + global_path)
	
	DirAccess.make_dir_recursive_absolute(global_path)
	
	var dir := DirAccess.open(global_path)
	if dir == null:
		print("无法打开目录: " + str(DirAccess.get_open_error()))
		quit(1)
		return
	
	dir.list_dir_begin()
	var file_name := dir.get_next()
	var count := 0
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".json"):
			print("  找到存档: " + file_name)
			count += 1
		file_name = dir.get_next()
	dir.list_dir_end()
	
	if count == 0:
		print("  目录为空，没有存档")
	
	print("\nSaveManager.list_saves() 结果:")
	var saves: Array = SaveManager.list_saves()
	print("  数量: " + str(saves.size()))
	for save in saves:
		print("  - " + String(save.get("display_name", "unknown")))
	
	quit(0)
