class_name LocationInfoBarService
extends RefCounted

const LocationMarketSummaryService = preload("res://scripts/location/location_market_summary_service.gd")


static func build_info_bar(location_id: String) -> Dictionary:
	if World.state == null:
		return {}
	var loc: Dictionary = World.get_location(location_id)
	if loc.is_empty():
		return {}
	var loc_type: String = String(loc.get("type", ""))
	var parent_town_id: String = _get_parent_town_id(loc)
	var parent_town: Dictionary = {}
	if parent_town_id != "":
		parent_town = World.get_location(parent_town_id)
	var kingdom_id: String = String(loc.get("kingdom_id", ""))
	var kingdom: Dictionary = {}
	if kingdom_id != "":
		kingdom = World.get_kingdom(kingdom_id)
	var family_id: String = String(loc.get("owner_family_id", loc.get("family_id", "")))
	var family: Dictionary = {}
	if family_id != "":
		family = World.get_family(family_id)
	var owner: Dictionary = _get_standard_owner(loc, loc_type)
	var market_id: String = LocationMarketSummaryService.get_market_id_for_location(location_id)
	var market_loc: Dictionary = {}
	if market_id != "":
		market_loc = World.get_location(market_id)
	var tooltip_text: String = LocationMarketSummaryService.build_market_tooltip(market_id)
	var tooltip_lines: Array = []
	if tooltip_text != "":
		tooltip_lines = tooltip_text.split("\n")
	var family_fallback: String = "无"
	if family_id == "" and not kingdom.is_empty():
		var ruler_family_id: String = String(kingdom.get("ruler_family_id", ""))
		if ruler_family_id != "":
			var ruling_family: Dictionary = World.get_family(ruler_family_id)
			family_fallback = String(ruling_family.get("name", "王国直属"))
		else:
			family_fallback = "王国直属"
	var market_fallback: String = "无"
	if market_id != "":
		market_fallback = market_id
	return {
		"name": String(loc.get("name", location_id)),
		"type_label": _build_type_label(loc_type, parent_town),
		"parent_town_name": String(parent_town.get("name", "")),
		"kingdom_name": String(kingdom.get("name", "无")),
		"family_name": String(family.get("name", family_fallback)),
		"standard_npc_name": String(owner.get("name", "无")),
		"standard_npc_title": String(owner.get("title", "")),
		"households": int(loc.get("households", 0)),
		"market_id": market_id,
		"market_name": String(market_loc.get("name", market_fallback)),
		"local_money": LocationMarketSummaryService.get_local_money(location_id),
		"market_total_assets": LocationMarketSummaryService.get_market_total_assets(market_id),
		"market_tooltip_lines": tooltip_lines,
		"market_tooltip": tooltip_text,
		"garrison_total": World.get_location_garrison_total(location_id),
		"food_total": World.get_location_food_total(location_id),
		"date_text": World.get_display_date(),
		"speed_value": World.get_time_scale(),
	}


static func _build_type_label(loc_type: String, parent_town: Dictionary) -> String:
	if loc_type == "town":
		return "城镇"
	if loc_type == "sect_village":
		return "仙门村庄｜所属城镇：%s" % String(parent_town.get("name", "无"))
	return "村庄｜所属城镇：%s" % String(parent_town.get("name", "无"))


static func _get_parent_town_id(loc: Dictionary) -> String:
	var parent_id: String = String(loc.get("nearby_town_id", ""))
	if parent_id == "":
		parent_id = String(loc.get("parent_town_id", ""))
	return parent_id


static func _get_standard_owner(loc: Dictionary, loc_type: String) -> Dictionary:
	var character_id: String = String(loc.get("head_character_id", ""))
	var title: String = "村长"
	if loc_type == "town":
		character_id = String(loc.get("lord_character_id", ""))
		title = "城主"
	if character_id == "":
		character_id = String(loc.get("governor_npc_id", ""))
		title = String(loc.get("governor_title", title))
	if character_id == "":
		return {"name": "无", "title": title}
	var npc: Dictionary = World.get_npc(character_id)
	return {"name": String(npc.get("name", character_id)), "title": title, "character_id": character_id}
