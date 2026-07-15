class_name LocationServiceController
extends RefCounted

## 城管/村管统一服务面板控制器
## 用于在 service_npc_panel 之外独立渲染统一服务入口。
## 当前主要逻辑已集成在 service_npc_panel._on_action 中，
## 此控制器作为备用/扩展入口。


static func render(page: Control) -> void:
	var location_id: String = ""
	var service_type: String = ""
	if page.has_method("get_context"):
		var ctx: Dictionary = page.get_context()
		location_id = String(ctx.get("location_id", ""))
		service_type = String(ctx.get("service_type", ""))

	if location_id == "":
		_add_label(page, "未指定地点。")
		return

	var loc: Dictionary = World.get_location(location_id)
	if loc.is_empty():
		_add_label(page, "地点不存在。")
		return

	var loc_name: String = String(loc.get("name", location_id))
	var loc_type: String = String(loc.get("type", ""))
	var type_label: String = "城镇" if loc_type == "town" else "村庄"

	# ---- 地点名称和类型描述 ----
	var overview_panel = _make_panel()
	page.add_child(overview_panel)
	var ov_vbox = VBoxContainer.new()
	ov_vbox.add_theme_constant_override("separation", 6)
	overview_panel.add_child(ov_vbox)
	ov_vbox.add_child(_make_title_label("%s - %s" % [loc_name, type_label]))

	if service_type == "city_clerk":
		ov_vbox.add_child(_make_desc_label("城镇管理员为你服务。"))
	elif service_type == "village_clerk":
		ov_vbox.add_child(_make_desc_label("村管为你服务。"))
	else:
		ov_vbox.add_child(_make_desc_label("欢迎来到%s。" % loc_name))

	# ---- 统一按钮列表 ----
	var sep = HSeparator.new()
	page.add_child(sep)

	var button_entries = _make_entry()
	button_entries.set_header_text("服务项目")
	var btn_content = VBoxContainer.new()
	btn_content.add_theme_constant_override("separation", 4)
	button_entries.add_detail(btn_content)

	btn_content.add_child(_make_action_button(page, "地点税收", func():
		page.emit_signal("action_requested", "location_tax", {"location_id": location_id})
	))
	btn_content.add_child(_make_action_button(page, "地点驻军", func():
		page.emit_signal("action_requested", "location_garrison", {"location_id": location_id})
	))
	btn_content.add_child(_make_action_button(page, "地点仓库", func():
		page.emit_signal("action_requested", "location_warehouse", {"location_id": location_id})
	))
	btn_content.add_child(_make_action_button(page, "地点信息", func():
		page.emit_signal("action_requested", "location_info", {"location_id": location_id})
	))

	# 所属角色入口
	var owner_id: String = ""
	if loc_type == "town":
		owner_id = String(loc.get("lord_character_id", ""))
	else:
		owner_id = String(loc.get("head_character_id", ""))
	if owner_id != "":
		var captured_owner_id: String = owner_id
		btn_content.add_child(_make_action_button(page, "查看" + ("城主" if loc_type == "town" else "村长"), func():
			page.emit_signal("action_requested", "character", {"npc_id": captured_owner_id})
		))

	# 关闭按钮
	btn_content.add_child(_make_action_button(page, "离开", func():
		page.emit_signal("close_requested")
	))

	page.add_child(button_entries)

	# ---- 城镇额外：下辖村庄 ----
	if loc_type == "town":
		var villages_entry = _make_entry()
		villages_entry.set_header_text("城镇特有服务")
		var vill_btn_content = VBoxContainer.new()
		vill_btn_content.add_theme_constant_override("separation", 4)
		villages_entry.add_detail(vill_btn_content)
		vill_btn_content.add_child(_make_action_button(page, "下辖村庄", func():
			page.emit_signal("action_requested", "location_villages", {"location_id": location_id})
		))
		page.add_child(villages_entry)

	# ---- 村庄额外：资源点 ----
	if loc_type == "village":
		var resources_entry = _make_entry()
		resources_entry.set_header_text("村庄特有服务")
		var res_btn_content = VBoxContainer.new()
		res_btn_content.add_theme_constant_override("separation", 4)
		resources_entry.add_detail(res_btn_content)
		res_btn_content.add_child(_make_action_button(page, "村庄资源点", func():
			page.emit_signal("action_requested", "village_production", {"location_id": location_id})
		))
		page.add_child(resources_entry)


# ============================================================
# 辅助函数
# ============================================================

static func _make_entry() -> ExpandableEntry:
	var entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
	var entry: ExpandableEntry = entry_scene.instantiate() as ExpandableEntry
	return entry


static func _make_panel() -> PanelContainer:
	var panel = PanelContainer.new()
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.086, 0.059, 0.6)
	style.border_color = Color(0.463, 0.314, 0.169, 0.5)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 12.0
	style.content_margin_top = 10.0
	style.content_margin_right = 12.0
	style.content_margin_bottom = 10.0
	panel.add_theme_stylebox_override("panel", style)
	return panel


static func _make_title_label(text: String) -> Label:
	var label = Label.new()
	label.text = text
	label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	label.add_theme_font_size_override("font_size", 15)
	return label


static func _make_desc_label(text: String) -> Label:
	var label = Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color("c8b896"))
	label.add_theme_font_size_override("font_size", 13)
	return label


static func _make_action_button(parent: Control, text: String, callback: Callable) -> Button:
	var btn = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(0, 36)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style_normal = StyleBoxFlat.new()
	style_normal.bg_color = Color(0.208, 0.133, 0.086, 0.9)
	style_normal.border_color = Color(0.463, 0.314, 0.169, 1)
	style_normal.set_border_width_all(1)
	style_normal.set_corner_radius_all(4)
	style_normal.content_margin_left = 10.0
	style_normal.content_margin_top = 4.0
	style_normal.content_margin_right = 10.0
	style_normal.content_margin_bottom = 4.0
	btn.add_theme_stylebox_override("normal", style_normal)
	var style_hover = StyleBoxFlat.new()
	style_hover.bg_color = Color(0.286, 0.188, 0.114, 0.95)
	style_hover.border_color = Color(0.82, 0.604, 0.294, 1)
	style_hover.set_border_width_all(1)
	style_hover.set_corner_radius_all(4)
	style_hover.content_margin_left = 10.0
	style_hover.content_margin_top = 4.0
	style_hover.content_margin_right = 10.0
	style_hover.content_margin_bottom = 4.0
	btn.add_theme_stylebox_override("hover", style_hover)
	if callback.is_valid():
		btn.pressed.connect(callback)
	return btn


static func _add_label(parent: Control, text: String) -> void:
	var label = Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
	label.add_theme_font_size_override("font_size", 13)
	parent.add_child(label)
