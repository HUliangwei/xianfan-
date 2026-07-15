extends PanelContainer
class_name ExpandableEntry

## 通用可展开条目组件。
## 点击 Header 区域展开/折叠 DetailPanel。
## DetailContent 内可放置任意子控件（文本、滑块、选项、子条目等）。
## 参考 TeamListItem 的设计模式。
## 支持嵌套：子条目（ExpandableEntry）的点击不会冒泡到父条目。

signal header_clicked(entry: ExpandableEntry)
signal expand_toggled(entry: ExpandableEntry, expanded: bool)

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")

var _expanded = false

var header: HBoxContainer
var expand_indicator: Label
var header_content: HBoxContainer
var detail_panel: VBoxContainer
var detail_content: VBoxContainer

# 悬停高亮样式
var _style_normal: StyleBoxFlat
var _style_hover: StyleBoxFlat


func _ready() -> void:
	_init_nodes()
	_apply_style()
	_build_hover_styles()
	gui_input.connect(_on_gui_input)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)


func _init_nodes() -> void:
	if header != null:
		return
	# 尝试从 .tscn 场景获取节点
	header = get_node_or_null("VBox/Header") as HBoxContainer
	if header != null:
		expand_indicator = get_node("VBox/Header/ExpandIndicator") as Label
		header_content = get_node("VBox/Header/HeaderContent") as HBoxContainer
		detail_panel = get_node("VBox/DetailPanel") as VBoxContainer
		detail_content = get_node("VBox/DetailPanel/DetailMargin/DetailContent") as VBoxContainer
		return
	# 动态构建节点结构（用于 .new() 创建）
	var vbox = VBoxContainer.new()
	vbox.name = "VBox"
	vbox.add_theme_constant_override("separation", 0)
	add_child(vbox)

	header = HBoxContainer.new()
	header.name = "Header"
	header.add_theme_constant_override("separation", 8)
	vbox.add_child(header)

	expand_indicator = Label.new()
	expand_indicator.name = "ExpandIndicator"
	expand_indicator.text = "▶"
	expand_indicator.custom_minimum_size = Vector2(20, 0)
	header.add_child(expand_indicator)

	header_content = HBoxContainer.new()
	header_content.name = "HeaderContent"
	header_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(header_content)

	detail_panel = VBoxContainer.new()
	detail_panel.name = "DetailPanel"
	detail_panel.visible = false
	vbox.add_child(detail_panel)

	var detail_margin = MarginContainer.new()
	detail_margin.name = "DetailMargin"
	detail_margin.add_theme_constant_override("margin_left", 28)
	detail_margin.add_theme_constant_override("margin_top", 4)
	detail_margin.add_theme_constant_override("margin_right", 4)
	detail_margin.add_theme_constant_override("margin_bottom", 4)
	detail_panel.add_child(detail_margin)

	detail_content = VBoxContainer.new()
	detail_content.name = "DetailContent"
	detail_content.add_theme_constant_override("separation", 4)
	detail_margin.add_child(detail_content)


## 设置 Header 内容。传入的控件会被添加到 HeaderContent 中。
func set_header(widgets: Array) -> void:
	_init_nodes()
	_clear(header_content)
	for w in widgets:
		header_content.add_child(w)


## 设置 Header 文本（便捷方法，创建一个 Label 放入 HeaderContent）。
func set_header_text(text: String, font_size: int = 14, color: Color = Color("c8b896")) -> void:
	_init_nodes()
	_clear(header_content)
	var label = Label.new()
	label.text = text
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	header_content.add_child(label)


## 向 DetailContent 添加子控件。
func add_detail(widget: Control) -> void:
	_init_nodes()
	detail_content.add_child(widget)


## 向 DetailContent 添加子条目（便捷方法，创建一个带样式的子行）。
func add_detail_row(text: String, font_size: int = 13, color: Color = Color("c8b896")) -> PanelContainer:
	_init_nodes()
	var row_panel = PanelContainer.new()
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.086, 0.059, 0.7)
	style.border_color = Color(0.463, 0.314, 0.169, 0.5)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 10.0
	style.content_margin_top = 4.0
	style.content_margin_right = 10.0
	style.content_margin_bottom = 4.0
	row_panel.add_theme_stylebox_override("panel", style)
	detail_content.add_child(row_panel)

	var label = Label.new()
	label.text = text
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	row_panel.add_child(label)
	return row_panel


## 向 DetailContent 添加带按钮的子条目。
func add_detail_row_with_button(text: String, button_text: String, callback: Callable, font_size: int = 13) -> PanelContainer:
	var row_panel = add_detail_row(text, font_size)
	# 将 Label 替换为 HBoxContainer 以容纳按钮
	var old_label = row_panel.get_child(0)
	row_panel.remove_child(old_label)
	old_label.queue_free()

	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	row_panel.add_child(hbox)

	var label = Label.new()
	label.text = text
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color("c8b896"))
	hbox.add_child(label)

	var btn = Button.new()
	btn.text = button_text
	_apply_btn_style(btn)
	btn.pressed.connect(callback)
	hbox.add_child(btn)

	return row_panel


## 手动展开/折叠
func set_expanded(value: bool) -> void:
	_init_nodes()
	_expanded = value
	detail_panel.visible = _expanded
	expand_indicator.text = "▼" if _expanded else "▶"


func is_expanded() -> bool:
	return _expanded


## 是否有展开内容
func has_detail() -> bool:
	_init_nodes()
	return detail_content.get_child_count() > 0


## 设置展开指示器可见性（如果没有子内容可隐藏）
func set_expandable(show: bool) -> void:
	_init_nodes()
	expand_indicator.visible = show


func _toggle_expand() -> void:
	_init_nodes()
	_expanded = not _expanded
	detail_panel.visible = _expanded
	expand_indicator.text = "▼" if _expanded else "▶"
	expand_toggled.emit(self, _expanded)


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		# 只在点击 Header 区域时触发展开/折叠
		# 如果点击的是 DetailPanel 内的子控件，不触发
		var pos = Vector2.ZERO
		if event is InputEventMouse:
			pos = Vector2(event.position.x, event.position.y)
		# 检查点击位置是否在 Header 范围内
		if header != null and _is_position_in_header(pos):
			_toggle_expand()
			header_clicked.emit(self)


func _is_position_in_header(pos: Vector2) -> bool:
	# 将 pos 转换为 header 的本地坐标
	var local_pos = header.get_global_rect()
	var entry_rect = get_global_rect()
	var relative_y = pos.y - (local_pos.position.y - entry_rect.position.y)
	if relative_y < 0:
		return false
	if relative_y > local_pos.size.y:
		return false
	return true


func _on_mouse_entered() -> void:
	if _style_hover != null:
		add_theme_stylebox_override("panel", _style_hover)


func _on_mouse_exited() -> void:
	if _style_normal != null:
		add_theme_stylebox_override("panel", _style_normal)


func _build_hover_styles() -> void:
	_style_normal = StyleBoxFlat.new()
	_style_normal.bg_color = Color(0.208, 0.133, 0.086, 0.6)
	_style_normal.border_color = Color(0.463, 0.314, 0.169, 0.5)
	_style_normal.set_border_width_all(1)
	_style_normal.set_corner_radius_all(4)
	_style_normal.content_margin_left = 12.0
	_style_normal.content_margin_top = 8.0
	_style_normal.content_margin_right = 12.0
	_style_normal.content_margin_bottom = 8.0

	_style_hover = StyleBoxFlat.new()
	_style_hover.bg_color = Color(0.286, 0.188, 0.114, 0.8)
	_style_hover.border_color = Color(0.608, 0.427, 0.208, 0.8)
	_style_hover.set_border_width_all(1)
	_style_hover.set_corner_radius_all(4)
	_style_hover.content_margin_left = 12.0
	_style_hover.content_margin_top = 8.0
	_style_hover.content_margin_right = 12.0
	_style_hover.content_margin_bottom = 8.0

	add_theme_stylebox_override("panel", _style_normal)


func _apply_style() -> void:
	_init_nodes()
	expand_indicator.add_theme_font_size_override("font_size", 12)
	expand_indicator.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)


func _apply_btn_style(btn: Button) -> void:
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


func _clear(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()
