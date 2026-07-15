## Location Service
## 地点服务入口 — 统一地点相关只读查询的入口文件
## 写操作通过各子系统服务完成（如 Economy, Military, Character）
class_name LocationService
extends RefCounted


## 获取地点基本信息（只读）
## 返回 Dictionary，包含地点核心属性
static func get_location_info(location_id: String) -> Dictionary:
	if World.state == null:
		return {}
	var loc: Dictionary = World.get_location(location_id)
	if loc.is_empty():
		return {}
	return {
		"id": String(loc.get("id", location_id)),
		"name": String(loc.get("name", location_id)),
		"type": String(loc.get("type", "")),
		"kingdom_id": String(loc.get("kingdom_id", "")),
		"households": int(loc.get("households", 0)),
		"visible": bool(loc.get("visible", false)),
		"position": loc.get("position", [0, 0]),
	}


## 获取地点可用的服务列表
## 返回 Array[Dictionary]，每项包含 service_key, display_name, description
## 用于渲染地点服务面板的按钮列表
static func get_available_services(location_id: String) -> Array:
	if World.state == null:
		return []
	var loc: Dictionary = World.get_location(location_id)
	if loc.is_empty():
		return []
	var loc_type: String = String(loc.get("type", ""))
	var services: Array = []

	# 通用服务
	services.append({
		"service_key": "location_info",
		"display_name": "地点信息",
		"description": "查看%s基本信息" % ("城镇" if loc_type == "town" else "村庄"),
	})

	# 税收服务（归 Economy）
	services.append({
		"service_key": "location_tax",
		"display_name": "地点税收",
		"description": "管理本地税率",
	})

	# 驻军服务（归 Military）
	services.append({
		"service_key": "location_garrison",
		"display_name": "地点驻军",
		"description": "管理地点守军",
	})

	# 仓库服务（归 Economy）
	services.append({
		"service_key": "location_warehouse",
		"display_name": "地点仓库",
		"description": "管理地点库存",
	})

	# 城镇特有：下辖村庄
	if loc_type == "town":
		services.append({
			"service_key": "location_villages",
			"display_name": "下辖村庄",
			"description": "管理城镇下属村庄",
		})

	# 村庄特有：资源点
	if loc_type == "village":
		services.append({
			"service_key": "village_production",
			"display_name": "村庄资源点",
			"description": "配置村庄产出",
		})

	return services


## 获取地点所属角色信息（归 Character）
## 返回 Dictionary {character_id, title}
static func get_location_owner(location_id: String) -> Dictionary:
	if World.state == null:
		return {}
	var loc: Dictionary = World.get_location(location_id)
	if loc.is_empty():
		return {}
	var loc_type: String = String(loc.get("type", ""))
	var character_id: String = ""
	var title: String = ""

	if loc_type == "town":
		character_id = String(loc.get("lord_character_id", ""))
		title = "城主"
	else:
		character_id = String(loc.get("head_character_id", ""))
		title = "村长"

	# 兼容旧字段
	if character_id == "":
		character_id = String(loc.get("governor_npc_id", ""))
		title = String(loc.get("governor_title", title))

	return {
		"character_id": character_id,
		"title": title,
	}


## 获取地点当前状态摘要
static func get_location_status(location_id: String) -> Dictionary:
	if World.state == null:
		return {}
	var loc: Dictionary = World.get_location(location_id)
	if loc.is_empty():
		return {}
	return {
		"garrison_total": World.get_location_garrison_total(location_id),
		"garrison_capacity": World.get_location_garrison_capacity(location_id),
		"treasury": World.get_location_treasury(location_id),
		"food_total": World.get_location_food_total(location_id),
	}
