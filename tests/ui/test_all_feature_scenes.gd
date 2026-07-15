extends "res://tests/test_case.gd"

const Registry = preload("res://scripts/ui/navigation/ui_page_registry.gd")


func _initialize() -> void:
	for page_id in Registry.PAGES:
		var path := String(Registry.PAGES[page_id])
		check(ResourceLoader.exists(path), "page scene missing: %s" % path)
		if not ResourceLoader.exists(path):
			continue
		var page = load(path).instantiate()
		root.add_child(page)
		await process_frame
		check(page.page_id == page_id, "page id mismatch: %s" % page_id)
		check(page.find_child("TitleLabel", true, false) != null, "page shell title missing: %s" % page_id)
		page.on_show({"verification": true})
		check(page.visible, "page must be visible after on_show: %s" % page_id)
		page.free()
	for popup_name in ["base_popup", "confirm_dialog", "quantity_dialog", "item_detail_dialog", "npc_detail_dialog", "reward_dialog", "error_dialog"]:
		var path := "res://scenes/ui/popups/%s.tscn" % popup_name
		check(ResourceLoader.exists(path), "popup scene missing: %s" % path)
		if ResourceLoader.exists(path):
			var popup = load(path).instantiate()
			root.add_child(popup)
			await process_frame
			check(popup.find_child("AcceptButton", true, false) != null, "popup action missing: %s" % popup_name)
			popup.free()
	finish()
