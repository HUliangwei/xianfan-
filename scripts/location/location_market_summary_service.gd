class_name LocationMarketSummaryService
extends RefCounted


static func get_market_id_for_location(location_id: String) -> String:
	if World.state == null:
		return ""
	var loc: Dictionary = World.get_location(location_id)
	if loc.is_empty():
		return ""
	var market_id: String = String(loc.get("market_id", ""))
	if market_id != "":
		return market_id
	market_id = String(loc.get("nearby_town_id", ""))
	if market_id != "":
		return market_id
	market_id = String(loc.get("parent_town_id", ""))
	if market_id != "":
		return market_id
	if String(loc.get("type", "")) == "town":
		return location_id
	return ""


static func get_market_locations(market_id: String) -> Array:
	var result: Array = []
	if World.state == null or market_id == "":
		return result
	for loc_id in World.state.locations.keys():
		var loc: Dictionary = World.state.locations[loc_id]
		var current_market_id: String = get_market_id_for_location(String(loc_id))
		if current_market_id == market_id:
			result.append(loc.duplicate(true))
	return result


static func get_local_money(location_id: String) -> int:
	if World.state == null:
		return 0
	var loc: Dictionary = World.get_location(location_id)
	if loc.is_empty():
		return 0
	var money: int = int(loc.get("money", 0))
	money += int(loc.get("treasury", 0))
	var warehouse: Dictionary = loc.get("warehouse", {})
	money += int(warehouse.get("money", 0))
	return money


static func get_market_total_assets(market_id: String) -> int:
	var total: int = 0
	for loc in get_market_locations(market_id):
		if loc is Dictionary:
			total += get_local_money(String(loc.get("id", "")))
	return total


static func build_market_tooltip(market_id: String) -> String:
	if market_id == "":
		return "无所属市场。"
	var lines: Array[String] = []
	for loc in get_market_locations(market_id):
		if loc is Dictionary:
			var loc_id: String = String(loc.get("id", ""))
			lines.append("%s：%d" % [String(loc.get("name", loc_id)), get_local_money(loc_id)])
	if lines.is_empty():
		return "该市场暂无地点资金明细。"
	return "\n".join(lines)
