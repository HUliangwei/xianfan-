extends SceneTree

const OUT_DIR = "res://debug/ui_screens"

var screen
var step = -1
var wait_frames = 0


func _initialize():
	var root_window = get_root()
	root_window.size = Vector2i(1366, 768)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	screen = load("res://scenes/main/main.tscn").instantiate()
	root.add_child(screen)
	step = 0
	wait_frames = 3


func _process(_delta) -> bool:
	if wait_frames > 0:
		wait_frames -= 1
		return true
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
		quit(0)
		return false
	else:
		return false
	step += 1
	wait_frames = 3
	return true


func _capture(name):
	var image = root.get_texture().get_image()
	image.save_png(ProjectSettings.globalize_path("%s/%s.png" % [OUT_DIR, String(name)]))
