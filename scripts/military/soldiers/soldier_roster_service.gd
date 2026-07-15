class_name SoldierRosterService
extends RefCounted

## 士兵花名册服务
## 提供各来源的士兵列表和汇总

## 获取玩家队伍士兵花名册（Array of {type_id, count, name, config}）
static func get_player_roster(state) -> Array:
	WorldSoldierSystem._ensure_player_soldier_units(state)
	var roster: Array = []
	for unit in state.player_soldier_units:
		var type_id: String = String(unit.get("type_id", ""))
		var count: int = int(unit.get("count", 0))
		if count <= 0:
			continue
		var config: Dictionary = WorldSoldierSystem.get_soldier_type(state, type_id)
		roster.append({
			"type_id": type_id,
			"count": count,
			"name": String(config.get("name", type_id)),
			"config": config,
		})
	return roster

## 获取地点驻军花名册
static func get_garrison_roster(state, location_id: String) -> Array:
	var loc = state.get_location(location_id)
	if loc.is_empty():
		return []
	var garrison = loc.get("garrison", {})
	if not garrison is Dictionary:
		return []
	var soldiers: Dictionary = garrison.get("soldiers", {})
	var roster: Array = []
	for type_id in soldiers:
		var count: int = int(soldiers[type_id])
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

## 获取商队护卫花名册
static func get_caravan_guard_roster(state, caravan_id: String) -> Array:
	if not state.caravans.has(caravan_id):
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

## 获取玩家队伍总人数
static func get_player_total_count(state) -> int:
	var summary: Dictionary = WorldSoldierSystem.get_player_soldier_summary(state)
	var total: int = 0
	for key in summary:
		total = total + int(summary[key])
	return total

## 按面板类型获取士兵字典（type_id -> count），供 MilitaryService 调用
static func get_soldiers_dict(state, panel_type: String, data: Dictionary) -> Dictionary:
	match panel_type:
		"player_team":
			return WorldSoldierSystem.get_player_soldier_summary(state)
		"location_garrison":
			var loc_id: String = String(data.get("location_id", ""))
			var loc = state.get_location(loc_id)
			if loc.is_empty():
				return {}
			var garrison = loc.get("garrison", {})
			if garrison is Dictionary:
				return garrison.get("soldiers", {})
			return {}
		"caravan_guard":
			var cid: String = String(data.get("caravan_id", ""))
			if state.caravans.has(cid):
				return state.caravans[cid].get("guards", {})
			return {}
	return {}
