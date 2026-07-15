extends UiPage
class_name ChroniclePage

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")

@onready var title_label: Label = %TitleLabel
@onready var close_button: Button = %CloseButton
@onready var content_label: Label = %ContentLabel
@onready var dim: ColorRect = %Dim


func _ready() -> void:
	page_id = &"chronicle"
	visible = false
	_apply_page_style()
	close_button.pressed.connect(func(): _play_ui_sound("ui_back"); close_requested.emit())


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	visible = true
	refresh()
	_play_ui_sound("ui_open_panel")


func on_hide() -> void:
	visible = false


func refresh() -> void:
	if not is_node_ready():
		return
	title_label.text = "史记"
	content_label.text = "史记\n\n当前暂无记录。\n后续史记系统会在这里显示历史事件、人物传记、势力变迁等重要记录。"


func _apply_page_style() -> void:
	if title_label != null:
		title_label.add_theme_font_size_override("font_size", 28)
		title_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	if close_button != null:
		close_button.add_theme_font_size_override("font_size", 14)
	if content_label != null:
		content_label.add_theme_color_override("font_color", Color("c8b896"))


func _play_ui_sound(action_name: String) -> void:
	if Engine.has_singleton("AudioManager") or has_node("/root/AudioManager"):
		AudioManager.play(action_name)
