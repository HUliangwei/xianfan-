class_name CaravanSupplyService
extends RefCounted

## 从商队绑定的仓库/金库调取资金和食物
## 返回实际调取的 {money, food}，可能低于请求值
static func draw_supplies(state, caravan_id: String, request_money: int, request_food: int) -> Dictionary:
	if state == null or not state.caravans.has(caravan_id):
		return {"money": 0, "food": 0}
	var c = state.caravans[caravan_id]
	var binding: Dictionary = c.get("origin_binding", {})
	var scope: String = String(c.get("warehouse_scope", ""))
	var actual_money: int = 0
	var actual_food: int = 0

	if scope == "kingdom_capital":
		var loc_id: String = String(binding.get("location_id", ""))
		var loc = state.get_location(loc_id)
		if not loc.is_empty():
			var treasury: int = int(loc.get("treasury", 0))
			actual_money = min(request_money, treasury)
			loc["treasury"] = treasury - actual_money
			state.locations[loc_id] = loc
			# 食物从仓库取
			var wh: Dictionary = loc.get("warehouse", {})
			var grain: int = int(wh.get("grain", 0))
			actual_food = min(request_food, grain)
			wh["grain"] = grain - actual_food
			loc["warehouse"] = wh
			state.locations[loc_id] = loc
	elif scope == "family_home":
		var loc_id: String = String(binding.get("location_id", ""))
		# 从 player_homes 获取住宅仓库/金库
		if state.player_homes is Dictionary and state.player_homes.has(loc_id):
			var home: Dictionary = state.player_homes[loc_id]
			var storage: Dictionary = home.get("storage", {})
			var home_money: int = int(storage.get("money", 0))
			actual_money = min(request_money, home_money)
			storage["money"] = home_money - actual_money
			home["storage"] = storage
			state.player_homes[loc_id] = home
			# 食物
			var home_food: int = int(storage.get("food", 0))
			var home_grain: int = int(storage.get("grain", 0))
			var total_food: int = home_food + home_grain
			var grain_to_take: int = min(request_food, home_grain)
			var food_to_take: int = min(request_food - grain_to_take, home_food)
			actual_food = grain_to_take + food_to_take
			if grain_to_take > 0:
				storage["grain"] = home_grain - grain_to_take
			if food_to_take > 0:
				storage["food"] = home_food - food_to_take
			home["storage"] = storage
			state.player_homes[loc_id] = home

	return {"money": actual_money, "food": actual_food}

## 获取商队绑定仓库的可用资金
static func get_available_money(state, caravan_id: String) -> int:
	if state == null or not state.caravans.has(caravan_id):
		return 0
	var c = state.caravans[caravan_id]
	var binding: Dictionary = c.get("origin_binding", {})
	var scope: String = String(c.get("warehouse_scope", ""))
	if scope == "kingdom_capital":
		var loc_id: String = String(binding.get("location_id", ""))
		var loc = state.get_location(loc_id)
		if not loc.is_empty():
			return int(loc.get("treasury", 0))
	elif scope == "family_home":
		var loc_id: String = String(binding.get("location_id", ""))
		if state.player_homes is Dictionary and state.player_homes.has(loc_id):
			var home: Dictionary = state.player_homes[loc_id]
			return int(home.get("storage", {}).get("money", 0))
	return 0

## 获取商队绑定仓库的可用食物
static func get_available_food(state, caravan_id: String) -> int:
	if state == null or not state.caravans.has(caravan_id):
		return 0
	var c = state.caravans[caravan_id]
	var binding: Dictionary = c.get("origin_binding", {})
	var scope: String = String(c.get("warehouse_scope", ""))
	if scope == "kingdom_capital":
		var loc_id: String = String(binding.get("location_id", ""))
		var loc = state.get_location(loc_id)
		if not loc.is_empty():
			var wh: Dictionary = loc.get("warehouse", {})
			return int(wh.get("grain", 0))
	elif scope == "family_home":
		var loc_id: String = String(binding.get("location_id", ""))
		if state.player_homes is Dictionary and state.player_homes.has(loc_id):
			var home: Dictionary = state.player_homes[loc_id]
			var storage: Dictionary = home.get("storage", {})
			return int(storage.get("food", 0)) + int(storage.get("grain", 0))
	return 0

## 获取出发地驻军的可用民兵数
static func get_available_militia(state, caravan_id: String) -> int:
	if state == null or not state.caravans.has(caravan_id):
		return 0
	var c = state.caravans[caravan_id]
	var origin_id: String = String(c.get("from_location_id", ""))
	var loc = state.get_location(origin_id)
	if loc.is_empty():
		return 0
	var garrison = loc.get("garrison", {})
	if not garrison is Dictionary:
		return 0
	var soldiers: Dictionary = garrison.get("soldiers", {})
	return int(soldiers.get("soldier", 0))
