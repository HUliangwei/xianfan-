extends HBoxContainer
class_name ResourceEntry

@onready var icon_texture: TextureRect = %IconTexture
@onready var name_label: Label = %NameLabel
@onready var value_label: Label = %ValueLabel
@onready var change_label: Label = %ChangeLabel


func setup(name_text: String, value: int, icon_path := "", change := 0) -> void:
	if name_label != null:
		name_label.text = name_text
	
	if value_label != null:
		value_label.text = _format_value(value)
	
	if change_label != null:
		if change != 0:
			change_label.text = _format_change(change)
			change_label.modulate = Color("8ab4a0") if change > 0 else Color("9f4638")
			change_label.visible = true
		else:
			change_label.visible = false
	
	if icon_texture != null and icon_path != "":
		var texture = load(icon_path)
		if texture is Texture2D:
			icon_texture.texture = texture
			icon_texture.visible = true
		else:
			icon_texture.visible = false
	elif icon_texture != null:
		icon_texture.visible = false


func set_value(value: int) -> void:
	if value_label != null:
		value_label.text = _format_value(value)


func _format_value(value: int) -> String:
	if value >= 100000000:
		return "%.2f亿" % (value / 100000000.0)
	elif value >= 10000:
		return "%.1f万" % (value / 10000.0)
	else:
		return str(value)


func _format_change(change: int) -> String:
	if change > 0:
		return "+%s" % _format_value(change)
	else:
		return _format_value(change)
