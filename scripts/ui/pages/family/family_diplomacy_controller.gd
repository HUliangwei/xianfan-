class_name FamilyDiplomacyController
extends RefCounted

const ExpandableEntry = preload("res://scripts/ui/components/expandable_entry.gd")
const ExpandableEntryScene = preload("res://scenes/ui/components/expandable_entry.tscn")


static func render(page: Control, family_id: String) -> void:
	_add_desc_label(page, "家族外交关系一览。按王国分组显示。")
	var family: Dictionary = World.get_family(family_id)
	if family.is_empty():
		_add_hint(page, "未找到家族数据。")
		return
	var relations = World.state.family_relations
	if relations.is_empty():
		_add_hint(page, "暂无外交关系数据。")
		return

	# 按王国分组收集其他家族
	var kingdom_families = {}
	for other_id in World.state.families.keys():
		if String(other_id) == family_id:
			continue
		var other: Dictionary = World.get_family(String(other_id))
		var k_id: String = String(other.get("kingdom_id", ""))
		if not kingdom_families.has(k_id):
			kingdom_families[k_id] = []
		kingdom_families[k_id].append(String(other_id))

	# 逐王国创建可展开条目（Level 1）
	for k_id in kingdom_families.keys():
		var kingdom: Dictionary = World.get_kingdom(k_id)
		var kingdom_entry: ExpandableEntry = ExpandableEntryScene.instantiate()
		kingdom_entry.set_header_text("━━ %s ━━" % String(kingdom.get("name", k_id)), 15, Color(0.85, 0.72, 0.42, 1))
		kingdom_entry.set_expanded(true)

		for other_id in kingdom_families[k_id]:
			var other: Dictionary = World.get_family(other_id)

			# 获取外交关系
			var diplomacy: Dictionary = World.get_family_diplomacy(family_id, other_id)
			var rel_status: String = String(diplomacy.get("status", "普通"))
			var rel_value: int = int(diplomacy.get("value", 0))

			# Level 2 — 家族 ExpandableEntry（嵌套在王国 detail 中）
			var fam_entry: ExpandableEntry = ExpandableEntryScene.instantiate()
			fam_entry.name = String(other.get("name", other_id))

			# 家族 header：Label + 查看按钮
			var fam_label = Label.new()
			fam_label.text = "└ %s｜%s｜关系值 %d" % [
				String(other.get("name", other_id)),
				rel_status,
				rel_value
			]
			fam_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			fam_label.add_theme_color_override("font_color", Color("c8b896"))
			fam_label.add_theme_font_size_override("font_size", 13)

			var view_btn = _make_button(page, "查看")
			var captured_other_id: String = other_id
			view_btn.pressed.connect(func():
				page._play_ui_sound("ui_click")
				page.emit_signal("action_requested", &"family", {"family_id": captured_other_id})
			)
			fam_entry.set_header([fam_label, view_btn])

			# 家族 detail：外交操作按钮行（8个按钮）
			var btn_hbox = HBoxContainer.new()
			btn_hbox.add_theme_constant_override("separation", 4)
			for action_name in ["联姻", "贸易", "断盟", "世仇", "释怀", "拉拢", "分家", "认宗"]:
				var act_btn = _make_button(page, action_name)
				var a_id: String = family_id
				var b_id: String = other_id
				act_btn.pressed.connect(func():
					page._play_ui_sound("ui_click")
					World.apply_family_diplomacy_action(a_id, b_id, action_name)
					page.refresh()
				)
				btn_hbox.add_child(act_btn)
			fam_entry.add_detail(btn_hbox)

			# 将家族条目嵌套到王国条目
			kingdom_entry.add_detail(fam_entry)

		page.content_container.add_child(kingdom_entry)

	if page.content_container.get_child_count() <= 1:
		_add_hint(page, "暂无外交关系。")


static func _make_button(page: Control, text: String) -> Button:
	var btn = Button.new()
	btn.text = text
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.208, 0.133, 0.086, 0.9)
	style.border_color = Color(0.463, 0.314, 0.169, 1)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 10.0
	style.content_margin_top = 4.0
	style.content_margin_right = 10.0
	style.content_margin_bottom = 4.0
	btn.add_theme_stylebox_override("normal", style)
	var hover = StyleBoxFlat.new()
	hover.bg_color = Color(0.286, 0.188, 0.114, 0.95)
	hover.border_color = Color(0.82, 0.604, 0.294, 1)
	hover.set_border_width_all(1)
	hover.set_corner_radius_all(4)
	hover.content_margin_left = 10.0
	hover.content_margin_top = 4.0
	hover.content_margin_right = 10.0
	hover.content_margin_bottom = 4.0
	btn.add_theme_stylebox_override("hover", hover)
	return btn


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
