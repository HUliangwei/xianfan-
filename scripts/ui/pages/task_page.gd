extends UiPage
class_name TaskPage

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")

@onready var title_label: Label = %TitleLabel
@onready var close_button: Button = %CloseButton
@onready var tab_container: TabBar = %TabBar
@onready var content_label: Label = %ContentLabel
@onready var dim: ColorRect = %Dim

var _current_tab = 0
var _tab_names = ["个人任务", "家族任务", "王国任务", "仙门任务"]


func _ready() -> void:
	page_id = &"task"
	visible = false
	_apply_page_style()
	close_button.pressed.connect(func(): _play_ui_sound("ui_back"); close_requested.emit())
	tab_container.tab_changed.connect(_on_tab_changed)


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	visible = true
	refresh()
	_play_ui_sound("ui_open_panel")
	
	var tab: int = int(_context.get("tab", 0))
	if tab >= 0 and tab < tab_container.tab_count:
		tab_container.current_tab = tab


func on_hide() -> void:
	visible = false


func refresh() -> void:
	if not is_node_ready():
		return
	title_label.text = "任务"
	_update_content()


func _apply_page_style() -> void:
	if title_label != null:
		title_label.add_theme_font_size_override("font_size", 28)
		title_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	if close_button != null:
		close_button.add_theme_font_size_override("font_size", 14)
	if content_label != null:
		content_label.add_theme_color_override("font_color", Color("c8b896"))


func _on_tab_changed(tab: int) -> void:
	_current_tab = tab
	_update_content()
	_play_ui_sound("ui_click")


func _update_content() -> void:
	if content_label == null:
		return
	var tab_name: String = _tab_names[_current_tab] if _current_tab < _tab_names.size() else "任务"
	content_label.text = "%s\n\n当前暂无正式任务。\n后续任务系统会在这里显示目标、发布者、期限、奖励和失败后果。" % tab_name


func _play_ui_sound(action_name: String) -> void:
	if Engine.has_singleton("AudioManager") or has_node("/root/AudioManager"):
		AudioManager.play(action_name)
