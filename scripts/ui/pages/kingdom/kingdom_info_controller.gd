class_name KingdomInfoController
extends RefCounted

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")


static func render(page: Control) -> void:
	var kingdom: Dictionary = World.get_kingdom(page._current_kingdom_id)
	if kingdom.is_empty():
		page._add_desc_label("王国不存在或数据为空。")
		return
	var res: Dictionary = kingdom.get("resources", {})
	var economy: Dictionary = kingdom.get("economy", {})
	var politics: Dictionary = kingdom.get("politics", {})
	var capital_loc: Dictionary = World.get_location(String(kingdom.get("capital_location_id", "")))
	var ruler_id: String = String(kingdom.get("ruler_family_id", ""))
	var ruler_family: Dictionary = World.get_family(ruler_id)
	var ruler_head: Dictionary = World.get_npc(String(ruler_family.get("head_npc_id", "")))

	# ---- 统治者信息（带肖像） ----
	var ruler_panel = PanelContainer.new()
	var ruler_style = StyleBoxFlat.new()
	ruler_style.bg_color = Color(0.13, 0.086, 0.059, 0.6)
	ruler_style.border_color = Color(0.463, 0.314, 0.169, 0.5)
	ruler_style.set_border_width_all(1)
	ruler_style.set_corner_radius_all(6)
	ruler_style.content_margin_left = 12.0
	ruler_style.content_margin_top = 10.0
	ruler_style.content_margin_right = 12.0
	ruler_style.content_margin_bottom = 10.0
	ruler_panel.add_theme_stylebox_override("panel", ruler_style)
	page.content_container.add_child(ruler_panel)

	var ruler_hbox = HBoxContainer.new()
	ruler_hbox.add_theme_constant_override("separation", 12)
	ruler_panel.add_child(ruler_hbox)

	# 肖像
	var portrait_rect = TextureRect.new()
	portrait_rect.custom_minimum_size = Vector2(64, 64)
	portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var portrait_path: String = String(ruler_head.get("portrait", ""))
	if portrait_path == "":
		portrait_path = "res://assets/models2d/characters/extracted/generic-male/prop.png"
	var portrait_tex: Texture2D = null
	if ResourceLoader.exists(portrait_path):
		portrait_tex = load(portrait_path) as Texture2D
	portrait_rect.texture = portrait_tex
	ruler_hbox.add_child(portrait_rect)

	# 统治者文字信息
	var ruler_vbox = VBoxContainer.new()
	ruler_vbox.add_theme_constant_override("separation", 4)
	ruler_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ruler_hbox.add_child(ruler_vbox)

	var ruler_name_label = Label.new()
	ruler_name_label.text = "%s（族长：%s）" % [String(ruler_family.get("name", ruler_id)), String(ruler_head.get("name", "未知"))]
	ruler_name_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	ruler_name_label.add_theme_font_size_override("font_size", 15)
	ruler_vbox.add_child(ruler_name_label)

	var ruler_role_label = Label.new()
	ruler_role_label.text = "身份：王国统治者"
	ruler_role_label.add_theme_color_override("font_color", Color("c8b896"))
	ruler_role_label.add_theme_font_size_override("font_size", 13)
	ruler_vbox.add_child(ruler_role_label)

	var ruler_age_label = Label.new()
	ruler_age_label.text = "年龄：%d岁" % int(ruler_head.get("age", 0))
	ruler_age_label.add_theme_color_override("font_color", Color("c8b896"))
	ruler_age_label.add_theme_font_size_override("font_size", 13)
	ruler_vbox.add_child(ruler_age_label)

	var ruler_root_label = Label.new()
	ruler_root_label.text = "灵根：%s" % String(ruler_head.get("spiritual_root", "无"))
	ruler_root_label.add_theme_color_override("font_color", Color("c8b896"))
	ruler_root_label.add_theme_font_size_override("font_size", 13)
	ruler_vbox.add_child(ruler_root_label)

	# ---- 基本信息 ----
	var info_panel = PanelContainer.new()
	var info_style = StyleBoxFlat.new()
	info_style.bg_color = Color(0.13, 0.086, 0.059, 0.6)
	info_style.border_color = Color(0.463, 0.314, 0.169, 0.5)
	info_style.set_border_width_all(1)
	info_style.set_corner_radius_all(6)
	info_style.content_margin_left = 12.0
	info_style.content_margin_top = 8.0
	info_style.content_margin_right = 12.0
	info_style.content_margin_bottom = 8.0
	info_panel.add_theme_stylebox_override("panel", info_style)
	page.content_container.add_child(info_panel)

	var info_vbox = VBoxContainer.new()
	info_vbox.add_theme_constant_override("separation", 4)
	info_panel.add_child(info_vbox)

	var info_title = Label.new()
	info_title.text = "▸ 基本信息"
	info_title.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	info_title.add_theme_font_size_override("font_size", 15)
	info_vbox.add_child(info_title)

	var name_label = Label.new()
	name_label.text = "名称：%s" % String(kingdom.get("name", page._current_kingdom_id))
	name_label.add_theme_color_override("font_color", Color("c8b896"))
	name_label.add_theme_font_size_override("font_size", 13)
	info_vbox.add_child(name_label)

	var capital_label = Label.new()
	capital_label.text = "都城：%s" % String(capital_loc.get("name", kingdom.get("capital_location_id", "未知")))
	capital_label.add_theme_color_override("font_color", Color("c8b896"))
	capital_label.add_theme_font_size_override("font_size", 13)
	info_vbox.add_child(capital_label)

	# ---- 资源概览 ----
	var res_panel = PanelContainer.new()
	var res_style = StyleBoxFlat.new()
	res_style.bg_color = Color(0.13, 0.086, 0.059, 0.6)
	res_style.border_color = Color(0.463, 0.314, 0.169, 0.5)
	res_style.set_border_width_all(1)
	res_style.set_corner_radius_all(6)
	res_style.content_margin_left = 12.0
	res_style.content_margin_top = 8.0
	res_style.content_margin_right = 12.0
	res_style.content_margin_bottom = 8.0
	res_panel.add_theme_stylebox_override("panel", res_style)
	page.content_container.add_child(res_panel)

	var res_vbox = VBoxContainer.new()
	res_vbox.add_theme_constant_override("separation", 4)
	res_panel.add_child(res_vbox)

	var res_title = Label.new()
	res_title.text = "▸ 资源"
	res_title.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	res_title.add_theme_font_size_override("font_size", 15)
	res_vbox.add_child(res_title)

	var treasury_label = Label.new()
	treasury_label.text = "金库：%d｜粮食：%d｜军队：%d" % [int(res.get("treasury", 0)), World.get_kingdom_food_total(page._current_kingdom_id), int(res.get("troops", 0))]
	treasury_label.add_theme_color_override("font_color", Color("c8b896"))
	treasury_label.add_theme_font_size_override("font_size", 13)
	res_vbox.add_child(treasury_label)

	var tax_label = Label.new()
	tax_label.text = "税率：%d%%" % int(float(economy.get("tax_rate", 0.0)) * 100.0)
	tax_label.add_theme_color_override("font_color", Color("c8b896"))
	tax_label.add_theme_font_size_override("font_size", 13)
	res_vbox.add_child(tax_label)

	# ---- 政治 ----
	var pol_panel = PanelContainer.new()
	var pol_style = StyleBoxFlat.new()
	pol_style.bg_color = Color(0.13, 0.086, 0.059, 0.6)
	pol_style.border_color = Color(0.463, 0.314, 0.169, 0.5)
	pol_style.set_border_width_all(1)
	pol_style.set_corner_radius_all(6)
	pol_style.content_margin_left = 12.0
	pol_style.content_margin_top = 8.0
	pol_style.content_margin_right = 12.0
	pol_style.content_margin_bottom = 8.0
	pol_panel.add_theme_stylebox_override("panel", pol_style)
	page.content_container.add_child(pol_panel)

	var pol_vbox = VBoxContainer.new()
	pol_vbox.add_theme_constant_override("separation", 4)
	pol_panel.add_child(pol_vbox)

	var pol_title = Label.new()
	pol_title.text = "▸ 政治"
	pol_title.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	pol_title.add_theme_font_size_override("font_size", 15)
	pol_vbox.add_child(pol_title)

	var stab_label = Label.new()
	stab_label.text = "稳定：%d｜治安：%d" % [int(politics.get("stability", 0)), int(politics.get("public_order", 0))]
	stab_label.add_theme_color_override("font_color", Color("c8b896"))
	stab_label.add_theme_font_size_override("font_size", 13)
	pol_vbox.add_child(stab_label)

	var goal_label = Label.new()
	goal_label.text = "当前目标：%s" % String(politics.get("current_goal", "未记录"))
	goal_label.add_theme_color_override("font_color", Color("c8b896"))
	goal_label.add_theme_font_size_override("font_size", 13)
	pol_vbox.add_child(goal_label)

	# ---- 描述 ----
	if kingdom.get("description", "") != "":
		var desc_panel = PanelContainer.new()
		var desc_style = StyleBoxFlat.new()
		desc_style.bg_color = Color(0.13, 0.086, 0.059, 0.6)
		desc_style.border_color = Color(0.463, 0.314, 0.169, 0.5)
		desc_style.set_border_width_all(1)
		desc_style.set_corner_radius_all(6)
		desc_style.content_margin_left = 12.0
		desc_style.content_margin_top = 8.0
		desc_style.content_margin_right = 12.0
		desc_style.content_margin_bottom = 8.0
		desc_panel.add_theme_stylebox_override("panel", desc_style)
		page.content_container.add_child(desc_panel)

		var desc_vbox = VBoxContainer.new()
		desc_vbox.add_theme_constant_override("separation", 4)
		desc_panel.add_child(desc_vbox)

		var desc_title = Label.new()
		desc_title.text = "▸ 描述"
		desc_title.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		desc_title.add_theme_font_size_override("font_size", 15)
		desc_vbox.add_child(desc_title)

		var desc_label = Label.new()
		desc_label.text = String(kingdom.get("description", ""))
		desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_label.add_theme_color_override("font_color", Color("c8b896"))
		desc_label.add_theme_font_size_override("font_size", 13)
		desc_vbox.add_child(desc_label)
