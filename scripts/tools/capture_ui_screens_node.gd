extends Control

const OUT_DIR = "res://debug/ui_screens"

var screen
var step = 0
var wait_frames = 4
var single_target = ""
var single_name = ""
var single_prepared = false


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_window().size = Vector2i(1366, 768)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	screen = load("res://scenes/main/main.tscn").instantiate()
	add_child(screen)
	var args = []
	args.append_array(OS.get_cmdline_user_args())
	args.append_array(OS.get_cmdline_args())
	for arg in args:
		if String(arg).begins_with("capture="):
			single_target = String(arg).split("=", false, 1)[1]
	if single_target != "":
		get_tree().paused = false


func _process(_delta):
	if wait_frames > 0:
		wait_frames -= 1
		return
	if single_target != "":
		if not single_prepared:
			_prepare_single_capture(single_target)
			single_prepared = true
			wait_frames = 4
			get_tree().paused = false
			return
		_capture(single_name)
		print("PASS: captured %s" % single_name)
		get_tree().quit(0)
		return
	print("capture step ", step)
	if step == 0:
		_capture("01_map")
		World.enter_location("town_pingyuan_001")
		screen.mode = "location"
		screen._refresh_all()
	elif step == 1:
		_capture("02_town")
		screen._show_player_role_screen()
	elif step == 2:
		_capture("03_player_role")
		screen._show_family_info(World.state.player_family_id)
	elif step == 3:
		_capture("04_family")
		var family = World.get_player_family()
		screen._show_kingdom_info(String(family.get("kingdom_id", "")))
	elif step == 4:
		_capture("05_kingdom")
		screen._show_intel_screen()
	elif step == 5:
		_capture("06_intel")
		screen._hide_modal()
		screen._show_market_screen()
	elif step == 6:
		_capture("07_market")
		screen._hide_modal()
		screen._show_tavern_scene()
	elif step == 7:
		_capture("08_tavern")
		print("PASS: UI screenshots saved to %s" % ProjectSettings.globalize_path(OUT_DIR))
		get_tree().quit(0)
		return
	step += 1
	wait_frames = 4
	get_tree().paused = false


func _capture(name):
	var image = get_viewport().get_texture().get_image()
	image.save_png(ProjectSettings.globalize_path("%s/%s.png" % [OUT_DIR, String(name)]))


func _prepare_single_capture(target):
	if target == "map":
		single_name = "01_map"
	elif target == "town":
		World.enter_location("town_pingyuan_001")
		screen.mode = "location"
		screen._refresh_all()
		single_name = "02_town"
	elif target == "player":
		screen._show_player_role_screen()
		single_name = "03_player_role"
	elif target == "family":
		screen._show_family_info(World.state.player_family_id)
		single_name = "04_family"
	elif target == "kingdom":
		var family = World.get_player_family()
		screen._show_kingdom_info(String(family.get("kingdom_id", "")))
		single_name = "05_kingdom"
	elif target == "intel":
		screen._show_intel_screen()
		single_name = "06_intel"
	elif target == "market":
		World.enter_location("town_pingyuan_001")
		screen.mode = "location"
		screen._refresh_all()
		screen._show_market_screen()
		single_name = "07_market"
	elif target == "tavern":
		World.enter_location("town_pingyuan_001")
		screen.mode = "location"
		screen._refresh_all()
		screen._show_tavern_scene()
		single_name = "08_tavern"
	elif target == "npc":
		var found = ""
		for npc_id in World.get_all_npcs().keys():
			if String(npc_id) != "player_001":
				found = String(npc_id)
				break
		if found != "":
			screen._show_npc_card(found)
		single_name = "09_npc_card"
	elif target == "paperdoll_basic":
		screen._show_paperdoll_editor_tab("player_001", "基础", Callable(), true)
		single_name = "10_paperdoll_basic"
	elif target == "paperdoll_face":
		screen._show_paperdoll_editor_tab("player_001", "脸部", Callable(), true)
		single_name = "11_paperdoll_face"
	elif target == "paperdoll_body":
		screen._show_paperdoll_editor_tab("player_001", "身体", Callable(), true)
		single_name = "12_paperdoll_body"
	elif target == "paperdoll_equip":
		screen._show_paperdoll_editor_tab("player_001", "装备", Callable(), true)
		single_name = "13_paperdoll_equip"
	elif target == "paperdoll_female":
		screen._show_paperdoll_editor_tab("npc_tavern_boss_pingyuan_001", "基础", Callable(), true)
		single_name = "14_paperdoll_female"
	else:
		single_name = "00_unknown"
