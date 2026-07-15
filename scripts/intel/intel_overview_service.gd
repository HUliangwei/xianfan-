## Intel Overview Service
## 只读：组装情报系统总览数据
## 管理操作必须通过 Foundation.open_feature
class_name IntelOverviewService
extends RefCounted


## 获取情报系统总览摘要
## 返回 Dictionary，包含各子系统数据量统计
static func get_intel_summary() -> Dictionary:
	return {
		"location_count": _count_locations(),
		"town_count": _count_locations_by_type("town"),
		"village_count": _count_locations_by_type("village"),
		"caravan_count": _count_caravans(),
		"npc_count": _count_npcs(),
		"kingdom_count": _count_kingdoms(),
		"family_count": _count_families(),
		"item_count": _count_items(),
		"codex_categories": _get_codex_categories(),
	}


## 获取地点统计
## 返回 Dictionary {total, town, village, discovered}
static func get_location_stats() -> Dictionary:
	if World.state == null:
		return {"total": 0, "town": 0, "village": 0, "discovered": 0}
	var total: int = World.state.locations.size()
	var towns: int = 0
	var villages: int = 0
	var discovered: int = 0
	for loc_id in World.state.locations.keys():
		var loc: Dictionary = World.state.locations[loc_id]
		var loc_type: String = String(loc.get("type", ""))
		if loc_type == "town":
			towns += 1
		elif loc_type == "village":
			villages += 1
		if bool(loc.get("visible", false)):
			discovered += 1
	return {
		"total": total,
		"town": towns,
		"village": villages,
		"discovered": discovered,
	}


## 获取商队统计
## 返回 Dictionary {total, traveling, idle, kingdom, family}
static func get_caravan_stats() -> Dictionary:
	if World.state == null:
		return {"total": 0, "traveling": 0, "idle": 0, "kingdom": 0, "family": 0}
	var caravans: Dictionary = World.get_caravans()
	var total: int = caravans.size()
	var traveling: int = 0
	var idle: int = 0
	var kingdom_count: int = 0
	var family_count: int = 0
	for c_id in caravans:
		var c: Dictionary = caravans[c_id]
		var mode: String = String(c.get("mode", "travel"))
		var c_type: String = String(c.get("caravan_type", "family"))
		if mode == "travel":
			traveling += 1
		else:
			idle += 1
		if c_type == "kingdom":
			kingdom_count += 1
		else:
			family_count += 1
	return {
		"total": total,
		"traveling": traveling,
		"idle": idle,
		"kingdom": kingdom_count,
		"family": family_count,
	}


## 获取 NPC 统计
## 返回 Dictionary {total, discovered}
static func get_npc_stats() -> Dictionary:
	if World.state == null:
		return {"total": 0, "discovered": 0}
	var total: int = World.state.npcs.size()
	var discovered: Array = World.state.flags.get("discovered_npc_ids", [])
	return {
		"total": total,
		"discovered": discovered.size(),
	}


## 获取王国统计
static func get_kingdom_stats() -> Dictionary:
	if World.state == null:
		return {"total": 0}
	return {"total": World.state.kingdoms.size()}


## 获取家族统计
static func get_family_stats() -> Dictionary:
	if World.state == null:
		return {"total": 0}
	return {"total": World.state.families.size()}


## 获取图鉴分类列表
static func _get_codex_categories() -> Array:
	# TODO: 从 codex 数据中提取分类列表
	return ["weapon", "armor", "pet", "spell"]


## 统计地点总数
static func _count_locations() -> int:
	if World.state == null:
		return 0
	return World.state.locations.size()


## 按类型统计地点数
static func _count_locations_by_type(type_name: String) -> int:
	if World.state == null:
		return 0
	var count: int = 0
	for loc_id in World.state.locations.keys():
		var loc: Dictionary = World.state.locations[loc_id]
		if String(loc.get("type", "")) == type_name:
			count += 1
	return count


## 统计商队数
static func _count_caravans() -> int:
	if World.state == null:
		return 0
	return World.get_caravans().size()


## 统计 NPC 数
static func _count_npcs() -> int:
	if World.state == null:
		return 0
	return World.state.npcs.size()


## 统计王国数
static func _count_kingdoms() -> int:
	if World.state == null:
		return 0
	return World.state.kingdoms.size()


## 统计家族数
static func _count_families() -> int:
	if World.state == null:
		return 0
	return World.state.families.size()


## 统计物品数
static func _count_items() -> int:
	if World.state == null:
		return 0
	return World.state.items.size()
