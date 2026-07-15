extends UiPage
class_name SettingsPage

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const AIConfigSystem = preload("res://scripts/foundation/core_features/api_settings/ai_config_system.gd")

@onready var title_label: Label = %TitleLabel
@onready var close_button: Button = %CloseButton
@onready var ui_volume_slider: HSlider = %UiVolumeSlider
@onready var sfx_volume_slider: HSlider = %SfxVolumeSlider
@onready var ui_volume_value: Label = %UiVolumeValue
@onready var sfx_volume_value: Label = %SfxVolumeValue
@onready var button_container: VBoxContainer = %ButtonContainer
@onready var dim: ColorRect = %Dim

var _ui_volume = 0.8
var _sfx_volume = 0.8
var _current_tab: String = ""

## 动态子面板容器
var _tab_panel: Control = null

## 缓存默认内容区域（VolumeSection + AdvancedSection + Spacer）
var _default_nodes: Array[Control] = []

## 提示词编辑器状态
var _prompt_key_options: Array = [
	{"key": "dialogue", "name": "NPC 对话提示词", "file": "dialogue/npc_dialogue_default.md"},
	{"key": "diplomacy", "name": "外交 AI 提示词", "file": "events/diplomacy.md"},
	{"key": "industry", "name": "产业蓝图 AI 提示词", "file": "events/industry_blueprint.md"},
	{"key": "internal_affairs", "name": "内政 AI 提示词", "file": "events/internal_affairs.md"},
	{"key": "raw_material", "name": "原材料探索 AI 提示词", "file": "events/raw_material_exploration.md"},
]
var _current_prompt_key: String = "dialogue"
var _prompt_text_edit: TextEdit = null
var _prompt_status_label: Label = null


func _ready() -> void:
	visible = false
	_cache_default_content()
	_build_tab_panel()
	_apply_page_style()
	_connect_sliders()
	_connect_buttons()
	close_button.pressed.connect(func(): _play_ui_sound("ui_back"); close_requested.emit())


func _cache_default_content() -> void:
	_default_nodes.clear()
	var layout = find_child("Layout", true, false)
	if layout == null:
		return
	# 收集 Divider 之后的子节点作为默认内容
	var found_divider := false
	for child in layout.get_children():
		if not child is Control:
			continue
		if child.name == "Divider":
			found_divider = true
			continue
		if found_divider:
			_default_nodes.append(child as Control)


func _build_tab_panel() -> void:
	var layout = find_child("Layout", true, false)
	if layout == null:
		return
	_tab_panel = Control.new()
	_tab_panel.name = "TabPanel"
	_tab_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tab_panel.visible = false
	layout.add_child(_tab_panel)


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	_current_tab = str(context.get("tab", ""))
	visible = true
	_switch_tab()
	_play_ui_sound("ui_open_panel")


func on_hide() -> void:
	visible = false


func refresh() -> void:
	if not is_node_ready():
		return
	_switch_tab()


## 切换标签页显示
func _switch_tab() -> void:
	if _tab_panel == null:
		return
	_clear(_tab_panel)

	if _current_tab == "":
		_show_default_view()
	elif _current_tab == "dialogue":
		_show_ai_config_view("ai_dialogue", "专攻对话代入感的 AI 模型",
			"对话AI负责NPC对话的代入感回复。配置后可通过测试按钮验证连接。")
	elif _current_tab == "event":
		_show_ai_config_view("ai_event", "专攻事件判定的 AI 模型",
			"事件AI统一处理外交、内政、产业蓝图、原材料探索、历史事件等判定。")
	elif _current_tab == "prompts":
		_show_prompts_view()
	else:
		_show_default_view()

	_highlight_tab_buttons()


func _show_default_view() -> void:
	for node in _default_nodes:
		node.visible = true
	if _tab_panel != null:
		_tab_panel.visible = false
	title_label.text = "设置"
	_load_volume_settings()


func _show_ai_config_view(config_key: String, title: String, description: String) -> void:
	# 隐藏默认内容
	for node in _default_nodes:
		node.visible = false
	if _tab_panel != null:
		_tab_panel.visible = true

	title_label.text = "设置 - %s" % _get_tab_name(_current_tab)

	var state = World.state if World.has_world() else null
	var config: Dictionary = {}
	if state != null:
		config = state.flags.get(config_key, {})

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_tab_panel.add_child(scroll)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 12)
	scroll.add_child(vbox)

	# 说明
	var desc_label := Label.new()
	desc_label.text = description
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_label.add_theme_color_override("font_color", Color("c8b896"))
	vbox.add_child(desc_label)

	# 模型网站
	var site_row := _make_field_row("模型网站", "DeepSeek API 地址")
	var site_input := LineEdit.new()
	site_input.text = str(config.get("model_site", ""))
	site_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	site_input.placeholder_text = "https://api.deepseek.com"
	site_row.add_child(site_input)
	vbox.add_child(site_row)

	# API Key
	var key_row := _make_field_row("API Key", "认证密钥")
	var key_input := LineEdit.new()
	key_input.text = str(config.get("api_key", ""))
	key_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	key_input.placeholder_text = "sk-..."
	key_input.secret = true
	key_row.add_child(key_input)
	vbox.add_child(key_row)

	# 模型名称
	var model_row := _make_field_row("模型名称", "如 deepseek-chat")
	var model_input := LineEdit.new()
	model_input.text = str(config.get("model_name", ""))
	model_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	model_input.placeholder_text = "deepseek-chat"
	model_row.add_child(model_input)
	vbox.add_child(model_row)

	# 按钮行
	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	vbox.add_child(btn_row)

	var save_btn := Button.new()
	save_btn.text = "保存配置"
	save_btn.custom_minimum_size = Vector2(120, 38)
	_apply_small_button_style(save_btn)
	save_btn.pressed.connect(func():
		_save_ai_config(config_key, {
			"model_site": site_input.text.strip_edges(),
			"api_key": key_input.text.strip_edges(),
			"model_name": model_input.text.strip_edges(),
		})
	)
	btn_row.add_child(save_btn)

	var test_btn := Button.new()
	test_btn.text = "测试连接"
	test_btn.custom_minimum_size = Vector2(120, 38)
	_apply_small_button_style(test_btn)
	test_btn.pressed.connect(func():
		# 先临时保存再测试
		_save_ai_config(config_key, {
			"model_site": site_input.text.strip_edges(),
			"api_key": key_input.text.strip_edges(),
			"model_name": model_input.text.strip_edges(),
		})
		_test_connection(config_key, desc_label)
	)
	btn_row.add_child(test_btn)


func _show_prompts_view() -> void:
	for node in _default_nodes:
		node.visible = false
	if _tab_panel != null:
		_tab_panel.visible = true

	title_label.text = "设置 - %s" % _get_tab_name(_current_tab)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 12)
	_tab_panel.add_child(vbox)

	# 说明
	var desc_label := Label.new()
	desc_label.text = "可自定义各AI模块的提示词。留空则使用默认提示词。"
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_label.add_theme_color_override("font_color", Color("c8b896"))
	vbox.add_child(desc_label)

	# 提示词类型选择行
	var select_row := HBoxContainer.new()
	select_row.add_theme_constant_override("separation", 12)
	vbox.add_child(select_row)

	var select_label := Label.new()
	select_label.text = "提示词类型："
	select_label.custom_minimum_size = Vector2(100, 0)
	select_row.add_child(select_label)

	var option_btn := OptionButton.new()
	option_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for i in _prompt_key_options.size():
		var opt: Dictionary = _prompt_key_options[i]
		option_btn.add_item(opt.get("name", str(opt.get("key", ""))))
		if str(opt.get("key", "")) == _current_prompt_key:
			option_btn.selected = i
	option_btn.item_selected.connect(func(idx: int):
		# 保存当前编辑的提示词
		_save_current_prompt()
		_current_prompt_key = str(_prompt_key_options[idx].get("key", ""))
		_load_prompt_content()
	)
	select_row.add_child(option_btn)

	var load_default_btn := Button.new()
	load_default_btn.text = "查看默认"
	load_default_btn.custom_minimum_size = Vector2(100, 38)
	_apply_small_button_style(load_default_btn)
	select_row.add_child(load_default_btn)

	# 状态标签
	_prompt_status_label = Label.new()
	_prompt_status_label.text = ""
	_prompt_status_label.add_theme_color_override("font_color", Color("c8b896"))
	vbox.add_child(_prompt_status_label)

	# 文本编辑区域
	_prompt_text_edit = TextEdit.new()
	_prompt_text_edit.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_prompt_text_edit.custom_minimum_size = Vector2(0, 200)
	_prompt_text_edit.placeholder_text = "在此输入自定义提示词（留空使用默认）..."
	_apply_text_edit_style(_prompt_text_edit)
	vbox.add_child(_prompt_text_edit)

	# 按钮行
	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	vbox.add_child(btn_row)

	var save_btn := Button.new()
	save_btn.text = "保存提示词"
	save_btn.custom_minimum_size = Vector2(120, 38)
	_apply_small_button_style(save_btn)
	save_btn.pressed.connect(func():
		_save_current_prompt()
		_prompt_status_label.text = "已保存自定义提示词：%s" % _get_prompt_display_name(_current_prompt_key)
		_prompt_status_label.add_theme_color_override("font_color", Color("8fd17f"))
	)
	btn_row.add_child(save_btn)

	var clear_btn := Button.new()
	clear_btn.text = "恢复默认"
	clear_btn.custom_minimum_size = Vector2(120, 38)
	_apply_small_button_style(clear_btn)
	clear_btn.pressed.connect(func():
		_clear_prompt(_current_prompt_key)
		_prompt_text_edit.text = ""
		_prompt_status_label.text = "已恢复默认提示词：%s" % _get_prompt_display_name(_current_prompt_key)
		_prompt_status_label.add_theme_color_override("font_color", Color("8f8676"))
	)
	btn_row.add_child(clear_btn)

	var load_default_btn2 := Button.new()
	load_default_btn2.text = "查看默认内容"
	load_default_btn2.custom_minimum_size = Vector2(140, 38)
	_apply_small_button_style(load_default_btn2)
	load_default_btn2.pressed.connect(func():
		var default_text := _read_default_prompt(_current_prompt_key)
		if default_text != "":
			_prompt_text_edit.text = default_text
			_prompt_status_label.text = "已加载默认提示词（只读预览，保存后即变为自定义）"
			_prompt_status_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
		else:
			_prompt_status_label.text = "该提示词没有默认模板文件。"
	)
	btn_row.add_child(load_default_btn2)

	# 首次加载提示词内容
	_load_prompt_content()

	# 移除上方多余的查看默认按钮（用下面的代替）
	load_default_btn.queue_free()


# ============================
# 提示词数据操作
# ============================

func _load_prompt_content() -> void:
	if _prompt_text_edit == null:
		return
	var state = World.state if World.has_world() else null
	if state == null:
		_prompt_text_edit.text = ""
		return
	var prompts = state.ai_prompts if "ai_prompts" in state else {}
	if prompts == null:
		prompts = {}
	var custom = str(prompts.get(_current_prompt_key, ""))
	_prompt_text_edit.text = custom
	if _prompt_status_label != null:
		if custom != "":
			_prompt_status_label.text = "已加载自定义提示词：%s" % _get_prompt_display_name(_current_prompt_key)
			_prompt_status_label.add_theme_color_override("font_color", Color("8fd17f"))
		else:
			_prompt_status_label.text = "当前使用默认提示词（编辑后保存即覆盖）"
			_prompt_status_label.add_theme_color_override("font_color", Color("8f8676"))


func _save_current_prompt() -> void:
	if _prompt_text_edit == null:
		return
	var state = World.state if World.has_world() else null
	if state == null:
		return
	if not "ai_prompts" in state or state.ai_prompts == null:
		state.ai_prompts = {}
	var text = _prompt_text_edit.text.strip_edges()
	if text != "":
		state.ai_prompts[_current_prompt_key] = text
	else:
		state.ai_prompts.erase(_current_prompt_key)


func _clear_prompt(prompt_key: String) -> void:
	var state = World.state if World.has_world() else null
	if state == null:
		return
	if "ai_prompts" in state and state.ai_prompts != null:
		state.ai_prompts.erase(prompt_key)


func _read_default_prompt(prompt_key: String) -> String:
	for opt in _prompt_key_options:
		if str(opt.get("key", "")) == prompt_key:
			var file_path = "res://data/ai_prompts/%s" % str(opt.get("file", ""))
			if FileAccess.file_exists(file_path):
				var file := FileAccess.open(file_path, FileAccess.READ)
				if file != null:
					var text = file.get_as_text()
					file.close()
					return text
	return ""


func _get_prompt_display_name(prompt_key: String) -> String:
	for opt in _prompt_key_options:
		if str(opt.get("key", "")) == prompt_key:
			return str(opt.get("name", prompt_key))
	return prompt_key


# ============================
# AI 配置操作
# ============================

func _save_ai_config(config_key: String, config: Dictionary) -> void:
	var state = World.state if World.has_world() else null
	AIConfigSystem.save_ai_config(state, config_key, config)


func _test_connection(config_key: String, status_label: Label) -> void:
	var state = World.state if World.has_world() else null
	var result: Dictionary = AIConfigSystem.test_ai_dialogue_connection(state)
	if result.get("ok", false):
		status_label.text = "连接测试：%s" % str(result.get("message", ""))
		status_label.add_theme_color_override("font_color", Color("8fd17f"))
	else:
		status_label.text = "连接测试失败：%s" % str(result.get("message", "未知错误"))
		status_label.add_theme_color_override("font_color", Color("9f4638"))


# ============================
# UI 辅助
# ============================

func _make_field_row(label_text: String, hint_text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)

	var label := Label.new()
	label.text = label_text
	label.custom_minimum_size = Vector2(100, 0)
	label.tooltip_text = hint_text
	label.add_theme_color_override("font_color", Color("ead3a0"))
	row.add_child(label)

	return row


func _apply_small_button_style(button: Button) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.208, 0.133, 0.086, 0.9)
	style.border_color = Color(0.463, 0.314, 0.169, 1)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 16.0
	style.content_margin_top = 8.0
	style.content_margin_right = 16.0
	style.content_margin_bottom = 8.0
	button.add_theme_stylebox_override("normal", style)

	var hover_style := StyleBoxFlat.new()
	hover_style.bg_color = Color(0.286, 0.188, 0.114, 0.95)
	hover_style.border_color = Color(0.82, 0.604, 0.294, 1)
	hover_style.set_border_width_all(1)
	hover_style.set_corner_radius_all(4)
	hover_style.content_margin_left = 16.0
	hover_style.content_margin_top = 8.0
	hover_style.content_margin_right = 16.0
	hover_style.content_margin_bottom = 8.0
	button.add_theme_stylebox_override("hover", hover_style)


func _apply_text_edit_style(text_edit: TextEdit) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.086, 0.059, 0.96)
	style.border_color = Color(0.463, 0.314, 0.169, 0.8)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 10.0
	style.content_margin_top = 8.0
	style.content_margin_right = 10.0
	style.content_margin_bottom = 8.0
	text_edit.add_theme_stylebox_override("normal", style)


# ============================
# 原有功能保持
# ============================

func _get_tab_name(tab: String) -> String:
	match tab:
		"dialogue":
			return "AI 对话"
		"event":
			return "AI 事件"
		"environment":
			return "环境参数"
		"prompts":
			return "AI 提示词"
		_:
			return ""


func _load_volume_settings() -> void:
	var ui_index = AudioServer.get_bus_index("UI")
	var sfx_index = AudioServer.get_bus_index("SFX")
	if ui_index >= 0:
		_ui_volume = db_to_linear(AudioServer.get_bus_volume_db(ui_index))
		ui_volume_slider.value = _ui_volume
	if sfx_index >= 0:
		_sfx_volume = db_to_linear(AudioServer.get_bus_volume_db(sfx_index))
		sfx_volume_slider.value = _sfx_volume
	_update_volume_labels()


func _apply_page_style() -> void:
	if title_label != null:
		title_label.add_theme_font_size_override("font_size", 28)
		title_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)

	if close_button != null:
		close_button.add_theme_font_size_override("font_size", 14)

	var menu_buttons = ["AiDialogueButton", "AiEventButton", "EnvSettingsButton", "AiPromptsButton"]
	for btn_name in menu_buttons:
		var button = find_child(btn_name, true, false) as Button
		if button != null:
			_apply_menu_button_style(button)


func _apply_menu_button_style(button: Button) -> void:
	button.add_theme_constant_override("icon_max_width", 28)
	var icon_path = _get_button_icon(button.text)
	if icon_path != "":
		var texture = load(icon_path)
		if texture is Texture2D:
			button.icon = texture as Texture2D
			button.expand_icon = true
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT


func _get_button_icon(text: String) -> String:
	match text:
		"专攻对话代入感的 AI 模型":
			return "res://assets/ui/icons/player.png"
		"专攻事件判定的 AI 模型":
			return "res://assets/ui/icons/intel.png"
		"游戏环境参数":
			return "res://assets/ui/icons/system.png"
		"AI 提示词修改":
			return "res://assets/ui/icons/quest.png"
		_:
			return ""


func _connect_sliders() -> void:
	if ui_volume_slider != null:
		ui_volume_slider.value_changed.connect(_on_ui_volume_changed)
		ui_volume_slider.drag_ended.connect(func(_changed): _play_ui_sound("market_slider_tick"))
	if sfx_volume_slider != null:
		sfx_volume_slider.value_changed.connect(_on_sfx_volume_changed)
		sfx_volume_slider.drag_ended.connect(func(_changed): _play_ui_sound("market_slider_tick"))


func _connect_buttons() -> void:
	_connect_action_button("AiDialogueButton", &"ai_dialogue_settings")
	_connect_action_button("AiEventButton", &"ai_event_settings")
	_connect_action_button("EnvSettingsButton", &"env_settings")
	_connect_action_button("AiPromptsButton", &"ai_prompts_settings")


func _connect_action_button(node_name: String, action: StringName) -> void:
	var button = find_child(node_name, true, false) as Button
	if button != null:
		button.pressed.connect(func(): _play_ui_sound("ui_open_panel"); action_requested.emit(action, {}))


func _on_ui_volume_changed(value: float) -> void:
	_ui_volume = value
	if has_node("/root/AudioManager"):
		AudioManager.set_bus_volume("UI", value)
	_update_volume_labels()


func _on_sfx_volume_changed(value: float) -> void:
	_sfx_volume = value
	if has_node("/root/AudioManager"):
		AudioManager.set_bus_volume("SFX", value)
	_update_volume_labels()


func _update_volume_labels() -> void:
	if ui_volume_value != null:
		ui_volume_value.text = "%d%%" % int(_ui_volume * 100)
	if sfx_volume_value != null:
		sfx_volume_value.text = "%d%%" % int(_sfx_volume * 100)


func _highlight_tab_buttons() -> void:
	var buttons = {
		"dialogue": "AiDialogueButton",
		"event": "AiEventButton",
		"environment": "EnvSettingsButton",
		"prompts": "AiPromptsButton",
	}
	for tab in buttons.keys():
		var btn = find_child(buttons[tab], true, false) as Button
		if btn == null:
			continue
		if tab == _current_tab:
			btn.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
			btn.modulate = Color(1.2, 1.2, 1.2)
		else:
			btn.remove_theme_color_override("font_color")
			btn.modulate = Color(1, 1, 1)


func _clear(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()


func _play_ui_sound(action_name: String) -> void:
	if Engine.has_singleton("AudioManager") or has_node("/root/AudioManager"):
		AudioManager.play(action_name)
