# 子控制器 — 从 family_controller.gd 拆分
# family_business_controller.gd — 业务操作
const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const ArtResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")

const FamilyTabsController = preload("res://scripts/ui/controllers/family_tabs_controller.gd")


static func save_heir_from_select(screen, family_id, heir_select):
	var ids = heir_select.get_meta("npc_ids")
	if ids.size() == 0:
		screen._show_notice("没有可指定的男性继承人。")
		return
	var index = heir_select.selected
	if index < 0 or index >= ids.size():
		index = 0
	World.set_family_heir(String(family_id), String(ids[index]))
	FamilyTabsController.fill_family_tab(screen, String(family_id), "成员")


static func set_heir_and_reopen(screen, family_id, npc_id):
	World.set_family_heir(String(family_id), String(npc_id))
	FamilyTabsController.fill_family_tab(screen, String(family_id), "成员")


static func add_family_warehouse_tab(screen, family):
	var warehouse = family.get("warehouse", {})
	var location = World.get_location(String(warehouse.get("location_id", "")))
	var storage = warehouse.get("storage", {})
	screen._add_label("家族仓库依托于家族住宅。\n仓库地点：%s\n仓储内容：%s" % [String(location.get("name", warehouse.get("location_id", "未知住宅"))), FormatUtils.format_goods_dict(storage)])


static func add_residence_npcs(screen, family):
	screen._add_label("住宅内角色")
	var found = false
	for loc_id in family.get("residences", []):
		var loc = World.get_location(String(loc_id))
		for npc in World.get_all_npcs().values():
			if String(npc.get("family_id", "")) != String(family.get("id", "")):
				continue
			if String(npc.get("location_id", "")) != String(loc_id):
				continue
			if String(npc.get("current_scene", "")) != "residence" and String(npc.get("current_scene", "")) != "home":
				continue
			found = true
			var row = UiKit.make_action_row(
				"%s｜%s｜所在住宅：%s" % [String(npc.get("name", npc.get("id", ""))), String(npc.get("role", "")), String(loc.get("name", loc_id))]
			)
			FamilyTabsController.add_npc_portrait_small(screen, row, npc)
			screen._add_button(row, "查看", screen._open_shell_page.bind(&"character", {"npc_id": String(npc.get("id", "")), "tab": 0}))
			screen.modal_body.add_child(row)
	if not found:
		screen._add_label("当前住宅内没有可显示的本家族NPC。")


static func add_family_industry_tab(screen, family_id, family):
	if String(family_id) == String(World.state.player_family_id):
		screen._add_label("个人盈亏分配在产业页调整，表示每月家族经营与产业分红后，分配给对应成员的比例。")
		var distribution = World.state.flags.get("family_member_distribution", {})
		var is_head = String(family.get("head_npc_id", "")) == "player_001"
		for member_id in family.get("members", []):
			var npc = World.get_npc(String(member_id))
			var row_dist = UiKit.make_action_row(
				"%s｜盈亏分配 %d%%" % [String(npc.get("name", member_id)), int(float(distribution.get(String(member_id), 0.0)) * 100.0)]
			)
			screen._add_button(row_dist, "+5%", screen._change_member_distribution_in_industry_tab.bind(family_id, String(member_id), 0.05))
			screen._add_button(row_dist, "-5%", screen._change_member_distribution_in_industry_tab.bind(family_id, String(member_id), -0.05))
			screen.modal_body.add_child(row_dist)
			## 资金流转滑条：在个人资金与家族资金之间转账
			var money_key = "player" if String(member_id) == "player_001" else String(member_id)
			var npc_personal = int(World.state.personal_money.get(money_key, 0))
			var family_money = int(family.get("resources", {}).get("money", 0))
			var slider_row = HBoxContainer.new()
			slider_row.add_theme_constant_override("separation", 6)
			screen.modal_body.add_child(slider_row)
			var personal_label = Label.new()
			personal_label.text = "个人资金: %d" % npc_personal
			personal_label.custom_minimum_size = Vector2(120, 0)
			slider_row.add_child(personal_label)
			var slider = HSlider.new()
			slider.min_value = -npc_personal
			slider.max_value = family_money
			slider.step = 10
			slider.value = 0
			slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			slider.set_meta("family_id", String(family_id))
			slider.set_meta("npc_id", String(member_id))
			slider.set_meta("money_key", money_key)
			slider.set_meta("personal_label", personal_label)
			slider.set_meta("family_money_label", null)  ## 占位，下面赋值
			if not is_head:
				slider.editable = false
				slider.modulate = Color(0.5, 0.5, 0.5, 1.0)
			slider_row.add_child(slider)
			var family_money_label = Label.new()
			family_money_label.text = "家族资金: %d" % family_money
			family_money_label.custom_minimum_size = Vector2(120, 0)
			slider_row.add_child(family_money_label)
			slider.set_meta("family_money_label", family_money_label)
			slider.connect("value_changed", screen._on_family_money_slider_changed.bind(slider))
			slider.connect("drag_ended", screen._on_family_money_slider_ended.bind(slider))
			slider.value_changed.connect(screen._play_slider_tick)
	var industries = family.get("industries", [])
	if industries.is_empty() and String(family_id) == String(World.state.player_family_id):
		industries = World.state.local_industries.keys()
	if industries.is_empty():
		screen._add_label("家族产业：无")
		return
	for industry_id in industries:
		var industry = World.state.local_industries.get(String(industry_id), {})
		if industry.is_empty():
			continue
		var loc = World.get_location(String(industry.get("location_id", "")))
		var share = int(industry.get("shares", {}).get(String(family_id), 0))
		var row = UiKit.make_action_row(
			"%s｜所在地 %s｜持股%d%%｜规模 %d｜预期 %d｜输入 %s｜输出 %s" % [String(industry.get("name", industry_id)), String(loc.get("name", industry.get("location_id", ""))), share, int(industry.get("scale", 0)), int(industry.get("expected_scale", 0)), FormatUtils.format_goods_dict(industry.get("input_goods", {})), FormatUtils.format_goods_dict(industry.get("output_goods", {}))]
		)
		screen._add_button(row, "详情", screen._show_industry_detail.bind(String(industry_id)))
		screen.modal_body.add_child(row)


static func change_member_distribution_in_industry_tab(screen, family_id, npc_id, delta):
	World.change_family_member_distribution(npc_id, delta)
	FamilyTabsController.fill_family_tab(screen, family_id, "产业")


static func add_family_rule_tab(screen, family_id, family):
	screen._add_label("族规如同政策卡，会影响家族内部秩序、分润、商队和宗族关系。")
	var cards = family.get("rule_cards", [])
	for card in cards:
		var mark = "Y" if bool(card.get("enabled", true)) else "X"
		var row = UiKit.make_action_row(
			"%s %s\n%s\n利：%s\n弊：%s" % [mark, String(card.get("name", "族规")), String(card.get("description", "")), String(card.get("benefit", "")), String(card.get("drawback", ""))]
		)
		screen._add_button(row, "切换", screen._toggle_family_rule.bind(String(family_id), String(card.get("id", ""))))
		screen.modal_body.add_child(row)


static func toggle_family_rule(screen, family_id, rule_id):
	var family = World.state.families.get(String(family_id), {})
	var cards = family.get("rule_cards", [])
	for card in cards:
		if String(card.get("id", "")) == String(rule_id):
			card["enabled"] = not bool(card.get("enabled", true))
			break
	family["rule_cards"] = cards
	World.state.families[String(family_id)] = family
	FamilyTabsController.fill_family_tab(screen, String(family_id), "族规")


static func add_family_diplomacy_tab(screen, family_id):
	var family = World.get_family(family_id)
	screen._add_label("家族外交机制：普通、盟好、世仇会影响联姻、贸易协定、拉拢转国、断盟、释怀、逼宫、让位和暗杀许可。世仇会解锁对对方家族NPC的暗杀类事件。")

	# 按王国分组收集其他家族
	var kingdom_families = {}
	for other_id in World.state.families.keys():
		if String(other_id) == String(family_id):
			continue
		var other = World.get_family(String(other_id))
		var k_id = String(other.get("kingdom_id", ""))
		if not kingdom_families.has(k_id):
			kingdom_families[k_id] = []
		kingdom_families[k_id].append(String(other_id))

	# 逐王国逐家族显示
	for k_id in kingdom_families.keys():
		var kingdom = World.get_kingdom(k_id)
		screen.modal_body.add_child(UiKit.make_section_header(String(kingdom.get("name", k_id))))

		for other_id in kingdom_families[k_id]:
			var other = World.get_family(other_id)
			var rel = World.get_family_diplomacy(String(family_id), other_id)
			var row = UiKit.make_action_row(
				"  %s｜%s｜关系值 %d" % [String(other.get("name", other_id)), String(rel.get("status", "普通")), int(rel.get("value", 0))]
			)
			screen._add_button(row, "联姻", family_diplomacy_action.bind(screen, family_id, other_id, "联姻"))
			screen._add_button(row, "贸易", family_diplomacy_action.bind(screen, family_id, other_id, "贸易协定"))
			screen._add_button(row, "断盟", family_diplomacy_action.bind(screen, family_id, other_id, "断盟"))
			screen._add_button(row, "世仇", family_diplomacy_action.bind(screen, family_id, other_id, "世仇"))
			screen._add_button(row, "释怀", family_diplomacy_action.bind(screen, family_id, other_id, "释怀"))
			screen._add_button(row, "拉拢", family_diplomacy_action.bind(screen, family_id, other_id, "拉拢"))
			screen._add_button(row, "分家", family_diplomacy_action.bind(screen, family_id, other_id, "分家"))
			screen._add_button(row, "认宗", family_diplomacy_action.bind(screen, family_id, other_id, "认宗"))
			screen._add_button(row, "查看", screen._show_family_info.bind(other_id))
			screen.modal_body.add_child(row)
	screen._add_label("外交AI接管点：每个按钮后续会把玩家话术、NPC可知情报、双方家族/王国信息交给外交AI判定。")


static func family_diplomacy_action(screen, a, b, action_name):
	World.apply_family_diplomacy_action(String(a), String(b), String(action_name))
	FamilyTabsController.fill_family_tab(screen, String(a), "外交")


## 资金流转滑条 - 拖动时实时更新标签预览
static func on_family_money_slider_changed(screen, value, slider):
	var npc_id = String(slider.get_meta("npc_id"))
	var money_key = String(slider.get_meta("money_key"))
	var family_id = String(slider.get_meta("family_id"))
	var family = World.get_family(family_id)
	var npc_personal = int(World.state.personal_money.get(money_key, 0))
	var family_money = int(family.get("resources", {}).get("money", 0))
	var transfer_amount = int(value)
	var preview_personal = npc_personal + transfer_amount
	var preview_family = family_money - transfer_amount
	var personal_label = slider.get_meta("personal_label")
	if is_instance_valid(personal_label):
		personal_label.text = "个人资金: %d" % preview_personal
	var family_money_label = slider.get_meta("family_money_label")
	if is_instance_valid(family_money_label):
		family_money_label.text = "家族资金: %d" % preview_family


## 资金流转滑条 - 拖动结束时执行实际资金转移
static func on_family_money_slider_ended(screen, value_changed, slider):
	if not value_changed:
		return
	var npc_id = String(slider.get_meta("npc_id"))
	var money_key = String(slider.get_meta("money_key"))
	var family_id = String(slider.get_meta("family_id"))
	var transfer_amount = int(slider.value)
	if transfer_amount == 0:
		return
	var family = World.get_family(family_id)
	var npc_personal = int(World.state.personal_money.get(money_key, 0))
	var family_money = int(family.get("resources", {}).get("money", 0))
	## 实际可转移金额（不超过个人和家族的持有量）
	var actual = transfer_amount
	if actual > 0:
		actual = min(actual, family_money)
	else:
		actual = max(actual, -npc_personal)
	if actual == 0:
		return
	## 执行转移
	World.state.personal_money[money_key] = npc_personal + actual
	var resources = family.get("resources", {})
	resources["money"] = family_money - actual
	family["resources"] = resources
	World.state.families[family_id] = family
	EventBus.world_state_changed.emit()
	screen._show_notice("已为 %s 转移 %d 金币（%s）。" % [
		FormatUtils.npc_display_name(npc_id),
		abs(actual),
		"家族→个人" if actual > 0 else "个人→家族"
	])
	## 刷新产业标签页以更新滑条范围和标签
	FamilyTabsController.fill_family_tab(screen, family_id, "产业")
