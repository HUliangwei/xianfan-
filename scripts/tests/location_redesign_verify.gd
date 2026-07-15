## Location redesign verification.
## Run: godot --headless --path <project> --script res://scripts/tests/location_redesign_verify.gd --quit
extends SceneTree

const LocationSceneCardService = preload("res://scripts/location/location_scene_card_service.gd")
const LocationInfoBarService = preload("res://scripts/location/location_info_bar_service.gd")
const LocationStayService = preload("res://scripts/location/location_stay_service.gd")
const OutskirtsBoardService = preload("res://scripts/location/outskirts_board_service.gd")
const PalaceSceneService = preload("res://scripts/location/palace_scene_service.gd")

var _passed: int = 0
var _failed: int = 0


func _init() -> void:
	print("\n=== Location Redesign Verify ===")
	_prepare_world()
	_test("town cards include required entries", _test_town_cards)
	_test("village cards include required entries", _test_village_cards)
	_test("info bar includes required fields", _test_info_bar)
	_test("stay service stores and clears state", _test_stay_service)
	_test("outskirts board has 16 tiles and event feedback", _test_outskirts_board)
	_test("palace context is null-safe", _test_palace_context)
	print("Location redesign verify: %d passed, %d failed" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)


func _prepare_world() -> void:
	if not World.has_world():
		World.create_new_world({})


func _test(name: String, fn: Callable) -> void:
	var ok: bool = fn.call()
	if ok:
		_passed += 1
		print("PASS: %s" % name)
	else:
		_failed += 1
		print("FAIL: %s" % name)


func _test_town_cards() -> bool:
	var town_id: String = _first_location_of_type("town")
	if town_id == "":
		print("  no town found")
		return false
	var cards: Array = LocationSceneCardService.build_cards(town_id)
	return _has_card(cards, "town_office") \
		and _has_card(cards, "npc_residence") \
		and _has_card(cards, "market") \
		and _has_card(cards, "stay") \
		and _has_card(cards, "recruit") \
		and _has_card(cards, "trade_house") \
		and _has_card(cards, "industry") \
		and _has_card(cards, "tavern") \
		and _has_card(cards, "close")


func _test_village_cards() -> bool:
	var village_id: String = _first_location_of_type("village")
	if village_id == "":
		print("  no village found")
		return false
	var cards: Array = LocationSceneCardService.build_cards(village_id)
	return _has_card(cards, "village_head_house") \
		and _has_card(cards, "npc_residence") \
		and _has_card(cards, "market") \
		and _has_card(cards, "stay") \
		and _has_card(cards, "recruit") \
		and _has_card(cards, "pet_capture") \
		and _has_card(cards, "resources") \
		and _has_card(cards, "outskirts") \
		and _has_card(cards, "close")


func _test_info_bar() -> bool:
	var location_id: String = _first_location_of_type("village")
	if location_id == "":
		location_id = _first_location_of_type("town")
	if location_id == "":
		return false
	var info: Dictionary = LocationInfoBarService.build_info_bar(location_id)
	var required: Array[String] = [
		"name",
		"type_label",
		"kingdom_name",
		"family_name",
		"standard_npc_name",
		"standard_npc_title",
		"households",
		"market_name",
		"local_money",
		"market_total_assets",
		"market_tooltip_lines",
		"garrison_total",
		"food_total",
		"date_text",
		"speed_value",
	]
	for key in required:
		if not info.has(key):
			print("  missing info field: %s" % key)
			return false
	return String(info.get("name", "")) != ""


func _test_stay_service() -> bool:
	var location_id: String = _first_location_of_type("town")
	if location_id == "":
		return false
	LocationStayService.start_stay(location_id)
	if not LocationStayService.is_staying():
		return false
	if LocationStayService.get_stay_location_id() != location_id:
		return false
	LocationStayService.stop_stay(location_id)
	return not LocationStayService.is_staying()


func _test_outskirts_board() -> bool:
	var location_id: String = _first_location_of_type("village")
	if location_id == "":
		return false
	var run: Dictionary = OutskirtsBoardService.create_run(location_id)
	var tiles: Array = run.get("tiles", [])
	if tiles.size() != 16:
		print("  tile count was %d" % tiles.size())
		return false
	run["position"] = 1
	var result: Dictionary = OutskirtsBoardService.resolve_tile(run)
	return String(result.get("message", "")) != "" and run.get("log", []).size() > 0


func _test_palace_context() -> bool:
	var town_id: String = _first_location_of_type("town")
	if town_id == "":
		return false
	var loc: Dictionary = World.get_location(town_id)
	var kingdom_id: String = String(loc.get("kingdom_id", ""))
	var ctx: Dictionary = PalaceSceneService.build_palace_context(town_id, kingdom_id)
	return ctx.has("civil_officials") and ctx.has("military_officials") and ctx.has("kingdom_name")


func _first_location_of_type(location_type: String) -> String:
	if World.state == null:
		return ""
	for location_id in World.state.locations.keys():
		var loc: Dictionary = World.state.locations[location_id]
		if String(loc.get("type", "")) == location_type:
			return String(location_id)
	return ""


func _has_card(cards: Array, card_id: String) -> bool:
	for card in cards:
		if card is Dictionary and String(card.get("card_id", "")) == card_id:
			return true
	print("  missing card: %s" % card_id)
	return false
