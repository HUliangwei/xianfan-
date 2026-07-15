## 功能路由注册表
## 管理 system_id -> {feature_id -> route} 的两级路由映射
class_name FeatureRouteRegistry
extends RefCounted

const EconomyRoutes = preload("res://scripts/foundation/routes/economy_routes.gd")
const MilitaryRoutes = preload("res://scripts/foundation/routes/military_routes.gd")
const CharacterRoutes = preload("res://scripts/foundation/routes/character_routes.gd")
const LocationRoutes = preload("res://scripts/foundation/routes/location_routes.gd")
const FamilyRoutes = preload("res://scripts/foundation/routes/family_routes.gd")
const KingdomRoutes = preload("res://scripts/foundation/routes/kingdom_routes.gd")
const IntelRoutes = preload("res://scripts/foundation/routes/intel_routes.gd")
const SystemRoutes = preload("res://scripts/foundation/routes/system_routes.gd")
const IncubatorRoutes = preload("res://scripts/foundation/routes/incubator_routes.gd")
const CompanionsRoutes = preload("res://scripts/foundation/routes/companions_routes.gd")
const PlayerRoutes = preload("res://scripts/foundation/routes/player_routes.gd")
const TaskRoutes = preload("res://scripts/foundation/routes/task_routes.gd")
const ChronicleRoutes = preload("res://scripts/foundation/routes/chronicle_routes.gd")

## system_id -> {feature_id -> route_config}
var _routes: Dictionary = {}

func _init() -> void:
	_register_system(&"economy", EconomyRoutes.get_all_routes())
	_register_system(&"military", MilitaryRoutes.get_all_routes())
	_register_system(&"character", CharacterRoutes.get_all_routes())
	_register_system(&"location", LocationRoutes.get_all_routes())
	_register_system(&"family", FamilyRoutes.get_all_routes())
	_register_system(&"kingdom", KingdomRoutes.get_all_routes())
	_register_system(&"intel", IntelRoutes.get_all_routes())
	_register_system(&"system", SystemRoutes.get_all_routes())
	_register_system(&"incubator", IncubatorRoutes.get_all_routes())
	_register_system(&"companions", CompanionsRoutes.get_all_routes())
	_register_system(&"player", PlayerRoutes.get_all_routes())
	_register_system(&"task", TaskRoutes.get_all_routes())
	_register_system(&"chronicle", ChronicleRoutes.get_all_routes())


func _register_system(system_id: StringName, routes: Dictionary) -> void:
	var normalized: Dictionary = {}
	for key in routes:
		var feature_id: String = String(key).split(".")[1] if "." in String(key) else String(key)
		var route_config: Dictionary = routes[key].duplicate(true)
		route_config["full_id"] = key
		normalized[feature_id] = route_config
	_routes[system_id] = normalized


## 检查 system_id 是否存在
func has_system(system_id: StringName) -> bool:
	return _routes.has(system_id)


## 获取某个系统的所有路由
func get_system_routes(system_id: StringName) -> Dictionary:
	return _routes.get(system_id, {})


## 获取指定功能的路由配置
func get_route(system_id: StringName, feature_id: StringName) -> Dictionary:
	var system = _routes.get(system_id, {})
	return system.get(feature_id, {})


## 通过 full_id (e.g. "economy.location_tax") 获取路由
func get_route_by_full_id(full_id: String) -> Dictionary:
	var parts = full_id.split(".", true, 1)
	if parts.size() != 2:
		return {}
	return get_route(parts[0], parts[1])


## 获取所有已注册的 system_id
func get_all_system_ids() -> Array:
	return _routes.keys()


## 获取所有路由的完整列表
func get_all_routes() -> Dictionary:
	var all: Dictionary = {}
	for system_id in _routes:
		var features = _routes[system_id]
		for feature_id in features:
			var route = features[feature_id]
			all[route.get("full_id", String(system_id) + "." + String(feature_id))] = route
	return all
