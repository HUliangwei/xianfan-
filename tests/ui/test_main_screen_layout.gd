extends "res://tests/test_case.gd"


func _initialize():
	var screen = load("res://scenes/main/main.tscn").instantiate()
	root.add_child(screen)
	await process_frame
	await process_frame
	check(screen.find_child("TopHud", true, false) != null, "top HUD must be named")
	check(screen.find_child("ScenePanel", true, false) != null, "scene panel must be named")
	check(screen.find_child("LeftMenu", true, false) != null, "left menu must be named")
	check(screen.find_child("RightMenu", true, false) != null, "right menu must be named")
	check(screen.find_child("TimePanel", true, false) != null, "time panel must be named")
	check(screen.find_child("ModalLayer", true, false) != null, "modal layer must be named")
	var stat_row = screen.find_child("TopStatRow", true, false)
	check(stat_row != null and stat_row.get_child_count() > 0, "top stat row must contain segments")
	if stat_row != null and stat_row.get_child_count() > 0:
		check(stat_row.get_child(0) is HBoxContainer, "top stat entries must use icon-aware rows")
	screen.mode = "location"
	screen.call("_refresh_scene_panel")
	var cards = screen.scene_cards
	check(cards != null and cards.get_child_count() > 0, "location cards missing")
	if cards != null and cards.get_child_count() > 0:
		check(cards.get_child(0).get_script() == load("res://scripts/ui/components/scene_entry_card.gd"), "location cards must use SceneEntryCard")
	screen.call("_show_system_menu")
	check(_collect_text(screen.modal_body).contains("游戏已暂停") or _collect_text(screen.modal_body).contains("暂停"), "system menu must explain pause state")
	screen.queue_free()
	finish()


func _collect_text(node):
	var result = ""
	if node is Label or node is Button:
		result += String(node.text) + "\n"
	for child in node.get_children():
		result += _collect_text(child)
	return result
