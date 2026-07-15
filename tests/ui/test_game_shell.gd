extends "res://tests/test_case.gd"


func _initialize() -> void:
	var path := "res://scenes/ui/shell/game_shell.tscn"
	check(ResourceLoader.exists(path), "GameShell scene must exist")
	if ResourceLoader.exists(path):
		var shell = load(path).instantiate()
		root.add_child(shell)
		await process_frame
		for node_name in ["WorldLayer", "HudLayer", "PageLayer", "PopupLayer", "NotificationLayer", "ScreenHost", "PageHost", "PopupHost", "UiRouter"]:
			check(shell.find_child(node_name, true, false) != null, "GameShell is missing %s" % node_name)
		var legacy = shell.find_child("LegacyMain", true, false)
		var router = shell.find_child("UiRouter", true, false)
		legacy.call("_on_left_menu_pressed", "角色")
		check(router.current_page_id == &"character", "legacy menu must route to character page")
		router.current_page.action_requested.emit(&"更换装备", {})
		await process_frame
		check(router.current_page_id == &"", "feature action must close routed page before compatibility view")
		check(legacy.modal_layer.visible, "feature action must retain access to existing functional UI")
		shell.queue_free()
	finish()
