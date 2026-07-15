class_name EconomySystem
extends RefCounted


# =============================================================================
# EconomySystem - 向后兼容委托层
#
# 所有业务逻辑已拆分至三个子系统：
#   - MarketPricing      (market_pricing.gd)  定价与价格计算
#   - TradingSystem      (trading_system.gd)   市场买卖与资金管理
#   - TaxAndSettlement   (tax_and_settlement.gd) 税收、产业、俸禄、管制、产出
#
# 本文件保留所有公开函数签名，内部委托调用子系统，确保现有调用方无需修改。
# =============================================================================


# ---------------------------------------------------------------------------
# MarketPricing 委托
# ---------------------------------------------------------------------------

static func get_item_base_price(state, item_id):
	return MarketPricing.get_item_base_price(state, item_id)


static func get_market_location_id(state, location_id):
	return MarketPricing.get_market_location_id(state, location_id)


static func get_market_unit_stock(state, market_location_id, item_id):
	return MarketPricing.get_market_unit_stock(state, market_location_id, item_id)


static func get_market_unit_source_count(state, market_location_id, field_name):
	return MarketPricing.get_market_unit_source_count(state, market_location_id, field_name)


static func get_market_member_ids(state, market_location_id):
	return MarketPricing.get_market_member_ids(state, market_location_id)


static func get_total_market_stock(state, item_id):
	return MarketPricing.get_total_market_stock(state, item_id)


static func get_world_average_stock(state, item_id):
	return MarketPricing.get_world_average_stock(state, item_id)


static func get_market_price(state, location_id, item_id):
	return MarketPricing.get_market_price(state, location_id, item_id)


static func get_market_price_breakdown(state, location_id, item_id):
	return MarketPricing.get_market_price_breakdown(state, location_id, item_id)


static func preview_market_transaction(state, location_id, item_id, amount, is_buy, available_money = 999999999):
	return MarketPricing.preview_market_transaction(state, location_id, item_id, amount, is_buy, available_money)


# ---------------------------------------------------------------------------
# TradingSystem 委托
# ---------------------------------------------------------------------------

static func buy_from_market(state, location_id, item_id, amount, available_money):
	return TradingSystem.buy_from_market(state, location_id, item_id, amount, available_money)


static func sell_to_market(state, location_id, item_id, amount):
	return TradingSystem.sell_to_market(state, location_id, item_id, amount)


static func get_inventory_weight(state):
	return TradingSystem.get_inventory_weight(state)


static func get_max_carry_weight(state):
	return TradingSystem.get_max_carry_weight(state)


static func get_player_carried_money(state):
	return TradingSystem.get_player_carried_money(state)


static func get_local_home_money(state):
	return TradingSystem.get_local_home_money(state)


static func get_market_player_total_money(state):
	return TradingSystem.get_market_player_total_money(state)


static func spend_market_player_money(state, amount):
	return TradingSystem.spend_market_player_money(state, amount)


# ---------------------------------------------------------------------------
# TaxAndSettlement 委托
# ---------------------------------------------------------------------------

static func settle_market_head_tax(state):
	TaxAndSettlement.settle_market_head_tax(state)


static func settle_industries(state):
	TaxAndSettlement.settle_industries(state)


static func manage_industry_investments(state):
	TaxAndSettlement.manage_industry_investments(state)


static func settle_weapon_regulations(state):
	TaxAndSettlement.settle_weapon_regulations(state)


static func settle_soldier_wages(state):
	TaxAndSettlement.settle_soldier_wages(state)


static func settle_raw_material_production(state):
	TaxAndSettlement.settle_raw_material_production(state)


static func distribute_industry_profit(state, industry, profit):
	TaxAndSettlement._distribute_industry_profit(state, industry, profit)


static func apply_industry_loss(industry, loss):
	TaxAndSettlement._apply_industry_loss(industry, loss)


static func distribute_family_personal_money(state, family_id, family_profit):
	TaxAndSettlement._distribute_family_personal_money(state, family_id, family_profit)


# ---------------------------------------------------------------------------
# 保留在本层的函数（未被分配到子系统）
# ---------------------------------------------------------------------------

## 丢弃物品（计入 sink，永久消失）
static func discard_goods(state, item_id, amount):
	state.item_sink[item_id] = int(state.item_sink.get(item_id, 0)) + max(0, int(amount))


## 结算村庄原材料产出（别名，委托至 TaxAndSettlement）
static func settle_village_raw_materials(state):
	TaxAndSettlement.settle_raw_material_production(state)


## 商队与家族资金结算
static func settle_caravan_with_family(state, caravan):
	var family_id = String(caravan.get("family_id", ""))
	if family_id == "" or not state.families.has(family_id):
		return caravan
	var reserve = int(caravan.get("reserve_money", 500))
	var money = int(caravan.get("money", 0))
	var family = state.families[family_id]
	var resources = family.get("resources", {})
	if money > reserve:
		resources["money"] = int(resources.get("money", 0)) + money - reserve
		caravan["money"] = reserve
	elif money < reserve:
		var need = reserve - money
		var draw = min(need, int(resources.get("money", 0)))
		resources["money"] = int(resources.get("money", 0)) - draw
		caravan["money"] = money + draw
	family["resources"] = resources
	state.families[family_id] = family
	return caravan
