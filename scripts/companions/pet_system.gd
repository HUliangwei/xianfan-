extends RefCounted
class_name WorldPetSystem


## 获取玩家同伴列表
static func get_companions(state) -> Variant:
	if state == null:
		return {}
	return state.companions


## 修改同伴数量
static func _change_companion_count(state, item_id, delta):
	if state == null:
		return
	var item = state.items.get(item_id, {})
	if not ["pet", "mount"].has(String(item.get("type", ""))):
		return
	var companions = state.companions
	var next_count = int(companions.get(item_id, 0)) + int(delta)
	if next_count <= 0:
		companions.erase(item_id)
	else:
		companions[item_id] = next_count
	state.companions = companions


## 获取宠物捕捉区域
static func get_pet_capture_areas(state, location_id = ""):
	if state == null:
		return []
	var target_location_id = String(location_id)
	if target_location_id == "":
		target_location_id = state.current_location_id
	return PetCaptureSystem.get_capture_areas(state, target_location_id)


## 尝试捕捉宠物
static func attempt_pet_capture(state, area_id):
	if state == null:
		return {}
	var result = PetCaptureSystem.attempt_capture(state, state.current_location_id, String(area_id))
	if bool(result.get("ok", false)) and bool(result.get("success", false)):
		var item_id = String(result.get("item_id", ""))
		var item = state.items.get(item_id, {})
		var item_type = String(item.get("type", ""))
		if item_type == "pet" or item_type == "mount":
			state.inventory[item_id] = int(state.inventory.get(item_id, 0)) + 1
			_change_companion_count(state, item_id, 1)
			_discover_item(state, item_id)
		else:
			state.inventory[item_id] = int(state.inventory.get(item_id, 0)) + 1
			_discover_item(state, item_id)
		_discover_codex(state, String(item.get("codex_id", item_id)))
	var message = String(result.get("message", ""))
	if message != "":
		EventBus.notice_requested.emit(message)
	EventBus.world_state_changed.emit()
	return result


## 获取宠物捕捉配置
static func get_pet_capture_config(state):
	if state == null:
		return {}
	return state.pet_capture_config


## 获取宠物捕捉计划
static func get_pet_capture_plans(state):
	return get_pet_capture_config(state).get("plans", [])


## 获取本月剩余宠物捕捉次数
static func get_pet_capture_remaining_this_month(state):
	if state == null:
		return 0
	var cfg = get_pet_capture_config(state)
	var limit = int(cfg.get("monthly_limit", 3))
	var key = "%d-%02d" % [state.current_year, state.current_month]
	var used_info = state.flags.get("pet_capture_monthly_usage", {})
	return max(0, limit - int(used_info.get(key, 0)))


## 消耗本月宠物捕捉次数
static func consume_pet_capture_monthly_count(state):
	if state == null:
		return false
	var cfg = get_pet_capture_config(state)
	var limit = int(cfg.get("monthly_limit", 3))
	var key = "%d-%02d" % [state.current_year, state.current_month]
	var used_info = state.flags.get("pet_capture_monthly_usage", {})
	var used = int(used_info.get(key, 0))
	if used >= limit:
		return false
	used_info[key] = used + 1
	state.flags["pet_capture_monthly_usage"] = used_info
	return true


## 添加已捕捉的宠物
static func add_captured_pet(state, item_id, grade = "普通"):
	if state == null:
		return {}
	var id = String(item_id)
	if id == "":
		return {}
	var item = state.items.get(id, {})
	var instance = _build_pet_instance(state, id, String(grade), item)
	state.pet_instances.append(instance)
	state.inventory[id] = int(state.inventory.get(id, 0)) + 1
	_change_companion_count(state, id, 1)
	_discover_item(state, id)
	_discover_codex(state, String(item.get("codex_id", id)))
	EventBus.world_state_changed.emit()
	return instance


## 获取宠物实例列表
static func get_pet_instances(state):
	if state == null:
		return []
	return state.pet_instances


## 构建宠物实例数据
static func _build_pet_instance(state, item_id, grade, item):
	var cfg = get_pet_capture_config(state)
	var grade_cfg = cfg.get("grades", {}).get(String(grade), {"multiplier": 1.0, "stat_exp_bonus": 0})
	var multiplier = float(grade_cfg.get("multiplier", 1.0))
	var base_species_value = int(item.get("species_value", item.get("lowest_species_value", cfg.get("min_species_value", 60))))
	var individual_species_value = max(1, int(round(float(base_species_value) * multiplier)))
	var base_stats = item.get("pet_stats", item.get("stats", {}))
	var stats = {}
	for key in ["wisdom", "body", "martial", "riding", "command", "charm"]:
		stats[key] = max(1, int(round(float(base_stats.get(key, 20)) * multiplier)))
	var stat_exp = {}
	for key in stats.keys():
		stat_exp[key] = int(grade_cfg.get("stat_exp_bonus", 0))
	return {
		"id": "pet_%d_%02d_%03d" % [state.current_year, state.current_month, state.pet_instances.size() + 1],
		"item_id": String(item_id),
		"name": String(item.get("name", item_id)),
		"grade": String(grade),
		"species_value": individual_species_value,
		"base_species_value": base_species_value,
		"lowest_species_value": int(item.get("lowest_species_value", cfg.get("min_species_value", 60))),
		"stats": stats,
		"stat_exp": stat_exp,
		"price": get_pet_instance_price(state, String(item_id), individual_species_value),
		"captured_at": "%d年%d月" % [state.current_year, state.current_month]
	}


## 获取宠物实例价格
static func get_pet_instance_price(state, item_id, individual_species_value):
	var item = state.items.get(String(item_id), {})
	var lowest = max(1, int(item.get("lowest_species_value", get_pet_capture_config(state).get("min_species_value", 60))))
	return max(1, int(round(float(EconomySystem.get_item_base_price(state, String(item_id))) * float(individual_species_value) / float(lowest))))


## 内部辅助：发现物品
static func _discover_item(state, item_id):
	var discovered = state.flags.get("discovered_item_ids", [])
	var key = String(item_id)
	if key != "" and not discovered.has(key):
		discovered.append(key)
	state.flags["discovered_item_ids"] = discovered


## 内部辅助：发现图鉴
static func _discover_codex(state, entry_id):
	var discovered = state.flags.get("discovered_codex_ids", [])
	var key = String(entry_id)
	if key != "" and not discovered.has(key):
		discovered.append(key)
	state.flags["discovered_codex_ids"] = discovered
