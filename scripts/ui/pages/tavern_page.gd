extends UiPage
class_name TavernPage

const TavernScenePacked = preload("res://scenes/tavern/tavern_scene.tscn")

var _location_id: String = ""
var _tavern_scene: Control = null
var _was_paused_before_open: bool = true


func _ready() -> void:
	page_id = &"tavern"
	cache_policy = CachePolicy.NO_CACHE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	set_meta("context", _context)
	_location_id = String(context.get("location_id", ""))
	_was_paused_before_open = World.is_paused()
	visible = true
	if _location_id == "":
		_show_center_message("缺少 location_id，无法进入酒馆。")
		return
	World.set_paused(false)
	_build_tavern()


func on_hide() -> void:
	visible = false
	remove_meta("context")
	World.set_paused(_was_paused_before_open)


func _build_tavern() -> void:
	_clear_children()
	_tavern_scene = TavernScenePacked.instantiate() as Control
	if _tavern_scene == null:
		_show_center_message("酒馆场景无法加载。")
		return
	_tavern_scene.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tavern_scene.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tavern_scene.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(_tavern_scene)

	if _tavern_scene.has_signal("leave_requested"):
		_tavern_scene.leave_requested.connect(_return_to_location_scene)
	if _tavern_scene.has_signal("npc_selected"):
		_tavern_scene.npc_selected.connect(_open_npc)
	if _tavern_scene.has_signal("ui_action_requested"):
		_tavern_scene.ui_action_requested.connect(_handle_tavern_action)
	if _tavern_scene.has_signal("boss_requested"):
		_tavern_scene.boss_requested.connect(_open_boss_dialogue)


func _handle_tavern_action(action_name) -> void:
	var text: String = String(action_name)
	if text.begins_with("open_character:"):
		_open_npc(text.substr("open_character:".length()))
		return
	action_requested.emit(&"notice", {"text": "酒馆动作尚未接入：%s" % text})


func _open_npc(npc_id) -> void:
	var id: String = String(npc_id)
	if id == "":
		return
	action_requested.emit(&"character", {
		"npc_id": id,
		"location_id": _location_id,
		"from_location_scene": true,
		"return_action": "location.tavern",
	})


func _open_boss_dialogue() -> void:
	action_requested.emit(&"notice", {"text": "酒馆老板功能后续接入。"})


func _return_to_location_scene() -> void:
	close_requested.emit()


func _show_center_message(text: String) -> void:
	_clear_children()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color", Color("c8b896"))
	label.add_theme_font_size_override("font_size", 16)
	center.add_child(label)


func _clear_children() -> void:
	for child in get_children():
		child.queue_free()
	_tavern_scene = null
