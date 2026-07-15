extends "res://tests/test_case.gd"


func _initialize():
	var marker = load("res://scripts/ui/character_marker.gd").new()
	root.add_child(marker)
	await process_frame
	marker.setup("测试 NPC", "res://missing.png")
	marker.set_highlighted(true)
	check(marker.has_method("set_highlighted"), "marker highlight API missing")
	check(marker.get_meta("highlighted", false), "marker highlight state not stored")
	var tavern = load("res://scenes/tavern/tavern_scene.tscn").instantiate()
	root.add_child(tavern)
	await process_frame
	check(tavern.find_child("InstructionOverlay", true, false) != null, "tavern instruction overlay missing")
	check(tavern.find_child("ExitPrompt", true, false) != null, "tavern exit prompt missing")
	marker.queue_free()
	tavern.queue_free()
	finish()
