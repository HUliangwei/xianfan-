# Deprecated compatibility wrapper.
# New code must use res://scripts/economy/inventory/inventory_service.gd
# This file will be removed in a future version.
extends RefCounted

const _REAL = preload("res://scripts/economy/inventory/inventory_service.gd")

# 转发所有 public static 方法
static func get_item(state, item_id: String) -> Dictionary:
	return _REAL.get_item(state, item_id)

static func discover_item(state, item_id: String) -> void:
	_REAL.discover_item(state, item_id)

static func is_item_discovered(state, item_id: String) -> bool:
	return _REAL.is_item_discovered(state, item_id)

static func get_codex_entries(state, category: String) -> Array:
	return _REAL.get_codex_entries(state, category)

static func is_codex_discovered(state, entry_id: String) -> bool:
	return _REAL.is_codex_discovered(state, entry_id)

static func discover_codex(state, entry_id: String) -> void:
	_REAL.discover_codex(state, entry_id)

static func get_inventory(state) -> Dictionary:
	return _REAL.get_inventory(state)

static func get_equipment(state) -> Dictionary:
	return _REAL.get_equipment(state)
