# 子控制器 — 从 intel_page.gd 拆分
class_name IntelEventsController
extends RefCounted

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const ExpandableEntry = preload("res://scripts/ui/components/expandable_entry.gd")

static func _show_game_events_intel(page: Control) -> void:
	page._clear(page.content_container)
	var desc = Label.new()
	desc.text = "统一事件判定中枢，记录AI事件、历史事件和基础功能事件。"
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	desc.add_theme_font_size_override("font_size", 13)
	page.content_container.add_child(desc)

	var search_row = page._make_search_row("搜索事件...")
	page.content_container.add_child(search_row)

	var list_container = VBoxContainer.new()
	list_container.add_theme_constant_override("separation", 2)
	list_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.content_container.add_child(list_container)

	var events: Array = World.state.flags.get("game_events", [])
	if events.is_empty():
		var hint = Label.new()
		hint.text = "暂无事件记录。"
		hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
		hint.add_theme_font_size_override("font_size", 13)
		page.content_container.add_child(hint)
		return

	for event in events.slice(0, min(20, events.size())):
		var event_id: String = String(event.get("id", ""))
		var event_type: String = String(event.get("type", ""))
		var event_status: String = String(event.get("status", ""))

		var entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
		var entry: ExpandableEntry = entry_scene.instantiate() as ExpandableEntry
		entry.name = "%s_%s_%s" % [event_id, event_type, event_status]

		# Header：事件ID/类型/状态
		entry.set_header_text("%s｜%s｜%s" % [event_id, event_type, event_status], 14, Color(0.82, 0.604, 0.294, 1))

		# Detail：AI类型 + 摘要
		entry.add_detail_row("AI：%s" % String(event.get("ai_type", "")), 13, Color("c8b896"))
		entry.add_detail_row(String(event.get("summary", "")), 12, Color("c8b896"))

		list_container.add_child(entry)


# ============================================================
# 王国
# ============================================================


