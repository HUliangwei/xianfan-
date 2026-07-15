extends Control
class_name CharacterMarker

signal pressed

const DEFAULT_MODEL_PATH = "res://assets/models2d/characters/extracted/generic-male/prop.png"

var display_name = ""
var texture_path = ""
var sheet_cols = 1
var sheet_rows = 1
var frame_index = 0
var frame_timer = 0.0
var is_moving = false
var move_direction = Vector2.DOWN
var sprite_base_position = Vector2.ZERO
var marker_size = Vector2(64, 86)

var sprite: TextureRect
var label: Label
var _cached_texture_path = ""
var _cached_texture = null


func _ready():
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	custom_minimum_size = marker_size
	size = marker_size
	gui_input.connect(_on_gui_input)
	sprite = TextureRect.new()
	sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(sprite)
	label = Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.clip_text = true
	label.add_theme_font_size_override("font_size", 12)
	add_child(label)
	_layout_children()
	_apply_texture()


func setup(name_text, path, cols := 1, rows := 1, new_size := Vector2(64, 86)):
	display_name = String(name_text)
	texture_path = String(path)
	sheet_cols = max(1, int(cols))
	sheet_rows = max(1, int(rows))
	frame_index = 0
	set_marker_size(new_size)
	if label != null:
		label.text = display_name
	_apply_texture()


func set_marker_size(new_size):
	marker_size = new_size
	custom_minimum_size = marker_size
	size = marker_size
	_layout_children()


func set_motion(moving, direction := Vector2.ZERO):
	is_moving = bool(moving)
	if direction.length() > 0.01:
		move_direction = direction.normalized()
	if not is_moving:
		frame_index = 0
		_apply_texture()


func get_center_offset():
	return marker_size * 0.5


func _process(delta):
	if sprite == null:
		return
	frame_timer += delta
	if sheet_cols * sheet_rows > 1:
		var frame_time = 0.15
		if not is_moving:
			frame_time = 0.35
		if frame_timer >= frame_time:
			frame_timer = 0.0
			frame_index = (frame_index + 1) % sheet_cols
			_apply_texture()
	else:
		if is_moving:
			sprite.position = sprite_base_position + Vector2(0, sin(frame_timer * 12.0) * 2.0)
			sprite.scale = Vector2(1.0 + sin(frame_timer * 12.0) * 0.025, 1.0)
		else:
			sprite.position = sprite_base_position
			sprite.scale = Vector2.ONE


func _layout_children():
	if sprite != null:
		var label_height = 18.0
		sprite.position = Vector2(0, 0)
		sprite.custom_minimum_size = Vector2(marker_size.x, max(28.0, marker_size.y - label_height))
		sprite.size = sprite.custom_minimum_size
		sprite_base_position = sprite.position
	if label != null:
		label.position = Vector2(0, max(0.0, marker_size.y - 18.0))
		label.custom_minimum_size = Vector2(marker_size.x, 18.0)
		label.size = label.custom_minimum_size


func _apply_texture():
	if sprite == null:
		return
	var path = texture_path
	if path == "" or not ResourceLoader.exists(path):
		path = DEFAULT_MODEL_PATH
	if not ResourceLoader.exists(path):
		return
	if path != _cached_texture_path:
		_cached_texture_path = path
		_cached_texture = load(path)
	if _cached_texture == null:
		return
	var source = _cached_texture
	if sheet_cols <= 1 and sheet_rows <= 1:
		sprite.texture = source
		return
	var atlas = AtlasTexture.new()
	atlas.atlas = source
	var row = _direction_row()
	var col = clamp(frame_index, 0, sheet_cols - 1)
	var cell_size = Vector2(source.get_width() / float(sheet_cols), source.get_height() / float(sheet_rows))
	atlas.region = Rect2(Vector2(cell_size.x * col, cell_size.y * row), cell_size)
	sprite.texture = atlas


# 精灵表行顺序约定（4行时）: 0=下, 1=左, 2=右, 3=上
func _direction_row():
	if sheet_rows <= 1:
		return 0
	if sheet_rows == 2:
		return clamp(int(frame_index / max(1, sheet_cols)), 0, sheet_rows - 1)
	if abs(move_direction.x) > abs(move_direction.y):
		if move_direction.x < 0.0:
			return min(1, sheet_rows - 1)
		return min(2, sheet_rows - 1)
	if move_direction.y < 0.0:
		return min(3, sheet_rows - 1)
	return 0


func _on_gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pressed.emit()


func set_highlighted(highlighted):
	set_meta("highlighted", bool(highlighted))
	if sprite != null:
		sprite.modulate = Color("fff0bd") if bool(highlighted) else Color.WHITE
	if label != null:
		label.add_theme_color_override("font_color", Color("ffe1a0") if bool(highlighted) else Color("ead9b8"))
		label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
		label.add_theme_constant_override("shadow_offset_x", 1)
		label.add_theme_constant_override("shadow_offset_y", 1)
