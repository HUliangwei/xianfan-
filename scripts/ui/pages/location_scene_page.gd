extends UiPage
class_name LocationScenePage

const LocationSceneCardService = preload("res://scripts/location/location_scene_card_service.gd")
const LocationInfoBarService = preload("res://scripts/location/location_info_bar_service.gd")

var _location_id: String = ""
var _card_buttons: Array[Button] = []
var _selected_card_index: int = -1
var _tween: Tween = null


func _ready() -> void:
	page_id = &"location_scene"
	cache_policy = CachePolicy.NO_CACHE


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	set_meta("context", _context)
	_location_id = String(context.get("location_id", ""))
	visible = true
	_selected_card_index = -1
	_card_buttons.clear()
	refresh()


func on_hide() -> void:
	visible = false
	remove_meta("context")
	_card_buttons.clear()
	_selected_card_index = -1
	if _tween != null and is_instance_valid(_tween):
		_tween.kill()
		_tween = null


func refresh() -> void:
	_clear_children(self)
	if _location_id == "":
		_add_center_notice("缺少 location_id。")
		return
	var loc: Dictionary = World.get_location(_location_id)
	if loc.is_empty():
		_add_center_notice("地点不存在：%s" % _location_id)
		return
	_build_layout(loc)


func _build_layout(loc: Dictionary) -> void:
	var root: VBoxContainer = VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	var info: Dictionary = LocationInfoBarService.build_info_bar(_location_id)
	root.add_child(_build_info_bar(info))
	root.add_child(_build_scene_band(loc))
	root.add_child(_build_card_panel())


func _build_info_bar(info: Dictionary) -> Control:
	var panel: PanelContainer = _make_panel(Color(0.09, 0.064, 0.047, 0.96))
	panel.custom_minimum_size = Vector2(0, 112)
	var wrap: VBoxContainer = VBoxContainer.new()
	wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wrap.add_theme_constant_override("separation", 8)
	panel.add_child(wrap)

	var title: Label = _make_label("%s｜%s" % [String(info.get("name", _location_id)), String(info.get("type_label", ""))], 18, Color(0.82, 0.604, 0.294, 1))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	wrap.add_child(title)

	var first_row: HBoxContainer = HBoxContainer.new()
	first_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	first_row.add_theme_constant_override("separation", 10)
	wrap.add_child(first_row)
	_add_info_cell(first_row, "王国", String(info.get("kingdom_name", "无")), 132)
	_add_info_cell(first_row, "家族", String(info.get("family_name", "无")), 132)
	_add_info_cell(first_row, String(info.get("standard_npc_title", "")), String(info.get("standard_npc_name", "无")), 180)
	_add_info_cell(first_row, "户口", str(int(info.get("households", 0))), 108)

	var second_row: HBoxContainer = HBoxContainer.new()
	second_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	second_row.add_theme_constant_override("separation", 10)
	wrap.add_child(second_row)
	_add_info_cell(second_row, "市场", String(info.get("market_name", "无")), 144)
	_add_info_cell(second_row, "当地资金", str(int(info.get("local_money", 0))), 120)
	var market_label: Label = _add_info_cell(second_row, "市场总资产", str(int(info.get("market_total_assets", 0))), 136)
	market_label.tooltip_text = String(info.get("market_tooltip", ""))
	_add_info_cell(second_row, "驻军", str(int(info.get("garrison_total", 0))), 92)
	_add_info_cell(second_row, "食物", str(int(info.get("food_total", 0))), 92)
	_add_info_cell(second_row, "日期", String(info.get("date_text", "")), 150)
	_add_speed_cell(second_row, int(info.get("speed_value", 1)))
	return panel


func _build_scene_band(loc: Dictionary) -> Control:
	var panel: PanelContainer = _make_panel(Color(0.12, 0.1, 0.08, 0.88))
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var box: VBoxContainer = VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	var title: Label = _make_label(String(loc.get("name", _location_id)), 24, Color(0.9, 0.76, 0.48, 1))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var desc: Label = _make_label(String(loc.get("description", loc.get("text_background", "此处暂用 UI 面板作为地点背景占位。"))), 14, Color("c8b896"))
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(desc)
	return panel


func _build_card_panel() -> Control:
	var panel: PanelContainer = _make_panel(Color(0.08, 0.055, 0.04, 0.96))
	panel.custom_minimum_size = Vector2(0, 190)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	scroll.add_child(row)
	for card in LocationSceneCardService.build_cards(_location_id):
		if card is Dictionary and bool(card.get("visible", true)):
			var btn: Button = _make_card_button(card)
			row.add_child(btn)
			_card_buttons.append(btn)
	return panel


func _unhandled_key_input(event: InputEvent) -> void:
	if not visible or _card_buttons.is_empty():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_LEFT or event.keycode == KEY_A:
			_move_selection(-1)
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_RIGHT or event.keycode == KEY_D:
			_move_selection(1)
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_F or event.keycode == KEY_SPACE or event.keycode == KEY_ENTER:
			_activate_selected_card()
			get_viewport().set_input_as_handled()


func _move_selection(delta: int) -> void:
	if _card_buttons.is_empty():
		return
	_deselect_current()
	_selected_card_index += delta
	if _selected_card_index < 0:
		_selected_card_index = _card_buttons.size() - 1
	elif _selected_card_index >= _card_buttons.size():
		_selected_card_index = 0
	_select_current()


func _activate_selected_card() -> void:
	if _selected_card_index < 0 or _selected_card_index >= _card_buttons.size():
		return
	var btn: Button = _card_buttons[_selected_card_index]
	if btn.disabled:
		return
	btn.pressed.emit()


func _select_current() -> void:
	if _selected_card_index < 0 or _selected_card_index >= _card_buttons.size():
		return
	var btn: Button = _card_buttons[_selected_card_index]
	btn.grab_focus()
	# 黄色边缘 + 弹跳效果
	var hover: StyleBoxFlat = StyleBoxFlat.new()
	hover.bg_color = Color(0.286, 0.188, 0.114, 0.95)
	hover.border_color = Color(1.0, 0.85, 0.2, 1)
	hover.set_border_width_all(2)
	hover.set_corner_radius_all(5)
	hover.content_margin_left = 10.0
	hover.content_margin_top = 8.0
	hover.content_margin_right = 10.0
	hover.content_margin_bottom = 8.0
	btn.add_theme_stylebox_override("selected", hover)
	if _tween != null and is_instance_valid(_tween):
		_tween.kill()
	_tween = create_tween()
	_tween.set_trans(Tween.TRANS_BACK)
	_tween.set_ease(Tween.EASE_OUT)
	var base_pos := btn.position
	_tween.tween_property(btn, "position:y", base_pos.y - 12, 0.12)
	_tween.tween_property(btn, "position:y", base_pos.y, 0.15)


func _deselect_current() -> void:
	if _selected_card_index < 0 or _selected_card_index >= _card_buttons.size():
		return
	var btn: Button = _card_buttons[_selected_card_index]
	btn.remove_theme_stylebox_override("selected")
	if _tween != null and is_instance_valid(_tween):
		_tween.kill()
	btn.position.y = btn.position.y


func _make_card_button(card: Dictionary) -> Button:
	var btn: Button = Button.new()
	btn.custom_minimum_size = Vector2(140, 132)
	btn.text = "%s\n%s" % [String(card.get("title", "")), String(card.get("description", ""))]
	btn.disabled = not bool(card.get("enabled", true))
	_style_button(btn)
	btn.pressed.connect(func():
		var action: StringName = card.get("action", &"")
		if action == &"close":
			action_requested.emit(&"location.close_scene", {"location_id": _location_id})
			return
		else:
			action_requested.emit(action, card.get("context", {}))
	)
	return btn


func _add_info_cell(parent: Control, label: String, value: String, min_width: float = 120.0) -> Label:
	var text: Label = _make_label("%s：%s" % [label, value], 13, Color("c8b896"))
	text.custom_minimum_size = Vector2(min_width, 24)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	text.tooltip_text = text.text
	parent.add_child(text)
	return text


func _add_speed_cell(parent: Control, speed_value: int) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.custom_minimum_size = Vector2(118, 24)
	row.add_child(_make_label("倍速：", 13, Color("c8b896")))
	var speed: OptionButton = OptionButton.new()
	speed.custom_minimum_size = Vector2(64, 24)
	for value in [0, 1, 2, 4, 8]:
		var label: String = "暂停" if value == 0 else "%dx" % value
		speed.add_item(label, value)
		if value == speed_value:
			speed.select(speed.get_item_count() - 1)
	speed.item_selected.connect(func(index: int):
		World.set_time_scale(speed.get_item_id(index))
		refresh()
	)
	row.add_child(speed)
	parent.add_child(row)


func _add_center_notice(text: String) -> void:
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	center.add_child(_make_label(text, 16, Color("c8b896")))


func _make_panel(bg: Color) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = Color(0.463, 0.314, 0.169, 0.65)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 14.0
	style.content_margin_top = 12.0
	style.content_margin_right = 14.0
	style.content_margin_bottom = 12.0
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _style_button(btn: Button) -> void:
	var normal: StyleBoxFlat = StyleBoxFlat.new()
	normal.bg_color = Color(0.208, 0.133, 0.086, 0.9)
	normal.border_color = Color(0.463, 0.314, 0.169, 1)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(5)
	normal.content_margin_left = 10.0
	normal.content_margin_top = 8.0
	normal.content_margin_right = 10.0
	normal.content_margin_bottom = 8.0
	btn.add_theme_stylebox_override("normal", normal)
	var hover: StyleBoxFlat = normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.286, 0.188, 0.114, 0.95)
	hover.border_color = Color(0.82, 0.604, 0.294, 1)
	btn.add_theme_stylebox_override("hover", hover)


func _make_label(text: String, size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


func _clear_children(node: Node) -> void:
	for child in node.get_children():
		child.queue_free()
