## 角色精灵管理器 (Character Sprite Manager)
## 负责加载精灵表配置、创建 SpriteFrames 资源、管理动作切换和装备层叠加
## 支持骑乘：人物精灵叠加在坐骑精灵之上
## 使用方式：在场景中添加此脚本到 Node2D 节点，设置 character_id 即可

class_name CharacterSpriteManager
extends Node2D

## 角色ID，对应 sprite_sheet_config.json 中的 key
@export var character_id: String = "adult_male_1"

## 当前动作名称
var current_action: String = "idle"

## 精灵表配置缓存
var _config: Dictionary = {}
var _char_data: Dictionary = {}
var _frame_size: Vector2i = Vector2i(320, 720)
var _frames_per_action: int = 4

## 节点引用
var _body_sprite: AnimatedSprite2D
var _equipment_sprites: Dictionary = {}  # slot -> Sprite2D
var _mount_sprite: AnimatedSprite2D      # 坐骑精灵

## 装备层 z-index 配置
const EQUIPMENT_Z = {
	"helmet": 10,
	"armor": 5,
	"weapon_override": 8,
	"accessory": 12
}

## 骑乘状态
var _is_riding: bool = false
var _mount_type: String = ""  # 如 "horse", "qilin_steed"
var _mount_config: Dictionary = {}
var _mount_action_map: Dictionary = {}
var _rider_offset: Vector2 = Vector2(0, -40)

func _ready() -> void:
	_load_config()
	_build_sprite_nodes()
	play_action("idle")

## 加载精灵表配置
func _load_config() -> void:
	_config = World.get_sprite_sheet_config()
	if _config.is_empty():
		push_warning("CharacterSpriteManager: sprite_sheet_config 未加载")
		return
	_frame_size = Vector2i(
		_config.get("frame_size", {}).get("w", 320),
		_config.get("frame_size", {}).get("h", 720)
	)
	_frames_per_action = _config.get("frames_per_action", 4)
	_char_data = _config.get("characters", {}).get(character_id, {})
	if _char_data.is_empty():
		push_warning("CharacterSpriteManager: 角色 '%s' 不在配置中" % character_id)
	# 加载坐骑配置
	var mounts_cfg = _config.get("mounts", {})
	_mount_config = mounts_cfg.get("types", {})
	_mount_action_map = mounts_cfg.get("ride_action_map", {})
	var offset = mounts_cfg.get("rider_offset", {})
	_rider_offset = Vector2(offset.get("x", 0), offset.get("y", -40))

## 构建精灵节点树
func _build_sprite_nodes() -> void:
	# 坐骑层（最底层）
	_mount_sprite = AnimatedSprite2D.new()
	_mount_sprite.name = "MountSprite"
	_mount_sprite.z_index = _config.get("mounts", {}).get("mount_z_index", -1)
	_mount_sprite.visible = false
	add_child(_mount_sprite)
	
	# 身体层 AnimatedSprite2D
	_body_sprite = AnimatedSprite2D.new()
	_body_sprite.name = "BodySprite"
	_body_sprite.z_index = 0
	add_child(_body_sprite)
	
	# 装备层占位节点
	for slot in EQUIPMENT_Z.keys():
		var equip_sprite = Sprite2D.new()
		equip_sprite.name = "Equip_%s" % slot
		equip_sprite.z_index = EQUIPMENT_Z[slot]
		equip_sprite.visible = false
		add_child(equip_sprite)
		_equipment_sprites[slot] = equip_sprite

## 为指定动作创建 SpriteFrames 并赋给 AnimatedSprite2D
func _setup_action_frames(action: String) -> bool:
	var sprites_dict = _char_data.get("sprites", {})
	var sheet_path = sprites_dict.get(action, "")
	if sheet_path.is_empty():
		push_warning("CharacterSpriteManager: 角色 '%s' 无动作 '%s' 精灵表" % [character_id, action])
		return false
	
	var tex = load(sheet_path) as Texture2D
	if not tex:
		push_warning("CharacterSpriteManager: 无法加载纹理 '%s'" % sheet_path)
		return false
	
	# 如果 AnimatedSprite2D 还没有 SpriteFrames，创建一个
	if not _body_sprite.sprite_frames:
		_body_sprite.sprite_frames = SpriteFrames.new()
	
	var sf = _body_sprite.sprite_frames
	
	# 如果该动作已存在，先移除
	if sf.has_animation(action):
		sf.remove_animation(action)
	
	# 添加动画，从精灵表水平条带中切分帧
	sf.add_animation(action)
	sf.set_animation_speed(action, 4.0)  # 4 FPS，可调整
	
	var total_w = tex.get_width()
	var frame_w = total_w / _frames_per_action
	var frame_h = tex.get_height()
	
	for i in range(_frames_per_action):
		var atlas = AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(i * frame_w, 0, frame_w, frame_h)
		sf.add_frame(action, atlas)
	
	return true

## 为坐骑设置动作帧
func _setup_mount_frames(mount_action: String) -> bool:
	if _mount_type.is_empty() or not _mount_config.has(_mount_type):
		return false
	var mount_sprites = _mount_config[_mount_type].get("sprites", {})
	var sheet_path = mount_sprites.get(mount_action, "")
	if sheet_path.is_empty():
		return false
	
	var tex = load(sheet_path) as Texture2D
	if not tex:
		return false
	
	if not _mount_sprite.sprite_frames:
		_mount_sprite.sprite_frames = SpriteFrames.new()
	
	var sf = _mount_sprite.sprite_frames
	if sf.has_animation(mount_action):
		sf.remove_animation(mount_action)
	
	sf.add_animation(mount_action)
	sf.set_animation_speed(mount_action, 4.0)
	
	var total_w = tex.get_width()
	var frame_w = total_w / _frames_per_action
	var frame_h = tex.get_height()
	
	for i in range(_frames_per_action):
		var atlas = AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(i * frame_w, 0, frame_w, frame_h)
		sf.add_frame(mount_action, atlas)
	
	return true

## 播放指定动作
func play_action(action: String) -> void:
	if action == current_action and _body_sprite.is_playing():
		return
	
	if not _setup_action_frames(action):
		return
	
	current_action = action
	_body_sprite.play(action)
	
	# 如果处于骑乘状态，同步播放坐骑动作
	if _is_riding:
		var mount_action = _mount_action_map.get(action, "idle")
		if _setup_mount_frames(mount_action):
			_mount_sprite.play(mount_action)

## 停止动画
func stop() -> void:
	_body_sprite.stop()
	if _is_riding:
		_mount_sprite.stop()

## 设置角色ID（运行时切换角色）
func set_character(new_id: String) -> void:
	character_id = new_id
	_char_data = _config.get("characters", {}).get(character_id, {})
	# 清除旧帧
	if _body_sprite.sprite_frames:
		_body_sprite.sprite_frames = SpriteFrames.new()
	# 清除装备
	for slot in _equipment_sprites:
		_equipment_sprites[slot].texture = null
		_equipment_sprites[slot].visible = false
	play_action(current_action)

## 骑乘/下坐骑
## mount_type: 坐骑类型ID，如 "horse", "qilin_steed"；传空字符串表示下坐骑
func set_riding(mount_type: String) -> void:
	if mount_type.is_empty():
		# 下坐骑
		_is_riding = false
		_mount_type = ""
		_mount_sprite.visible = false
		_mount_sprite.stop()
		_body_sprite.position = Vector2.ZERO
		# 恢复站立动作
		play_action("idle")
		return
	
	# 上坐骑
	_mount_type = mount_type
	if not _mount_config.has(_mount_type):
		push_warning("CharacterSpriteManager: 未知坐骑类型 '%s'" % _mount_type)
		return
	
	_is_riding = true
	_mount_sprite.visible = true
	# 调整人物位置（骑在坐骑上）
	_body_sprite.position = _rider_offset
	# 播放当前动作对应的坐骑动作
	var mount_action = _mount_action_map.get(current_action, "idle")
	if _setup_mount_frames(mount_action):
		_mount_sprite.play(mount_action)

## 装备物品（叠加装备层精灵）
## equip_sheet_path: 装备精灵表路径（与身体精灵表格式相同）
## slot: 装备槽位 (helmet/armor/weapon_override/accessory)
## action: 当前动作（装备层需要匹配动作帧）
func equip_item(equip_sheet_path: String, slot: String, action: String = "idle") -> void:
	if not EQUIPMENT_Z.has(slot):
		push_warning("CharacterSpriteManager: 未知装备槽位 '%s'" % slot)
		return
	
	var tex = load(equip_sheet_path) as Texture2D
	if not tex:
		push_warning("CharacterSpriteManager: 无法加载装备纹理 '%s'" % equip_sheet_path)
		return
	
	var sprite = _equipment_sprites[slot]
	sprite.texture = tex
	# 裁切到当前帧
	var total_w = tex.get_width()
	var frame_w = total_w / _frames_per_action
	sprite.region_enabled = true
	sprite.region_rect = Rect2(0, 0, frame_w, tex.get_height())
	sprite.visible = true

## 卸下装备
func unequip_item(slot: String) -> void:
	if _equipment_sprites.has(slot):
		_equipment_sprites[slot].texture = null
		_equipment_sprites[slot].visible = false

## 获取角色头像路径
func get_portrait_path() -> String:
	return _char_data.get("portrait", "")

## 获取角色立绘路径
func get_model_path() -> String:
	return _char_data.get("model", "")

## 获取角色标签
func get_label() -> String:
	return _char_data.get("label", character_id)

## 获取所有可用动作
func get_available_actions() -> PackedStringArray:
	var sprites_dict = _char_data.get("sprites", {})
	var actions = PackedStringArray()
	for key in sprites_dict.keys():
		if sprites_dict[key] is String and not sprites_dict[key].is_empty():
			actions.append(key)
	return actions

## 检查角色是否有指定动作
func has_action(action: String) -> bool:
	var sprites_dict = _char_data.get("sprites", {})
	return sprites_dict.has(action) and not sprites_dict[action].is_empty()

## 获取身体精灵节点（供外部直接操作）
func get_body_sprite() -> AnimatedSprite2D:
	return _body_sprite

## 获取装备精灵节点
func get_equipment_sprite(slot: String) -> Sprite2D:
	if _equipment_sprites.has(slot):
		return _equipment_sprites[slot]
	return null

## 获取坐骑精灵节点
func get_mount_sprite() -> AnimatedSprite2D:
	return _mount_sprite

## 是否正在骑乘
func is_riding() -> bool:
	return _is_riding

## 获取当前坐骑类型
func get_mount_type() -> String:
	return _mount_type
