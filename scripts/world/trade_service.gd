# Deprecated compatibility wrapper.
# New code must use res://scripts/economy/trade/trade_service.gd
# This file will be removed in a future version.
extends RefCounted

const _REAL = preload("res://scripts/economy/trade/trade_service.gd")

# 转发所有 public static 方法
static func equip_item(state, item_id):
	_REAL.equip_item(state, item_id)

static func unequip_item(state, slot):
	_REAL.unequip_item(state, slot)
