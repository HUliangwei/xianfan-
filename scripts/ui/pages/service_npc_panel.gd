extends UiPage
class_name ServiceNpcPanel

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")

@onready var title_label: Label = %TitleLabel
@onready var close_button: Button = %CloseButton
@onready var content_container: VBoxContainer = %ContentContainer

var _service_type: String = ""
var _location_id: String = ""
var _display_name: String = ""
var _actions: Array = []

func _ready() -> void:
	visible = false
	if title_label != null:
		title_label.add_theme_font_size_override("font_size", 28)
		title_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	if close_button != null:
		close_button.pressed.connect(func(): close_requested.emit())

func on_show(context: Dictionary = {}) -> void:
	_service_type = String(context.get("service_type", ""))
	_location_id = String(context.get("location_id", ""))
	_display_name = String(context.get("display_name", "专属NPC"))
	_actions = context.get("actions", [])
	visible = true
	_refresh()

func on_hide() -> void:
	visible = false

func _refresh() -> void:
	if not is_node_ready():
		return
	_clear(content_container)
	title_label.text = _display_name

	var loc: Dictionary = World.get_location(_location_id)
	var loc_name: String = String(loc.get("name", _location_id))

	var desc = Label.new()
	desc.text = "%s%s向你问好，请问需要办理什么事务？" % [loc_name, _display_name]
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_color_override("font_color", Color("c8b896"))
	desc.add_theme_font_size_override("font_size", 14)
	content_container.add_child(desc)

	var sep = HSeparator.new()
	content_container.add_child(sep)

	for action in _actions:
		if not (action is Dictionary):
			continue
		var action_name: String = String(action.get("name", ""))
		var action_id: String = String(action.get("id", ""))
		if action_name == "" or action_id == "":
			continue
		var btn = Button.new()
		btn.text = action_name
		btn.custom_minimum_size = Vector2(0, 36)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var style_normal = StyleBoxFlat.new()
		style_normal.bg_color = Color(0.208, 0.133, 0.086, 0.9)
		style_normal.border_color = Color(0.463, 0.314, 0.169, 1)
		style_normal.set_border_width_all(1)
		style_normal.set_corner_radius_all(4)
		style_normal.content_margin_left = 10.0
		style_normal.content_margin_top = 4.0
		style_normal.content_margin_right = 10.0
		style_normal.content_margin_bottom = 4.0
		btn.add_theme_stylebox_override("normal", style_normal)
		var style_hover = StyleBoxFlat.new()
		style_hover.bg_color = Color(0.286, 0.188, 0.114, 0.95)
		style_hover.border_color = Color(0.82, 0.604, 0.294, 1)
		style_hover.set_border_width_all(1)
		style_hover.set_corner_radius_all(4)
		style_hover.content_margin_left = 10.0
		style_hover.content_margin_top = 4.0
		style_hover.content_margin_right = 10.0
		style_hover.content_margin_bottom = 4.0
		btn.add_theme_stylebox_override("hover", style_hover)
		btn.pressed.connect(func():
			_play_ui_sound("ui_click")
			_on_action(action_id)
		)
		content_container.add_child(btn)

	var spacer = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_container.add_child(spacer)

	var leave_btn = Button.new()
	leave_btn.text = "离开"
	leave_btn.custom_minimum_size = Vector2(0, 36)
	leave_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var leave_style = StyleBoxFlat.new()
	leave_style.bg_color = Color(0.13, 0.086, 0.059, 0.9)
	leave_style.border_color = Color(0.463, 0.314, 0.169, 1)
	leave_style.set_border_width_all(1)
	leave_style.set_corner_radius_all(4)
	leave_style.content_margin_left = 10.0
	leave_style.content_margin_top = 4.0
	leave_style.content_margin_right = 10.0
	leave_style.content_margin_bottom = 4.0
	leave_btn.add_theme_stylebox_override("normal", leave_style)
	var leave_hover = StyleBoxFlat.new()
	leave_hover.bg_color = Color(0.2, 0.12, 0.08, 0.95)
	leave_hover.border_color = Color(0.82, 0.604, 0.294, 1)
	leave_hover.set_border_width_all(1)
	leave_hover.set_corner_radius_all(4)
	leave_hover.content_margin_left = 10.0
	leave_hover.content_margin_top = 4.0
	leave_hover.content_margin_right = 10.0
	leave_hover.content_margin_bottom = 4.0
	leave_btn.add_theme_stylebox_override("hover", leave_hover)
	leave_btn.pressed.connect(func():
		_play_ui_sound("ui_back")
		close_requested.emit()
	)
	content_container.add_child(leave_btn)

func _on_action(action_id: String) -> void:
	match action_id:
		"town_warehouse":
			action_requested.emit(&"location_warehouse", {"location_id": _location_id})
		"town_garrison":
			action_requested.emit(&"location_garrison", {"location_id": _location_id})
		"town_tax":
			action_requested.emit(&"location_tax", {"location_id": _location_id})
		"town_villages":
			action_requested.emit(&"location_villages", {"location_id": _location_id})
		"town_lord_info":
			var loc: Dictionary = World.get_location(_location_id)
			var lord_id: String = String(loc.get("lord_character_id", ""))
			if lord_id != "":
				action_requested.emit(&"character", {"npc_id": lord_id})
			else:
				action_requested.emit(&"notice", {"text": "该城镇暂无城主。"})
		"village_warehouse":
			action_requested.emit(&"location_warehouse", {"location_id": _location_id})
		"village_garrison":
			action_requested.emit(&"location_garrison", {"location_id": _location_id})
		"village_tax":
			action_requested.emit(&"location_tax", {"location_id": _location_id})
		"village_resources":
			action_requested.emit(&"village_production", {"location_id": _location_id})
		"village_head_info":
			var loc: Dictionary = World.get_location(_location_id)
			var head_id: String = String(loc.get("head_character_id", ""))
			if head_id != "":
				action_requested.emit(&"character", {"npc_id": head_id})
			else:
				action_requested.emit(&"notice", {"text": "该村庄暂无村长。"})
		"town_info", "village_info", "location_info":
			action_requested.emit(&"location_service", {"location_id": _location_id, "sub_panel": "info"})
		"location_service":
			action_requested.emit(&"location_service", {"location_id": _location_id, "service_type": _service_type})
		_:
			action_requested.emit(&"notice", {"text": "%s功能后续接入。" % action_id})

func _clear(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()

func _play_ui_sound(action_name: String) -> void:
	if Engine.has_singleton("AudioManager") or has_node("/root/AudioManager"):
		AudioManager.play(action_name)
