# 子控制器 — 从 kingdom_controller.gd 拆分
# kingdom_business_controller.gd — 业务操作
const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const ArtResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")

const KingdomTabsController = preload("res://scripts/ui/controllers/kingdom_tabs_controller.gd")


static func change_position_salary(screen, kingdom_id, index, delta):
	World.change_kingdom_position_salary(String(kingdom_id), int(index), int(delta))
	KingdomTabsController.fill_kingdom_tab(screen, String(kingdom_id), "职位")


static func add_kingdom_tax_tab(screen, kingdom_id, kingdom):
	var economy = kingdom.get("economy", {})
	var res = kingdom.get("resources", {})
	var is_king = World.is_player_king_of(String(kingdom_id))
	var households = 0
	var market_gold = 0
	var village_grain = 0
	for location in World.state.locations.values():
		if String(location.get("kingdom_id", "")) != String(kingdom_id):
			continue
		households += int(location.get("households", 0))
		market_gold += int(location.get("market_gold", 0))
		if String(location.get("type", "")) == "village":
			village_grain += int(location.get("grain", 0))
	var family_money = 0
	for family in World.state.families.values():
		if String(family.get("kingdom_id", "")) == String(kingdom_id):
			family_money += int(family.get("resources", {}).get("money", 0))
	var head_tax = int(economy.get("head_tax", 1))
	var land_tax = float(economy.get("land_tax_rate", 0.04))
	var family_tax = float(economy.get("family_tax_rate", 0.03))
	var grain_tax = float(economy.get("grain_tax_rate", 0.05))
	var identity_text = "非国王，可申请/捐献"
	if is_king:
		identity_text = "国王，可直接调整"
	screen._add_label("王国税收\n王国金库：%d｜个人资金：%d｜身份：%s\n人头税：户口%d × %d = %d\n土地税：市集金币%d × %.1f%% ≈ %d\n家族税：家族金库%d × %.1f%% ≈ %d\n粮税：村庄粮食%d × %.1f%% ≈ %d" % [
	int(res.get("treasury", res.get("money", 0))),
	World.get_player_carried_money(),
	identity_text,
	households,
	head_tax,
	households * head_tax,
	market_gold,
	land_tax * 100.0,
	int(market_gold * land_tax),
	family_money,
	family_tax * 100.0,
	int(family_money * family_tax),
	village_grain,
	grain_tax * 100.0,
	int(village_grain * grain_tax)
	])
	add_tax_adjust_row(screen, "人头税", "head_tax", head_tax, 1, kingdom_id, is_king)
	add_tax_adjust_row(screen, "土地税", "land_tax_rate", int(land_tax * 100.0), 0.01, kingdom_id, is_king)
	add_tax_adjust_row(screen, "家族税", "family_tax_rate", int(family_tax * 100.0), 0.01, kingdom_id, is_king)
	add_tax_adjust_row(screen, "粮税", "grain_tax_rate", int(grain_tax * 100.0), 0.01, kingdom_id, is_king)
	add_kingdom_money_transfer_controls(screen, kingdom_id, is_king)


static func add_tax_adjust_row(screen, title, key, display_value, step, kingdom_id, is_king):
	var row = UiKit.make_action_row("%s：%s" % [title, str(display_value)])
	screen.modal_body.add_child(row)
	if is_king:
		var slider = HSlider.new()
		slider.min_value = 0
		if String(key) == "head_tax":
			slider.max_value = 20
			slider.step = 1
		else:
			slider.max_value = 50
			slider.step = 1
		slider.value = float(display_value)
		slider.custom_minimum_size = Vector2(160, 0)
		row.add_child(slider)
		slider.drag_ended.connect(tax_slider_drag_ended.bind(screen, String(kingdom_id), String(key), slider))
		slider.value_changed.connect(screen._play_slider_tick)
		screen._add_button(row, "+", change_kingdom_tax_and_reopen.bind(screen, String(kingdom_id), String(key), step))
		screen._add_button(row, "-", change_kingdom_tax_and_reopen.bind(screen, String(kingdom_id), String(key), -step))


static func tax_slider_drag_ended(screen, value_changed, kingdom_id, key, slider):
	if not bool(value_changed):
		return
	var kingdom = World.get_kingdom(String(kingdom_id))
	var economy = kingdom.get("economy", {})
	if String(key) == "head_tax":
		var current = int(economy.get(key, 1))
		World.change_kingdom_tax(String(kingdom_id), String(key), int(slider.value) - current)
	else:
		var current_rate = float(economy.get(key, 0.0))
		World.change_kingdom_tax(String(kingdom_id), String(key), float(slider.value) / 100.0 - current_rate)
	KingdomTabsController.fill_kingdom_tab(screen, String(kingdom_id), "税收")


static func change_kingdom_tax_and_reopen(screen, kingdom_id, key, delta):
	World.change_kingdom_tax(String(kingdom_id), String(key), delta)
	KingdomTabsController.fill_kingdom_tab(screen, String(kingdom_id), "税收")


static func add_kingdom_money_transfer_controls(screen, kingdom_id, is_king):
	var kingdom = World.get_kingdom(String(kingdom_id))
	var res = kingdom.get("resources", {})
	var kingdom_treasury = int(res.get("treasury", 0))
	var player_personal = int(World.state.personal_money.get("player", 0))
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	screen.modal_body.add_child(row)
	var personal_label = Label.new()
	personal_label.text = "个人资金: %d" % player_personal
	personal_label.custom_minimum_size = Vector2(120, 0)
	row.add_child(personal_label)
	var slider = HSlider.new()
	slider.min_value = -player_personal
	slider.max_value = max(0, kingdom_treasury)
	slider.step = 10
	slider.value = 0
	slider.custom_minimum_size = Vector2(200, 0)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.set_meta("kingdom_id", String(kingdom_id))
	slider.set_meta("personal_label", personal_label)
	slider.set_meta("kingdom_label", null)
	if not is_king:
		slider.editable = false
		slider.modulate = Color(0.5, 0.5, 0.5)
	row.add_child(slider)
	var kingdom_label = Label.new()
	kingdom_label.text = "王国资金: %d" % kingdom_treasury
	kingdom_label.custom_minimum_size = Vector2(120, 0)
	row.add_child(kingdom_label)
	slider.set_meta("kingdom_label", kingdom_label)
	slider.value_changed.connect(screen._on_kingdom_money_slider_changed.bind(slider))
	slider.drag_ended.connect(screen._on_kingdom_money_slider_ended.bind(slider))
	slider.value_changed.connect(screen._play_slider_tick)


static func on_kingdom_money_slider_changed(value, slider):
	var kingdom_id = String(slider.get_meta("kingdom_id"))
	var kingdom = World.get_kingdom(kingdom_id)
	var kingdom_treasury = int(kingdom.get("resources", {}).get("treasury", 0))
	var player_personal = int(World.state.personal_money.get("player", 0))
	var transfer = round(value)
	var preview_personal = player_personal + transfer
	var preview_kingdom = kingdom_treasury - transfer
	var personal_label = slider.get_meta("personal_label")
	if is_instance_valid(personal_label):
		personal_label.text = "个人资金: %d" % preview_personal
	var kingdom_label = slider.get_meta("kingdom_label")
	if is_instance_valid(kingdom_label):
		kingdom_label.text = "王国资金: %d" % preview_kingdom


static func on_kingdom_money_slider_ended(screen, value_changed, slider):
	if not value_changed:
		return
	var kingdom_id = String(slider.get_meta("kingdom_id"))
	var transfer = round(slider.value)
	if transfer == 0:
		return
	World.transfer_player_kingdom_money(kingdom_id, int(transfer))
	KingdomTabsController.fill_kingdom_tab(screen, String(kingdom_id), "税收")


static func add_kingdom_raw_materials(screen, kingdom_id):
	var totals = {}
	var origins = {}
	for location in World.state.locations.values():
		if String(location.get("kingdom_id", "")) != String(kingdom_id):
			continue
		for item_id in location.get("market_goods", {}).keys():
			var item = World.get_item(String(item_id))
			if not bool(item.get("raw_material", false)):
				continue
			totals[String(item_id)] = int(totals.get(String(item_id), 0)) + int(location.get("market_goods", {})[item_id])
			var list = origins.get(String(item_id), [])
			list.append(String(location.get("name", location.get("id", ""))))
			origins[String(item_id)] = list
	if totals.is_empty():
		screen._add_label("王国领地内暂无原材料记录。")
		return
	screen._add_label("王国领地原材料（显示默认单价，不显示具体市场价）")
	for item_id in totals.keys():
		var item = World.get_item(String(item_id))
		screen._add_label("%s｜数量%d｜默认单价%d｜产地：%s" % [String(item.get("name", item_id)), int(totals[item_id]), int(item.get("base_price", 0)), "、".join(origins.get(String(item_id), []))])


static func add_kingdom_internal_affairs(screen, kingdom_id, kingdom):
	var res = kingdom.get("resources", {})
	var economy = kingdom.get("economy", {})
	var politics = kingdom.get("politics", {})
	var town_count = 0
	var village_count = 0
	var households = 0
	var grain = 0
	var garrison = 0
	for location in World.state.locations.values():
		if String(location.get("kingdom_id", "")) != String(kingdom_id):
			continue
		if String(location.get("type", "")) == "town":
			town_count += 1
		elif String(location.get("type", "")) == "village":
			village_count += 1
		households += int(location.get("households", 0))
		grain += int(location.get("grain", 0))
		garrison += World.get_location_garrison_total(String(location.get("id", "")))
	var expected_tax = int(round(float(households) * float(economy.get("tax_rate", 0.0))))
	screen._add_label("内政概览\n城镇 %d｜村庄 %d｜户口 %d｜地方粮食 %d｜地方驻军 %d\n王国金库 %d｜王国粮仓 %d｜王国军队 %d\n税率 %d%%，预计基础税收 %d\n稳定 %d｜治安 %d\n内政方针：%s" % [
		town_count,
		village_count,
		households,
		grain,
		garrison,
		int(res.get("treasury", 0)),
		int(res.get("grain", 0)),
		int(res.get("troops", 0)),
		int(float(economy.get("tax_rate", 0.0)) * 100.0),
		expected_tax,
		int(politics.get("stability", 0)),
		int(politics.get("public_order", 0)),
		String(economy.get("trade_policy", "未记录"))
	])
	screen._add_label("政策卡")
	for card in kingdom.get("policy_cards", []):
		var mark = "Y" if bool(card.get("enabled", true)) else "X"
		var row = UiKit.make_action_row("%s %s\n%s\n利：%s\n弊：%s\n市场修正：%s" % [mark, String(card.get("name", "政策")), String(card.get("description", "")), String(card.get("benefit", "")), String(card.get("drawback", "")), FormatUtils.format_policy_effects(card)])
		screen.modal_body.add_child(row)
		screen._add_button(row, "切换", toggle_policy_card.bind(screen, String(kingdom_id), String(card.get("id", ""))))
	screen._add_button(screen.modal_body, "提出政策卡", show_policy_proposal_dialog.bind(screen, String(kingdom_id)))
	screen._add_label("内政系统已接入政策卡显示和市场默认价修正。后续战争系统完成后，军备类政策会继续接入士兵攻击、防御和补给。")


static func toggle_policy_card(screen, kingdom_id, policy_id):
	var kingdom = World.state.kingdoms.get(kingdom_id, {})
	var cards = kingdom.get("policy_cards", [])
	for card in cards:
		if String(card.get("id", "")) == policy_id:
			card["enabled"] = not bool(card.get("enabled", true))
			break
	kingdom["policy_cards"] = cards
	World.state.kingdoms[kingdom_id] = kingdom
	KingdomTabsController.fill_kingdom_tab(screen, kingdom_id, "内政")


static func show_policy_proposal_dialog(screen, kingdom_id):
	screen._show_modal("提出政策卡")
	screen._set_modal_restore(screen._fill_kingdom_tab.bind(kingdom_id, "内政"))
	screen._add_label("向国王或宰相提出政策构想。当前先用本地平衡器生成政策卡；接入 AI 对话后，可把这段描述交给国王/宰相 NPC AI 决定具体效果。")
	var input = TextEdit.new()
	input.custom_minimum_size = Vector2(0, 120)
	input.placeholder_text = "例如：希望降低粮价、鼓励商队、加强军备、扶持仙门……"
	screen.modal_body.add_child(input)
	screen._add_button(screen.modal_body, "提交并生成平衡政策卡", create_balanced_policy_from_text.bind(screen, kingdom_id, input))
	screen._add_button(screen.modal_body, "返回内政", screen._fill_kingdom_tab.bind(kingdom_id, "内政"))


static func create_balanced_policy_from_text(screen, kingdom_id, input):
	var text = input.text.strip_edges()
	if text == "":
		text = "均衡新政"
	var focus_type = "trade_good"
	var positive = -6
	var negative_type = "rare_good"
	var negative = 6
	if text.contains("粮") or text.contains("农"):
		focus_type = "food"
		negative_type = "trade_good"
	elif text.contains("军") or text.contains("兵") or text.contains("战"):
		focus_type = "weapon"
		negative_type = "food"
		positive = -4
		negative = 7
	elif text.contains("仙") or text.contains("灵"):
		focus_type = "medicine"
		negative_type = "rare_good"
	elif text.contains("商") or text.contains("市"):
		focus_type = "trade_good"
		negative_type = "food"
	var kingdom = World.state.kingdoms.get(kingdom_id, {})
	var cards = kingdom.get("policy_cards", [])
	var card_id = "%s_policy_custom_%d" % [kingdom_id, cards.size() + 1]
	cards.append({
		"id": card_id,
		"name": "新政：%s" % text.substr(0, min(8, text.length())),
		"description": "由玩家提出的政策构想：%s。系统按有利有弊原则生成市场修正。" % text,
		"enabled": true,
		"benefit": "%s类默认价 %d%%，便于该类商品流通。" % [focus_type, positive],
		"drawback": "%s类默认价 +%d%%，形成配套成本。" % [negative_type, negative],
		"effects": [
			{"type": "base_price_percent", "item_types": [focus_type], "percent": positive},
			{"type": "base_price_percent", "item_types": [negative_type], "percent": negative}
		]
	})
	kingdom["policy_cards"] = cards
	World.state.kingdoms[kingdom_id] = kingdom
	KingdomTabsController.fill_kingdom_tab(screen, kingdom_id, "内政")


static func add_kingdom_diplomacy(screen, kingdom_id, kingdom):
	var politics = kingdom.get("politics", {})
	screen._add_label("外交概览\n当前目标：%s\n军事压力：%d\n外交AI：负责宣战、停战、结盟、弃盟、禁运、走私、资产交易和高官谈判判定。王国关系变化会按比例影响两国所属家族关系。" % [String(politics.get("current_goal", "未记录")), int(politics.get("military_pressure", 0))])
	screen._add_recent_records("近期外交事件", World.state.flags.get("diplomacy_events", []))
	for other_id in World.state.kingdoms.keys():
		if String(other_id) == String(kingdom_id):
			continue
		var other = World.get_kingdom(String(other_id))
		var relation = World.get_kingdom_diplomacy(String(kingdom_id), String(other_id))
		var row = UiKit.make_action_row("%s｜%s｜关系值 %d｜禁运：%s｜对方军力 %d｜对方目标：%s" % [String(other.get("name", other_id)), String(relation.get("status", "和平")), int(relation.get("value", 0)), "、".join(relation.get("embargo_goods", [])), int(other.get("resources", {}).get("troops", 0)), String(other.get("politics", {}).get("current_goal", "未记录"))])
		screen.modal_body.add_child(row)
		for action in ["宣战", "停战", "结盟", "弃盟", "附属", "释放", "禁运", "走私", "交易"]:
			screen._add_button(row, action, kingdom_diplomacy_action.bind(screen, String(kingdom_id), String(other_id), action))
		screen._add_button(row, "打开", screen._fill_kingdom_tab.bind(String(other_id), "信息"))
	screen._add_label("交易类型预留：蓝图分享、家族转让、村庄转让、城镇转让、NPC转让、金币转让。正式事件会由外交AI读取双方情报和高官态度决定是否接受。")


static func kingdom_diplomacy_action(screen, a, b, action_name):
	World.apply_kingdom_diplomacy_action(String(a), String(b), String(action_name), "grain")
	KingdomTabsController.fill_kingdom_tab(screen, String(a), "外交")
