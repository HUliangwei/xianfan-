# main_hud_controller.gd
# 职责：处理顶部 HUD 刷新、tooltip 构建、实时状态显示。
# 注意：当前阶段仍通过 ctx 访问 main_screen.gd 的节点和状态。

const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")


## 刷新顶部 HUD 的所有实时信息（玩家/地点状态、时间、速度等）
static func refresh_realtime(ctx):
	if not World.has_world():
		return
	if ctx.mode == "map":
		var family = World.get_player_family()
		var resources = family.get("resources", {})
		_set_top_segments(ctx, [
			{"text": "玩家：%s" % World.get_player_name(), "tooltip": "境界：%s\n灵根：%s\n队伍人数：%d" % [String(World.state.player_cultivation_stage), String(World.state.player_spiritual_root), World.get_team_count()]},
			{"text": "家族：%s" % String(family.get("name", "无名家族")), "tooltip": "当前所属家族"},
			{"text": "国库 %d" % _current_player_kingdom_treasury(ctx), "tooltip": _build_kingdom_money_tooltip(ctx, String(family.get("kingdom_id", "")))},
			{"text": "个人资金 %d" % World.get_player_carried_money(), "tooltip": _build_personal_money_tooltip(ctx)},
			{"text": "家族资金 %d" % int(resources.get("money", 0)), "tooltip": _build_family_money_tooltip(ctx, family, resources)},
			{"text": "随行粮食 %d" % int(resources.get("food", 0)), "tooltip": _build_family_food_tooltip(ctx, family, resources)},
			{"text": "士气 %d" % int(World.state.player_morale), "tooltip": "士气影响战斗失败判定。军饷或粮食不足会下降，胜利会回升"},
			{"text": "声望 %d" % int(resources.get("reputation", 0)), "tooltip": _build_reputation_tooltip(resources)},
			{"text": "凡人觉醒：%d" % int(World.state.flags.get("mortal_awakening", 0)), "tooltip": _build_mortal_awakening_tooltip()}
		])
	else:
		var location = World.get_current_location()
		var kingdom = World.get_kingdom(String(location.get("kingdom_id", "")))
		var family = World.get_family(String(location.get("owner_family_id", "")))
		var place_tip = "地点说明：%s\n%s" % [String(location.get("description", "")), String(location.get("history", ""))]
		var segments = [
			{"text": String(location.get("name", "未知地点")), "tooltip": place_tip},
			{"text": "户口 %d" % int(location.get("households", 0)), "tooltip": "当地户口数会影响市场基础需求"},
			{"text": "市场金币 %d" % int(location.get("market_gold", 0)), "tooltip": "当地市场可用于交易的金币池"},
			{"text": "国库 %d" % _current_kingdom_treasury_for(ctx, kingdom), "tooltip": _build_kingdom_money_tooltip(ctx, String(location.get("kingdom_id", "")))},
			{"text": "驻军规模 %d" % World.get_location_garrison_total(String(location.get("id", ""))), "tooltip": "驻军会影响军需品需求和治安"},
			{"text": "粮食 %d" % World.get_location_food_total(String(location.get("id", ""))), "tooltip": "当地仓库与市场食物总和"},
			{"text": "王国：%s" % String(kingdom.get("name", location.get("kingdom_id", ""))), "tooltip": "所属王国"},
			{"text": "所属家族：%s" % String(family.get("name", location.get("owner_family_id", ""))), "tooltip": "当前地点控制家族"},
			{"text": "凡人觉醒：%d" % int(World.state.flags.get("mortal_awakening", 0)), "tooltip": _build_mortal_awakening_tooltip()}
		]
		if String(location.get("type", "")) == "village":
			var town = World.get_location(String(location.get("nearby_town_id", "")))
			segments.insert(1, {"text": "隶属：%s" % String(town.get("name", location.get("nearby_town_id", "未知城镇"))), "tooltip": "该村庄围绕所属城镇运转，市场价格和道路关系优先归入所属城镇"})
		_set_top_segments(ctx, segments)
	ctx.time_label.text = World.get_display_date()
	var pause_text = "运行"
	if World.is_paused():
		pause_text = "暂停"
	if World.is_time_scale_locked():
		var locks: Dictionary = World.state.flags.get("time_scale_locks", {})
		var reason_parts: Array = []
		for r in locks:
			if String(r) == "tavern":
				reason_parts.append("酒馆")
			else:
				reason_parts.append(String(r))
		ctx.speed_label.text = "%s%d倍 [锁定:%s]" % [pause_text, World.get_time_scale(), ", ".join(reason_parts)]
	else:
		ctx.speed_label.text = "%s%d倍" % [pause_text, World.get_time_scale()]
	ctx._refresh_player_marker()

	# 停止息战，每2个战斗回合
	if ctx.npc_state.resting_active:
		var current_day_index: int = World.state.current_year * 10000 + World.state.current_month * 100 + World.state.current_day
		if current_day_index != ctx.npc_state.resting_last_settlement_day:
			ctx.npc_state.resting_last_settlement_day = current_day_index
			World.state.player_vitality = mini(100, int(World.state.player_vitality) + 20)
			var cost = ctx.npc_state.resting_cost_per_day
			if World.get_market_player_total_money() >= cost:
				World.spend_market_player_money(cost)
				ctx._show_notice("休息结算：体力+20（当前%d/100），花费%d金币。" % [int(World.state.player_vitality), cost])
			else:
				ctx.npc_state.resting_active = false
				ctx._show_notice("资金不足，无法继续停留休息。已自动停止。")


## 设置顶部 HUD 分段内容（带签名去重优化）
static func _set_top_segments(ctx, segments):
	var signature_parts = []
	for segment in segments:
		signature_parts.append("%s=%s" % [String(segment.get("text", "")), String(segment.get("tooltip", ""))])
	var signature = "|".join(signature_parts)
	if signature == ctx.hud_state.top_segments_signature:
		return
	ctx.hud_state.top_segments_signature = signature
	ctx._clear_children(ctx.top_stat_row)
	for segment in segments:
		ctx.top_stat_row.add_child(UiKit.make_stat_segment(String(segment.get("text", "")), String(segment.get("tooltip", ""))))
	ctx.top_hud.tooltip_text = ""


# ============================================================
# Tooltip 构建函数
# ============================================================

static func _build_personal_money_tooltip(ctx):
	var player_money = World.get_player_carried_money()
	var soldier_wage = int(World.get_env_setting("soldier_monthly_wage", 2))
	var soldier_money_cost = int(World.state.player_soldiers) * soldier_wage
	var family_profit = int(World.get_env_setting("family_base_monthly_income", 8)) + _estimate_player_family_industry_dividend(ctx)
	var distribution = World.state.flags.get("family_member_distribution", {})
	var player_ratio = float(distribution.get("player_001", World.state.player_family_distribution_ratio))
	var personal_profit = int(round(float(family_profit) * player_ratio))
	var lines = []
	lines.append("家族资金预算月结表")
	lines.append("当前个人资金：%d" % player_money)
	lines.append("家族利润：固定经营%d + 产业分红估算%d = %d" % [int(World.get_env_setting("family_base_monthly_income", 8)), _estimate_player_family_industry_dividend(ctx), family_profit])
	lines.append("盈亏分配 %.1f%%，预计获得：家族利润%d × %.1f%% = %d" % [player_ratio * 100.0, family_profit, player_ratio * 100.0, personal_profit])
	lines.append("士兵军饷：士兵 %d × %d = -%d" % [int(World.state.player_soldiers), soldier_wage, soldier_money_cost])
	lines.append("预计月末：%d + %d - %d = %d" % [player_money, personal_profit, soldier_money_cost, player_money + personal_profit - soldier_money_cost])
	lines.append("说明：市场买卖、拍卖、住宅调拨会即时改变个人资金")
	return "\n".join(lines)


static func _build_family_money_tooltip(ctx, family, resources):
	var family_money = int(resources.get("money", 0))
	var lines = []
	lines.append("家族仓库资金预算月结表")
	lines.append("当前家族仓库资金：%d" % family_money)
	lines.append("说明：这里显示的是家族仓库资金，不包括玩家和NPC个人资金")
	var base_income = int(World.get_env_setting("family_base_monthly_income", 8))
	lines.append("固定经营收入：%d" % base_income)
	var industry_lines = _build_current_industry_tooltip_lines(ctx)
	if industry_lines.is_empty():
		lines.append("产业分红：当前无法计算分红")
	else:
		lines.append("产业分红估算：")
		lines.append_array(industry_lines)
	lines.append("预计基线值：%d + %d = %d，产业分红另计。" % [family_money, base_income, family_money + base_income])
	lines.append("")
	lines.append("家族成员资产金流向")
	var distribution = World.state.flags.get("family_member_distribution", {})
	var members = family.get("members", [])
	if members.is_empty():
		lines.append("无成员数据")
	else:
		for npc_id in members:
			var npc = World.get_npc(String(npc_id))
			var money_key = "player" if String(npc_id) == "player_001" else String(npc_id)
			var personal = int(World.state.personal_money.get(money_key, 0))
			var ratio = float(distribution.get(String(npc_id), 0.0))
			lines.append("%s：个人资产%d｜盈亏分%.1f%%" % [String(npc.get("name", npc_id)), personal, ratio * 100.0])
	return "\n".join(lines)


static func _build_family_food_tooltip(ctx, family, resources):
	var family_food = int(resources.get("food", 0))
	var companion_count = 0
	for item_id in World.get_companions().keys():
		companion_count += int(World.get_companions()[item_id])
	var family_food_cost = max(1, World.state.followers.size() + companion_count)
	var soldier_food_unit = int(World.get_env_setting("soldier_monthly_food", 1))
	var soldier_food_cost = int(World.state.player_soldiers) * soldier_food_unit
	var lines = []
	lines.append("随行粮食预算月结表")
	lines.append("当前随行粮食：%d" % family_food)
	lines.append("随行消耗：max(1, 同伴NPC%d + 宠物/坐骑%d) = -%d" % [World.state.followers.size(), companion_count, family_food_cost])
	lines.append("队伍耗粮：士兵%d × %d = -%d" % [int(World.state.player_soldiers), soldier_food_unit, soldier_food_cost])
	lines.append("预计月末：%d - %d - %d = %d" % [family_food, family_food_cost, soldier_food_cost, family_food - family_food_cost - soldier_food_cost])
	return "\n".join(lines)


static func _build_reputation_tooltip(resources):
	var reputation = int(resources.get("reputation", 0))
	var lines = []
	lines.append("声望预算月结表")
	lines.append("当前声望：%d" % reputation)
	lines.append("固定月结算：暂不")
	lines.append("声望变化：任务、外交、内政、产业事件、战斗结果会改变声望")
	return "\n".join(lines)


static func _build_mortal_awakening_tooltip():
	var value = int(World.state.flags.get("mortal_awakening", 0))
	var lines = []
	lines.append("凡人觉醒值：%d" % value)
	lines.append("来源：三国历史事件、乱世压力与后续凡人事件")
	lines.append("作用：后续影响凡人群体对仙门、灵根和修仙体系的认知")
	return "\n".join(lines)


static func _current_player_kingdom_treasury(ctx):
	var family = World.get_player_family()
	return _current_kingdom_treasury_for(ctx, World.get_kingdom(String(family.get("kingdom_id", ""))))


static func _current_kingdom_treasury_for(ctx, kingdom):
	var res = kingdom.get("resources", {})
	return int(res.get("treasury", res.get("money", 0)))


static func _build_kingdom_money_tooltip(ctx, kingdom_id):
	var kingdom = World.get_kingdom(kingdom_id)
	if kingdom.is_empty():
		return "暂无王国资金信息。"
	var res = kingdom.get("resources", {})
	var warehouse = kingdom.get("warehouse", {})
	var storage = warehouse.get("storage", {})
	var capital = World.get_location(String(warehouse.get("location_id", kingdom.get("capital_location_id", ""))))
	var lines = []
	lines.append("国库支出")
	lines.append("当前金库%d" % int(res.get("treasury", res.get("money", 0))))
	lines.append("王国仓库%s｜仓储资%d｜粮%d" % [String(capital.get("name", warehouse.get("location_id", "未知"))), int(storage.get("money", res.get("treasury", 0))), int(storage.get("grain", storage.get("food", res.get("grain", 0))))])
	lines.append("收入：市场人头税、官商贸易、政策税收")
	lines.append("支出：官商护军队、政策维护、外交交易")
	for record in World.state.flags.get("last_market_tax_records", []):
		lines.append(String(record))
	return "\n".join(lines)


static func _build_current_industry_tooltip_lines(ctx):
	var result = []
	for industry_id in World.state.local_industries.keys():
		var industry = World.state.local_industries[industry_id]
		var shares = industry.get("shares", {})
		var share = int(shares.get(World.state.player_family_id, 0))
		if share <= 0:
			continue
		var location_id = String(industry.get("location_id", ""))
		var income = 0
		var cost = 0
		for output_id in industry.get("output_goods", {}).keys():
			income += int(industry.get("output_goods", {})[output_id]) * World.get_market_price(location_id, String(output_id))
		for input_id in industry.get("input_goods", {}).keys():
			cost += int(industry.get("input_goods", {})[input_id]) * World.get_market_price(location_id, String(input_id))
		var unit_profit = income - cost
		var dividend = int(round(float(unit_profit) * float(share) / 100.0))
		result.append("%s：单产出收入%d - 原料%d = 单利润%d；持%d%%，单次分红约%d" % [String(industry.get("name", industry_id)), income, cost, unit_profit, share, dividend])
	return result


static func _estimate_player_family_industry_dividend(ctx):
	var total = 0
	for industry_id in World.state.local_industries.keys():
		var industry = World.state.local_industries[industry_id]
		var share = int(industry.get("shares", {}).get(World.state.player_family_id, 0))
		if share <= 0:
			continue
		total += max(0, int(industry.get("last_month_profit", 0)) * share / 100)
	return total
