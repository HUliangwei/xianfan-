## 场景交互子控制器
## 包含: _show_player_home, _show_home_purchase, _show_home_management,
##        _show_soldier_recruit, _show_village_production,
##        _adjust_production_policy_fallback, _show_npc_residence
class_name IntelActionsController
extends RefCounted

const IntelLocationsController = preload("res://scripts/ui/pages/intel/intel_locations_controller.gd")


static func _get_player_homes() -> Dictionary:
	if World.state == null:
		return {}
	if World.state.player_homes is Dictionary:
		return World.state.player_homes
	return {}


static func show_player_home(page: Control, location_id: String) -> void:
	var loc: Dictionary = World.get_location(location_id)
	var loc_name: String = String(loc.get("name", location_id))
	var vbox = IntelLocationsController._make_scene_popup(page, "玩家住宅｜%s" % loc_name, Vector2(440, 440))

	# 检查是否有住宅
	if World.has_method("player_has_home_here") and World.player_has_home_here():
		show_home_management(page, location_id, vbox)
	else:
		show_home_purchase(page, location_id, vbox)


static func show_home_purchase(page: Control, location_id: String, vbox: VBoxContainer) -> void:
	var prompt = IntelLocationsController._make_section_label(page, "此地尚无您的住宅。\n是否花费300金币购入住宅？", vbox)

	var btn_row = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_row)

	var buy_btn = page._make_button("购入住宅")
	buy_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		if World.has_method("buy_home_here"):
			World.buy_home_here()
		IntelLocationsController._remove_scene_popup(page)
		# 重新打开以刷新状态
		show_player_home(page, location_id)
	)
	btn_row.add_child(buy_btn)

	var leave_btn = page._make_button("离开")
	leave_btn.pressed.connect(func():
		page._play_ui_sound("ui_back")
		IntelLocationsController._remove_scene_popup(page)
	)
	btn_row.add_child(leave_btn)


static func show_home_management(page: Control, location_id: String, vbox: VBoxContainer) -> void:
	var loc: Dictionary = World.get_location(location_id)
	var loc_name: String = String(loc.get("name", location_id))
	var family: Dictionary = World.get_player_family()
	var resources: Dictionary = family.get("resources", {})
	var personal_money: int = World.get_player_carried_money()
	var family_money: int = int(resources.get("money", 0))
	var family_food: int = int(resources.get("food", 0))
	var family_grain: int = int(resources.get("grain", 0))

	# 获取住宅存储
	var home_storage: Dictionary = {"money": 0, "food": 0, "grain": 0}
	if World.has_method("get_player_home_location"):
		var home_loc: Dictionary = World.get_player_home_location()
		if home_loc.is_empty() or String(home_loc.get("id", location_id)) == location_id:
			var player_homes: Dictionary = _get_player_homes()
			if player_homes.has(location_id):
				var home: Dictionary = player_homes[location_id]
				home_storage = home.get("storage", home_storage)

	var home_money: int = int(home_storage.get("money", 0))
	var home_food: int = int(home_storage.get("food", 0))
	var home_grain: int = int(home_storage.get("grain", 0))

	# 显示资源信息
	IntelLocationsController._make_title_label(page, "资源总览", vbox)
	var info_text = "所在地：%s\n个人金币：%d\n家族资金：%d\n家族粮食：%d\n家族谷物：%d\n本宅存钱：%d\n本宅存粮：%d" % [
		loc_name, personal_money, family_money, family_food, family_grain,
		home_money, home_food + home_grain
	]
	IntelLocationsController._make_section_label(page, info_text, vbox)

	# 金币操作
	IntelLocationsController._make_title_label(page, "金币操作", vbox)
	var money_row = HBoxContainer.new()
	money_row.add_theme_constant_override("separation", 8)
	money_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(money_row)

	var deposit_money_btn = page._make_button("存入100金币")
	deposit_money_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		if World.has_method("transfer_between_home"):
			World.transfer_between_home("money", 100, true)
		IntelLocationsController._remove_scene_popup(page)
		show_player_home(page, location_id)
	)
	money_row.add_child(deposit_money_btn)

	var withdraw_money_btn = page._make_button("取出100金币")
	withdraw_money_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		if World.has_method("transfer_between_home"):
			World.transfer_between_home("money", 100, false)
		IntelLocationsController._remove_scene_popup(page)
		show_player_home(page, location_id)
	)
	money_row.add_child(withdraw_money_btn)

	# 粮食操作
	IntelLocationsController._make_title_label(page, "粮食操作", vbox)
	var food_row = HBoxContainer.new()
	food_row.add_theme_constant_override("separation", 8)
	food_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(food_row)

	var deposit_food_btn = page._make_button("存入100粮食")
	deposit_food_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		if World.has_method("transfer_between_home"):
			World.transfer_between_home("food", 100, true)
		IntelLocationsController._remove_scene_popup(page)
		show_player_home(page, location_id)
	)
	food_row.add_child(deposit_food_btn)

	var withdraw_food_btn = page._make_button("取出100粮食")
	withdraw_food_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		if World.has_method("transfer_between_home"):
			World.transfer_between_home("food", 100, false)
		IntelLocationsController._remove_scene_popup(page)
		show_player_home(page, location_id)
	)
	food_row.add_child(withdraw_food_btn)


static func show_soldier_recruit(page: Control, location_id: String) -> void:
	var loc: Dictionary = World.get_location(location_id)
	var loc_name: String = String(loc.get("name", location_id))
	var households: int = int(loc.get("households", 0))
	var vbox = IntelLocationsController._make_scene_popup(page, "村庄招募｜%s" % loc_name, Vector2(460, 380))

	# 招募规则说明
	var cfg: Dictionary = {}
	if World.state != null and World.state.soldier_config is Dictionary:
		cfg = World.state.soldier_config.get("recruit", {})
	var cost_per: int = int(cfg.get("village_recruit_cost", 18))
	var hh_per: int = int(cfg.get("households_per_soldier", 1))

	IntelLocationsController._make_section_label(page, "地点：%s\n招募规则：每名士兵消耗%d金币、%d户村庄户口\n当前村庄户口：%d" % [
		loc_name, cost_per, hh_per, households
	], vbox)

	# SpinBox 选择数量
	var spin_row = HBoxContainer.new()
	spin_row.add_theme_constant_override("separation", 8)
	spin_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(spin_row)

	var spin_label = Label.new()
	spin_label.text = "招募数量："
	spin_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	spin_label.add_theme_font_size_override("font_size", 14)
	spin_row.add_child(spin_label)

	var spin_box = SpinBox.new()
	spin_box.min_value = 1
	spin_box.max_value = min(100, households)
	spin_box.value = min(1, min(100, households))
	spin_box.step = 1
	spin_box.custom_minimum_size = Vector2(100, 0)
	spin_row.add_child(spin_box)

	# 费用预览
	var cost_preview = Label.new()
	cost_preview.text = "预计花费：%d金币，消耗%d户口" % [
		int(spin_box.value) * cost_per, int(spin_box.value) * hh_per
	]
	cost_preview.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	cost_preview.add_theme_font_size_override("font_size", 13)
	vbox.add_child(cost_preview)
	spin_box.value_changed.connect(func(val):
		cost_preview.text = "预计花费：%d金币，消耗%d户口" % [
			int(val) * cost_per, int(val) * hh_per
		]
	)

	# 操作按钮
	var btn_row = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_row)

	var recruit_btn = page._make_button("招募")
	recruit_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		var amount: int = int(spin_box.value)
		if World.has_method("recruit_soldiers_from_current_village"):
			World.recruit_soldiers_from_current_village(amount)
		elif World.has_method("recruit_soldiers"):
			World.recruit_soldiers(amount)
		IntelLocationsController._remove_scene_popup(page)
		show_soldier_recruit(page, location_id)
	)
	btn_row.add_child(recruit_btn)

	var team_btn = page._make_button("查看队伍")
	team_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		IntelLocationsController._remove_scene_popup(page)
		page.emit_signal("action_requested", &"team", {})
	)
	btn_row.add_child(team_btn)


static func show_village_production(page: Control, location_id: String) -> void:
	var loc: Dictionary = World.get_location(location_id)
	var loc_name: String = String(loc.get("name", location_id))
	var vbox = IntelLocationsController._make_scene_popup(page, "村庄资源点｜%s" % loc_name, Vector2(600, 560))

	IntelLocationsController._make_section_label(page, "调整村庄资源产出权重分配，总权重需为100%。", vbox)

	# 获取 production_profile
	var profile: Dictionary = World.get_location_production_profile(location_id)
	var enabled: bool = bool(profile.get("enabled", false))
	var resources: Array = profile.get("resources", [])

	if not enabled or resources.is_empty():
		IntelLocationsController._make_section_label(page, "该村庄无可调整的资源产出。", vbox)
		return

	# 权限检查
	var has_permission: bool = false
	if World.has_method("can_manage_location"):
		has_permission = World.can_manage_location(location_id)

	# 滚动区域
	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	var list_vbox = VBoxContainer.new()
	list_vbox.add_theme_constant_override("separation", 6)
	scroll.add_child(list_vbox)

	var total_weight: int = 0

	for res_entry in resources:
		var entry: Dictionary = res_entry as Dictionary
		var item_id: String = String(entry.get("item_id", ""))
		var weight: int = int(entry.get("weight", 0))
		var base_output: float = float(entry.get("base_monthly_output", 0.0))
		total_weight += weight

		# 获取物品信息
		var item: Dictionary = World.get_item(item_id)
		var item_name: String = String(item.get("name", item_id))

		# 类型判断：食物或原材料
		var is_food: bool = bool(item.get("is_food", false))
		var res_type: String = "食物" if is_food else "原材料"

		# 预计月产量
		var monthly_output: float = base_output * float(weight) / 100.0

		# 当前库存
		var stock: int = 0
		var market_goods: Dictionary = loc.get("market_goods", {})
		if market_goods.has(item_id):
			stock = int(market_goods[item_id].get("quantity", 0))
		else:
			var storage: Dictionary = loc.get("storage", {})
			if storage.has(item_id):
				stock = int(storage[item_id].get("quantity", 0))

		# 行面板
		var row_panel = PanelContainer.new()
		var row_style = StyleBoxFlat.new()
		row_style.bg_color = Color(0.13, 0.086, 0.059, 0.7)
		row_style.border_color = Color(0.463, 0.314, 0.169, 0.5)
		row_style.set_border_width_all(1)
		row_style.set_corner_radius_all(4)
		row_style.content_margin_left = 10.0
		row_style.content_margin_top = 6.0
		row_style.content_margin_right = 10.0
		row_style.content_margin_bottom = 6.0
		row_panel.add_theme_stylebox_override("panel", row_style)
		list_vbox.add_child(row_panel)

		# 第一行：名称、类型、权重
		var row_hbox_top = HBoxContainer.new()
		row_hbox_top.add_theme_constant_override("separation", 8)
		row_hbox_top.alignment = BoxContainer.ALIGNMENT_CENTER
		row_panel.add_child(row_hbox_top)

		var name_label = Label.new()
		name_label.text = "%s" % item_name
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		name_label.add_theme_font_size_override("font_size", 14)
		row_hbox_top.add_child(name_label)

		var type_label = Label.new()
		type_label.text = "[%s]" % res_type
		type_label.custom_minimum_size = Vector2(60, 0)
		type_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
		type_label.add_theme_font_size_override("font_size", 13)
		row_hbox_top.add_child(type_label)

		var weight_label = Label.new()
		weight_label.text = "权重:%d%%" % weight
		weight_label.custom_minimum_size = Vector2(70, 0)
		weight_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
		weight_label.add_theme_font_size_override("font_size", 13)
		row_hbox_top.add_child(weight_label)

		# 第二行：月产量、库存、滑条
		var row_hbox_bottom = HBoxContainer.new()
		row_hbox_bottom.add_theme_constant_override("separation", 8)
		row_hbox_bottom.alignment = BoxContainer.ALIGNMENT_CENTER
		row_panel.add_child(row_hbox_bottom)

		var output_label = Label.new()
		output_label.text = "月产:%.1f" % monthly_output
		output_label.custom_minimum_size = Vector2(80, 0)
		output_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
		output_label.add_theme_font_size_override("font_size", 13)
		row_hbox_bottom.add_child(output_label)

		var stock_label = Label.new()
		stock_label.text = "库存:%d" % stock
		stock_label.custom_minimum_size = Vector2(70, 0)
		stock_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
		stock_label.add_theme_font_size_override("font_size", 13)
		row_hbox_bottom.add_child(stock_label)

		var slider = HSlider.new()
		slider.min_value = 0
		slider.max_value = 100
		slider.step = 1
		slider.value = float(weight)
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slider.custom_minimum_size = Vector2(120, 0)
		if not has_permission:
			slider.editable = false
		row_hbox_bottom.add_child(slider)

		# 滑条实时显示权重值
		var captured_weight_label: Label = weight_label
		var captured_output_label: Label = output_label
		var captured_base_output: float = base_output
		slider.value_changed.connect(func(new_val: float):
			captured_weight_label.text = "权重:%d%%" % int(new_val)
			captured_output_label.text = "月产:%.1f" % (captured_base_output * new_val / 100.0)
		)

		# 滑条松开时保存权重并刷新
		var captured_item_id: String = item_id
		slider.drag_ended.connect(func(_value_changed: bool):
			var new_weight: int = int(slider.value)
			if World.has_method("set_location_production_weight"):
				World.set_location_production_weight(location_id, captured_item_id, new_weight)
			IntelLocationsController._remove_scene_popup(page)
			show_village_production(page, location_id)
		)

	# 底部总权重
	var total_panel = PanelContainer.new()
	var total_style = StyleBoxFlat.new()
	total_style.bg_color = Color(0.16, 0.11, 0.075, 0.8)
	total_style.border_color = Color(0.463, 0.314, 0.169, 0.6)
	total_style.set_border_width_all(1)
	total_style.set_corner_radius_all(4)
	total_style.content_margin_left = 10.0
	total_style.content_margin_top = 4.0
	total_style.content_margin_right = 10.0
	total_style.content_margin_bottom = 4.0
	total_panel.add_theme_stylebox_override("panel", total_style)
	vbox.add_child(total_panel)

	var total_hbox = HBoxContainer.new()
	total_hbox.add_theme_constant_override("separation", 8)
	total_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	total_panel.add_child(total_hbox)

	var total_prefix = Label.new()
	total_prefix.text = "总权重："
	total_prefix.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	total_prefix.add_theme_font_size_override("font_size", 14)
	total_hbox.add_child(total_prefix)

	var total_value_label = Label.new()
	total_value_label.text = "%d%%" % total_weight
	var total_color: Color = Color(0.4, 0.8, 0.4, 1) if total_weight == 100 else Color(0.9, 0.3, 0.3, 1)
	total_value_label.add_theme_color_override("font_color", total_color)
	total_value_label.add_theme_font_size_override("font_size", 14)
	total_hbox.add_child(total_value_label)

	if total_weight != 100:
		var warn_label = Label.new()
		warn_label.text = "（需调整为100%%）"
		warn_label.add_theme_color_override("font_color", Color(0.9, 0.3, 0.3, 1))
		warn_label.add_theme_font_size_override("font_size", 13)
		total_hbox.add_child(warn_label)


static func adjust_production_policy_fallback(page: Control, location_id: String, item_id: String, delta: int) -> void:
	# 如果 World 没有 adjust_village_raw_output 方法，直接修改 location 的 production_policy
	if not World.state.locations.has(location_id):
		return
	var loc: Dictionary = World.state.locations[location_id]
	var policy: Dictionary = loc.get("production_policy", {})
	var current: float = float(policy.get(item_id, float(loc.get("raw_outputs", {}).get(item_id, 1))))
	policy[item_id] = max(0.1, current + float(delta))
	loc["production_policy"] = policy
	World.state.locations[location_id] = loc
	if World.has_method("world_state_changed"):
		World.world_state_changed.emit()


static func show_npc_residence(page: Control, location_id: String, tavern_only: bool) -> void:
	var loc: Dictionary = World.get_location(location_id)
	var loc_name: String = String(loc.get("name", location_id))
	var scene_id: String = "tavern" if tavern_only else "residence"
	var vbox = IntelLocationsController._make_scene_popup(page, "拜访NPC｜%s" % loc_name, Vector2(480, 500))

	# 等待时间设置
	IntelLocationsController._make_title_label(page, "等待时间", vbox)
	var wait_row = HBoxContainer.new()
	wait_row.add_theme_constant_override("separation", 8)
	wait_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(wait_row)

	var wait_label = Label.new()
	wait_label.text = "等待小时数："
	wait_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	wait_label.add_theme_font_size_override("font_size", 14)
	wait_row.add_child(wait_label)

	var wait_spin = SpinBox.new()
	wait_spin.min_value = 1
	wait_spin.max_value = 24
	wait_spin.value = 1
	wait_spin.step = 1
	wait_spin.custom_minimum_size = Vector2(100, 0)
	wait_row.add_child(wait_spin)

	var wait_btn = page._make_button("等待指定小时")
	wait_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		var hours: int = int(wait_spin.value)
		if World.has_method("advance_time"):
			World.advance_time(hours)
		IntelLocationsController._remove_scene_popup(page)
		show_npc_residence(page, location_id, tavern_only)
	)
	wait_row.add_child(wait_btn)

	# NPC列表
	IntelLocationsController._make_title_label(page, "在此处的NPC", vbox)
	var npcs: Array = []
	if World.has_method("get_npcs_at_scene"):
		npcs = World.get_npcs_at_scene(location_id, scene_id)

	if npcs.is_empty():
		IntelLocationsController._make_section_label(page, "当前没有NPC在此处。尝试等待一段时间后再来。", vbox)
		return

	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	var npc_list = VBoxContainer.new()
	npc_list.add_theme_constant_override("separation", 4)
	scroll.add_child(npc_list)

	for npc in npcs:
		var npc_id: String = String(npc.get("id", ""))
		var npc_name: String = String(npc.get("name", npc_id))
		var npc_role: String = String(npc.get("role", ""))

		var row = PanelContainer.new()
		var row_style = StyleBoxFlat.new()
		row_style.bg_color = Color(0.13, 0.086, 0.059, 0.7)
		row_style.border_color = Color(0.463, 0.314, 0.169, 0.5)
		row_style.set_border_width_all(1)
		row_style.set_corner_radius_all(4)
		row_style.content_margin_left = 10.0
		row_style.content_margin_top = 6.0
		row_style.content_margin_right = 10.0
		row_style.content_margin_bottom = 6.0
		row.add_theme_stylebox_override("panel", row_style)
		npc_list.add_child(row)

		var row_hbox = HBoxContainer.new()
		row_hbox.add_theme_constant_override("separation", 8)
		row.add_child(row_hbox)

		var npc_label = Label.new()
		npc_label.text = "%s｜%s" % [npc_name, npc_role]
		npc_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		npc_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
		npc_label.add_theme_font_size_override("font_size", 13)
		row_hbox.add_child(npc_label)

		var captured_npc_id = npc_id
		var talk_btn = page._make_button("交谈")
		talk_btn.pressed.connect(func():
			page._play_ui_sound("ui_click")
			IntelLocationsController._remove_scene_popup(page)
			page.emit_signal("action_requested", &"character", {"npc_id": captured_npc_id})
		)
		row_hbox.add_child(talk_btn)
