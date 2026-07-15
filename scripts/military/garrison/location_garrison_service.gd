class_name LocationGarrisonService
extends RefCounted

## 地点驻军管理服务

## 获取地点驻军总量
static func get_total(state, location_id: String) -> int:
	var loc = state.get_location(location_id)
	if loc.is_empty():
		return 0
	var garrison = loc.get("garrison", {})
	if not garrison is Dictionary:
		return 0
	var soldiers: Dictionary = garrison.get("soldiers", {})
	var total: int = 0
	for key in soldiers:
		total = total + int(soldiers[key])
	return total

## 获取地点驻军士兵字典
static func get_soldiers(state, location_id: String) -> Dictionary:
	var loc = state.get_location(location_id)
	if loc.is_empty():
		return {}
	var garrison = loc.get("garrison", {})
	if not garrison is Dictionary:
		return {}
	return garrison.get("soldiers", {})

## 检查地点驻军是否有指定数量的指定兵种
static func has_soldiers(state, location_id: String, soldier_type: String, count: int) -> bool:
	var soldiers: Dictionary = get_soldiers(state, location_id)
	return int(soldiers.get(soldier_type, 0)) >= count

## 获取地点驻军容量上限
static func get_capacity(state, location_id: String) -> int:
	var loc = state.get_location(location_id)
	if loc.is_empty():
		return 0
	var garrison = loc.get("garrison", {})
	if not garrison is Dictionary:
		return 600
	return int(garrison.get("max_capacity", 600))

## 获取地点驻军容量使用率描述
static func get_capacity_text(state, location_id: String) -> String:
	var total: int = get_total(state, location_id)
	var cap: int = get_capacity(state, location_id)
	return "%d/%d" % [total, cap]
