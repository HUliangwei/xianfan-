## Location Permission Service
## 地点权限判断 — 判断谁能管理该地点
## 不执行写操作；权限变更通过 Character 服务或 Foundation 完成
class_name LocationPermissionService
extends RefCounted


## 判断指定角色是否可以管理该地点
## character_id 默认为 "player_001"
## 返回 bool
static func can_manage_location(location_id: String, character_id: String = "player_001") -> bool:
	if World.state == null:
		return false
	var loc: Dictionary = World.get_location(location_id)
	if loc.is_empty():
		return false

	# 角色是城主/村长
	if String(loc.get("lord_character_id", "")) == character_id:
		return true
	if String(loc.get("head_character_id", "")) == character_id:
		return true
	# 兼容旧字段
	if String(loc.get("owner_npc_id", "")) == character_id:
		return true
	if String(loc.get("governor_npc_id", "")) == character_id:
		return true

	# 角色的 offices 中有该地点的城主/村长职务
	var npc: Dictionary = World.get_npc(character_id)
	if npc.is_empty():
		return false
	var offices: Array = npc.get("offices", [])
	for office in offices:
		if office is Dictionary:
			if String(office.get("location_id", "")) == location_id:
				var title: String = String(office.get("title", ""))
				if title == "城主" or title == "村长":
					return true
	return false


## 获取地点的管理者角色 ID
## 返回管理者 character_id，如果无管理者则返回空字符串
static func get_location_manager(location_id: String) -> String:
	if World.state == null:
		return ""
	var loc: Dictionary = World.get_location(location_id)
	if loc.is_empty():
		return ""
	var loc_type: String = String(loc.get("type", ""))
	if loc_type == "town":
		var lord_id: String = String(loc.get("lord_character_id", ""))
		if lord_id != "":
			return lord_id
	else:
		var head_id: String = String(loc.get("head_character_id", ""))
		if head_id != "":
			return head_id
	# 兼容旧字段
	var gov_id: String = String(loc.get("governor_npc_id", ""))
	if gov_id != "":
		return gov_id
	return ""


## 获取地点的管理者信息
## 返回 Dictionary {character_id, name, title}，无管理者时返回空字典
static func get_location_manager_info(location_id: String) -> Dictionary:
	var manager_id: String = get_location_manager(location_id)
	if manager_id == "":
		return {}
	var npc: Dictionary = World.get_npc(manager_id)
	var loc_type: String = ""
	if World.state != null:
		var loc: Dictionary = World.get_location(location_id)
		loc_type = String(loc.get("type", ""))
	return {
		"character_id": manager_id,
		"name": String(npc.get("name", manager_id)),
		"title": "城主" if loc_type == "town" else "村长",
	}


## 判断玩家是否可以管理该地点
static func can_player_manage(location_id: String) -> bool:
	return can_manage_location(location_id, "player_001")


## 获取玩家在该地点的权限摘要
## 返回 Dictionary {can_manage, is_lord, manager_info}
static func get_player_permission_summary(location_id: String) -> Dictionary:
	var can_manage: bool = can_player_manage(location_id)
	var manager_id: String = get_location_manager(location_id)
	var is_lord: bool = manager_id == "player_001"
	return {
		"can_manage": can_manage,
		"is_lord": is_lord,
		"manager_id": manager_id,
		"manager_info": get_location_manager_info(location_id),
	}


## 判断地点是否是玩家当前所在地
static func is_player_current_location(location_id: String) -> bool:
	if World.state == null:
		return false
	return String(World.state.current_location_id) == location_id


## 判断角色是否在该地点
static func is_character_at_location(character_id: String, location_id: String) -> bool:
	var npc: Dictionary = World.get_npc(character_id)
	if npc.is_empty():
		return false
	return String(npc.get("location_id", "")) == location_id
