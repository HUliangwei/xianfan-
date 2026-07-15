# Deprecated compatibility wrapper.
# New code must use res://scripts/economy/economy_bridge.gd
# This file will be removed in a future version.
extends RefCounted

const _REAL = preload("res://scripts/economy/economy_bridge.gd")

# 转发所有 public static 方法
static func get_inventory_weight(state):
	return _REAL.get_inventory_weight(state)

static func get_item_base_price(state, item_id):
	return _REAL.get_item_base_price(state, item_id)

static func get_max_carry_weight(state):
	return _REAL.get_max_carry_weight(state)

static func get_player_carried_money(state):
	return _REAL.get_player_carried_money(state)

static func get_local_home_money(state):
	return _REAL.get_local_home_money(state)

static func get_market_player_total_money(state):
	return _REAL.get_market_player_total_money(state)

static func spend_market_player_money(state, amount):
	return _REAL.spend_market_player_money(state, amount)

static func buy_item(state, item_id, amount):
	return _REAL.buy_item(state, item_id, amount)

static func sell_item(state, item_id, amount):
	return _REAL.sell_item(state, item_id, amount)

static func discard_item(state, item_id, amount):
	return _REAL.discard_item(state, item_id, amount)

static func get_total_market_stock(state, item_id):
	return _REAL.get_total_market_stock(state, item_id)

static func get_world_average_stock(state, item_id):
	return _REAL.get_world_average_stock(state, item_id)

static func get_market_price(state, location_id, item_id):
	return _REAL.get_market_price(state, location_id, item_id)

static func get_market_price_breakdown(state, location_id, item_id):
	return _REAL.get_market_price_breakdown(state, location_id, item_id)

static func preview_market_transaction(state, item_id, amount, is_buy):
	return _REAL.preview_market_transaction(state, item_id, amount, is_buy)

static func request_family_money(state, amount):
	return _REAL.request_family_money(state, amount)

static func transfer_player_family_money(state, amount):
	return _REAL.transfer_player_family_money(state, amount)
