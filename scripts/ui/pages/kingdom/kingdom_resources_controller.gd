class_name KingdomResourcesController
extends RefCounted


static func render(page: Control) -> void:
	var kingdom: Dictionary = World.get_kingdom(page._current_kingdom_id)
	if kingdom.is_empty():
		page._add_desc_label("未找到王国数据。")
		return

	var kingdom_id = String(kingdom.get("id", page._current_kingdom_id))
	var village_resources = []
	var town_industries = []

	for loc in World.state.locations.values():
		if String(loc.get("kingdom_id", "")) != kingdom_id:
			continue
		var loc_name = String(loc.get("name", "未知地点"))
		var loc_type = String(loc.get("type", ""))
		var loc_id = String(loc.get("id", ""))

		if loc_type == "town":
			var all_industries = []
			# 来源1：location 自身的 industries 数组
			var loc_industries = loc.get("industries", [])
			if loc_industries is Array:
				for ind in loc_industries:
					all_industries.append(ind)
			# 来源2：World.state.industries（按 location_id 匹配）
			if World.state.industries is Dictionary:
				for ind_id in World.state.industries:
					var ind = World.state.industries[ind_id]
					if String(ind.get("location_id", "")) == loc_id:
						all_industries.append(ind)
			# 来源3：World.state.local_industries（遍历 values，按 location_id 匹配）
			if World.state.local_industries is Dictionary:
				for li_id in World.state.local_industries:
					var li = World.state.local_industries[li_id]
					if String(li.get("location_id", "")) == loc_id:
						all_industries.append(li)
			var seen = {}
			for ind in all_industries:
				var ind_name = String(ind.get("name", ""))
				if ind_name != "" and not seen.has(ind_name):
					seen[ind_name] = true
					# 产出字段兼容多种命名
					var output_text = ""
					var og_raw = ind.get("output_goods", {})
					if og_raw is Dictionary and not og_raw.is_empty():
						var parts: Array[String] = []
						for goods_id in og_raw:
							var g_item = World.get_item(String(goods_id))
							parts.append("%s×%d" % [String(g_item.get("name", goods_id)), int(og_raw[goods_id])])
						output_text = ",".join(parts) if not parts.is_empty() else "未知"
					else:
						output_text = String(ind.get("output", ""))
						if output_text == "":
							output_text = String(ind.get("output_type", ""))
						if output_text == "":
							output_text = String(ind.get("product", ""))
					# input_goods 信息
					var input_goods_raw = ind.get("input_goods", {})
					var input_goods_dict = {}
					if input_goods_raw is Dictionary:
						for ig_id in input_goods_raw:
							var ig_item = World.get_item(String(ig_id))
							input_goods_dict[String(ig_item.get("name", ig_id))] = int(input_goods_raw[ig_id])
					town_industries.append({
						"loc_id": loc_id,
						"loc_name": loc_name,
						"name": ind_name,
						"output": output_text,
						"output_goods_raw": og_raw if og_raw is Dictionary else {},
						"input_goods": input_goods_dict,
						"scale": int(ind.get("scale", 0)),
						"expected_scale": int(ind.get("expected_scale", 0)),
						"monthly_cap": int(ind.get("monthly_cap", 0)),
						"monthly_cost": int(ind.get("monthly_cost", 0))
					})

		if loc_type == "village" or loc_type == "sect_village":
			var outputs = loc.get("raw_outputs", {})
			var per_hh: float = float(World.state.game_environment.get("village_output_per_household", 0.42))
			if outputs is Dictionary and not outputs.is_empty():
				for item_id in outputs.keys():
					var item = World.get_item(String(item_id))
					var weight_pct: float = float(outputs[item_id])
					var households: int = int(loc.get("households", 0))
					var monthly_output: int = int(households * weight_pct / 100.0 * per_hh)
					village_resources.append({
						"loc_id": loc_id,
						"loc_name": loc_name,
						"name": String(item.get("name", item_id)),
						"weight": weight_pct,
						"households": households,
						"monthly_output": monthly_output
					})
			else:
				var default_outputs = _generate_default_village_outputs(loc)
				for item_id in default_outputs.keys():
					var item = World.get_item(String(item_id))
					var weight_pct: float = float(default_outputs[item_id])
					var households: int = int(loc.get("households", 0))
					var monthly_output: int = int(households * weight_pct / 100.0 * per_hh)
					village_resources.append({
						"loc_id": loc_id,
						"loc_name": loc_name,
						"name": String(item.get("name", item_id)),
						"weight": weight_pct,
						"households": households,
						"monthly_output": monthly_output
					})

	# 左右分栏
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.content_container.add_child(hbox)

	# 左栏 - 村庄原材料
	var left_vbox = VBoxContainer.new()
	left_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_vbox.add_theme_constant_override("separation", 6)
	hbox.add_child(left_vbox)
	var left_title = Label.new()
	left_title.text = "▸ 村庄原材料"
	left_title.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	left_title.add_theme_font_size_override("font_size", 15)
	left_vbox.add_child(left_title)

	if village_resources.is_empty():
		var empty_label = Label.new()
		empty_label.text = "暂无村庄资源产出"
		empty_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
		left_vbox.add_child(empty_label)
	else:
		# 按商品汇总
		var material_map = {}  # item_name -> {total_monthly_output, villages: [{loc_id, loc_name, weight, households, monthly_output}]}
		for res in village_resources:
			var mat_name = res["name"]
			if not material_map.has(mat_name):
				material_map[mat_name] = {"total_monthly_output": 0, "villages": []}
			material_map[mat_name]["total_monthly_output"] += res["monthly_output"]
			material_map[mat_name]["villages"].append({
				"loc_id": res["loc_id"],
				"loc_name": res["loc_name"],
				"weight": res["weight"],
				"households": res["households"],
				"monthly_output": res["monthly_output"]
			})

		for mat_name in material_map:
			var mat_data = material_map[mat_name]
			var mat_entry = page._create_entry()
			var mat_header = Label.new()
			mat_header.text = "%s（月产出：%d）" % [mat_name, mat_data["total_monthly_output"]]
			mat_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			mat_header.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
			mat_header.add_theme_font_size_override("font_size", 13)
			mat_entry.set_header([mat_header])

			for village in mat_data["villages"]:
				var v_entry = page._create_entry()
				v_entry.set_expandable(false)
				var v_header = Label.new()
				v_header.text = "└ %s" % village["loc_name"]
				v_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				v_header.add_theme_color_override("font_color", Color("c8b896"))
				v_header.add_theme_font_size_override("font_size", 12)

				var v_locate_btn = page._make_button("定位")
				var v_loc_id: String = String(village["loc_id"])
				v_locate_btn.pressed.connect(func():
					page._play_ui_sound("ui_click")
					page.emit_signal("action_requested", &"locate_location", {"location_id": v_loc_id})
				)

				v_entry.set_header([v_header, v_locate_btn])
				v_entry.add_detail_row("户口：%d｜产出权重：%.0f%%｜月产出：%d" % [village["households"], village["weight"], village["monthly_output"]])
				v_entry.add_detail_row("公式：月产出 = 户口 × 产出权重(%%) × 单户口生产力(%.2f)" % float(World.state.game_environment.get("village_output_per_household", 0.42)))
				mat_entry.add_detail(v_entry)

			left_vbox.add_child(mat_entry)

	# 右栏 - 城镇产业（按产业类型分组）
	var right_vbox = VBoxContainer.new()
	right_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vbox.add_theme_constant_override("separation", 6)
	hbox.add_child(right_vbox)
	var right_title = Label.new()
	right_title.text = "▸ 城镇产业"
	right_title.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	right_title.add_theme_font_size_override("font_size", 15)
	right_vbox.add_child(right_title)

	if town_industries.is_empty():
		var empty_label2 = Label.new()
		empty_label2.text = "暂无城镇产业"
		empty_label2.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
		right_vbox.add_child(empty_label2)
	else:
		# 按产业名称分组
		var industry_map = {}  # industry_name -> {total_monthly_output, total_scale, total_monthly_cost, input_goods, towns: [...]}
		for ind in town_industries:
			var ind_name: String = ind["name"]
			if not industry_map.has(ind_name):
				industry_map[ind_name] = {
					"total_monthly_output": 0,
					"total_scale": 0,
					"total_monthly_cost": 0,
					"input_goods": {},
					"output_text": "",
					"output_goods_raw": {},
					"towns": []
				}
			var group = industry_map[ind_name]
			group["total_monthly_output"] += ind["monthly_cap"]
			group["total_scale"] += ind["scale"]
			group["total_monthly_cost"] += ind["monthly_cost"]
			if group["output_text"] == "":
				group["output_text"] = ind["output"]
			if group["output_goods_raw"].is_empty():
				group["output_goods_raw"] = ind["output_goods_raw"]
			# 合并 input_goods
			for ig_name in ind["input_goods"]:
				if not group["input_goods"].has(ig_name):
					group["input_goods"][ig_name] = 0
				group["input_goods"][ig_name] += ind["input_goods"][ig_name] * ind["monthly_cap"]
			group["towns"].append({
				"loc_id": ind["loc_id"],
				"loc_name": ind["loc_name"],
				"scale": ind["scale"],
				"expected_scale": ind.get("expected_scale", 0),
				"monthly_cap": ind["monthly_cap"],
				"monthly_cost": ind["monthly_cost"]
			})

		for ind_name in industry_map:
			var group = industry_map[ind_name]
			var ind_entry = page._create_entry()
			var ind_header = Label.new()
			ind_header.text = "%s（月产出：%d）" % [ind_name, group["total_monthly_output"]]
			ind_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ind_header.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
			ind_header.add_theme_font_size_override("font_size", 13)
			ind_entry.set_header([ind_header])

			# 产业详情：投入品、月成本、月消耗
			var input_parts: Array[String] = []
			for ig_name in group["input_goods"]:
				input_parts.append("%s×%d" % [ig_name, group["input_goods"][ig_name]])
			var input_text = ",".join(input_parts) if not input_parts.is_empty() else "无"
			ind_entry.add_detail_row("产出：%s｜月成本：%d｜月消耗：%s" % [group.get("output_text", "未知"), group["total_monthly_cost"], input_text])

			# 城镇子条目（不可展开）
			for town_data in group["towns"]:
				var t_entry = page._create_entry()
				t_entry.set_expandable(false)
				var t_header = Label.new()
				t_header.text = "└ %s" % town_data["loc_name"]
				t_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				t_header.add_theme_color_override("font_color", Color("c8b896"))
				t_header.add_theme_font_size_override("font_size", 12)

				var t_locate_btn = page._make_button("定位")
				var t_loc_id: String = String(town_data["loc_id"])
				t_locate_btn.pressed.connect(func():
					page._play_ui_sound("ui_click")
					page.emit_signal("action_requested", &"locate_location", {"location_id": t_loc_id})
				)

				t_entry.set_header([t_header, t_locate_btn])
				t_entry.add_detail_row("当前规模：%d｜预期规模：%d｜月产出：%d" % [town_data["scale"], town_data.get("expected_scale", 0), town_data["monthly_cap"]])
				t_entry.add_detail_row("公式：月产出 = 当前规模 / 预期规模 × 基础产能")
				ind_entry.add_detail(t_entry)

			right_vbox.add_child(ind_entry)


static func _generate_default_village_outputs(loc: Dictionary) -> Dictionary:
	var outputs = {}
	var loc_name = String(loc.get("name", ""))
	if loc_name.find("粮") >= 0 or loc_name.find("田") >= 0:
		outputs["grain"] = 60.0
		outputs["herb"] = 40.0
	elif loc_name.find("矿") >= 0 or loc_name.find("石") >= 0:
		outputs["ore"] = 70.0
		outputs["stone"] = 30.0
	elif loc_name.find("林") >= 0 or loc_name.find("木") >= 0:
		outputs["timber"] = 65.0
		outputs["herb"] = 35.0
	elif loc_name.find("渔") >= 0 or loc_name.find("水") >= 0:
		outputs["fish"] = 60.0
		outputs["herb"] = 40.0
	else:
		outputs["grain"] = 50.0
		outputs["herb"] = 30.0
		outputs["timber"] = 20.0
	return outputs
