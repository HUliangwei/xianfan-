extends Button
class_name EntityCard

signal action_pressed(action: StringName, entity_id: String, payload: Dictionary)

@onready var portrait_texture: TextureRect = %PortraitTexture
@onready var name_label: Label = %NameLabel
@onready var role_label: Label = %RoleLabel
@onready var relation_label: Label = %RelationLabel
@onready var stat_container: HBoxContainer = %StatContainer
@onready var location_label: Label = %LocationLabel
@onready var action_button: Button = %ActionButton

var _entity_id: String = ""
var _entity_data: Dictionary = {}
var _show_action = true
var _action_text = "查看"


func _ready() -> void:
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if action_button != null:
		action_button.pressed.connect(_on_action_clicked)
		action_button.visible = _show_action
		action_button.text = _action_text


func setup(data: Dictionary) -> void:
	_entity_data = data
	_entity_id = String(data.get("id", ""))
	
	var entity_name = String(data.get("name", "未知"))
	var role = String(data.get("role", ""))
	var relation = int(data.get("relation_to_player", 0))
	var location = String(data.get("location_name", ""))
	var portrait_path = String(data.get("portrait", ""))
	var stats = data.get("stats", {})
	
	if name_label != null:
		name_label.text = entity_name
	
	if role_label != null:
		role_label.text = role
		role_label.visible = role != ""
	
	if relation_label != null:
		relation_label.text = _relation_text(relation)
		relation_label.modulate = _relation_color(relation)
		relation_label.visible = relation != 0
	
	if location_label != null:
		location_label.text = location
		location_label.visible = location != ""
	
	if portrait_texture != null and portrait_path != "":
		var texture = load(portrait_path)
		if texture is Texture2D:
			portrait_texture.texture = texture
		else:
			portrait_texture.texture = _fallback_texture()
	elif portrait_texture != null:
		portrait_texture.texture = _fallback_texture()
	
	if stat_container != null and stats is Dictionary and not stats.is_empty():
		_clear_stats()
		_add_stat("智", int(stats.get("wisdom", stats.get("intelligence", 0))))
		_add_stat("体", int(stats.get("body", stats.get("stamina", 0))))
		_add_stat("武", int(stats.get("martial", stats.get("force", 0))))
		_add_stat("魅", int(stats.get("charm", 0)))
	elif stat_container != null:
		stat_container.visible = false


func set_action(text: String, visible := true) -> void:
	_action_text = text
	_show_action = visible
	if action_button != null:
		action_button.text = text
		action_button.visible = visible


func _on_action_clicked() -> void:
	action_pressed.emit(StringName(_action_text), _entity_id, _entity_data)


func _add_stat(label: String, value: int) -> void:
	if stat_container == null:
		return
	stat_container.visible = true
	var stat_label = Label.new()
	stat_label.text = "%s %d" % [label, value]
	stat_label.add_theme_font_size_override("font_size", 12)
	stat_container.add_child(stat_label)


func _clear_stats() -> void:
	if stat_container == null:
		return
	for child in stat_container.get_children():
		child.queue_free()


func _relation_text(relation: int) -> String:
	if relation >= 80:
		return "至亲"
	elif relation >= 60:
		return "挚友"
	elif relation >= 40:
		return "友好"
	elif relation >= 20:
		return "相识"
	elif relation <= -60:
		return "死敌"
	elif relation <= -40:
		return "敌对"
	elif relation <= -20:
		return "冷淡"
	else:
		return "中立"


func _relation_color(relation: int) -> Color:
	if relation >= 40:
		return Color("8ab4a0")
	elif relation >= 20:
		return Color("aabb99")
	elif relation <= -40:
		return Color("9f4638")
	elif relation <= -20:
		return Color("aa7a6a")
	else:
		return Color("aa9a80")


func _fallback_texture() -> Texture2D:
	var fallback = load("res://assets/models2d/characters/extracted/player-xu-xuan/prop.png")
	if fallback is Texture2D:
		return fallback as Texture2D
	return null
