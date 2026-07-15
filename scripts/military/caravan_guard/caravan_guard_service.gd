class_name MilitaryCaravanGuardService
extends RefCounted

## 商队护卫管理服务（军事模块）
## 提供商队护卫与驻军之间的调动接口

## 获取商队护卫花名册
static func get_guard_roster(state, caravan_id: String) -> Array:
	if state == null or not state.caravans.has(caravan_id):
		return []
	var c = state.caravans[caravan_id]
	var guards = c.get("guards", {})
	if not guards is Dictionary:
		return []
	var roster: Array = []
	for type_id in guards:
		var count: int = int(guards[type_id])
		if count <= 0:
			continue
		var config: Dictionary = WorldSoldierSystem.get_soldier_type(state, String(type_id))
		roster.append({
			"type_id": String(type_id),
			"count": count,
			"name": String(config.get("name", String(type_id))),
			"config": config,
		})
	return roster

## 获取商队护卫士兵字典
static func get_guards_dict(state, caravan_id: String) -> Dictionary:
	if state == null or not state.caravans.has(caravan_id):
		return {}
	var c = state.caravans[caravan_id]
	var guards = c.get("guards", {})
	if guards is Dictionary:
		return guards
	return {}

## 获取商队护卫总数
static func get_guard_total(state, caravan_id: String) -> int:
	var guards: Dictionary = get_guards_dict(state, caravan_id)
	var total: int = 0
	for key in guards:
		total = total + int(guards[key])
	return total

## 将商队护卫归还到指定地点驻军
static func return_guards_to_garrison(state, caravan_id: String, location_id: String) -> bool:
	if state == null or not state.caravans.has(caravan_id):
		return false
	var c = state.caravans[caravan_id]
	var guards: Dictionary = c.get("guards", {})
	if guards.is_empty():
		return true
	var loc = state.get_location(location_id)
	if loc.is_empty():
		return false
	var garrison = loc.get("garrison", {})
	if not garrison is Dictionary:
		garrison = {"enabled": true, "soldiers": {}, "max_capacity": 600}
	var soldiers: Dictionary = garrison.get("soldiers", {})
	for gtype in guards:
		soldiers[gtype] = int(soldiers.get(gtype, 0)) + int(guards[gtype])
	garrison["soldiers"] = soldiers
	loc["garrison"] = garrison
	state.locations[location_id] = loc
	# 清空商队护卫
	c["guards"] = {}
	var gp: Dictionary = c.get("guard_plan", {})
	gp["soldiers"] = {}
	gp["soldier_count"] = 0
	c["guard_plan"] = gp
	state.caravans[caravan_id] = c
	EventBus.world_state_changed.emit()
	return true

## 从商队护卫中移除指定数量的士兵
static func remove_soldiers(state, caravan_id: String, soldier_type: String, count: int) -> bool:
	if state == null or not state.caravans.has(caravan_id):
		return false
	if count <= 0:
		return false
	var c = state.caravans[caravan_id]
	var guards: Dictionary = c.get("guards", {})
	if not guards is Dictionary:
		return false
	var available: int = int(guards.get(soldier_type, 0))
	if available < count:
		return false
	guards[soldier_type] = available - count
	if int(guards.get(soldier_type, 0)) <= 0:
		guards.erase(soldier_type)
	c["guards"] = guards
	var gp: Dictionary = c.get("guard_plan", {})
	gp["soldiers"] = guards.duplicate()
	var total: int = 0
	for stype in guards:
		total = total + int(guards[stype])
	gp["soldier_count"] = total
	c["guard_plan"] = gp
	state.caravans[caravan_id] = c
	EventBus.world_state_changed.emit()
	return true

## 向商队护卫中添加指定数量的士兵
static func add_soldiers(state, caravan_id: String, soldier_type: String, count: int) -> bool:
	if state == null or not state.caravans.has(caravan_id):
		return false
	if count <= 0:
		return false
	var c = state.caravans[caravan_id]
	var guards: Dictionary = c.get("guards", {})
	if not guards is Dictionary:
		guards = {}
	guards[soldier_type] = int(guards.get(soldier_type, 0)) + count
	c["guards"] = guards
	var gp: Dictionary = c.get("guard_plan", {})
	gp["soldiers"] = guards.duplicate()
	var total: int = 0
	for stype in guards:
		total = total + int(guards[stype])
	gp["soldier_count"] = total
	c["guard_plan"] = gp
	state.caravans[caravan_id] = c
	EventBus.world_state_changed.emit()
	return true
