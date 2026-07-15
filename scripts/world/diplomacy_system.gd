# Deprecated compatibility wrapper.
# New code must use res://scripts/kingdom/diplomacy_system.gd
# This file will be removed in a future version.
extends RefCounted

const _REAL = preload("res://scripts/kingdom/diplomacy_system.gd")

# 转发所有 public static 方法
static func relation_key(a, b):
	return _REAL.relation_key(a, b)

static func get_family_diplomacy(state, a, b):
	return _REAL.get_family_diplomacy(state, a, b)

static func get_kingdom_diplomacy(state, a, b):
	return _REAL.get_kingdom_diplomacy(state, a, b)

static func apply_family_diplomacy_action(state, a, b, action_name):
	_REAL.apply_family_diplomacy_action(state, a, b, action_name)

static func apply_kingdom_diplomacy_action(state, a, b, action_name, goods_id = ""):
	_REAL.apply_kingdom_diplomacy_action(state, a, b, action_name, goods_id)

static func _spread_kingdom_relation_to_families(state, a, b, delta):
	_REAL._spread_kingdom_relation_to_families(state, a, b, delta)

static func _family_status_from_value(value):
	return _REAL._family_status_from_value(value)

static func _kingdom_status_from_value(value):
	return _REAL._kingdom_status_from_value(value)

static func _add_diplomacy_event(state, kind, text):
	_REAL._add_diplomacy_event(state, kind, text)

static func _get_display_date(state):
	return _REAL._get_display_date(state)
