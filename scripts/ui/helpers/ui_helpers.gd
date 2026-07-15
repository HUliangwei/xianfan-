extends RefCounted
class_name UiHelpers

const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")


## 创建等距 MarginContainer 并添加到父节点
static func margin(parent: Control, value: int) -> MarginContainer:
	var m = MarginContainer.new()
	m.add_theme_constant_override("margin_left", value)
	m.add_theme_constant_override("margin_top", value)
	m.add_theme_constant_override("margin_right", value)
	m.add_theme_constant_override("margin_bottom", value)
	parent.add_child(m)
	return m


## 填充菜单按钮行
static func fill_menu(panel: PanelContainer, names: Array, callable: Callable) -> void:
	var m = margin(panel, 8)
	var row = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	m.add_child(row)
	const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
	for item in names:
		var button = UiKit.make_button(String(item), Callable(), "menu")
		button.custom_minimum_size = Vector2(50, 38)
		if String(item) == "仙门" and World.has_world() and String(World.state.player_cultivation_stage) == "凡人":
			button.disabled = true
			button.tooltip_text = "玩家仍是凡人，仙门相关入口暂不可用。"
			button.modulate = Color(0.55, 0.55, 0.55, 0.75)
		else:
			button.pressed.connect(callable.bind(item))
		row.add_child(button)


## 添加按钮到父节点（返回按钮实例）
static func add_button(parent: Control, text: String, callable: Callable) -> Button:
	if text == "关闭":
		return null
	const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
	var button = UiKit.make_button(text, Callable(), "primary")
	button.pressed.connect(callable)
	parent.add_child(button)
	return button


## 添加右上角离开按钮（需要 modal_body 参数）
static func add_top_right_leave_button(modal_body: VBoxContainer, hide_callable: Callable, text: String = "离开") -> Button:
	var row = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 6)
	modal_body.add_child(row)
	return add_button(row, text, hide_callable)


## 添加 OptionButton
static func add_option_button(parent: Control, items: Array) -> OptionButton:
	var option = OptionButton.new()
	for item in items:
		option.add_item(String(item))
	parent.add_child(option)
	return option


## 添加 Label 到 modal_body
static func add_label(text: String, modal_body: VBoxContainer) -> Label:
	var label = Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.text = text
	modal_body.add_child(label)
	return label


## 添加 Label 到指定父节点
static func add_label_to(parent: Control, text: String) -> Label:
	var label = Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.text = text
	parent.add_child(label)
	return label


## 添加 LineEdit 到父节点
static func add_line_edit(parent: Control, label_text: String, default_text: String) -> LineEdit:
	var label = Label.new()
	label.text = label_text
	parent.add_child(label)
	var input = LineEdit.new()
	input.text = default_text
	parent.add_child(input)
	return input


## 添加近期记录文本
static func add_recent_records(title: String, records: Array, modal_body: VBoxContainer) -> void:
	if not (records is Array) or records.is_empty():
		return
	var text = "%s：\n" % String(title)
	var start = max(0, records.size() - 5)
	for i in range(start, records.size()):
		var record = records[i]
		var line = ""
		if record is Dictionary:
			if record.has("text"):
				line = String(record.get("text", ""))
			elif record.has("summary"):
				line = String(record.get("summary", ""))
			else:
				var bits = []
				for k in record.keys():
					bits.append("%s=%s" % [String(k), str(record[k])])
				line = ", ".join(bits)
		else:
			line = str(record)
		text += "- %s\n" % line
	add_label(text.strip_edges(), modal_body)


## 添加预览矩形
static func add_preview_rect(parent: Control, pos: Vector2, size: Vector2, color: Color, text: String = "") -> void:
	var rect = ColorRect.new()
	rect.color = color
	rect.position = pos
	rect.size = size
	parent.add_child(rect)
	if text != "":
		var label = Label.new()
		label.text = text
		label.position = pos + Vector2(2, 2)
		parent.add_child(label)


## 清除子节点
static func clear_children(node: Control) -> void:
	for child in node.get_children():
		child.queue_free()


## 设置按钮启用/禁用状态
static func set_button_enabled(button: Control, enabled: bool, tooltip_text: String = "") -> void:
	if button == null:
		return
	button.disabled = not enabled
	if not enabled:
		button.tooltip_text = tooltip_text
		button.modulate = Color(0.55, 0.55, 0.55, 0.75)


## 添加物品图标到父节点
static func add_item_icon(parent: Control, item: Dictionary) -> void:
	var icon = TextureRect.new()
	var image_path = String(item.get("image", ""))
	if image_path != "" and ResourceLoader.exists(image_path):
		var tex = load(image_path)
		if tex != null:
			icon.texture = tex
	icon.custom_minimum_size = Vector2(32, 32)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_SCALE
	parent.add_child(icon)


## 创建 StyleBoxFlat（委托到 UiThemeFactory）
static func stylebox(bg_color: Color, border_color: Color, border_width: int, radius: int) -> StyleBoxFlat:
	return UiThemeFactory.stylebox(bg_color, border_color, border_width, radius, 8)


## 十六进制颜色解析
static func color_from_hex(hex) -> Color:
	var text = String(hex)
	if text.begins_with("#") and text.length() >= 7:
		return Color.html(text)
	return Color(0.8, 0.65, 0.48, 1.0)


## 去除末尾斜杠
static func trim_trailing_slash(text: String) -> String:
	var value = text
	while value.ends_with("/"):
		value = value.substr(0, value.length() - 1)
	return value
