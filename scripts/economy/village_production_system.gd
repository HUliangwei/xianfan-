class_name VillageProductionSystem
extends RefCounted

const DEFAULT_FLOOR_RATIO = 0.12
const DEFAULT_CAP_PER_HOUSEHOLD = 0.42


static func settle_month(state):
	var records = []
	for location_id in state.locations.keys():
		var location = state.locations[location_id]
		var location_type = String(location.get("type", ""))
		if location_type != "village" and location_type != "sect_village":
			continue
		var outputs = _get_outputs_for_village(state, location_id, location)
		if outputs.is_empty():
			continue
		var market_id = EconomySystem.get_market_location_id(state, location_id)
		if not state.locations.has(market_id):
			market_id = location_id
		var market = state.locations[market_id]
		var goods = location.get("market_goods", {})
		var weights = _adjust_weights_by_price(state, market_id, outputs)
		var default_cap = float(state.game_environment.get("village_output_per_household", DEFAULT_CAP_PER_HOUSEHOLD))
		var cap = int(round(float(location.get("households", 0)) * float(location.get("raw_output_cap_per_household", default_cap))))
		cap = max(outputs.size(), cap)
		var default_floor = float(state.game_environment.get("village_output_floor_ratio", DEFAULT_FLOOR_RATIO))
		var produced = _allocate_output(cap, weights, float(location.get("raw_output_floor", default_floor)))
		for item_id in produced.keys():
			var amount = int(produced[item_id])
			if amount <= 0:
				continue
			goods[item_id] = int(goods.get(item_id, 0)) + amount
		location["market_goods"] = goods
		location["production_policy"] = weights
		state.locations[location_id] = location
		records.append("%s本月产出%s，暂存村集；价格按%s市场结算。" % [
			String(location.get("name", location_id)),
			_format_goods(state, produced),
			String(market.get("name", market_id))
		])
	while records.size() > 30:
		records.pop_front()
	state.flags["last_village_production_records"] = records


static func _get_outputs_for_village(state, location_id, location):
	var configured = location.get("raw_outputs", {})
	if not configured.is_empty():
		return configured
	var outputs = {}
	for item_id in state.items.keys():
		var item = state.items[item_id]
		if not bool(item.get("raw_material", false)):
			continue
		for origin_id in item.get("origin_locations", []):
			if String(origin_id) == String(location_id):
				outputs[String(item_id)] = max(1, int(item.get("monthly_yield", 8)))
				break
	return outputs


static func _adjust_weights_by_price(state, market_id, outputs):
	var weights = {}
	var total = 0.0
	for item_id in outputs.keys():
		var base_weight = max(1.0, float(outputs[item_id]))
		var base_price = max(1, EconomySystem.get_item_base_price(state, String(item_id)))
		var price = max(1, EconomySystem.get_market_price(state, market_id, String(item_id)))
		var price_pressure = clamp(float(price) / float(base_price), 0.65, 2.2)
		var weight = base_weight * price_pressure
		weights[String(item_id)] = weight
		total += weight
	if total <= 0.0:
		return outputs
	return weights


static func _allocate_output(cap, weights, floor_ratio):
	var result = {}
	var keys = weights.keys()
	if keys.is_empty():
		return result
	var floor_amount = max(1, int(round(float(cap) * clamp(floor_ratio, 0.0, 0.5) / float(keys.size()))))
	var remaining = max(0, int(cap) - floor_amount * keys.size())
	var total_weight = 0.0
	for item_id in keys:
		result[String(item_id)] = floor_amount
		total_weight += max(0.0, float(weights[item_id]))
	if remaining <= 0 or total_weight <= 0.0:
		return result
	for item_id in keys:
		var extra = int(round(float(remaining) * max(0.0, float(weights[item_id])) / total_weight))
		result[String(item_id)] = int(result[String(item_id)]) + extra
	return result


static func _format_goods(state, goods):
	var parts = []
	for item_id in goods.keys():
		var item = state.items.get(String(item_id), {})
		parts.append("%s×%d" % [String(item.get("name", item_id)), int(goods[item_id])])
	if parts.is_empty():
		return "无"
	return "、".join(parts)
