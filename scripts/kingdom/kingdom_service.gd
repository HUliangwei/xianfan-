class_name KingdomService
extends RefCounted


## ---- 王国经济 ----

static func change_kingdom_tax(state, kingdom_id, tax_key, delta):
	if state == null:
		return
	var kingdom: Dictionary = state.kingdoms.get(String(kingdom_id), {})
	var economy: Dictionary = kingdom.get("economy", {})
	if String(tax_key) == "head_tax":
		economy[tax_key] = max(0, int(economy.get(tax_key, 1)) + int(delta))
	else:
		economy[tax_key] = clamp(float(economy.get(tax_key, 0.0)) + float(delta), 0.0, 0.5)
	kingdom["economy"] = economy
	state.kingdoms[String(kingdom_id)] = kingdom
	EventBus.world_state_changed.emit()


static func transfer_player_kingdom_money(state, kingdom_id, amount):
	if state == null:
		return
	var kingdom: Dictionary = state.kingdoms.get(String(kingdom_id), {})
	var resources: Dictionary = kingdom.get("resources", {})
	var value: int = int(amount)
	if value > 0:
		var granted: int = min(value, int(resources.get("treasury", resources.get("money", 0))))
		resources["treasury"] = int(resources.get("treasury", resources.get("money", 0))) - granted
		state.personal_money["player"] = int(state.personal_money.get("player", 0)) + granted
		if WorldQueryService.is_player_king_of(state, kingdom_id):
			EventBus.notice_requested.emit("已从王国金库调拨%d金币给个人。" % granted)
		else:
			EventBus.notice_requested.emit("已向王国申请%d金币，暂按原型批准。" % granted)
	else:
		var donation: int = min(-value, int(state.personal_money.get("player", 0)))
		state.personal_money["player"] = int(state.personal_money.get("player", 0)) - donation
		resources["treasury"] = int(resources.get("treasury", resources.get("money", 0))) + donation
		EventBus.notice_requested.emit("已向王国金库捐献%d金币。" % donation)
	kingdom["resources"] = resources
	state.kingdoms[String(kingdom_id)] = kingdom
	EventBus.world_state_changed.emit()


static func change_kingdom_position_salary(state, kingdom_id, index, delta):
	if state == null:
		return
	var kingdom: Dictionary = state.kingdoms.get(String(kingdom_id), {})
	var positions: Array = kingdom.get("positions", [])
	var idx: int = int(index)
	if idx < 0 or idx >= positions.size():
		return
	var pos: Dictionary = positions[idx]
	pos["salary"] = max(0, int(pos.get("salary", 20)) + int(delta))
	positions[idx] = pos
	kingdom["positions"] = positions
	state.kingdoms[String(kingdom_id)] = kingdom
	EventBus.world_state_changed.emit()


## ---- 家族分配 ----

static func set_player_family_distribution_ratio(state, ratio):
	state.player_family_distribution_ratio = clamp(float(ratio), 0.0, 1.0)
	EventBus.world_state_changed.emit()


static func change_family_member_distribution(state, npc_id, delta):
	var distribution: Dictionary = state.flags.get("family_member_distribution", {})
	var key: String = String(npc_id)
	distribution[key] = clamp(float(distribution.get(key, 0.0)) + float(delta), 0.0, 1.0)
	state.flags["family_member_distribution"] = distribution
	EventBus.world_state_changed.emit()


## ---- 家族资金 ----

static func request_family_money(state, amount):
	EconomyBridge.request_family_money(state, amount)


static func transfer_player_family_money(state, amount):
	EconomyBridge.transfer_player_family_money(state, amount)


## ---- 外交查询 ----

static func get_family_diplomacy(state, a, b):
	return WorldDiplomacySystem.get_family_diplomacy(state, a, b)


static func get_kingdom_diplomacy(state, a, b):
	return WorldDiplomacySystem.get_kingdom_diplomacy(state, a, b)


## ---- 外交操作 ----

static func apply_family_diplomacy_action(state, a, b, action_name):
	WorldDiplomacySystem.apply_family_diplomacy_action(state, a, b, action_name)


static func apply_kingdom_diplomacy_action(state, a, b, action_name, goods_id = ""):
	WorldDiplomacySystem.apply_kingdom_diplomacy_action(state, a, b, action_name, goods_id)


## ---- 外交内部 ----

static func _spread_kingdom_relation_to_families(state, a, b, delta):
	WorldDiplomacySystem._spread_kingdom_relation_to_families(state, a, b, delta)


static func _family_status_from_value(value):
	return WorldDiplomacySystem._family_status_from_value(value)


static func _kingdom_status_from_value(value):
	return WorldDiplomacySystem._kingdom_status_from_value(value)


static func _add_diplomacy_event(state, kind, text):
	WorldDiplomacySystem._add_diplomacy_event(state, kind, text)


## ---- 队伍 ----

static func invite_npc_to_team(state, npc_id):
	if state == null:
		return
	if not state.followers.has(npc_id):
		state.followers.append(npc_id)
	var npc: Dictionary = state.npcs.get(npc_id, {})
	npc["current_scene"] = "player"
	state.npcs[npc_id] = npc
	EventBus.notice_requested.emit("%s已加入队伍。" % String(npc.get("name", npc_id)))
	EventBus.world_state_changed.emit()
