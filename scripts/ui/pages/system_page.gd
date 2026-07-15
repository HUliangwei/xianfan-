extends UiPage
class_name SystemPage

signal pause_state_changed(is_paused: bool)

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")

@onready var title_label: Label = %TitleLabel
@onready var status_label: Label = %StatusLabel
@onready var divider: HSeparator = %Divider
@onready var button_container: VBoxContainer = %ButtonContainer
@onready var close_button: Button = %CloseButton
@onready var version_label: Label = %VersionLabel
@onready var dim: ColorRect = %Dim
@onready var save_input: LineEdit = %SaveInput
@onready var save_button: Button = %SaveButton
@onready var path_input: LineEdit = %PathInput
@onready var path_save_button: Button = %PathSaveButton
@onready var load_list: VBoxContainer = %LoadList
@onready var load_scroll: ScrollContainer = %LoadScroll
@onready var empty_load: Label = %EmptyLoad

var _was_paused_before_open = false
var _pause_restored = false


func _ready() -> void:
	visible = false
	_ensure_environment_button()
	_apply_page_style()
	close_button.pressed.connect(func(): _play_sound_for_text("关闭"); close_requested.emit())
	_connect_buttons()
	save_button.pressed.connect(_on_save)
	save_input.text_submitted.connect(func(_text): _on_save())
	path_save_button.pressed.connect(_on_path_save)
	path_input.text_submitted.connect(func(_text): _on_path_save())


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	_handle_pause()
	visible = true
	refresh()
	_play_ui_sound("ui_open_panel")


func on_hide() -> void:
	visible = false
	_restore_pause()


func refresh() -> void:
	if not is_node_ready():
		return
	title_label.text = "系统"
	version_label.text = "仙凡三国 v%d.%d" % [World.state.version, 0]
	_update_status()
	_update_default_save_name()
	_refresh_load_list()


func _apply_page_style() -> void:
	if title_label != null:
		title_label.add_theme_font_size_override("font_size", 28)
		title_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	if status_label != null:
		status_label.add_theme_color_override("font_color", Color("c8b896"))
	if version_label != null:
		version_label.add_theme_color_override("font_color", Tokens.COLOR_DISABLED)
	if close_button != null:
		close_button.add_theme_font_size_override("font_size", 14)
	var buttons = [
		"NewGameButton", "DebugButton", "SettingsButton", "EnvironmentButton", "FeatureAuditButton"
	]
	for btn_name in buttons:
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
		"新游戏":
			return "res://assets/ui/icons/system.png"
		"设置":
			return "res://assets/ui/icons/system.png"
		"游戏环境参数":
			return "res://assets/ui/icons/system.png"
		"开发者调试器":
			return "res://assets/ui/icons/intel.png"
		"检查功能登记":
			return "res://assets/ui/icons/intel.png"
		_:
			return ""


func _handle_pause() -> void:
	if World.has_world():
		_was_paused_before_open = World.is_paused()
		World.set_paused(true)
		_pause_restored = false
		pause_state_changed.emit(true)


func _restore_pause() -> void:
	if _pause_restored:
		return
	if World.has_world():
		World.set_paused(_was_paused_before_open)
		_pause_restored = true
		pause_state_changed.emit(_was_paused_before_open)


func _update_status() -> void:
	if not World.has_world():
		status_label.text = "尚未开始游戏"
		return
	var player_name: String = World.get_player_name()
	var location = World.get_current_location()
	var date_str: String = World.get_display_date()
	status_label.text = "玩家：%s　地点：%s　时间：%s｜游戏已暂停" % [
		player_name,
		String(location.get("name", "旅途")),
		date_str
	]


func _update_default_save_name() -> void:
	if save_input != null and save_input.text.is_empty():
		if World.has_world():
			save_input.text = "存档_%d年%d月%d日" % [
				World.state.current_year,
				World.state.current_month,
				World.state.current_day
			]
		else:
			save_input.text = "存档_新游戏"
	if path_input != null and path_input.text.is_empty():
		path_input.text = "D:\\Desktop\\TRAE\\xianfan-sanguo\\godot\\project\\saves"


func _refresh_load_list() -> void:
	_clear(load_list)
	var saves: Array = SaveManager.list_saves()
	if saves.is_empty():
		empty_load.visible = true
		return
	empty_load.visible = false
	for save_info in saves:
		var row = _create_load_row(save_info)
		load_list.add_child(row)


func _create_load_row(save_info: Dictionary) -> PanelContainer:
	var row = PanelContainer.new()
	row.custom_minimum_size = Vector2(0, 52)
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	row.add_child(margin)
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	margin.add_child(hbox)
	var label = Label.new()
	label.text = String(save_info.get("display_name", "未知存档"))
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hbox.add_child(label)
	var slot_id: String = String(save_info.get("slot_id", ""))
	var load_btn = Button.new()
	load_btn.text = "加载"
	load_btn.custom_minimum_size = Vector2(72, 36)
	load_btn.pressed.connect(func(): _on_load_save(slot_id))
	hbox.add_child(load_btn)
	var delete_btn = Button.new()
	delete_btn.text = "删除"
	delete_btn.custom_minimum_size = Vector2(72, 36)
	delete_btn.pressed.connect(func(): _on_delete_save(slot_id))
	hbox.add_child(delete_btn)
	return row


func _connect_buttons() -> void:
	_connect_button("NewGameButton", _on_new_game)
	_connect_button("QuitButton", _on_quit)
	_connect_button("SettingsButton", _on_settings)
	_connect_button("DebugButton", _on_debugger)
	_connect_button("EnvironmentButton", _on_environment)
	_connect_button("FeatureAuditButton", _on_feature_audit)


func _connect_button(node_name: String, callback: Callable) -> void:
	var button = find_child(node_name, true, false) as Button
	if button != null:
		button.pressed.connect(func(): _play_sound_for_text(button.text); callback.call())


func _on_new_game() -> void:
	action_requested.emit(&"new_game", {})


func _on_quit() -> void:
	_play_ui_sound("ui_back")
	Game.quit_game()


func _on_save() -> void:
	var slot_name: String = save_input.text.strip_edges()
	if slot_name == "":
		_play_ui_sound("ui_error")
		return
	var success: bool = Game.save_current_game(slot_name)
	if success:
		_play_ui_sound("ui_confirm_trade")
		refresh()
	else:
		_play_ui_sound("ui_error")


func _on_path_save() -> void:
	var slot_name: String = path_input.text.strip_edges()
	if slot_name == "":
		_play_ui_sound("ui_error")
		return
	var success: bool = Game.save_current_game(slot_name)
	if success:
		_play_ui_sound("ui_confirm_trade")
		refresh()
	else:
		_play_ui_sound("ui_error")


func _on_load_save(slot_id: String) -> void:
	Game.load_saved_game(slot_id)
	_play_ui_sound("ui_confirm_trade")
	close_requested.emit()


func _on_delete_save(slot_id: String) -> void:
	SaveManager.delete_save(slot_id)
	_play_ui_sound("ui_back")
	refresh()


func _on_settings() -> void:
	action_requested.emit(&"system.settings", {})


func _on_debugger() -> void:
	action_requested.emit(&"system.developer", {})


func _on_environment() -> void:
	action_requested.emit(&"system.environment", {})


func _on_feature_audit() -> void:
	action_requested.emit(&"system.feature_audit", {})


func _ensure_environment_button() -> void:
	if button_container == null or find_child("EnvironmentButton", true, false) != null:
		return
	var row := HBoxContainer.new()
	row.name = "EnvironmentRow"
	row.add_theme_constant_override("separation", 8)
	button_container.add_child(row)
	var button := Button.new()
	button.name = "EnvironmentButton"
	button.text = "游戏环境参数"
	button.custom_minimum_size = Vector2(0, 42)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.focus_mode = Control.FOCUS_ALL
	row.add_child(button)
	var audit_button := Button.new()
	audit_button.name = "FeatureAuditButton"
	audit_button.text = "检查功能登记"
	audit_button.custom_minimum_size = Vector2(0, 42)
	audit_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	audit_button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	audit_button.focus_mode = Control.FOCUS_ALL
	row.add_child(audit_button)


func _play_sound_for_text(text: String) -> void:
	var label = text
	if label.contains("保存") or label.contains("开始") or label.contains("加载"):
		_play_ui_sound("ui_confirm_trade")
	elif label.contains("返回") or label.contains("关闭") or label.contains("取消"):
		_play_ui_sound("ui_back")
	elif label.contains("设置") or label.contains("调试"):
		_play_ui_sound("ui_open_panel")
	else:
		_play_ui_click()


func _play_ui_sound(action_name: String) -> void:
	if Engine.has_singleton("AudioManager") or has_node("/root/AudioManager"):
		AudioManager.play(action_name)


func _play_ui_click() -> void:
	_play_ui_sound("ui_click")


func _clear(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()
