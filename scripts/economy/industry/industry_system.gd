class_name WorldIndustrySystem
extends RefCounted


## 获取某地点的所有产业列表。
static func get_industries_for_location(state, location_id):
	var result = []
	for industry in state.local_industries.values():
		if String(industry.get("location_id", "")) == location_id:
			result.append(industry)
	return result


## 购买产业蓝图（需产业规模 >= 800，花费 300 金币）。
static func buy_industry_blueprint(state, industry_id):
	var industry = state.local_industries.get(industry_id, {})
	if industry.is_empty():
		return
	if int(industry.get("scale", 0)) < 800:
		return
	var family = state.get_player_family()
	var resources = family.get("resources", {})
	var cost = 300
	if int(resources.get("money", 0)) < cost:
		return
	resources["money"] = int(resources.get("money", 0)) - cost
	family["resources"] = resources
	state.families[state.player_family_id] = family
	industry["expected_scale"] = int(industry.get("expected_scale", industry.get("scale", 0))) + cost
	state.local_industries[industry_id] = industry
	var blueprints = state.flags.get("industry_blueprints", {})
	blueprints[industry_id] = {
		"source_id": industry_id,
		"name": generic_industry_name(state, String(industry.get("name", ""))),
		"input_goods": industry.get("input_goods", {}),
		"output_goods": industry.get("output_goods", {}),
		"line_price": int(industry.get("line_price", 100)),
		"monthly_cap": int(industry.get("monthly_cap", 5))
	}
	state.flags["industry_blueprints"] = blueprints


## 生成通用产业名（去除地点前缀）。
static func generic_industry_name(state, industry_name):
	var name = String(industry_name)
	for location in state.locations.values():
		var loc_name = String(location.get("name", ""))
		if loc_name != "" and name.begins_with(loc_name):
			name = name.substr(loc_name.length(), name.length() - loc_name.length())
		var loc_base = loc_name.replace("城", "").replace("村", "").replace("镇", "")
		if loc_base != "" and name.begins_with(loc_base):
			name = name.substr(loc_base.length(), name.length() - loc_base.length())
	if name == "":
		name = industry_name
	return name


## 应用产业蓝图到当前地点，创建新产业。
static func apply_industry_blueprint(state, blueprint_id, reject_external_investment = false):
	var blueprints = state.flags.get("industry_blueprints", {})
	var blueprint = blueprints.get(blueprint_id, {})
	if blueprint.is_empty():
		return
	for industry in get_industries_for_location(state, state.current_location_id):
		if String(industry.get("id", "")) == blueprint_id or String(industry.get("source_blueprint_id", "")) == blueprint_id:
			return
	var new_id = "industry_%s_%03d" % [state.current_location_id, state.local_industries.size() + 1]
	var shares = {state.player_family_id: 70, "common_investors": 30}
	if bool(reject_external_investment):
		shares = {state.player_family_id: 100}
	var new_industry = {
		"id": new_id,
		"name": String(blueprint.get("name", "新产业")),
		"location_id": state.current_location_id,
		"input_goods": blueprint.get("input_goods", {}),
		"output_goods": blueprint.get("output_goods", {}),
		"monthly_cap": int(blueprint.get("monthly_cap", 5)),
		"scale": 100,
		"expected_scale": 300,
		"line_price": int(blueprint.get("line_price", 100)),
		"build_power": int(state.get_location(state.current_location_id).get("detail", {}).get("build_power", 50)),
		"shares": shares,
		"source_blueprint_id": blueprint_id,
		"last_month_profit": 0
	}
	if bool(reject_external_investment):
		new_industry["external_investment_locked_until_year"] = state.current_year + 1
		new_industry["external_investment_locked_until_month"] = state.current_month
	state.local_industries[new_id] = new_industry
	var family = state.get_player_family()
	var industries = family.get("industries", [])
	if not industries.has(new_id):
		industries.append(new_id)
	family["industries"] = industries
	var locations = family.get("industry_locations", [])
	if not locations.has(state.current_location_id):
		locations.append(state.current_location_id)
	family["industry_locations"] = locations
	state.families[state.player_family_id] = family


## 管家 AI 生成产业蓝图。
static func create_butler_industry_blueprint(state, description):
	var text = String(description).strip_edges()
	if text == "":
		text = "民用加工产业"
	var raw_candidates = []
	for item_id in state.items.keys():
		var item = state.items[item_id]
		if bool(item.get("raw_material", false)) or String(item.get("type", "")) == "material" or String(item.get("type", "")) == "food":
			raw_candidates.append(String(item_id))
	var inputs = {}
	for item_id in raw_candidates:
		var item = state.items[item_id]
		if text.contains(String(item.get("name", item_id))) or text.contains(String(item_id)):
			inputs[item_id] = 2
	if inputs.is_empty() and not raw_candidates.is_empty():
		inputs[raw_candidates[0]] = 2
	var output_id = "item_custom_%03d" % (state.items.size() + 1)
	var item_type = "trade_good"
	if text.contains("剑") or text.contains("刀") or text.contains("枪") or text.contains("弓") or text.contains("武器"):
		item_type = "weapon"
	elif text.contains("甲") or text.contains("防具"):
		item_type = "armor"
	var output_name = guess_output_name(text, item_type)
	var base_price = 0
	for input_id in inputs.keys():
		base_price += EconomySystem.get_item_base_price(state, String(input_id)) * int(inputs[input_id])
	var new_item = {
		"id": output_id,
		"name": output_name,
		"type": item_type,
		"base_price": max(1, base_price),
		"weight": 2.0 if item_type == "weapon" else 1.0,
		"household_demand": 0.004 if item_type == "weapon" else 0.03,
		"market_demand": 8,
		"ingredients": inputs,
		"description": "由管家AI依据现实工艺关系生成：%s" % text
	}
	if item_type == "weapon":
		new_item["stats"] = {"attack": max(4, int(base_price / 18)), "durability": max(20, int(base_price / 4))}
		new_item["regulated_by_kingdom"] = false
	state.items[output_id] = new_item
	var blueprint_id = "butler_blueprint_%03d" % (state.flags.get("industry_blueprints", {}).size() + 1)
	var blueprints = state.flags.get("industry_blueprints", {})
	blueprints[blueprint_id] = {
		"source_id": blueprint_id,
		"name": "%s产业蓝图" % output_name,
		"input_goods": inputs,
		"output_goods": {output_id: 1},
		"line_price": max(80, base_price * 5),
		"monthly_cap": 8,
		"created_by": "管家AI",
		"description": text,
		"external_investment_note": "应用后默认吸引散户投资，玩家持股70%，公共投资30%；自营一年可暂时拒绝外部投资。"
	}
	state.flags["industry_blueprints"] = blueprints
	return blueprint_id


## 创建产业线升级蓝图。
static func create_industry_line_upgrade_blueprint(state, industry_id, description):
	var industry = state.local_industries.get(String(industry_id), {})
	if industry.is_empty():
		return ""
	var ratio = 0.12
	var text = String(description)
	if text.contains("大幅") or text.contains("自动"):
		ratio = 0.18
	var upgrades = state.flags.get("industry_line_upgrade_blueprints", {})
	var upgrade_id = "line_upgrade_%03d" % (upgrades.size() + 1)
	upgrades[upgrade_id] = {
		"id": upgrade_id,
		"industry_id": String(industry_id),
		"name": "%s产业线升级" % String(industry.get("name", industry_id)),
		"price_reduction_ratio": ratio,
		"description": text,
		"created_by": "管家AI",
		"equity_reward_percent": int(round(ratio * 100.0))
	}
	state.flags["industry_line_upgrade_blueprints"] = upgrades
	return upgrade_id


## 应用产业线升级蓝图。
static func apply_industry_line_upgrade(state, upgrade_id):
	var upgrades = state.flags.get("industry_line_upgrade_blueprints", {})
	var upgrade = upgrades.get(String(upgrade_id), {})
	var industry_id = String(upgrade.get("industry_id", ""))
	var industry = state.local_industries.get(industry_id, {})
	if upgrade.is_empty() or industry.is_empty():
		return
	var ratio = clamp(float(upgrade.get("price_reduction_ratio", 0.1)), 0.01, 0.45)
	var old_price = max(1, int(industry.get("line_price", 100)))
	industry["line_price"] = max(1, int(round(float(old_price) * (1.0 - ratio))))
	var shares = industry.get("shares", {})
	shares[state.player_family_id] = min(100, int(shares.get(state.player_family_id, 0)) + int(round(ratio * 100.0)))
	industry["shares"] = shares
	state.local_industries[industry_id] = industry


## 管家 AI 探索发现原材料。
static func discover_raw_material_by_butler(state, description):
	var villages = []
	for location_id in state.locations.keys():
		var location = state.locations[location_id]
		if String(location.get("type", "")) == "village":
			villages.append(String(location_id))
	if villages.is_empty():
		return ""
	var village_id = villages[randi() % villages.size()]
	var item_id = "raw_custom_%03d" % (state.items.size() + 1)
	var name = "新矿砂"
	if String(description).contains("木"):
		name = "良木"
	elif String(description).contains("草") or String(description).contains("药"):
		name = "野药草"
	state.items[item_id] = {
		"id": item_id,
		"name": name,
		"type": "material",
		"base_price": 18,
		"weight": 0.8,
		"household_demand": 0.035,
		"market_demand": 6,
		"raw_material": true,
		"origin_locations": [village_id],
		"monthly_yield": 12,
		"description": "管家AI探索事件发现的现实原材料：%s" % String(description)
	}
	var village = state.locations[village_id]
	var outputs = village.get("raw_outputs", {})
	outputs[item_id] = 12
	village["raw_outputs"] = outputs
	state.locations[village_id] = village
	return item_id


## 根据描述文本猜测产出物名称。
static func guess_output_name(text, item_type):
	if item_type == "weapon":
		if text.contains("弓"):
			return "复合弓"
		if text.contains("枪"):
			return "长枪"
		if text.contains("刀"):
			return "环首刀"
		return "精铁剑"
	if item_type == "armor":
		return "札甲"
	if text.contains("酒"):
		return "米酒"
	if text.contains("布"):
		return "布匹"
	if text.contains("纸"):
		return "纸张"
	return "加工货品"


## 投资产业。
static func invest_industry(state, industry_id, amount):
	var industry = state.local_industries.get(industry_id, {})
	if industry.is_empty():
		return
	var family = state.get_player_family()
	var resources = family.get("resources", {})
	var value = max(0, int(amount))
	if value <= 0:
		return
	if int(resources.get("money", 0)) < value:
		return
	resources["money"] = int(resources.get("money", 0)) - value
	family["resources"] = resources
	state.families[state.player_family_id] = family
	industry["expected_scale"] = int(industry.get("expected_scale", industry.get("scale", 0))) + value
	var shares = industry.get("shares", {})
	var share_gain = max(1, int(round(float(value) / 300.0)))
	shares[state.player_family_id] = int(shares.get(state.player_family_id, 0)) + share_gain
	if shares.has("common_investors"):
		shares["common_investors"] = max(0, int(shares.get("common_investors", 0)) - share_gain)
	industry["shares"] = shares
	state.local_industries[industry_id] = industry


## 出售产业预期规模。
static func divest_industry(state, industry_id, amount):
	var industry = state.local_industries.get(industry_id, {})
	if industry.is_empty():
		return
	var value = min(max(0, int(amount)), int(industry.get("expected_scale", 0)))
	if value <= 0:
		return
	var refund = int(floor(float(value) * 0.5))
	var retained_scale = value - refund
	var old_expected = max(1, int(industry.get("expected_scale", 0)))
	industry["expected_scale"] = max(0, int(industry.get("expected_scale", 0)) - refund)
	_redistribute_divested_player_share(state, industry, value, old_expected)
	industry["last_divest_retained_scale"] = retained_scale
	industry["last_divest_refund"] = refund
	var family = state.get_player_family()
	var resources = family.get("resources", {})
	resources["money"] = int(resources.get("money", 0)) + refund
	family["resources"] = resources
	state.families[state.player_family_id] = family
	state.local_industries[industry_id] = industry
	return {"value": value, "refund": refund, "retained_scale": retained_scale}


## 重新分配出售的玩家股权给其他股东。
static func _redistribute_divested_player_share(state, industry, sold_value, old_expected):
	var shares = industry.get("shares", {})
	var player_share = int(shares.get(state.player_family_id, 0))
	if player_share <= 0:
		return
	var share_loss = max(1, int(round(float(player_share) * float(sold_value) / max(1.0, float(old_expected)))))
	share_loss = min(player_share, share_loss)
	shares[state.player_family_id] = player_share - share_loss
	var receivers = []
	var receiver_total = 0
	for owner_id in shares.keys():
		if String(owner_id) == state.player_family_id:
			continue
		var share = max(0, int(shares[owner_id]))
		if share > 0:
			receivers.append(String(owner_id))
			receiver_total += share
	if receivers.is_empty():
		shares["common_investors"] = int(shares.get("common_investors", 0)) + share_loss
	else:
		var remaining = share_loss
		for owner_id in receivers:
			var gain = int(round(float(share_loss) * float(shares[owner_id]) / max(1.0, float(receiver_total))))
			gain = min(remaining, max(0, gain))
			shares[owner_id] = int(shares.get(owner_id, 0)) + gain
			remaining -= gain
		if remaining > 0:
			shares[receivers[0]] = int(shares.get(receivers[0], 0)) + remaining
	industry["shares"] = shares


## 构建月结算中产业部分的文本行。
static func build_industry_month_lines(state):
	var lines = []
	for industry in state.local_industries.values():
		var shares = industry.get("shares", {})
		if not shares.has(state.player_family_id):
			continue
		var share = int(shares.get(state.player_family_id, 0))
		var profit = int(industry.get("last_month_profit", 0))
		var revenue = int(industry.get("last_month_revenue", 0))
		var cost = int(industry.get("last_month_cost", 0))
		var units = int(industry.get("last_month_units", 0))
		var family_part = int(round(float(profit) * float(share) / 100.0))
		var amount_text = ""
		var amount_val = family_part
		if amount_val > 0:
			amount_text = "+%d" % amount_val
		else:
			amount_text = "%d" % amount_val
		lines.append("%s：产出批次%d，收入%d - 成本%d = 利润%d；玩家家族持股%d%%，分摊 %s" % [String(industry.get("name", industry.get("id", ""))), units, revenue, cost, profit, share, amount_text])
	return lines
