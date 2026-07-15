class_name CaravanDelegateAI
extends RefCounted

## 自动委托 AI
static func auto_plan(state, caravan_id: String) -> Dictionary:
	if state == null or not state.caravans.has(caravan_id):
		return {}
	var c = state.caravans[caravan_id]
	var c_type: String = String(c.get("caravan_type", ""))
	var origin_id: String = String(c.get("from_location_id", ""))
	# 村庄映射到所属城镇市场
	origin_id = CaravanService.get_market_location_id(state, origin_id)
	c["from_location_id"] = origin_id
	var rp: Dictionary = c.get("route_plan", {})
	rp["origin_location_id"] = origin_id
	c["route_plan"] = rp

	# 获取最近两个城镇市场
	var nearest = CaravanRouteService.get_nearest_towns(state, origin_id, 2)
	if nearest.size() < 1:
		c["mode"] = "standby"
		state.caravans[caravan_id] = c
		EventBus.world_state_changed.emit()
		return c

	# 单目的地方案：对每个候选目的地计算top2商品总利润
	var best_dest_id: String = ""
	var best_total_profit: float = 0.0
	var best_goods: Array = []

	for dest_info in nearest:
		var dest_id: String = String(dest_info.get("id", ""))
		var profits = CaravanTradeService.rank_profits(state, origin_id, dest_id)
		var top2 = []
		var total_profit: float = 0.0
		for i in range(min(2, profits.size())):
			var p: Dictionary = profits[i]
			if float(p.get("profit_per_unit", 0)) <= 0:
				break
			top2.append(p)
			total_profit = total_profit + float(p.get("profit_per_unit", 0))
		if total_profit > best_total_profit:
			best_total_profit = total_profit
			best_dest_id = dest_id
			best_goods = top2

	if best_dest_id == "" or best_goods.is_empty():
		c["mode"] = "standby"
		state.caravans[caravan_id] = c
		EventBus.world_state_changed.emit()
		return c

	var dest_id: String = best_dest_id

	# 资金计算
	var available_money: int = 0
	if c_type == "kingdom":
		available_money = clamp(int(float(CaravanSupplyService.get_available_money(state, caravan_id)) * 0.1), 300, 3000)
	else:
		available_money = clamp(int(float(CaravanSupplyService.get_available_money(state, caravan_id)) * 0.2), 100, 1000)

	# 护卫计算
	var desired_guards: int = 20 if c_type == "kingdom" else 8
	var min_guards: int = 5 if c_type == "kingdom" else 2
	var available_militia: int = CaravanSupplyService.get_available_militia(state, caravan_id)
	var guard_count: int = 0
	if available_militia >= desired_guards:
		guard_count = desired_guards
	else:
		guard_count = max(min_guards, int(float(available_militia) * 0.2))

	# 食物计算
	var trip_days: int = CaravanRouteService.estimate_round_trip_days(state, origin_id, dest_id)
	var daily_food: int = max(1, int(ceil(float(guard_count) / 10.0)))
	var food_needed: int = int(ceil(float(trip_days) * float(daily_food) * 1.5))
	var min_food: int = 20 if c_type == "kingdom" else 10
	food_needed = max(min_food, food_needed)

	# 检查可用资源并降规模
	var available_money_actual: int = CaravanSupplyService.get_available_money(state, caravan_id)
	var available_food_actual: int = CaravanSupplyService.get_available_food(state, caravan_id)

	if available_money_actual < available_money:
		available_money = available_money_actual
	if available_food_actual < food_needed:
		food_needed = available_food_actual
		if food_needed < min_food:
			guard_count = max(0, guard_count / 2)
			daily_food = max(1, int(ceil(float(guard_count) / 10.0)))
			food_needed = int(ceil(float(trip_days) * float(daily_food) * 1.5))
			food_needed = max(min_food, food_needed)
			if available_food_actual < food_needed:
				food_needed = available_food_actual

	if available_money < 100 and guard_count <= 0:
		c["mode"] = "standby"
		state.caravans[caravan_id] = c
		EventBus.world_state_changed.emit()
		return c

	# 写入 trade_plan
	var tp: Dictionary = c.get("trade_plan", {})
	var goods_array = []
	for g in best_goods:
		goods_array.append({"item_id": String(g.get("item_id", "")), "action": String(g.get("action", "sell_at_destination"))})
	tp["goods"] = goods_array
	if tp.has("destination_action"):
		tp.erase("destination_action")
	c["trade_plan"] = tp

	# 写入 fund_plan
	var fp: Dictionary = c.get("fund_plan", {})
	fp["carried_money"] = available_money
	fp["reserve_food"] = food_needed
	c["fund_plan"] = fp
	c["money"] = available_money

	# 写入 guard_plan
	var gp: Dictionary = c.get("guard_plan", {})
	gp["soldiers"] = {"soldier": guard_count}
	gp["soldier_count"] = guard_count
	gp["soldier_type_id"] = "soldier"
	c["guard_plan"] = gp
	c["guards"] = {"soldier": guard_count}

	# 写入 route_plan
	rp["destination_location_id"] = dest_id
	c["route_plan"] = rp
	c["to_location_id"] = dest_id
	c["target_location_id"] = dest_id

	# 出发行商
	c["mode"] = "travel"
	c["current_location_id"] = origin_id
	var origin_loc = state.get_location(origin_id)
	if not origin_loc.is_empty():
		c["position"] = origin_loc.get("position", [0.0, 0.0])

	# 从绑定仓库调取资源
	var drawn = CaravanSupplyService.draw_supplies(state, caravan_id, available_money, food_needed)
	# 更新实际携带量
	c["money"] = drawn["money"]
	c["fund_plan"]["carried_money"] = drawn["money"]
	c["fund_plan"]["reserve_food"] = drawn["food"]

	# 从出发地调派护卫
	if guard_count > 0:
		CaravanGuardService.assign_from_location_garrison(state, caravan_id, origin_id, "soldier", guard_count)

	state.caravans[caravan_id] = c
	EventBus.world_state_changed.emit()
	return c

## 对所有 auto_delegate 待命商队执行自动计划
static func run_all_auto_delegates(state) -> void:
	if state == null or not state.caravans is Dictionary:
		return
	for c_id in state.caravans:
		var c = state.caravans[c_id]
		if c.get("auto_delegate", false) == true and String(c.get("mode", "travel")) == "standby":
			CaravanPlanService.ensure_plan_structure(state, String(c_id))
			auto_plan(state, String(c_id))
