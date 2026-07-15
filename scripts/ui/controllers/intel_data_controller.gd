# 子控制器 — 从 intel_controller.gd 拆分
# 数据情报：地点 / 市场 / 高官 / 商队 + 事件中心

const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const ArtResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")


static func _add_intel_tabs(ctx, parent):
	ctx._add_button(parent, "地点", ctx._show_locations_intel)
	ctx._add_button(parent, "市场", ctx._show_market_intel)
	ctx._add_button(parent, "各国高官", ctx._show_officials_intel)
	ctx._add_button(parent, "装备图鉴", ctx._open_shell_page.bind(&"codex", {"tab": 0}))
	ctx._add_button(parent, "物品图鉴", ctx._open_shell_page.bind(&"codex", {"tab": 1}))
	var spell_button = ctx._add_button(parent, "物品图鉴", ctx._open_shell_page.bind(&"codex", {"tab": 2}))
	if ctx._is_player_mortal():
		spell_button.disabled = true
		spell_button.tooltip_text = "玩家仍是凡人，仙法图鉴暂不可用。"
	ctx._add_button(parent, "掠夺", ctx._show_caravan_intel)
	ctx._add_button(parent, "概念百科", ctx._open_shell_page.bind(&"intel", {"tab": 7}))
	ctx._add_button(parent, "事件中心", ctx._show_game_events_intel)

static func _show_locations_intel(ctx):
	ctx._clear_children(ctx.modal_body)
	ctx.modal_title.text = "情报｜地点列表"
	ctx._set_modal_restore(ctx._show_locations_intel)
	var tabs = HBoxContainer.new()
	ctx.modal_body.add_child(tabs)
	ctx._add_intel_tabs(tabs)
	ctx._add_label("列出所有城镇和村庄。村庄缩进表示隶属上层城镇；每条都可查看详细或定位到大地图野外。")
	var search_input = LineEdit.new()
	search_input.placeholder_text = "搜索地点..."
	search_input.custom_minimum_size = Vector2(200, 0)
	ctx.modal_body.add_child(search_input)
	var list_container = VBoxContainer.new()
	list_container.add_theme_constant_override("separation", 4)
	ctx.modal_body.add_child(list_container)
	search_input.text_changed.connect(ctx._filter_list.bind(list_container, search_input))
	var towns = []
	for loc_id in World.state.locations.keys():
		var loc = World.get_location(String(loc_id))
		if String(loc.get("type", "")) == "town":
			towns.append(String(loc_id))
	towns.sort()
	for town_id in towns:
		ctx._add_location_intel_row_to(town_id, false, list_container)
		for loc_id in World.state.locations.keys():
			var village = World.get_location(String(loc_id))
			if String(village.get("type", "")) == "village" and String(village.get("parent_town_id", "")) == town_id:
				ctx._add_location_intel_row_to(String(loc_id), true, list_container)

static func _add_location_intel_row(ctx, location_id, indent):
	ctx._add_location_intel_row_to(location_id, indent, ctx.modal_body)

static func _add_location_intel_row_to(ctx, location_id, indent, parent):
	var loc = World.get_location(String(location_id))
	var row_name = String(loc.get("name", location_id))
	var prefix = "　" if bool(indent) else ""
	var text = "%s%s%s｜王国：%s｜户%d｜驻%d" % [prefix, String(loc.get("name", location_id)), String(loc.get("type", "")), String(World.get_kingdom(String(loc.get("kingdom_id", ""))).get("name", loc.get("kingdom_id", ""))), int(loc.get("households", 0)), World.get_location_garrison_total(String(loc.get("id", location_id)))]
	var row = UiKit.make_action_row(text, [], null, null, row_name)
	parent.add_child(row)
	ctx._add_button(row, "详情", ctx._show_location_intel_detail.bind(String(location_id)))
	ctx._add_button(row, "定位", ctx._locate_location_from_intel.bind(String(location_id)))

static func _show_location_intel_detail(ctx, location_id):
	var loc = World.get_location(String(location_id))
	ctx._show_modal("地点详情：%s" % String(loc.get("name", location_id)))
	ctx._set_modal_restore(ctx._show_locations_intel)
	ctx._add_label("名称：%s\n类型：%s\n王国：%s\n隶属城镇：%s\n户口：%d\n驻军：%d\n市场库存：%s\n标签：%s" % [
		String(loc.get("name", location_id)),
		String(loc.get("type", "")),
		String(World.get_kingdom(String(loc.get("kingdom_id", ""))).get("name", loc.get("kingdom_id", ""))),
		String(World.get_location(String(loc.get("parent_town_id", ""))).get("name", loc.get("parent_town_id", "未知"))),
		int(loc.get("households", 0)),
		World.get_location_garrison_total(String(loc.get("id", location_id))),
		ctx._format_goods_dict(loc.get("market_goods", {})),
		",".join(loc.get("tags", []))
	])
	ctx._add_button(ctx.modal_body, "定位", ctx._locate_location_from_intel.bind(String(location_id)))
	ctx._add_button(ctx.modal_body, "返回地点列表", ctx._show_locations_intel)

static func _locate_location_from_intel(ctx, location_id):
	var loc = World.get_location(String(location_id))
	ctx._hide_modal()
	ctx.mode = "map"
	World.set_paused(true)
	ctx._focus_map_on_world_position(loc.get("position", World.get_player_map_position()))
	ctx._refresh_all()
	ctx._show_notice("已切回大地图视野，并聚焦%s。" % String(loc.get("name", location_id)))

static func _show_game_events_intel(ctx):
	ctx._clear_children(ctx.modal_body)
	ctx.modal_title.text = "情报｜事件中心"
	ctx._set_modal_restore(ctx._show_game_events_intel)
	var tabs = HBoxContainer.new()
	ctx.modal_body.add_child(tabs)
	ctx._add_intel_tabs(tabs)
	ctx._add_label("统一事件判定：统合管理AI事件、历史事件和基础功能事件。事件会记录类型、参与方、相关地点/商品、AI类型、判定结果和历史文本。")
	var search_input = LineEdit.new()
	search_input.placeholder_text = "搜索记录..."
	search_input.custom_minimum_size = Vector2(200, 0)
	ctx.modal_body.add_child(search_input)
	var list_container = VBoxContainer.new()
	list_container.add_theme_constant_override("separation", 4)
	ctx.modal_body.add_child(list_container)
	search_input.text_changed.connect(ctx._filter_list.bind(list_container, search_input))
	var events = World.state.flags.get("game_events", [])
	if events.is_empty():
		ctx._add_label("暂无事件记录。")
		return
	for event in events.slice(0, min(20, events.size())):
		var event_label = Label.new()
		event_label.text = "%s%s%s\nAI%s\n%s" % [String(event.get("id", "")), String(event.get("type", "")), String(event.get("status", "")), String(event.get("ai_type", "")), String(event.get("summary", ""))]
		event_label.name = "%s_%s_%s" % [String(event.get("id", "")), String(event.get("type", "")), String(event.get("status", ""))]
		list_container.add_child(event_label)

static func _show_market_intel(ctx):
	ctx._clear_children(ctx.modal_body)
	ctx.modal_title.text = "情报｜全局市场情报"
	ctx._set_modal_restore(ctx._show_market_intel)
	var tabs = HBoxContainer.new()
	ctx.modal_body.add_child(tabs)
	ctx._add_intel_tabs(tabs)
	ctx._add_recent_records("近村庄产出", World.state.flags.get("last_village_production_records", []))
	ctx._add_recent_records("近武器管制", World.state.flags.get("last_weapon_regulation_records", []))
	var search_input = LineEdit.new()
	search_input.placeholder_text = "搜索商品..."
	search_input.custom_minimum_size = Vector2(200, 0)
	ctx.modal_body.add_child(search_input)
	var list_container = VBoxContainer.new()
	list_container.add_theme_constant_override("separation", 4)
	ctx.modal_body.add_child(list_container)
	search_input.text_changed.connect(ctx._filter_list.bind(list_container, search_input))
	var current_location_id = String(World.get_current_location().get("id", ""))
	for item_id in World.state.items.keys():
		var item = World.get_item(String(item_id))
		if not (item is Dictionary):
			continue
		if String(item.get("type", "")) == "pet":
			continue
		var breakdown = World.get_market_price_breakdown(current_location_id, String(item_id))
		if not (breakdown is Dictionary):
			breakdown = {}
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		row.name = String(item.get("name", item_id))
		list_container.add_child(row)
		ctx._add_item_icon(row, item)
		var label = Label.new()
		var ingredient_text = ctx._format_goods_dict(item.get("ingredients", {}))
		if ingredient_text == "":
			ingredient_text = "原材料/基础商品"
		label.text = "%s｜当前价%d｜默认价%d｜配%s｜单户需%.3f｜本市场库存%d｜全市场%d｜本市场%s%d｜固定需%d｜%s" % [
		String(item.get("name", item_id)),
		int(breakdown.get("price", World.get_market_price(current_location_id, String(item_id)))),
		int(breakdown.get("base_price", World.get_item_base_price(String(item_id)))),
		ingredient_text,
		float(item.get("household_demand", 0.0)),
			int(breakdown.get("local_count", 0)),
			int(breakdown.get("total_count", World.get_total_market_stock(String(item_id)))),
			String(breakdown.get("demand_basis", "休息")),
			int(breakdown.get("local_base_demand", 0)),
			int(breakdown.get("fixed_market_demand", 0)),
			"是" if bool(breakdown.get("regulated", false)) else "否"
		]
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(label)
		ctx._add_button(row, "休息", ctx._show_item_detail.bind(String(item_id)))
	ctx._add_button(ctx.modal_body, "关闭", ctx._hide_modal)

static func _show_officials_intel(ctx):
	ctx._clear_children(ctx.modal_body)
	ctx.modal_title.text = "情报｜各国高官"
	ctx._set_modal_restore(ctx._show_officials_intel)
	var tabs = HBoxContainer.new()
	ctx.modal_body.add_child(tabs)
	ctx._add_intel_tabs(tabs)
	ctx._add_label("高官入口：AI会根据位权限、NPC信息、所属王国信息和当前事件判断。玩家可通过欺骗、恐吓、挑拨、利诱制造信息差。")
	var search_input = LineEdit.new()
	search_input.placeholder_text = "搜索官员..."
	search_input.custom_minimum_size = Vector2(200, 0)
	ctx.modal_body.add_child(search_input)
	var list_container = VBoxContainer.new()
	list_container.add_theme_constant_override("separation", 4)
	ctx.modal_body.add_child(list_container)
	search_input.text_changed.connect(ctx._filter_list.bind(list_container, search_input))
	for kingdom_id in World.state.kingdoms.keys():
		var kingdom = World.get_kingdom(String(kingdom_id))
		var kingdom_label = Label.new()
		kingdom_label.text = "王国：%s" % String(kingdom.get("name", kingdom_id))
		kingdom_label.name = String(kingdom.get("name", kingdom_id))
		list_container.add_child(kingdom_label)
		for pos in kingdom.get("positions", []):
			var npc = World.get_npc(String(pos.get("npc_id", "")))
			var row_name = "%s_%s" % [String(npc.get("name", pos.get("npc_id", ""))), String(pos.get("title", ""))]
			var text = "%s%s｜可触发%s" % [String(pos.get("title", "")), String(npc.get("name", pos.get("npc_id", ""))), ctx._official_diplomacy_permissions(String(pos.get("title", "")))]
			var row = UiKit.make_action_row(text, [], null, null, row_name)
			list_container.add_child(row)
			ctx._add_button(row, "角色", ctx._show_npc_card.bind(String(pos.get("npc_id", ""))))
			var diplomacy_button = ctx._add_button(row, "外交", ctx._show_npc_diplomacy_panel.bind(String(pos.get("npc_id", ""))))
			if String(pos.get("npc_id", "")) == "player_001":
				ctx._set_button_enabled(diplomacy_button, false, "不能与自己互动。")
			ctx._add_button(row, "申请管制", ctx._request_weapon_regulation_from_official.bind(String(kingdom_id), String(pos.get("npc_id", ""))))

static func _official_diplomacy_permissions(ctx, title):
	var t = String(title)
	if t.contains("国君") or t.contains("太尉"):
		return "宣战、停战、结盟、弃盟、攻城、村庄。"
	if t.contains("都尉") or t.contains("太守"):
		return "政策卡、运输、商、交易、家族转。"
	if t.contains("都尉") or t.contains("太尉"):
		return "宣战游说、停战军务、走私查缉、NPC。"
	return "联姻、贸易协定、拉拢挑拨、情报传递。"

static func _request_weapon_regulation_from_official(ctx, kingdom_id, npc_id):
	for item_id in World.state.items.keys():
		var item = World.state.items[item_id]
		if String(item.get("type", "")) == "weapon":
			item["regulated_by_kingdom"] = true
			item["regulation_scope"] = [String(kingdom_id)]
			World.state.items[item_id] = item
			ctx._show_notice("外交AI原型%s接受请求，将%s列入军需管制。" % [String(World.get_npc(npc_id).get("name", npc_id)), String(item.get("name", item_id))])
			ctx._show_officials_intel()
			return

static func _show_caravan_intel(ctx):
	ctx._clear_children(ctx.modal_body)
	ctx.modal_title.text = "情报｜商队"
	ctx._set_modal_restore(ctx._show_caravan_intel)
	var tabs = HBoxContainer.new()
	ctx.modal_body.add_child(tabs)
	ctx._add_intel_tabs(tabs)
	ctx._add_recent_records("近商队物流", World.state.flags.get("last_caravan_logistics_records", []))
	var transport_needs = World.state.flags.get("last_transport_needs", {})
	if not transport_needs.is_empty():
		var need_parts = []
		for village_id in transport_needs.keys():
			var village = World.get_location(String(village_id))
			var market = World.get_location(String(transport_needs[village_id].get("market_id", "")))
			need_parts.append("%s -> %s：需%d" % [String(village.get("name", village_id)), String(market.get("name", transport_needs[village_id].get("market_id", ""))), int(transport_needs[village_id].get("demand", 0))])
		ctx._add_label("上月运输需求：%s" % ".".join(need_parts))
	var search_input = LineEdit.new()
	search_input.placeholder_text = "搜索装备..."
	search_input.custom_minimum_size = Vector2(200, 0)
	ctx.modal_body.add_child(search_input)
	var list_container = VBoxContainer.new()
	list_container.add_theme_constant_override("separation", 4)
	ctx.modal_body.add_child(list_container)
	search_input.text_changed.connect(ctx._filter_list.bind(list_container, search_input))
	ctx._add_caravan_table_to({}, list_container)
	ctx._add_button(ctx.modal_body, "关闭", ctx._hide_modal)

static func _locate_caravan_from_intel(ctx, caravan_id):
	ctx.mode = "map"
	ctx.map_state.chase_caravan_id = caravan_id
	ctx.map_state.chase_npc_id = ""
	World.follow_map_position(ctx._raw_map_vector(World.get_caravan_position(caravan_id)))
	World.set_paused(false)
	if ctx.has_node("/root/AudioManager"):
		AudioManager.play("map_target_set")
	ctx._close_modal()
	ctx._show_notice("已定位商队，并开始向商队当前位置移动。")
