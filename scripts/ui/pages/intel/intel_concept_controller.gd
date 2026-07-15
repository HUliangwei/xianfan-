# 子控制器 — 从 intel_page.gd 拆分
class_name IntelConceptController
extends RefCounted

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const ExpandableEntry = preload("res://scripts/ui/components/expandable_entry.gd")
const FeatureMetadataService = preload("res://scripts/foundation/feature/feature_metadata_service.gd")

static func _show_concept_codex(page: Control) -> void:
	page._clear(page.content_container)
	var desc = Label.new()
	desc.text = "概念百科整合NPC互动、家族王国、市场商品、系统功能和修行等说明。"
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	desc.add_theme_font_size_override("font_size", 13)
	page.content_container.add_child(desc)

	var cat_row = HBoxContainer.new()
	cat_row.add_theme_constant_override("separation", 6)
	cat_row.alignment = BoxContainer.ALIGNMENT_CENTER
	page.content_container.add_child(cat_row)

	var categories = [
		{"name": "NPC互动类", "key": "npc_interaction"},
		{"name": "家族王国", "key": "family_kingdom"},
		{"name": "市场商品", "key": "market_goods"},
		{"name": "系统功能", "key": "system_features"},
		{"name": "其他", "key": "other"},
	]
	for cat in categories:
		var btn = page._make_button(String(cat["name"]))
		btn.pressed.connect(_show_concept_category.bind(page, String(cat["key"])))
		cat_row.add_child(btn)

	_show_concept_category(page, "npc_interaction")



static func _show_concept_category(page: Control, category: String) -> void:
	# 只删除动态内容节点（保留 desc 和分类按钮行）
	for child in page.content_container.get_children():
		if child.name == "ConceptSearchRow" or child.name == "ConceptListContainer":
			child.queue_free()

	if category == "system_features":
		_show_system_features(page)
		return

	var search_row = page._make_search_row("搜索概念...")
	search_row.name = "ConceptSearchRow"
	page.content_container.add_child(search_row)

	var list_container = VBoxContainer.new()
	list_container.name = "ConceptListContainer"
	list_container.add_theme_constant_override("separation", 2)
	list_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.content_container.add_child(list_container)

	var concept_map = {
		"npc_interaction": ["招揽", "过户", "求婚", "刺杀", "和好", "武斗", "智斗", "劫掠"],
		"family_kingdom": ["产业", "装备", "官职", "商队"],
		"market_goods": ["商品"],
		"other": ["灵根", "切磋仙法"],
	}
	var names: Array = concept_map.get(category, [])
	var is_mortal: bool = String(World.state.player_cultivation_stage) == "凡人"

	for name in names:
		var n = String(name)
		var entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
		var entry: ExpandableEntry = entry_scene.instantiate() as ExpandableEntry
		entry.name = n

		# Header：概念名称
		var header_label = Label.new()
		header_label.text = n
		header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		header_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		header_label.add_theme_font_size_override("font_size", 14)

		if n == "切磋仙法" and is_mortal:
			var disabled_label = Label.new()
			disabled_label.text = "（凡人不可用）"
			disabled_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
			disabled_label.add_theme_font_size_override("font_size", 12)
			entry.set_header([header_label, disabled_label])
			entry.set_expandable(false)
		else:
			var detail_btn = page._make_button("查看")
			detail_btn.pressed.connect(func():
				page._play_ui_sound("ui_click")
				page.emit_signal("action_requested", &"concept_detail", {"title": n, "text": page._concept_text(n)})
			)
			entry.set_header([header_label, detail_btn])

			# Detail：概念说明文本
			entry.add_detail_row(page._concept_text(n), 13, Color("c8b896"))

		list_container.add_child(entry)


static func _show_system_features(page: Control) -> void:
	var search_row = page._make_search_row("搜索系统功能...")
	search_row.name = "ConceptSearchRow"
	page.content_container.add_child(search_row)

	var list_container = VBoxContainer.new()
	list_container.name = "ConceptListContainer"
	list_container.add_theme_constant_override("separation", 2)
	list_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.content_container.add_child(list_container)

	var metadata_service = FeatureMetadataService.new()
	var features = metadata_service.get_visible_features()

	var system_names = {
		"system": "基础系统",
		"economy": "经济系统",
		"military": "军事系统",
		"character": "角色系统",
		"location": "地点系统",
		"family": "家族系统",
		"kingdom": "王国系统",
		"intel": "情报系统",
		"companions": "伙伴系统",
		"incubator": "待开发 / 未接入",
	}

	var grouped: Dictionary = {}
	for full_id in features:
		var meta = features[full_id]
		var system_id = meta.get("system", meta.get("system_id", "unknown"))
		if not grouped.has(system_id):
			grouped[system_id] = []
		grouped[system_id].append(meta)

	var system_order = ["system", "economy", "military", "character", "location", "family", "kingdom", "intel", "companions", "incubator"]

	for system_id in system_order:
		if not grouped.has(system_id):
			continue
		var system_name = system_names.get(system_id, system_id)

		var section_label = Label.new()
		section_label.text = "【%s】" % system_name
		section_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		section_label.add_theme_font_size_override("font_size", 15)
		list_container.add_child(section_label)

		var system_features = grouped[system_id]
		for meta in system_features:
			var feature_name = meta.get("name", "未命名功能")
			var full_id = meta.get("full_id", meta.get("id", meta.get("route", "")))
			var description = meta.get("description", "")
			var implemented = meta.get("implemented", false)
			var status = meta.get("implementation_status", "")
			var entry_points = meta.get("entry_points", [])
			var entry_sources = meta.get("entry_sources", [])
			var permission = meta.get("permission_rule", "")

			var status_text = "已接入"
			var status_color = Color(0.4, 0.8, 0.4, 1)
			if not implemented:
				if status == "planned":
					status_text = "计划中"
					status_color = Color(0.9, 0.6, 0.2, 1)
				else:
					status_text = "未接入"
					status_color = Color(0.6, 0.6, 0.6, 1)

			var all_entries: Array = []
			if entry_points is Array:
				for ep in entry_points:
					all_entries.append(String(ep))
			if entry_sources is Array:
				for es in entry_sources:
					all_entries.append(String(es))

			var entry_text = ""
			if not all_entries.is_empty():
				entry_text = "入口：%s" % " / ".join(all_entries)

			var detail_text = "功能ID：%s\n所属系统：%s\n状态：%s\n\n%s" % [
				String(full_id),
				String(system_name),
				status_text,
				String(description),
			]
			if entry_text != "":
				detail_text += "\n\n" + entry_text
			if permission != "":
				detail_text += "\n权限：%s" % permission

			var entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
			var entry: ExpandableEntry = entry_scene.instantiate() as ExpandableEntry
			entry.name = feature_name

			var header_label = Label.new()
			header_label.text = feature_name
			header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			header_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
			header_label.add_theme_font_size_override("font_size", 14)

			var status_label = Label.new()
			status_label.text = status_text
			status_label.add_theme_color_override("font_color", status_color)
			status_label.add_theme_font_size_override("font_size", 12)

			var open_btn = page._make_button("打开")
			var action_id: String = String(full_id)
			if action_id == "":
				action_id = String(meta.get("route", ""))
			open_btn.pressed.connect(func():
				page._play_ui_sound("ui_click")
				if action_id != "":
					page.emit_signal("action_requested", StringName(action_id), {})
			)
			entry.set_header([header_label, status_label, open_btn])

			entry.add_detail_row(detail_text, 13, Color("c8b896"))
			list_container.add_child(entry)


# ============================================================
# 事件记录
# ============================================================
