extends "res://tests/test_case.gd"


func _initialize() -> void:
	var path := "res://scripts/ui/navigation/ui_router.gd"
	check(ResourceLoader.exists(path), "UiRouter script must exist")
	if ResourceLoader.exists(path):
		var host := Control.new()
		root.add_child(host)
		var router = load(path).new()
		host.add_child(router)
		router.page_host = host
		router.register_page(&"character", "res://scenes/ui/pages/character_page.tscn")
		var first = router.open_page(&"character", {"selected_id": "player"})
		check(first != null, "registered page must open")
		check(router.current_page_id == &"character", "router must track current page")
		router.close_page()
		check(router.current_page_id == &"", "close_page must clear current page")
		var second = router.open_page(&"character")
		check(first == second, "cache-after-open page must reuse its instance")
		host.queue_free()
	finish()
