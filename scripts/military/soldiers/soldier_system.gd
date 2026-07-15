extends RefCounted
class_name WorldSoldierSystem


## 确保玩家士兵单位已初始化
static func _ensure_player_soldier_units(state):
	if state == null:
		return
	if state.player_soldier_units.is_empty() and int(state.player_soldiers) > 0:
		state.player_soldier_units.append(_make_soldier_unit(state, "villager", int(state.player_soldiers)))
		_sync_legacy_soldier_count(state)
	state.player_morale = clampi(int(state.player_morale), 0, 100)


## 创建士兵单位
static func _make_soldier_unit(state, type_id, count):
	var t = get_soldier_type(state, type_id)
	return {
		"id": "unit_%d_%d" % [Time.get_ticks_msec(), randi() % 9999],
		"type_id": String(type_id),
		"count": max(0, int(count)),
		"hp_per_soldier": int(t.get("hp", 35)),
		"martial": int(t.get("martial", 10)),
		"morale": int(state.player_morale),
		"leader_id": "player_001",
		"locked_equipment": t.get("equipment", []),
		"cultivator_ready": bool(t.get("cultivator_ready", false))
	}


## 同步旧版士兵数量
static func _sync_legacy_soldier_count(state):
	var total = 0
	for unit in state.player_soldier_units:
		total += int(unit.get("count", 0))
	state.player_soldiers = total


## 获取兵种定义
static func get_soldier_type(state, type_id):
	if state == null:
		return {}
	return state.soldier_config.get("types", {}).get(String(type_id), {})


## 获取玩家士兵汇总
static func get_player_soldier_summary(state):
	_ensure_player_soldier_units(state)
	var result = {}
	for unit in state.player_soldier_units:
		var type_id = String(unit.get("type_id", "villager"))
		result[type_id] = int(result.get(type_id, 0)) + int(unit.get("count", 0))
	return result


## 招募士兵
static func recruit_soldiers(state, amount):
	if state == null:
		return
	recruit_soldiers_from_current_village(state, amount)


## 从当前村庄招募士兵
static func recruit_soldiers_from_current_village(state, amount):
	if state == null:
		return false
	var location = state.get_location(state.current_location_id)
	if location.is_empty():
		location = {}
	if String(location.get("type", "")) != "village" and String(location.get("type", "")) != "sect_village":
		EventBus.notice_requested.emit("只能在村庄招募初始士兵。")
		return false
	var count = max(0, int(amount))
	var cfg = state.soldier_config.get("recruit", {})
	var cost = count * int(cfg.get("village_recruit_cost", 18))
	var households_cost = count * int(cfg.get("households_per_soldier", 1))
	if int(state.personal_money.get("player", 0)) < cost:
		EventBus.notice_requested.emit("个人资金不足，无法招募士兵。")
		return false
	if int(location.get("households", 0)) < households_cost:
		EventBus.notice_requested.emit("村庄户数不足，无法继续招募。")
		return false
	state.personal_money["player"] = int(state.personal_money.get("player", 0)) - cost
	location["households"] = max(0, int(location.get("households", 0)) - households_cost)
	location["market_gold"] = int(location.get("market_gold", 0)) + cost
	state.locations[String(location.get("id", state.current_location_id))] = location
	state.player_soldier_units.append(_make_soldier_unit(state, "villager", count))
	_sync_legacy_soldier_count(state)
	EventBus.notice_requested.emit("已从%s招募村民兵%d名，花费%d金币，村庄户数-%d，金币进入村庄市集。" % [String(location.get("name", "村庄")), count, cost, households_cost])
	EventBus.world_state_changed.emit()
	return true


## 升级士兵
static func upgrade_soldiers(state, from_type, to_type, count):
	_ensure_player_soldier_units(state)
	var from_def = get_soldier_type(state, from_type)
	var to_def = get_soldier_type(state, to_type)
	if from_def.is_empty() or to_def.is_empty() or not from_def.get("can_upgrade_to", []).has(String(to_type)):
		EventBus.notice_requested.emit("该兵种不能这样升级。")
		return false
	var amount = max(1, int(count))
	var available = int(get_player_soldier_summary(state).get(String(from_type), 0))
	amount = min(amount, available)
	var cost = amount * int(to_def.get("upgrade_cost", 50))
	if amount <= 0:
		EventBus.notice_requested.emit("没有可升级士兵。")
		return false
	if int(state.personal_money.get("player", 0)) < cost:
		EventBus.notice_requested.emit("金币不足，升级需要%d。" % cost)
		return false
	state.personal_money["player"] = int(state.personal_money.get("player", 0)) - cost
	var remaining = amount
	for unit in state.player_soldier_units:
		if remaining <= 0:
			break
		if String(unit.get("type_id", "")) != String(from_type):
			continue
		var take = min(remaining, int(unit.get("count", 0)))
		unit["count"] = int(unit.get("count", 0)) - take
		remaining -= take
	state.player_soldier_units = state.player_soldier_units.filter(func(u): return int(u.get("count", 0)) > 0)
	state.player_soldier_units.append(_make_soldier_unit(state, String(to_type), amount))
	_sync_legacy_soldier_count(state)
	EventBus.notice_requested.emit("已将%d名%s升级为%s，花费%d金币。装备锁定为：%s。" % [amount, String(from_def.get("name", from_type)), String(to_def.get("name", to_type)), cost, "、".join(to_def.get("equipment", []))])
	EventBus.world_state_changed.emit()
	return true
