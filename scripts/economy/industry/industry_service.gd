class_name IndustryService
extends RefCounted


## ---- 产业蓝图 ----

static func buy_industry_blueprint(state, industry_id):
	if state == null:
		return
	var industry: Dictionary = state.local_industries.get(industry_id, {})
	if industry.is_empty():
		return
	if int(industry.get("scale", 0)) < 800:
		EventBus.notice_requested.emit("该产业规模尚不成熟，无法购买蓝图。")
		return
	var family: Dictionary = state.get_player_family()
	var resources: Dictionary = family.get("resources", {})
	var cost: int = 300
	if int(resources.get("money", 0)) < cost:
		EventBus.notice_requested.emit("金币不足，无法购买蓝图。")
		return
	WorldIndustrySystem.buy_industry_blueprint(state, industry_id)
	EventBus.notice_requested.emit("已购买蓝图。")
	EventBus.world_state_changed.emit()


static func generic_industry_name(state, industry_name):
	return WorldIndustrySystem.generic_industry_name(state, industry_name)


static func apply_industry_blueprint(state, blueprint_id, reject_external_investment = false):
	if state == null:
		return
	var blueprints: Dictionary = state.flags.get("industry_blueprints", {})
	var blueprint: Dictionary = blueprints.get(blueprint_id, {})
	if blueprint.is_empty():
		return
	for industry in WorldQueryService.get_industries_for_location(state, state.current_location_id):
		if String(industry.get("id", "")) == blueprint_id or String(industry.get("source_blueprint_id", "")) == blueprint_id:
			EventBus.notice_requested.emit("当地已经有该蓝图产业。")
			return
	WorldIndustrySystem.apply_industry_blueprint(state, blueprint_id, reject_external_investment)
	if bool(reject_external_investment):
		EventBus.notice_requested.emit("已应用蓝图并拒绝外部投资一年。")
	EventBus.world_state_changed.emit()


## ---- 管家产业 ----

static func create_butler_industry_blueprint(state, description):
	if state == null:
		return ""
	var blueprint_id: String = WorldIndustrySystem.create_butler_industry_blueprint(state, description)
	if blueprint_id != "":
		InventoryService.discover_item(state, String(blueprint_id))
		EventBus.notice_requested.emit("管家AI生成蓝图：%s。" % String(state.flags.get("industry_blueprints", {}).get(blueprint_id, {}).get("name", blueprint_id)))
		EventBus.world_state_changed.emit()
	return blueprint_id


static func create_industry_line_upgrade_blueprint(state, industry_id, description):
	if state == null:
		return ""
	var upgrade_id: String = WorldIndustrySystem.create_industry_line_upgrade_blueprint(state, industry_id, description)
	if upgrade_id != "":
		EventBus.notice_requested.emit("已生成产业链升级蓝图。")
		EventBus.world_state_changed.emit()
	return upgrade_id


static func apply_industry_line_upgrade(state, upgrade_id):
	if state == null:
		return
	WorldIndustrySystem.apply_industry_line_upgrade(state, upgrade_id)
	EventBus.notice_requested.emit("产业线升级已应用。")
	EventBus.world_state_changed.emit()


static func discover_raw_material_by_butler(state, description):
	if state == null:
		return ""
	var item_id: String = WorldIndustrySystem.discover_raw_material_by_butler(state, description)
	if item_id != "":
		InventoryService.discover_item(state, item_id)
		var village_id: String = String(state.items.get(item_id, {}).get("origin_locations", [""])[0])
		var name: String = String(state.items.get(item_id, {}).get("name", item_id))
		EventBus.notice_requested.emit("管家AI探索发现：%s可在%s产出。" % [name, String(state.locations.get(village_id, {}).get("name", village_id))])
		EventBus.world_state_changed.emit()
	return item_id


static func guess_output_name(state, text, item_type):
	return WorldIndustrySystem.guess_output_name(text, item_type)


## ---- 产业投资 ----

static func invest_industry(state, industry_id, amount):
	if state == null:
		return
	var industry: Dictionary = state.local_industries.get(industry_id, {})
	if industry.is_empty():
		return
	var family: Dictionary = state.get_player_family()
	var resources: Dictionary = family.get("resources", {})
	var value: int = max(0, int(amount))
	if value <= 0:
		EventBus.notice_requested.emit("请输入有效投资金额。")
		return
	if int(resources.get("money", 0)) < value:
		EventBus.notice_requested.emit("金币不足，无法增加投资。")
		return
	WorldIndustrySystem.invest_industry(state, industry_id, amount)
	EventBus.world_state_changed.emit()


static func divest_industry(state, industry_id, amount):
	if state == null:
		return
	var industry: Dictionary = state.local_industries.get(industry_id, {})
	if industry.is_empty():
		return
	var value: int = min(max(0, int(amount)), int(industry.get("expected_scale", 0)))
	if value <= 0:
		return
	var result = WorldIndustrySystem.divest_industry(state, industry_id, amount)
	if result != null:
		EventBus.notice_requested.emit("出售产业预期规模%d，收回%d金币；剩余%d规模按股权留在产业。" % [result.get("value", 0), result.get("refund", 0), result.get("retained_scale", 0)])
	EventBus.world_state_changed.emit()


static func redistribute_divested_player_share(state, industry, sold_value, old_expected):
	WorldIndustrySystem._redistribute_divested_player_share(state, industry, sold_value, old_expected)
