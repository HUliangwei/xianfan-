# 子控制器 — 从 intel_page.gd 拆分
class_name IntelOfficialsController
extends RefCounted

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const ExpandableEntry = preload("res://scripts/ui/components/expandable_entry.gd")

static func _show_officials_intel(page: Control) -> void:
	page._clear(page.content_container)
	var desc = Label.new()
	desc.text = "按王国分组列举各官职NPC。点击王国展开查看各官职。"
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	desc.add_theme_font_size_override("font_size", 13)
	page.content_container.add_child(desc)

	var search_row = page._make_search_row("搜索高官...")
	page.content_container.add_child(search_row)

	var list_container = VBoxContainer.new()
	list_container.add_theme_constant_override("separation", 2)
	list_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.content_container.add_child(list_container)

	for kingdom_id in World.state.kingdoms.keys():
		var kingdom: Dictionary = World.get_kingdom(String(kingdom_id))
		var k_name: String = String(kingdom.get("name", kingdom_id))
		var positions: Array = kingdom.get("positions", [])

		# 王国 ExpandableEntry
		var entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
		var kingdom_entry: ExpandableEntry = entry_scene.instantiate() as ExpandableEntry
		kingdom_entry.name = k_name
		kingdom_entry.set_header_text("王国：%s｜官职数：%d" % [k_name, positions.size()], 15, Color(0.82, 0.604, 0.294, 1))

		if positions.is_empty():
			kingdom_entry.add_detail_row("  （无官职记录）", 12, Color(0.5, 0.5, 0.5, 1))
			kingdom_entry.set_expandable(false)
		else:
			for pos in positions:
				var npc_id: String = String(pos.get("npc_id", ""))
				var npc: Dictionary = World.get_npc(npc_id)
				var pos_title: String = String(pos.get("title", ""))
				var npc_name: String = String(npc.get("name", npc_id))
				var permissions: String = _diplomacy_permissions(page, pos_title)

				# 官职 ExpandableEntry（嵌套在王国内）
				var pos_entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
				var pos_entry: ExpandableEntry = pos_entry_scene.instantiate() as ExpandableEntry
				pos_entry.name = "%s_%s" % [npc_name, pos_title]

				var pos_header_label = Label.new()
				pos_header_label.text = "%s｜%s" % [pos_title, npc_name]
				pos_header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				pos_header_label.add_theme_color_override("font_color", Color("c8b896"))
				pos_header_label.add_theme_font_size_override("font_size", 13)

				var char_btn = page._make_button("角色")
				char_btn.pressed.connect(func():
					page._play_ui_sound("ui_click")
					page.emit_signal("action_requested", &"character", {"npc_id": npc_id, "tab": 1})
				)
				pos_entry.set_header([pos_header_label, char_btn])

				# 展开详情：可触发的外交权限
				pos_entry.add_detail_row("可触发：%s" % permissions, 13, Color("c8b896"))

				kingdom_entry.add_detail(pos_entry)

		list_container.add_child(kingdom_entry)



static func _diplomacy_permissions(page: Control, title: String) -> String:
	var t: String = title
	if t.contains("王") or t.contains("国君"):
		return "宣战、停战、结盟、弃盟、让位、城镇/村庄转让"
	if t.contains("相") or t.contains("令"):
		return "政策卡、禁运、通商、交易、逼宫、家族转让"
	if t.contains("将") or t.contains("都尉"):
		return "宣战游说、停战军议、走私查缉、NPC转让"
	return "联姻、贸易协定、拉拢、挑拨、情报传递"


# ============================================================
# 装备图鉴
# ============================================================


