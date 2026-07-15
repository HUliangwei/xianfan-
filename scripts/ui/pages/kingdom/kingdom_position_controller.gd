class_name KingdomPositionController
extends RefCounted


static func render(page: Control) -> void:
	var kingdom: Dictionary = World.get_kingdom(page._current_kingdom_id)
	var is_king: bool = World.is_player_king_of(page._current_kingdom_id)
	var positions: Array = kingdom.get("positions", [])
	if positions.is_empty():
		page._add_desc_label("该王国暂无官职记录。")
		return

	# 收集所有王国成员作为候选人
	var all_members: Array = []
	var families: Array = World.get_families_for_kingdom(page._current_kingdom_id)
	for family in families:
		var member_ids: Array = family.get("members", [])
		if member_ids is Array:
			for m_id in member_ids:
				var npc: Dictionary = World.get_npc(String(m_id))
				if not npc.is_empty():
					all_members.append(npc)

	for pos in positions:
		var pos_index: int = positions.find(pos)
		var current_npc_id: String = String(pos.get("npc_id", ""))
		var current_npc: Dictionary = World.get_npc(current_npc_id)

		var entry = page._create_entry()
		var header_label = Label.new()
		header_label.text = "%s" % String(pos.get("title", ""))
		header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		header_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		header_label.add_theme_font_size_override("font_size", 14)
		entry.set_header([header_label])

		# 俸禄信息和调整
		var salary_row = HBoxContainer.new()
		salary_row.add_theme_constant_override("separation", 6)
		var salary_label = Label.new()
		salary_label.text = "俸禄：%d/月" % int(pos.get("salary", 20))
		salary_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		salary_label.add_theme_color_override("font_color", Color("c8b896"))
		salary_label.add_theme_font_size_override("font_size", 12)
		salary_row.add_child(salary_label)

		if is_king:
			var salary_up_btn = page._make_button("俸禄+10")
			salary_up_btn.pressed.connect(func():
				page._play_ui_sound("ui_click")
				World.change_kingdom_position_salary(page._current_kingdom_id, pos_index, 10)
				page.refresh()
			)
			salary_row.add_child(salary_up_btn)

			var salary_down_btn = page._make_button("俸禄-10")
			salary_down_btn.pressed.connect(func():
				page._play_ui_sound("ui_click")
				World.change_kingdom_position_salary(page._current_kingdom_id, pos_index, -10)
				page.refresh()
			)
			salary_row.add_child(salary_down_btn)

		var concept_btn = page._make_button("官职概念")
		concept_btn.pressed.connect(func():
			page._play_ui_sound("ui_click")
			page.emit_signal("action_requested", &"concept_detail", {"text": "官职：%s\n\n官职是王国治理体系中的核心角色，负责管理特定领域的事务。不同官职有不同的权限和俸禄。" % String(pos.get("title", ""))})
		)
		salary_row.add_child(concept_btn)
		entry.add_detail(salary_row)

		# 任职条目（最上面）
		var appoint_entry = page._create_entry()
		appoint_entry.set_expandable(false)
		var appoint_header = Label.new()
		if not current_npc.is_empty():
			appoint_header.text = "▶ 任职：%s" % String(current_npc.get("name", current_npc_id))
		else:
			appoint_header.text = "▶ 任职：空缺"
		appoint_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		appoint_header.add_theme_color_override("font_color", Color(0.9, 0.7, 0.3, 1))
		appoint_header.add_theme_font_size_override("font_size", 13)

		if not current_npc.is_empty():
			var a_view_btn = page._make_button("查看")
			var a_npc_id: String = current_npc_id
			a_view_btn.pressed.connect(func():
				page._play_ui_sound("ui_click")
				page.emit_signal("action_requested", &"character", {"npc_id": a_npc_id})
			)
			var a_locate_btn = page._make_button("定位")
			a_locate_btn.pressed.connect(func():
				page._play_ui_sound("ui_click")
				page.emit_signal("action_requested", &"locate_npc", {"npc_id": a_npc_id})
			)
			appoint_entry.set_header([appoint_header, a_view_btn, a_locate_btn])
		else:
			appoint_entry.set_header([appoint_header])
		entry.add_detail(appoint_entry)

		# 成员条目（候选人）
		for npc in all_members:
			var npc_id: String = String(npc.get("id", ""))
			if npc_id == current_npc_id:
				continue  # 跳过已任职者
			var member_entry = page._create_entry()
			member_entry.set_expandable(false)
			var m_header = Label.new()
			m_header.text = "  %s" % String(npc.get("name", "未知"))
			m_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			m_header.add_theme_color_override("font_color", Color("c8b896"))
			m_header.add_theme_font_size_override("font_size", 12)

			if is_king:
				var appoint_btn = page._make_button("任命")
				var captured_pos_index: int = pos_index
				var captured_npc_id: String = npc_id
				appoint_btn.pressed.connect(func():
					page._play_ui_sound("ui_click")
					World.change_kingdom_position_salary(page._current_kingdom_id, captured_pos_index, 0)
					# Actually we need to change the npc_id, not salary
					# Use a different approach - directly modify
					var k: Dictionary = World.get_kingdom(page._current_kingdom_id)
					var pos_arr: Array = k.get("positions", [])
					if captured_pos_index >= 0 and captured_pos_index < pos_arr.size():
						pos_arr[captured_pos_index]["npc_id"] = captured_npc_id
						k["positions"] = pos_arr
					page.refresh()
				)
				member_entry.set_header([m_header, appoint_btn])
			else:
				member_entry.set_header([m_header])
			entry.add_detail(member_entry)

		page.content_container.add_child(entry)
