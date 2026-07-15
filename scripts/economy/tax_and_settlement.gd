class_name TaxAndSettlement
extends RefCounted


## 结算市场人头税 / 土地税 / 粮税 / 家族税
static func settle_market_head_tax(state):
	var records = []
	var kingdom_income = {}
	var kingdom_grain = {}
	for location_id in state.locations.keys():
		var location = state.locations[location_id]
		var kingdom_id = String(location.get("kingdom_id", ""))
		if kingdom_id == "" or not state.kingdoms.has(kingdom_id):
			continue
		var economy = state.kingdoms[kingdom_id].get("economy", {})
		var head_tax = int(economy.get("head_tax", state.game_environment.get("default_head_tax", 1)))
		var land_tax_rate = float(economy.get("land_tax_rate", 0.04))
		var grain_tax_rate = float(economy.get("grain_tax_rate", 0.05))
		var head_income = max(0, int(location.get("households", 0))) * max(0, head_tax)
		var land_income = int(max(0.0, float(location.get("market_gold", 0)) * land_tax_rate))
		var grain_income = 0
		if String(location.get("type", "")) == "village":
			grain_income = int(max(0.0, float(location.get("grain", 0)) * grain_tax_rate))
			location["grain"] = max(0, int(location.get("grain", 0)) - grain_income)
		location["market_gold"] = max(0, int(location.get("market_gold", 0)) - land_income)
		state.locations[location_id] = location
		kingdom_income[kingdom_id] = int(kingdom_income.get(kingdom_id, 0)) + head_income + land_income
		kingdom_grain[kingdom_id] = int(kingdom_grain.get(kingdom_id, 0)) + grain_income
	for family_id in state.families.keys():
		var family = state.families[family_id]
		var kingdom_id = String(family.get("kingdom_id", ""))
		if kingdom_id == "" or not state.kingdoms.has(kingdom_id):
			continue
		var economy = state.kingdoms[kingdom_id].get("economy", {})
		var family_tax = int(max(0.0, float(family.get("resources", {}).get("money", 0)) * float(economy.get("family_tax_rate", 0.03))))
		var resources = family.get("resources", {})
		resources["money"] = max(0, int(resources.get("money", 0)) - family_tax)
		family["resources"] = resources
		state.families[family_id] = family
		kingdom_income[kingdom_id] = int(kingdom_income.get(kingdom_id, 0)) + family_tax
	for kingdom_id in kingdom_income.keys():
		var kingdom = state.kingdoms[kingdom_id]
		var resources = kingdom.get("resources", {})
		resources["treasury"] = int(resources.get("treasury", resources.get("money", 0))) + int(kingdom_income[kingdom_id])
		resources["grain"] = int(resources.get("grain", 0)) + int(kingdom_grain.get(kingdom_id, 0))
		kingdom["resources"] = resources
		state.kingdoms[kingdom_id] = kingdom
		records.append("%s：金币税收%d｜粮税%d" % [String(kingdom.get("name", kingdom_id)), int(kingdom_income[kingdom_id]), int(kingdom_grain.get(kingdom_id, 0))])
	while records.size() > 10:
		records.pop_front()
	state.flags["last_market_tax_records"] = records


## 结算本地产业（生产、消耗、利润分配）
static func settle_industries(state):
	for industry_id in state.local_industries.keys():
		var industry = state.local_industries[industry_id]
		var location_id = String(industry.get("location_id", ""))
		if not state.locations.has(location_id):
			continue
		var location = state.locations[location_id]
		var goods = location.get("market_goods", {})
		var input_goods = industry.get("input_goods", {})
		var output_goods = industry.get("output_goods", {})
		var scale = int(industry.get("scale", 0))
		var expected_scale = int(industry.get("expected_scale", scale))
		var build_power = int(industry.get("build_power", 0))
		var line_price = max(1, int(industry.get("line_price", 100)))
		if scale < expected_scale:
			scale = min(expected_scale, scale + build_power)
		elif scale > expected_scale:
			scale = max(expected_scale, scale - build_power)
		industry["scale"] = scale
		var max_units = int(scale / line_price)
		if industry.has("monthly_cap"):
			max_units = min(max_units, int(industry.get("monthly_cap", max_units)))
		var purchasing_power = expected_scale
		for input_id in input_goods.keys():
			var need_per_unit = int(input_goods[input_id])
			max_units = min(max_units, int(int(goods.get(input_id, 0)) / max(1, need_per_unit)))
			var input_price = MarketPricing.get_market_price(state, location_id, String(input_id))
			max_units = min(max_units, int(purchasing_power / max(1, input_price * need_per_unit)))
		if max_units <= 0:
			state.local_industries[industry_id] = industry
			continue
		var total_cost = int(industry.get("monthly_cost", 0))
		for input_id in input_goods.keys():
			var used = int(input_goods[input_id]) * max_units
			goods[input_id] = int(goods.get(input_id, 0)) - used
			total_cost += used * MarketPricing.get_market_price(state, location_id, String(input_id))
		var total_income = 0
		for output_id in output_goods.keys():
			var produced = int(output_goods[output_id]) * max_units
			goods[output_id] = int(goods.get(output_id, 0)) + produced
			total_income += produced * MarketPricing.get_market_price(state, location_id, String(output_id))
		var profit = total_income - total_cost
		industry["last_month_profit"] = profit
		industry["last_month_revenue"] = total_income
		industry["last_month_cost"] = total_cost
		industry["last_month_units"] = max_units
		location["market_goods"] = goods
		state.locations[location_id] = location
		if profit > 0:
			_distribute_industry_profit(state, industry, profit)
		elif profit < 0:
			_apply_industry_loss(industry, -profit)
		state.local_industries[industry_id] = industry


## 管理产业投资（NPC 增资 / 撤资）
static func manage_industry_investments(state):
	var records = state.flags.get("industry_management_records", [])
	for industry_id in state.local_industries.keys():
		var industry = state.local_industries[industry_id]
		var profit = int(industry.get("last_month_profit", 0))
		var expected_scale = max(1, int(industry.get("expected_scale", industry.get("scale", 0))))
		var profit_rate = float(profit) / float(expected_scale)
		if profit > 0 and profit_rate >= 0.08:
			var invested = _npc_invest_profitable_industry(state, industry_id, industry, profit_rate)
			if invested > 0:
				records.append("%d年%d月：外部资金向%s增资%d。" % [state.current_year, state.current_month, String(industry.get("name", industry_id)), invested])
		elif profit < 0 and abs(profit_rate) >= 0.05:
			var divested = _npc_divest_losing_industry(state, industry_id, industry, abs(profit_rate))
			if divested > 0:
				records.append("%d年%d月：非玩家股东从%s撤资%d。" % [state.current_year, state.current_month, String(industry.get("name", industry_id)), divested])
	while records.size() > 20:
		records.pop_front()
	state.flags["industry_management_records"] = records


## 结算武器管制（随机将武器/防具列入军需管制）
static func settle_weapon_regulations(state):
	var records = []
	for kingdom_id in state.kingdoms.keys():
		var kingdom = state.kingdoms[kingdom_id]
		var pressure = int(kingdom.get("politics", {}).get("military_pressure", 0))
		var env = state.game_environment
		var base_chance = float(env.get("weapon_regulation_base_chance", 0.04))
		var pressure_factor = float(env.get("weapon_regulation_pressure_factor", 0.001))
		var chance = clamp(base_chance + float(pressure) * pressure_factor, base_chance, 0.18)
		for item_id in state.items.keys():
			var item = state.items[item_id]
			var item_type = String(item.get("type", ""))
			if item_type != "weapon" and item_type != "armor":
				continue
			if bool(item.get("regulated_by_kingdom", false)):
				continue
			if randf() < chance:
				item["regulated_by_kingdom"] = true
				item["regulation_scope"] = [String(kingdom_id)]
				state.items[item_id] = item
				records.append("%s将%s列入军需管制，价格需求口径改用驻军。" % [String(kingdom.get("name", kingdom_id)), String(item.get("name", item_id))])
				break
	while records.size() > 20:
		records.pop_front()
	state.flags["last_weapon_regulation_records"] = records


## 结算士兵俸禄（金钱 + 粮食，不足扣士气）
static func settle_soldier_wages(state):
	var cost = 0
	var food_cost = 0
	var types = state.soldier_config.get("types", {})
	if state.player_soldier_units.is_empty() and int(state.player_soldiers) > 0:
		state.player_soldier_units = [{"type_id": "villager", "count": int(state.player_soldiers)}]
	for unit in state.player_soldier_units:
		var t = types.get(String(unit.get("type_id", "villager")), {})
		var count = int(unit.get("count", 0))
		cost += count * int(t.get("salary", 1))
		food_cost += count * int(t.get("food", 1))
	if cost <= 0 and food_cost <= 0:
		return
	var money_before = int(state.personal_money.get("player", 0))
	state.personal_money["player"] = max(0, money_before - cost)
	var family = state.families.get(state.player_family_id, {})
	var resources = family.get("resources", {})
	var food_before = int(resources.get("food", 0))
	resources["food"] = max(0, food_before - food_cost)
	family["resources"] = resources
	state.families[state.player_family_id] = family
	var morale_cfg = state.soldier_config.get("morale", {})
	if money_before < cost:
		state.player_morale = max(0, int(state.player_morale) - int(morale_cfg.get("monthly_wage_shortage_penalty", 22)))
	if food_before < food_cost:
		state.player_morale = max(0, int(state.player_morale) - int(morale_cfg.get("monthly_food_shortage_penalty", 18)))
	state.flags["last_soldier_monthly_cost"] = {"money": cost, "food": food_cost, "money_before": money_before, "food_before": food_before, "morale": int(state.player_morale)}


## 结算原材料产出（原材料产地每月自动补充市场库存）
static func settle_raw_material_production(state):
	for item_id in state.items.keys():
		var item = state.items[item_id]
		if not bool(item.get("raw_material", false)):
			continue
		var amount = int(item.get("monthly_yield", 0))
		for location_id in item.get("origin_locations", []):
			if not state.locations.has(location_id):
				continue
			var location = state.locations[location_id]
			var goods = location.get("market_goods", {})
			goods[item_id] = int(goods.get(item_id, 0)) + amount
			location["market_goods"] = goods
			state.locations[location_id] = location


# ---------------------------------------------------------------------------
# 内部函数 - 产业利润分配
# ---------------------------------------------------------------------------

static func _distribute_industry_profit(state, industry, profit):
	if profit <= 0:
		return
	var shares = industry.get("shares", {})
	var total_shares = 0
	for owner_id in shares.keys():
		total_shares += max(0, int(shares[owner_id]))
	if total_shares <= 0:
		return
	for owner_id in shares.keys():
		var amount = int(profit * max(0, int(shares[owner_id])) / total_shares)
		if owner_id == "common_investors":
			state.common_investor_treasury += amount
		elif state.families.has(owner_id):
			var family = state.families[owner_id]
			var resources = family.get("resources", {})
			resources["money"] = int(resources.get("money", 0)) + amount
			family["resources"] = resources
			state.families[owner_id] = family
			_distribute_family_personal_money(state, owner_id, amount)


static func _apply_industry_loss(industry, loss):
	var line_price = max(1, int(industry.get("line_price", 100)))
	var old_expected = max(1, int(industry.get("expected_scale", industry.get("scale", 0))))
	var scale_loss = int(ceil(float(loss) / float(line_price)))
	var new_expected = max(0, old_expected - scale_loss)
	industry["expected_scale"] = new_expected
	var ratio = 0.0
	if old_expected > 0:
		ratio = float(new_expected) / float(old_expected)
	var shares = industry.get("shares", {})
	for owner_id in shares.keys():
		shares[owner_id] = int(round(int(shares[owner_id]) * ratio))
	industry["shares"] = shares


# ---------------------------------------------------------------------------
# 内部函数 - NPC 投资 / 撤资
# ---------------------------------------------------------------------------

static func _npc_invest_profitable_industry(state, industry_id, industry, profit_rate):
	if _is_external_investment_locked(state, industry):
		return 0
	var location = state.locations.get(String(industry.get("location_id", "")), {})
	var location_kingdom_id = String(location.get("kingdom_id", ""))
	var invested_total = 0
	var expected_scale = int(industry.get("expected_scale", industry.get("scale", 0)))
	var shares = industry.get("shares", {})
	if int(state.common_investor_treasury) > 0:
		var common_value = min(120, int(state.common_investor_treasury), max(20, int(expected_scale * profit_rate * 0.2)))
		if common_value > 0:
			state.common_investor_treasury -= common_value
			expected_scale += common_value
			shares["common_investors"] = int(shares.get("common_investors", 0)) + max(1, int(round(float(common_value) / 300.0)))
			invested_total += common_value
	for family_id in state.families.keys():
		if String(family_id) == String(state.player_family_id):
			continue
		var family = state.families[family_id]
		if location_kingdom_id != "" and String(family.get("kingdom_id", "")) != location_kingdom_id:
			continue
		var resources = family.get("resources", {})
		var money = int(resources.get("money", 0))
		if money < 300:
			continue
		var value = min(100, int(money * 0.08), max(20, int(expected_scale * profit_rate * 0.12)))
		if value <= 0:
			continue
		resources["money"] = money - value
		family["resources"] = resources
		state.families[family_id] = family
		expected_scale += value
		shares[String(family_id)] = int(shares.get(String(family_id), 0)) + max(1, int(round(float(value) / 300.0)))
		invested_total += value
		break
	industry["expected_scale"] = expected_scale
	industry["shares"] = shares
	state.local_industries[industry_id] = industry
	return invested_total


static func _npc_divest_losing_industry(state, industry_id, industry, loss_rate):
	var shares = industry.get("shares", {})
	var expected_scale = int(industry.get("expected_scale", industry.get("scale", 0)))
	var divested_total = 0
	for owner_id in shares.keys():
		if String(owner_id) == String(state.player_family_id):
			continue
		var owner_share = int(shares.get(owner_id, 0))
		if owner_share <= 0:
			continue
		var value = min(max(20, int(expected_scale * loss_rate * 0.12)), int(expected_scale * 0.08))
		if value <= 0:
			continue
		var refund = int(floor(float(value) * 0.5))
		expected_scale = max(0, expected_scale - refund)
		var share_loss = max(1, int(round(float(owner_share) * float(value) / max(1.0, float(expected_scale + refund)))))
		shares[owner_id] = max(0, owner_share - share_loss)
		shares[String(state.player_family_id)] = int(shares.get(String(state.player_family_id), 0)) + share_loss
		if String(owner_id) == "common_investors":
			state.common_investor_treasury += refund
		elif state.families.has(String(owner_id)):
			var family = state.families[String(owner_id)]
			var resources = family.get("resources", {})
			resources["money"] = int(resources.get("money", 0)) + refund
			family["resources"] = resources
			state.families[String(owner_id)] = family
		divested_total += value
		break
	industry["expected_scale"] = expected_scale
	industry["shares"] = shares
	state.local_industries[industry_id] = industry
	return divested_total


static func _is_external_investment_locked(state, industry):
	var lock_year = int(industry.get("external_investment_locked_until_year", 0))
	var lock_month = int(industry.get("external_investment_locked_until_month", 0))
	if lock_year <= 0:
		return false
	if state.current_year < lock_year:
		return true
	if state.current_year == lock_year and state.current_month <= lock_month:
		return true
	return false


# ---------------------------------------------------------------------------
# 内部函数 - 家族个人资金分配
# ---------------------------------------------------------------------------

static func _distribute_family_personal_money(state, family_id, family_profit):
	var family = state.families.get(family_id, {})
	var ratio = float(family.get("personal_distribution_ratio", 0.25))
	if family_id == state.player_family_id:
		ratio = float(state.player_family_distribution_ratio)
	var members = family.get("members", [])
	var weights = {}
	var total_weight = 0
	for npc_id in members:
		var npc = state.npcs.get(String(npc_id), {})
		var age = int(npc.get("age", 30))
		var weight = 1
		if age >= 18 and age <= 45:
			weight = 3
		elif age >= 46 and age <= 60:
			weight = 2
		weights[String(npc_id)] = weight
		total_weight += weight
	if total_weight <= 0:
		return
	var pool = int(family_profit * ratio)
	var custom_distribution = {}
	if family_id == state.player_family_id:
		custom_distribution = state.flags.get("family_member_distribution", {})
		var custom_total = 0
		for npc_id in members:
			var custom_ratio = clamp(float(custom_distribution.get(String(npc_id), 0.0)), 0.0, 1.0)
			if custom_ratio > 0.0:
				var money_key = "player" if String(npc_id) == "player_001" else String(npc_id)
				state.personal_money[money_key] = int(state.personal_money.get(money_key, 0)) + int(pool * custom_ratio)
				custom_total += int(pool * custom_ratio)
		if custom_total > 0:
			return
	for npc_id in weights.keys():
		var money_key = "player" if String(npc_id) == "player_001" else String(npc_id)
		state.personal_money[money_key] = int(state.personal_money.get(money_key, 0)) + int(pool * int(weights[npc_id]) / total_weight)
