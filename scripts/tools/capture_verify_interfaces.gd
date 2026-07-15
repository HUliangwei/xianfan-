extends Control

const OUT_DIR := "res://../../verify_picture"

var shell
var legacy_screen
var router
var popup_host
var targets: Array[Dictionary] = []
var target_index := 0
var prepared := false
var wait_frames := 10
var failures: Array[String] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_window().size = Vector2i(1366, 768)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	shell = load("res://scenes/ui/shell/game_shell.tscn").instantiate()
	add_child(shell)
	legacy_screen = shell.find_child("LegacyMain", true, false)
	router = shell.find_child("UiRouter", true, false)
	popup_host = shell.find_child("PopupHost", true, false)
	targets = [
		{"name": "01_world_map", "kind": "map"},
		{"name": "02_location_town", "kind": "town"},
		{"name": "03_npc_detail", "kind": "npc"},
		{"name": "04_tavern", "kind": "tavern"},
	]
	var page_order := [
		&"character", &"team", &"inventory", &"pet", &"task",
		&"market", &"auction", &"industry", &"caravan",
		&"family", &"kingdom", &"intelligence", &"codex",
		&"system", &"settings", &"save_load", &"war_battle", &"pet_game",
	]
	var file_index := 5
	for page_id in page_order:
		targets.append({"name": "%02d_page_%s" % [file_index, page_id], "kind": "page", "page_id": page_id})
		file_index += 1
	targets.append({"name": "%02d_popup_confirm" % file_index, "kind": "popup"})


func _process(_delta: float) -> void:
	if wait_frames > 0:
		wait_frames -= 1
		return
	if target_index >= targets.size():
		_finish_capture()
		return
	var target := targets[target_index]
	if not prepared:
		_prepare_target(target)
		prepared = true
		wait_frames = 6
		return
	_capture(String(target["name"]))
	print("CAPTURED: %s" % target["name"])
	target_index += 1
	prepared = false
	wait_frames = 2


func _prepare_target(target: Dictionary) -> void:
	get_tree().paused = false
	if router.current_page != null:
		router.close_page()
	if popup_host.has_popup():
		popup_host.clear()
	match String(target["kind"]):
		"map":
			_close_legacy_modal()
			legacy_screen.mode = "map"
			legacy_screen.call("_refresh_all")
		"town":
			_close_legacy_modal()
			World.enter_location("town_pingyuan_001")
			legacy_screen.mode = "location"
			legacy_screen.call("_refresh_all")
		"npc":
			_close_legacy_modal()
			var found := ""
			for npc_id in World.get_all_npcs().keys():
				if String(npc_id) != "player_001":
					found = String(npc_id)
					break
			if found != "":
				legacy_screen.call("_show_npc_card", found)
		"tavern":
			_close_legacy_modal()
			World.enter_location("town_pingyuan_001")
			legacy_screen.mode = "location"
			legacy_screen.call("_refresh_all")
			legacy_screen.call("_show_tavern_scene")
		"page":
			var page = shell.open_page(target["page_id"], {"capture": true})
			if page == null:
				failures.append("无法打开页面：%s" % target["page_id"])
		"popup":
			popup_host.show_popup("res://scenes/ui/popups/confirm_dialog.tscn", {"message": "是否确认执行本次行动？通用弹窗由 PopupHost 统一管理。"})


func _close_legacy_modal() -> void:
	if legacy_screen != null and legacy_screen.modal_layer != null and legacy_screen.modal_layer.visible:
		legacy_screen.call("_hide_modal")


func _capture(file_name: String) -> void:
	var image := get_viewport().get_texture().get_image()
	var path := ProjectSettings.globalize_path("%s/%s.png" % [OUT_DIR, file_name])
	var error := image.save_png(path)
	if error != OK:
		failures.append("截图保存失败：%s（错误码 %d）" % [path, error])


func _finish_capture() -> void:
	if failures.is_empty():
		print("PASS: %d interface screenshots saved to %s" % [targets.size(), ProjectSettings.globalize_path(OUT_DIR)])
		get_tree().quit(0)
		return
	for failure in failures:
		push_error(failure)
	get_tree().quit(1)
