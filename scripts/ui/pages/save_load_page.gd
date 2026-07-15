extends UiPage
class_name SaveLoadPage

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")

@onready var title_label: Label = %TitleLabel
@onready var close_button: Button = %CloseButton
@onready var tab_container: TabBar = %TabBar
@onready var save_section: VBoxContainer = %SaveSection
@onready var load_section: VBoxContainer = %LoadSection
@onready var save_name_input: LineEdit = %SaveNameInput
@onready var save_button: Button = %SaveButton
@onready var save_list: VBoxContainer = %SaveList
@onready var load_list: VBoxContainer = %LoadList
@onready var empty_save: Label = %EmptySave
@onready var empty_load: Label = %EmptyLoad
@onready var dim: ColorRect = %Dim

var _current_tab = 0


func _ready() -> void:
	page_id = &"save_load"
	visible = false
	_apply_page_style()
	close_button.pressed.connect(func(): _play_ui_sound("ui_back"); close_requested.emit())
	tab_container.tab_changed.connect(_on_tab_changed)
	save_button.pressed.connect(_on_save)
	save_name_input.text_submitted.connect(func(_text): _on_save())


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	visible = true
	refresh()
	_play_ui_sound("ui_open_panel")
	
	# 如果有 tab 参数，切换到对应标签
	var tab: int = int(_context.get("tab", 0))
	if tab >= 0 and tab < tab_container.tab_count:
		tab_container.current_tab = tab


func on_hide() -> void:
	visible = false


func refresh() -> void:
	if not is_node_ready():
		return
	title_label.text = "存读档"
	_refresh_save_list()
	_refresh_load_list()


func _apply_page_style() -> void:
	if title_label != null:
		title_label.add_theme_font_size_override("font_size", 28)
		title_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	if close_button != null:
		close_button.add_theme_font_size_override("font_size", 14)


func _on_tab_changed(tab: int) -> void:
	_current_tab = tab
	save_section.visible = (tab == 0)
	load_section.visible = (tab == 1)
	_play_ui_sound("ui_click")


func _refresh_save_list() -> void:
	_clear(save_list)
	var saves: Array = SaveManager.list_saves()
	if saves.is_empty():
		empty_save.visible = true
		return
	empty_save.visible = false
	for save_info in saves:
		var row = _create_save_row(save_info, false)
		save_list.add_child(row)


func _refresh_load_list() -> void:
	_clear(load_list)
	var saves: Array = SaveManager.list_saves()
	if saves.is_empty():
		empty_load.visible = true
		return
	empty_load.visible = false
	for save_info in saves:
		var row = _create_save_row(save_info, true)
		load_list.add_child(row)


func _create_save_row(save_info: Dictionary, show_load: bool) -> PanelContainer:
	var row = PanelContainer.new()
	row.custom_minimum_size = Vector2(0, 56)
	
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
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
	
	if show_load:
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


func _on_save() -> void:
	var slot_name: String = save_name_input.text.strip_edges()
	if slot_name == "":
		_play_ui_sound("ui_error")
		return
	Game.save_current_game(slot_name)
	save_name_input.text = ""
	_play_ui_sound("ui_confirm_trade")
	refresh()


func _on_load_save(slot_id: String) -> void:
	Game.load_saved_game(slot_id)
	_play_ui_sound("ui_confirm_trade")
	close_requested.emit()


func _on_delete_save(slot_id: String) -> void:
	SaveManager.delete_save(slot_id)
	_play_ui_sound("ui_back")
	refresh()


func _clear(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()


func _play_ui_sound(action_name: String) -> void:
	if Engine.has_singleton("AudioManager") or has_node("/root/AudioManager"):
		AudioManager.play(action_name)
