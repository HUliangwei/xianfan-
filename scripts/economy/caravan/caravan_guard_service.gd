class_name CaravanGuardService
extends RefCounted

## 获取商队护卫数据
static func get_guards(state, caravan_id: String) -> Dictionary:
	if state == null or not state.caravans.has(caravan_id):
		return {}
	var c = state.caravans[caravan_id]
	return c.get("guards", {})

## 设置商队护卫
static func set_guards(state, caravan_id: String, soldier_type: String, count: int) -> void:
	if state == null or not state.caravans.has(caravan_id):
		return
	var c = state.caravans[caravan_id]
	c["guards"] = {soldier_type: count}
	var gp: Dictionary = c.get("guard_plan", {})
	gp["soldier_type_id"] = soldier_type
	gp["soldier_count"] = count
	c["guard_plan"] = gp
	state.caravans[caravan_id] = c
	EventBus.world_state_changed.emit()

## 从出发地驻军调派护卫
static func assign_from_location_garrison(state, caravan_id: String, location_id: String, soldier_type: String, count: int) -> bool:
	var loc = state.get_location(location_id)
	if loc.is_empty():
		return false
	var garrison = loc.get("garrison", {})
	if not garrison is Dictionary:
		return false
	var soldiers: Dictionary = garrison.get("soldiers", {})
	var available: int = int(soldiers.get(soldier_type, 0))
	if available < count:
		return false
	soldiers[soldier_type] = available - count
	garrison["soldiers"] = soldiers
	loc["garrison"] = garrison
	state.locations[location_id] = loc
	set_guards(state, caravan_id, soldier_type, count)
	return true

## 将商队护卫归还地点驻军
static func return_to_location_garrison(state, caravan_id: String, location_id: String) -> void:
	var c = state.caravans[caravan_id]
	var guards: Dictionary = c.get("guards", {})
	var loc = state.get_location(location_id)
	if loc.is_empty():
		return
	var garrison = loc.get("garrison", {})
	if not garrison is Dictionary:
		garrison = {"soldiers": {}, "max_capacity": 100}
	var soldiers: Dictionary = garrison.get("soldiers", {})
	for gtype in guards:
		soldiers[gtype] = int(soldiers.get(gtype, 0)) + int(guards[gtype])
	garrison["soldiers"] = soldiers
	loc["garrison"] = garrison
	state.locations[location_id] = loc
	c["guards"] = {}
	var gp: Dictionary = c.get("guard_plan", {})
	gp["soldier_count"] = 0
	c["guard_plan"] = gp
	state.caravans[caravan_id] = c
	EventBus.world_state_changed.emit()
