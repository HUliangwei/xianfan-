# Deprecated compatibility wrapper.
# New code must use res://scripts/economy/caravan/caravan_system.gd
# This file will be removed in a future version.
extends RefCounted

const _REAL = preload("res://scripts/economy/caravan/caravan_system.gd")

# 转发所有 public static 方法
static func get_caravans(state):
	return _REAL.get_caravans(state)

static func rob_caravan(state, caravan_id):
	return _REAL.rob_caravan(state, caravan_id)

static func buy_from_caravan(state, caravan_id, item_id, amount):
	return _REAL.buy_from_caravan(state, caravan_id, item_id, amount)

static func can_interact_with_caravan(state, caravan_id):
	return _REAL.can_interact_with_caravan(state, caravan_id)

static func get_caravan_position(state, caravan_id):
	return _REAL.get_caravan_position(state, caravan_id)

static func get_standby_position(state, caravan, index: int = 0):
	return _REAL.get_standby_position(state, caravan, index)

static func ensure_caravan_data_structure(state):
	return _REAL.ensure_caravan_data_structure(state)

static func update_caravans(state, delta):
	return _REAL.update_caravans(state, delta)

static func settle_caravan_trade(state):
	return _REAL.settle_caravan_trade(state)

static func caravan_trade_at_location(state, caravan_id, location_id):
	return _REAL.caravan_trade_at_location(state, caravan_id, location_id)
