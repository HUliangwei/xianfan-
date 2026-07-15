# 子控制器 — 从 intel_page.gd 拆分
class_name IntelKingdomFamilyController
extends RefCounted

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const ExpandableEntry = preload("res://scripts/ui/components/expandable_entry.gd")

static func _show_kingdom_family_intel(page: Control) -> void:
	page._clear(page.content_container)
	var desc = Label.new()
	desc.text = "点击王国条目展开其下属家族，家族条目展开查看成员。"
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	desc.add_theme_font_size_override("font_size", 13)
	page.content_container.add_child(desc)

	var search_row = page._make_search_row("搜索王国/家族...")
	page.content_container.add_child(search_row)

	var list_container = VBoxContainer.new()
	list_container.add_theme_constant_override("separation", 2)
	list_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.content_container.add_child(list_container)

	for kingdom_id in World.state.kingdoms.keys():
		_add_kingdom_entry(page, String(kingdom_id), list_container)



static func _add_kingdom_entry(page: Control, kingdom_id: String, parent: Control) -> void:
	var kingdom: Dictionary = World.get_kingdom(kingdom_id)
	var capital: Dictionary = World.get_location(String(kingdom.get("capital_location_id", "")))
	var ruler_family: Dictionary = World.get_family(String(kingdom.get("ruler_family_id", "")))

	var entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
	var entry: ExpandableEntry = entry_scene.instantiate() as ExpandableEntry
	entry.name = String(kingdom.get("name", kingdom_id))

	# Header
	var header_label = Label.new()
	header_label.text = "%s｜都城：%s｜统治家族：%s｜金库%d｜粮食%d｜军队%d" % [
		String(kingdom.get("name", kingdom_id)),
		String(capital.get("name", "")),
		String(ruler_family.get("name", "")),
		int(kingdom.get("resources", {}).get("treasury", 0)),
		int(kingdom.get("resources", {}).get("grain", 0)),
		int(kingdom.get("resources", {}).get("troops", 0))
	]
	header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	header_label.add_theme_font_size_override("font_size", 14)

	var detail_btn = page._make_button("详情")
	detail_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		page.emit_signal("action_requested", &"kingdom", {"kingdom_id": kingdom_id})
	)

	entry.set_header([header_label, detail_btn])

	# 展开：该王国下的家族
	var families: Array = World.get_families_for_kingdom(kingdom_id)
	if families.is_empty():
		var no_family = Label.new()
		no_family.text = "  （无家族）"
		no_family.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
		no_family.add_theme_font_size_override("font_size", 12)
		entry.add_detail(no_family)
		entry.set_expandable(false)
	else:
		for fam in families:
			var fam_id: String = String(fam.get("id", ""))
			var fam_name: String = String(fam.get("name", fam_id))
			var fam_title: String = String(fam.get("title", ""))
			var members: Array = fam.get("members", [])
			var fam_text = "└ %s｜%s｜成员%d" % [fam_name, fam_title, members.size()]

			# 家族条目也使用 ExpandableEntry（嵌套）
			var fam_entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
			var fam_entry: ExpandableEntry = fam_entry_scene.instantiate() as ExpandableEntry
			fam_entry.name = fam_name

			var fam_label = Label.new()
			fam_label.text = fam_text
			fam_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			fam_label.add_theme_color_override("font_color", Color("c8b896"))
			fam_label.add_theme_font_size_override("font_size", 13)

			var fam_detail_btn = page._make_button("详情")
			fam_detail_btn.pressed.connect(func():
				page._play_ui_sound("ui_click")
				page.emit_signal("action_requested", &"family", {"family_id": fam_id})
			)
			fam_entry.set_header([fam_label, fam_detail_btn])

			# 展开：家族成员
			if members.is_empty():
				fam_entry.set_expandable(false)
			else:
				for member_id in members:
					var mid: String = String(member_id)
					var member_npc: Dictionary = World.get_npc(mid)
					var member_text = "└ %s｜%s" % [
						String(member_npc.get("name", mid)),
						String(member_npc.get("role", ""))
					]
					var m_id = mid
					fam_entry.add_detail_row_with_button(member_text, "角色", func():
						page._play_ui_sound("ui_click")
						page.emit_signal("action_requested", &"character", {"npc_id": m_id, "tab": 1})
					)

			# 将家族条目添加到王国条目的 DetailContent
			entry.add_detail(fam_entry)

	parent.add_child(entry)


# ============================================================
# 共用组件
# ============================================================


