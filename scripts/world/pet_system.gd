# Deprecated compatibility wrapper.
# New code must use res://scripts/companions/pet_system.gd
# This file will be removed in a future version.
extends RefCounted

const _REAL = preload("res://scripts/companions/pet_system.gd")

# 转发所有 public static 方法
static func get_companions(state) -> Variant:
	return _REAL.get_companions(state)

static func _change_companion_count(state, item_id, delta):
	_REAL._change_companion_count(state, item_id, delta)

static func get_pet_capture_areas(state, location_id = ""):
	return _REAL.get_pet_capture_areas(state, location_id)

static func attempt_pet_capture(state, area_id):
	return _REAL.attempt_pet_capture(state, area_id)

static func get_pet_capture_config(state):
	return _REAL.get_pet_capture_config(state)

static func get_pet_capture_plans(state):
	return _REAL.get_pet_capture_plans(state)

static func get_pet_capture_remaining_this_month(state):
	return _REAL.get_pet_capture_remaining_this_month(state)

static func consume_pet_capture_monthly_count(state):
	return _REAL.consume_pet_capture_monthly_count(state)

static func add_captured_pet(state, item_id, grade = "普通"):
	return _REAL.add_captured_pet(state, item_id, grade)

static func get_pet_instances(state):
	return _REAL.get_pet_instances(state)

static func _build_pet_instance(state, item_id, grade, item):
	return _REAL._build_pet_instance(state, item_id, grade, item)

static func get_pet_instance_price(state, item_id, individual_species_value):
	return _REAL.get_pet_instance_price(state, item_id, individual_species_value)

static func _discover_item(state, item_id):
	_REAL._discover_item(state, item_id)

static func _discover_codex(state, entry_id):
	_REAL._discover_codex(state, entry_id)
