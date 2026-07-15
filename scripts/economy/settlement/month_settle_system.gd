class_name MonthSettleSystem
extends RefCounted


## 月结算：玩家家族消耗粮食、获得零散收入
static func settle_player_family_month(state) -> void:
	var family: Dictionary = state.get_player_family()
	if family.is_empty():
		return
	var companion_count: int = 0
	for item_id in state.companions.keys():
		companion_count += int(state.companions[item_id])
	var travel_food_cost: int = max(1, int(state.followers.size()) + companion_count)
	var food_delta: int = -travel_food_cost
	state.change_player_family_resource("food", food_delta)
	var base_income: int = _get_env_setting(state, "family_base_monthly_income", 8)
	state.change_player_family_resource("money", base_income)
	var resources: Dictionary = state.get_player_family().get("resources", {})
	EventBus.family_resource_changed.emit(state.player_family_id, "food", int(resources.get("food", 0)))
	EventBus.family_resource_changed.emit(state.player_family_id, "money", int(resources.get("money", 0)))
	var display_date: String = "%d年%d月%d日 %02d时" % [state.current_year, state.current_month, state.current_day, state.current_hour]
	record_chronicle(
		state,
		"month_settled",
		"%s结算" % display_date,
		"家族本月维持开销消耗粮食，零散经营带来少量钱财。",
		[state.player_family_id]
	)


## 月结算：记录资源变动摘要
static func record_month_resource_summary(state, family_before: Dictionary, player_money_before: int) -> void:
	var family: Dictionary = state.get_player_family()
	var resources: Dictionary = family.get("resources", {})
	var money_after: int = int(resources.get("money", 0))
	var food_after: int = int(resources.get("food", 0))
	var reputation_after: int = int(resources.get("reputation", 0))
	var player_money_after: int = int(state.personal_money.get("player", 0))
	var money_before: int = int(family_before.get("money", money_after))
	var food_before: int = int(family_before.get("food", food_after))
	var reputation_before: int = int(family_before.get("reputation", reputation_after))
	var companion_count: int = 0
	for item_id in state.companions.keys():
		companion_count += int(state.companions[item_id])
	var travel_food_cost: int = max(1, int(state.followers.size()) + companion_count)
	var lines: Array = []
	lines.append("上月结算：%d年%d月" % [state.current_year, state.current_month])
	lines.append("家族资金：%d → %d（%s）" % [money_before, money_after, signed_amount_text(money_after - money_before)])
	lines.append("家族粮食：%d → %d（%s）" % [food_before, food_after, signed_amount_text(food_after - food_before)])
	lines.append("家族声望：%d → %d（%s）" % [reputation_before, reputation_after, signed_amount_text(reputation_after - reputation_before)])
	lines.append("个人资金：%d → %d（%s）" % [player_money_before, player_money_after, signed_amount_text(player_money_after - player_money_before)])
	lines.append("")
	lines.append("固定项目：")
	var base_income: int = int(_get_env_setting(state, "family_base_monthly_income", 8))
	var soldier_wage: int = int(_get_env_setting(state, "soldier_monthly_wage", 2))
	var soldier_food: int = int(_get_env_setting(state, "soldier_monthly_food", 1))
	lines.append("随行消耗：粮食 -max(1, 同行NPC%d + 宠物/坐骑%d) = %d；零散经营 +%d金币" % [state.followers.size(), companion_count, -travel_food_cost, base_income])
	lines.append("士兵军饷：个人资金 -士兵%d × %d = %d；家族粮食 -士兵%d × %d = %d" % [int(state.player_soldiers), soldier_wage, -int(state.player_soldiers) * soldier_wage, int(state.player_soldiers), soldier_food, -int(state.player_soldiers) * soldier_food])
	var industry_lines: Array = build_industry_month_lines(state)
	if not industry_lines.is_empty():
		lines.append("")
		lines.append("产业项目：")
		lines.append_array(industry_lines)
	var production_records: Array = state.flags.get("last_village_production_records", [])
	if production_records is Array and not production_records.is_empty():
		lines.append("")
		lines.append("村庄产出：")
		lines.append_array(production_records.slice(max(0, production_records.size() - 5)))
	var caravan_records: Array = state.flags.get("last_caravan_logistics_records", [])
	if caravan_records is Array and not caravan_records.is_empty():
		lines.append("")
		lines.append("商队物流：")
		lines.append_array(caravan_records.slice(max(0, caravan_records.size() - 5)))
	var management_records: Array = state.flags.get("industry_management_records", [])
	if management_records is Array and not management_records.is_empty():
		lines.append("")
		lines.append("产业投资变动：")
		lines.append_array(management_records.slice(max(0, management_records.size() - 5)))
	state.flags["last_month_resource_tooltip"] = "\n".join(lines)


## 构建产业月结算行
static func build_industry_month_lines(state) -> Array:
	return WorldIndustrySystem.build_industry_month_lines(state)


## 格式化有符号金额文本
static func signed_amount_text(value) -> String:
	var amount: int = int(value)
	if amount > 0:
		return "+%d" % amount
	return "%d" % amount


## 结算历史事件
static func settle_historical_events(state) -> void:
	var events: Array = SanguoEventSystem.settle_events(state)
	for event in events:
		var forced_text: String = "仙人维护天命，强制推进。" if bool(event.get("forced", false)) else "系统AI判定触发。"
		record_chronicle(
			state,
			"sanguo_event",
			String(event.get("title", "")),
			"%s\n%s\n凡人觉醒度提升至 %d。" % [String(event.get("summary", "")), forced_text, int(event.get("awakening", 0))],
			[String(event.get("id", ""))]
		)
		EventBus.notice_requested.emit("三国事件：%s。凡人觉醒度 %d。" % [String(event.get("title", "")), int(event.get("awakening", 0))])


## 结算商队交易
static func settle_caravan_trade(state) -> void:
	CaravanSystem.settle_caravan_trade(state)


## 商队在指定地点交易
static func caravan_trade_at_location(state, caravan_id, location_id) -> void:
	CaravanSystem.caravan_trade_at_location(state, caravan_id, location_id)


## 结算拍卖列表
static func settle_auction_listings(state) -> void:
	AuctionSystem.settle_auction_listings(state)


## 记录编年史
static func record_chronicle(state, record_type: String, title: String, summary: String, related_ids: Array) -> void:
	if state == null:
		return
	var record: Dictionary = {
		"id": "record_%d_%02d_%03d" % [state.current_year, state.current_month, state.chronicle_records.size() + 1],
		"year": state.current_year,
		"month": state.current_month,
		"day": state.current_day,
		"type": record_type,
		"title": title,
		"summary": summary,
		"related_ids": related_ids
	}
	state.add_chronicle_record(record)
	EventBus.chronicle_recorded.emit(record)


## 内部辅助：读取游戏环境设置（替代 World.get_env_setting）
static func _get_env_setting(state, key: String, default_value):
	if state == null:
		return default_value
	if state.game_environment.is_empty():
		state._ensure_game_environment_settings()
	var settings: Dictionary = state.game_environment
	return settings.get(String(key), default_value)
