class_name FamilyInfoController
extends RefCounted

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")


static func render(page: Control, family_id: String) -> void:
	var family: Dictionary = World.get_family(family_id)
	if family.is_empty():
		var hint = Label.new()
		hint.text = "未找到该家族。"
		hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
		hint.add_theme_font_size_override("font_size", 13)
		page.content_container.add_child(hint)
		return

	var kingdom: Dictionary = World.get_kingdom(String(family.get("kingdom_id", "")))
	var res: Dictionary = family.get("resources", {})

	# ---- 族长信息面板 ----
	var head_npc_id: String = String(family.get("head_npc_id", ""))
	var head_npc: Dictionary = {}
	if head_npc_id != "":
		head_npc = World.get_npc(head_npc_id)
	if head_npc.is_empty():
		# 尝试从成员中找族长
		var member_ids: Array = family.get("members", [])
		for m_id in member_ids:
			var npc: Dictionary = World.get_npc(String(m_id))
			if not npc.is_empty() and String(npc.get("family_role", "")) == "族长":
				head_npc = npc
				break

	var patriarch_panel = PanelContainer.new()
	var patriarch_style = StyleBoxFlat.new()
	patriarch_style.bg_color = Color(0.16, 0.11, 0.075, 0.85)
	patriarch_style.border_color = Color(0.463, 0.314, 0.169, 1)
	patriarch_style.set_border_width_all(1)
	patriarch_style.set_corner_radius_all(4)
	patriarch_style.content_margin_left = 10.0
	patriarch_style.content_margin_top = 8.0
	patriarch_style.content_margin_right = 10.0
	patriarch_style.content_margin_bottom = 8.0
	patriarch_panel.add_theme_stylebox_override("panel", patriarch_style)
	page.content_container.add_child(patriarch_panel)

	var patriarch_hbox = HBoxContainer.new()
	patriarch_hbox.add_theme_constant_override("separation", 10)
	patriarch_panel.add_child(patriarch_hbox)

	# 族长头像
	var portrait = TextureRect.new()
	portrait.custom_minimum_size = Vector2(64, 64)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var portrait_path: String = String(head_npc.get("portrait", ""))
	if portrait_path == "":
		portrait_path = String(head_npc.get("portrait_path", ""))
	if portrait_path == "":
		var sprite_id = String(head_npc.get("sprite_id", ""))
		if sprite_id != "":
			portrait_path = "res://assets/portraits/%s.png" % sprite_id
	if portrait_path == "":
		portrait_path = "res://assets/models2d/characters/extracted/generic-male/prop.png"
	var portrait_tex: Texture2D = null
	if ResourceLoader.exists(portrait_path):
		portrait_tex = load(portrait_path) as Texture2D
	if portrait_tex:
		portrait.texture = portrait_tex
	else:
		portrait.modulate = Color(0.3, 0.4, 0.6, 1)
	patriarch_hbox.add_child(portrait)

	# 族长信息 VBox
	var info_vbox = VBoxContainer.new()
	info_vbox.add_theme_constant_override("separation", 2)
	patriarch_hbox.add_child(info_vbox)

	# 族长名称 + 角色
	var patriarch_name: String = String(head_npc.get("name", "未知"))
	var family_role: String = String(head_npc.get("family_role", "族长"))
	var name_label = Label.new()
	name_label.text = "%s [%s]" % [patriarch_name, family_role]
	name_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	name_label.add_theme_font_size_override("font_size", 15)
	info_vbox.add_child(name_label)

	# 年龄、灵根、性别
	var age: int = int(head_npc.get("age", 0))
	var spiritual_root: String = String(head_npc.get("spiritual_root", ""))
	var gender: String = String(head_npc.get("gender", "男"))
	var basic_label = Label.new()
	basic_label.text = "%s｜%s｜%d岁" % [gender, spiritual_root, age]
	basic_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	basic_label.add_theme_font_size_override("font_size", 12)
	info_vbox.add_child(basic_label)

	# 所在地
	var loc_id: String = String(head_npc.get("location_id", ""))
	var location_name: String = ""
	if loc_id != "":
		var loc: Dictionary = World.get_location(loc_id)
		location_name = String(loc.get("name", ""))
	if location_name != "":
		var loc_label = Label.new()
		loc_label.text = "所在地：%s" % location_name
		loc_label.add_theme_color_override("font_color", Color("c8b896"))
		loc_label.add_theme_font_size_override("font_size", 12)
		info_vbox.add_child(loc_label)

	# 职位/头衔
	var role_title: String = String(head_npc.get("role", ""))
	if role_title != "":
		var role_label = Label.new()
		role_label.text = "职位：%s" % role_title
		role_label.add_theme_color_override("font_color", Color("c8b896"))
		role_label.add_theme_font_size_override("font_size", 12)
		info_vbox.add_child(role_label)

	# ---- 间距 ----
	var spacer = Control.new()
	spacer.custom_minimum_size = Vector2(0, 8)
	page.content_container.add_child(spacer)

	# ---- 家族详细信息 ----
	# 门第
	_add_info_row(page, "门第", String(family.get("social_rank", family.get("title", ""))))

	# 隶属王国
	_add_info_row(page, "隶属王国", String(kingdom.get("name", family.get("kingdom_id", ""))))

	# 家族资金
	var money: int = int(res.get("money", 0))
	var food: int = int(res.get("food", 0))
	var grain: int = int(res.get("grain", 0))
	var reputation: int = int(res.get("reputation", 0))
	_add_info_row(page, "家族资金", "金币 %d｜粮食 %d｜谷物 %d｜声望 %d" % [money, food, grain, reputation])

	# 经营方向
	_add_info_row(page, "经营方向", String(family.get("strategy", "未记录")))

	# 成员数量
	var member_count: int = family.get("members", []).size()
	_add_info_row(page, "成员数量", "%d 人" % member_count)

	# 家族描述
	var desc_text: String = String(family.get("description", ""))
	if desc_text != "":
		_add_info_row(page, "家族描述", desc_text)


static func _add_info_row(page: Control, key: String, value: String) -> void:
	var row = PanelContainer.new()
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.11, 0.075, 0.85)
	style.border_color = Color(0.4, 0.28, 0.15, 0.6)
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.content_margin_left = 10.0
	style.content_margin_top = 5.0
	style.content_margin_right = 10.0
	style.content_margin_bottom = 5.0
	row.add_theme_stylebox_override("panel", style)
	page.content_container.add_child(row)

	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	row.add_child(hbox)

	var key_label = Label.new()
	key_label.text = key + "："
	key_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	key_label.add_theme_font_size_override("font_size", 13)
	hbox.add_child(key_label)

	var val_label = Label.new()
	val_label.text = value
	val_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	val_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	val_label.add_theme_color_override("font_color", Color("c8b896"))
	val_label.add_theme_font_size_override("font_size", 13)
	hbox.add_child(val_label)
