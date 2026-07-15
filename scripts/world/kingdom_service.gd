# Deprecated compatibility wrapper.
# New code must use res://scripts/kingdom/kingdom_service.gd
# This file will be removed in a future version.
extends RefCounted

const _REAL = preload("res://scripts/kingdom/kingdom_service.gd")

# 转发所有 public static 方法
static func change_kingdom_tax(state, kingdom_id, tax_key, delta):
	_REAL.change_kingdom_tax(state, kingdom_id, tax_key, delta)

static func transfer_player_kingdom_money(state, kingdom_id, amount):
	_REAL.transfer_player_kingdom_money(state, kingdom_id, amount)

static func change_kingdom_position_salary(state, kingdom_id, index, delta):
	_REAL.change_kingdom_position_salary(state, kingdom_id, index, delta)

static func set_player_family_distribution_ratio(state, ratio):
	_REAL.set_player_family_distribution_ratio(state, ratio)

static func change_family_member_distribution(state, npc_id, delta):
	_REAL.change_family_member_distribution(state, npc_id, delta)

static func request_family_money(state, amount):
	_REAL.request_family_money(state, amount)

static func transfer_player_family_money(state, amount):
	_REAL.transfer_player_family_money(state, amount)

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

static func invite_npc_to_team(state, npc_id):
	_REAL.invite_npc_to_team(state, npc_id)
