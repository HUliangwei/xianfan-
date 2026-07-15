extends UiPage
class_name GameEnvironmentPage

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const GameParamService = preload("res://scripts/foundation/core_features/environment/game_param_service.gd")

var _list_container: VBoxContainer = null
var _status_label: Label = null


func _ready() -> void:
	page_id = &"game_environment_page"
	visible = false
	_build_layout()


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	visible = true
	refresh()
	_play_ui_sound("ui_open_panel")


func on_hide() -> void:
	visible = false


func refresh() -> void:
	if _list_container == null:
		return
	_clear(_list_container)
	var params: Dictionary = GameParamService.get_all_params()
	if params.is_empty():
		_status_label.text = "尚未读取到游戏环境参数。"
		return
	_status_label.text = "共 %d 个参数。可编辑参数会保存到用户覆盖文件，不会改动默认参数。" % params.size()
	var grouped: Dictionary = _group_params(params)
	var systems: Array = grouped.keys()
	systems.sort()
	for system_id in systems:
		_add_section(str(system_id), grouped[system_id])


func _build_layout() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0.035, 0.027, 0.021, 0.88)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var frame := PanelContainer.new()
	frame.name = "Frame"
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = 56.0
	frame.offset_top = 36.0
	frame.offset_right = -56.0
	frame.offset_bottom = -36.0
	frame.add_theme_stylebox_override("panel", _make_panel_style())
	add_child(frame)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 18)
	frame.add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	margin.add_child(layout)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	layout.add_child(header)

	var title_label := Label.new()
	title_label.name = "TitleLabel"
	title_label.text = "游戏环境参数"
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.add_theme_font_size_override("font_size", 28)
	title_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	header.add_child(title_label)

	var reset_all := Button.new()
	reset_all.text = "恢复全部默认"
	reset_all.focus_mode = Control.FOCUS_ALL
	reset_all.pressed.connect(_on_reset_all_pressed)
	header.add_child(reset_all)

	var close_button := Button.new()
	close_button.text = "关闭"
	close_button.focus_mode = Control.FOCUS_ALL
	close_button.pressed.connect(func(): _play_ui_sound("ui_back"); close_requested.emit())
	header.add_child(close_button)

	_status_label = Label.new()
	_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label.add_theme_color_override("font_color", Color("c8b896"))
	layout.add_child(_status_label)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	layout.add_child(scroll)

	_list_container = VBoxContainer.new()
	_list_container.name = "ParamList"
	_list_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_container.add_theme_constant_override("separation", 8)
	scroll.add_child(_list_container)


func _group_params(params: Dictionary) -> Dictionary:
	var grouped: Dictionary = {}
	for key in params:
		var item: Dictionary = params[key]
		var schema: Dictionary = item.get("schema", {})
		if not bool(schema.get("visible_in_environment_page", true)):
			continue
		var system_id := str(schema.get("system_id", "unknown"))
		if not grouped.has(system_id):
			grouped[system_id] = []
		grouped[system_id].append({
			"key": str(key),
			"item": item,
		})
	for system_id in grouped:
		grouped[system_id].sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return str(a["key"]) < str(b["key"])
		)
	return grouped


func _add_section(system_id: String, rows: Array) -> void:
	var section_label := Label.new()
	section_label.text = _system_name(system_id)
	section_label.add_theme_font_size_override("font_size", 18)
	section_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	_list_container.add_child(section_label)
	for row in rows:
		_add_param_row(str(row["key"]), row["item"])


func _add_param_row(key: String, item: Dictionary) -> void:
	var schema: Dictionary = item.get("schema", {})
	var row := PanelContainer.new()
	row.add_theme_stylebox_override("panel", _make_row_style())
	_list_container.add_child(row)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 12)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_right", 12)
	margin.add_theme_constant_override("margin_bottom", 8)
	row.add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 6)
	margin.add_child(layout)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	layout.add_child(top)

	var name_label := Label.new()
	name_label.text = str(schema.get("name", key))
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.add_theme_color_override("font_color", Color("ead3a0"))
	top.add_child(name_label)

	var state_label := Label.new()
	state_label.text = "已修改" if bool(item.get("is_overridden", false)) else "默认"
	state_label.add_theme_color_override("font_color", Color("8fd17f") if bool(item.get("is_overridden", false)) else Color("8f8676"))
	top.add_child(state_label)

	var detail := Label.new()
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_theme_font_size_override("font_size", 12)
	detail.add_theme_color_override("font_color", Color("c8b896"))
	detail.text = "%s\n当前值：%s    默认值：%s    %s\n%s" % [
		key,
		str(item.get("current_value", "")),
		str(item.get("default_value", "")),
		"可编辑" if bool(schema.get("editable", false)) else "只读",
		str(schema.get("description", "")),
	]
	layout.add_child(detail)

	if bool(schema.get("editable", false)):
		var editor := HBoxContainer.new()
		editor.add_theme_constant_override("separation", 8)
		layout.add_child(editor)
		var input := LineEdit.new()
		input.text = str(item.get("current_value", ""))
		input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		input.focus_mode = Control.FOCUS_ALL
		editor.add_child(input)
		var apply_button := Button.new()
		apply_button.text = "应用"
		apply_button.focus_mode = Control.FOCUS_ALL
		apply_button.pressed.connect(func(): _on_apply_param(key, input.text))
		editor.add_child(apply_button)
		var reset_button := Button.new()
		reset_button.text = "重置"
		reset_button.focus_mode = Control.FOCUS_ALL
		reset_button.pressed.connect(func(): _on_reset_param(key))
		editor.add_child(reset_button)


func _on_apply_param(key: String, text_value: String) -> void:
	GameParamService.set_override(key, text_value)
	_play_ui_sound("market_slider_tick")
	refresh()


func _on_reset_param(key: String) -> void:
	GameParamService.reset_override(key)
	_play_ui_sound("ui_back")
	refresh()


func _on_reset_all_pressed() -> void:
	GameParamService.reset_all_overrides()
	_play_ui_sound("ui_back")
	refresh()


func _make_panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.086, 0.059, 0.96)
	style.border_color = Color(0.608, 0.427, 0.208, 1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	return style


func _make_row_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.208, 0.133, 0.086, 0.62)
	style.border_color = Color(0.463, 0.314, 0.169, 0.5)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	return style


func _system_name(system_id: String) -> String:
	match system_id:
		"world":
			return "世界参数"
		"economy":
			return "经济参数"
		"military":
			return "军事参数"
		"character":
			return "角色参数"
		"cultivation":
			return "修仙参数"
		_:
			return system_id


func _clear(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()


func _play_ui_sound(action_name: String) -> void:
	if Engine.has_singleton("AudioManager") or has_node("/root/AudioManager"):
		AudioManager.play(action_name)
