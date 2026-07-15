extends Control
class_name CharacterDisplay

## 可复用的2D角色展示组件（模型 + 装备槽位）
## 使用方式：
##   var display = load("res://scripts/ui/components/character_display.gd").new()
##   add_child(display)
##   display.set_character("player_001")

signal equipment_clicked(slot_name: String)

# 装备槽位定义：锚点位置（0~1比例）、对应装备类型
const EQUIP_SLOTS := {
	"weapon":     {"anchor": Vector2(0.75, 0.3),  "label": "武器"},
	"armor":      {"anchor": Vector2(0.25, 0.3),  "label": "防具"},
	"helmet":     {"anchor": Vector2(0.5, 0.1),   "label": "头饰"},
	"boots":      {"anchor": Vector2(0.5, 0.9),   "label": "鞋子"},
	"accessory1": {"anchor": Vector2(0.25, 0.7),  "label": "饰品1"},
	"accessory2": {"anchor": Vector2(0.75, 0.7),  "label": "饰品2"},
}

var _character_id: String = ""
var _equipment: Dictionary = {}
var _slot_nodes: Dictionary = {}
var _model_rect: TextureRect = null
var _name_label: Label = null


func _ready() -> void:
	custom_minimum_size = Vector2(200, 260)
	_build_layout()


func _build_layout() -> void:
	# 角色模型（居中）
	_model_rect = TextureRect.new()
	_model_rect.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_model_rect.offset_left = -60
	_model_rect.offset_top = -100
	_model_rect.offset_right = 60
	_model_rect.offset_bottom = 100
	_model_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_model_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(_model_rect)

	# 装备槽位（使用锚点定位）
	for slot_name in EQUIP_SLOTS:
		var slot_data: Dictionary = EQUIP_SLOTS[slot_name]
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(48, 48)
		
		# 使用锚点居中定位
		btn.anchor_left = slot_data["anchor"].x
		btn.anchor_top = slot_data["anchor"].y
		btn.anchor_right = slot_data["anchor"].x
		btn.anchor_bottom = slot_data["anchor"].y
		btn.grow_horizontal = Control.GROW_DIRECTION_BOTH
		btn.grow_vertical = Control.GROW_DIRECTION_BOTH
		btn.offset_left = -24
		btn.offset_top = -24
		btn.offset_right = 24
		btn.offset_bottom = 24
		btn.pivot_offset = Vector2(24, 24)
		
		btn.flat = true
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.tooltip_text = String(slot_data["label"])
		
		var style = StyleBoxFlat.new()
		style.bg_color = Color(0.208, 0.133, 0.086, 0.7)
		style.border_color = Color(0.463, 0.314, 0.169, 0.6)
		style.set_border_width_all(1)
		style.set_corner_radius_all(4)
		btn.add_theme_stylebox_override("normal", style)
		
		var hover_style = StyleBoxFlat.new()
		hover_style.bg_color = Color(0.82, 0.604, 0.294, 0.3)
		hover_style.border_color = Color(0.82, 0.604, 0.294, 0.9)
		hover_style.set_border_width_all(1)
		hover_style.set_corner_radius_all(4)
		btn.add_theme_stylebox_override("hover", hover_style)
		
		var label = Label.new()
		label.text = String(slot_data["label"])
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
		label.add_theme_font_size_override("font_size", 10)
		btn.add_child(label)
		
		btn.pressed.connect(func(): equipment_clicked.emit(slot_name))
		add_child(btn)
		_slot_nodes[slot_name] = btn

	# 名称标签（底部居中）
	_name_label = Label.new()
	_name_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_name_label.offset_top = -24
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	_name_label.add_theme_font_size_override("font_size", 14)
	add_child(_name_label)


func set_character(char_id: String) -> void:
	_character_id = char_id
	if char_id == "":
		_name_label.text = ""
		return
	var npc: Dictionary = World.get_npc(char_id)
	if npc.is_empty():
		return
	_name_label.text = String(npc.get("name", ""))
	_equipment = npc.get("equipment", {})
	_update_model()
	_update_equipment_slots()


func _update_model() -> void:
	if _model_rect == null:
		return
	var texture_path = "res://assets/characters/" + _character_id + ".png"
	if ResourceLoader.exists(texture_path):
		_model_rect.texture = load(texture_path)
	else:
		texture_path = "res://assets/ui/icons/player.png"
		if ResourceLoader.exists(texture_path):
			_model_rect.texture = load(texture_path)


func _update_equipment_slots() -> void:
	for slot_name in _slot_nodes:
		var btn: Button = _slot_nodes[slot_name]
		var item_id: String = String(_equipment.get(slot_name, ""))
		if item_id != "":
			var item_texture = _load_item_icon(item_id)
			if item_texture != null:
				btn.icon = item_texture
				btn.expand_icon = true
				btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
				btn.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		else:
			btn.icon = null


func _load_item_icon(item_id: String) -> Texture2D:
	var path = "res://assets/items/" + item_id + ".png"
	if ResourceLoader.exists(path):
		return load(path)
	return null
