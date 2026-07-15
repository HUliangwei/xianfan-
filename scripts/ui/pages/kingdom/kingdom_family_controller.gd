class_name KingdomFamilyController
extends RefCounted


static func render(page: Control) -> void:
	var families: Array = World.get_families_for_kingdom(page._current_kingdom_id)
	if families.is_empty():
		page._add_desc_label("该王国暂无家族记录。")
		return

	for family in families:
		var family_id: String = String(family.get("id", ""))
		var head: Dictionary = World.get_npc(String(family.get("head_npc_id", "")))

		var entry = page._create_entry()
		var header_label = Label.new()
		header_label.text = "%s" % String(family.get("name", family_id))
		header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		header_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		header_label.add_theme_font_size_override("font_size", 14)

		var view_btn = page._make_button("查看家族")
		var fid = family_id
		view_btn.pressed.connect(func():
			page._play_ui_sound("ui_click")
			page.emit_signal("action_requested", &"family_info", {"family_id": fid})
		)

		entry.set_header([header_label, view_btn])
		entry.add_detail_row("族长：%s｜门第：%s｜资金：%d" % [
			String(head.get("name", family.get("head_npc_id", ""))),
			String(family.get("social_rank", "未知")),
			int(family.get("resources", {}).get("money", 0))
		])

		# 展开后显示成员条目
		var member_ids: Array = family.get("members", [])
		if member_ids is Array:
			for m_id in member_ids:
				var npc: Dictionary = World.get_npc(String(m_id))
				if npc.is_empty():
					continue
				var member_entry = page._create_entry()
				member_entry.set_expandable(false)
				var m_header = Label.new()
				m_header.text = "%s  %s｜%s｜%d岁" % [
					String(npc.get("name", "未知")),
					String(npc.get("gender", "男")),
					String(npc.get("spiritual_root", "")),
					int(npc.get("age", 0))
				]
				m_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				m_header.add_theme_color_override("font_color", Color("c8b896"))
				m_header.add_theme_font_size_override("font_size", 12)

				var m_view_btn = page._make_button("查看")
				var m_npc_id: String = String(m_id)
				m_view_btn.pressed.connect(func():
					page._play_ui_sound("ui_click")
					page.emit_signal("action_requested", &"character", {"npc_id": m_npc_id})
				)

				member_entry.set_header([m_header, m_view_btn])
				entry.add_detail(member_entry)

		page.content_container.add_child(entry)
