extends VBoxContainer
class_name EmptyState

@onready var icon_texture: TextureRect = %IconTexture
@onready var title_label: Label = %TitleLabel
@onready var message_label: Label = %MessageLabel
@onready var action_button: Button = %ActionButton

signal action_pressed


func setup(title: String, message := "", action_text := "", icon_path := "") -> void:
	if title_label != null:
		title_label.text = title
	
	if message_label != null:
		message_label.text = message
		message_label.visible = message != ""
	
	if action_button != null:
		action_button.visible = action_text != ""
		action_button.text = action_text
		if not action_button.pressed.is_connected(_on_action):
			action_button.pressed.connect(_on_action)
	
	if icon_texture != null and icon_path != "":
		var texture = load(icon_path)
		if texture is Texture2D:
			icon_texture.texture = texture
			icon_texture.visible = true
		else:
			icon_texture.visible = false
	elif icon_texture != null:
		icon_texture.visible = false


func _on_action() -> void:
	action_pressed.emit()
