class_name SoldierUpgradeService
extends RefCounted

## 士兵升级服务

## 升级士兵类型
static func upgrade(state, from_type_id: String, to_type_id: String, count: int) -> bool:
	if count <= 0:
		return false
	var summary: Dictionary = WorldSoldierSystem.get_player_soldier_summary(state)
	var available: int = int(summary.get(from_type_id, 0))
	if available < count:
		return false
	WorldSoldierSystem._ensure_player_soldier_units(state)
	var remaining: int = count
	var new_units: Array = []
	for unit in state.player_soldier_units:
		var type_id: String = String(unit.get("type_id", ""))
		if type_id != from_type_id:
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
	state.player_soldier_units.append(WorldSoldierSystem._make_soldier_unit(state, to_type_id, count))
	WorldSoldierSystem._sync_legacy_soldier_count(state)
	EventBus.world_state_changed.emit()
	return true
