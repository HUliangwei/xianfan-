extends RefCounted
class_name CaravanSystem

const CaravanDelegateAI = preload("res://scripts/economy/caravan/caravan_delegate_ai.gd")
const CaravanPlanService = preload("res://scripts/economy/caravan/caravan_plan_service.gd")


## 获取所有商队
static func get_caravans(state):
	if state == null:
		return {}
	return state.caravans


## 打劫商队
static func rob_caravan(state, caravan_id):
	if state == null:
		return
	var caravan = state.caravans.get(caravan_id, {})
	if caravan.is_empty():
		return
	for item_id in caravan.get("inventory", {}).keys():
		state.inventory[item_id] = int(state.inventory.get(item_id, 0)) + int(caravan["inventory"][item_id])
	var family = state.get_player_family()
	var resources = family.get("resources", {})
	resources["money"] = int(resources.get("money", 0)) + int(caravan.get("money", 0))
	family["resources"] = resources
	state.families[state.player_family_id] = family
	state.caravans.erase(caravan_id)
	EventBus.notice_requested.emit("你打劫了商队，获得其货物和钱财。")
	EventBus.world_state_changed.emit()


## 从商队购买物品
static func buy_from_caravan(state, caravan_id, item_id, amount):
	if state == null:
		return
	var caravan = state.caravans.get(caravan_id, {})
	if caravan.is_empty():
		return
	var inv = caravan.get("inventory", {})
	var count = min(max(0, int(amount)), int(inv.get(item_id, 0)))
	if count <= 0:
		return
	var item = state.items.get(item_id, {})
	var price = int(item.get("base_price", 1))
	var can_buy = int(min(count, int(int(state.personal_money.get("player", 0)) / max(1, price))))
	if can_buy <= 0:
		EventBus.notice_requested.emit("金币不足。")
		return
	state.personal_money["player"] = int(state.personal_money.get("player", 0)) - can_buy * price
	inv[item_id] = int(inv.get(item_id, 0)) - can_buy
	caravan["inventory"] = inv
	caravan["money"] = int(caravan.get("money", 0)) + can_buy * price
	state.caravans[caravan_id] = caravan
	state.inventory[item_id] = int(state.inventory.get(item_id, 0)) + can_buy
	EventBus.world_state_changed.emit()


## 判断玩家是否可与商队交互
static func can_interact_with_caravan(state, caravan_id):
	var caravan = state.caravans.get(caravan_id, {})
	if caravan.is_empty():
		return false
	var pos = caravan.get("position", [999999.0, 999999.0])
	var player = Vector2(float(state.player_map_position[0]), float(state.player_map_position[1]))
	return player.distance_to(Vector2(float(pos[0]), float(pos[1]))) <= 35.0


## 获取商队位置
static func get_caravan_position(state, caravan_id):
	return state.caravans.get(caravan_id, {}).get("position", [0, 0])


## 获取待命商队的显示位置（地点坐标 + 偏移）
static func get_standby_position(state, caravan, index: int = 0):
	var current_loc_id: String = String(caravan.get("current_location_id", ""))
	var origin_id: String = String(caravan.get("from_location_id", ""))
	if current_loc_id == "":
		current_loc_id = origin_id
	var loc = state.get_location(current_loc_id)
	if loc.is_empty():
		return caravan.get("position", [0.0, 0.0])
	var pos = loc.get("position", [0.0, 0.0])
	return [float(pos[0]) + 30 * (index + 1), float(pos[1]) + 20 * (index + 1)]


## 确保商队数据结构完整（统一行动方案字段）
static func ensure_caravan_data_structure(state):
	if state == null:
		return
	if not state.caravans is Dictionary:
		return
	for c_id in state.caravans.keys():
		var caravan = state.caravans[c_id]
		# 统一 caravan_type
		var ct: String = String(caravan.get("caravan_type", ""))
		if ct == "official":
			caravan["caravan_type"] = "kingdom"
			ct = "kingdom"
		elif ct == "":
			if String(caravan.get("family_id", "")) != "":
				caravan["caravan_type"] = "family"
				ct = "family"
			else:
				caravan["caravan_type"] = "family"
				ct = "family"
		# 设置 map_label
		if ct == "kingdom":
			caravan["map_label"] = "王国"
		elif ct == "family":
			caravan["map_label"] = "家族"
		else:
			caravan["map_label"] = String(caravan.get("map_label", "家族"))
		# 设置 owner_id
		if not caravan.has("owner_id") or String(caravan.get("owner_id", "")) == "":
			if ct == "kingdom":
				# 尝试从 kingdoms 反查 kingdom_id
				var found_kingdom_id = ""
				for k_id in state.kingdoms:
					var kingdom = state.kingdoms[k_id]
					if String(kingdom.get("ruler_family_id", "")) == String(caravan.get("family_id", "")):
						found_kingdom_id = String(k_id)
						break
				caravan["owner_id"] = found_kingdom_id if found_kingdom_id != "" else String(caravan.get("family_id", ""))
			else:
				caravan["owner_id"] = String(caravan.get("family_id", ""))
		# mode
		caravan["mode"] = String(caravan.get("mode", "travel"))
		# auto_delegate
		if not caravan.has("auto_delegate"):
			caravan["auto_delegate"] = true
		# route_plan
		if not caravan.has("route_plan"):
			caravan["route_plan"] = {}
		var rp: Dictionary = caravan.get("route_plan", {})
		if not rp.has("origin_location_id"):
			rp["origin_location_id"] = String(caravan.get("from_location_id", ""))
		if not rp.has("destination_location_id"):
			rp["destination_location_id"] = String(caravan.get("to_location_id", ""))
		caravan["route_plan"] = rp
		# trade_plan
		if not caravan.has("trade_plan"):
			caravan["trade_plan"] = {}
		var tp: Dictionary = caravan.get("trade_plan", {})
		if not tp.has("goods"):
			tp["goods"] = []
		if not tp.has("destination_action"):
			tp["destination_action"] = String(caravan.get("planned_action", "sell"))
		caravan["trade_plan"] = tp
		# fund_plan
		if not caravan.has("fund_plan"):
			caravan["fund_plan"] = {}
		var fp: Dictionary = caravan.get("fund_plan", {})
		if not fp.has("carried_money"):
			fp["carried_money"] = int(caravan.get("money", 500))
		caravan["fund_plan"] = fp
		# guard_plan
		if not caravan.has("guard_plan"):
			caravan["guard_plan"] = {}
		var gp: Dictionary = caravan.get("guard_plan", {})
		if not gp.has("soldier_type_id"):
			gp["soldier_type_id"] = "soldier"
		if not gp.has("soldier_count"):
			var guards_data = caravan.get("guards", {})
			var guard_count = 0
			if guards_data is Dictionary:
				guard_count = int(guards_data.get("soldier", 0))
			gp["soldier_count"] = guard_count
		caravan["guard_plan"] = gp
		# 迁移到新 plan 结构
		CaravanPlanService.ensure_plan_structure(state, String(c_id))
		state.caravans[c_id] = caravan


## 更新商队移动（检查 mode）
## 当所有待命 auto_delegate 商队需要计算时
static func update_caravans(state, delta):
	for caravan_id in state.caravans.keys():
		var caravan = state.caravans[caravan_id]
		var c_mode: String = String(caravan.get("mode", "travel"))
		if c_mode == "standby":
			# 待命商队：更新位置到出发地附近，不移动
			var standby_pos = get_standby_position(state, caravan, 0)
			caravan["position"] = standby_pos
			state.caravans[caravan_id] = caravan
			continue
		var target_id = String(caravan.get("target_location_id", ""))
		var target_location = state.get_location(target_id)
		if target_location.is_empty():
			continue
		var pos_data = caravan.get("position", [0.0, 0.0])
		var current = Vector2(float(pos_data[0]), float(pos_data[1]))
		var target_data = target_location.get("position", pos_data)
		var target = Vector2(float(target_data[0]), float(target_data[1]))
		var env = state.game_environment
		var move_speed = float(env.get("map_move_speed", 58.0))
		var speed_factor = float(env.get("caravan_speed_factor", 0.2))
		var next = current.move_toward(target, move_speed * speed_factor * float(state.time_scale) * delta)
		caravan["position"] = [next.x, next.y]
		if next.distance_to(target) <= 3.0:
			caravan["current_location_id"] = target_id
			state.map_messages.append({"location_id": target_id, "text": "%s进入%s" % [String(caravan.get("name", "商队")), String(target_location.get("name", target_id))], "ttl": 2.2})
			while state.map_messages.size() > 16:
				state.map_messages.pop_front()
			caravan = EconomySystem.settle_caravan_with_family(state, caravan)
			var logistics_result = CaravanLogisticsSystem.trade_at_stop(state, caravan, target_id)
			caravan = logistics_result.get("caravan", caravan)
			for message in logistics_result.get("messages", []):
				state.map_messages.append({"location_id": target_id, "text": "%s%s" % [String(caravan.get("name", "商队")), String(message)], "ttl": 2.2})
				while state.map_messages.size() > 16:
					state.map_messages.pop_front()
			var from_id = String(caravan.get("from_location_id", ""))
			var to_id = String(caravan.get("to_location_id", ""))
			if target_id == to_id:
				caravan["target_location_id"] = from_id
			else:
				caravan["target_location_id"] = to_id
		state.caravans[caravan_id] = caravan
	for message in state.map_messages:
		message["ttl"] = float(message.get("ttl", 0.0)) - delta
	var kept = []
	for message in state.map_messages:
		if float(message.get("ttl", 0.0)) > 0.0:
			kept.append(message)
	state.map_messages = kept
	# 自动委托：检查是否有需要自动计划的待命商队
	var delegate_timer_key = "_delegate_timer"
	if state.flags.has(delegate_timer_key):
		state.flags[delegate_timer_key] = float(state.flags.get(delegate_timer_key, 0.0)) + delta
	else:
		state.flags[delegate_timer_key] = 0.0
	if state.flags.get(delegate_timer_key, 0.0) >= 30.0:
		state.flags[delegate_timer_key] = 0.0
		CaravanDelegateAI.run_all_auto_delegates(state)






## 每小时结算商队贸易（每6小时触发一次）
static func settle_caravan_trade(state):
	if state.current_hour % 6 != 0:
		return
	for caravan_id in state.caravans.keys():
		var caravan = state.caravans[caravan_id]
		var pos = Vector2(float(caravan.get("position", [0, 0])[0]), float(caravan.get("position", [0, 0])[1]))
		var current_location_id = ""
		for location_id in state.locations.keys():
			var location = state.locations[location_id]
			var lp = location.get("position", [0, 0])
			if pos.distance_to(Vector2(float(lp[0]), float(lp[1]))) <= 12.0:
				current_location_id = location_id
				break
		if current_location_id == "":
			continue
		caravan_trade_at_location(state, caravan_id, current_location_id)


## 商队在指定地点进行交易
static func caravan_trade_at_location(state, caravan_id, location_id):
	var caravan = state.caravans.get(caravan_id, {})
	var location = state.get_location(location_id)
	if caravan.is_empty() or location.is_empty():
		return
	var inv = caravan.get("inventory", {})
	var goods = location.get("market_goods", {})
	for item_id in goods.keys():
		var price = EconomySystem.get_market_price(state, location_id, String(item_id))
		var item = state.items.get(String(item_id), {})
		var base = int(item.get("base_price", price))
		if price < base and int(caravan.get("money", 0)) >= price:
			var result = EconomySystem.buy_from_market(state, location_id, String(item_id), 5, int(caravan.get("money", 0)))
			var bought = int(result.get("count", 0))
			if bought <= 0:
				continue
			inv[item_id] = int(inv.get(item_id, 0)) + bought
			caravan["money"] = int(caravan.get("money", 0)) - int(result.get("money", 0))
			state.map_messages.append({"location_id": location_id, "text": "%s买入%s×%d，花费%d" % [String(caravan.get("name", "商队")), String(item.get("name", item_id)), bought, int(result.get("money", 0))], "ttl": 2.2})
			while state.map_messages.size() > 16:
				state.map_messages.pop_front()
			break
	for item_id in inv.keys():
		var price = EconomySystem.get_market_price(state, location_id, String(item_id))
		var item = state.items.get(String(item_id), {})
		var base = int(item.get("base_price", price))
		if price > base and int(inv.get(item_id, 0)) > 0:
			var sell_count = min(5, int(inv.get(item_id, 0)))
			var result = EconomySystem.sell_to_market(state, location_id, String(item_id), sell_count)
			var sold = int(result.get("count", 0))
			inv[item_id] = int(inv[item_id]) - sold
			caravan["money"] = int(caravan.get("money", 0)) + int(result.get("money", 0))
			state.map_messages.append({"location_id": location_id, "text": "%s售出%s×%d，收入%d" % [String(caravan.get("name", "商队")), String(item.get("name", item_id)), sold, int(result.get("money", 0))], "ttl": 2.2})
			while state.map_messages.size() > 16:
				state.map_messages.pop_front()
			break
	caravan["inventory"] = inv
	state.caravans[caravan_id] = caravan
