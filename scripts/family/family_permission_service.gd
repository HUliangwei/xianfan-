## 家族权限判断服务
## 判断玩家或其他角色对家族操作的权限
## 不修改状态，只做只读判断
class_name FamilyPermissionService
extends RefCounted


## 检查是否为玩家家族
static func is_player_family(state, family_id: String) -> bool:
	if state == null:
		return false
	return String(state.player_family_id) == family_id


## 检查 NPC 是否为指定家族的成员
static func is_family_member(state, family_id: String, npc_id: String) -> bool:
	if state == null:
		return false
	var family: Dictionary = state.families.get(family_id, {})
	return family.get("members", []).has(npc_id)


## 检查 NPC 是否为家族族长
static func is_family_head(state, family_id: String, npc_id: String) -> bool:
	if state == null:
		return false
	var family: Dictionary = state.families.get(family_id, {})
	return String(family.get("head_npc_id", "")) == npc_id


## 检查玩家是否为指定家族的族长
static func is_player_family_head(state, family_id: String) -> bool:
	if state == null:
		return false
	if not is_player_family(state, family_id):
		return false
	var family: Dictionary = state.families.get(family_id, {})
	return String(family.get("head_npc_id", "")) == "player_001"


## 检查玩家是否可以管理指定家族
## 条件：玩家是族长，或玩家是该家族成员且无族长
static func can_player_manage_family(state, family_id: String) -> bool:
	if state == null:
		return false
	if not is_player_family(state, family_id):
		return false
	var family: Dictionary = state.families.get(family_id, {})
	var head_id: String = String(family.get("head_npc_id", ""))
	if head_id == "player_001":
		return true
	if head_id == "":
		# 无族长时，玩家作为成员可管理
		return family.get("members", []).has("player_001")
	return false


## 检查是否可以指定继承人
## 条件：族长才能指定继承人，且目标必须是存活的男性家族成员
static func can_set_heir(state, family_id: String, target_npc_id: String) -> bool:
	if state == null:
		return false
	if not can_player_manage_family(state, family_id):
		return false
	var npc: Dictionary = state.npcs.get(target_npc_id, {})
	if npc.is_empty():
		return false
	if not is_family_member(state, family_id, target_npc_id):
		return false
	if String(npc.get("gender", "")) != "男":
		return false
	if bool(npc.get("dead", false)):
		return false
	return true


## 检查是否可以切换族规
## 条件：族长才能切换族规
static func can_toggle_family_rule(state, family_id: String) -> bool:
	return is_player_family_head(state, family_id)


## 检查是否可以执行家族外交操作
## 条件：族长才能执行外交操作
static func can_manage_diplomacy(state, family_id: String) -> bool:
	return is_player_family_head(state, family_id)


## 检查是否可以管理家族资金
## 条件：族长或玩家成员可管理资金
static func can_manage_family_money(state, family_id: String) -> bool:
	if state == null:
		return false
	if not is_player_family(state, family_id):
		return false
	return can_player_manage_family(state, family_id)


## 检查是否可以查看家族信息
## 条件：任何人都可查看公开家族信息
## 未来可扩展：机密信息需要成员身份
static func can_view_family_info(state, family_id: String) -> bool:
	if state == null:
		return false
	return state.families.has(family_id)


## 检查是否可以发起联姻
## 条件：族长才能发起联姻
static func can_propose_marriage(state, family_id: String) -> bool:
	return is_player_family_head(state, family_id)


## 检查是否可以任命家族管家
## 条件：族长才能任命管家
static func can_appoint_steward(state, family_id: String, npc_id: String) -> bool:
	if state == null:
		return false
	if not is_player_family_head(state, family_id):
		return false
	if not is_family_member(state, family_id, npc_id):
		return false
	if bool(state.npcs.get(npc_id, {}).get("dead", false)):
		return false
	return true


## 检查是否可以撤换家族管家
## 条件：族长才能撤换管家
static func can_dismiss_steward(state, family_id: String, npc_id: String) -> bool:
	if state == null:
		return false
	if not is_player_family_head(state, family_id):
		return false
	var npc: Dictionary = state.npcs.get(npc_id, {})
	if npc.is_empty():
		return false
	return String(npc.get("role", "")) == "家族管家"


## 检查 NPC 是否有资格担任管家
## 条件：是家族成员、存活、不是族长
static func is_steward_candidate(state, family_id: String, npc_id: String) -> bool:
	if state == null:
		return false
	if not is_family_member(state, family_id, npc_id):
		return false
	if is_family_head(state, family_id, npc_id):
		return false
	var npc: Dictionary = state.npcs.get(npc_id, {})
	if bool(npc.get("dead", false)):
		return false
	return true


## 获取玩家对家族的操作权限摘要
## 返回包含各权限布尔值的字典
static func get_player_permissions(state, family_id: String) -> Dictionary:
	return {
		"is_player_family": is_player_family(state, family_id),
		"is_head": is_player_family_head(state, family_id),
		"can_manage": can_player_manage_family(state, family_id),
		"can_set_heir": is_player_family_head(state, family_id),
		"can_toggle_rules": can_toggle_family_rule(state, family_id),
		"can_manage_diplomacy": can_manage_diplomacy(state, family_id),
		"can_manage_money": can_manage_family_money(state, family_id),
		"can_view": can_view_family_info(state, family_id),
		"can_propose_marriage": can_propose_marriage(state, family_id),
	}
