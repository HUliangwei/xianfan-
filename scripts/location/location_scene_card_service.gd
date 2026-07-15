class_name LocationSceneCardService
extends RefCounted

const LocationMarketSummaryService = preload("res://scripts/location/location_market_summary_service.gd")


static func build_cards(location_id: String) -> Array[Dictionary]:
	if World.state == null:
		return []
	var loc: Dictionary = World.get_location(location_id)
	if loc.is_empty():
		return []
	var loc_type: String = String(loc.get("type", ""))
	if loc_type == "town":
		return _build_town_cards(location_id, loc)
	if loc_type == "village" or loc_type == "sect_village":
		return _build_village_cards(location_id, loc)
	return [_card("close", "关闭", "离开地点场景。", &"close", {}, true)]


static func _build_town_cards(location_id: String, loc: Dictionary) -> Array[Dictionary]:
	var cards: Array[Dictionary] = []
	var kingdom_id: String = String(loc.get("kingdom_id", ""))
	if _is_capital(location_id, loc, kingdom_id):
		cards.append(_card("palace", "王宫", "进入王宫，处理王国事务。", &"location.palace", {"location_id": location_id, "kingdom_id": kingdom_id}, true))
	cards.append(_card("town_office", "城主府", "进入城主府，找城管办事。", &"location.office", {"location_id": location_id, "mode": "office", "sub_panel": "overview", "office_type": "town_office", "manager_type": "city_manager"}, true))
	cards.append(_card("npc_residence", "NPC住宅", "拜访本地点居民。", &"intel.npc_residence", _from_location_context(location_id, "npc_residence"), true))
	cards.append(_player_home_card(location_id))
	cards.append(_market_card(location_id))
	cards.append(_card("stay", "停留", "在本地点停留，让时间继续流逝。", &"location.stay", {"location_id": location_id}, true))
	cards.append(_card("recruit", "招募", "查看本地可招募兵源。", &"intel.soldier_recruit", _from_location_context(location_id, "soldier_recruit"), true))
	cards.append(_card("trade_house", "交易行", "进入拍卖行/交易入口。", &"economy.auction", {"location_id": location_id}, true))
	cards.append(_card("industry", "产业", "查看和管理本地产业。", &"economy.industry", {"location_id": location_id}, true))
	cards.append(_card("tavern", "酒馆", "进入酒馆。", &"location.tavern", _from_location_context(location_id), true))
	cards.append(_card("close", "关闭", "回到大地图。", &"close", {}, true))
	return cards


static func _build_village_cards(location_id: String, loc: Dictionary) -> Array[Dictionary]:
	var cards: Array[Dictionary] = []
	cards.append(_card("village_head_house", "村长家", "进入村长家，找村管办事。", &"location.office", {"location_id": location_id, "mode": "office", "sub_panel": "overview", "office_type": "village_head_house", "manager_type": "village_manager"}, true))
	cards.append(_card("npc_residence", "NPC住宅", "拜访本村居民。", &"intel.npc_residence", _from_location_context(location_id, "npc_residence"), true))
	cards.append(_player_home_card(location_id))
	cards.append(_market_card(location_id))
	cards.append(_card("stay", "停留", "在本地点停留，让时间继续流逝。", &"location.stay", {"location_id": location_id}, true))
	cards.append(_card("recruit", "招募", "查看本地可招募兵源。", &"intel.soldier_recruit", _from_location_context(location_id, "soldier_recruit"), true))
	cards.append(_card("pet_capture", "抓宠", "进入宠物捕捉入口。", &"companions.pet_capture", {"location_id": location_id}, true))
	cards.append(_card("resources", "资源", "查看村庄资源点和生产权重。", &"economy.village_production", {"location_id": location_id, "mode": "office", "sub_panel": "village_production"}, true))
	cards.append(_card("outskirts", "郊外", "进入村庄郊外探索棋盘。", &"location.outskirts", {"location_id": location_id}, true))
	cards.append(_card("close", "关闭", "回到大地图。", &"close", {}, true))
	return cards


static func _market_card(location_id: String) -> Dictionary:
	var market_id: String = LocationMarketSummaryService.get_market_id_for_location(location_id)
	return _card("market", "市场", "进入本地市场。", &"economy.market", {"location_id": location_id, "market_id": market_id}, true)


static func _player_home_card(location_id: String) -> Dictionary:
	var has_home: bool = false
	if World.state != null:
		has_home = World.state.player_homes.has(location_id)
	var family_name: String = "玩家"
	if World.state != null:
		var family: Dictionary = World.get_family(String(World.state.player_family_id))
		family_name = String(family.get("name", family_name))
	var title: String = "购置府邸"
	if has_home:
		title = "%s府" % _family_surname(family_name)
	return _card("player_home", title, "查看或购置玩家家族在本地的府邸。", &"intel.player_home", _from_location_context(location_id, "player_home"), true)


static func _family_surname(family_name: String) -> String:
	if family_name.length() <= 0:
		return "玩家"
	if family_name.ends_with("家族") and family_name.length() > 2:
		return family_name.substr(0, family_name.length() - 2)
	return family_name.substr(0, 1)


static func _is_capital(location_id: String, loc: Dictionary, kingdom_id: String) -> bool:
	if kingdom_id == "":
		return false
	var kingdom: Dictionary = World.get_kingdom(kingdom_id)
	return String(kingdom.get("capital_location_id", "")) == location_id


static func _card(card_id: String, title: String, description: String, action: StringName, context: Dictionary, enabled: bool) -> Dictionary:
	return {
		"card_id": card_id,
		"title": title,
		"description": description,
		"action": action,
		"context": context,
		"enabled": enabled,
		"visible": true,
	}


static func _from_location_context(location_id: String, action: String = "") -> Dictionary:
	var context: Dictionary = {
		"location_id": location_id,
		"from_location_scene": true,
		"return_action": "location.scene",
	}
	if action != "":
		context["action"] = action
	return context
