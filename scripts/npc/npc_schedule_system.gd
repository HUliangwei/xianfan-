class_name NpcScheduleSystem
extends RefCounted

const NPC_MAP_SPEED = 8.0
const NPC_TRAVEL_INTERVAL_HOURS = 30


static func ensure_npc_runtime(state):
	for npc_id in state.npcs.keys():
		var npc = state.npcs[npc_id]
		if not npc.has("equipment"):
			npc["equipment"] = {"weapon": "", "armor": "", "mount": "", "accessory": ""}
		if not npc.has("spiritual_root"):
			npc["spiritual_root"] = _default_root_for_npc(npc)
		if not npc.has("current_scene"):
			_apply_schedule_to_npc(state, npc, state.current_hour, _absolute_hour(state))
		if not npc.has("map_position"):
			var location = state.locations.get(String(npc.get("location_id", "")), {})
			npc["map_position"] = location.get("position", [420.0, 240.0])
		if not npc.has("target_location_id"):
			npc["target_location_id"] = String(npc.get("location_id", ""))
		if not npc.has("last_scene_change_hour"):
			npc["last_scene_change_hour"] = -99
		if not npc.has("schedule_offset"):
			npc["schedule_offset"] = abs(hash(npc_id)) % 10
		if not npc.has("npc_activity"):
			npc["npc_activity"] = {}
		state.npcs[npc_id] = npc


static func update_npc_positions(state):
	for npc_id in state.npcs.keys():
		var npc = state.npcs[npc_id]
		if String(npc.get("current_scene", "")) == "map" and String(npc.get("target_location_id", "")) != "":
			state.npcs[npc_id] = npc
			continue
		var last_change = int(npc.get("last_scene_change_hour", -99))
		var absolute_hour = _absolute_hour(state)
		var interval = NPC_TRAVEL_INTERVAL_HOURS + int(npc.get("schedule_offset", 0))
		if absolute_hour - last_change >= interval:
			var old_scene = String(npc.get("current_scene", "residence"))
			_apply_schedule_to_npc(state, npc, int(state.current_hour + int(npc.get("schedule_offset", 0))) % 24, absolute_hour)
			if old_scene != String(npc.get("current_scene", "")):
				npc["last_scene_change_hour"] = absolute_hour
				if String(npc.get("current_scene", "")) == "map":
					var location = state.locations.get(String(npc.get("location_id", "")), {})
					npc["map_position"] = location.get("position", npc.get("map_position", [420.0, 240.0]))
					if String(npc.get("target_location_id", "")) == "":
						npc["current_scene"] = "residence"
		state.npcs[npc_id] = npc


static func update_npc_movement(state, delta):
	for npc_id in state.npcs.keys():
		var npc = state.npcs[npc_id]
		if String(npc.get("current_scene", "")) != "map":
			continue
		_ensure_map_target(state, npc)
		var target_location = state.locations.get(String(npc.get("target_location_id", "")), {})
		if target_location.is_empty():
			continue
		var pos_data = npc.get("map_position", target_location.get("position", [420.0, 240.0]))
		var current = Vector2(float(pos_data[0]), float(pos_data[1]))
		var target_data = target_location.get("position", pos_data)
		var target = Vector2(float(target_data[0]), float(target_data[1]))
		var npc_speed = float(state.game_environment.get("npc_map_speed", 8.0))
		var speed = npc_speed * float(state.time_scale) * _get_npc_mount_speed_multiplier(state, npc)
		var next = current.move_toward(target, speed * delta)
		npc["map_position"] = [next.x, next.y]
		if next.distance_to(target) <= 3.0:
			npc["location_id"] = String(target_location.get("id", npc.get("location_id", "")))
			npc["target_location_id"] = ""
			npc["current_scene"] = _arrival_scene_for_activity(npc)
			_resolve_npc_activity_arrival(state, npc, target_location)
		state.npcs[npc_id] = npc


static func get_npcs_at_scene(state, location_id, scene_id):
	var result = []
	for npc in state.npcs.values():
		if String(npc.get("location_id", "")) != location_id:
			continue
		if String(npc.get("current_scene", "residence")) != scene_id:
			continue
		result.append(npc)
	return result


static func _apply_schedule_to_npc(state, npc, hour, absolute_hour):
	var tags = npc.get("tags", [])
	if "玩家" in tags:
		npc["current_scene"] = "player"
		return
	if "酒馆老板" in tags:
		npc["current_scene"] = "tavern"
		return
	if "酒馆NPC" in tags or "流浪者" in tags:
		if hour >= 19 or hour < 1:
			npc["current_scene"] = "tavern"
		elif hour >= 9 and hour < 14 and _should_travel(npc, absolute_hour, 42):
			_assign_purposeful_trip(state, npc)
		else:
			npc["current_scene"] = "residence"
		return
	if hour >= 8 and hour < 13 and _should_travel(npc, absolute_hour, 30):
		_assign_purposeful_trip(state, npc)
	elif hour >= 18 and hour < 22:
		npc["current_scene"] = "tavern"
	else:
		npc["current_scene"] = "residence"


static func _ensure_map_target(state, npc):
	var target_id = String(npc.get("target_location_id", ""))
	if target_id != "" and state.locations.has(target_id):
		return
	_assign_purposeful_trip(state, npc)


static func _assign_purposeful_trip(state, npc):
	var plans = []
	var inspect_targets = _industry_target_locations(state, npc)
	for location_id in inspect_targets:
		plans.append({"type": "inspect_industry", "target_location_id": location_id, "weight": 5})
	for location_id in _other_visible_locations(state, npc):
		plans.append({"type": "tourism", "target_location_id": location_id, "weight": 2})
		plans.append({"type": "visit_family", "target_location_id": location_id, "weight": 3})
	var picked = _weighted_pick(plans)
	if picked.is_empty():
		npc["current_scene"] = "residence"
		npc["target_location_id"] = ""
		npc["npc_activity"] = {}
		return
	npc["current_scene"] = "map"
	npc["target_location_id"] = String(picked.get("target_location_id", ""))
	npc["npc_activity"] = {
		"type": String(picked.get("type", "tourism")),
		"target_location_id": String(picked.get("target_location_id", "")),
		"started_hour": _absolute_hour(state)
	}


static func _industry_target_locations(state, npc):
	var result = []
	var npc_id = String(npc.get("id", ""))
	var family_id = String(npc.get("family_id", ""))
	for industry in state.local_industries.values():
		var shares = industry.get("shares", {})
		if shares.has(npc_id) or (family_id != "" and shares.has(family_id)):
			var location_id = String(industry.get("location_id", ""))
			if location_id != "" and location_id != String(npc.get("location_id", "")) and not result.has(location_id):
				result.append(location_id)
	return result


static func _other_visible_locations(state, npc):
	var candidates = []
	for location in state.locations.values():
		var location_type = String(location.get("type", ""))
		if location_type == "town" or location_type == "village" or location_type == "sect_village":
			if bool(location.get("visible", true)):
				var candidate_id = String(location.get("id", ""))
				if candidate_id != String(npc.get("location_id", "")):
					candidates.append(candidate_id)
	return candidates


static func _resolve_npc_activity_arrival(state, npc, target_location):
	var activity = npc.get("npc_activity", {})
	var activity_type = String(activity.get("type", "tourism"))
	var location_id = String(target_location.get("id", ""))
	var location_name = String(target_location.get("name", location_id))
	var npc_name = String(npc.get("name", "NPC"))
	if activity_type == "inspect_industry":
		_resolve_industry_inspection(state, npc, location_id)
		_add_npc_activity_log(state, "%s抵达%s视察外地产业。" % [npc_name, location_name])
		state.map_messages.append({"location_id": location_id, "text": "%s视察产业" % npc_name, "ttl": 5.0})
	elif activity_type == "visit_family":
		_resolve_family_visit(state, npc, location_id)
		_add_npc_activity_log(state, "%s抵达%s拜访当地家族。" % [npc_name, location_name])
		state.map_messages.append({"location_id": location_id, "text": "%s拜访家族" % npc_name, "ttl": 5.0})
	else:
		_resolve_tourism(state, npc, location_id)
		_add_npc_activity_log(state, "%s抵达%s游历宴饮。" % [npc_name, location_name])
		state.map_messages.append({"location_id": location_id, "text": "%s游历%s" % [npc_name, location_name], "ttl": 5.0})
	npc["npc_activity"] = {}


static func _resolve_industry_inspection(state, npc, location_id):
	var npc_id = String(npc.get("id", ""))
	var family_id = String(npc.get("family_id", ""))
	for industry_id in state.local_industries.keys():
		var industry = state.local_industries[industry_id]
		if String(industry.get("location_id", "")) != location_id:
			continue
		var shares = industry.get("shares", {})
		if shares.has(npc_id) or (family_id != "" and shares.has(family_id)):
			var cost = 8 + randi() % 12
			var money = int(state.personal_money.get(npc_id, 30))
			if money >= cost:
				state.personal_money[npc_id] = money - cost
				industry["expected_scale"] = int(industry.get("expected_scale", industry.get("scale", 0))) + cost * 2
				state.local_industries[industry_id] = industry
			return


static func _resolve_tourism(state, npc, location_id):
	var npc_id = String(npc.get("id", ""))
	state.personal_money[npc_id] = max(0, int(state.personal_money.get(npc_id, 25)) - 5)
	var nearby = []
	for other_id in state.npcs.keys():
		if other_id == npc_id:
			continue
		var other = state.npcs[other_id]
		if String(other.get("location_id", "")) == location_id:
			nearby.append(other_id)
	for other_id in nearby:
		_change_npc_pair_relation(state, npc_id, String(other_id), 1)


static func _resolve_family_visit(state, npc, location_id):
	var family_id = String(npc.get("family_id", ""))
	var target_location = state.locations.get(location_id, {})
	var target_family_id = String(target_location.get("owner_family_id", ""))
	if family_id == "" or target_family_id == "" or family_id == target_family_id:
		return
	var family = state.families.get(family_id, {})
	var relations = family.get("relations", {})
	relations[target_family_id] = clampi(int(relations.get(target_family_id, 0)) + 1, -100, 100)
	family["relations"] = relations
	state.families[family_id] = family
	var target_family = state.families.get(target_family_id, {})
	var target_relations = target_family.get("relations", {})
	target_relations[family_id] = clampi(int(target_relations.get(family_id, 0)) + 1, -100, 100)
	target_family["relations"] = target_relations
	state.families[target_family_id] = target_family


static func _change_npc_pair_relation(state, npc_a, npc_b, delta):
	var relations = state.flags.get("npc_pair_relations", {})
	var ids = [String(npc_a), String(npc_b)]
	ids.sort()
	var key = "%s|%s" % [ids[0], ids[1]]
	relations[key] = clampi(int(relations.get(key, 0)) + int(delta), -100, 100)
	state.flags["npc_pair_relations"] = relations


static func _arrival_scene_for_activity(npc):
	var activity_type = String(npc.get("npc_activity", {}).get("type", "tourism"))
	if activity_type == "tourism":
		return "tavern"
	return "residence"


static func _should_travel(npc, absolute_hour, chance_percent):
	var travel_seed = abs(hash("%s:%d" % [String(npc.get("id", "")), absolute_hour / 24]))
	return travel_seed % 100 < chance_percent


static func _weighted_pick(entries):
	var total = 0
	for entry in entries:
		total += max(0, int(entry.get("weight", 0)))
	if total <= 0:
		return {}
	var roll = randi() % total
	var cursor = 0
	for entry in entries:
		cursor += max(0, int(entry.get("weight", 0)))
		if roll < cursor:
			return entry
	return entries.back()


static func _add_npc_activity_log(state, text):
	var logs = state.flags.get("npc_activity_logs", [])
	logs.push_front({"time": "%d年%d月%d日%02d时" % [state.current_year, state.current_month, state.current_day, state.current_hour], "text": text})
	while logs.size() > 30:
		logs.pop_back()
	state.flags["npc_activity_logs"] = logs


static func _get_npc_mount_speed_multiplier(state, npc):
	var equipment = npc.get("equipment", {})
	var mount_id = String(equipment.get("mount", ""))
	if mount_id == "":
		return 1.0
	var mount = state.items.get(mount_id, {})
	var stats = mount.get("stats", {})
	var speed_bonus = float(stats.get("speed", 0))
	var travel_bonus = float(stats.get("travel", 0))
	var actor_stats = npc.get("stats", {})
	var riding = float(actor_stats.get("riding", 0))
	var riding_factor = 1.0 + riding * 0.025
	return 1.0 + speed_bonus * 0.01 + travel_bonus * 0.02 + riding_factor - 1.0


static func _default_root_for_npc(npc):
	if int(npc.get("stats", {}).get("cultivation", 0)) > 0:
		return "杂灵根"
	return "无灵根"


static func _absolute_hour(state):
	return int(state.current_year) * 360 * 24 + int(state.current_month) * 30 * 24 + int(state.current_day) * 24 + int(state.current_hour)
