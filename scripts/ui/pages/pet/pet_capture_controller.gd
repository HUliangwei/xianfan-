class_name PetCaptureController
extends RefCounted

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")


static func show_capture_entry_button(page: Control) -> void:
	var section = page._make_section_header("村野探索")
	page.content_container.add_child(section)

	var btn = page._make_button("村野抓宠")
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.pressed.connect(func():
		page._play_ui_sound("ui_confirm_trade")
		show_pet_capture(page)
	)
	page.content_container.add_child(btn)


static func show_pet_capture(page: Control) -> void:
	_remove_capture_popup(page)

	# 遮罩
	var overlay_dim = ColorRect.new()
	overlay_dim.color = Color(0.035, 0.027, 0.021, 0.88)
	overlay_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay_dim.name = "_capture_dim"
	page.add_child(overlay_dim)

	# 弹窗面板
	var panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -340
	panel.offset_top = -280
	panel.offset_right = 340
	panel.offset_bottom = 280
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.086, 0.059, 0.95)
	style.border_color = Color(0.608, 0.427, 0.208, 1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 20.0
	style.content_margin_top = 16.0
	style.content_margin_right = 20.0
	style.content_margin_bottom = 16.0
	panel.add_theme_stylebox_override("panel", style)
	panel.name = "_capture_panel"
	page.add_child(panel)

	page._capture_popup = panel

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	panel.add_child(margin)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	# 标题行
	var header = HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	vbox.add_child(header)
	var title = Label.new()
	title.text = "村野抓宠"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	header.add_child(title)
	var close_btn = page._make_button("关闭")
	close_btn.pressed.connect(_remove_capture_popup.bind(page))
	header.add_child(close_btn)

	# 玩家资源信息
	var gold: int = int(World.get_player_carried_money())
	var stamina: int = int(World.state.player_vitality)
	var capture_left: int = 99
	var resource_label = Label.new()
	resource_label.text = "金币：%d ｜体力：%d ｜本月剩余抓宠次数：%d" % [gold, stamina, capture_left]
	resource_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	resource_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	resource_label.add_theme_font_size_override("font_size", 13)
	vbox.add_child(resource_label)

	# 当前地点抓宠区域列表
	var location_id: String = ""
	if World.has_world() and World.state != null:
		location_id = String(World.state.current_location_id)
	var areas: Array = World.get_pet_capture_areas(location_id)

	if areas.is_empty():
		var hint = Label.new()
		hint.text = "当前地点没有可抓宠的区域。"
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hint.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
		hint.add_theme_font_size_override("font_size", 14)
		vbox.add_child(hint)
		return

	for area in areas:
		var area_id: String = String(area.get("id", ""))
		var area_name: String = String(area.get("name", area_id))
		var area_desc: String = String(area.get("description", ""))

		# 区域标题
		var area_header = Label.new()
		area_header.text = "【%s】" % area_name
		area_header.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		area_header.add_theme_font_size_override("font_size", 15)
		vbox.add_child(area_header)

		if area_desc != "":
			var desc_label = Label.new()
			desc_label.text = area_desc
			desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			desc_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
			desc_label.add_theme_font_size_override("font_size", 12)
			vbox.add_child(desc_label)

		# 搜索方式按钮行
		var plans: Array = _pet_capture_plans()
		var plan_row = HBoxContainer.new()
		plan_row.add_theme_constant_override("separation", 8)
		vbox.add_child(plan_row)

		for plan in plans:
			var plan_btn = page._make_button("%s（%d金/%d次）" % [
				String(plan.get("name", "")),
				int(plan.get("cost", 0)),
				int(plan.get("flips", 0))
			])
			var captured_area_id: String = area_id
			var captured_plan: Dictionary = plan
			plan_btn.pressed.connect(func():
				page._play_ui_sound("ui_confirm_trade")
				_start_pet_capture(page, captured_area_id, captured_plan)
			)
			plan_row.add_child(plan_btn)


static func _remove_capture_popup(page: Control) -> void:
	if page._capture_popup != null:
		if page._capture_popup.get_parent() != null:
			for child in page._capture_popup.get_parent().get_children():
				if child is ColorRect and child.name in [
					"_capture_dim", "_match_dim", "_rarity_dim",
					"_result_dim", "_complete_dim"
				]:
					child.queue_free()
		page._capture_popup.queue_free()
		page._capture_popup = null


static func _start_pet_capture(page: Control, area_id: String, plan: Dictionary) -> void:
	# 扣除费用
	var cost: int = int(plan.get("cost", 0))
	if int(World.get_player_carried_money()) < cost:
		return
	World.state.personal_money["player"] = int(World.get_player_carried_money()) - cost

	# 初始化翻牌牌组
	_init_pet_match_deck(page, area_id, plan)

	# 关闭抓宠弹窗
	_remove_capture_popup(page)

	# 打开翻牌小游戏
	_show_pet_match_game(page)


static func _pet_capture_plans() -> Array:
	return [
		{
			"name": "粗绳",
			"cost": 10,
			"flips": 4,
			"grade_probabilities": {"common": 70, "uncommon": 20, "rare": 8, "legendary": 2}
		},
		{
			"name": "精食",
			"cost": 30,
			"flips": 6,
			"grade_probabilities": {"common": 50, "uncommon": 30, "rare": 15, "legendary": 5}
		},
		{
			"name": "灵饵",
			"cost": 80,
			"flips": 8,
			"grade_probabilities": {"common": 30, "uncommon": 35, "rare": 25, "legendary": 10}
		}
	]


static func _init_pet_match_deck(page: Control, area_id: String, plan: Dictionary) -> void:
	var areas_all: Array = World.get_pet_capture_areas()
	var area_data: Dictionary = {}
	for a in areas_all:
		if String(a.get("id", "")) == area_id:
			area_data = a
			break
	var available_pets: Array = area_data.get("pets", [])

	# 从可用宠物中随机选取若干种，组成配对牌组
	# 确保至少有一些配对
	var species_pool: Array = []
	for pet_entry in available_pets:
		species_pool.append(String(pet_entry.get("item_id", "")))

	if species_pool.is_empty():
		species_pool = ["pet_wolf", "pet_fox", "pet_rabbit", "pet_deer"]

	# 随机选取物种组成配对（翻牌游戏中每种出现2张）
	var deck_species: Array = []
	var pool_copy: Array = species_pool.duplicate()
	pool_copy.shuffle()
	var pair_count: int = mini(pool_copy.size(), 6)  # 最多6对=12张牌
	for i in range(pair_count):
		deck_species.append(pool_copy[i])
		deck_species.append(pool_copy[i])

	# 打乱牌组顺序
	deck_species.shuffle()

	page.pet_match_state = {
		"area_id": area_id,
		"plan": plan,
		"deck": deck_species,
		"flips_left": int(plan.get("flips", 4)),
		"captured": 0,
		"current_first": -1,
		"revealed": [],       # 已翻开并锁定的索引
		"card_buttons": [],   # 按钮引用
		"popup": null,
	}


static func _show_pet_match_game(page: Control) -> void:
	var state: Dictionary = page.pet_match_state
	if state.is_empty():
		return

	# 遮罩
	var overlay_dim = ColorRect.new()
	overlay_dim.color = Color(0.035, 0.027, 0.021, 0.88)
	overlay_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay_dim.name = "_match_dim"
	page.add_child(overlay_dim)

	# 弹窗面板
	var panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -320
	panel.offset_top = -260
	panel.offset_right = 320
	panel.offset_bottom = 260
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.086, 0.059, 0.95)
	style.border_color = Color(0.608, 0.427, 0.208, 1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 20.0
	style.content_margin_top = 16.0
	style.content_margin_right = 20.0
	style.content_margin_bottom = 16.0
	panel.add_theme_stylebox_override("panel", style)
	panel.name = "_match_panel"
	page.add_child(panel)

	page._capture_popup = panel
	state["popup"] = panel

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	panel.add_child(margin)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	# 标题行
	var header = HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	vbox.add_child(header)
	var title = Label.new()
	title.text = "翻牌寻宠"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	header.add_child(title)
	var close_btn = page._make_button("关闭")
	close_btn.pressed.connect(func():
		page._play_ui_sound("ui_back")
		_finish_pet_match_game(page)
	)
	header.add_child(close_btn)

	# 状态信息
	var info_label = Label.new()
	info_label.name = "_match_info"
	info_label.text = "剩余翻牌次数：%d ｜已捕捉：%d" % [
		int(state.get("flips_left", 0)),
		int(state.get("captured", 0))
	]
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	info_label.add_theme_font_size_override("font_size", 13)
	vbox.add_child(info_label)

	# 4列网格
	var grid = GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	grid.name = "_match_grid"
	vbox.add_child(grid)

	state["card_buttons"] = []

	var deck: Array = state.get("deck", [])
	for i in range(deck.size()):
		var card_btn = _make_card_back_button(page, i)
		grid.add_child(card_btn)
		state["card_buttons"].append(card_btn)

	# 结束并结算按钮
	var finish_btn = page._make_button("结束并结算")
	finish_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	finish_btn.pressed.connect(func():
		page._play_ui_sound("ui_confirm_trade")
		_finish_pet_match_game(page)
	)
	vbox.add_child(finish_btn)


static func _make_card_back_button(page: Control, index: int) -> Button:
	var btn = Button.new()
	btn.text = "牌背"
	btn.custom_minimum_size = Vector2(70, 90)
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.208, 0.133, 0.086, 0.9)
	style.border_color = Color(0.463, 0.314, 0.169, 1)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 6.0
	style.content_margin_top = 4.0
	style.content_margin_right = 6.0
	style.content_margin_bottom = 4.0
	btn.add_theme_stylebox_override("normal", style)
	var hover = StyleBoxFlat.new()
	hover.bg_color = Color(0.286, 0.188, 0.114, 0.95)
	hover.border_color = Color(0.82, 0.604, 0.294, 1)
	hover.set_border_width_all(1)
	hover.set_corner_radius_all(4)
	hover.content_margin_left = 6.0
	hover.content_margin_top = 4.0
	hover.content_margin_right = 6.0
	hover.content_margin_bottom = 4.0
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_font_size_override("font_size", 12)
	btn.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))

	var captured_index: int = index
	btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		_pet_match_flip(page, captured_index)
	)
	return btn


static func _pet_match_flip(page: Control, index: int) -> void:
	var state: Dictionary = page.pet_match_state
	if state.is_empty():
		return

	var deck: Array = state.get("deck", [])
	var revealed: Array = state.get("revealed", [])
	var buttons: Array = state.get("card_buttons", [])

	# 不能翻已翻开的牌
	if revealed.has(index):
		return

	var flips_left: int = int(state.get("flips_left", 0))
	if flips_left <= 0:
		return

	# 翻开当前牌
	var item_id: String = String(deck[index])
	var item: Dictionary = World.get_item(item_id)
	var item_name: String = String(item.get("name", item_id))
	buttons[index].text = item_name
	buttons[index].add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))

	# 尝试加载图标
	var icon_texture: Texture2D = null
	var image_path: String = String(item.get("image", ""))
	if image_path == "":
		image_path = "res://assets/codex/pets/%s.png" % item_id.replace("pet_", "")
	if image_path != "" and ResourceLoader.exists(image_path):
		icon_texture = load(image_path)

	if icon_texture != null:
		buttons[index].text = ""
		var icon_rect = TextureRect.new()
		icon_rect.custom_minimum_size = Vector2(40, 40)
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.texture = icon_texture
		buttons[index].add_child(icon_rect)
		var name_label = Label.new()
		name_label.text = item_name
		name_label.add_theme_font_size_override("font_size", 10)
		name_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		buttons[index].add_child(name_label)

	var current_first: int = int(state.get("current_first", -1))

	if current_first == -1:
		# 第一张牌
		state["current_first"] = index
	else:
		# 第二张牌，比较种族
		var first_species: String = String(deck[current_first])
		var second_species: String = String(deck[index])

		if first_species == second_species:
			# 匹配成功，两张牌锁定
			revealed.append(current_first)
			revealed.append(index)
			state["revealed"] = revealed
			buttons[current_first].disabled = true
			buttons[index].disabled = true
			# 匹配成功样式
			var matched_style = StyleBoxFlat.new()
			matched_style.bg_color = Color(0.15, 0.25, 0.15, 0.9)
			matched_style.border_color = Color(0.3, 0.6, 0.3, 1)
			matched_style.set_border_width_all(2)
			matched_style.set_corner_radius_all(4)
			matched_style.content_margin_left = 6.0
			matched_style.content_margin_top = 4.0
			matched_style.content_margin_right = 6.0
			matched_style.content_margin_bottom = 4.0
			buttons[current_first].add_theme_stylebox_override("normal", matched_style)
			buttons[index].add_theme_stylebox_override("normal", matched_style)

			var captured: int = int(state.get("captured", 0))
			state["captured"] = captured + 1
			state["current_first"] = -1
			page._play_ui_sound("ui_confirm_trade")
		else:
			# 不匹配，第一张翻回背面
			buttons[current_first].text = "牌背"
			buttons[current_first].add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
			# 清除第一张牌的子节点（图标等）
			for child in buttons[current_first].get_children():
				child.queue_free()
			# 当前牌成为新的第一张
			state["current_first"] = index
			page._play_ui_sound("ui_back")

	# 减少翻牌次数
	state["flips_left"] = flips_left - 1

	# 更新状态信息
	_update_match_info(page)

	# 翻牌次数用完，自动结算
	if int(state.get("flips_left", 0)) <= 0:
		# 短延迟后自动结算
		var timer = page.get_tree().create_timer(0.8)
		timer.timeout.connect(func():
			_finish_pet_match_game(page)
		)


static func _update_match_info(page: Control) -> void:
	var state: Dictionary = page.pet_match_state
	if state.is_empty():
		return
	var popup: Control = state.get("popup", null)
	if popup == null or not is_instance_valid(popup):
		return
	var info_label: Label = popup.find_child("_match_info", false, false)
	if info_label != null:
		info_label.text = "剩余翻牌次数：%d ｜已捕捉：%d" % [
			int(state.get("flips_left", 0)),
			int(state.get("captured", 0))
		]


static func _finish_pet_match_game(page: Control) -> void:
	var state: Dictionary = page.pet_match_state
	if state.is_empty():
		return

	var captured: int = int(state.get("captured", 0))

	# 关闭翻牌弹窗
	_remove_capture_popup(page)

	if captured <= 0:
		# 没有捕捉到宠物
		page.pet_match_state = {}
		return

	# 收集捕捉到的宠物物种（去重，每种算一次）
	var deck: Array = state.get("deck", [])
	var revealed: Array = state.get("revealed", [])
	var captured_species: Array = []
	for idx in revealed:
		var species: String = String(deck[idx])
		if not captured_species.has(species):
			captured_species.append(species)

	# 构建奖励队列
	page.pet_reward_queue = []
	for species_id in captured_species:
		page.pet_reward_queue.append(species_id)

	# 保存搜索方式信息供阶级选择使用
	var saved_plan: Dictionary = state.get("plan", {})
	page.pet_match_state = {"_saved_plan": saved_plan}

	# 开始阶级选择
	if not page.pet_reward_queue.is_empty():
		_show_pet_rarity_choice(page)
	else:
		page.pet_match_state = {}


static func _show_pet_rarity_choice(page: Control) -> void:
	if page.pet_reward_queue.is_empty():
		return

	var item_id: String = String(page.pet_reward_queue[0])
	var item: Dictionary = World.get_item(item_id)
	var item_name: String = String(item.get("name", item_id))

	# 遮罩
	var overlay_dim = ColorRect.new()
	overlay_dim.color = Color(0.035, 0.027, 0.021, 0.88)
	overlay_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay_dim.name = "_rarity_dim"
	page.add_child(overlay_dim)

	# 弹窗面板
	var panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -280
	panel.offset_top = -220
	panel.offset_right = 280
	panel.offset_bottom = 220
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.086, 0.059, 0.95)
	style.border_color = Color(0.608, 0.427, 0.208, 1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 20.0
	style.content_margin_top = 16.0
	style.content_margin_right = 20.0
	style.content_margin_bottom = 16.0
	panel.add_theme_stylebox_override("panel", style)
	panel.name = "_rarity_panel"
	page.add_child(panel)

	page._capture_popup = panel

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	panel.add_child(margin)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	# 标题
	var title = Label.new()
	title.text = "选择宠物阶级"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	vbox.add_child(title)

	# 宠物名
	var pet_label = Label.new()
	pet_label.text = "捕捉到：%s" % item_name
	pet_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pet_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	pet_label.add_theme_font_size_override("font_size", 14)
	vbox.add_child(pet_label)

	# 提示
	var hint = Label.new()
	hint.text = "请选择一张卡牌，翻开决定该宠物的阶级："
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	hint.add_theme_font_size_override("font_size", 13)
	vbox.add_child(hint)

	# 3张背面卡牌
	var card_row = HBoxContainer.new()
	card_row.add_theme_constant_override("separation", 16)
	card_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(card_row)

	# 获取阶级概率（使用最后一次搜索方式的概率）
	var grade_probs: Dictionary = {"common": 70, "uncommon": 20, "rare": 8, "legendary": 2}
	if page.pet_match_state.has("_saved_plan"):
		grade_probs = page.pet_match_state["_saved_plan"].get("grade_probabilities", grade_probs)

	# 预先为每张卡牌决定阶级结果
	var rarity_results: Array = []
	for i in range(3):
		var rarity = _roll_pet_rarity(grade_probs)
		rarity_results.append(rarity)

	for i in range(3):
		var card_btn = _make_rarity_card_button(page, i, rarity_results[i])
		card_row.add_child(card_btn)


static func _make_rarity_card_button(page: Control, card_index: int, rarity: String) -> Button:
	var btn = Button.new()
	btn.text = "牌背"
	btn.custom_minimum_size = Vector2(100, 130)
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.208, 0.133, 0.086, 0.9)
	style.border_color = Color(0.463, 0.314, 0.169, 1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.content_margin_left = 8.0
	style.content_margin_top = 6.0
	style.content_margin_right = 8.0
	style.content_margin_bottom = 6.0
	btn.add_theme_stylebox_override("normal", style)
	var hover = StyleBoxFlat.new()
	hover.bg_color = Color(0.286, 0.188, 0.114, 0.95)
	hover.border_color = Color(0.82, 0.604, 0.294, 1)
	hover.set_border_width_all(2)
	hover.set_corner_radius_all(6)
	hover.content_margin_left = 8.0
	hover.content_margin_top = 6.0
	hover.content_margin_right = 8.0
	hover.content_margin_bottom = 6.0
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))

	var captured_index: int = card_index
	var captured_rarity: String = rarity
	btn.pressed.connect(func():
		page._play_ui_sound("ui_confirm_trade")
		_choose_pet_rarity_card(page, captured_index, captured_rarity)
	)
	return btn


static func _roll_pet_rarity(grade_probs: Dictionary) -> String:
	var roll: int = randi() % 100
	var cumulative: int = 0
	# 按权重从低到高排列，确保稀有度正确
	var order: Array = ["legendary", "rare", "uncommon", "common"]
	for grade in order:
		var prob: int = int(grade_probs.get(grade, 0))
		cumulative += prob
		if roll < cumulative:
			return grade
	return "common"


static func _choose_pet_rarity_card(page: Control, card_index: int, rarity: String) -> void:
	if page.pet_reward_queue.is_empty():
		_remove_capture_popup(page)
		return

	var item_id: String = String(page.pet_reward_queue.pop_front())
	var item: Dictionary = World.get_item(item_id)
	var item_name: String = String(item.get("name", item_id))
	var rarity_display: String = page._format_rarity(rarity)

	# 添加宠物实例到世界（通过 PetSystem 正确添加）
	WorldPetSystem.add_captured_pet(World.state, item_id, rarity)

	# 关闭当前弹窗
	_remove_capture_popup(page)

	# 显示结果提示
	_show_rarity_result(page, item_name, rarity_display)

	# 如果还有待选宠物，延迟后继续
	if not page.pet_reward_queue.is_empty():
		var timer = page.get_tree().create_timer(1.5)
		timer.timeout.connect(func():
			_show_pet_rarity_choice(page)
		)
	else:
		# 所有宠物处理完毕
		var timer = page.get_tree().create_timer(1.5)
		timer.timeout.connect(func():
			_show_capture_complete(page)
		)


static func _show_rarity_result(page: Control, pet_name: String, rarity_display: String) -> void:
	# 遮罩
	var overlay_dim = ColorRect.new()
	overlay_dim.color = Color(0.035, 0.027, 0.021, 0.88)
	overlay_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay_dim.name = "_result_dim"
	page.add_child(overlay_dim)

	# 弹窗面板
	var panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -200
	panel.offset_top = -100
	panel.offset_right = 200
	panel.offset_bottom = 100
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.086, 0.059, 0.95)
	style.border_color = Color(0.608, 0.427, 0.208, 1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 20.0
	style.content_margin_top = 16.0
	style.content_margin_right = 20.0
	style.content_margin_bottom = 16.0
	panel.add_theme_stylebox_override("panel", style)
	panel.name = "_result_panel"
	page.add_child(panel)

	page._capture_popup = panel

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)

	var result_label = Label.new()
	result_label.text = "%s\n阶级：%s" % [pet_name, rarity_display]
	result_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	result_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	result_label.add_theme_font_size_override("font_size", 18)
	result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(result_label)


static func _show_capture_complete(page: Control) -> void:
	_remove_capture_popup(page)

	# 遮罩
	var overlay_dim = ColorRect.new()
	overlay_dim.color = Color(0.035, 0.027, 0.021, 0.88)
	overlay_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay_dim.name = "_complete_dim"
	page.add_child(overlay_dim)

	# 弹窗面板
	var panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -200
	panel.offset_top = -100
	panel.offset_right = 200
	panel.offset_bottom = 100
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.086, 0.059, 0.95)
	style.border_color = Color(0.608, 0.427, 0.208, 1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 20.0
	style.content_margin_top = 16.0
	style.content_margin_right = 20.0
	style.content_margin_bottom = 16.0
	panel.add_theme_stylebox_override("panel", style)
	panel.name = "_complete_panel"
	page.add_child(panel)

	page._capture_popup = panel

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)

	var complete_label = Label.new()
	complete_label.text = "抓宠完成！"
	complete_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	complete_label.add_theme_font_size_override("font_size", 22)
	complete_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(complete_label)

	var ok_btn = page._make_button("确定")
	ok_btn.pressed.connect(func():
		page._play_ui_sound("ui_confirm_trade")
		_remove_capture_popup(page)
		page.refresh()
	)
	vbox.add_child(ok_btn)
