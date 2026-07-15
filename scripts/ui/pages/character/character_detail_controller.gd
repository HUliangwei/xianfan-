class_name CharacterDetailController
extends RefCounted

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")

const SIX_STAT_KEYS := ["wisdom", "body", "martial", "riding", "command", "charm"]
const SIX_STAT_LABELS := {"wisdom": "智", "body": "体", "martial": "武", "riding": "骑", "command": "统", "charm": "魅"}
const EQUIP_SLOTS := ["weapon", "armor", "mount", "accessory"]
const EQUIP_SLOT_NAMES := {"weapon": "武器", "armor": "防具", "mount": "坐骑", "accessory": "饰品"}


static func show_detail_view(page: Control, record: Dictionary) -> void:
	page._clear(page.content_container)

	var top = HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	top.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.content_container.add_child(top)

	# === 左栏：2D模型 + 路径编辑 ===
	var left = VBoxContainer.new()
	left.custom_minimum_size = Vector2(260, 0)
	top.add_child(left)

	var model_panel = PanelContainer.new()
	model_panel.custom_minimum_size = Vector2(260, 280)
	var mp_style = StyleBoxFlat.new()
	mp_style.bg_color = Color(0.13, 0.086, 0.059, 0.7)
	mp_style.border_color = Color(0.463, 0.314, 0.169, 0.4)
	mp_style.set_border_width_all(1)
	mp_style.set_corner_radius_all(4)
	model_panel.add_theme_stylebox_override("panel", mp_style)
	left.add_child(model_panel)

	var model_holder = Control.new()
	model_holder.custom_minimum_size = Vector2(252, 272)
	model_holder.clip_contents = true
	model_panel.add_child(model_holder)

	var model_rect = TextureRect.new()
	model_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	model_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	model_rect.custom_minimum_size = Vector2(252, 272)
	model_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	model_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	model_holder.add_child(model_rect)
	page.set_meta("_model_rect", model_rect)

	var model_path = _get_npc_model_path(page.get_meta("_npc_id"))
	if model_path != "" and ResourceLoader.exists(model_path):
		model_rect.texture = load(model_path)

	# 模型路径编辑器
	var path_row = HBoxContainer.new()
	path_row.add_theme_constant_override("separation", 4)
	left.add_child(path_row)
	var path_label = Label.new()
	path_label.text = "模型路径"
	path_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	path_label.add_theme_font_size_override("font_size", 11)
	path_row.add_child(path_label)
	var path_input = LineEdit.new()
	path_input.text = model_path
	path_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	path_input.custom_minimum_size = Vector2(0, 24)
	path_input.add_theme_font_size_override("font_size", 10)
	path_row.add_child(path_input)
	var save_btn = _make_small_button(page, "保存")
	save_btn.custom_minimum_size = Vector2(40, 24)
	save_btn.pressed.connect(func():
		_save_model_path(page, path_input.text)
	)
	path_row.add_child(save_btn)

	# 选择外观按钮
	var appearance_btn = _make_small_button(page, "选择外观")
	appearance_btn.custom_minimum_size = Vector2(0, 26)
	appearance_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	appearance_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		CharacterGiftController.show_appearance_selector(page)
	)
	left.add_child(appearance_btn)

	# === 中栏：角色信息 + 装备（2x2） ===
	var center = PanelContainer.new()
	center.custom_minimum_size = Vector2(240, 0)
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var cp_style = StyleBoxFlat.new()
	cp_style.bg_color = Color(0.13, 0.086, 0.059, 0.85)
	cp_style.border_color = Color(0.463, 0.314, 0.169, 0.6)
	cp_style.set_border_width_all(1)
	cp_style.set_corner_radius_all(4)
	cp_style.content_margin_left = 10.0
	cp_style.content_margin_top = 8.0
	cp_style.content_margin_right = 10.0
	cp_style.content_margin_bottom = 8.0
	center.add_theme_stylebox_override("panel", cp_style)
	top.add_child(center)

	var center_box = VBoxContainer.new()
	center_box.add_theme_constant_override("separation", 6)
	center.add_child(center_box)

	# 信息标签（统一格式，无论玩家还是NPC都使用record字段）
	var info_label = Label.new()
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.add_theme_color_override("font_color", Color("c8b896"))
	info_label.add_theme_font_size_override("font_size", 14)

	var family: Dictionary = World.get_family(String(record.get("family_id", "")))
	var kingdom: Dictionary = World.get_kingdom(String(record.get("kingdom_id", "")))
	var stats_data: Dictionary = record.get("stats", {})

	if page.get_meta("_is_player"):
		var family_resources: Dictionary = family.get("resources", {})
		var body_val: int = max(int(stats_data.get("body", 0)), int(World.state.player_vitality))
		info_label.text = "身份：%s\n家族：%s｜王国：%s\n境界：%s｜灵根：%s\n个人资金：%d\n朋友：%s\n敌人：%s\n家族资金：%d｜粮食：%d\n体力：%d" % [
			String(record.get("role", "")),
			String(family.get("name", "")),
			String(kingdom.get("name", record.get("kingdom_id", "无"))),
			String(record.get("cultivation_stage", "凡人")),
			String(record.get("spiritual_root", "无灵根")),
			int(record.get("personal_money", World.get_player_carried_money())),
			_format_social_names(true),
			_format_social_names(false),
			int(family_resources.get("money", 0)),
			int(family_resources.get("food", 0)),
			body_val,
		]
	else:
		info_label.text = "身份：%s\n年龄：%d｜性别：%s\n境界：%s｜灵根：%s\n家族：%s｜王国：%s\n位置：%s｜关系：%d" % [
			String(record.get("role", "")),
			int(record.get("age", 0)),
			String(record.get("gender", "")),
			String(record.get("cultivation_stage", "凡人")),
			String(record.get("spiritual_root", "无灵根")),
			String(family.get("name", "")),
			String(kingdom.get("name", "")),
			_npc_location_summary(record),
			int(record.get("relation_to_player", 0)),
		]
	center_box.add_child(info_label)

	# 显示职务
	var offices: Array = World.get_npc_offices(page.get_meta("_npc_id"))
	if not offices.is_empty():
		var office_texts: Array = []
		for office in offices:
			if office is Dictionary:
				var title: String = String(office.get("title", ""))
				var loc_id: String = String(office.get("location_id", ""))
				var loc: Dictionary = World.get_location(loc_id)
				var loc_name: String = String(loc.get("name", loc_id))
				office_texts.append("%s（%s）" % [title, loc_name])
		var office_label = Label.new()
		office_label.text = "职务：" + "、".join(office_texts)
		office_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		office_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		office_label.add_theme_font_size_override("font_size", 13)
		center_box.add_child(office_label)

	# 链接按钮行
	var link_row = HBoxContainer.new()
	link_row.add_theme_constant_override("separation", 5)
	center_box.add_child(link_row)
	_add_link_buttons(page, link_row, record)

	# 装备标签
	var equip_title = Label.new()
	equip_title.text = "装备"
	equip_title.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	equip_title.add_theme_font_size_override("font_size", 13)
	center_box.add_child(equip_title)

	# 装备网格 2x2
	var equipment: Dictionary = record.get("equipment", {})
	var equip_grid = GridContainer.new()
	equip_grid.columns = 2
	equip_grid.add_theme_constant_override("h_separation", 8)
	equip_grid.add_theme_constant_override("v_separation", 8)
	center_box.add_child(equip_grid)

	for slot_name in EQUIP_SLOTS:
		var item_id: String = String(equipment.get(slot_name, ""))
		# 每格：图标+名称+查看
		var slot_box = VBoxContainer.new()
		slot_box.add_theme_constant_override("separation", 2)
		equip_grid.add_child(slot_box)

		# 槽名
		var slot_label = Label.new()
		slot_label.text = String(EQUIP_SLOT_NAMES.get(slot_name, slot_name))
		slot_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
		slot_label.add_theme_font_size_override("font_size", 13)
		slot_box.add_child(slot_label)

		# 图标+名称行
		var icon_name_row = HBoxContainer.new()
		icon_name_row.add_theme_constant_override("separation", 4)
		slot_box.add_child(icon_name_row)

		var icon_panel = PanelContainer.new()
		icon_panel.custom_minimum_size = Vector2(40, 40)
		var icon_style = StyleBoxFlat.new()
		icon_style.bg_color = Color(0.208, 0.133, 0.086, 0.7)
		icon_style.border_color = Color(0.463, 0.314, 0.169, 0.6)
		icon_style.set_border_width_all(1)
		icon_style.set_corner_radius_all(4)
		icon_panel.add_theme_stylebox_override("panel", icon_style)
		icon_name_row.add_child(icon_panel)

		if item_id != "":
			var item: Dictionary = World.get_item(item_id)
			var icon = TextureRect.new()
			icon.custom_minimum_size = Vector2(28, 28)
			icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			var image_path: String = String(item.get("image", ""))
			if image_path != "" and ResourceLoader.exists(image_path):
				icon.texture = load(image_path)
			else:
				var id_path = "res://assets/items/%s.png" % item_id
				if ResourceLoader.exists(id_path):
					icon.texture = load(id_path)
			var icon_margin = MarginContainer.new()
			icon_margin.add_theme_constant_override("margin_left", 2)
			icon_margin.add_theme_constant_override("margin_top", 2)
			icon_margin.add_theme_constant_override("margin_right", 2)
			icon_margin.add_theme_constant_override("margin_bottom", 2)
			icon_margin.add_child(icon)
			icon_panel.add_child(icon_margin)
			icon_panel.tooltip_text = String(item.get("name", item_id))

			var name_label = Label.new()
			name_label.text = String(item.get("name", item_id))
			name_label.add_theme_color_override("font_color", Color("c8b896"))
			name_label.add_theme_font_size_override("font_size", 13)
			name_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			icon_name_row.add_child(name_label)

			var view_btn = _make_small_button(page, "查看")
			view_btn.pressed.connect(func():
				page._play_ui_sound("ui_click")
				page.emit_signal("action_requested", &"item_detail", {"item_id": item_id})
			)
			slot_box.add_child(view_btn)
		else:
			var empty_icon = Label.new()
			empty_icon.text = "空"
			empty_icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			empty_icon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			empty_icon.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4, 1))
			icon_panel.add_child(empty_icon)
			var empty_label = Label.new()
			empty_label.text = "未装备"
			empty_label.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4, 1))
			empty_label.add_theme_font_size_override("font_size", 13)
			empty_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			icon_name_row.add_child(empty_label)

	# === 右栏：雷达图 + 成长 ===
	var right = VBoxContainer.new()
	right.custom_minimum_size = Vector2(230, 0)
	top.add_child(right)

	# 雷达图
	var radar_panel = PanelContainer.new()
	radar_panel.custom_minimum_size = Vector2(230, 210)
	var rp_style = StyleBoxFlat.new()
	rp_style.bg_color = Color(0.13, 0.086, 0.059, 0.7)
	rp_style.border_color = Color(0.463, 0.314, 0.169, 0.4)
	rp_style.set_border_width_all(1)
	rp_style.set_corner_radius_all(4)
	rp_style.content_margin_left = 4.0
	rp_style.content_margin_top = 4.0
	rp_style.content_margin_right = 4.0
	rp_style.content_margin_bottom = 4.0
	radar_panel.add_theme_stylebox_override("panel", rp_style)
	right.add_child(radar_panel)

	var radar_container = Control.new()
	radar_container.custom_minimum_size = Vector2(218, 198)
	radar_container.clip_contents = true
	radar_panel.add_child(radar_container)
	_build_radar(page, radar_container, record.get("stats", {}))

	# 六维成长
	var growth_panel = PanelContainer.new()
	growth_panel.custom_minimum_size = Vector2(230, 148)
	var gp_style = StyleBoxFlat.new()
	gp_style.bg_color = Color(0.13, 0.086, 0.059, 0.7)
	gp_style.border_color = Color(0.463, 0.314, 0.169, 0.4)
	gp_style.set_border_width_all(1)
	gp_style.set_corner_radius_all(4)
	gp_style.content_margin_left = 6.0
	gp_style.content_margin_top = 6.0
	gp_style.content_margin_right = 6.0
	gp_style.content_margin_bottom = 6.0
	growth_panel.add_theme_stylebox_override("panel", gp_style)
	right.add_child(growth_panel)

	var growth_box = VBoxContainer.new()
	growth_box.add_theme_constant_override("separation", 2)
	growth_panel.add_child(growth_box)
	var growth_title = Label.new()
	growth_title.text = "六维成长"
	growth_title.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	growth_title.add_theme_font_size_override("font_size", 14)
	growth_box.add_child(growth_title)

	var stats: Dictionary = record.get("stats", {})
	var stat_exp: Dictionary = record.get("stat_exp", {})
	for stat_id in SIX_STAT_KEYS:
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		growth_box.add_child(row)
		var label = Label.new()
		label.custom_minimum_size = Vector2(50, 0)
		label.text = "%s %d" % [SIX_STAT_LABELS.get(stat_id, ""), _stat_value(page, stats, stat_id)]
		label.add_theme_color_override("font_color", Color("c8b896"))
		label.add_theme_font_size_override("font_size", 13)
		row.add_child(label)
		var bar = ProgressBar.new()
		bar.max_value = 100
		bar.value = _stat_exp_value(stat_exp, stat_id)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.custom_minimum_size = Vector2(60, 0)
		bar.tooltip_text = "%s经验：%d/100" % [SIX_STAT_LABELS.get(stat_id, ""), int(bar.value)]
		row.add_child(bar)


static func _add_link_buttons(page: Control, link_row: HBoxContainer, npc: Dictionary) -> void:
	if page.get_meta("_is_player"):
		var family_btn = _make_link_button(page, "家族")
		family_btn.pressed.connect(func():
			page._play_ui_sound("ui_click")
			page.emit_signal("action_requested", &"family", {"family_id": World.state.player_family_id})
		)
		link_row.add_child(family_btn)
		var family: Dictionary = World.get_player_family()
		var kingdom_btn = _make_link_button(page, "王国")
		kingdom_btn.pressed.connect(func():
			page._play_ui_sound("ui_click")
			page.emit_signal("action_requested", &"kingdom", {"kingdom_id": String(family.get("kingdom_id", ""))})
		)
		link_row.add_child(kingdom_btn)
		var linggen_btn = _make_link_button(page, "灵根")
		linggen_btn.pressed.connect(func():
			page._play_ui_sound("ui_click")
			page.emit_signal("action_requested", &"concept_detail", {"title": "灵根", "text": page._concept_text("灵根")})
		)
		link_row.add_child(linggen_btn)
		var is_mortal: bool = String(World.state.player_cultivation_stage) == "凡人"
		var sect_btn = _make_link_button(page, "仙门")
		sect_btn.pressed.connect(func():
			page._play_ui_sound("ui_click")
			page.emit_signal("action_requested", &"notice", {"text": "仙门界面后续接入。"})
		)
		if is_mortal:
			sect_btn.disabled = true
			sect_btn.tooltip_text = "玩家仍是凡人，仙门相关入口暂不可用。"
		link_row.add_child(sect_btn)
	else:
		var family_btn = _make_link_button(page, "家族")
		family_btn.pressed.connect(func():
			page._play_ui_sound("ui_click")
			page.emit_signal("action_requested", &"family", {"family_id": String(npc.get("family_id", ""))})
		)
		link_row.add_child(family_btn)
		var kingdom_btn = _make_link_button(page, "王国")
		kingdom_btn.pressed.connect(func():
			page._play_ui_sound("ui_click")
			page.emit_signal("action_requested", &"kingdom", {"kingdom_id": String(npc.get("kingdom_id", ""))})
		)
		link_row.add_child(kingdom_btn)
		var linggen_btn = _make_link_button(page, "灵根")
		linggen_btn.pressed.connect(func():
			page._play_ui_sound("ui_click")
			page.emit_signal("action_requested", &"concept_detail", {"title": "灵根", "text": page._concept_text("灵根")})
		)
		link_row.add_child(linggen_btn)


static func _build_radar(page: Control, container: Control, stats: Dictionary) -> void:
	var keys = SIX_STAT_KEYS
	var labels = SIX_STAT_LABELS
	var center = Vector2(109, 99)
	var max_radius = 58.0

	for ring_val in [0.33, 0.66, 1.0]:
		var poly = Polygon2D.new()
		var pts = PackedVector2Array()
		for i in range(keys.size()):
			var angle = -PI / 2.0 + TAU * float(i) / float(keys.size())
			var a_cos: float = cos(angle)
			var a_sin: float = sin(angle)
			pts.append(center + Vector2(a_cos, a_sin) * max_radius * ring_val)
		poly.polygon = pts
		poly.color = Color(0.45, 0.32, 0.16, 0.18)
		container.add_child(poly)

	var data_poly = Polygon2D.new()
	var data_pts = PackedVector2Array()
	for i in range(keys.size()):
		var angle = -PI / 2.0 + TAU * float(i) / float(keys.size())
		var a_cos: float = cos(angle)
		var a_sin: float = sin(angle)
		var raw_value: int = _stat_value(page, stats, keys[i])
		var value: float = clamp(float(raw_value) / 100.0, 0.05, 1.0)
		data_pts.append(center + Vector2(a_cos, a_sin) * max_radius * value)
		var lbl = Label.new()
		lbl.text = "%s%d" % [labels.get(keys[i], ""), raw_value]
		lbl.position = center + Vector2(a_cos, a_sin) * (max_radius + 14.0) - Vector2(16, 8)
		lbl.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
		lbl.add_theme_font_size_override("font_size", 12)
		container.add_child(lbl)
	data_poly.polygon = data_pts
	data_poly.color = Color(0.95, 0.62, 0.2, 0.42)
	container.add_child(data_poly)


static func _get_npc_model_path(npc_id: String) -> String:
	var npc: Dictionary = World.get_npc(npc_id)
	var sprite_id: String = String(npc.get("character_sprite_id", ""))
	if sprite_id != "":
		var model: String = World.get_character_model_path(sprite_id)
		if model != "" and ResourceLoader.exists(model):
			return model
	var custom_sprites = npc.get("custom_sprites", {})
	if custom_sprites is Dictionary:
		var idle: String = String(custom_sprites.get("idle", ""))
		if idle != "" and ResourceLoader.exists(idle):
			return idle
	var configured: String = String(npc.get("model_2d", ""))
	if configured != "" and ResourceLoader.exists(configured):
		return configured
	var model_path: String = String(npc.get("model", ""))
	if model_path != "" and ResourceLoader.exists(model_path):
		return model_path
	var role: String = String(npc.get("role", ""))
	if role.contains("道人") or role.contains("散修") or role.contains("仙门"):
		return "res://assets/models2d/characters/extracted/taoist-qingpao/prop.png"
	if String(npc.get("gender", "")) == "女":
		return "res://assets/models2d/characters/extracted/generic-female/prop.png"
	return "res://assets/models2d/characters/extracted/generic-male/prop.png"


static func _save_model_path(page: Control, new_path: String) -> void:
	new_path = new_path.strip_edges()
	if new_path == "":
		return
	var npc: Dictionary = World.get_npc(page.get_meta("_npc_id"))
	npc["model_2d"] = new_path
	if ResourceLoader.exists(new_path):
		var model_rect = page.get_meta("_model_rect")
		model_rect.texture = load(new_path)
	page._play_ui_sound("ui_confirm_trade")


static func _stat_value(page: Control, stats: Dictionary, stat_id: String) -> int:
	if not stats is Dictionary:
		return 0
	var val: int = FormatUtils.stat_value(stats, stat_id)
	# 玩家的体属性取 max(stats.body, player_vitality)
	if stat_id == "body" and page.get_meta("_is_player"):
		val = max(val, int(World.state.player_vitality))
	return val


static func _stat_exp_value(stat_exp: Dictionary, stat_id: String) -> int:
	if not stat_exp is Dictionary:
		return 0
	return clampi(int(stat_exp.get(stat_id, 0)), 0, 100)


static func _format_social_names(friends: bool) -> String:
	return FormatUtils.format_social_names(friends)


static func _npc_location_summary(npc: Dictionary) -> String:
	return FormatUtils.npc_location_summary(npc)


static func _make_small_button(page: Control, text: String) -> Button:
	var btn = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(0, 22)
	page._apply_btn_style(btn)
	return btn


static func _make_link_button(page: Control, text: String) -> Button:
	var btn = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(60, 30)
	page._apply_btn_style(btn)
	return btn
