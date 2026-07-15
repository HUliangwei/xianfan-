extends Button
class_name ItemRow

signal action_pressed(action: StringName, item_id: String, payload: Dictionary)

@onready var icon_texture: TextureRect = %IconTexture
@onready var name_label: Label = %NameLabel
@onready var rarity_label: Label = %RarityLabel
@onready var count_label: Label = %CountLabel
@onready var price_label: Label = %PriceLabel
@onready var action_button: Button = %ActionButton

var _item_id: String = ""
var _item_data: Dictionary = {}
var _show_action = true
var _action_text = "操作"


func _ready() -> void:
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if action_button != null:
		action_button.pressed.connect(_on_action_clicked)
		action_button.visible = _show_action
		action_button.text = _action_text


func setup(data: Dictionary) -> void:
	_item_data = data
	_item_id = String(data.get("id", ""))
	
	var item_name = String(data.get("name", "未知物品"))
	var rarity = String(data.get("rarity", "common"))
	var count = int(data.get("count", 0))
	var price = int(data.get("price", 0))
	var icon_path = String(data.get("icon", ""))
	
	if name_label != null:
		name_label.text = item_name
	
	if rarity_label != null:
		rarity_label.text = _rarity_text(rarity)
		rarity_label.modulate = _rarity_color(rarity)
	
	if count_label != null:
		count_label.text = "×%d" % count if count > 0 else ""
		count_label.visible = count > 0
	
	if price_label != null:
		price_label.text = "%d 金" % price if price > 0 else ""
		price_label.visible = price > 0
	
	if icon_texture != null and icon_path != "":
		var texture = load(icon_path)
		if texture is Texture2D:
			icon_texture.texture = texture
		else:
			icon_texture.texture = _fallback_texture()
	elif icon_texture != null:
		icon_texture.texture = _fallback_texture()


func set_action(text: String, visible := true) -> void:
	_action_text = text
	_show_action = visible
	if action_button != null:
		action_button.text = text
		action_button.visible = visible


func set_price_visible(visible: bool) -> void:
	if price_label != null:
		price_label.visible = visible


func set_count_visible(visible: bool) -> void:
	if count_label != null:
		count_label.visible = visible


func _on_action_clicked() -> void:
	action_pressed.emit(StringName(_action_text), _item_id, _item_data)


func _rarity_text(rarity: String) -> String:
	match rarity:
		"rare": return "优良"
		"legendary": return "稀世"
		"uncommon": return "精巧"
		_: return "普通"


func _rarity_color(rarity: String) -> Color:
	match rarity:
		"rare": return Color("d19a4b")
		"legendary": return Color("c9a96e")
		"uncommon": return Color("8ab4a0")
		_: return Color("aa9a80")


func _fallback_texture() -> Texture2D:
	var fallback = load("res://assets/items/grain.png")
	if fallback is Texture2D:
		return fallback as Texture2D
	return null
