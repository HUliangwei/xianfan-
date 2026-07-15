## 家族信息查询服务
## 提供家族基本信息的只读查询
## 不包含成员管理（见 FamilyMemberService）和权限判断（见 FamilyPermissionService）
class_name FamilyService
extends RefCounted


## 获取家族数据
static func get_family(state, family_id: String) -> Dictionary:
	if state == null:
		return {}
	return state.families.get(family_id, {})


## 获取玩家家族
static func get_player_family(state) -> Dictionary:
	if state == null:
		return {}
	return state.get_player_family()


## 获取所有家族列表
static func get_all_families(state) -> Dictionary:
	if state == null:
		return {}
	return state.families


## 获取指定王国的所有家族
static func get_families_for_kingdom(state, kingdom_id: String) -> Array:
	var result: Array = []
	if state == null:
		return result
	for family in state.families.values():
		if String(family.get("kingdom_id", "")) == kingdom_id:
			result.append(family)
	return result


## 获取家族名称
static func get_family_name(state, family_id: String) -> String:
	var family: Dictionary = get_family(state, family_id)
	return String(family.get("name", family_id))


## 获取家族门第/称号
static func get_family_title(state, family_id: String) -> String:
	var family: Dictionary = get_family(state, family_id)
	return String(family.get("social_rank", family.get("title", "")))


## 获取家族所属王国
static func get_family_kingdom(state, family_id: String) -> Dictionary:
	var family: Dictionary = get_family(state, family_id)
	var kingdom_id: String = String(family.get("kingdom_id", ""))
	if kingdom_id == "":
		return {}
	return state.kingdoms.get(kingdom_id, {})


## 获取家族资源
static func get_family_resources(state, family_id: String) -> Dictionary:
	var family: Dictionary = get_family(state, family_id)
	return family.get("resources", {})


## 获取家族资金
static func get_family_money(state, family_id: String) -> int:
	var resources: Dictionary = get_family_resources(state, family_id)
	return int(resources.get("money", 0))


## 获取家族粮食
static func get_family_food(state, family_id: String) -> int:
	var resources: Dictionary = get_family_resources(state, family_id)
	return int(resources.get("food", 0))


## 获取家族声望
static func get_family_reputation(state, family_id: String) -> int:
	var resources: Dictionary = get_family_resources(state, family_id)
	return int(resources.get("reputation", 0))


## 获取家族仓库
static func get_family_warehouse(state, family_id: String) -> Dictionary:
	var family: Dictionary = get_family(state, family_id)
	return family.get("warehouse", {})


## 获取家族产业列表
static func get_family_industries(state, family_id: String) -> Array:
	var family: Dictionary = get_family(state, family_id)
	return family.get("industries", [])


## 获取家族住宅列表
static func get_family_residences(state, family_id: String) -> Array:
	var family: Dictionary = get_family(state, family_id)
	return family.get("residences", [])


## 获取家族族规列表
static func get_family_rules(state, family_id: String) -> Array:
	var family: Dictionary = get_family(state, family_id)
	return family.get("rule_cards", [])


## 获取家族外交关系
## other_family_id: 对方家族 ID
static func get_family_diplomacy(state, family_id: String, other_family_id: String) -> Dictionary:
	# TODO: 确认外交关系存储方式后完善
	return {}


## 获取家族经营方向
static func get_family_strategy(state, family_id: String) -> String:
	var family: Dictionary = get_family(state, family_id)
	return String(family.get("strategy", "未记录"))


## 获取家族描述
static func get_family_description(state, family_id: String) -> String:
	var family: Dictionary = get_family(state, family_id)
	return String(family.get("description", ""))


## 获取玩家家族私商商队
## 注意：私商商队实际逻辑在 Economy（caravan 系统），此处只做入口查询
static func get_family_private_caravans(state, family_id: String) -> Array:
	# TODO: 与 CaravanService 集成后完善
	var result: Array = []
	if state == null:
		return result
	for c_id in state.caravans:
		var c: Dictionary = state.caravans[c_id]
		if String(c.get("caravan_type", "")) == "family" and String(c.get("owner_id", "")) == family_id:
			result.append(c)
	return result


## 获取家族拥有的地点列表
static func get_family_owned_locations(state, family_id: String) -> Array:
	var result: Array = []
	if state == null:
		return result
	for loc_id in state.locations:
		var loc: Dictionary = state.locations[loc_id]
		if String(loc.get("owner_family_id", "")) == family_id:
			result.append(loc)
	return result
