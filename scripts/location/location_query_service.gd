## Location Query Service
## 地点信息查询 — 提供地点数据的各种只读查询方法
## 不包含写操作；税收逻辑归 Economy，驻军归 Military，角色归 Character
class_name LocationQueryService
extends RefCounted


## 获取地点完整数据（只读视图）
static func get_full_location_data(location_id: String) -> Dictionary:
	if World.state == null:
		return {}
	var loc: Dictionary = World.get_location(location_id)
	if loc.is_empty():
		return {}
	return loc.duplicate(true)


## 获取地点名称
static func get_location_name(location_id: String) -> String:
	var loc: Dictionary = World.get_location(location_id)
	return String(loc.get("name", location_id))


## 获取地点类型
static func get_location_type(location_id: String) -> String:
	var loc: Dictionary = World.get_location(location_id)
	return String(loc.get("type", ""))


## 获取地点所属王国
static func get_location_kingdom(location_id: String) -> Dictionary:
	var loc: Dictionary = World.get_location(location_id)
	if loc.is_empty():
		return {}
	var kingdom_id: String = String(loc.get("kingdom_id", ""))
	return World.get_kingdom(kingdom_id)


## 获取地点的上级城镇 ID
static func get_parent_town_id(location_id: String) -> String:
	var loc: Dictionary = World.get_location(location_id)
	# 兼容两种字段名
	var parent_id: String = String(loc.get("nearby_town_id", ""))
	if parent_id == "":
		parent_id = String(loc.get("parent_town_id", ""))
	return parent_id


## 获取地点的产业列表（归 Economy）
## 返回 Array[Dictionary]
static func get_location_industries(location_id: String) -> Array:
	return World.get_industries_for_location(location_id)


## 获取地点的仓库数据（归 Economy）
static func get_location_warehouse(location_id: String) -> Dictionary:
	return World.get_location_warehouse(location_id)


## 获取地点的驻军数据（归 Military）
## 返回 Dictionary {soldiers, max_capacity}
static func get_location_garrison(location_id: String) -> Dictionary:
	if World.state == null:
		return {"soldiers": {}, "max_capacity": 0}
	var loc: Dictionary = World.get_location(location_id)
	if loc.is_empty():
		return {"soldiers": {}, "max_capacity": 0}
	var garrison = loc.get("garrison", 0)
	if garrison is int:
		return {"soldiers": {}, "max_capacity": 0, "legacy_total": garrison}
	if garrison is Dictionary:
		return {
			"soldiers": garrison.get("soldiers", {}),
			"max_capacity": int(garrison.get("max_capacity", 0)),
		}
	return {"soldiers": {}, "max_capacity": 0}


## 获取地点的税收策略（归 Economy）
static func get_location_tax_policy(location_id: String) -> Dictionary:
	return World.get_location_tax_policy(location_id)


## 获取地点的产出配置（归 Economy）
static func get_location_production_profile(location_id: String) -> Dictionary:
	return World.get_location_production_profile(location_id)


## 获取地点粮食总量（归 Economy）
static func get_location_food_total(location_id: String) -> int:
	return World.get_location_food_total(location_id)


## 获取地点位置坐标
static func get_location_position(location_id: String) -> Array:
	var loc: Dictionary = World.get_location(location_id)
	return loc.get("position", [0, 0])


## 获取当前玩家所在地点
static func get_current_location() -> Dictionary:
	return World.get_current_location()


## 获取所有已发现的地点列表
static func get_visible_locations() -> Array:
	return World.get_visible_locations()


## 获取地点的 NPC 列表
static func get_location_npcs(location_id: String) -> Array:
	return World.get_npcs_for_location(location_id)


## 获取地点指定场景的 NPC 列表
static func get_npcs_at_scene(location_id: String, scene_id: String) -> Array:
	return World.get_npcs_at_scene(location_id, scene_id)
