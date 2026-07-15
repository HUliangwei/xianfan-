# 子控制器 — 从 location_services_controller.gd 拆分
# 商队 + 招募士兵

const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const ArtResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")


# ── 商队 ──

static func _show_caravan_dialog(ctx, caravan_id):
	var caravan = World.get_caravans().get(caravan_id, {})
	if caravan.is_empty():
		return
	ctx._show_modal(String(caravan.get("name", "掠夺")))
	ctx._set_modal_restore(ctx._show_caravan_dialog.bind(caravan_id))
	var from_loc = World.get_location(String(caravan.get("from_location_id", "")))
	var to_loc = World.get_location(String(caravan.get("to_location_id", "")))
	var target_loc = World.get_location(String(caravan.get("target_location_id", "")))
	var family = World.get_family(String(caravan.get("family_id", "")))
	ctx._add_label("隶属家族%s\n出发地：%s\n目的地：%s\n当前位置%s\n商队资金%d\n规模%d｜护卫%d｜月耗金%d｜月耗粮%d｜遇敌%.1f%%\n背包%s" % [
		String(family.get("name", caravan.get("family_id", "未知"))),
		String(from_loc.get("name", caravan.get("from_location_id", ""))),
		String(to_loc.get("name", caravan.get("to_location_id", ""))),
		String(target_loc.get("name", caravan.get("target_location_id", ""))),
		int(caravan.get("money", 0)),
		int(caravan.get("capacity", 0)),
		int(caravan.get("guards", {}).get("soldier", 0)),
		int(caravan.get("wage_cost", 0)),
		int(caravan.get("food_cost", 0)),
		float(caravan.get("robbery_chance", 0.0)) * 100.0,
		ctx._format_goods_dict(caravan.get("inventory", {}))
	])
	for item_id in caravan.get("inventory", {}).keys():
		var item = World.get_item(String(item_id))
		var count = int(caravan.get("inventory", {})[item_id])
		var row = UiKit.make_action_row("%s | %d（基准价%d" % [String(item.get("name", item_id)), count, int(item.get("base_price", 1))])
		ctx.modal_body.add_child(row)
		var slider = HSlider.new()
		slider.min_value = 1
		slider.max_value = max(1, count)
		slider.value = 1
		slider.custom_minimum_size = Vector2(120, 0)
		row.add_child(slider)
		slider.value_changed.connect(ctx._play_slider_tick)
		ctx._add_button(row, "未知", ctx._buy_from_caravan.bind(caravan_id, String(item_id), slider))
	ctx._add_button(ctx.modal_body, "掠夺", ctx._rob_caravan.bind(caravan_id))
	ctx._add_button(ctx.modal_body, "关闭", ctx._hide_modal)

static func _buy_from_caravan(ctx, caravan_id, item_id, slider):
	World.buy_from_caravan(caravan_id, item_id, int(slider.value))
	ctx._play_ui_sound("ui_confirm_trade")
	ctx._show_caravan_dialog(caravan_id)

static func _rob_caravan(ctx, caravan_id):
	var guards = int(World.get_caravans().get(caravan_id, {}).get("guards", {}).get("soldier", 0))
	if int(World.state.player_soldiers) < guards:
		ctx._play_ui_sound("ui_error")
		ctx._show_notice("数独量不足，当前战斗按兵力判定，无法战胜商队护卫)")
		return
	World.rob_caravan(caravan_id)
	ctx._play_ui_sound("ui_confirm_trade")
	ctx._hide_modal()

# ── 商队表格 ──

static func _add_caravan_table(ctx, filter):
	ctx._add_caravan_table_to(filter, ctx.modal_body)

static func _add_caravan_table_to(ctx, filter, parent):
	var header = Label.new()
	var title = "商队情报"
	if String(filter.get("treasury_scope", "family")) == "kingdom":
		title = "休息"
	header.text = "%s｜所属｜出发地｜目的地｜计划货物｜路程｜预计日程｜所在地/状态｜运载货物 % title"
	header.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(header)
	for caravan_id in World.get_caravans().keys():
		var caravan = World.get_caravans()[caravan_id]
		if filter.has("family_id") and String(caravan.get("family_id", "")) != String(filter.get("family_id", "")):
			continue
		if filter.has("kingdom_id") and String(caravan.get("kingdom_id", "")) != String(filter.get("kingdom_id", "")):
			continue
		if filter.has("treasury_scope") and String(caravan.get("treasury_scope", "family")) != String(filter.get("treasury_scope", "")):
			continue
		ctx._add_caravan_row_to(String(caravan_id), caravan, parent)

static func _add_caravan_row(ctx, caravan_id, caravan):
	ctx._add_caravan_row_to(caravan_id, caravan, ctx.modal_body)

static func _add_caravan_row_to(ctx, caravan_id, caravan, parent):
	var from_id = String(caravan.get("from_location_id", ""))
	var to_id = String(caravan.get("to_location_id", ""))
	var item_id = String(caravan.get("planned_item_id", ""))
	var from_loc = World.get_location(from_id)
	var to_loc = World.get_location(to_id)
	var item = World.get_item(item_id)
	var owner = World.get_family(String(caravan.get("family_id", "")))
	if String(caravan.get("treasury_scope", "family")) == "kingdom":
		owner = World.get_kingdom(String(caravan.get("kingdom_id", "")))
	var current_loc = World.get_location(String(caravan.get("current_location_id", caravan.get("target_location_id", ""))))
	var target_loc = World.get_location(String(caravan.get("target_location_id", "")))
	var row = UiKit.make_action_row(
		"%s｜%s｜%s｜%s｜%d｜%d天｜%s/前往%s｜%s" % [
			String(caravan.get("name", caravan_id)),
			String(owner.get("name", caravan.get("family_id", caravan.get("kingdom_id", "")))),
			String(from_loc.get("name", from_id)),
			String(to_loc.get("name", to_id)),
			String(item.get("name", item_id if item_id != "" else "")),
			int(caravan.get("route_distance", 0)),
			int(caravan.get("route_days_estimate", 1)),
			String(current_loc.get("name", caravan.get("current_location_id", ""))),
			String(target_loc.get("name", caravan.get("target_location_id", ""))),
			ctx._format_goods_dict(caravan.get("inventory", {}))
		], [], null, null, String(caravan.get("name", caravan_id)))
	parent.add_child(row)
	ctx._add_button(row, "查看", ctx._show_caravan_dialog.bind(caravan_id))
	ctx._add_button(row, "追踪", ctx._locate_caravan_from_intel.bind(caravan_id))

# ── 招募士兵 ──

static func _show_soldier_recruit_screen(ctx):
	ctx._show_modal("招募士兵")
	ctx._set_modal_restore(ctx._show_soldier_recruit_screen)
	var location = World.get_current_location()
	var location_name = String(location.get("name", "村庄"))
	var households = int(location.get("households", 0))
	var player_money = World.get_market_player_total_money()
	ctx._add_label("地点%s｜可用户数：%d｜个人资金：%d金币\n\n点击兵种展开详情，拖动滑条选择招募数量。" % [location_name, households, player_money])

	var soldier_types = [
		{"id": "villager", "name": "村民", "cost": 18, "desc": "基础兵种，战力较低但数量可快速补充。"},
		{"id": "militia", "name": "民兵", "cost": 30, "desc": "经过训练的民兵，战力适中"},
		{"id": "infantry", "name": "步兵", "cost": 50, "desc": "正规步兵，装备精良。"},
	]

	for st in soldier_types:
		var panel = PanelContainer.new()
		ctx.modal_body.add_child(panel)
		var vbox = VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 4)
		var margin = MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 8)
		margin.add_theme_constant_override("margin_top", 6)
		margin.add_theme_constant_override("margin_right", 8)
		margin.add_theme_constant_override("margin_bottom", 6)
		margin.add_child(vbox)
		panel.add_child(margin)

		# 兵种名称和描述
		var header = HBoxContainer.new()
		header.add_theme_constant_override("separation", 8)
		vbox.add_child(header)
		var name_label = Label.new()
		name_label.text = "%s（%d金币/名）" % [String(st.get("name", "")), int(st.get("cost", 0))]
		name_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		name_label.add_theme_font_size_override("font_size", 14)
		header.add_child(name_label)
		var desc_label = Label.new()
		desc_label.text = String(st.get("desc", ""))
		desc_label.add_theme_color_override("font_color", Color(0.6, 0.55, 0.45, 1))
		desc_label.add_theme_font_size_override("font_size", 11)
		vbox.add_child(desc_label)

		# 滑条
		var slider_row = HBoxContainer.new()
		slider_row.add_theme_constant_override("separation", 8)
		vbox.add_child(slider_row)
		var count_label = Label.new()
		count_label.text = "数量："
		count_label.custom_minimum_size = Vector2(70, 0)
		slider_row.add_child(count_label)
		var slider = HSlider.new()
		slider.min_value = 0
		slider.max_value = max(1, min(households, player_money / max(1, int(st.get("cost", 1)))))
		slider.step = 1
		slider.value = 0
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slider_row.add_child(slider)
		var recruit_btn = Button.new()
		recruit_btn.text = "存档"
		recruit_btn.custom_minimum_size = Vector2(60, 0)
		slider_row.add_child(recruit_btn)

		# 滑条值变化更新标签
		slider.value_changed.connect(func(val):
			count_label.text = "数量：%d" % int(val)
		)
		# 存档按钮
		recruit_btn.pressed.connect(func():
			var count = int(slider.value)
			if count <= 0:
				ctx._show_notice("请先选择招募数量")
				return
			ctx._do_recruit_soldiers(String(st.get("id", "villager")), count, int(st.get("cost", 18)))
		)

	ctx._add_button(ctx.modal_body, "关闭", ctx._hide_modal)

static func _do_recruit_soldiers(ctx, soldier_type: String, count: int, cost_per_unit: int):
	var total_cost = count * cost_per_unit
	if World.get_market_player_total_money() < total_cost:
		ctx._show_notice("资金不足，需%d金币。" % total_cost)
		return
	var location = World.get_current_location()
	var households_cost = count
	if int(location.get("households", 0)) < households_cost:
		ctx._show_notice("村庄户数不足，无法招募%d名士兵。" % count)
		return
	World.spend_market_player_money(total_cost)
	location["households"] = max(0, int(location.get("households", 0)) - households_cost)
	location["market_gold"] = int(location.get("market_gold", 0)) + total_cost
	World.state.locations[String(location.get("id", World.state.current_location_id))] = location
	World.state.player_soldier_units.append(World._make_soldier_unit(soldier_type, count))
	World._sync_legacy_soldier_count()
	EventBus.world_state_changed.emit()
	ctx._show_notice("已招募%d%s，花费%d金币。" % [count, soldier_type, total_cost])
	ctx._show_soldier_recruit_screen()
