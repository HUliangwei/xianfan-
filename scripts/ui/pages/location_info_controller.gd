class_name LocationInfoController
extends RefCounted

## 地点信息界面控制器
## 在 popup 内渲染，page 参数为内容 VBoxContainer。


static func render(page: Control, location_id: String) -> void:
	var loc: Dictionary = World.get_location(location_id)
	if loc.is_empty():
		_add_label(page, "地点不存在或数据为空。")
		return

	var loc_name: String = String(loc.get("name", location_id))
	var loc_type: String = String(loc.get("type", ""))
	var type_text: String = "城镇" if loc_type == "town" else "村庄"

	# ---- 基本信息 ----
	var info_entry = _make_entry()
	info_entry.set_header_text("基本信息")
	var info_vbox = VBoxContainer.new()
	info_vbox.add_theme_constant_override("separation", 4)
	info_entry.add_detail(info_vbox)
	info_vbox.add_child(_make_row_label("名称：%s" % loc_name))
	info_vbox.add_child(_make_row_label("类型：%s" % type_text))
	page.add_child(info_entry)

	# ---- 下辖村庄（城镇显示） ----
	if loc_type == "town":
		var villages_entry = _make_entry()
		var village_names: String = ""
		var has_village: bool = false
		for vid in World.state.locations.keys():
			var v: Dictionary = World.state.locations[vid]
			if String(v.get("type", "")) == "village" and String(v.get("parent_town_id", "")) == location_id:
				has_village = true
				if village_names != "":
					village_names += "\n"
				village_names += String(v.get("name", vid))
		if has_village:
			villages_entry.set_header_text("下辖村庄")
		else:
			villages_entry.set_header_text("下辖村庄（无）")
		if has_village:
			var v_label = Label.new()
			v_label.text = village_names
			v_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v_label.add_theme_color_override("font_color", Color("c8b896"))
			v_label.add_theme_font_size_override("font_size", 13)
			villages_entry.add_detail(v_label)
		page.add_child(villages_entry)

	# ---- 所属城镇（村庄显示） ----
	if loc_type == "village":
		var parent_town_id: String = String(loc.get("parent_town_id", ""))
		var town_entry = _make_entry()
		if parent_town_id != "":
			var parent_loc: Dictionary = World.get_location(parent_town_id)
			town_entry.set_header_text("所属城镇：%s" % String(parent_loc.get("name", parent_town_id)))
		else:
			town_entry.set_header_text("所属城镇：无")
		town_entry.set_expandable(false)
		page.add_child(town_entry)

	# ---- 所属个人 ----
	var owner_char_id: String = String(loc.get("lord_character_id", ""))
	if owner_char_id == "":
		owner_char_id = String(loc.get("head_character_id", ""))
	var char_entry = _make_entry()
	if owner_char_id != "":
		var owner_char: Dictionary = World.get_npc(owner_char_id)
		char_entry.set_header_text("所属角色：%s" % String(owner_char.get("name", owner_char_id)))
	else:
		char_entry.set_header_text("所属角色：无")
	char_entry.set_expandable(false)
	page.add_child(char_entry)

	# ---- 所属家族 ----
	var owner_family_id: String = String(loc.get("owner_family_id", ""))
	var family_entry = _make_entry()
	if owner_family_id != "":
		var owner_family: Dictionary = World.get_family(owner_family_id)
		family_entry.set_header_text("所属家族：%s" % String(owner_family.get("name", owner_family_id)))
	else:
		family_entry.set_header_text("所属家族：无")
	family_entry.set_expandable(false)
	page.add_child(family_entry)

	# ---- 所属王国 ----
	var kingdom_id: String = String(loc.get("kingdom_id", ""))
	var kingdom_entry = _make_entry()
	if kingdom_id != "":
		var kingdom: Dictionary = World.get_kingdom(kingdom_id)
		kingdom_entry.set_header_text("所属王国：%s" % String(kingdom.get("name", kingdom_id)))
	else:
		kingdom_entry.set_header_text("所属王国：无")
	kingdom_entry.set_expandable(false)
	page.add_child(kingdom_entry)

	# ---- 地点产业规模 ----
	var industries_entry = _make_entry()
	var industry_count: int = 0
	if World.state.industries != null:
		for ind_id in World.state.industries.keys():
			var ind: Dictionary = World.state.industries[ind_id]
			if String(ind.get("location_id", "")) == location_id:
				industry_count += 1
	if industry_count > 0:
		industries_entry.set_header_text("地点产业规模：%d个产业" % industry_count)
		var ind_list = VBoxContainer.new()
		ind_list.add_theme_constant_override("separation", 2)
		if World.state.industries != null:
			for ind_id in World.state.industries.keys():
				var ind: Dictionary = World.state.industries[ind_id]
				if String(ind.get("location_id", "")) == location_id:
					ind_list.add_child(_make_row_label("  %s（%s）" % [
						String(ind.get("name", ind_id)),
						String(ind.get("type", "未知"))
					]))
		industries_entry.add_detail(ind_list)
	else:
		industries_entry.set_header_text("地点产业规模：无")
		industries_entry.set_expandable(false)
	page.add_child(industries_entry)

	# ---- 地点资源总规模 ----
	var pp: Dictionary = World.get_location_production_profile(location_id)
	var res_entry = _make_entry()
	var resources: Array = pp.get("resources", [])
	if resources.size() > 0:
		res_entry.set_header_text("地点资源总规模：%d类资源" % resources.size())
		var res_list = VBoxContainer.new()
		res_list.add_theme_constant_override("separation", 2)
		for r in resources:
			if r is Dictionary:
				res_list.add_child(_make_row_label("  %s：权重 %d%%" % [
					String(r.get("type", "未知")),
					int(r.get("weight", 0))
				]))
		res_entry.add_detail(res_list)
	else:
		res_entry.set_header_text("地点资源总规模：无")
		res_entry.set_expandable(false)
	page.add_child(res_entry)

	# ---- 驻军规模 ----
	var garrison_total: int = World.get_location_garrison_total(location_id)
	var garrison_capacity: int = World.get_location_garrison_capacity(location_id)
	var garrison_entry = _make_entry()
	garrison_entry.set_header_text("驻军规模：%d / %d" % [garrison_total, garrison_capacity])
	var loc_garrison = loc.get("garrison", {})
	if loc_garrison is Dictionary:
		var soldiers: Dictionary = loc_garrison.get("soldiers", {})
		if not soldiers.is_empty():
			var sol_list = VBoxContainer.new()
			sol_list.add_theme_constant_override("separation", 2)
			for s_type in soldiers.keys():
				sol_list.add_child(_make_row_label("  %s：%d" % [String(s_type), int(soldiers[s_type])]))
			garrison_entry.add_detail(sol_list)
	else:
		garrison_entry.set_expandable(false)
	page.add_child(garrison_entry)

	# ---- 仓库规模 ----
	var wh: Dictionary = World.get_location_warehouse(location_id)
	var treasury: int = World.get_location_treasury(location_id)
	var wh_entry = _make_entry()
	var item_count: int = wh.size()
	wh_entry.set_header_text("仓库规模：%d种物品｜金库：%d" % [item_count, treasury])
	if not wh.is_empty():
		var wh_list = VBoxContainer.new()
		wh_list.add_theme_constant_override("separation", 2)
		for item_id in wh.keys():
			var item: Dictionary = World.get_item(String(item_id))
			wh_list.add_child(_make_row_label("  %s x %d" % [
				String(item.get("name", item_id)),
				int(wh[item_id])
			]))
		wh_entry.add_detail(wh_list)
	else:
		wh_entry.set_expandable(false)
	page.add_child(wh_entry)


# ============================================================
# 辅助函数
# ============================================================

static func _make_entry() -> ExpandableEntry:
	var entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
	var entry: ExpandableEntry = entry_scene.instantiate() as ExpandableEntry
	return entry


static func _make_row_label(text: String) -> Label:
	var label = Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color("c8b896"))
	label.add_theme_font_size_override("font_size", 13)
	return label


static func _add_label(parent: Control, text: String) -> void:
	var label = Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
	label.add_theme_font_size_override("font_size", 13)
	parent.add_child(label)
