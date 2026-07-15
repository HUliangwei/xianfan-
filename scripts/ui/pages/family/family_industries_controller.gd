class_name FamilyIndustriesController
extends RefCounted

const ExpandableEntry = preload("res://scripts/ui/components/expandable_entry.gd")


static func render(page: Control, family_id: String) -> void:
	var family: Dictionary = World.get_family(family_id)
	if family.is_empty():
		_add_hint(page, "未找到该家族。")
		return

	var industries: Array = family.get("industries", [])
	if industries.is_empty() and String(family_id) == String(World.state.player_family_id):
		industries = World.state.local_industries.keys()
	if industries.is_empty():
		_add_hint(page, "家族产业：无")
		return

	# 计算所有产业的月盈亏
	var total_industry_profit: int = 0
	var industry_profits = {}  # industry_id -> profit
	for industry_id in industries:
		var industry: Dictionary = World.state.local_industries.get(String(industry_id), {})
		if industry.is_empty():
			continue
		var profit: int = _calc_industry_profit(industry)
		industry_profits[String(industry_id)] = profit
		var share_pct: int = int(industry.get("shares", {}).get(String(family_id), 0))
		total_industry_profit += profit * share_pct / 100

	# ---- 成员盈亏分配条目 ----
	var member_ids: Array = family.get("members", [])
	var member_ratios = {}  # npc_id -> ratio (int 0-100)
	var member_ratio_labels = {}  # npc_id -> Label
	var member_profit_labels = {}  # npc_id -> Label
	var family_remain_ratio: int = 100
	var family_remain_label: Label
	var family_profit_label: Label
	var family_money_label: Label

	var dist_entry = _create_entry()
	var dist_header_hbox = HBoxContainer.new()
	dist_header_hbox.add_theme_constant_override("separation", 8)
	var dist_title = Label.new()
	dist_title.text = "成员盈亏分配"
	dist_title.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	dist_title.add_theme_font_size_override("font_size", 14)
	dist_header_hbox.add_child(dist_title)
	var dist_profit_label = Label.new()
	dist_profit_label.text = "总月盈亏：%d" % total_industry_profit
	if total_industry_profit >= 0:
		dist_profit_label.add_theme_color_override("font_color", Color(0.4, 0.8, 0.4, 1))
	else:
		dist_profit_label.add_theme_color_override("font_color", Color(0.8, 0.4, 0.4, 1))
	dist_profit_label.add_theme_font_size_override("font_size", 13)
	dist_header_hbox.add_child(dist_profit_label)
	dist_entry.set_header([dist_header_hbox])

	# 展开后显示每个成员的分配比例
	for m_id in member_ids:
		var npc: Dictionary = World.get_npc(String(m_id))
		if npc.is_empty():
			continue
		var captured_mid: String = String(m_id)
		var member_name: String = String(npc.get("name", captured_mid))
		member_ratios[captured_mid] = 0

		var member_row = HBoxContainer.new()
		member_row.add_theme_constant_override("separation", 6)

		var m_name_label = Label.new()
		m_name_label.text = member_name
		m_name_label.custom_minimum_size = Vector2(80, 0)
		m_name_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
		m_name_label.add_theme_font_size_override("font_size", 12)
		member_row.add_child(m_name_label)

		var ratio_label = Label.new()
		ratio_label.text = "0%"
		ratio_label.custom_minimum_size = Vector2(40, 0)
		ratio_label.add_theme_color_override("font_color", Color("c8b896"))
		ratio_label.add_theme_font_size_override("font_size", 12)
		member_ratio_labels[captured_mid] = ratio_label
		member_row.add_child(ratio_label)

		var slider = HSlider.new()
		slider.min_value = 0
		slider.max_value = 100
		slider.step = 1
		slider.value = 0
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		member_row.add_child(slider)

		var profit_label = Label.new()
		profit_label.text = "月盈亏：0"
		profit_label.custom_minimum_size = Vector2(100, 0)
		profit_label.add_theme_color_override("font_color", Color("c8b896"))
		profit_label.add_theme_font_size_override("font_size", 12)
		member_profit_labels[captured_mid] = profit_label
		member_row.add_child(profit_label)

		dist_entry.add_detail(member_row)

		# 滑块变化回调
		slider.value_changed.connect(func(val: float):
			var new_ratio: int = int(val)
			var used: int = 0
			for other_id in member_ratios:
				if other_id != captured_mid:
					used += member_ratios[other_id]
			if used + new_ratio > 100:
				new_ratio = 100 - used
				slider.value = float(new_ratio)
			member_ratios[captured_mid] = new_ratio
			member_ratio_labels[captured_mid].text = "%d%%" % new_ratio
			var m_profit: int = total_industry_profit * new_ratio / 100
			member_profit_labels[captured_mid].text = "月盈亏：%d" % m_profit
			# 更新家族剩余
			family_remain_ratio = 100
			for rid in member_ratios:
				family_remain_ratio -= member_ratios[rid]
			if family_remain_label:
				family_remain_label.text = "%d%%" % family_remain_ratio
			if family_profit_label:
				var f_profit: int = total_industry_profit * family_remain_ratio / 100
				family_profit_label.text = "家族月盈亏：%d" % f_profit
		)

	# 家族剩余盈亏分配
	var family_remain_row = HBoxContainer.new()
	family_remain_row.add_theme_constant_override("separation", 6)
	var fr_name_label = Label.new()
	fr_name_label.text = "家族剩余"
	fr_name_label.custom_minimum_size = Vector2(80, 0)
	fr_name_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	fr_name_label.add_theme_font_size_override("font_size", 12)
	family_remain_row.add_child(fr_name_label)
	family_remain_label = Label.new()
	family_remain_label.text = "100%"
	family_remain_label.custom_minimum_size = Vector2(40, 0)
	family_remain_label.add_theme_color_override("font_color", Color("c8b896"))
	family_remain_label.add_theme_font_size_override("font_size", 12)
	family_remain_row.add_child(family_remain_label)
	# 空占位（对齐滑条列）
	var fr_spacer = Control.new()
	fr_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	family_remain_row.add_child(fr_spacer)
	family_profit_label = Label.new()
	family_profit_label.text = "家族月盈亏：%d" % total_industry_profit
	family_profit_label.custom_minimum_size = Vector2(100, 0)
	family_profit_label.add_theme_color_override("font_color", Color("c8b896"))
	family_profit_label.add_theme_font_size_override("font_size", 12)
	family_remain_row.add_child(family_profit_label)
	dist_entry.add_detail(family_remain_row)

	# 家族资金
	var family_res: Dictionary = family.get("resources", {})
	var money_row = HBoxContainer.new()
	money_row.add_theme_constant_override("separation", 6)
	var money_key = Label.new()
	money_key.text = "家族资金"
	money_key.custom_minimum_size = Vector2(80, 0)
	money_key.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	money_key.add_theme_font_size_override("font_size", 12)
	money_row.add_child(money_key)
	family_money_label = Label.new()
	family_money_label.text = "%d 金币" % int(family_res.get("money", 0))
	family_money_label.add_theme_color_override("font_color", Color("c8b896"))
	family_money_label.add_theme_font_size_override("font_size", 12)
	money_row.add_child(family_money_label)
	dist_entry.add_detail(money_row)

	# 个人与家族资金调拨
	var alloc_family_money: int = int(family.get("resources", {}).get("money", 0))
	var alloc_personal_money: int = World.get_player_carried_money()
	var family_total: int = alloc_personal_money + alloc_family_money

	var fund_row = HBoxContainer.new()
	fund_row.add_theme_constant_override("separation", 8)
	var p_label = Label.new()
	p_label.text = "个人 %d" % alloc_personal_money
	p_label.add_theme_color_override("font_color", Color("c8b896"))
	p_label.add_theme_font_size_override("font_size", 12)
	fund_row.add_child(p_label)
	var fund_slider = HSlider.new()
	fund_slider.min_value = 0
	fund_slider.max_value = maxi(family_total, 1)
	fund_slider.step = 1
	fund_slider.value = alloc_personal_money
	fund_slider.custom_minimum_size = Vector2(160, 0)
	fund_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var f_label = Label.new()
	f_label.text = "家族 %d" % alloc_family_money
	f_label.add_theme_color_override("font_color", Color("c8b896"))
	f_label.add_theme_font_size_override("font_size", 12)
	fund_slider.value_changed.connect(func(v: float):
		p_label.text = "个人 %d" % int(v)
		f_label.text = "家族 %d" % (family_total - int(v))
	)
	fund_slider.drag_ended.connect(func(value_changed: bool):
		if not value_changed:
			return
		var new_personal: int = int(fund_slider.value)
		var new_family: int = family_total - new_personal
		World.state.personal_money["player"] = new_personal
		var fam: Dictionary = World.get_family(family_id)
		var fam_res: Dictionary = fam.get("resources", {})
		fam_res["money"] = new_family
		fam["resources"] = fam_res
		page.refresh()
	)
	fund_row.add_child(fund_slider)
	fund_row.add_child(f_label)
	dist_entry.add_detail(fund_row)

	page.content_container.add_child(dist_entry)

	# ---- 产业条目（按产业名称分组）----
	# 先收集所有有效产业
	var valid_industries = []  # Array of Dictionary
	for industry_id in industries:
		var industry: Dictionary = World.state.local_industries.get(String(industry_id), {})
		if industry.is_empty():
			continue
		valid_industries.append(industry)

	# 按产业名称分组
	var industry_groups = {}  # name -> Array of Dictionary
	for ind in valid_industries:
		var ind_name: String = String(ind.get("name", "未知产业"))
		if not industry_groups.has(ind_name):
			industry_groups[ind_name] = []
		industry_groups[ind_name].append(ind)

	for ind_name in industry_groups:
		var group: Array = industry_groups[ind_name]
		var group_total_output: Dictionary = {}
		var group_total_profit: int = 0
		var group_family_share: int = 0
		var group_family_profit: int = 0

		for ind in group:
			var output_goods: Dictionary = ind.get("output_goods", {})
			for item_id in output_goods:
				var key: String = String(item_id)
				group_total_output[key] = int(group_total_output.get(key, 0)) + int(output_goods[item_id])
			var profit: int = industry_profits.get(String(ind.get("id", "")), 0)
			var share: int = int(ind.get("shares", {}).get(String(family_id), 0))
			group_total_profit += profit
			group_family_share += share
			group_family_profit += profit * share / 100

		var group_entry = _create_entry()
		var group_header_hbox = HBoxContainer.new()
		group_header_hbox.add_theme_constant_override("separation", 8)
		var group_title = Label.new()
		group_title.text = ind_name
		group_title.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		group_title.add_theme_font_size_override("font_size", 14)
		group_header_hbox.add_child(group_title)
		var group_share_label = Label.new()
		group_share_label.text = "持股%d%%" % group_family_share
		group_share_label.add_theme_color_override("font_color", Color("c8b896"))
		group_share_label.add_theme_font_size_override("font_size", 12)
		group_header_hbox.add_child(group_share_label)
		var group_profit_lbl = Label.new()
		group_profit_lbl.text = "本月盈亏：%d" % group_family_profit
		if group_family_profit >= 0:
			group_profit_lbl.add_theme_color_override("font_color", Color(0.4, 0.8, 0.4, 1))
		else:
			group_profit_lbl.add_theme_color_override("font_color", Color(0.8, 0.4, 0.4, 1))
		group_profit_lbl.add_theme_font_size_override("font_size", 12)
		group_header_hbox.add_child(group_profit_lbl)
		var group_dividend_lbl = Label.new()
		group_dividend_lbl.text = "预计分红：%d" % max(0, group_family_profit)
		group_dividend_lbl.add_theme_color_override("font_color", Color(0.82, 0.72, 0.4, 1))
		group_dividend_lbl.add_theme_font_size_override("font_size", 12)
		group_header_hbox.add_child(group_dividend_lbl)
		group_entry.set_header([group_header_hbox])

		# 展开详情：产业总收入、总成本、总利润
		var total_revenue: int = 0
		var total_cost: int = 0
		for ind in group:
			var ind_profit: int = industry_profits.get(String(ind.get("id", "")), 0)
			var ind_cost: int = int(ind.get("monthly_cost", 0))
			var ind_revenue: int = ind_profit + ind_cost
			total_revenue += ind_revenue
			total_cost += ind_cost
		group_entry.add_detail_row("产业总收入：%d  总成本：%d  总利润：%d" % [total_revenue, total_cost, group_total_profit], 12, Color("c8b896"))
		group_entry.add_detail_row("产出：%s" % FormatUtils.format_goods_dict(group_total_output), 12, Color("c8b896"))

		# 每个城镇子条目
		for ind in group:
			var captured_ind_id: String = String(ind.get("id", ""))
			var loc: Dictionary = World.get_location(String(ind.get("location_id", "")))
			var town_name: String = String(loc.get("name", String(ind.get("location_id", ""))))
			var share: int = int(ind.get("shares", {}).get(String(family_id), 0))
			var ind_profit: int = industry_profits.get(captured_ind_id, 0)
			var family_share_profit: int = ind_profit * share / 100

			var town_entry = _create_entry()
			town_entry.set_expandable(false)

			var town_header_hbox = HBoxContainer.new()
			town_header_hbox.add_theme_constant_override("separation", 8)
			var town_label = Label.new()
			town_label.text = town_name
			town_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
			town_label.add_theme_font_size_override("font_size", 13)
			town_header_hbox.add_child(town_label)
			var share_label = Label.new()
			share_label.text = "持股%d%%" % share
			share_label.add_theme_color_override("font_color", Color("c8b896"))
			share_label.add_theme_font_size_override("font_size", 12)
			town_header_hbox.add_child(share_label)
			town_entry.set_header([town_header_hbox])

			var detail_text: String = "预期规模：%d  当前规模：%d  产能：%d  月盈亏：%d（家族：%d）" % [
				int(ind.get("expected_scale", 0)),
				int(ind.get("scale", 0)),
				int(ind.get("monthly_cap", 0)),
				ind_profit,
				family_share_profit
			]
			town_entry.add_detail_row(detail_text, 12, Color("c8b896"))

			group_entry.add_detail(town_entry)

		page.content_container.add_child(group_entry)


static func _calc_industry_profit(industry: Dictionary) -> int:
	var location_id: String = String(industry.get("location_id", ""))
	var monthly_cap: int = int(industry.get("monthly_cap", 0))
	var output_goods: Dictionary = industry.get("output_goods", {})
	var input_goods: Dictionary = industry.get("input_goods", {})
	var monthly_cost: int = int(industry.get("monthly_cost", 0))

	var revenue: int = 0
	for item_id in output_goods:
		var iid: String = String(item_id)
		var price: int = World.get_market_price(location_id, iid)
		if price <= 0:
			price = World.get_item_base_price(iid)
		revenue += int(output_goods[item_id]) * price * monthly_cap

	var cost: int = monthly_cost
	for item_id in input_goods:
		var iid: String = String(item_id)
		var price: int = World.get_market_price(location_id, iid)
		if price <= 0:
			price = World.get_item_base_price(iid)
		cost += int(input_goods[item_id]) * price * monthly_cap

	return revenue - cost


static func _create_entry() -> ExpandableEntry:
	var entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
	var entry: ExpandableEntry = entry_scene.instantiate() as ExpandableEntry
	return entry


static func _add_hint(page: Control, text: String) -> void:
	var hint = Label.new()
	hint.text = text
	hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
	hint.add_theme_font_size_override("font_size", 13)
	page.content_container.add_child(hint)
