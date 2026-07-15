# Deprecated compatibility wrapper.
# New code must use res://scripts/military/soldiers/soldier_system.gd
# This file will be removed in a future version.
extends RefCounted

const _REAL = preload("res://scripts/military/soldiers/soldier_system.gd")

# 转发所有 public static 方法
static func _ensure_player_soldier_units(state):
	_REAL._ensure_player_soldier_units(state)

static func _make_soldier_unit(state, type_id, count):
	return _REAL._make_soldier_unit(state, type_id, count)

static func _sync_legacy_soldier_count(state):
	_REAL._sync_legacy_soldier_count(state)

static func get_soldier_type(state, type_id):
	return _REAL.get_soldier_type(state, type_id)

static func get_player_soldier_summary(state):
	return _REAL.get_player_soldier_summary(state)

static func recruit_soldiers(state, amount):
	_REAL.recruit_soldiers(state, amount)

static func recruit_soldiers_from_current_village(state, amount):
	return _REAL.recruit_soldiers_from_current_village(state, amount)

static func upgrade_soldiers(state, from_type, to_type, count):
	return _REAL.upgrade_soldiers(state, from_type, to_type, count)
