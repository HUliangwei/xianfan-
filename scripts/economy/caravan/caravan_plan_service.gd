class_name CaravanPlanService
extends RefCounted

## 确保商队拥有最新的数据结构
## trade_plan.goods 改为 [{item_id, action}, ...]
## fund_plan 增加 reserve_food
## guard_plan 改为 soldiers: Dictionary
static func ensure_plan_structure(state, caravan_id: String) -> void:
	if state == null or not state.caravans.has(caravan_id):
		return
	var c = state.caravans[caravan_id]

	# trade_plan.goods 兼容旧格式
	var tp: Dictionary = c.get("trade_plan", {})
	var goods_raw = tp.get("goods", [])
	if goods_raw is Array:
		var new_goods = []
		for g in goods_raw:
			if g is Dictionary:
				# 已是新格式 {item_id, action}
				var item_id: String = String(g.get("item_id", ""))
				var action: String = String(g.get("action", "sell_at_destination"))
				if item_id != "":
					new_goods.append({"item_id": item_id, "action": action})
			elif g is String:
				# 旧格式：纯 item_id 字符串，需要升级
				var item_id: String = String(g)
				if item_id != "":
					new_goods.append({"item_id": item_id, "action": "sell_at_destination"})
		tp["goods"] = new_goods
		# 移除旧的 destination_action
		if tp.has("destination_action"):
			tp.erase("destination_action")
	c["trade_plan"] = tp

	# fund_plan 增加 reserve_food
	var fp: Dictionary = c.get("fund_plan", {})
	if not fp.has("reserve_food"):
		fp["reserve_food"] = 0
	c["fund_plan"] = fp

	# guard_plan 改为 soldiers Dictionary
	var gp: Dictionary = c.get("guard_plan", {})
	if not gp.has("soldiers"):
		var old_count: int = int(gp.get("soldier_count", 0))
		var old_type: String = String(gp.get("soldier_type_id", "soldier"))
		gp["soldiers"] = {old_type: old_count}
		# 保留旧字段做兼容
		gp["soldier_count"] = old_count
		gp["soldier_type_id"] = old_type
	c["guard_plan"] = gp

	state.caravans[caravan_id] = c

## 设置商品计划（第 N 个槽位）
## action: "sell_at_destination" 或 "buy_at_destination"
static func set_trade_goods(state, caravan_id: String, slot: int, item_id: String, action: String) -> void:
	if state == null or not state.caravans.has(caravan_id):
		return
	var c = state.caravans[caravan_id]
	var tp: Dictionary = c.get("trade_plan", {})
	var goods: Array = tp.get("goods", [])
	while goods.size() <= slot:
		goods.append({"item_id": "", "action": "sell_at_destination"})
	goods[slot] = {"item_id": item_id, "action": String(action)}
	tp["goods"] = goods
	c["trade_plan"] = tp
	state.caravans[caravan_id] = c
	EventBus.world_state_changed.emit()

## 设置资金计划
static func set_fund(state, caravan_id: String, carried_money: int, reserve_food: int) -> void:
	if state == null or not state.caravans.has(caravan_id):
		return
	var c = state.caravans[caravan_id]
	var fp: Dictionary = c.get("fund_plan", {})
	fp["carried_money"] = carried_money
	fp["reserve_food"] = reserve_food
	c["fund_plan"] = fp
	c["money"] = carried_money
	state.caravans[caravan_id] = c
	EventBus.world_state_changed.emit()

## 设置护卫计划
static func set_guards(state, caravan_id: String, soldiers: Dictionary) -> void:
	if state == null or not state.caravans.has(caravan_id):
		return
	var c = state.caravans[caravan_id]
	var gp: Dictionary = c.get("guard_plan", {})
	gp["soldiers"] = soldiers
	# 同步更新旧字段
	var total: int = 0
	for stype in soldiers:
		total = total + int(soldiers[stype])
	gp["soldier_count"] = total
	var first_type: String = "soldier"
	if soldiers.size() > 0:
		var keys = soldiers.keys()
		if keys.size() > 0:
			first_type = String(keys[0])
	gp["soldier_type_id"] = first_type
	c["guard_plan"] = gp
	c["guards"] = soldiers.duplicate()
	state.caravans[caravan_id] = c
	EventBus.world_state_changed.emit()

## 获取商队计划摘要（用于 UI Header 显示）
static func get_plan_summary(state, caravan: Dictionary) -> Dictionary:
	var rp: Dictionary = caravan.get("route_plan", {})
	var tp: Dictionary = caravan.get("trade_plan", {})
	var fp: Dictionary = caravan.get("fund_plan", {})
	var gp: Dictionary = caravan.get("guard_plan", {})
	var goods: Array = tp.get("goods", [])
	var soldiers: Dictionary = gp.get("soldiers", {})
	var total_guard: int = 0
	for stype in soldiers:
		total_guard = total_guard + int(soldiers[stype])
	return {
		"origin_id": String(rp.get("origin_location_id", "")),
		"dest_id": String(rp.get("destination_location_id", "")),
		"goods_count": goods.size(),
		"carried_money": int(fp.get("carried_money", 0)),
		"reserve_food": int(fp.get("reserve_food", 0)),
		"guard_count": total_guard,
		"mode": String(caravan.get("mode", "travel")),
		"auto_delegate": bool(caravan.get("auto_delegate", false)),
	}
