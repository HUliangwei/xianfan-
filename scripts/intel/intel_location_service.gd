## Intel Location Service
## 只读：组装情报系统中地点一览数据
## 管理操作必须通过 Foundation.open_feature
class_name IntelLocationService
extends RefCounted


## 获取所有城镇列表（按名称排序）
## 返回 Array[Dictionary]，每项包含：id, name, type, kingdom_id, households, garrison_total
static func get_towns() -> Array:
	if World.state == null:
		return []
	var towns: Array = []
	for loc_id in World.state.locations.keys():
		var loc: Dictionary = World.get_location(String(loc_id))
		if String(loc.get("type", "")) == "town":
			towns.append(_build_location_summary(String(loc_id), loc))
	# 按名称排序
	towns.sort_custom(func(a, b): return String(a.get("name", "")) < String(b.get("name", "")))
	return towns


## 获取指定城镇下属村庄列表
## 返回 Array[Dictionary]
static func get_villages_for_town(town_id: String) -> Array:
	if World.state == null:
		return []
	var villages: Array = []
	for loc_id in World.state.locations.keys():
		var village: Dictionary = World.get_location(String(loc_id))
		if String(village.get("type", "")) == "village":
			# 兼容 nearby_town_id 和 parent_town_id 两种字段
			var parent_id: String = String(village.get("nearby_town_id", ""))
			if parent_id == "":
				parent_id = String(village.get("parent_town_id", ""))
			if parent_id == town_id:
				villages.append(_build_location_summary(String(loc_id), village))
	villages.sort_custom(func(a, b): return String(a.get("name", "")) < String(b.get("name", "")))
	return villages


## 获取地点总览列表（城镇+其下属村庄的树形结构）
## 返回 Array[Dictionary]，每项包含：id, name, type, kingdom_name, households, garrison_total, villages
static func get_location_overview() -> Array:
	if World.state == null:
		return []
	var towns = get_towns()
	var result: Array = []
	for town_summary in towns:
		var entry: Dictionary = town_summary.duplicate(true)
		var town_id: String = String(town_summary.get("id", ""))
		entry["villages"] = get_villages_for_town(town_id)
		result.append(entry)
	return result


## 获取单个地点的详细情报数据（只读）
## 返回 Dictionary，包含地点所有可见信息
static func get_location_detail(location_id: String) -> Dictionary:
	if World.state == null:
		return {}
	var loc: Dictionary = World.get_location(location_id)
	if loc.is_empty():
		return {}
	var kingdom: Dictionary = World.get_kingdom(String(loc.get("kingdom_id", "")))
	var parent_town_id: String = String(loc.get("nearby_town_id", ""))
	if parent_town_id == "":
		parent_town_id = String(loc.get("parent_town_id", ""))
	var parent_town: Dictionary = World.get_location(parent_town_id)
	var detail: Dictionary = loc.get("detail", {})
	return {
		"id": String(loc.get("id", location_id)),
		"name": String(loc.get("name", location_id)),
		"type": String(loc.get("type", "")),
		"kingdom_id": String(loc.get("kingdom_id", "")),
		"kingdom_name": String(kingdom.get("name", "")),
		"parent_town_id": parent_town_id,
		"parent_town_name": String(parent_town.get("name", "")),
		"households": int(loc.get("households", 0)),
		"garrison_total": World.get_location_garrison_total(location_id),
		"market_goods": loc.get("market_goods", {}),
		"tags": loc.get("tags", []),
		"detail": detail,
		"image": String(loc.get("image", "")),
		"position": loc.get("position", [0, 0]),
	}


## 按关键字搜索地点
## 返回匹配的地点总览列表
static func search_locations(keyword: String) -> Array:
	var all = get_location_overview()
	if keyword.strip_edges() == "":
		return all
	var lower_keyword = keyword.strip_edges().to_lower()
	var result: Array = []
	for entry in all:
		if String(entry.get("name", "")).to_lower().find(lower_keyword) >= 0:
			result.append(entry)
	return result


## 构建地点摘要字典
static func _build_location_summary(loc_id: String, loc: Dictionary) -> Dictionary:
	var kingdom: Dictionary = World.get_kingdom(String(loc.get("kingdom_id", "")))
	return {
		"id": loc_id,
		"name": String(loc.get("name", loc_id)),
		"type": String(loc.get("type", "")),
		"kingdom_id": String(loc.get("kingdom_id", "")),
		"kingdom_name": String(kingdom.get("name", "")),
		"households": int(loc.get("households", 0)),
		"garrison_total": World.get_location_garrison_total(loc_id),
	}
