class_name KingdomTaxController
extends RefCounted


static func render(page: Control) -> void:
	var kingdom: Dictionary = World.get_kingdom(page._current_kingdom_id)
	var economy: Dictionary = kingdom.get("economy", {})
	var res: Dictionary = kingdom.get("resources", {})
	var is_king: bool = World.is_player_king_of(page._current_kingdom_id)

	# ---- 收集数据 ----
	var kingdom_towns = []
	var kingdom_villages = []
	var kingdom_families = []
	for location in World.state.locations.values():
		if String(location.get("kingdom_id", "")) != String(page._current_kingdom_id):
			continue
		var loc_type: String = String(location.get("type", ""))
		if loc_type == "town":
			kingdom_towns.append(location)
		elif loc_type == "village" or loc_type == "sect_village":
			kingdom_villages.append(location)
	for family in World.state.families.values():
		if String(family.get("kingdom_id", "")) == String(page._current_kingdom_id):
			kingdom_families.append(family)

	var total_households = 0
	var total_market_gold = 0
	var total_village_grain = 0
	var total_family_money = 0
	for loc in kingdom_towns:
		total_households += int(loc.get("households", 0))
		total_market_gold += int(loc.get("market_gold", 0))
	for loc in kingdom_villages:
		total_households += int(loc.get("households", 0))
		total_village_grain += World.get_location_food_total(String(loc.get("id", "")))
	for fam in kingdom_families:
		total_family_money += int(fam.get("resources", {}).get("money", 0))

	var head_tax: int = int(economy.get("head_tax", 1))
	var industry_tax_rate: float = float(economy.get("land_tax_rate", 0.04))
	var family_tax_rate: float = float(economy.get("family_tax_rate", 0.03))
	var grain_tax_rate: float = float(economy.get("grain_tax_rate", 0.05))

	var treasury: int = int(res.get("treasury", res.get("money", 0)))
	# 判断是否是玩家所在的王国：如果是玩家王国，显示玩家个人资金；否则显示该王国国王的个人资金
	var is_player_kingdom: bool = String(kingdom.get("ruler_family_id", "")) == String(World.state.player_family_id)
	var player_money: int
	if is_player_kingdom:
		player_money = World.get_player_carried_money()
	else:
		var ruler_family_id: String = String(kingdom.get("ruler_family_id", ""))
		var ruler_family: Dictionary = World.get_family(ruler_family_id)
		var ruler_head_id: String = String(ruler_family.get("head_npc_id", ""))
		player_money = int(World.state.personal_money.get(ruler_head_id, 0))
	var identity_text: String = "国王" if is_king else "非国王"

	# 仓库粮食
	var warehouse: Dictionary = kingdom.get("warehouse", {})
	var warehouse_storage: Dictionary = warehouse.get("storage", {})
	var warehouse_grain: int = World.get_food_total(warehouse_storage)

	# ---- 税收概览 PanelContainer ----
	var overview_panel = PanelContainer.new()
	var ov_style = StyleBoxFlat.new()
	ov_style.bg_color = Color(0.13, 0.086, 0.059, 0.6)
	ov_style.border_color = Color(0.463, 0.314, 0.169, 0.5)
	ov_style.set_border_width_all(1)
	ov_style.set_corner_radius_all(6)
	ov_style.content_margin_left = 12.0
	ov_style.content_margin_top = 10.0
	ov_style.content_margin_right = 12.0
	ov_style.content_margin_bottom = 10.0
	overview_panel.add_theme_stylebox_override("panel", ov_style)
	page.content_container.add_child(overview_panel)

	var ov_vbox = VBoxContainer.new()
	ov_vbox.add_theme_constant_override("separation", 6)
	overview_panel.add_child(ov_vbox)

	var ov_title = Label.new()
	ov_title.text = "▸ 税收概览"
	ov_title.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	ov_title.add_theme_font_size_override("font_size", 15)
	ov_vbox.add_child(ov_title)

	var ov_info = Label.new()
	ov_info.text = "王国资金：%d｜个人资金：%d｜身份：%s｜仓库粮食：%d" % [treasury, player_money, identity_text, warehouse_grain]
	ov_info.add_theme_color_override("font_color", Color("c8b896"))
	ov_info.add_theme_font_size_override("font_size", 13)
	ov_vbox.add_child(ov_info)

	# 税收计算明细
	var head_tax_income = total_households * head_tax
	var industry_tax_income = int(total_market_gold * industry_tax_rate)
	var family_tax_income = int(total_family_money * family_tax_rate)
	var grain_tax_income = int(total_village_grain * grain_tax_rate)
	var total_tax_income = head_tax_income + industry_tax_income + family_tax_income + grain_tax_income

	var tax_detail = Label.new()
	tax_detail.text = "税收计算（每周期）\n  人头税：%d户×%d＝%d\n  产业税：市场%d×%.0f%%＝%d\n  家族税：家族%d×%.0f%%＝%d\n  粮税：粮食%d×%.0f%%＝%d\n  合计收入：%d" % [
		total_households, head_tax, head_tax_income,
		total_market_gold, industry_tax_rate * 100, industry_tax_income,
		total_family_money, family_tax_rate * 100, family_tax_income,
		total_village_grain, grain_tax_rate * 100, grain_tax_income,
		total_tax_income
	]
	tax_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tax_detail.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	tax_detail.add_theme_font_size_override("font_size", 12)
	ov_vbox.add_child(tax_detail)

	# 资金调拨（仅国王可操作）
	if is_king:
		var total_funds: int = player_money + treasury
		var fund_row = HBoxContainer.new()
		fund_row.add_theme_constant_override("separation", 8)
		var personal_fund_label = Label.new()
		personal_fund_label.text = "个人 %d" % player_money
		personal_fund_label.add_theme_color_override("font_color", Color("c8b896"))
		personal_fund_label.add_theme_font_size_override("font_size", 13)
		fund_row.add_child(personal_fund_label)
		var fund_slider = HSlider.new()
		fund_slider.min_value = 0
		fund_slider.max_value = maxi(total_funds, 1)
		fund_slider.step = 1
		fund_slider.value = player_money
		fund_slider.custom_minimum_size = Vector2(200, 0)
		fund_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fund_slider.value_changed.connect(func(_v): page._play_ui_sound("ui_slider_tick"))
		var kingdom_fund_label = Label.new()
		kingdom_fund_label.text = "王国 %d" % treasury
		kingdom_fund_label.add_theme_color_override("font_color", Color("c8b896"))
		kingdom_fund_label.add_theme_font_size_override("font_size", 13)
		fund_slider.value_changed.connect(func(v: float):
			var new_personal: int = int(v)
			var new_kingdom: int = total_funds - new_personal
			personal_fund_label.text = "个人 %d" % new_personal
			kingdom_fund_label.text = "王国 %d" % new_kingdom
		)
		fund_slider.drag_ended.connect(func(value_changed: bool):
			if not value_changed:
				return
			var new_personal: int = int(fund_slider.value)
			var new_kingdom: int = total_funds - new_personal
			World.state.personal_money["player"] = new_personal
			var k = World.get_kingdom(page._current_kingdom_id)
			var res_dict = k.get("resources", {})
			res_dict["treasury"] = new_kingdom
			k["resources"] = res_dict
			page.refresh()
		)
		fund_row.add_child(fund_slider)
		fund_row.add_child(kingdom_fund_label)
		ov_vbox.add_child(fund_row)
	else:
		# 非国王：只读显示个人资金和王国资金，带锁图标
		var fund_row = HBoxContainer.new()
		fund_row.add_theme_constant_override("separation", 8)
		var personal_fund_label = Label.new()
		personal_fund_label.text = "个人 %d" % player_money
		personal_fund_label.add_theme_color_override("font_color", Color("c8b896"))
		personal_fund_label.add_theme_font_size_override("font_size", 13)
		fund_row.add_child(personal_fund_label)
		var lock_label = Label.new()
		lock_label.text = "🔒 资金调拨（仅国王可操作）"
		lock_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6, 1))
		lock_label.add_theme_font_size_override("font_size", 12)
		lock_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fund_row.add_child(lock_label)
		var kingdom_fund_label = Label.new()
		kingdom_fund_label.text = "王国 %d" % treasury
		kingdom_fund_label.add_theme_color_override("font_color", Color("c8b896"))
		kingdom_fund_label.add_theme_font_size_override("font_size", 13)
		fund_row.add_child(kingdom_fund_label)
		ov_vbox.add_child(fund_row)

	# ---- 人头税 ExpandableEntry ----
	var head_tax_total = total_households * head_tax
	var head_tax_entry = page._create_entry()
	var head_tax_header = Label.new()
	head_tax_header.text = "人头税｜税率：%d/户｜合计：%d" % [head_tax, head_tax_total]
	head_tax_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head_tax_header.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	head_tax_header.add_theme_font_size_override("font_size", 14)
	var head_tax_slider_btn = page._make_button("调整" if is_king else "🔒")
	if not is_king:
		head_tax_slider_btn.tooltip_text = "需要国王职位才能调整税收"
		head_tax_slider_btn.pressed.connect(func(): page._show_notice("只有国王才能调整税收。"))
	head_tax_entry.set_header([head_tax_header, head_tax_slider_btn])
	# 税率滑条（放在子条目之前）
	if is_king:
		var head_slider_row = HBoxContainer.new()
		head_slider_row.add_theme_constant_override("separation", 6)
		var head_slider_label = Label.new()
		head_slider_label.text = "税率："
		head_slider_label.add_theme_color_override("font_color", Color("c8b896"))
		head_slider_label.add_theme_font_size_override("font_size", 12)
		head_slider_row.add_child(head_slider_label)
		var head_slider = HSlider.new()
		head_slider.min_value = 0
		head_slider.max_value = 20
		head_slider.step = 1
		head_slider.value = float(head_tax)
		head_slider.custom_minimum_size = Vector2(160, 0)
		head_slider.value_changed.connect(func(_v): page._play_ui_sound("ui_slider_tick"))
		head_slider.drag_ended.connect(func(value_changed: bool):
			if not value_changed:
				return
			_apply_tax_change(page, "head_tax", head_slider.value)
		)
		head_slider_row.add_child(head_slider)
		var head_val_label = Label.new()
		head_val_label.text = "%d/户" % head_tax
		head_val_label.add_theme_color_override("font_color", Color("c8b896"))
		head_val_label.add_theme_font_size_override("font_size", 12)
		head_slider.value_changed.connect(func(v: float):
			head_val_label.text = "%d/户" % int(v)
		)
		head_slider_row.add_child(head_val_label)
		head_tax_entry.add_detail(head_slider_row)
	# 收税对象：城镇 + 村庄
	for loc in kingdom_towns:
		var hh: int = int(loc.get("households", 0))
		if hh <= 0:
			continue
		var sub = page._create_entry()
		sub.set_expandable(false)
		var loc_name_str: String = String(loc.get("name", "未知城镇"))
		sub.set_header_text("城镇：%s｜%d户 × %d = %d" % [loc_name_str, hh, head_tax, hh * head_tax])
		head_tax_entry.add_detail(sub)
	for loc in kingdom_villages:
		var hh: int = int(loc.get("households", 0))
		if hh <= 0:
			continue
		var sub = page._create_entry()
		sub.set_expandable(false)
		var loc_name_str: String = String(loc.get("name", "未知村庄"))
		sub.set_header_text("村庄：%s｜%d户 × %d = %d" % [loc_name_str, hh, head_tax, hh * head_tax])
		head_tax_entry.add_detail(sub)
	page.content_container.add_child(head_tax_entry)

	# ---- 产业税 ExpandableEntry ----
	var industry_tax_total = int(total_market_gold * industry_tax_rate)
	var industry_entry = page._create_entry()
	var industry_header = Label.new()
	industry_header.text = "产业税｜税率：%.1f%%｜合计：%d" % [industry_tax_rate * 100.0, industry_tax_total]
	industry_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	industry_header.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	industry_header.add_theme_font_size_override("font_size", 14)
	var industry_slider_btn = page._make_button("调整" if is_king else "🔒")
	if not is_king:
		industry_slider_btn.tooltip_text = "需要国王职位才能调整税收"
		industry_slider_btn.pressed.connect(func(): page._show_notice("只有国王才能调整税收。"))
	industry_entry.set_header([industry_header, industry_slider_btn])
	# 税率滑条（放在子条目之前）
	if is_king:
		var ind_slider_row = HBoxContainer.new()
		ind_slider_row.add_theme_constant_override("separation", 6)
		var ind_slider_label = Label.new()
		ind_slider_label.text = "税率："
		ind_slider_label.add_theme_color_override("font_color", Color("c8b896"))
		ind_slider_label.add_theme_font_size_override("font_size", 12)
		ind_slider_row.add_child(ind_slider_label)
		var ind_slider = HSlider.new()
		ind_slider.min_value = 0
		ind_slider.max_value = 50
		ind_slider.step = 1
		ind_slider.value = industry_tax_rate * 100.0
		ind_slider.custom_minimum_size = Vector2(160, 0)
		ind_slider.value_changed.connect(func(_v): page._play_ui_sound("ui_slider_tick"))
		ind_slider.drag_ended.connect(func(value_changed: bool):
			if not value_changed:
				return
			_apply_tax_change(page, "land_tax_rate", ind_slider.value)
		)
		ind_slider_row.add_child(ind_slider)
		var ind_val_label = Label.new()
		ind_val_label.text = "%.1f%%" % (industry_tax_rate * 100.0)
		ind_val_label.add_theme_color_override("font_color", Color("c8b896"))
		ind_val_label.add_theme_font_size_override("font_size", 12)
		ind_slider.value_changed.connect(func(v: float):
			ind_val_label.text = "%.1f%%" % v
		)
		ind_slider_row.add_child(ind_val_label)
		industry_entry.add_detail(ind_slider_row)
	# 收税对象：城镇（market_gold）
	for loc in kingdom_towns:
		var mg: int = int(loc.get("market_gold", 0))
		if mg <= 0:
			continue
		var sub = page._create_entry()
		sub.set_expandable(false)
		var loc_name_str: String = String(loc.get("name", "未知城镇"))
		sub.set_header_text("城镇：%s｜市集金币%d × %.1f%% ≈ %d" % [loc_name_str, mg, industry_tax_rate * 100.0, int(mg * industry_tax_rate)])
		industry_entry.add_detail(sub)
	page.content_container.add_child(industry_entry)

	# ---- 家族税 ExpandableEntry ----
	var family_tax_total = int(total_family_money * family_tax_rate)
	var family_entry = page._create_entry()
	var family_header = Label.new()
	family_header.text = "家族税｜税率：%.1f%%｜合计：%d" % [family_tax_rate * 100.0, family_tax_total]
	family_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	family_header.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	family_header.add_theme_font_size_override("font_size", 14)
	var family_slider_btn = page._make_button("调整" if is_king else "🔒")
	if not is_king:
		family_slider_btn.tooltip_text = "需要国王职位才能调整税收"
		family_slider_btn.pressed.connect(func(): page._show_notice("只有国王才能调整税收。"))
	family_entry.set_header([family_header, family_slider_btn])
	# 税率滑条（放在子条目之前）
	if is_king:
		var fam_slider_row = HBoxContainer.new()
		fam_slider_row.add_theme_constant_override("separation", 6)
		var fam_slider_label = Label.new()
		fam_slider_label.text = "税率："
		fam_slider_label.add_theme_color_override("font_color", Color("c8b896"))
		fam_slider_label.add_theme_font_size_override("font_size", 12)
		fam_slider_row.add_child(fam_slider_label)
		var fam_slider = HSlider.new()
		fam_slider.min_value = 0
		fam_slider.max_value = 50
		fam_slider.step = 1
		fam_slider.value = family_tax_rate * 100.0
		fam_slider.custom_minimum_size = Vector2(160, 0)
		fam_slider.value_changed.connect(func(_v): page._play_ui_sound("ui_slider_tick"))
		fam_slider.drag_ended.connect(func(value_changed: bool):
			if not value_changed:
				return
			_apply_tax_change(page, "family_tax_rate", fam_slider.value)
		)
		fam_slider_row.add_child(fam_slider)
		var fam_val_label = Label.new()
		fam_val_label.text = "%.1f%%" % (family_tax_rate * 100.0)
		fam_val_label.add_theme_color_override("font_color", Color("c8b896"))
		fam_val_label.add_theme_font_size_override("font_size", 12)
		fam_slider.value_changed.connect(func(v: float):
			fam_val_label.text = "%.1f%%" % v
		)
		fam_slider_row.add_child(fam_val_label)
		family_entry.add_detail(fam_slider_row)
	# 收税对象：各家族
	for fam in kingdom_families:
		var fam_money: int = int(fam.get("resources", {}).get("money", 0))
		if fam_money <= 0:
			continue
		var sub = page._create_entry()
		sub.set_expandable(false)
		var fam_name_str: String = String(fam.get("name", "未知家族"))
		sub.set_header_text("家族：%s｜资金%d × %.1f%% ≈ %d" % [fam_name_str, fam_money, family_tax_rate * 100.0, int(fam_money * family_tax_rate)])
		family_entry.add_detail(sub)
	page.content_container.add_child(family_entry)

	# ---- 粮税 ExpandableEntry ----
	var grain_tax_total = int(total_village_grain * grain_tax_rate)
	var grain_entry = page._create_entry()
	var grain_header = Label.new()
	grain_header.text = "粮税｜税率：%.1f%%｜合计：%d" % [grain_tax_rate * 100.0, grain_tax_total]
	grain_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grain_header.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	grain_header.add_theme_font_size_override("font_size", 14)
	var grain_slider_btn = page._make_button("调整" if is_king else "🔒")
	if not is_king:
		grain_slider_btn.tooltip_text = "需要国王职位才能调整税收"
		grain_slider_btn.pressed.connect(func(): page._show_notice("只有国王才能调整税收。"))
	grain_entry.set_header([grain_header, grain_slider_btn])
	# 税率滑条（放在子条目之前）
	if is_king:
		var gr_slider_row = HBoxContainer.new()
		gr_slider_row.add_theme_constant_override("separation", 6)
		var gr_slider_label = Label.new()
		gr_slider_label.text = "税率："
		gr_slider_label.add_theme_color_override("font_color", Color("c8b896"))
		gr_slider_label.add_theme_font_size_override("font_size", 12)
		gr_slider_row.add_child(gr_slider_label)
		var gr_slider = HSlider.new()
		gr_slider.min_value = 0
		gr_slider.max_value = 50
		gr_slider.step = 1
		gr_slider.value = grain_tax_rate * 100.0
		gr_slider.custom_minimum_size = Vector2(160, 0)
		gr_slider.value_changed.connect(func(_v): page._play_ui_sound("ui_slider_tick"))
		gr_slider.drag_ended.connect(func(value_changed: bool):
			if not value_changed:
				return
			_apply_tax_change(page, "grain_tax_rate", gr_slider.value)
		)
		gr_slider_row.add_child(gr_slider)
		var gr_val_label = Label.new()
		gr_val_label.text = "%.1f%%" % (grain_tax_rate * 100.0)
		gr_val_label.add_theme_color_override("font_color", Color("c8b896"))
		gr_val_label.add_theme_font_size_override("font_size", 12)
		gr_slider.value_changed.connect(func(v: float):
			gr_val_label.text = "%.1f%%" % v
		)
		gr_slider_row.add_child(gr_val_label)
		grain_entry.add_detail(gr_slider_row)
	# 收税对象：村庄（grain）
	for loc in kingdom_villages:
		var loc_food: int = World.get_location_food_total(String(loc.get("id", "")))
		if loc_food <= 0:
			continue
		var sub = page._create_entry()
		sub.set_expandable(false)
		var loc_name_str: String = String(loc.get("name", "未知村庄"))
		sub.set_header_text("村庄：%s｜粮食%d × %.1f%% ≈ %d" % [loc_name_str, loc_food, grain_tax_rate * 100.0, int(loc_food * grain_tax_rate)])
		grain_entry.add_detail(sub)
	page.content_container.add_child(grain_entry)


static func _apply_tax_change(page: Control, key: String, new_value: float) -> void:
	var kingdom: Dictionary = World.get_kingdom(page._current_kingdom_id)
	var economy: Dictionary = kingdom.get("economy", {})
	if key == "head_tax":
		var current: int = int(economy.get(key, 1))
		World.change_kingdom_tax(page._current_kingdom_id, key, int(new_value) - current)
	else:
		var current_rate: float = float(economy.get(key, 0.0))
		World.change_kingdom_tax(page._current_kingdom_id, key, new_value / 100.0 - current_rate)
	page.refresh()
