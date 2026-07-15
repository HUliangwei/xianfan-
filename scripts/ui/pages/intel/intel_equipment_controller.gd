# 子控制器 — 从 intel_page.gd 拆分
class_name IntelEquipmentController
extends RefCounted

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const ExpandableEntry = preload("res://scripts/ui/components/expandable_entry.gd")

static func _show_equipment_codex(page: Control) -> void:
	page._clear(page.content_container)
	var search_row = page._make_search_row("搜索装备...")
	page.content_container.add_child(search_row)

	var list_container = VBoxContainer.new()
	list_container.add_theme_constant_override("separation", 2)
	list_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.content_container.add_child(list_container)

	var hidden_count = 0
	for item_id in World.state.items.keys():
		var iid: String = String(item_id)
		var item: Dictionary = World.get_item(iid)
		var item_type: String = String(item.get("type", ""))
		if item_type != "weapon" and item_type != "armor":
			continue
		if not World.is_item_discovered(iid):
			hidden_count += 1
			continue

		var entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
		var entry: ExpandableEntry = entry_scene.instantiate() as ExpandableEntry
		entry.name = String(item.get("name", iid))

		# Header：图标 + 名称/类型/价格
		var header_hbox = HBoxContainer.new()
		header_hbox.add_theme_constant_override("separation", 6)
		page._add_item_icon(header_hbox, item, iid)

		var header_label = Label.new()
		header_label.text = "%s｜类型 %s｜默认价 %d" % [
			String(item.get("name", iid)), item_type,
			int(item.get("base_price", 0))
		]
		header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		header_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		header_label.add_theme_font_size_override("font_size", 14)
		header_hbox.add_child(header_label)

		var detail_btn = page._make_button("详情")
		detail_btn.pressed.connect(func():
			page._play_ui_sound("ui_click")
			page.emit_signal("action_requested", &"item_detail", {"item_id": iid})
		)
		header_hbox.add_child(detail_btn)

		entry.set_header([header_hbox])

		# Detail：重量、属性
		entry.add_detail_row("重量：%.1f｜属性：%s" % [
			float(item.get("weight", 0.0)),
			page._format_stats_dict(item.get("stats", {}))
		], 13, Color("c8b896"))

		list_container.add_child(entry)

	if hidden_count > 0:
		var hint = Label.new()
		hint.text = "未发现武器防具条目：%d。通过获得、购买或开发者调试器解锁。" % hidden_count
		hint.add_theme_color_override("font_color", Color(0.6, 0.6, 0.5, 1))
		hint.add_theme_font_size_override("font_size", 11)
		page.content_container.add_child(hint)


# ============================================================
# 通用图鉴分类（宠物/仙术）
# ============================================================


static func _show_codex_category(page: Control, category: String, _title: String) -> void:
	page._clear(page.content_container)
	var search_row = page._make_search_row("搜索...")
	page.content_container.add_child(search_row)

	var list_container = VBoxContainer.new()
	list_container.add_theme_constant_override("separation", 2)
	list_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.content_container.add_child(list_container)

	var hidden_count = 0
	var visible_count = 0
	var entries: Array = World.get_codex_entries(category)
	for entry in entries:
		var entry_id: String = String(entry.get("id", ""))
		if not World.is_codex_discovered(entry_id):
			hidden_count += 1
			continue
		visible_count += 1

		var entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
		var codex_entry: ExpandableEntry = entry_scene.instantiate() as ExpandableEntry
		codex_entry.name = String(entry.get("name", entry_id))

		# Header：图标 + 名称/品阶/来源
		var header_hbox = HBoxContainer.new()
		header_hbox.add_theme_constant_override("separation", 8)
		page._add_item_icon(header_hbox, entry, entry_id)

		var header_label = Label.new()
		header_label.text = "%s｜品阶 %s｜来源 %s" % [
			String(entry.get("name", entry_id)),
			String(entry.get("rank", "未定")),
			String(entry.get("source", "未知"))
		]
		header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		header_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		header_label.add_theme_font_size_override("font_size", 14)
		header_hbox.add_child(header_label)

		codex_entry.set_header([header_hbox])

		# Detail：描述、效果、骑乘信息
		var rideable_text = ""
		if category == "pet":
			rideable_text = "可骑乘：%s\n" % ("是" if bool(entry.get("is_rideable", false)) else "否")
		codex_entry.add_detail_row("%s%s效果：%s" % [
			rideable_text,
			String(entry.get("description", "")),
			page._format_stats_dict(entry.get("effects", {}))
		], 13, Color("c8b896"))

		list_container.add_child(codex_entry)

	if visible_count == 0:
		var hint = Label.new()
		hint.text = "尚未发现相关图鉴。通过探索、交易、任务或开发者调试器解锁。"
		hint.add_theme_color_override("font_color", Color(0.6, 0.6, 0.5, 1))
		hint.add_theme_font_size_override("font_size", 12)
		page.content_container.add_child(hint)
	if hidden_count > 0:
		var hint = Label.new()
		hint.text = "未发现条目：%d" % hidden_count
		hint.add_theme_color_override("font_color", Color(0.6, 0.6, 0.5, 1))
		hint.add_theme_font_size_override("font_size", 11)
		page.content_container.add_child(hint)


# ============================================================
# 商队情报
# ============================================================


