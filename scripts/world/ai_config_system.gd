# Deprecated compatibility wrapper.
# New code must use res://scripts/foundation/core_features/api_settings/ai_config_system.gd
# This file will be removed in a future version.
extends RefCounted

const _REAL = preload("res://scripts/foundation/core_features/api_settings/ai_config_system.gd")

# 转发所有 public static 方法
static func get_npc_opening(state, npc_id):
	return _REAL.get_npc_opening(state, npc_id)

static func send_npc_message(state, npc_id, player_text):
	return _REAL.send_npc_message(state, npc_id, player_text)

static func build_npc_deepseek_payload(state, npc_id, player_text):
	return _REAL.build_npc_deepseek_payload(state, npc_id, player_text)

static func save_ai_dialogue_config(state, config):
	_REAL.save_ai_dialogue_config(state, config)

static func save_ai_config(state, config_key, config):
	_REAL.save_ai_config(state, config_key, config)

static func load_ai_dialogue_config(state):
	_REAL.load_ai_dialogue_config(state)

static func _load_ai_config_file(state, config_key, path):
	_REAL._load_ai_config_file(state, config_key, path)

static func commit_npc_ai_reply(state, npc_id, player_text, reply):
	_REAL.commit_npc_ai_reply(state, npc_id, player_text, reply)

static func test_ai_dialogue_connection(state):
	return _REAL.test_ai_dialogue_connection(state)

static func get_diplomacy_ai_prompt(state):
	return _REAL.get_diplomacy_ai_prompt(state)

static func get_butler_industry_ai_prompt(state):
	return _REAL.get_butler_industry_ai_prompt(state)

static func get_internal_affairs_ai_prompt(state):
	return _REAL.get_internal_affairs_ai_prompt(state)

static func get_raw_material_exploration_ai_prompt(state):
	return _REAL.get_raw_material_exploration_ai_prompt(state)

static func get_npc_dialogue_prompt(state):
	return _REAL.get_npc_dialogue_prompt(state)

static func _get_custom_prompt(state, prompt_key):
	return _REAL._get_custom_prompt(state, prompt_key)

static func _read_ai_prompt(relative_path, fallback):
	return _REAL._read_ai_prompt(relative_path, fallback)
