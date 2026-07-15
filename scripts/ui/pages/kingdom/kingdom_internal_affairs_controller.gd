class_name KingdomInternalAffairsController
extends RefCounted


static func render(page: Control) -> void:
	var kingdom: Dictionary = World.get_kingdom(page._current_kingdom_id)
	var is_king: bool = World.is_player_king_of(page._current_kingdom_id)
	var policy_cards: Array = kingdom.get("policy_cards", [])

	if policy_cards is Array and not policy_cards.is_empty():
		for card in policy_cards:
			var card_entry = page._create_entry()
			var card_name: String = String(card.get("name", "未命名政策"))
			var card_desc: String = String(card.get("description", ""))
			var card_enabled: bool = card.get("enabled", false)
			var status_text: String = "已启用" if card_enabled else "未启用"
			var last_toggle_month: int = int(card.get("last_toggle_month", 0))
			var last_toggle_year: int = int(card.get("last_toggle_year", 0))
			var current_month: int = World.state.current_month
			var current_year: int = World.state.current_year
			var months_since: int = (current_year - last_toggle_year) * 12 + (current_month - last_toggle_month)
			var cooldown_text: String = ""
			if months_since < 12 and last_toggle_year > 0:
				cooldown_text = "｜冷却%d月" % (12 - months_since)
			var card_header = Label.new()
			card_header.text = "%s（%s）%s" % [card_name, status_text, cooldown_text]
			card_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			card_header.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
			card_header.add_theme_font_size_override("font_size", 14)

			var toggle_btn = page._make_button("切换" if is_king else "🔒")
			if is_king:
				var captured_kingdom_id: String = page._current_kingdom_id
				var captured_card_index: int = policy_cards.find(card)
				toggle_btn.pressed.connect(func():
					page._play_ui_sound("ui_click")
					var k: Dictionary = World.get_kingdom(captured_kingdom_id)
					var cards: Array = k.get("policy_cards", [])
					if captured_card_index >= 0 and captured_card_index < cards.size():
						var c: Dictionary = cards[captured_card_index]
						# 检查冷却
						var lt_month: int = int(c.get("last_toggle_month", 0))
						var lt_year: int = int(c.get("last_toggle_year", 0))
						var cur_month: int = World.state.current_month
						var cur_year: int = World.state.current_year
						var cooldown_months: int = (cur_year - lt_year) * 12 + (cur_month - lt_month)
						if cooldown_months < 12 and lt_year > 0:
							page._show_notice("政策切换冷却中，还需%d个月。" % (12 - cooldown_months))
							return
						c["enabled"] = not c.get("enabled", false)
						c["last_toggle_month"] = cur_month
						c["last_toggle_year"] = cur_year
						cards[captured_card_index] = c
						k["policy_cards"] = cards
					page.refresh()
				)
			else:
				toggle_btn.tooltip_text = "需要国王职位才能切换政策"
				toggle_btn.pressed.connect(func(): page._show_notice("只有国王才能切换政策卡。"))
			card_entry.set_header([card_header, toggle_btn])

			if card_desc != "":
				card_entry.add_detail_row(card_desc)
			page.content_container.add_child(card_entry)
	else:
		page._add_desc_label("暂无政策卡。")
