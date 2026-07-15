## 家族成员管理服务
## 家族成员查询、继承人、成员列表操作
class_name FamilyMemberService
extends RefCounted


## 获取家族成员列表（member_id 数组）
static func get_member_ids(state, family_id: String) -> Array:
	if state == null:
		return []
	var family: Dictionary = _get_family(state, family_id)
	return family.get("members", [])


## 获取家族成员 NPC 数据列表
static func get_members(state, family_id: String) -> Array:
	var result: Array = []
	var member_ids: Array = get_member_ids(state, family_id)
	for member_id in member_ids:
		var npc: Dictionary = _get_npc(state, String(member_id))
		if not npc.is_empty():
			result.append(npc)
	return result


## 获取家族成员 NPC 数据
static func get_member(state, family_id: String, npc_id: String) -> Dictionary:
	var member_ids: Array = get_member_ids(state, family_id)
	if not member_ids.has(npc_id):
		return {}
	return _get_npc(state, npc_id)


## 获取族长 NPC 数据
static func get_head(state, family_id: String) -> Dictionary:
	if state == null:
		return {}
	var family: Dictionary = _get_family(state, family_id)
	var head_id: String = String(family.get("head_npc_id", ""))
	if head_id == "":
		return {}
	return _get_npc(state, head_id)


## 获取继承人 NPC 数据
static func get_heir(state, family_id: String) -> Dictionary:
	if state == null:
		return {}
	var family: Dictionary = _get_family(state, family_id)
	var heir_id: String = String(family.get("heir_npc_id", ""))
	if heir_id == "":
		return {}
	return _get_npc(state, heir_id)


## 获取继承人 ID
static func get_heir_id(state, family_id: String) -> String:
	if state == null:
		return ""
	var family: Dictionary = _get_family(state, family_id)
	return String(family.get("heir_npc_id", ""))


## 获取符合条件的男性继承人候选列表
static func get_male_heir_candidates(state, family_id: String) -> Array:
	var result: Array = []
	var members: Array = get_members(state, family_id)
	for npc in members:
		if String(npc.get("gender", "")) == "男" and not bool(npc.get("dead", false)):
			result.append(npc)
	return result


## 获取存活的家族成员
static func get_living_members(state, family_id: String) -> Array:
	var result: Array = []
	var members: Array = get_members(state, family_id)
	for npc in members:
		if not bool(npc.get("dead", false)):
			result.append(npc)
	return result


## 获取已故家族成员
static func get_deceased_members(state, family_id: String) -> Array:
	var result: Array = []
	var members: Array = get_members(state, family_id)
	for npc in members:
		if bool(npc.get("dead", false)):
			result.append(npc)
	return result


## 检查 NPC 是否为家族成员
static func is_member(state, family_id: String, npc_id: String) -> bool:
	var member_ids: Array = get_member_ids(state, family_id)
	return member_ids.has(npc_id)


## 检查 NPC 是否为族长
static func is_head(state, family_id: String, npc_id: String) -> bool:
	if state == null:
		return false
	var family: Dictionary = _get_family(state, family_id)
	return String(family.get("head_npc_id", "")) == npc_id


## 检查 NPC 是否为继承人
static func is_heir(state, family_id: String, npc_id: String) -> bool:
	return get_heir_id(state, family_id) == npc_id


## 获取成员关系链（父母、配偶、子女）
## npc_id: 家族成员 NPC ID
## 返回包含 parents, spouse, children 的字典
static func get_member_relations(state, npc_id: String) -> Dictionary:
	var npc: Dictionary = _get_npc(state, npc_id)
	if npc.is_empty():
		return {}
	return {
		"parents": npc.get("parents", []),
		"spouse_id": String(npc.get("spouse_id", "")),
		"children": npc.get("children", []),
	}


## 获取成员详细信息摘要
## 返回包含 name, gender, age, lifespan, spiritual_root, role 等的字典
static func get_member_summary(state, npc_id: String) -> Dictionary:
	var npc: Dictionary = _get_npc(state, npc_id)
	if npc.is_empty():
		return {}
	return {
		"id": String(npc.get("id", "")),
		"name": String(npc.get("name", "")),
		"gender": String(npc.get("gender", "")),
		"age": int(npc.get("age", 0)),
		"lifespan": int(npc.get("lifespan", 0)),
		"spiritual_root": String(npc.get("spiritual_root", "无灵根")),
		"role": String(npc.get("role", "")),
		"dead": bool(npc.get("dead", false)),
	}


## 计算族谱深度（用于族谱图显示）
static func get_genealogy_depth(state, npc_id: String, family_id: String, depth_cache: Dictionary = {}) -> int:
	if depth_cache.has(npc_id):
		return int(depth_cache[npc_id])
	if state == null:
		return 0
	var npc: Dictionary = _get_npc(state, npc_id)
	if npc.is_empty():
		return 0
	var family: Dictionary = _get_family(state, family_id)
	var member_ids: Array = family.get("members", [])
	var depth: int = 0
	for parent_id in npc.get("parents", []):
		if member_ids.has(String(parent_id)):
			depth = max(depth, get_genealogy_depth(state, String(parent_id), family_id, depth_cache) + 1)
	depth_cache[npc_id] = depth
	return depth


## 内部：获取家族
static func _get_family(state, family_id: String) -> Dictionary:
	if state == null:
		return {}
	return state.families.get(family_id, {})


## 内部：获取 NPC
static func _get_npc(state, npc_id: String) -> Dictionary:
	if state == null:
		return {}
	return state.npcs.get(npc_id, {})
