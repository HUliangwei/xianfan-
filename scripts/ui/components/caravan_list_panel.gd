class_name CaravanListPanel
extends RefCounted

## 统一商队列表面板组件，官商和私商复用。
## params 字典：
##   caravan_type: String        ("kingdom" 或 "family")
##   owner_id: String            王国ID 或 家族ID
##   display_name: String        "官商" 或 "私商"
##   treasury: int               可用资金上限
##   origin_locations: Array     出发地候选地点数组
##   all_towns: Array            所有城镇数组
##   all_items: Array            所有物品数组
##   max_caravans: int           最大商队数量

static func render(page: Control, params: Dictionary) -> void:
	var caravan_type: String = String(params.get("caravan_type", ""))
	var owner_id: String = String(params.get("owner_id", ""))
	var display_name: String = String(params.get("display_name", "商队"))
	var treasury: int = int(params.get("treasury", 0))
	var origin_locations: Array = params.get("origin_locations", []) as Array
	var all_towns: Array = params.get("all_towns", []) as Array
	var all_items: Array = params.get("all_items", []) as Array
	var max_caravans: int = int(params.get("max_caravans", 3))

	# 收集商队
	var caravans: Dictionary = World.get_caravans()
	var matched_caravans: Array = []
	for cid in caravans:
		var c: Dictionary = caravans[cid]
		if String(c.get("caravan_type", "")) == caravan_type and String(c.get("owner_id", "")) == owner_id:
			matched_caravans.append(c)

	# 资金说明
	_add_desc_label(page, "%s可用资金：%d金币" % [display_name, treasury])

	# 渲染每个商队条目
	for caravan in matched_caravans:
		_render_caravan_entry(page, caravan, params)

	# 创建商队按钮
	if matched_caravans.size() < max_caravans:
		var btn_row = HBoxContainer.new()
		page.content_container.add_child(btn_row)
		var create_btn = _make_button("创建" + display_name)
		var cap_caravan_type: String = caravan_type
		var cap_owner_id: String = owner_id
		create_btn.pressed.connect(func():
			_create_caravan(page, {
				"caravan_type": cap_caravan_type,
				"owner_id": cap_owner_id,
			})
		)
		btn_row.add_child(create_btn)
	else:
		_add_desc_label(page, "已达最大商队数量（%d）。" % max_caravans)


## 渲染单个商队条目
static func _render_caravan_entry(page: Control, caravan: Dictionary, params: Dictionary) -> void:
	var c_entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
	var c_entry = c_entry_scene.instantiate() as ExpandableEntry
	var caravan_id: String = String(caravan.get("id", ""))
	var caravan_name: String = String(caravan.get("name", "商队"))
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

	var origin_loc: Dictionary = World.get_location(origin_id)
	var origin_name: String = String(origin_loc.get("name", "??"))
	var dest_loc: Dictionary = World.get_location(dest_id)
	var dest_name: String = String(dest_loc.get("name", "未选择"))
	if dest_id == "" or dest_id == "0":
		dest_name = "未选择"
	var mode_text: String = "行商" if c_mode == "travel" else "待命"

	var header_text: String = "%s |%s %s->%s 商品%d %d金 粮%d 护卫%d" % [
		caravan_name, mode_text, origin_name.substr(0, 2), dest_name.substr(0, 2),
		goods.size(), carried_money, reserve_food, total_guard
	]
	var header_label = Label.new()
	header_label.text = header_text
	header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	header_label.add_theme_font_size_override("font_size", 14)
	c_entry.set_header([header_label])

	# ---- 自动委托开关 ----
	var auto_row = _make_labeled_row("自动委托：")
	var auto_cb = CheckBox.new()
	auto_cb.button_pressed = bool(caravan.get("auto_delegate", false))
	var cid_auto: String = caravan_id
	auto_cb.toggled.connect(func(toggled: bool):
		page._play_ui_sound("ui_click")
		if World.state.caravans.has(cid_auto):
			World.state.caravans[cid_auto]["auto_delegate"] = toggled
	)
	auto_row.add_child(auto_cb)
	c_entry.add_detail(auto_row)

	# ---- 状态切换下拉 ----
	var mode_row = _make_labeled_row("状态：")
	var mode_btn = OptionButton.new()
	mode_btn.add_item("行商")
	mode_btn.add_item("待命")
	mode_btn.selected = 0 if c_mode == "travel" else 1
	var cid_mode: String = caravan_id
	mode_btn.item_selected.connect(func(index: int):
		page._play_ui_sound("ui_click")
		if World.state.caravans.has(cid_mode):
			World.state.caravans[cid_mode]["mode"] = "travel" if index == 0 else "standby"
		page.refresh()
	)
	mode_row.add_child(mode_btn)
	c_entry.add_detail(mode_row)

	# ---- 出发地下拉 ----
	var origin_locations: Array = params.get("origin_locations", []) as Array
	var caravan_type: String = String(params.get("caravan_type", ""))
	_render_origin_row(c_entry, page, caravan_id, origin_id, origin_locations, caravan_type)

	# ---- 目的地下拉（所有城镇） ----
	var all_towns: Array = params.get("all_towns", []) as Array
	_render_dest_row(c_entry, page, caravan_id, dest_id, all_towns)

	# ---- 商品槽位一 ----
	var all_items: Array = params.get("all_items", []) as Array
	var g0: Dictionary = {"item_id": "", "action": "sell_at_destination"}
	if goods.size() > 0:
		g0 = goods[0] if goods[0] is Dictionary else {"item_id": String(goods[0]), "action": "sell_at_destination"}
	var goods1_row = _build_goods_slot(page, caravan_id, 0, "商品一", g0, all_items)
	c_entry.add_detail(goods1_row)

	# ---- 商品槽位二 ----
	var g1: Dictionary = {"item_id": "", "action": "sell_at_destination"}
	if goods.size() > 1:
		g1 = goods[1] if goods[1] is Dictionary else {"item_id": String(goods[1]), "action": "sell_at_destination"}
	var goods2_row = _build_goods_slot(page, caravan_id, 1, "商品二", g1, all_items)
	c_entry.add_detail(goods2_row)

	# ---- 携带金币滑条 ----
	var treasury: int = int(params.get("treasury", 0))
	_render_gold_slider(c_entry, page, caravan_id, carried_money, reserve_food, treasury)

	# ---- 调整护卫按钮 ----
	var guard_row = _make_labeled_row("护卫：")
	var guard_text = Label.new()
	guard_text.text = "%d人" % total_guard
	guard_text.add_theme_color_override("font_color", Color("c8b896"))
	guard_text.add_theme_font_size_override("font_size", 13)
	guard_row.add_child(guard_text)
	var guard_btn = _make_button("调整护卫")
	guard_btn.pressed.connect(func():
		page.emit_signal("action_requested", &"caravan_guard", {"caravan_id": caravan_id})
	)
	guard_row.add_child(guard_btn)
	c_entry.add_detail(guard_row)

	page.content_container.add_child(c_entry)


## 渲染出发地下拉
## 官商：origin_locations 包含首都，直接显示只读标签
## 私商：origin_locations 包含家族住宅地点，显示可选下拉
static func _render_origin_row(c_entry: ExpandableEntry, page: Control, caravan_id: String, origin_id: String, origin_locations: Array, caravan_type: String) -> void:
	var origin_row = _make_labeled_row("出发地：")

	if origin_locations.is_empty():
		var no_loc_lbl = Label.new()
		no_loc_lbl.text = "无可用地点"
		no_loc_lbl.add_theme_color_override("font_color", Color("c8b896"))
		no_loc_lbl.add_theme_font_size_override("font_size", 13)
		origin_row.add_child(no_loc_lbl)
		c_entry.add_detail(origin_row)
		return

	if origin_locations.size() == 1:
		# 只有一个地点（官商=首都），显示只读标签
		var only_loc: Dictionary = origin_locations[0] as Dictionary
		var suffix: String = "（首都）" if caravan_type == "kingdom" else ""
		var origin_lbl = Label.new()
		origin_lbl.text = String(only_loc.get("name", "")) + suffix
		origin_lbl.add_theme_color_override("font_color", Color("c8b896"))
		origin_lbl.add_theme_font_size_override("font_size", 13)
		origin_row.add_child(origin_lbl)
	else:
		# 多个地点（私商=多个住宅），显示可选下拉
		var origin_dropdown = OptionButton.new()
		var origin_sel_idx = 0
		for i in range(origin_locations.size()):
			var loc: Dictionary = origin_locations[i] as Dictionary
			origin_dropdown.add_item(String(loc.get("name", "")))
			if String(loc.get("id", "")) == origin_id:
				origin_sel_idx = i
		origin_dropdown.selected = origin_sel_idx
		var cid_origin: String = caravan_id
		var cap_origins: Array = origin_locations.duplicate()
		var ct: String = caravan_type
		origin_dropdown.item_selected.connect(func(index: int):
			page._play_ui_sound("ui_click")
			if index < cap_origins.size():
				var sel_loc: Dictionary = cap_origins[index] as Dictionary
				if World.state.caravans.has(cid_origin):
					var new_origin: String = String(sel_loc.get("id", ""))
					if ct == "family":
						CaravanService.set_origin_binding(World.state, cid_origin, "family_home", new_origin, "family_home")
					else:
						CaravanService.set_origin_binding(World.state, cid_origin, "capital", new_origin, "kingdom")
					var c_data: Dictionary = World.state.caravans[cid_origin]
					c_data["current_location_id"] = new_origin
					c_data["position"] = sel_loc.get("position", [0.0, 0.0])
					World.state.caravans[cid_origin] = c_data
					EventBus.world_state_changed.emit()
				page.refresh()
		)
		origin_row.add_child(origin_dropdown)

	c_entry.add_detail(origin_row)


## 渲染目的地下拉（所有城镇）
static func _render_dest_row(c_entry: ExpandableEntry, page: Control, caravan_id: String, dest_id: String, all_towns: Array) -> void:
	var dest_row = _make_labeled_row("目的地：")
	var dest_dropdown = OptionButton.new()
	var dest_sel_idx = 0
	for i in range(all_towns.size()):
		var t: Dictionary = all_towns[i] as Dictionary
		dest_dropdown.add_item(String(t.get("name", "")))
		if String(t.get("id", "")) == dest_id:
			dest_sel_idx = i
	dest_dropdown.add_item("未选择")
	if dest_id == "" or dest_id == "0":
		dest_sel_idx = all_towns.size()
	dest_dropdown.selected = dest_sel_idx
	var cid_dest: String = caravan_id
	var cap_towns: Array = all_towns.duplicate()
	dest_dropdown.item_selected.connect(func(index: int):
		page._play_ui_sound("ui_click")
		if index < cap_towns.size():
			var sel_t: Dictionary = cap_towns[index] as Dictionary
			if World.state.caravans.has(cid_dest):
				CaravanService.set_destination(World.state, cid_dest, String(sel_t.get("id", "")))
			page.refresh()
	)
	dest_row.add_child(dest_dropdown)
	c_entry.add_detail(dest_row)


## 渲染携带金币滑条
static func _render_gold_slider(c_entry: ExpandableEntry, page: Control, caravan_id: String, carried_money: int, reserve_food: int, treasury: int) -> void:
	var gold_row = _make_labeled_row("携带金币：")
	var gold_slider = HSlider.new()
	gold_slider.min_value = 0
	gold_slider.max_value = float(max(1, treasury))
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
	var cid_gold: String = caravan_id
	var cid_food: int = reserve_food
	gold_slider.drag_ended.connect(func(changed: bool):
		if not changed:
			return
		CaravanPlanService.set_fund(World.state, cid_gold, int(gold_slider.value), cid_food)
	)
	gold_row.add_child(gold_slider)
	gold_row.add_child(gold_val)
	c_entry.add_detail(gold_row)


## 构建商品槽位（物品下拉 + 行为下拉）
static func _build_goods_slot(page: Control, caravan_id: String, slot: int, slot_name: String, current: Dictionary, all_items: Array) -> HBoxContainer:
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
		var item: Dictionary = all_items[i] as Dictionary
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


## 辅助：创建统一风格按钮
static func _make_button(text: String) -> Button:
	var btn = Button.new()
	btn.text = text
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.208, 0.133, 0.086, 0.9)
	style.border_color = Color(0.463, 0.314, 0.169, 1)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 10.0
	style.content_margin_top = 4.0
	style.content_margin_right = 10.0
	style.content_margin_bottom = 4.0
	btn.add_theme_stylebox_override("normal", style)
	var hover = StyleBoxFlat.new()
	hover.bg_color = Color(0.286, 0.188, 0.114, 0.95)
	hover.border_color = Color(0.82, 0.604, 0.294, 1)
	hover.set_border_width_all(1)
	hover.set_corner_radius_all(4)
	hover.content_margin_left = 10.0
	hover.content_margin_top = 4.0
	hover.content_margin_right = 10.0
	hover.content_margin_bottom = 4.0
	btn.add_theme_stylebox_override("hover", hover)
	return btn


## 辅助：添加描述文本
static func _add_desc_label(page: Control, text: String) -> void:
	var label = Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
	label.add_theme_font_size_override("font_size", 13)
	page.content_container.add_child(label)


## 内联创建商队（避免 emit action 导致弹回）
static func _create_caravan(page: Control, params: Dictionary) -> void:
	var caravan_type: String = String(params.get("caravan_type", ""))
	var owner_id: String = String(params.get("owner_id", ""))
	if caravan_type == "family":
		FamilyPrivateCaravanController._create_default_private_caravan(owner_id)
	else:
		# kingdom 类型：查找对应的王国并创建
		KingdomOfficialCommerceController._create_kingdom_caravan(page, owner_id)
	page.refresh()
