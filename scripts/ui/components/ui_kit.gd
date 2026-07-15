extends RefCounted
class_name UiKit

const Resolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const Icons = preload("res://scripts/ui/art/ui_icon_registry.gd")

# ============================================================
# 基础组件
# ============================================================

static func make_button(text: String, callback := Callable(), kind := "primary") -> Button:
	var button = Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.custom_minimum_size = Vector2(72, 36)
	button.set_meta("ui_kind", kind)
	var icon_path = Icons.path_for_label(text)
	if icon_path != "":
		button.icon = Resolver.load_texture(icon_path, "ui")
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", 24)
	if callback.is_valid():
		button.pressed.connect(callback)
	return button

static func make_stat_segment(text: String, tooltip: String) -> HBoxContainer:
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	row.tooltip_text = tooltip
	row.mouse_filter = Control.MOUSE_FILTER_STOP
	var icon_path = Icons.path_for_label(text)
	if icon_path != "":
		var icon = TextureRect.new()
		icon.custom_minimum_size = Vector2(20, 20)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture = Resolver.load_texture(icon_path, "ui")
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(icon)
	var label = Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(label)
	return row

# ============================================================
# 条目行组件 — 统一所有 HBoxContainer + Label + Button 模式
# ============================================================
#
# 使用方式：
#   var row = UiKit.make_action_row("产业名｜收入%d" % income, [btn_text, btn_callback])
#   parent.add_child(row)
#
# 参数说明：
#   text          : 主标签文本（Label, SIZE_EXPAND_FILL）
#   buttons       : 按钮数组，每个元素为 [text, callback] 或 [text, callback, kind]
#   prefix_node   : 可选前缀节点（TextureRect / Control 等），如物品图标、NPC肖像
#   suffix_node   : 可选后缀节点（Label / SpinBox / HSlider 等）
#   row_name      : 行的 name 属性（用于搜索过滤等场景）
#   autowrap      : 主标签是否自动换行（默认 true）
#   separation    : 子元素间距（默认 6）
#   alignment     : 行对齐方式（默认 ALIGNMENT_BEGIN）
#   font_size     : 主标签字号覆盖（0 = 使用默认）
#   font_color    : 主标签颜色覆盖（null = 使用默认）
#
static func make_action_row(
	text: String,
	buttons: Array = [],
	prefix_node: Control = null,
	suffix_node: Control = null,
	row_name: String = "",
	autowrap: bool = true,
	separation: int = 6,
	alignment: int = 0,
	font_size: int = 0,
	font_color: Color = Color()
) -> HBoxContainer:
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", separation)
	row.alignment = alignment
	if row_name != "":
		row.name = row_name

	# 前缀节点（图标/肖像等）
	if prefix_node != null:
		row.add_child(prefix_node)

	# 主标签
	var label = Label.new()
	label.text = text
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if autowrap:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if font_size > 0:
		label.add_theme_font_size_override("font_size", font_size)
	if font_color != Color():
		label.add_theme_color_override("font_color", font_color)
	row.add_child(label)

	# 后缀节点（滑块/输入框/预览标签等）
	if suffix_node != null:
		row.add_child(suffix_node)

	# 按钮
	for btn_data in buttons:
		if btn_data is Array and btn_data.size() >= 2:
			var btn_text = String(btn_data[0])
			var btn_callback: Callable = btn_data[1] if btn_data[1] is Callable else Callable()
			var btn_kind: String = String(btn_data[2]) if btn_data.size() >= 3 else "primary"
			var button = make_button(btn_text, btn_callback, btn_kind)
			row.add_child(button)

	return row

# 便捷方法：创建分组标题行（无按钮，金色文字）
static func make_section_header(text: String, font_size: int = 15) -> HBoxContainer:
	return make_action_row(
		"━━ %s ━━" % text,
		[],
		null, null, "",
		false, 6,
		BoxContainer.ALIGNMENT_BEGIN,
		font_size,
		Color(0.85, 0.72, 0.42, 1.0)
	)

# 便捷方法：创建操作按钮行（右对齐，无主标签）
static func make_button_row(buttons: Array, separation: int = 6) -> HBoxContainer:
	return make_action_row(
		"",
		buttons,
		null, null, "",
		false, separation,
		BoxContainer.ALIGNMENT_END
	)
