class_name CaravanTradeService
extends RefCounted

## 计算单个商品在 origin <-> dest 之间的最优利润和行动
## 返回 {item_id, action, profit_per_unit}
## action: "sell_at_destination" 或 "buy_at_destination"
static func calc_best_action(state, origin_id: String, dest_id: String, item_id: String) -> Dictionary:
	var buy_price_origin: float = float(EconomySystem.get_market_price(state, origin_id, item_id))
	var sell_price_dest: float = float(EconomySystem.get_market_price(state, dest_id, item_id))
	var buy_price_dest: float = float(EconomySystem.get_market_price(state, dest_id, item_id))
	var sell_price_origin: float = float(EconomySystem.get_market_price(state, origin_id, item_id))

	# A: 出发地买入 -> 目的地售出
	var profit_sell: float = sell_price_dest - buy_price_origin
	# B: 目的地买入 -> 出发地售出
	var profit_buy: float = sell_price_origin - buy_price_dest

	if profit_sell >= profit_buy:
		return {"item_id": item_id, "action": "sell_at_destination", "profit_per_unit": profit_sell}
	else:
		return {"item_id": item_id, "action": "buy_at_destination", "profit_per_unit": profit_buy}

## 获取所有商品在两地的利润排行
## 返回 [{item_id, action, profit_per_unit}, ...] 按利润降序
static func rank_profits(state, origin_id: String, dest_id: String) -> Array:
	var all_profits = []
	var item_ids = []
	var origin_loc = state.get_location(origin_id)
	var dest_loc = state.get_location(dest_id)
	if not origin_loc.is_empty():
		var goods = origin_loc.get("market_goods", {})
		for gid in goods:
			if int(goods[gid]) > 0 and not item_ids.has(String(gid)):
				item_ids.append(String(gid))
	if not dest_loc.is_empty():
		var goods = dest_loc.get("market_goods", {})
		for gid in goods:
			if int(goods[gid]) > 0 and not item_ids.has(String(gid)):
				item_ids.append(String(gid))
	for iid in item_ids:
		var result = calc_best_action(state, origin_id, dest_id, iid)
		all_profits.append(result)
	all_profits.sort_custom(func(a, b): return float(a.get("profit_per_unit", 0)) > float(b.get("profit_per_unit", 0)))
	return all_profits
