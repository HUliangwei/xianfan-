class_name KingdomDiplomacyController
extends RefCounted


static func render(page: Control) -> void:
	var kingdom: Dictionary = World.get_kingdom(page._current_kingdom_id)
	var politics: Dictionary = kingdom.get("politics", {})
	var is_king: bool = World.is_player_king_of(page._current_kingdom_id)

	var entry = page._create_entry()
	entry.set_header_text("外交概览", 15, Color(0.82, 0.604, 0.294, 1))
	entry.set_expandable(false)
	entry.add_detail_row("当前目标：%s｜军事压力：%d" % [String(politics.get("current_goal", "未记录")), int(politics.get("military_pressure", 0))])
	page.content_container.add_child(entry)

	for other_id in World.state.kingdoms.keys():
		if String(other_id) == String(page._current_kingdom_id):
			continue
		var other: Dictionary = World.get_kingdom(String(other_id))
		var relation: Dictionary = World.get_kingdom_diplomacy(page._current_kingdom_id, String(other_id))

		var d_entry = page._create_entry()
		var header_label = Label.new()
		header_label.text = "%s｜%s｜关系值 %d" % [
			String(other.get("name", other_id)),
			String(relation.get("status", "和平")),
			int(relation.get("value", 0))
		]
		header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		header_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		header_label.add_theme_font_size_override("font_size", 14)

		var view_kingdom_btn = page._make_button("查看")
		var other_kid: String = String(other_id)
		view_kingdom_btn.pressed.connect(func():
			page._play_ui_sound("ui_click")
			page.emit_signal("action_requested", &"kingdom", {"kingdom_id": other_kid})
		)

		d_entry.set_header([header_label, view_kingdom_btn])
		d_entry.add_detail_row("禁运：%s｜对方军力 %d｜对方目标：%s" % [
			"、".join(relation.get("embargo_goods", [])),
			int(other.get("resources", {}).get("troops", 0)),
			String(other.get("politics", {}).get("current_goal", "未记录"))
		])

		var btn_hbox = HBoxContainer.new()
		btn_hbox.add_theme_constant_override("separation", 4)
		for action_name in ["宣战", "停战", "结盟", "弃盟", "附属", "释放", "禁运", "走私", "交易"]:
			var act_btn = page._make_button(action_name)
			if not is_king:
				act_btn.disabled = true
				act_btn.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4, 1))
			var a_id = page._current_kingdom_id
			var b_id = String(other_id)
			act_btn.pressed.connect(func():
				page._play_ui_sound("ui_click")
				World.apply_kingdom_diplomacy_action(a_id, b_id, action_name, "grain")
				page.refresh()
			)
			btn_hbox.add_child(act_btn)
		d_entry.add_detail(btn_hbox)
		page.content_container.add_child(d_entry)
