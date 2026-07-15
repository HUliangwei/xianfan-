extends RefCounted
class_name LifeCycleSystem


## 确保所有NPC的寿命、婚姻、继承等字段初始化
static func ensure_life_marriage_inheritance(state):
	if state.pregnancies.is_empty():
		state.pregnancies = {}
	if state.dead_npcs.is_empty():
		state.dead_npcs = {}
	for npc_id in state.npcs.keys():
		var npc = state.npcs[npc_id]
		if not npc.has("lifespan"):
			npc["lifespan"] = default_lifespan_for_npc(state, String(npc_id), npc)
		if not npc.has("birth_year"):
			npc["birth_year"] = state.current_year - int(npc.get("age", 25))
		if not npc.has("spouse_id"):
			npc["spouse_id"] = ""
		if not npc.has("children"):
			npc["children"] = []
		if not npc.has("parents"):
			npc["parents"] = []
		if not npc.has("spiritual_root"):
			npc["spiritual_root"] = default_spiritual_root_for_npc(state, String(npc_id), npc)
		state.npcs[npc_id] = npc
	ensure_player_default_spouse_family(state)
	for family_id in state.families.keys():
		var family = state.families[family_id]
		if not family.has("heir_npc_id") or String(family.get("heir_npc_id", "")) == "":
			family["heir_npc_id"] = default_heir_for_family(state, family)
		state.families[family_id] = family


## 确保玩家默认配偶与子嗣关系正确
static func ensure_player_default_spouse_family(state):
	if not state.npcs.has("player_001") or not state.npcs.has("npc_player_spouse_001"):
		return
	var player = state.npcs["player_001"]
	var spouse = state.npcs["npc_player_spouse_001"]
	if String(player.get("spouse_id", "")) == "":
		player["spouse_id"] = "npc_player_spouse_001"
	if String(spouse.get("spouse_id", "")) == "":
		spouse["spouse_id"] = "player_001"
	if state.npcs.has("npc_player_child_001"):
		var child_id = "npc_player_child_001"
		var child = state.npcs[child_id]
		child["parents"] = ["player_001", "npc_player_spouse_001"]
		state.npcs[child_id] = child
		for pid in ["player_001", "npc_player_spouse_001"]:
			var parent = player if pid == "player_001" else spouse
			var children = parent.get("children", [])
			if not children.has(child_id):
				children.append(child_id)
			parent["children"] = children
	state.npcs["player_001"] = player
	state.npcs["npc_player_spouse_001"] = spouse


## 为NPC生成默认寿命
static func default_lifespan_for_npc(state, npc_id, npc):
	var historical = {
		"npc_cao_cao_001": 66,
		"npc_liubei_001": 63,
		"npc_sunquan_001": 70,
		"npc_guanyu_001": 58,
		"npc_zhangfei_001": 55,
		"npc_zhuge_liang_001": 53
	}
	if historical.has(String(npc_id)):
		return int(historical[String(npc_id)])
	var base = 62 + int(abs(hash(String(npc_id))) % 24)
	if String(npc.get("spiritual_root", "无灵根")) != "无灵根":
		base += 8
	return base


## 为NPC生成默认灵根
static func default_spiritual_root_for_npc(state, npc_id, npc):
	if String(npc_id) == "player_001":
		return String(state.player_spiritual_root)
	var existing = String(npc.get("spiritual_root", ""))
	if existing != "" and existing != "未定":
		return existing
	var roll = int(abs(hash(String(npc_id))) % 100)
	if roll < 55:
		return "无灵根"
	if roll < 75:
		return "杂灵根"
	if roll < 90:
		return "三灵根"
	if roll < 98:
		return "双灵根"
	return "天灵根"


## 为家族选择默认继承人
static func default_heir_for_family(state, family):
	var members = family.get("members", [])
	var best_id = ""
	var best_age = -1
	for member_id in members:
		var npc = state.npcs.get(String(member_id), {})
		if String(member_id) == "player_001":
			continue
		if String(npc.get("gender", "")) != "男":
			continue
		var age = int(npc.get("age", 0))
		if age > best_age:
			best_age = age
			best_id = String(member_id)
	if best_id == "" and members.size() > 0:
		best_id = String(members[0])
	return best_id


## 每日结算家族生活（怀孕、生育、年度年龄与死亡）
static func settle_daily_family_life(state):
	settle_daily_pregnancies(state)
	settle_daily_births(state)
	if state.current_month == 1 and state.current_day == 1:
		settle_annual_age_and_death(state)


## 每日结算怀孕
static func settle_daily_pregnancies(state):
	var player = state.npcs.get("player_001", {})
	var spouse_id = String(player.get("spouse_id", ""))
	if spouse_id == "":
		return
	if not state.followers.has(spouse_id):
		return
	var pregnancies = state.pregnancies
	if pregnancies.has(spouse_id) or pregnancies.has("player_001"):
		return
	var spouse = state.npcs.get(spouse_id, {})
	var player_gender = String(player.get("gender", "男"))
	var spouse_gender = String(spouse.get("gender", ""))
	if player_gender == spouse_gender:
		return
	if randi() % 1000 < 8:
		var mother_id = spouse_id
		var father_id = "player_001"
		if player_gender == "女":
			mother_id = "player_001"
			father_id = spouse_id
		pregnancies[mother_id] = {"father_id": father_id, "mother_id": mother_id, "days_left": 280}
		state.pregnancies = pregnancies
		EventBus.notice_requested.emit("家族喜讯：%s已有身孕。" % String(state.npcs.get(mother_id, {}).get("name", mother_id)))


## 每日结算生育
static func settle_daily_births(state):
	var pregnancies = state.pregnancies
	var born = []
	for mother_id in pregnancies.keys():
		var pregnancy = pregnancies[mother_id]
		pregnancy["days_left"] = int(pregnancy.get("days_left", 280)) - 1
		if int(pregnancy.get("days_left", 0)) <= 0:
			create_child_from_parents(state, String(pregnancy.get("father_id", "")), String(pregnancy.get("mother_id", "")))
			born.append(String(mother_id))
		else:
			pregnancies[mother_id] = pregnancy
	for mother_id in born:
		pregnancies.erase(mother_id)
	state.pregnancies = pregnancies


## 从父母创建子嗣NPC
static func create_child_from_parents(state, father_id, mother_id):
	var father = state.npcs.get(String(father_id), {})
	var mother = state.npcs.get(String(mother_id), {})
	var family_id = String(father.get("family_id", state.player_family_id))
	if family_id == "":
		family_id = String(mother.get("family_id", state.player_family_id))
	var index = int(state.flags.get("child_counter", 0)) + 1
	state.flags["child_counter"] = index
	var child_id = "npc_child_%04d" % index
	var gender = "男"
	if randi() % 2 == 0:
		gender = "女"
	var child_name = "%s嗣%d" % [String(state.families.get(family_id, {}).get("name", "家族")), index]
	var stats = inherit_child_stats(state, father.get("stats", {}), mother.get("stats", {}), child_id)
	var root = inherit_spiritual_root(state, String(father.get("spiritual_root", "无灵根")), String(mother.get("spiritual_root", "无灵根")), child_id)
	state.npcs[child_id] = {"id": child_id, "name": child_name, "role": "家族后代", "family_id": family_id, "kingdom_id": String(father.get("kingdom_id", mother.get("kingdom_id", ""))), "location_id": String(father.get("location_id", mother.get("location_id", state.current_location_id))), "current_scene": "residence", "age": 0, "birth_year": state.current_year, "gender": gender, "parents": [father_id, mother_id], "children": [], "spouse_id": "", "lifespan": 58 + int(abs(hash(child_id)) % 35), "spiritual_root": root, "stats": stats, "inventory": {}, "relation_to_player": 50, "biography": "由%s与%s所生，能力与灵根继承父母并带有少量变异。" % [String(father.get("name", father_id)), String(mother.get("name", mother_id))]}
	for parent_id in [father_id, mother_id]:
		var parent = state.npcs.get(String(parent_id), {})
		var children = parent.get("children", [])
		if not children.has(child_id):
			children.append(child_id)
		parent["children"] = children
		state.npcs[String(parent_id)] = parent
	var family = state.families.get(family_id, {})
	var members = family.get("members", [])
	if not members.has(child_id):
		members.append(child_id)
	family["members"] = members
	if String(family.get("heir_npc_id", "")) == "":
		family["heir_npc_id"] = child_id
	state.families[family_id] = family
	EventBus.notice_requested.emit("家族添丁：%s出生，灵根：%s。" % [child_name, root])


## 继承子嗣属性（带变异）
static func inherit_child_stats(state, father_stats, mother_stats, seed_text):
	var keys = ["force", "intelligence", "politics", "charisma", "spirit", "riding", "endurance", "stamina"]
	var stats = {}
	for key in keys:
		var avg = int(round((float(father_stats.get(key, 30)) + float(mother_stats.get(key, 30))) / 2.0))
		var mutate = int(abs(hash("%s:%s" % [seed_text, key])) % 15) - 7
		stats[key] = clampi(avg + mutate, 1, 100)
	return stats


## 继承灵根
static func inherit_spiritual_root(state, father_root, mother_root, seed_text):
	if father_root == "无灵根" and mother_root == "无灵根":
		if int(abs(hash(seed_text)) % 100) < 8:
			return "杂灵根"
		return "无灵根"
	if father_root != "无灵根" and mother_root != "无灵根":
		if int(abs(hash(seed_text)) % 100) < 35:
			return father_root
		return mother_root
	if father_root != "无灵根":
		if int(abs(hash(seed_text)) % 100) < 55:
			return father_root
		return "无灵根"
	if int(abs(hash(seed_text)) % 100) < 55:
		return mother_root
	return "无灵根"


## 年度结算年龄与死亡
static func settle_annual_age_and_death(state):
	for npc_id in state.npcs.keys():
		var npc = state.npcs[npc_id]
		if bool(npc.get("dead", false)):
			continue
		npc["age"] = int(npc.get("age", 0)) + 1
		state.npcs[npc_id] = npc
		if int(npc.get("age", 0)) >= int(npc.get("lifespan", 80)):
			mark_npc_dead(state, String(npc_id), "寿终")


## 标记NPC死亡
static func mark_npc_dead(state, npc_id, reason):
	var npc = state.npcs.get(String(npc_id), {})
	if npc.is_empty():
		return
	npc["dead"] = true
	npc["death_year"] = state.current_year
	npc["death_reason"] = reason
	state.npcs[String(npc_id)] = npc
	var dead_npcs = state.dead_npcs
	dead_npcs[String(npc_id)] = {"year": state.current_year, "reason": reason}
	state.dead_npcs = dead_npcs
	if String(npc_id) == "player_001":
		handle_player_death(state)


## 处理玩家死亡，由继承人接掌
static func handle_player_death(state):
	var family = state.get_player_family()
	var heir_id = String(family.get("heir_npc_id", ""))
	if heir_id == "" or not state.npcs.has(heir_id) or bool(state.npcs[heir_id].get("dead", false)):
		EventBus.notice_requested.emit("玩家死亡且没有可用继承人，家族主线结束。")
		state.is_paused = true
		return
	var heir = state.npcs[heir_id]
	state.player_name = String(heir.get("name", heir_id))
	state.player_spiritual_root = String(heir.get("spiritual_root", "无灵根"))
	state.player_cultivation_stage = String(heir.get("cultivation_stage", "凡人"))
	state.personal_money["player"] = int(state.personal_money.get(heir_id, 0))
	heir["id"] = "player_001"
	heir["role"] = "家主"
	state.npcs["player_001"] = heir
	state.npcs.erase(heir_id)
	var members = family.get("members", [])
	for i in range(members.size()):
		if String(members[i]) == heir_id:
			members[i] = "player_001"
	family["members"] = members
	family["head_npc_id"] = "player_001"
	family["heir_npc_id"] = default_heir_for_family(state, family)
	state.families[state.player_family_id] = family
	EventBus.notice_requested.emit("旧主身故，继承人%s接掌家族，游戏继续。" % state.player_name)


## 设置家族继承人
static func set_family_heir(state, family_id, npc_id):
	if state == null:
		return
	var family = state.families.get(String(family_id), {})
	if family.is_empty():
		return
	if not family.get("members", []).has(String(npc_id)):
		EventBus.notice_requested.emit("只能指定本家族成员为继承人。")
		return
	var npc = state.npcs.get(String(npc_id), {})
	if String(npc.get("gender", "")) != "男":
		EventBus.notice_requested.emit("继承人只能从家族男性成员中指定。")
		return
	family["heir_npc_id"] = String(npc_id)
	state.families[String(family_id)] = family
	EventBus.notice_requested.emit("已指定%s为家族继承人。" % String(state.npcs.get(String(npc_id), {}).get("name", npc_id)))
	EventBus.world_state_changed.emit()


## 向NPC求婚
static func propose_marriage(state, npc_id):
	if state == null:
		return
	var npc = state.npcs.get(String(npc_id), {})
	var player = state.npcs.get("player_001", {})
	if npc.is_empty():
		return
	if String(npc.get("gender", "")) == String(player.get("gender", "男")):
		EventBus.notice_requested.emit("当前婚姻原型只支持异性求婚。")
		return
	if String(npc.get("spouse_id", "")) != "" or String(player.get("spouse_id", "")) != "":
		EventBus.notice_requested.emit("已有婚姻关系。")
		return
	if int(npc.get("relation_to_player", 0)) < 60:
		EventBus.notice_requested.emit("关系不足，至少需要60关系才能求婚。")
		return
	npc["spouse_id"] = "player_001"
	player["spouse_id"] = String(npc_id)
	state.npcs[String(npc_id)] = npc
	state.npcs["player_001"] = player
	EventBus.notice_requested.emit("%s接受求婚，双方结为夫妻。" % String(npc.get("name", npc_id)))
	EventBus.world_state_changed.emit()
