extends RefCounted
class_name EconomyBridge


## 获取玩家背包总重量
static func get_inventory_weight(state):
	if state == null:
		return 0.0
	var total = 0.0
	for item_id in state.inventory.keys():
		var item = state.items.get(String(item_id), {})
		total += float(item.get("weight", 0.0)) * int(state.inventory[item_id])
	return total


## 获取物品基础价格
static func get_item_base_price(state, item_id):
	return EconomySystem.get_item_base_price(state, item_id)


## 获取最大负重
static func get_max_carry_weight(state):
	if state == null:
		return 100.0
	var family = state.get_player_family()
	var members = family.get("members", [])
	return 80.0 + members.size() * 20.0


## 获取玩家随身金币
static func get_player_carried_money(state):
	if state == null:
		return 0
	return int(state.personal_money.get("player", 0))


## 获取本地住宅存储金币
static func get_local_home_money(state):
	if state == null:
		return 0
	if not state.player_homes.has(state.current_location_id):
		return 0
	var home = state.player_homes[state.current_location_id]
	return int(home.get("storage", {}).get("money", 0))


## 获取市场玩家总金币（随身 + 住宅）
static func get_market_player_total_money(state):
	return get_player_carried_money(state) + get_local_home_money(state)


## 花费市场玩家金币（优先从住宅扣除，再从随身扣除）
static func spend_market_player_money(state, amount):
	if state == null:
		return 0
	var remaining = max(0, int(amount))
	var spent = 0
	if state.player_homes.has(state.current_location_id):
		var home = state.player_homes[state.current_location_id]
		var storage = home.get("storage", {})
		var home_money = int(storage.get("money", 0))
		var from_home = min(home_money, remaining)
		storage["money"] = home_money - from_home
		home["storage"] = storage
		state.player_homes[state.current_location_id] = home
		remaining -= from_home
		spent += from_home
	if remaining > 0:
		var carried = int(state.personal_money.get("player", 0))
		var from_carried = min(carried, remaining)
		state.personal_money["player"] = carried - from_carried
		remaining -= from_carried
		spent += from_carried
	return spent


## 从市场购买物品
static func buy_item(state, item_id, amount):
	if state == null:
		return
	var location = state.get_location(state.current_location_id)
	var goods = location.get("market_goods", {})
	var stock = int(goods.get(item_id, 0))
	var count = min(max(0, int(amount)), stock)
	if count <= 0:
		return
	var money = get_market_player_total_money(state)
	var result = EconomySystem.buy_from_market(state, String(location.get("id", "")), item_id, count, money)
	if int(result.get("count", 0)) <= 0:
		EventBus.notice_requested.emit("金币不足。")
		return
	spend_market_player_money(state, int(result.get("money", 0)))
	state.inventory[item_id] = int(state.inventory.get(item_id, 0)) + int(result.get("count", 0))
	WorldPetSystem._change_companion_count(state, item_id, int(result.get("count", 0)))
	var discovered = state.flags.get("discovered_item_ids", [])
	var key = String(item_id)
	if key != "" and not discovered.has(key):
		discovered.append(key)
		state.flags["discovered_item_ids"] = discovered
	EventBus.world_state_changed.emit()


## 向市场出售物品
static func sell_item(state, item_id, amount):
	if state == null:
		return
	var count = min(max(0, int(amount)), int(state.inventory.get(item_id, 0)))
	if count <= 0:
		return
	var location = state.get_location(state.current_location_id)
	var result = EconomySystem.sell_to_market(state, String(location.get("id", "")), item_id, count)
	var sold = int(result.get("count", 0))
	if sold <= 0:
		EventBus.notice_requested.emit("市场金币不足，无法收购。")
		return
	state.personal_money["player"] = int(state.personal_money.get("player", 0)) + int(result.get("money", 0))
	state.inventory[item_id] = int(state.inventory.get(item_id, 0)) - sold
	if int(state.inventory.get(item_id, 0)) <= 0:
		state.inventory.erase(item_id)
	WorldPetSystem._change_companion_count(state, item_id, -sold)
	if sold < count:
		EventBus.notice_requested.emit("市场金库不足，仅成交%d件。" % sold)
	EventBus.world_state_changed.emit()


## 丢弃物品
static func discard_item(state, item_id, amount):
	if state == null:
		return
	var count = min(max(0, int(amount)), int(state.inventory.get(item_id, 0)))
	if count <= 0:
		return
	state.inventory[item_id] = int(state.inventory.get(item_id, 0)) - count
	if int(state.inventory[item_id]) <= 0:
		state.inventory.erase(item_id)
	WorldPetSystem._change_companion_count(state, item_id, -count)
	EconomySystem.discard_goods(state, item_id, count)
	EventBus.notice_requested.emit("已丢弃：%s × %d" % [item_id, count])
	EventBus.world_state_changed.emit()


## 获取某物品在所有市场的总库存
static func get_total_market_stock(state, item_id):
	if state == null:
		return 0
	return EconomySystem.get_total_market_stock(state, item_id)


## 获取某物品的世界平均库存
static func get_world_average_stock(state, item_id):
	if state == null:
		return 1.0
	return EconomySystem.get_world_average_stock(state, item_id)


## 获取指定地点物品的市场价格
static func get_market_price(state, location_id, item_id):
	if state == null:
		return 1
	return EconomySystem.get_market_price(state, location_id, item_id)


## 获取市场价格明细
static func get_market_price_breakdown(state, location_id, item_id):
	if state == null:
		return {}
	return EconomySystem.get_market_price_breakdown(state, location_id, item_id)


## 预览市场交易
static func preview_market_transaction(state, item_id, amount, is_buy):
	if state == null:
		return {}
	var money = 999999999
	if is_buy:
		money = get_market_player_total_money(state)
	return EconomySystem.preview_market_transaction(state, state.current_location_id, item_id, amount, is_buy, money)


## 从家族资金申请金币
static func request_family_money(state, amount):
	var value = max(0, int(amount))
	var family = state.get_player_family()
	var resources = family.get("resources", {})
	var granted = min(value, int(resources.get("money", 0)))
	resources["money"] = int(resources.get("money", 0)) - granted
	family["resources"] = resources
	state.families[state.player_family_id] = family
	state.personal_money["player"] = int(state.personal_money.get("player", 0)) + granted
	EventBus.notice_requested.emit("已从家族资金获得%d金币。" % granted)
	EventBus.world_state_changed.emit()


## 在玩家个人与家族资金之间转账
static func transfer_player_family_money(state, amount):
	var value = int(amount)
	if value == 0:
		return
	var family = state.get_player_family()
	var resources = family.get("resources", {})
	if value > 0:
		var moved = min(value, int(resources.get("money", 0)))
		resources["money"] = int(resources.get("money", 0)) - moved
		state.personal_money["player"] = int(state.personal_money.get("player", 0)) + moved
		EventBus.notice_requested.emit("已从家族资金转入个人资金%d。" % moved)
	else:
		var donation = min(-value, int(state.personal_money.get("player", 0)))
		state.personal_money["player"] = int(state.personal_money.get("player", 0)) - donation
		resources["money"] = int(resources.get("money", 0)) + donation
		EventBus.notice_requested.emit("已向家族资金转入个人资金%d。" % donation)
	family["resources"] = resources
	state.families[state.player_family_id] = family
	EventBus.world_state_changed.emit()
