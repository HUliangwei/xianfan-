class_name MarketPricing
extends RefCounted

const GameParamService = preload("res://scripts/foundation/core_features/environment/game_param_service.gd")


## 获取物品基础价格（递归计算配方成本）
static func get_item_base_price(state, item_id):
	var item = state.items.get(item_id, {})
	var ingredients = item.get("ingredients", {})
	if ingredients is Dictionary and not ingredients.is_empty():
		var total = 0
		for ingredient_id in ingredients.keys():
			total += get_item_base_price(state, String(ingredient_id)) * int(ingredients[ingredient_id])
		return max(1, total)
	var multiplier = GameParamService.get_float("economy.market.base_price_multiplier", 1.0)
	if state != null:
		multiplier = float(state.game_environment.get("base_price_multiplier", multiplier))
	var base = float(item.get("base_price", 1))
	if String(item.get("type", "")) == "pet" or String(item.get("type", "")) == "mount":
		var lowest = max(1.0, float(item.get("lowest_species_value", state.pet_capture_config.get("min_species_value", 60) if state != null else 60)))
		base *= float(item.get("species_value", lowest)) / lowest
	return max(1, int(round(base * multiplier)))


## 获取地点所属的市场地点 ID（附近城镇优先）
static func get_market_location_id(state, location_id):
	var location = state.locations.get(location_id, {})
	var nearby_town_id = String(location.get("nearby_town_id", ""))
	if nearby_town_id != "" and state.locations.has(nearby_town_id):
		var nearby = state.locations.get(nearby_town_id, {})
		if String(nearby.get("type", "")) == "town":
			return nearby_town_id
	return location_id


## 获取市场单元（城镇+附属村庄）的某物品总库存
static func get_market_unit_stock(state, market_location_id, item_id):
	var total = 0
	for location_id in get_market_member_ids(state, market_location_id):
		total += int(state.locations.get(location_id, {}).get("market_goods", {}).get(item_id, 0))
	return total


## 获取市场单元的某字段（如 households / garrison）总计
static func get_market_unit_source_count(state, market_location_id, field_name):
	var total: int = 0
	for location_id in get_market_member_ids(state, market_location_id):
		var loc: Dictionary = state.locations.get(location_id, {})
		var val = loc.get(String(field_name), 0)
		if val is int:
			total += int(val)
		elif val is Dictionary and String(field_name) == "garrison":
			var soldiers: Dictionary = val.get("soldiers", {})
			for st in soldiers:
				total += int(soldiers[st])
	return total


## 获取市场单元成员地点 ID 列表
static func get_market_member_ids(state, market_location_id):
	var ids = []
	for location_id in state.locations.keys():
		var location = state.locations[location_id]
		if String(location_id) == String(market_location_id) or String(location.get("nearby_town_id", "")) == String(market_location_id):
			ids.append(String(location_id))
	return ids


## 获取全地图某物品总库存（扣除 sink）
static func get_total_market_stock(state, item_id):
	var total = 0
	for location in state.locations.values():
		total += int(location.get("market_goods", {}).get(item_id, 0))
	total = max(0, total - int(state.item_sink.get(item_id, 0)))
	return total


## 获取全地图某物品平均库存
static func get_world_average_stock(state, item_id):
	var total = 0.0
	var count = 0
	for location in state.locations.values():
		var goods = location.get("market_goods", {})
		if goods.has(item_id):
			total += int(goods.get(item_id, 0))
			count += 1
	total = max(1.0, total - float(state.item_sink.get(item_id, 0)))
	if count <= 0:
		return 1.0
	return max(1.0, total / count)


## 获取市场某物品的当前价格（整数）
static func get_market_price(state, location_id, item_id):
	return int(get_market_price_breakdown(state, location_id, item_id).get("price", 1))


## 获取市场某物品的完整价格明细
static func get_market_price_breakdown(state, location_id, item_id):
	return _build_market_price_breakdown(state, location_id, item_id)


## 预览市场交易（不修改状态）
static func preview_market_transaction(state, location_id, item_id, amount, is_buy, available_money = 999999999):
	var location = state.locations.get(location_id, {})
	var goods = location.get("market_goods", {})
	var base_price = get_item_base_price(state, item_id)
	var available_local_count = int(goods.get(item_id, 0))
	var market_id = get_market_location_id(state, location_id)
	var local_count = get_market_unit_stock(state, market_id, item_id)
	var total_count = get_total_market_stock(state, item_id)
	var market_gold = int(location.get("market_gold", 0))
	var count = max(0, int(amount))
	var done = 0
	var money = 0
	var next_price = _price_by_counts(state, item_id, base_price, local_count, total_count, location_id)
	while done < count:
		next_price = _price_by_counts(state, item_id, base_price, local_count, total_count, location_id)
		if is_buy:
			if available_local_count <= 0 or local_count <= 0 or money + next_price > available_money:
				break
			available_local_count -= 1
			local_count -= 1
			total_count -= 1
			market_gold += next_price
			money += next_price
		else:
			if market_gold < next_price:
				break
			available_local_count += 1
			local_count += 1
			total_count += 1
			market_gold -= next_price
			money += next_price
		done += 1
	return {"count": done, "money": money, "market_gold": market_gold, "next_price": next_price, "local_count": local_count, "total_count": total_count}


# ---------------------------------------------------------------------------
# 内部函数
# ---------------------------------------------------------------------------

static func _build_market_price_breakdown(state, location_id, item_id, local_count_override = null, total_count_override = null, base_price_override = null):
	var market_location_id = get_market_location_id(state, location_id)
	var location = state.locations.get(market_location_id, {})
	var item = state.items.get(item_id, {})
	var base_price = get_item_base_price(state, item_id)
	if base_price_override != null:
		base_price = int(base_price_override)
	var policy_info = _get_policy_price_adjustment(state, location, item)
	base_price = max(1, int(round(float(base_price) * float(policy_info.get("multiplier", 1.0)))))
	var local_count = get_market_unit_stock(state, market_location_id, item_id)
	if local_count_override != null:
		local_count = max(0, int(local_count_override))
	var total_count = get_total_market_stock(state, item_id)
	if total_count_override != null:
		total_count = max(0, int(total_count_override))
	total_count = max(1, max(total_count, local_count))
	var demand_basis = "户口"
	var demand_source_count = get_market_unit_source_count(state, market_location_id, "households")
	var demand_per_unit = float(item.get("household_demand", _default_household_demand(item)))
	var regulated = _is_item_regulated(item, location)
	if regulated:
		demand_basis = "驻军"
		demand_source_count = get_market_unit_source_count(state, market_location_id, "garrison")
		demand_per_unit = float(item.get("soldier_demand", demand_per_unit))
	var local_base_demand = int(round(float(demand_source_count) * demand_per_unit))
	var fixed_demand_weight = float(state.game_environment.get("market_fixed_demand_weight", 0.0))
	var fixed_demand = int(round(float(item.get("market_demand", 0)) * fixed_demand_weight))
	var market_total_demand = local_base_demand + fixed_demand
	var numerator = float(total_count - local_count + market_total_demand)
	var raw_price = float(base_price) * numerator / float(total_count)
	var max_multiplier = float(state.game_environment.get("market_max_price_multiplier", 6.0))
	var max_price = max(1, int(round(float(base_price) * max_multiplier)))
	var price = int(clamp(round(raw_price), 1.0, float(max_price)))
	return {
		"price": price,
		"raw_price": raw_price,
		"base_price": int(base_price),
		"item_id": item_id,
		"location_id": location_id,
		"market_location_id": market_location_id,
		"total_count": int(total_count),
		"local_count": int(local_count),
		"local_base_demand": int(local_base_demand),
		"market_demand": int(market_total_demand),
		"fixed_market_demand": int(fixed_demand),
		"demand_basis": demand_basis,
		"demand_source_count": int(demand_source_count),
		"demand_per_unit": float(demand_per_unit),
		"regulated": regulated,
		"policy_multiplier": float(policy_info.get("multiplier", 1.0)),
		"policy_notes": policy_info.get("notes", []),
		"numerator": int(round(numerator)),
		"formula": "政策修正默认价 * (总数量 - 本市场数量 + 本市场需求（按%s计算）) / 总数量" % demand_basis
	}


static func _price_by_counts(state, item_id, base_price, local_count, total_count, location_id):
	return int(_build_market_price_breakdown(state, location_id, item_id, local_count, total_count, base_price).get("price", 1))


static func _default_household_demand(item):
	var item_type = String(item.get("type", ""))
	match item_type:
		"food":
			return 0.85
		"medicine":
			return 0.03
		"material":
			return 0.04
		"trade_good":
			return 0.05
		"weapon":
			return 0.004
		"armor":
			return 0.006
		"mount":
			return 0.003
		"pet":
			return 0.003
		"rare_good":
			return 0.001
		"service":
			return 0.015
	return 0.02


static func _is_item_regulated(item, location):
	if not bool(item.get("regulated_by_kingdom", false)):
		return false
	var scope = item.get("regulation_scope", [])
	if scope.is_empty():
		return true
	var kingdom_id = String(location.get("kingdom_id", ""))
	var location_id = String(location.get("id", ""))
	for id in scope:
		if String(id) == kingdom_id or String(id) == location_id:
			return true
	return false


static func _get_policy_price_adjustment(state, location, item):
	var kingdom_id = String(location.get("kingdom_id", ""))
	var kingdom = state.kingdoms.get(kingdom_id, {})
	var multiplier = 1.0
	var notes = []
	var item_type = String(item.get("type", ""))
	var item_id = String(item.get("id", ""))
	for card in kingdom.get("policy_cards", []):
		if not bool(card.get("enabled", true)):
			continue
		for effect in card.get("effects", []):
			if String(effect.get("type", "")) != "base_price_percent":
				continue
			var applies = false
			if effect.get("item_types", []).has(item_type):
				applies = true
			if effect.get("item_ids", []).has(item_id):
				applies = true
			if not applies:
				continue
			var percent = float(effect.get("percent", 0))
			multiplier *= 1.0 + percent / 100.0
			var sign = "+"
			if percent < 0:
				sign = ""
			notes.append("%s：%s%.1f%%" % [String(card.get("name", "政策")), sign, percent])
	return {"multiplier": clamp(multiplier, 0.5, 1.8), "notes": notes}
