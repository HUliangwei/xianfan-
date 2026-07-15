class_name KingdomOfficialCommerceController
extends RefCounted

## 王国官商界面
static func render(page: Control) -> void:
	var kingdom: Dictionary = World.get_kingdom(page._current_kingdom_id)
	if kingdom.is_empty():
		page._add_desc_label("未找到王国数据。")
		return

	var is_king: bool = World.is_player_king_of(page._current_kingdom_id)
	var k_id: String = String(page._current_kingdom_id)
	var treasury: int = int(kingdom.get("treasury", 0))
	var capital_loc_id: String = String(kingdom.get("capital_location_id", ""))
	var capital_loc: Dictionary = World.get_location(capital_loc_id)
	var capital_name: String = String(capital_loc.get("name", "未知首都"))

	# 标题区
	var treasury_entry = page._create_entry()
	treasury_entry.set_header_text("王国金库：%d金币" % treasury, 15, Color(0.82, 0.604, 0.294, 1))
	treasury_entry.set_expandable(false)
	page.content_container.add_child(treasury_entry)

	page._add_desc_label("官商从首都（%s）出发。NPC王国自动委托，玩家国王可手动调整。" % capital_name)

	# 收集所有城镇列表
	var all_towns = []
	for loc in World.state.locations.values():
		if String(loc.get("type", "")) == "town":
			all_towns.append(loc)

	# 收集所有物品列表
	var all_items = []
	if World.state.items is Dictionary:
		for item_id in World.state.items:
			all_items.append(World.state.items[item_id])

	var kingdom_caravans = World.get_kingdom_caravans(k_id)

	for caravan in kingdom_caravans:
		_render_caravan_entry(page, caravan, all_towns, all_items, capital_name, capital_loc_id, treasury, is_king)

	if kingdom_caravans.is_empty():
		page._add_desc_label("该王国暂无官商商队。")

	# 创建官商按钮（最多3支）
	if kingdom_caravans.size() < 3:
		var create_btn = page._make_button("创建官商")
		create_btn.pressed.connect(func():
			_create_kingdom_caravan(page, k_id)
		)
		page.content_container.add_child(create_btn)


## 渲染单个官商条目
static func _render_caravan_entry(page: Control, caravan: Dictionary, all_towns: Array, all_items: Array, capital_name: String, capital_loc_id: String, treasury: int, is_king: bool) -> void:
	var c_entry = page._create_entry()
	var caravan_id: String = String(caravan.get("id", ""))
	var caravan_name: String = String(caravan.get("name", "官商"))
	var c_mode: String = String(caravan.get("mode", "travel"))

	var rp: Dictionary = caravan.get("route_plan", {})
	var tp: Dictionary = caravan.get("trade_plan", {})
	var fp: Dictionary = caravan.get("fund_plan", {})
	var gp: Dictionary = caravan.get("guard_plan", {})

	var origin_id: String = String(rp.get("origin_location_id", String(caravan.get("from_location_id", ""))))
	var dest_id: String = String(rp.get("destination_location_id", String(caravan.get("to_location_id", ""))))
	var goods: Array = tp.get("goods", [])
	var carried_money: int = int(fp.get("carried_money", 0))
	var reserve_food: int = int(fp.get("reserve_food", 0))
	var soldiers: Dictionary = gp.get("soldiers", {})
	var total_guard: int = 0
	for stype in soldiers:
		total_guard = total_guard + int(soldiers[stype])

	var dest_loc: Dictionary = World.get_location(dest_id)
	var dest_name: String = String(dest_loc.get("name", "未选择"))
	if dest_id == "" or dest_id == "0":
		dest_name = "未选择"
	var mode_text: String = "行商" if c_mode == "travel" else "待命"

	# Header
	var header_text: String = "%s │%s %s→%s 商品%d %d金 粮%d 护卫%d" % [
		caravan_name, mode_text, capital_name.substr(0, 2), dest_name.substr(0, 2),
		goods.size(), carried_money, reserve_food, total_guard
	]
	var header_label = Label.new()
	header_label.text = header_text
	header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	header_label.add_theme_font_size_override("font_size", 14)
	c_entry.set_header([header_label])

	# a. 自动委托开关
	var auto_row = _make_labeled_row("自动委托：")
	var auto_cb = CheckBox.new()
	auto_cb.button_pressed = bool(caravan.get("auto_delegate", true))
	auto_cb.disabled = not is_king
	var cid1: String = caravan_id
	auto_cb.toggled.connect(func(toggled: bool):
		page._play_ui_sound("ui_click")
		if World.state.caravans.has(cid1):
			World.state.caravans[cid1]["auto_delegate"] = toggled
	)
	auto_row.add_child(auto_cb)
	c_entry.add_detail(auto_row)

	# b. 状态下拉
	var mode_row = _make_labeled_row("状态：")
	var mode_btn = OptionButton.new()
	mode_btn.add_item("行商")
	mode_btn.add_item("待命")
	mode_btn.selected = 0 if c_mode == "travel" else 1
	var cid2: String = caravan_id
	mode_btn.item_selected.connect(func(index: int):
		page._play_ui_sound("ui_click")
		if World.state.caravans.has(cid2):
			World.state.caravans[cid2]["mode"] = "travel" if index == 0 else "standby"
		page.refresh()
	)
	mode_row.add_child(mode_btn)
	if not is_king:
		mode_btn.disabled = true
	c_entry.add_detail(mode_row)

	# c. 出发地（只读）
	var origin_row = _make_labeled_row("出发地：")
	var origin_lbl = Label.new()
	origin_lbl.text = "%s（首都）" % capital_name
	origin_lbl.add_theme_color_override("font_color", Color("c8b896"))
	origin_lbl.add_theme_font_size_override("font_size", 13)
	origin_row.add_child(origin_lbl)
	c_entry.add_detail(origin_row)

	# d. 目的地下拉
	var dest_row = _make_labeled_row("目的地：")
	var dest_dropdown = OptionButton.new()
	var dest_sel_idx = 0
	for i in range(all_towns.size()):
		var t: Dictionary = all_towns[i]
		dest_dropdown.add_item(String(t.get("name", "")))
		if String(t.get("id", "")) == dest_id:
			dest_sel_idx = i
	dest_dropdown.add_item("未选择")
	if dest_id == "" or dest_id == "0":
		dest_sel_idx = all_towns.size()
	dest_dropdown.selected = dest_sel_idx
	var cid3: String = caravan_id
	var cap_towns: Array = all_towns.duplicate()
	dest_dropdown.item_selected.connect(func(index: int):
		page._play_ui_sound("ui_click")
		if index < cap_towns.size():
			var sel_t: Dictionary = cap_towns[index]
			if World.state.caravans.has(cid3):
				CaravanService.set_destination(World.state, cid3, String(sel_t.get("id", "")))
			page.refresh()
	)
	dest_row.add_child(dest_dropdown)
	if not is_king:
		dest_dropdown.disabled = true
	c_entry.add_detail(dest_row)

	# e. 商品一（物品下拉 + 行为下拉）
	var g0 = {"item_id": "", "action": "sell_at_destination"}
	if goods.size() > 0:
		g0 = goods[0] if goods[0] is Dictionary else {"item_id": String(goods[0]), "action": "sell_at_destination"}
	var goods1_row = _build_goods_slot(page, caravan_id, 0, "商品一", g0, all_items, is_king)
	c_entry.add_detail(goods1_row)

	# f. 商品二
	var g1 = {"item_id": "", "action": "sell_at_destination"}
	if goods.size() > 1:
		g1 = goods[1] if goods[1] is Dictionary else {"item_id": String(goods[1]), "action": "sell_at_destination"}
	var goods2_row = _build_goods_slot(page, caravan_id, 1, "商品二", g1, all_items, is_king)
	c_entry.add_detail(goods2_row)

	# g. 携带金币滑条
	var gold_row = _make_labeled_row("携带金币：")
	var gold_slider = HSlider.new()
	var available_money: int = CaravanSupplyService.get_available_money(World.state, caravan_id)
	gold_slider.min_value = 0
	gold_slider.max_value = float(max(1, available_money))
	gold_slider.step = 10
	gold_slider.value = float(carried_money)
	gold_slider.custom_minimum_size = Vector2(120, 0)
	gold_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var gold_val = Label.new()
	gold_val.text = "%d" % carried_money
	gold_val.custom_minimum_size = Vector2(60, 0)
	gold_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	gold_val.add_theme_color_override("font_color", Color("c8b896"))
	gold_val.add_theme_font_size_override("font_size", 13)
	gold_slider.value_changed.connect(func(v: float):
		gold_val.text = "%d" % int(v)
	)
	var cid5: String = caravan_id
	var cid_food: int = reserve_food
	gold_slider.drag_ended.connect(func(changed: bool):
		if not changed:
			return
		CaravanPlanService.set_fund(World.state, cid5, int(gold_slider.value), cid_food)
	)
	gold_row.add_child(gold_slider)
	gold_row.add_child(gold_val)
	if not is_king:
		gold_slider.editable = false
	c_entry.add_detail(gold_row)

	# h. 调整护卫按钮（不再用滑条）
	var guard_row = _make_labeled_row("护卫：")
	var guard_text = Label.new()
	guard_text.text = "%d人" % total_guard
	guard_text.add_theme_color_override("font_color", Color("c8b896"))
	guard_text.add_theme_font_size_override("font_size", 13)
	guard_row.add_child(guard_text)
	if is_king:
		var guard_btn = page._make_button("调整护卫")
		guard_btn.pressed.connect(func():
			page.emit_signal("action_requested", &"caravan_guard", {"caravan_id": caravan_id})
		)
		guard_row.add_child(guard_btn)
	c_entry.add_detail(guard_row)

	# i. 保存方案
	var save_row = HBoxContainer.new()
	save_row.alignment = BoxContainer.ALIGNMENT_END
	var save_btn = page._make_button("保存方案")
	var cid6: String = caravan_id
	save_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		EventBus.world_state_changed.emit()
		page._show_notice("方案已保存。")
		page.refresh()
	)
	save_row.add_child(save_btn)
	if not is_king:
		save_btn.disabled = true
	c_entry.add_detail(save_row)

	page.content_container.add_child(c_entry)


## 构建商品槽位（物品下拉 + 行为下拉）
static func _build_goods_slot(page: Control, caravan_id: String, slot: int, slot_name: String, current: Dictionary, all_items: Array, is_king: bool) -> HBoxContainer:
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)

	var label = Label.new()
	label.text = slot_name + "："
	label.add_theme_color_override("font_color", Color("c8b896"))
	label.add_theme_font_size_override("font_size", 13)
	row.add_child(label)

	# 物品下拉
	var item_btn = OptionButton.new()
	var cur_item_id: String = String(current.get("item_id", ""))
	var sel_idx = 0
	for i in range(all_items.size()):
		var item: Dictionary = all_items[i]
		item_btn.add_item(String(item.get("name", "")))
		if String(item.get("id", "")) == cur_item_id:
			sel_idx = i
	item_btn.add_item("无")
	if cur_item_id == "" or cur_item_id == "0":
		sel_idx = all_items.size()
	item_btn.selected = sel_idx

	# 行为下拉
	var action_btn = OptionButton.new()
	action_btn.add_item("售出")
	action_btn.add_item("收购")
	var cur_action: String = String(current.get("action", "sell_at_destination"))
	if cur_action == "buy_at_destination":
		action_btn.selected = 1
	else:
		action_btn.selected = 0

	var cid: String = caravan_id
	var cap_items: Array = all_items.duplicate()
	var cap_slot: int = slot

	# 连接信号：任一下拉改变都保存
	var save_func = func():
		var new_item_id = ""
		if item_btn.selected < cap_items.size():
			new_item_id = String(cap_items[item_btn.selected].get("id", ""))
		var new_action = "buy_at_destination" if action_btn.selected == 1 else "sell_at_destination"
		CaravanPlanService.set_trade_goods(World.state, cid, cap_slot, new_item_id, new_action)
		page.refresh()

	item_btn.item_selected.connect(func(_idx: int):
		page._play_ui_sound("ui_click")
		save_func.call()
	)
	action_btn.item_selected.connect(func(_idx: int):
		page._play_ui_sound("ui_click")
		save_func.call()
	)

	row.add_child(item_btn)
	row.add_child(action_btn)
	if not is_king:
		item_btn.disabled = true
		action_btn.disabled = true

	return row


## 辅助：创建标签+内容行
static func _make_labeled_row(label_text: String) -> HBoxContainer:
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var lbl = Label.new()
	lbl.text = label_text
	lbl.add_theme_color_override("font_color", Color("c8b896"))
	lbl.add_theme_font_size_override("font_size", 13)
	row.add_child(lbl)
	return row


## 创建官商
static func _create_kingdom_caravan(page: Control, kingdom_id: String) -> void:
	var kingdom: Dictionary = World.get_kingdom(kingdom_id)
	if kingdom.is_empty():
		page._add_desc_label("未找到王国数据。")
		return
	var capital_loc_id: String = String(kingdom.get("capital_location_id", ""))
	if capital_loc_id == "":
		EventBus.notice_requested.emit("王国未设首都，无法创建官商。")
		return
	var capital_loc: Dictionary = World.get_location(capital_loc_id)
	var position: Array = capital_loc.get("position", [420.0, 240.0])

	var state = World.state
	var kingdom_caravans: Array = World.get_kingdom_caravans(kingdom_id)
	var next_idx: int = kingdom_caravans.size() + 1
	var caravan_id: String = "kingdom_caravan_%s_%d" % [kingdom_id, next_idx]

	var init_money: int = 0

	var caravan: Dictionary = {
		"id": caravan_id,
		"name": "%s官商%d" % [String(kingdom.get("name", kingdom_id)), next_idx],
		"caravan_type": "kingdom",
		"owner_id": kingdom_id,
		"mode": "standby",
		"position": position,
		"current_location_id": capital_loc_id,
		"origin_binding": {
			"kind": "capital",
			"location_id": capital_loc_id,
		},
		"warehouse_scope": "kingdom_capital",
		"from_location_id": capital_loc_id,
		"to_location_id": "",
		"target_location_id": "",
		"family_id": "",
		"money": 0,
		"inventory": {},
		"guards": {},
		"auto_delegate": true,
		"route_plan": {
			"origin_location_id": capital_loc_id,
			"destination_location_id": "",
		},
		"trade_plan": {
			"goods": [],
		},
		"fund_plan": {
			"carried_money": 0,
			"reserve_food": 0,
		},
		"guard_plan": {
			"soldiers": {},
			"soldier_type_id": "soldier",
			"soldier_count": 0,
		},
	}
	state.caravans[caravan_id] = caravan
	EventBus.notice_requested.emit("已创建%s官商。" % String(kingdom.get("name", kingdom_id)))
	EventBus.world_state_changed.emit()
	page.refresh()
