class_name LocationTaxController
extends RefCounted

## 地点税收界面控制器
## 在 popup 内渲染，page 参数为内容 VBoxContainer。


static func render(page: Control, location_id: String) -> void:
	var loc: Dictionary = World.get_location(location_id)
	if loc.is_empty():
		_add_label(page, "地点不存在或数据为空。")
		return

	var loc_name: String = String(loc.get("name", location_id))
	var loc_type: String = String(loc.get("type", ""))
	var can_manage: bool = World.can_manage_location(location_id)

	var tax_policy: Dictionary = World.get_location_tax_policy(location_id)
	var kingdom_id: String = String(loc.get("kingdom_id", ""))
	var kingdom: Dictionary = World.get_kingdom(kingdom_id)
	var kingdom_economy: Dictionary = kingdom.get("economy", {})
	var kingdom_taxes: Dictionary = kingdom_economy
	var mode: String = String(tax_policy.get("mode", "follow_kingdom"))
	var overrides: Dictionary = tax_policy.get("overrides", {})

	# ---- 概览 ----
	var overview_panel = _make_panel()
	page.add_child(overview_panel)
	var ov_vbox = VBoxContainer.new()
	ov_vbox.add_theme_constant_override("separation", 6)
	overview_panel.add_child(ov_vbox)
	ov_vbox.add_child(_make_title_label("【%s税收】" % loc_name))
	var mode_text: String = "跟随王国" if mode == "follow_kingdom" else "本地覆盖"
	ov_vbox.add_child(_make_desc_label("税收模式：%s" % mode_text))
	ov_vbox.add_child(_make_desc_label("管理权限：%s" % ("有" if can_manage else "无")))

	if not can_manage:
		ov_vbox.add_child(_make_desc_label("（无管理权限，税率为只读）"))

	# ---- 税种列表 ----
	# 王国税率存储在 kingdom.economy 中
	# head_tax 是固定值（每户收多少），不是百分比
	var tax_types: Array = [
		{"key": "head_tax", "name": "人头税", "is_rate": false, "unit": "/户"},
		{"key": "land_tax_rate", "name": "产业税", "is_rate": true, "unit": "%"},
		{"key": "family_tax_rate", "name": "家族税", "is_rate": true, "unit": "%"},
		{"key": "grain_tax_rate", "name": "粮税", "is_rate": true, "unit": "%"},
	]

	for tax_info in tax_types:
		var tax_key: String = String(tax_info.get("key", ""))
		var tax_name: String = String(tax_info.get("name", ""))
		var is_rate: bool = tax_info.get("is_rate", true)
		var unit: String = String(tax_info.get("unit", "%"))

		var kingdom_value: int
		if is_rate:
			kingdom_value = int(float(kingdom_taxes.get(tax_key, 0)) * 100.0)
		else:
			kingdom_value = int(kingdom_taxes.get(tax_key, 0))
		var local_value: int = kingdom_value
		if mode == "local_override" and overrides.has(tax_key):
			if is_rate:
				local_value = int(float(overrides[tax_key]) * 100.0)
			else:
				local_value = int(overrides[tax_key])

		var entry = _make_entry()
		var header_label = Label.new()
		header_label.text = "%s｜王国：%d%s｜本地：%d%s" % [tax_name, kingdom_value, unit, local_value, unit]
		header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		header_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		header_label.add_theme_font_size_override("font_size", 14)
		entry.set_header([header_label])
		page.add_child(entry)

		# 详情面板
		var detail_vbox = VBoxContainer.new()
		detail_vbox.add_theme_constant_override("separation", 6)
		entry.add_detail(detail_vbox)

		# 王国标准税率（只读）
		detail_vbox.add_child(_make_desc_label("王国标准：%d%s" % [kingdom_value, unit]))

		# 本地执行税率
		if can_manage:
			var slider_row = HBoxContainer.new()
			slider_row.add_theme_constant_override("separation", 6)
			var slider_label = Label.new()
			slider_label.text = "本地税率："
			slider_label.add_theme_color_override("font_color", Color("c8b896"))
			slider_label.add_theme_font_size_override("font_size", 12)
			slider_row.add_child(slider_label)

			var slider = HSlider.new()
			slider.min_value = 0.0
			slider.max_value = float(kingdom_value * 2) if is_rate else float(max(1, kingdom_value * 3))
			slider.step = 1.0
			slider.value = float(local_value)
			slider.custom_minimum_size = Vector2(160, 0)
			slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			slider_row.add_child(slider)

			var val_label = Label.new()
			val_label.text = "%d%s" % [local_value, unit]
			val_label.add_theme_color_override("font_color", Color("c8b896"))
			val_label.add_theme_font_size_override("font_size", 12)
			slider_row.add_child(val_label)

			slider.value_changed.connect(func(v: float):
				val_label.text = "%d%s" % [int(v), unit]
			)

			var captured_key: String = tax_key
			var captured_is_rate: bool = is_rate
			slider.drag_ended.connect(func(value_changed: bool):
				if not value_changed:
					return
				_apply_tax_override(location_id, captured_key, slider.value, captured_is_rate)
			)

			detail_vbox.add_child(slider_row)
		else:
			detail_vbox.add_child(_make_desc_label("本地税率：%d%s（无权调整）" % [local_value, unit]))

		# 税收差额说明
		if local_value < kingdom_value:
			var diff: int = kingdom_value - local_value
			detail_vbox.add_child(_make_desc_label("本地低于王国标准 %d%s，差额由地点金库补给王国。" % [diff, unit]))
		elif local_value > kingdom_value:
			var diff: int = local_value - kingdom_value
			detail_vbox.add_child(_make_desc_label("本地高于王国标准 %d%s，王国只收标准税额，多收 %d%s 进入地点金库。" % [diff, unit, diff, unit]))


# ============================================================
# 辅助函数
# ============================================================

static func _apply_tax_override(location_id: String, tax_key: String, new_value: float, is_rate: bool) -> void:
	# TODO(location-services): 税收写操作后续下沉到 Economy/Location tax service。
	var tax_policy: Dictionary = World.get_location_tax_policy(location_id)
	var overrides: Dictionary = tax_policy.get("overrides", {})
	if is_rate:
		overrides[tax_key] = new_value / 100.0
	else:
		overrides[tax_key] = new_value
	tax_policy["mode"] = "local_override"
	tax_policy["overrides"] = overrides
	World.set_location_tax_policy(location_id, tax_policy)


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


static func _add_label(parent: Control, text: String) -> void:
	var label = Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
	label.add_theme_font_size_override("font_size", 13)
	parent.add_child(label)
