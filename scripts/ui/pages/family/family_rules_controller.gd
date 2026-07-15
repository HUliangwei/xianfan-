class_name FamilyRulesController
extends RefCounted

const ExpandableEntry = preload("res://scripts/ui/components/expandable_entry.gd")


static func render(page: Control, family_id: String) -> void:
	var family: Dictionary = World.get_family(family_id)
	if family.is_empty():
		_add_hint(page, "未找到该家族。")
		return

	var desc_label = Label.new()
	desc_label.text = "族规如同政策卡，会影响家族内部秩序、分润、商队和宗族关系。"
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	desc_label.add_theme_font_size_override("font_size", 13)
	page.content_container.add_child(desc_label)

	var cards: Array = family.get("rule_cards", [])
	if cards.is_empty():
		_add_hint(page, "当前没有族规。")
		return

	for card in cards:
		var card_id: String = String(card.get("id", ""))
		var enabled: bool = bool(card.get("enabled", true))
		var status_text: String = "已启用" if enabled else "未启用"

		var card_entry = _create_entry()
		var card_header = Label.new()
		card_header.text = "%s（%s）" % [String(card.get("name", "族规")), status_text]
		card_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card_header.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		card_header.add_theme_font_size_override("font_size", 14)

		var toggle_btn = _make_button(page, "切换")
		toggle_btn.pressed.connect(func():
			page._play_ui_sound("ui_click")
			_toggle_family_rule(page, family_id, card_id)
		)
		card_entry.set_header([card_header, toggle_btn])

		var desc: String = "%s\n利：%s\n弊：%s" % [
			String(card.get("description", "")),
			String(card.get("benefit", "")),
			String(card.get("drawback", ""))
		]
		if desc != "\n利：\n弊：":
			card_entry.add_detail_row(desc)
		page.content_container.add_child(card_entry)


static func _toggle_family_rule(page: Control, family_id: String, rule_id: String) -> void:
	var family: Dictionary = World.state.families.get(String(family_id), {})
	if family.is_empty():
		return
	var cards: Array = family.get("rule_cards", [])
	for card in cards:
		if String(card.get("id", "")) == String(rule_id):
			card["enabled"] = not bool(card.get("enabled", true))
			break
	family["rule_cards"] = cards
	World.state.families[String(family_id)] = family
	page.refresh()


static func _create_entry() -> ExpandableEntry:
	var entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
	var entry: ExpandableEntry = entry_scene.instantiate() as ExpandableEntry
	return entry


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
