class_name CaravanLogisticsSystem
extends RefCounted

const MIN_CARAVAN_MONEY = 160
const BASE_ROBBERY_CHANCE = 0.04


static func settle_month(state):
	var records = []
	var transport_needs = _build_transport_needs(state)
	_ensure_required_caravan_routes(state, records)
	_plan_monthly_routes_by_profit(state, transport_needs, records)
	_apply_caravan_costs_and_risks(state, records)
	while records.size() > 30:
		records.pop_front()
	state.flags["last_caravan_logistics_records"] = records
	state.flags["last_transport_needs"] = transport_needs


static func ensure_default_caravans(state):
	var records = []
	_ensure_required_caravan_routes(state, records)


static func trade_at_stop(state, caravan, location_id):
	var messages = []
	var location = state.locations.get(String(location_id), {})
	if location.is_empty():
		return {"caravan": caravan, "messages": messages}
	caravan["inventory"] = _clean_inventory(caravan.get("inventory", {}))
	var location_type = String(location.get("type", ""))
	if String(location_id) == String(caravan.get("to_location_id", "")) and not _clean_inventory(caravan.get("inventory", {})).is_empty():
		messages = _sell_planned_goods(state, caravan, String(location_id))
	elif location_type == "village" or location_type == "sect_village":
		messages = _load_raw_materials_at_village(state, caravan, String(location_id))
	elif location_type == "town":
		messages = _buy_planned_goods(state, caravan, String(location_id))
	caravan["inventory"] = _clean_inventory(caravan.get("inventory", {}))
	return {"caravan": caravan, "messages": messages}


static func _ensure_required_caravan_routes(state, records):
	_cleanup_generated_default_caravans(state)
	var towns = []
	for location_id in state.locations.keys():
		var location = state.locations[location_id]
		var t = String(location.get("type", ""))
		if t == "town":
			towns.append(String(location_id))
	for town_id in towns:
		var village_ids = _villages_for_town(state, String(town_id))
		if village_ids.is_empty():
			continue
		var id = "town_supply_caravan_%s" % String(town_id)
		_ensure_caravan(state, id, String(town_id), String(village_ids[0]), "town_villages", "", records)
		var caravan = state.caravans.get(id, {})
		caravan["route_villages"] = village_ids
		caravan["route_endpoints"] = [String(town_id), String(village_ids[0])]
		caravan["from_location_id"] = String(village_ids[0])
		caravan["to_location_id"] = String(town_id)
		if String(caravan.get("target_location_id", "")) == "":
			caravan["target_location_id"] = String(village_ids[0])
		state.caravans[id] = caravan


static func _cleanup_generated_default_caravans(state):
	var remove_ids = []
	for caravan_id in state.caravans.keys():
		var cid = String(caravan_id)
		var caravan = state.caravans[caravan_id]
		var scope = String(caravan.get("route_scope", ""))
		if cid.begins_with("caravan_route_") or cid.begins_with("official_caravan_") or cid.begins_with("family_caravan_") or scope == "town_pair" or scope == "official" or scope == "family_home":
			remove_ids.append(cid)
	for caravan_id in remove_ids:
		state.caravans.erase(caravan_id)


static func _villages_for_town(state, town_id):
	var result = []
	for location_id in state.locations.keys():
		var location = state.locations[location_id]
		var t = String(location.get("type", ""))
		if (t == "village" or t == "sect_village") and String(location.get("nearby_town_id", "")) == String(town_id):
			result.append(String(location_id))
	return result


static func _ensure_caravan(state, caravan_id, a, b, route_scope, kingdom_id, records):
	if state.caravans.has(caravan_id):
		return
	var origin = state.locations.get(String(a), {})
	var owner_family = String(origin.get("owner_family_id", ""))
	if owner_family == "":
		owner_family = _ruler_family_for_kingdom(state, String(origin.get("kingdom_id", kingdom_id)))
	var scope = "family"
	if String(route_scope) == "official":
		scope = "kingdom"
	var name_prefix = "商队"
	if scope == "kingdom":
		name_prefix = "官商"
	var capacity = 90
	if scope != "family":
		capacity = 140
	var guards = max(8, int(ceil(float(capacity) / max(1.0, float(state.game_environment.get("caravan_guard_capacity_divisor", 12.0))))))
	var resolved_kingdom_id = String(origin.get("kingdom_id", ""))
	if String(kingdom_id) != "":
		resolved_kingdom_id = String(kingdom_id)
	var caravan = {
		"id": caravan_id,
		"name": "%s%s" % [String(origin.get("name", a)), name_prefix],
		"position": origin.get("position", [420.0, 240.0]),
		"home_location_id": String(a),
		"route_endpoints": [String(a), String(b)],
		"route_scope": String(route_scope),
		"treasury_scope": scope,
		"kingdom_id": resolved_kingdom_id,
		"family_id": owner_family,
		"from_location_id": String(a),
		"to_location_id": String(b),
		"target_location_id": String(b),
		"capacity": capacity,
		"reserve_money": max(MIN_CARAVAN_MONEY, capacity * 5),
		"guards": {"soldier": guards},
		"wage_cost": guards * 2,
		"food_cost": max(1, int(ceil(float(capacity) / 18.0))),
		"money": max(MIN_CARAVAN_MONEY, capacity * 4),
		"inventory": {},
		"planned_item_id": "",
		"expected_unit_profit": 0,
		"expected_route_profit": 0
	}
	_update_route_schedule_fields(state, caravan)
	caravan["robbery_chance"] = _robbery_chance(caravan, state)
	state.caravans[caravan_id] = caravan
	records.append("新增%s：%s连接%s与%s。" % [name_prefix, String(caravan.get("name", caravan_id)), String(state.locations.get(String(a), {}).get("name", a)), String(state.locations.get(String(b), {}).get("name", b))])


static func _ruler_family_for_kingdom(state, kingdom_id):
	for family_id in state.families.keys():
		var family = state.families[family_id]
		if String(family.get("kingdom_id", "")) == String(kingdom_id) and (String(family.get("title", "")).contains("统治") or String(family.get("social_rank", "")).contains("王")):
			return String(family_id)
	for family_id in state.families.keys():
		if String(state.families[family_id].get("kingdom_id", "")) == String(kingdom_id):
			return String(family_id)
	return ""


static func _plan_monthly_routes_by_profit(state, transport_needs, records):
	for caravan_id in state.caravans.keys():
		var caravan = state.caravans[caravan_id]
		var endpoints = caravan.get("route_endpoints", [])
		if endpoints.size() < 2:
			endpoints = [String(caravan.get("from_location_id", "")), String(caravan.get("to_location_id", ""))]
		var best = _best_route_plan(state, String(endpoints[0]), String(endpoints[1]))
		if String(caravan.get("route_scope", "")) == "town_villages":
			var villages = caravan.get("route_villages", [])
			if not villages.is_empty():
				var index = int(state.current_month + state.current_day + abs(hash(String(caravan_id)))) % villages.size()
				var village_id = String(villages[index])
				var market_id = String(caravan.get("home_location_id", endpoints[0]))
				best = _best_village_town_plan(state, village_id, market_id)
				caravan["route_endpoints"] = [market_id, village_id]
		elif String(caravan.get("route_scope", "")) == "village_town":
			var village_id = String(endpoints[0])
			var market_id = String(endpoints[1])
			if String(state.locations.get(village_id, {}).get("type", "")) == "town":
				village_id = String(endpoints[1])
				market_id = String(endpoints[0])
			best = _best_village_town_plan(state, village_id, market_id)
		if best.is_empty():
			continue
		caravan["from_location_id"] = String(best.get("from", caravan.get("from_location_id", "")))
		caravan["to_location_id"] = String(best.get("to", caravan.get("to_location_id", "")))
		caravan["target_location_id"] = String(caravan.get("from_location_id", ""))
		_update_route_schedule_fields(state, caravan)
		caravan["planned_item_id"] = String(best.get("item_id", ""))
		caravan["expected_unit_profit"] = int(best.get("unit_profit", 0))
		caravan["expected_route_profit"] = int(best.get("route_profit", 0))
		var demand = int(transport_needs.get(String(endpoints[0]), {}).get("demand", 90))
		if String(caravan.get("route_scope", "")) != "village_town":
			demand = max(80, int(best.get("route_profit", 0)) / max(1, int(best.get("unit_profit", 1))))
		_update_caravan_scale(state, caravan_id, caravan, demand, records)


static func _update_route_schedule_fields(state, caravan):
	var from_loc = state.locations.get(String(caravan.get("from_location_id", "")), {})
	var to_loc = state.locations.get(String(caravan.get("to_location_id", "")), {})
	var a = from_loc.get("position", [0, 0])
	var b = to_loc.get("position", [0, 0])
	var distance = Vector2(float(a[0]), float(a[1])).distance_to(Vector2(float(b[0]), float(b[1])))
	var speed = float(caravan.get("map_speed", 18.0))
	caravan["route_distance"] = int(round(distance))
	caravan["route_days_estimate"] = max(1, int(ceil(distance / max(1.0, speed))))


static func _best_village_town_plan(state, village_id, market_id):
	var best = _best_route_plan(state, village_id, market_id)
	if not best.is_empty():
		return best
	return {"from": village_id, "to": market_id, "item_id": "grain", "unit_profit": 0, "route_profit": 0}


static func _best_route_plan(state, a, b):
	var best = {}
	for item_id in state.items.keys():
		var stock_a = int(state.locations.get(a, {}).get("market_goods", {}).get(item_id, 0))
		var stock_b = int(state.locations.get(b, {}).get("market_goods", {}).get(item_id, 0))
		var price_a = EconomySystem.get_market_price(state, a, String(item_id))
		var price_b = EconomySystem.get_market_price(state, b, String(item_id))
		if stock_a > 0:
			best = _consider_route_plan(best, a, b, String(item_id), price_b - price_a, min(stock_a, 60))
		if stock_b > 0:
			best = _consider_route_plan(best, b, a, String(item_id), price_a - price_b, min(stock_b, 60))
	return best


static func _consider_route_plan(best, from_id, to_id, item_id, unit_profit, amount):
	if int(unit_profit) <= 0 or int(amount) <= 0:
		return best
	var route_profit = int(unit_profit) * int(amount)
	if best.is_empty() or route_profit > int(best.get("route_profit", -999999)):
		return {"from": from_id, "to": to_id, "item_id": item_id, "unit_profit": int(unit_profit), "route_profit": route_profit}
	return best


static func _load_raw_materials_at_village(state, caravan, location_id):
	var messages = []
	var location = state.locations.get(location_id, {})
	var goods = location.get("market_goods", {})
	var capacity = max(40, int(caravan.get("capacity", 80)))
	var space = max(0, capacity - _inventory_total(caravan.get("inventory", {})))
	if space <= 0:
		return messages
	var candidates = []
	for item_id in goods.keys():
		var item = state.items.get(String(item_id), {})
		if bool(item.get("raw_material", false)) and int(goods.get(item_id, 0)) > 0:
			candidates.append(String(item_id))
	candidates.sort_custom(func(a, b): return EconomySystem.get_market_price(state, location_id, a) > EconomySystem.get_market_price(state, location_id, b))
	for item_id in candidates:
		if space <= 0:
			break
		var buy_count = min(space, int(goods.get(item_id, 0)), max(5, int(capacity * 0.28)))
		if buy_count <= 0:
			continue
		var result = EconomySystem.buy_from_market(state, location_id, item_id, buy_count, int(caravan.get("money", 0)))
		var bought = int(result.get("count", 0))
		if bought <= 0:
			continue
		var inv = caravan.get("inventory", {})
		inv[item_id] = int(inv.get(item_id, 0)) + bought
		caravan["inventory"] = inv
		caravan["money"] = int(caravan.get("money", 0)) - int(result.get("money", 0))
		space -= bought
		messages.append("装载%s×%d" % [String(state.items.get(item_id, {}).get("name", item_id)), bought])
	return messages


static func _unload_at_town(state, caravan, location_id):
	var messages = []
	var inv = caravan.get("inventory", {})
	for item_id in inv.keys():
		var count = int(inv.get(item_id, 0))
		if count <= 0:
			continue
		var sell_count = min(count, max(5, int(int(caravan.get("capacity", 80)) * 0.35)))
		var result = EconomySystem.sell_to_market(state, location_id, String(item_id), sell_count)
		var sold = int(result.get("count", 0))
		if sold <= 0:
			continue
		inv[item_id] = count - sold
		caravan["money"] = int(caravan.get("money", 0)) + int(result.get("money", 0))
		messages.append("卸入%s×%d" % [String(state.items.get(String(item_id), {}).get("name", item_id)), sold])
	caravan["inventory"] = inv
	return messages


static func _buy_planned_goods(state, caravan, location_id):
	var messages = []
	var item_id = String(caravan.get("planned_item_id", ""))
	if item_id == "":
		return messages
	var inventory = _clean_inventory(caravan.get("inventory", {}))
	var current_load = _inventory_amount(inventory)
	var capacity = int(caravan.get("capacity", 0))
	var amount = max(0, capacity - current_load)
	if amount <= 0:
		return messages
	var result = EconomySystem.buy_from_market(state, location_id, item_id, amount, int(caravan.get("money", 0)))
	var bought = int(result.get("count", 0))
	if bought <= 0:
		return messages
	caravan["money"] = int(caravan.get("money", 0)) - int(result.get("money", 0))
	inventory[item_id] = int(inventory.get(item_id, 0)) + bought
	caravan["inventory"] = inventory
	var location = state.locations.get(location_id, {})
	var unit_price = int(int(result.get("money", 0)) / bought) if bought > 0 else 0
	messages.append("商队在%s购入%s×%d，单价%d。" % [String(location.get("name", location_id)), String(state.items.get(item_id, {}).get("name", item_id)), bought, unit_price])
	return messages


static func _sell_planned_goods(state, caravan, location_id):
	var messages = []
	var inventory = _clean_inventory(caravan.get("inventory", {}))
	if inventory.is_empty():
		return messages
	var location = state.locations.get(location_id, {})
	for item_id in inventory.keys():
		var amount = int(inventory[item_id])
		if amount <= 0:
			continue
		var result = EconomySystem.sell_to_market(state, location_id, String(item_id), amount)
		var sold = int(result.get("count", 0))
		if sold <= 0:
			continue
		caravan["money"] = int(caravan.get("money", 0)) + int(result.get("money", 0))
		var unit_price = int(int(result.get("money", 0)) / sold) if sold > 0 else 0
		messages.append("商队在%s卖出%s×%d，单价%d。" % [String(location.get("name", location_id)), String(state.items.get(String(item_id), {}).get("name", item_id)), sold, unit_price])
		inventory[item_id] = int(inventory[item_id]) - sold
	caravan["inventory"] = _clean_inventory(inventory)
	return messages


static func _clean_inventory(inventory):
	var cleaned = {}
	for item_id in inventory.keys():
		var amount = int(inventory[item_id])
		if amount > 0:
			cleaned[String(item_id)] = amount
	return cleaned


static func _inventory_amount(inventory):
	var total = 0
	for item_id in inventory.keys():
		total += int(inventory[item_id])
	return total


static func _build_transport_needs(state):
	var needs = {}
	for location_id in state.locations.keys():
		var location = state.locations[location_id]
		var location_type = String(location.get("type", ""))
		if location_type != "village" and location_type != "sect_village":
			continue
		var market_id = EconomySystem.get_market_location_id(state, location_id)
		if market_id == location_id or not state.locations.has(market_id):
			continue
		var village_goods = location.get("market_goods", {})
		var market = state.locations[market_id]
		var market_goods = market.get("market_goods", {})
		var demand = 0
		for item_id in village_goods.keys():
			var item = state.items.get(String(item_id), {})
			if not bool(item.get("raw_material", false)):
				continue
			var village_count = int(village_goods.get(item_id, 0))
			var town_count = int(market_goods.get(item_id, 0))
			var household_need = int(round(float(market.get("households", 0)) * float(item.get("household_demand", 0.02))))
			var target = max(20, household_need + int(item.get("market_demand", 0)))
			if village_count > 20 or town_count < target:
				demand += max(0, int(village_count * 0.35)) + max(0, target - town_count)
		if demand > 0:
			needs[String(location_id)] = {
				"market_id": market_id,
				"demand": demand
			}
	return needs


static func _adjust_existing_caravans(state, transport_needs, records):
	var covered = {}
	for caravan_id in state.caravans.keys():
		var caravan = state.caravans[caravan_id]
		var from_id = String(caravan.get("from_location_id", ""))
		var to_id = String(caravan.get("to_location_id", ""))
		var village_id = from_id
		if state.locations.has(to_id):
			var to_type = String(state.locations[to_id].get("type", ""))
			if to_type == "village" or to_type == "sect_village":
				village_id = to_id
		var need = transport_needs.get(village_id, {})
		var demand = int(need.get("demand", 80))
		covered[village_id] = true
		_update_caravan_scale(state, caravan_id, caravan, demand, records)
	for village_id in transport_needs.keys():
		if covered.has(village_id):
			continue
		_create_logistics_caravan(state, String(village_id), transport_needs[village_id], records)


static func _update_caravan_scale(state, caravan_id, caravan, demand, records):
	var old_capacity = int(caravan.get("capacity", max(80, _inventory_total(caravan.get("inventory", {})) + 40)))
	var demand_ratio = float(state.game_environment.get("caravan_capacity_demand_ratio", 0.75))
	var target_capacity = clamp(int(round(float(demand) * demand_ratio)), 60, 420)
	var new_capacity = int(round(lerp(float(old_capacity), float(target_capacity), 0.45)))
	caravan["capacity"] = new_capacity
	var guard_divisor = max(1.0, float(state.game_environment.get("caravan_guard_capacity_divisor", 12.0)))
	var guards = max(8, int(ceil(float(new_capacity) / guard_divisor)))
	caravan["guards"] = {"soldier": guards}
	caravan["wage_cost"] = guards * 2
	caravan["food_cost"] = max(1, int(ceil(float(new_capacity) / 18.0)))
	caravan["robbery_chance"] = _robbery_chance(caravan, state)
	caravan["reserve_money"] = max(MIN_CARAVAN_MONEY, new_capacity * 5)
	state.caravans[caravan_id] = caravan
	if abs(new_capacity - old_capacity) >= 20:
		records.append("%s根据运输需求把规模调整为%d，护卫%d人。" % [String(caravan.get("name", caravan_id)), new_capacity, guards])


static func _create_logistics_caravan(state, village_id, need, records):
	var village = state.locations.get(village_id, {})
	var market_id = String(need.get("market_id", ""))
	var market = state.locations.get(market_id, {})
	if village.is_empty() or market.is_empty():
		return
	var caravan_id = "caravan_%s_%s_auto" % [village_id, market_id]
	if state.caravans.has(caravan_id):
		return
	var position = market.get("position", village.get("position", [420.0, 240.0]))
	var demand_ratio = float(state.game_environment.get("caravan_capacity_demand_ratio", 0.75))
	var capacity = clamp(int(round(float(need.get("demand", 80)) * demand_ratio)), 60, 300)
	var guard_divisor = max(1.0, float(state.game_environment.get("caravan_guard_capacity_divisor", 12.0)))
	var guards = max(8, int(ceil(float(capacity) / guard_divisor)))
	var family_id = String(village.get("owner_family_id", ""))
	if family_id == "":
		family_id = String(market.get("owner_family_id", ""))
	var caravan = {
		"id": caravan_id,
		"name": "%s商队" % String(village.get("name", "村庄")),
		"position": position,
		"from_location_id": market_id,
		"to_location_id": village_id,
		"target_location_id": village_id,
		"family_id": family_id,
		"capacity": capacity,
		"reserve_money": max(MIN_CARAVAN_MONEY, capacity * 5),
		"guards": {"soldier": guards},
		"wage_cost": guards * 2,
		"food_cost": max(1, int(ceil(float(capacity) / 18.0))),
		"money": max(MIN_CARAVAN_MONEY, capacity * 4),
		"inventory": {}
	}
	caravan["robbery_chance"] = _robbery_chance(caravan, state)
	state.caravans[caravan_id] = caravan
	records.append("因%s与%s运输需求上升，新增%s。" % [
		String(village.get("name", village_id)),
		String(market.get("name", market_id)),
		String(caravan.get("name", caravan_id))
	])


static func _apply_caravan_costs_and_risks(state, records):
	var removed = []
	for caravan_id in state.caravans.keys():
		var caravan = state.caravans[caravan_id]
		var wage = int(caravan.get("wage_cost", int(caravan.get("guards", {}).get("soldier", 0)) * 2))
		var food = int(caravan.get("food_cost", 3))
		caravan["money"] = int(caravan.get("money", 0)) - wage
		caravan["food"] = max(0, int(caravan.get("food", 0)) - food)
		if String(caravan.get("treasury_scope", "family")) == "kingdom" and state.kingdoms.has(String(caravan.get("kingdom_id", ""))):
			var kingdom_id = String(caravan.get("kingdom_id", ""))
			var kingdom = state.kingdoms[kingdom_id]
			var resources = kingdom.get("resources", {})
			if int(caravan.get("money", 0)) < MIN_CARAVAN_MONEY:
				var treasury_key = "money"
				if resources.has("treasury"):
					treasury_key = "treasury"
				var draw = min(MIN_CARAVAN_MONEY - int(caravan.get("money", 0)), int(resources.get(treasury_key, 0)))
				resources[treasury_key] = int(resources.get(treasury_key, 0)) - draw
				caravan["money"] = int(caravan.get("money", 0)) + draw
			var food_draw = min(food, int(resources.get("food", resources.get("grain", 0))))
			if resources.has("food"):
				resources["food"] = int(resources.get("food", 0)) - food_draw
			else:
				resources["grain"] = int(resources.get("grain", 0)) - food_draw
			kingdom["resources"] = resources
			state.kingdoms[kingdom_id] = kingdom
		var family_id = String(caravan.get("family_id", ""))
		if String(caravan.get("treasury_scope", "family")) != "kingdom" and family_id != "" and state.families.has(family_id):
			var family = state.families[family_id]
			var resources = family.get("resources", {})
			if int(caravan.get("money", 0)) < MIN_CARAVAN_MONEY:
				var draw = min(MIN_CARAVAN_MONEY - int(caravan.get("money", 0)), int(resources.get("money", 0)))
				resources["money"] = int(resources.get("money", 0)) - draw
				caravan["money"] = int(caravan.get("money", 0)) + draw
			var food_draw = min(food, int(resources.get("food", resources.get("grain", 0))))
			if resources.has("food"):
				resources["food"] = int(resources.get("food", 0)) - food_draw
			else:
				resources["grain"] = int(resources.get("grain", 0)) - food_draw
			family["resources"] = resources
			state.families[family_id] = family
		var robbery_chance = float(caravan.get("robbery_chance", _robbery_chance(caravan, state)))
		if randf() < robbery_chance:
			var loss = _apply_robbery_loss(caravan)
			records.append("%s途中遇劫，损失%s，商路价格可能上涨。" % [String(caravan.get("name", caravan_id)), _format_goods(state, loss)])
			state.add_chronicle_record({
				"id": "record_%d_%02d_%03d" % [state.current_year, state.current_month, state.chronicle_records.size() + 1],
				"year": state.current_year,
				"month": state.current_month,
				"day": state.current_day,
				"type": "caravan_robbery",
				"title": "%s遇劫" % String(caravan.get("name", caravan_id)),
				"summary": "%s途中遇劫，损失%s，商路价格可能上涨。" % [String(caravan.get("name", caravan_id)), _format_goods(state, loss)],
				"related_ids": [caravan_id]
			})
		caravan["inventory"] = _clean_inventory(caravan.get("inventory", {}))
		if int(caravan.get("money", 0)) <= 0 and _inventory_total(caravan.get("inventory", {})) <= 0:
			removed.append(caravan_id)
		else:
			state.caravans[caravan_id] = caravan
	for caravan_id in removed:
		records.append("%s因资金断裂解散。" % String(state.caravans.get(caravan_id, {}).get("name", caravan_id)))
		state.caravans.erase(caravan_id)


static func _apply_robbery_loss(caravan):
	var loss = {}
	var inv = caravan.get("inventory", {})
	for item_id in inv.keys():
		var count = int(inv[item_id])
		if count <= 0:
			continue
		var lost = max(1, int(ceil(float(count) * randf_range(0.18, 0.45))))
		inv[item_id] = max(0, count - lost)
		loss[String(item_id)] = lost
	caravan["inventory"] = inv
	caravan["money"] = max(0, int(caravan.get("money", 0)) - max(20, int(caravan.get("money", 0) * 0.25)))
	return loss


static func _robbery_chance(caravan, state = null):
	var capacity = max(1, int(caravan.get("capacity", 80)))
	var guards = max(0, int(caravan.get("guards", {}).get("soldier", 0)))
	var current_load = _inventory_total(caravan.get("inventory", {}))
	var guard_ratio = float(guards) / max(1.0, float(capacity) / 12.0)
	var load_pressure = clamp(float(current_load) / float(capacity), 0.0, 1.8)
	var env = {}
	if state != null:
		env = state.game_environment
	var base = float(env.get("caravan_base_robbery_chance", BASE_ROBBERY_CHANCE))
	var load_factor = float(env.get("caravan_load_robbery_factor", 0.055))
	var guard_factor = float(env.get("caravan_guard_robbery_factor", 0.018))
	var min_chance = float(env.get("caravan_min_robbery_chance", 0.015))
	var max_chance = float(env.get("caravan_max_robbery_chance", 0.22))
	var chance = base + load_pressure * load_factor - guard_ratio * guard_factor
	return clamp(chance, min_chance, max_chance)


static func _inventory_total(inventory):
	var total = 0
	for item_id in inventory.keys():
		total += max(0, int(inventory[item_id]))
	return total


static func _format_goods(state, goods):
	if goods.is_empty():
		return "少量货物"
	var parts = []
	for item_id in goods.keys():
		var item = state.items.get(String(item_id), {})
		parts.append("%s×%d" % [String(item.get("name", item_id)), int(goods[item_id])])
	return "、".join(parts)
