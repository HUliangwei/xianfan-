# Deprecated compatibility wrapper.
# New code must use res://scripts/character/appearance_system.gd
# This file will be removed in a future version.
extends RefCounted

const _REAL = preload("res://scripts/character/appearance_system.gd")

## 确保所有 NPC 都有外观数据，缺失时自动填充默认值。
static func ensure_npc_appearances(state):
	_REAL.ensure_npc_appearances(state)

## 根据 NPC 性别、角色等属性生成默认外观。
static func get_default_appearance_for_npc(state, npc_id, npc = {}):
	return _REAL.get_default_appearance_for_npc(state, npc_id, npc)

## 将 current 中已有的键覆盖到 defaults 上，嵌套字典递归合并。
static func merge_appearance_defaults(current, defaults):
	return _REAL.merge_appearance_defaults(current, defaults)

## 公共查询：获取外观配置。
static func get_appearance_config(state):
	return _REAL.get_appearance_config(state)

## 公共查询：获取肖像模型映射。
static func get_portrait_model_map(state):
	return _REAL.get_portrait_model_map(state)

## 公共查询：获取肖像模型条目列表。
static func get_portrait_model_entries(state):
	return _REAL.get_portrait_model_entries(state)

## 公共查询：获取精灵表配置。
static func get_sprite_sheet_config(state):
	return _REAL.get_sprite_sheet_config(state)

## 公共查询：获取角色精灵数据。
static func get_character_sprite_data(state, char_id: String) -> Dictionary:
	return _REAL.get_character_sprite_data(state, char_id)

## 公共查询：获取角色肖像路径。
static func get_character_portrait_path(state, char_id: String) -> String:
	return _REAL.get_character_portrait_path(state, char_id)

## 公共查询：获取角色模型路径。
static func get_character_model_path(state, char_id: String) -> String:
	return _REAL.get_character_model_path(state, char_id)

## 公共查询：获取角色精灵路径。
static func get_character_sprite_path(state, char_id: String, action: String) -> String:
	return _REAL.get_character_sprite_path(state, char_id, action)

## 获取 NPC 外观（缺失时自动填充默认值）。
static func get_npc_appearance(state, npc_id):
	return _REAL.get_npc_appearance(state, npc_id)

## 设置 NPC 外观。
static func set_npc_appearance(state, npc_id, appearance):
	_REAL.set_npc_appearance(state, npc_id, appearance)

## 重置 NPC 外观为默认值。
static func reset_npc_appearance(state, npc_id):
	_REAL.reset_npc_appearance(state, npc_id)

## 随机化 NPC 外观。
static func randomize_npc_appearance(state, npc_id):
	_REAL.randomize_npc_appearance(state, npc_id)

## 辅助：从数组中随机选一个元素。
static func _pick_random(values):
	return _REAL._pick_random(values)
