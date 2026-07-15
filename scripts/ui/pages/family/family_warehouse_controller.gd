class_name FamilyWarehouseController
extends RefCounted


static func render(page: Control, family_id: String) -> void:
	_add_desc_label(page, "家族仓库：点击住宅条目展开查看存储商品。")
	var family: Dictionary = World.get_family(family_id)
	if family.is_empty():
		_add_hint(page, "未找到家族数据。")
		return
	var resources = family.get("resources", {})
	_add_desc_label(page, "家族总资金：%d金币｜粮食：%d" % [int(resources.get("money", 0)), int(resources.get("food", 0))])

	# 显示所有住宅条目
	var locations = World.state.locations
	for loc_id in locations:
		var loc = locations[loc_id]
		if String(loc.get("owner_family_id", "")) != family_id:
			continue
		if String(loc.get("type", "")) != "residence":
			continue
		var panel = PanelContainer.new()
		page.content_container.add_child(panel)
		var vbox = VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 4)
		var margin = MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 10)
		margin.add_theme_constant_override("margin_top", 6)
		margin.add_theme_constant_override("margin_right", 10)
		margin.add_theme_constant_override("margin_bottom", 6)
		margin.add_child(vbox)
		panel.add_child(margin)

		var header = HBoxContainer.new()
		header.add_theme_constant_override("separation", 8)
		vbox.add_child(header)
		var name_label = Label.new()
		name_label.text = "▸ %s" % String(loc.get("name", "未知住宅"))
		name_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		name_label.add_theme_font_size_override("font_size", 14)
		header.add_child(name_label)

		# 点击展开/折叠
		var detail_vbox = VBoxContainer.new()
		detail_vbox.add_theme_constant_override("separation", 3)
		detail_vbox.visible = false
		vbox.add_child(detail_vbox)

		# 显示该住宅存储的商品
		var storage = loc.get("storage", {})
		if storage.is_empty():
			var empty_label = Label.new()
			empty_label.text = "  （空）"
			empty_label.add_theme_color_override("font_color", Color(0.5, 0.45, 0.4, 1))
			detail_vbox.add_child(empty_label)
		else:
			for item_id in storage:
				var item = World.get_item(String(item_id))
				var item_label = Label.new()
				item_label.text = "  %s × %d" % [String(item.get("name", item_id)), int(storage[item_id])]
				item_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
				item_label.add_theme_font_size_override("font_size", 12)
				detail_vbox.add_child(item_label)

		var expanded = false
		name_label.text = "▸ %s" % String(loc.get("name", "未知住宅"))
		name_label.gui_input.connect(func(event):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				expanded = not expanded
				detail_vbox.visible = expanded
				name_label.text = ("▾ " if expanded else "▸ ") + String(loc.get("name", "未知住宅"))
		)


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
