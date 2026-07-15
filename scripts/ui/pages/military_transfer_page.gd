extends UiPage
class_name MilitaryTransferPage

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const MilitaryRosterPanel = preload("res://scripts/ui/components/military_roster_panel.gd")
const TransferPanelResolver = preload("res://scripts/military/transfer/transfer_panel_resolver.gd")
const MilitaryTransferService = preload("res://scripts/military/transfer/military_transfer_service.gd")

@onready var title_label: Label = %TitleLabel
@onready var close_button: Button = %CloseButton
@onready var dim: ColorRect = %Dim
@onready var left_panel_container: VBoxContainer = %LeftPanel
@onready var detail_panel: VBoxContainer = %DetailPanel
@onready var right_panel_container: VBoxContainer = %RightPanel

var _left_panel: MilitaryRosterPanel = null
var _right_panel: MilitaryRosterPanel = null
var _allowed_panels: Array = []

## 当前选中
var _selected_type_id: String = ""
var _selected_count: int = 0
var _selected_from_panel: String = ""

## 中间详情内部节点
var _model_rect: TextureRect = null
var _equip_grid: GridContainer = null
var _detail_info_container: VBoxContainer = null
var _slider: HSlider = null
var _slider_value_label: Label = null
var _transfer_btn: Button = null
var _disband_btn: Button = null
var _detail_button: Button = null

const EQUIP_SLOT_NAMES := {"weapon": "武器", "armor": "防具", "mount": "坐骑", "accessory": "饰品"}


func _ready() -> void:
	page_id = &"military_transfer"
	visible = false
	_apply_page_style()
	close_button.pressed.connect(func(): _play_ui_sound("ui_back"); close_requested.emit())
	dim.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed:
			close_requested.emit()
	)


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	visible = true
	_allowed_panels = _context.get("allowed_panels", ["player_team", "location_garrison", "caravan_guard", "disband"])
	_build_panels()
	_play_ui_sound("ui_open_panel")


func on_hide() -> void:
	visible = false


func refresh() -> void:
	if not is_node_ready():
		return
	title_label.text = "士兵调整"
	if _left_panel != null:
		_left_panel.refresh()
	if _right_panel != null:
		_right_panel.refresh()
	_render_detail()


func _build_panels() -> void:
	# 清空
	for child in left_panel_container.get_children():
		child.queue_free()
	for child in detail_panel.get_children():
		child.queue_free()
	for child in right_panel_container.get_children():
		child.queue_free()

	var left_type: String = String(_context.get("left_type", "player_team"))
	var left_data: Dictionary = _context.get("left_data", {}) if _context.get("left_data") is Dictionary else {}
	var right_type: String = String(_context.get("right_type", "disband"))
	var right_data: Dictionary = _context.get("right_data", {}) if _context.get("right_data") is Dictionary else {}

	# 左栏
	_left_panel = MilitaryRosterPanel.new()
	_left_panel.setup(left_type, left_data, _allowed_panels)
	_left_panel.entry_selected.connect(func(tid, cnt, _pt): _on_entry_selected(tid, cnt, "left"))
	_left_panel.panel_type_changed.connect(_on_left_panel_changed)
	_left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_left_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_panel_container.add_child(_left_panel)

	# 右栏
	_right_panel = MilitaryRosterPanel.new()
	_right_panel.setup(right_type, right_data, _allowed_panels)
	_right_panel.entry_selected.connect(func(tid, cnt, _pt): _on_entry_selected(tid, cnt, "right"))
	_right_panel.panel_type_changed.connect(_on_right_panel_changed)
	_right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_right_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_panel_container.add_child(_right_panel)

	# 设置互为 sibling，切换时跳过对方当前类型
	_left_panel.sibling_panel = _right_panel
	_right_panel.sibling_panel = _left_panel

	# 中间详情区
	_build_detail_area()


func _build_detail_area() -> void:
	# 模型区
	var model_panel = PanelContainer.new()
	var model_style = StyleBoxFlat.new()
	model_style.bg_color = Color(0.13, 0.086, 0.059, 0.7)
	model_style.border_color = Color(0.463, 0.314, 0.169, 0.5)
	model_style.set_border_width_all(1)
	model_style.set_corner_radius_all(6)
	model_style.content_margin_left = 8.0
	model_style.content_margin_top = 8.0
	model_style.content_margin_right = 8.0
	model_style.content_margin_bottom = 8.0
	model_panel.add_theme_stylebox_override("panel", model_style)
	model_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	detail_panel.add_child(model_panel)

	var model_vbox = VBoxContainer.new()
	model_vbox.add_theme_constant_override("separation", 4)
	model_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	model_panel.add_child(model_vbox)

	_model_rect = TextureRect.new()
	_model_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_model_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_model_rect.custom_minimum_size = Vector2(120, 180)
	_model_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	model_vbox.add_child(_model_rect)

	# 装备栏
	var equip_label = Label.new()
	equip_label.text = "━━ 装备 ━━"
	equip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	equip_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	equip_label.add_theme_font_size_override("font_size", 13)
	detail_panel.add_child(equip_label)

	_equip_grid = GridContainer.new()
	_equip_grid.columns = 4
	_equip_grid.add_theme_constant_override("h_separation", 6)
	_equip_grid.add_theme_constant_override("v_separation", 6)
	detail_panel.add_child(_equip_grid)
	for slot_name in ["weapon", "armor", "mount", "accessory"]:
		var slot_label = Label.new()
		slot_label.text = String(EQUIP_SLOT_NAMES.get(slot_name, slot_name))
		slot_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		slot_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
		slot_label.add_theme_font_size_override("font_size", 11)
		_equip_grid.add_child(slot_label)

		var btn = Button.new()
		btn.custom_minimum_size = Vector2(48, 48)
		btn.flat = true
		btn.text = "空"
		btn.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4, 1))
		var slot_style = StyleBoxFlat.new()
		slot_style.bg_color = Color(0.208, 0.133, 0.086, 0.7)
		slot_style.border_color = Color(0.463, 0.314, 0.169, 0.6)
		slot_style.set_border_width_all(1)
		slot_style.set_corner_radius_all(4)
		btn.add_theme_stylebox_override("normal", slot_style)
		_equip_grid.add_child(btn)

	# 详情信息
	_detail_info_container = VBoxContainer.new()
	_detail_info_container.add_theme_constant_override("separation", 4)
	detail_panel.add_child(_detail_info_container)

	# 分隔
	var sep = HSeparator.new()
	detail_panel.add_child(sep)

	# 数量滑条
	var slider_row = HBoxContainer.new()
	slider_row.add_theme_constant_override("separation", 8)
	detail_panel.add_child(slider_row)

	var slider_label = Label.new()
	slider_label.text = "数量"
	slider_label.add_theme_color_override("font_color", Color("c8b896"))
	slider_label.add_theme_font_size_override("font_size", 13)
	slider_row.add_child(slider_label)

	_slider = HSlider.new()
	_slider.min_value = 1
	_slider.max_value = 1
	_slider.step = 1
	_slider.value = 1
	_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_slider.value_changed.connect(_on_slider_changed)
	slider_row.add_child(_slider)

	_slider_value_label = Label.new()
	_slider_value_label.text = "1"
	_slider_value_label.custom_minimum_size = Vector2(40, 0)
	_slider_value_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	_slider_value_label.add_theme_font_size_override("font_size", 14)
	slider_row.add_child(_slider_value_label)

	# 按钮行
	var btn_row = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	detail_panel.add_child(btn_row)

	_detail_button = _make_button("详情")
	_detail_button.pressed.connect(_on_detail)
	btn_row.add_child(_detail_button)

	_transfer_btn = _make_button("调至对面")
	_transfer_btn.pressed.connect(_on_transfer)
	btn_row.add_child(_transfer_btn)

	_disband_btn = _make_button("解散")
	_disband_btn.pressed.connect(_on_disband)
	btn_row.add_child(_disband_btn)

	_render_detail()


func _render_detail() -> void:
	if _detail_info_container != null:
		for child in _detail_info_container.get_children():
			child.queue_free()
	if _model_rect != null:
		_model_rect.texture = null

	if _selected_type_id == "" or _selected_count <= 0:
		if _detail_info_container != null:
			var hint = Label.new()
			hint.text = "点击任一士兵查看详情"
			hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
			hint.add_theme_font_size_override("font_size", 13)
			_detail_info_container.add_child(hint)
		if _transfer_btn != null:
			_transfer_btn.disabled = true
		if _disband_btn != null:
			_disband_btn.disabled = true
		return

	_transfer_btn.disabled = false
	_disband_btn.disabled = false

	var s_config: Dictionary = World.get_soldier_type(_selected_type_id)
	var s_name: String = String(s_config.get("name", _selected_type_id)) if not s_config.is_empty() else _selected_type_id

	# 兵种名
	var name_label = Label.new()
	name_label.text = s_name
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 16)
	name_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	_detail_info_container.add_child(name_label)

	# 来源
	var from_text: String = MilitaryTransferService.get_panel_title(World.state, _selected_from_panel, {})
	var from_label = Label.new()
	from_label.text = "来源：%s" % from_text
	from_label.add_theme_color_override("font_color", Color("c8b896"))
	from_label.add_theme_font_size_override("font_size", 13)
	_detail_info_container.add_child(from_label)

	# 数量
	var count_label = Label.new()
	count_label.text = "可用数量：%d" % _selected_count
	count_label.add_theme_color_override("font_color", Color("c8b896"))
	count_label.add_theme_font_size_override("font_size", 13)
	_detail_info_container.add_child(count_label)

	# 属性
	if not s_config.is_empty():
		for key in ["tier", "hp", "attack", "defense", "martial", "salary", "food"]:
			if s_config.has(key):
				var stat_label = Label.new()
				var stat_name: String = key
				match key:
					"tier": stat_name = "等级"
					"hp": stat_name = "生命"
					"attack": stat_name = "攻击"
					"defense": stat_name = "防御"
					"martial": stat_name = "武艺"
					"salary": stat_name = "薪水"
					"food": stat_name = "粮耗"
				stat_label.text = "%s: %s" % [stat_name, str(s_config[key])]
				stat_label.add_theme_color_override("font_color", Color("c8b896"))
				stat_label.add_theme_font_size_override("font_size", 13)
				_detail_info_container.add_child(stat_label)

	# 更新滑条
	if _slider != null:
		_slider.max_value = _selected_count
		_slider.value = min(int(_slider.value), _selected_count)
		_slider.step = 1


func _on_entry_selected(type_id: String, count: int, from_panel: String) -> void:
	_selected_type_id = type_id
	_selected_count = count
	_selected_from_panel = from_panel
	_render_detail()


func _on_slider_changed(v: float) -> void:
	if _slider_value_label != null:
		_slider_value_label.text = str(int(v))


func _on_detail() -> void:
	if _selected_type_id == "":
		return
	_play_ui_sound("ui_open_panel")


func _on_transfer() -> void:
	if _selected_type_id == "" or _selected_count <= 0:
		return
	var from_panel_obj: MilitaryRosterPanel = _left_panel
	var to_panel_obj: MilitaryRosterPanel = _right_panel
	if _selected_from_panel == "right":
		from_panel_obj = _right_panel
		to_panel_obj = _left_panel

	var count: int = int(_slider.value)
	if count <= 0:
		return

	var result = MilitaryTransferService.execute_transfer(
		World.state,
		from_panel_obj.panel_type, to_panel_obj.panel_type,
		from_panel_obj.panel_data, to_panel_obj.panel_data,
		_selected_type_id, count
	)

	if result.get("success", false):
		_play_ui_sound("ui_confirm_trade")
		EventBus.notice_requested.emit(String(result.get("message", "转移成功")))
		_selected_count = _selected_count - count
		if _selected_count <= 0:
			_selected_type_id = ""
			_selected_count = 0
			_selected_from_panel = ""
		refresh()
	else:
		_play_ui_sound("ui_error")
		EventBus.notice_requested.emit(String(result.get("message", "转移失败")))


func _on_disband() -> void:
	if _selected_type_id == "" or _selected_count <= 0:
		return
	var count: int = int(_slider.value)
	if count <= 0:
		return

	var from_panel_obj: MilitaryRosterPanel = _left_panel
	if _selected_from_panel == "right":
		from_panel_obj = _right_panel

	var result = MilitaryTransferService.execute_transfer(
		World.state,
		from_panel_obj.panel_type, "disband",
		from_panel_obj.panel_data, {},
		_selected_type_id, count
	)

	if result.get("success", false):
		_play_ui_sound("ui_back")
		EventBus.notice_requested.emit(String(result.get("message", "已解散")))
		_selected_count = _selected_count - count
		if _selected_count <= 0:
			_selected_type_id = ""
			_selected_count = 0
			_selected_from_panel = ""
		refresh()
	else:
		_play_ui_sound("ui_error")
		EventBus.notice_requested.emit(String(result.get("message", "解散失败")))


func _on_left_panel_changed(_new_type: String, _new_data: Dictionary) -> void:
	pass


func _on_right_panel_changed(_new_type: String, _new_data: Dictionary) -> void:
	pass


func _apply_page_style() -> void:
	if title_label != null:
		title_label.add_theme_font_size_override("font_size", 28)
		title_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	if close_button != null:
		close_button.add_theme_font_size_override("font_size", 14)
		_close_button_style(close_button)


func _close_button_style(btn: Button) -> void:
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


func _make_button(text: String) -> Button:
	var btn = Button.new()
	btn.text = text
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
	return btn


func _play_ui_sound(action_name: String) -> void:
	if Engine.has_singleton("AudioManager") or has_node("/root/AudioManager"):
		AudioManager.play(action_name)
