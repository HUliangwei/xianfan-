class_name FamilyMembersController
extends RefCounted


static func render(page: Control, family_id: String) -> void:
	_add_desc_label(page, "家族族谱：点击成员卡片查看详情。")
	var family: Dictionary = World.get_family(family_id)
	if family.is_empty():
		_add_hint(page, "未找到家族数据。")
		return
	var member_ids: Array = family.get("members", [])
	if member_ids.is_empty():
		_add_hint(page, "家族暂无成员。")
		return

	# 构建成员映射表（包含members数组中的成员）
	var member_map = {}
	for m_id in member_ids:
		var npc: Dictionary = World.get_npc(String(m_id))
		if not npc.is_empty():
			member_map[String(m_id)] = npc

	# 扩展member_map：添加配偶和子女
	for m_id in member_map.keys():
		var npc = member_map[m_id]
		# 添加配偶
		var spouse_id = String(npc.get("spouse_id", ""))
		if spouse_id != "" and not member_map.has(spouse_id):
			var spouse: Dictionary = World.get_npc(spouse_id)
			if not spouse.is_empty():
				member_map[spouse_id] = spouse
		# 添加子女
		var children_ids = npc.get("children", [])
		if children_ids is Array:
			for child_id in children_ids:
				var cid = String(child_id)
				if not member_map.has(cid):
					var child: Dictionary = World.get_npc(cid)
					if not child.is_empty():
						member_map[cid] = child

	# 找族长（父亲）和配偶（母亲）
	var patriarch_id = ""
	var matriarch_id = ""
	for mid in member_map:
		var npc = member_map[mid]
		if String(npc.get("family_role", "")) == "族长":
			patriarch_id = mid
		elif String(npc.get("family_role", "")) == "族长夫人":
			matriarch_id = mid
	if patriarch_id == "":
		if member_map.size() > 0:
			patriarch_id = member_map.keys()[0]

	# 渲染父母双亲行
	if patriarch_id != "" or matriarch_id != "":
		var parents_row = HBoxContainer.new()
		parents_row.add_theme_constant_override("separation", 12)
		parents_row.alignment = BoxContainer.ALIGNMENT_CENTER
		page.content_container.add_child(parents_row)

		if patriarch_id != "":
			_create_member_card(page, member_map[patriarch_id], parents_row)

		# 连接符号
		var connect_label = Label.new()
		connect_label.text = "❤"
		connect_label.add_theme_color_override("font_color", Color(0.8, 0.4, 0.4, 1))
		connect_label.add_theme_font_size_override("font_size", 16)
		parents_row.add_child(connect_label)

		if matriarch_id != "":
			_create_member_card(page, member_map[matriarch_id], parents_row)

		# 竖线
		var line = ColorRect.new()
		line.custom_minimum_size = Vector2(2, 20)
		line.color = Color(0.608, 0.427, 0.208, 0.6)
		line.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		page.content_container.add_child(line)

	# 递归渲染子女树（从族长开始，排除已渲染的父母）
	var rendered_ids = {}
	if patriarch_id != "":
		rendered_ids[patriarch_id] = true
	if matriarch_id != "":
		rendered_ids[matriarch_id] = true
	if patriarch_id != "":
		_render_family_tree(page, patriarch_id, member_map, rendered_ids, 0)
	elif matriarch_id != "":
		_render_family_tree(page, matriarch_id, member_map, rendered_ids, 0)


static func _create_member_card(page: Control, npc: Dictionary, parent: Node) -> void:
	var card = PanelContainer.new()
	card.custom_minimum_size = Vector2(180, 70)
	var card_style = StyleBoxFlat.new()
	card_style.bg_color = Color(0.208, 0.133, 0.086, 0.9)
	card_style.border_color = Color(0.463, 0.314, 0.169, 1)
	card_style.border_width_left = 1
	card_style.border_width_top = 1
	card_style.border_width_right = 1
	card_style.border_width_bottom = 1
	card_style.corner_radius_top_left = 4
	card_style.corner_radius_top_right = 4
	card_style.corner_radius_bottom_right = 4
	card_style.corner_radius_bottom_left = 4
	card_style.content_margin_left = 6.0
	card_style.content_margin_top = 4.0
	card_style.content_margin_right = 6.0
	card_style.content_margin_bottom = 4.0
	card.add_theme_stylebox_override("panel", card_style)
	parent.add_child(card)

	var card_hbox = HBoxContainer.new()
	card_hbox.add_theme_constant_override("separation", 6)
	card.add_child(card_hbox)

	# 2D模型头像 - 尝试加载NPC头像
	var avatar = TextureRect.new()
	avatar.custom_minimum_size = Vector2(48, 48)
	avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var portrait_path = _get_npc_portrait_path(npc)
	var portrait_tex = _load_runtime_texture(portrait_path)
	if portrait_tex:
		avatar.texture = portrait_tex
	else:
		# 如果没有头像，用彩色方块代替
		var gender = String(npc.get("gender", "男"))
		if gender == "女":
			avatar.modulate = Color(0.6, 0.3, 0.4, 1)
		else:
			avatar.modulate = Color(0.3, 0.4, 0.6, 1)
	card_hbox.add_child(avatar)

	# 文本信息
	var info_vbox = VBoxContainer.new()
	info_vbox.add_theme_constant_override("separation", 2)
	card_hbox.add_child(info_vbox)

	var name_label = Label.new()
	var role_text = ""
	var family_role = String(npc.get("family_role", ""))
	if family_role == "族长":
		role_text = " [族长]"
	elif family_role == "族长夫人":
		role_text = " [夫人]"
	elif family_role == "继承人":
		role_text = " [继承人]"
	name_label.text = "%s%s" % [String(npc.get("name", "未知")), role_text]
	name_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	name_label.add_theme_font_size_override("font_size", 13)
	info_vbox.add_child(name_label)

	var detail_label = Label.new()
	var root = String(npc.get("spiritual_root", ""))
	var gender_text = String(npc.get("gender", "男"))
	var age = int(npc.get("age", 0))
	var role = String(npc.get("role", ""))
	var location_name = ""
	var loc_id = String(npc.get("location_id", ""))
	if loc_id != "":
		var loc = World.get_location(loc_id)
		location_name = String(loc.get("name", ""))
	detail_label.text = "%s｜%s｜%d岁" % [gender_text, root, age]
	detail_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	detail_label.add_theme_font_size_override("font_size", 11)
	info_vbox.add_child(detail_label)

	# 职位和所在地
	var extra_info = ""
	if role != "":
		extra_info += "职位：%s" % role
	if location_name != "":
		if extra_info != "":
			extra_info += " ｜"
		extra_info += "所在地：%s" % location_name
	if extra_info != "":
		var extra_label = Label.new()
		extra_label.text = extra_info
		extra_label.add_theme_color_override("font_color", Color(0.6, 0.55, 0.45, 1))
		extra_label.add_theme_font_size_override("font_size", 10)
		info_vbox.add_child(extra_label)

	# 已故标记
	if bool(npc.get("is_dead", false)):
		var dead_label = Label.new()
		dead_label.text = "（已故）"
		dead_label.add_theme_color_override("font_color", Color(0.5, 0.3, 0.3, 1))
		info_vbox.add_child(dead_label)

	# 点击打开角色详情页
	card.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var npc_id = String(npc.get("id", ""))
			if npc_id != "":
				page._open_character_page(npc_id)
	)
	# 鼠标悬停效果
	card.mouse_entered.connect(func():
		card_style.border_color = Color(0.82, 0.604, 0.294, 1)
		card.add_theme_stylebox_override("panel", card_style)
	)
	card.mouse_exited.connect(func():
		card_style.border_color = Color(0.463, 0.314, 0.169, 1)
		card.add_theme_stylebox_override("panel", card_style)
	)


static func _render_family_tree(page: Control, member_id: String, member_map: Dictionary, rendered_ids: Dictionary, depth: int) -> void:
	if rendered_ids.has(member_id):
		return
	var member = member_map.get(member_id, {})
	if member.is_empty():
		return
	rendered_ids[member_id] = true

	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	page.content_container.add_child(row)

	# 缩进
	for i in range(depth):
		var indent = Label.new()
		indent.text = "  "
		indent.custom_minimum_size = Vector2(20, 0)
		row.add_child(indent)

	# 使用可复用组件创建成员卡片
	_create_member_card(page, member, row)

	# 递归渲染子女
	var children_ids = member.get("children", [])
	if children_ids is Array:
		for child_id in children_ids:
			var cid = String(child_id)
			if member_map.has(cid):
				_render_family_tree(page, cid, member_map, rendered_ids, depth + 1)


static func _get_npc_portrait_path(npc: Dictionary) -> String:
	var portrait_path = String(npc.get("portrait", ""))
	if portrait_path == "":
		portrait_path = String(npc.get("portrait_path", ""))
	if portrait_path == "":
		var sprite_id = String(npc.get("sprite_id", ""))
		if sprite_id != "":
			portrait_path = "res://assets/portraits/%s.png" % sprite_id
	return portrait_path


static func _load_runtime_texture(path: String) -> Texture2D:
	if path == "":
		return null
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


static func _add_hint(page: Control, text: String) -> void:
	var hint = Label.new()
	hint.text = text
	hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
	hint.add_theme_font_size_override("font_size", 13)
	page.content_container.add_child(hint)


static func _add_desc_label(page: Control, text: String) -> void:
	var label = Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
	label.add_theme_font_size_override("font_size", 13)
	page.content_container.add_child(label)
