class_name TradingSystem
extends RefCounted


## 从市场购买物品（实际扣减库存与金钱）
static func buy_from_market(state, location_id, item_id, amount, available_money):
	var location = state.locations.get(location_id, {})
	var result = MarketPricing.preview_market_transaction(state, location_id, item_id, amount, true, available_money)
	var goods = location.get("market_goods", {})
	var bought = int(result.get("count", 0))
	var spent = int(result.get("money", 0))
	goods[item_id] = int(goods.get(item_id, 0)) - bought
	location["market_gold"] = int(result.get("market_gold", int(location.get("market_gold", 0))))
	location["market_goods"] = goods
	state.locations[location_id] = location
	return {"count": bought, "money": spent}


## 向市场出售物品（实际增加库存与金钱）
static func sell_to_market(state, location_id, item_id, amount):
	var location = state.locations.get(location_id, {})
	var result = MarketPricing.preview_market_transaction(state, location_id, item_id, amount, false)
	var goods = location.get("market_goods", {})
	var sold = int(result.get("count", 0))
	var earned = int(result.get("money", 0))
	goods[item_id] = int(goods.get(item_id, 0)) + sold
	location["market_gold"] = int(result.get("market_gold", int(location.get("market_gold", 0))))
	location["market_goods"] = goods
	state.locations[location_id] = location
	return {"count": sold, "money": earned}


## 获取玩家随身携带物品总重量
static func get_inventory_weight(state):
	var total = 0.0
	for item_id in state.player_inventory.keys():
		var count = int(state.player_inventory.get(item_id, 0))
		if count <= 0:
			continue
		var item = state.items.get(item_id, {})
		total += float(count) * float(item.get("weight", 0.0))
	return total


## 获取玩家最大负重
static func get_max_carry_weight(state):
	return float(state.player_config.get("max_carry_weight", 100.0))


## 获取玩家随身携带的金钱
static func get_player_carried_money(state):
	return int(state.personal_money.get("player", 0))


## 获取玩家本地住所（家族资源）中的金钱
static func get_local_home_money(state):
	var family = state.families.get(state.player_family_id, {})
	var resources = family.get("resources", {})
	return int(resources.get("money", 0))


## 获取玩家在当前市场的总可用金钱（随身 + 家族资源）
static func get_market_player_total_money(state):
	return get_player_carried_money(state) + get_local_home_money(state)


## 从玩家资金中花费金钱（优先扣随身，不足扣家族资源）
static func spend_market_player_money(state, amount):
	var remaining = int(amount)
	var carried = get_player_carried_money(state)
	var local_home = get_local_home_money(state)
	var total = carried + local_home
	if total < remaining:
		return false
	if remaining <= carried:
		state.personal_money["player"] = carried - remaining
	else:
		state.personal_money["player"] = 0
		remaining -= carried
		var family = state.families.get(state.player_family_id, {})
		var resources = family.get("resources", {})
		resources["money"] = int(resources.get("money", 0)) - remaining
		family["resources"] = resources
		state.families[state.player_family_id] = family
	return true
