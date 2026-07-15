extends UiPage
class_name VillageOutskirtsPage

const OutskirtsBoardService = preload("res://scripts/location/outskirts_board_service.gd")

var _location_id: String = ""
var _run: Dictionary = {}


func _ready() -> void:
	page_id = &"village_outskirts"
	cache_policy = CachePolicy.NO_CACHE


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	set_meta("context", _context)
	_location_id = String(context.get("location_id", ""))
	_run = OutskirtsBoardService.create_run(_location_id)
	visible = true
	refresh()


func on_hide() -> void:
	visible = false
	remove_meta("context")


func refresh() -> void:
	_clear_children(self)
	var root: HBoxContainer = HBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 12)
	add_child(root)
	root.add_child(_board_panel())
	root.add_child(_side_panel())


func _board_panel() -> Control:
	var panel: PanelContainer = _make_panel()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var grid: GridContainer = GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	panel.add_child(grid)
	var tiles: Array = _run.get("tiles", [])
	var position: int = int(_run.get("position", 0))
	for i in range(tiles.size()):
		var tile: PanelContainer = _make_panel()
		tile.custom_minimum_size = Vector2(120, 88)
		var marker: String = ""
		if i == position:
			marker = "当前位置：你\n"
		var label: Label = _make_label("%s%s" % [marker, String(tiles[i])], 15, Color("c8b896"))
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tile.add_child(label)
		grid.add_child(tile)
	return panel


func _side_panel() -> Control:
	var panel: PanelContainer = _make_panel()
	panel.custom_minimum_size = Vector2(320, 0)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(_make_label("村庄郊外", 20, Color(0.9, 0.76, 0.48, 1)))
	box.add_child(_make_label("当前点数：%d" % int(_run.get("dice", 0)), 14, Color("c8b896")))
	var roll_btn: Button = Button.new()
	roll_btn.text = "投骰子"
	_style_button(roll_btn)
	roll_btn.pressed.connect(func():
		var steps: int = OutskirtsBoardService.roll_dice(_run)
		OutskirtsBoardService.move_player(_run, steps)
		refresh()
	)
	box.add_child(roll_btn)
	var back_btn: Button = Button.new()
	back_btn.text = "返回村口"
	_style_button(back_btn)
	back_btn.pressed.connect(_return_to_location_scene)
	box.add_child(back_btn)
	var log_label: Label = _make_label("事件日志", 16, Color(0.82, 0.604, 0.294, 1))
	box.add_child(log_label)
	var log: RichTextLabel = RichTextLabel.new()
	log.fit_content = true
	log.bbcode_enabled = false
	log.text = "\n".join(_run.get("log", []))
	log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(log)
	return panel


func _make_panel() -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.10, 0.075, 0.052, 0.94)
	style.border_color = Color(0.47, 0.35, 0.20, 0.8)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 12.0
	style.content_margin_top = 10.0
	style.content_margin_right = 12.0
	style.content_margin_bottom = 10.0
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _make_label(text: String, size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _return_to_location_scene() -> void:
	close_requested.emit()


func _style_button(btn: Button) -> void:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.208, 0.133, 0.086, 0.9)
	style.border_color = Color(0.463, 0.314, 0.169, 1)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 10.0
	style.content_margin_top = 6.0
	style.content_margin_right = 10.0
	style.content_margin_bottom = 6.0
	btn.add_theme_stylebox_override("normal", style)
	var hover: StyleBoxFlat = style.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.286, 0.188, 0.114, 0.95)
	hover.border_color = Color(0.82, 0.604, 0.294, 1)
	btn.add_theme_stylebox_override("hover", hover)


func _clear_children(node: Node) -> void:
	for child in node.get_children():
		child.queue_free()
