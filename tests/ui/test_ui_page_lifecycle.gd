extends "res://tests/test_case.gd"


func _initialize() -> void:
	var path := "res://scripts/ui/navigation/ui_page.gd"
	check(ResourceLoader.exists(path), "UiPage script must exist")
	if ResourceLoader.exists(path):
		var page = load(path).new()
		root.add_child(page)
		page.page_id = &"test_page"
		page.on_show({"selected_id": "npc_001"})
		check(page.visible, "on_show must reveal page")
		check(page.get_context().get("selected_id", "") == "npc_001", "on_show must copy context")
		page.on_hide()
		check(not page.visible, "on_hide must hide page")
		page.reset_page_state()
		check(page.get_context().is_empty(), "reset_page_state must clear context")
		page.queue_free()
	finish()
