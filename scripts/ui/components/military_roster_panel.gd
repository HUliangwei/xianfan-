extends Control
class_name MilitaryRosterPanel

signal entry_selected(type_id: String, count: int, panel_type: String)
signal panel_type_changed(panel_type: String, data: Dictionary)

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")

## 面板状态
var panel_type: String = "player_team"
var panel_data: Dictionary = {}
var allowed_types: Array = ["player_team", "location_garrison", "caravan_guard", "disband"]
var sibling_panel: MilitaryRosterPanel = null

## 内部节点
var _outer_panel: PanelContainer = null
var _title_label: Label = null
var _nav_row: HBoxContainer = null
var _left_arrow_btn: Button = null
var _right_arrow_btn: Button = null
var _scroll: ScrollContainer = null
var _entries_vbox: VBoxContainer = null


func _ready() -> void:
	_init_nodes()


func _init_nodes() -> void:
	if _outer_panel != null:
		return
	# 整体面板
	_outer_panel = PanelContainer.new()
	_outer_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.086, 0.059, 0.9)
	style.border_color = Color(0.463, 0.314, 0.169, 1)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 8.0
	style.content_margin_top = 6.0
	style.content_margin_right = 8.0
	style.content_margin_bottom = 6.0
	_outer_panel.add_theme_stylebox_override("panel", style)
	add_child(_outer_panel)

	var vbox = VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 4)
	_outer_panel.add_child(vbox)

	_title_label = Label.new()
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 15)
	_title_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	vbox.add_child(_title_label)

	_nav_row = HBoxContainer.new()
	_nav_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_nav_row.add_theme_constant_override("separation", 8)
	vbox.add_child(_nav_row)

	_left_arrow_btn = Button.new()
	_left_arrow_btn.text = "<"
	_left_arrow_btn.custom_minimum_size = Vector2(28, 24)
	_left_arrow_btn.pressed.connect(_nav_left)
	_apply_arrow_style(_left_arrow_btn)
	_nav_row.add_child(_left_arrow_btn)

	var type_label = Label.new()
	type_label.text = ""
	type_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_nav_row.add_child(type_label)

	_right_arrow_btn = Button.new()
	_right_arrow_btn.text = ">"
	_right_arrow_btn.custom_minimum_size = Vector2(28, 24)
	_right_arrow_btn.pressed.connect(_nav_right)
	_apply_arrow_style(_right_arrow_btn)
	_nav_row.add_child(_right_arrow_btn)

	var sep = HSeparator.new()
	vbox.add_child(sep)

	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = 0
	_scroll.vertical_scroll_mode = 2
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scroll.anchor_top = 0
	_scroll.offset_top = 0
	vbox.add_child(_scroll)

	_entries_vbox = VBoxContainer.new()
	_entries_vbox.add_theme_constant_override("separation", 2)
	_entries_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_entries_vbox)


func setup(p_type: String, p_data: Dictionary, p_allowed: Array) -> void:
	_init_nodes()
	panel_type = p_type
	panel_data = p_data.duplicate(true)
	allowed_types = p_allowed.duplicate()
	refresh()


func refresh() -> void:
	_init_nodes()
	_update_title()
	_update_nav_buttons()
	_render_entries()


func _update_title() -> void:
	if _title_label == null:
		return
	var title: String = MilitaryTransferService.get_panel_title(World.state, panel_type, panel_data)
	_title_label.text = title


func _update_nav_buttons() -> void:
	if _left_arrow_btn == null or _right_arrow_btn == null:
		return
	_left_arrow_btn.visible = allowed_types.size() > 1
	_right_arrow_btn.visible = allowed_types.size() > 1


func _nav_left() -> void:
	_cycle_type(-1)


func _nav_right() -> void:
	_cycle_type(1)


func _cycle_type(direction: int) -> void:
	if allowed_types.size() <= 1:
		return
	var sibling_type: String = ""
	if sibling_panel != null:
		sibling_type = sibling_panel.panel_type
	var start_idx: int = allowed_types.find(panel_type)
	if start_idx < 0:
		start_idx = 0
	var idx: int = start_idx
	var tried: int = 0
	while tried < allowed_types.size():
		idx = idx + direction
		if idx < 0:
			idx = allowed_types.size() - 1
		if idx >= allowed_types.size():
			idx = 0
		var new_type: String = String(allowed_types[idx])

		# 跳过与 sibling 相同的类型
		if new_type == sibling_type and allowed_types.size() > 1:
			tried = tried + 1
			continue

		# 跳过没有有效数据的面板类型
		if new_type == "location_garrison":
			var loc_id: String = ""
			if panel_data.has("location_id"):
				loc_id = String(panel_data.get("location_id", ""))
			if loc_id == "":
				tried = tried + 1
				continue
			panel_data = {"location_id": loc_id}
			panel_type = new_type
			panel_type_changed.emit(panel_type, panel_data)
			refresh()
			return
		elif new_type == "caravan_guard":
			var cid: String = ""
			if panel_data.has("caravan_id"):
				cid = String(panel_data.get("caravan_id", ""))
			if cid == "":
				tried = tried + 1
				continue
			panel_data = {"caravan_id": cid}
			panel_type = new_type
			panel_type_changed.emit(panel_type, panel_data)
			refresh()
			return
		else:
			panel_type = new_type
			panel_data = {}
			panel_type_changed.emit(panel_type, panel_data)
			refresh()
			return
		tried = tried + 1


func _render_entries() -> void:
	if _entries_vbox == null:
		return
	for child in _entries_vbox.get_children():
		child.queue_free()

	var soldiers: Dictionary = MilitaryTransferService.get_panel_data(World.state, panel_type, panel_data)

	if panel_type == "disband":
		var hint = Label.new()
		hint.text = "转入此栏的士兵将被解散"
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
		hint.add_theme_font_size_override("font_size", 12)
		_entries_vbox.add_child(hint)
		return

	if soldiers.is_empty():
		var empty = Label.new()
		empty.text = "无士兵"
		empty.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
		empty.add_theme_font_size_override("font_size", 13)
		_entries_vbox.add_child(empty)
		return

	for type_id in soldiers:
		var count: int = int(soldiers[type_id])
		if count <= 0:
			continue
		_add_entry(type_id, count)


func _add_entry(type_id: String, count: int) -> void:
	var entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
	var entry = entry_scene.instantiate()

	var header_label = Label.new()
	var s_config: Dictionary = World.get_soldier_type(type_id)
	var s_name: String = String(s_config.get("name", type_id)) if not s_config.is_empty() else type_id
	header_label.text = s_name
	header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_label.add_theme_color_override("font_color", Color("c8b896"))
	header_label.add_theme_font_size_override("font_size", 13)

	var count_label = Label.new()
	count_label.text = "x%d" % count
	count_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	count_label.add_theme_font_size_override("font_size", 14)

	entry.set_header([header_label, count_label])

	var captured_type: String = type_id
	var captured_count: int = count
	var captured_panel: String = panel_type
	entry.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			entry_selected.emit(captured_type, captured_count, captured_panel)
	)

	_entries_vbox.add_child(entry)


func _apply_arrow_style(btn: Button) -> void:
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.208, 0.133, 0.086, 0.9)
	style.border_color = Color(0.463, 0.314, 0.169, 1)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 4.0
	style.content_margin_top = 2.0
	style.content_margin_right = 4.0
	style.content_margin_bottom = 2.0
	btn.add_theme_stylebox_override("normal", style)
	var hover = StyleBoxFlat.new()
	hover.bg_color = Color(0.286, 0.188, 0.114, 0.95)
	hover.border_color = Color(0.82, 0.604, 0.294, 1)
	hover.set_border_width_all(1)
	hover.set_corner_radius_all(4)
	hover.content_margin_left = 4.0
	hover.content_margin_top = 2.0
	hover.content_margin_right = 4.0
	hover.content_margin_bottom = 2.0
	btn.add_theme_stylebox_override("hover", hover)
