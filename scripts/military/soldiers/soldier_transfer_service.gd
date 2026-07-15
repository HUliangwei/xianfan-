class_name SoldierTransferService
extends RefCounted

## 士兵调动验证与执行服务
## 被 MilitaryService 调用

## 检查能否从指定来源调动指定数量的士兵
static func can_move(state, from_type: String, data: Dictionary, soldier_type: String, count: int) -> bool:
	if count <= 0:
		return false
	var available: int = get_available_count(state, from_type, data, soldier_type)
	return available >= count

## 获取指定来源可用的指定兵种数量
static func get_available_count(state, from_type: String, data: Dictionary, soldier_type: String) -> int:
	match from_type:
		"player_team":
			var summary: Dictionary = WorldSoldierSystem.get_player_soldier_summary(state)
			return int(summary.get(soldier_type, 0))
		"location_garrison":
			var loc_id: String = String(data.get("location_id", ""))
			var loc = state.get_location(loc_id)
			if loc.is_empty():
				return 0
			var garrison = loc.get("garrison", {})
			if garrison is Dictionary:
				var soldiers: Dictionary = garrison.get("soldiers", {})
				return int(soldiers.get(soldier_type, 0))
			return 0
		"caravan_guard":
			var caravan_id: String = String(data.get("caravan_id", ""))
			if not state.caravans.has(caravan_id):
				return 0
			var c = state.caravans[caravan_id]
			var guards = c.get("guards", {})
			if guards is Dictionary:
				return int(guards.get(soldier_type, 0))
			return 0
	return 0

## 从指定来源移除士兵
static func remove_from(state, from_type: String, data: Dictionary, soldier_type: String, count: int) -> void:
	match from_type:
		"player_team":
			WorldSoldierSystem._ensure_player_soldier_units(state)
			var remaining: int = count
			var new_units: Array = []
			for unit in state.player_soldier_units:
				var type_id: String = String(unit.get("type_id", ""))
				if type_id != soldier_type:
					new_units.append(unit)
					continue
				var unit_count: int = int(unit.get("count", 0))
				if unit_count <= remaining:
					remaining -= unit_count
				else:
					unit["count"] = unit_count - remaining
					new_units.append(unit)
					remaining = 0
			state.player_soldier_units = new_units
			WorldSoldierSystem._sync_legacy_soldier_count(state)
		"location_garrison":
			var loc_id: String = String(data.get("location_id", ""))
			var loc = state.get_location(loc_id)
			if loc.is_empty():
				return
			var garrison = loc.get("garrison", {})
			if garrison is Dictionary:
				var soldiers: Dictionary = garrison.get("soldiers", {})
				soldiers[soldier_type] = int(soldiers.get(soldier_type, 0)) - count
				if int(soldiers.get(soldier_type, 0)) <= 0:
					soldiers.erase(soldier_type)
				garrison["soldiers"] = soldiers
				loc["garrison"] = garrison
				state.locations[loc_id] = loc
		"caravan_guard":
			var caravan_id: String = String(data.get("caravan_id", ""))
			if not state.caravans.has(caravan_id):
				return
			var c = state.caravans[caravan_id]
			var guards = c.get("guards", {})
			if guards is Dictionary:
				guards[soldier_type] = int(guards.get(soldier_type, 0)) - count
				if int(guards.get(soldier_type, 0)) <= 0:
					guards.erase(soldier_type)
				c["guards"] = guards
				var gp: Dictionary = c.get("guard_plan", {})
				gp["soldiers"] = guards.duplicate()
				gp["soldier_count"] = _count_total_guards(guards)
				c["guard_plan"] = gp
				state.caravans[caravan_id] = c

## 向指定目标添加士兵
static func add_to(state, to_type: String, to_data: Dictionary, soldier_type: String, count: int) -> void:
	match to_type:
		"player_team":
			WorldSoldierSystem._ensure_player_soldier_units(state)
			state.player_soldier_units.append(WorldSoldierSystem._make_soldier_unit(state, soldier_type, count))
			WorldSoldierSystem._sync_legacy_soldier_count(state)
		"location_garrison":
			var loc_id: String = String(to_data.get("location_id", ""))
			var loc = state.get_location(loc_id)
			if loc.is_empty():
				return
			var garrison = loc.get("garrison", {})
			if not garrison is Dictionary:
				garrison = {"enabled": true, "soldiers": {}, "max_capacity": 600}
			var soldiers: Dictionary = garrison.get("soldiers", {})
			soldiers[soldier_type] = int(soldiers.get(soldier_type, 0)) + count
			garrison["soldiers"] = soldiers
			loc["garrison"] = garrison
			state.locations[loc_id] = loc
		"caravan_guard":
			var caravan_id: String = String(to_data.get("caravan_id", ""))
			if not state.caravans.has(caravan_id):
				return
			var c = state.caravans[caravan_id]
			var guards = c.get("guards", {})
			if not guards is Dictionary:
				guards = {}
			guards[soldier_type] = int(guards.get(soldier_type, 0)) + count
			c["guards"] = guards
			var gp: Dictionary = c.get("guard_plan", {})
			gp["soldiers"] = guards.duplicate()
			gp["soldier_count"] = _count_total_guards(guards)
			c["guard_plan"] = gp
			state.caravans[caravan_id] = c
		"disband":
			pass

## 计算护卫总数
static func _count_total_guards(guards: Dictionary) -> int:
	var total: int = 0
	for key in guards:
		total = total + int(guards[key])
	return total
