class_name PetCaptureSystem
extends RefCounted


static func get_capture_areas(state, location_id):
	var location = state.locations.get(location_id, {})
	var location_type = String(location.get("type", ""))
	if location_type != "village" and location_type != "sect_village":
		return []
	var tags = location.get("tags", [])
	var areas = state.pet_capture_config.get("areas", []).duplicate(true)
	if tags.has("灵脉传闻") or location_type == "sect_village":
		for area in areas:
			var bonus = area.get("spirit_bonus_encounters", [])
			for entry in bonus:
				area["encounters"].append(entry)
	return areas


static func attempt_capture(state, location_id, area_id):
	var areas = get_capture_areas(state, location_id)
	var selected_area = {}
	for area in areas:
		if String(area.get("id", "")) == area_id:
			selected_area = area
			break
	if selected_area.is_empty():
		return {"ok": false, "message": "这里暂时没有可抓捕的宠物或坐骑。"}
	if int(state.player_vitality) < 8:
		return {"ok": false, "message": "体力不足，至少需要 8 点体力。"}
	state.player_vitality = max(0, int(state.player_vitality) - 8)
	var encounter = _weighted_pick(selected_area.get("encounters", []))
	if encounter.is_empty():
		return {"ok": false, "message": "你搜索了一阵，没有发现合适的踪迹。"}
	var item_id = String(encounter.get("item_id", ""))
	var item = state.items.get(item_id, {})
	if item.is_empty():
		return {"ok": false, "message": "遭遇配置缺少商品：%s" % item_id}
	var stats = state.npcs.get("player_001", {}).get("stats", {})
	var rarity = String(encounter.get("rarity", item.get("rarity", "common")))
	var chance = float(encounter.get("base_chance", 0.35))
	chance *= _rarity_capture_modifier(rarity)
	var charm = float(stats.get("charm", stats.get("charisma", 40)))
	chance *= 1.0 + float(stats.get("endurance", 45)) * 0.006 + float(stats.get("intelligence", 45)) * 0.004 + charm * 0.004
	chance = clamp(chance, 0.02, 0.85)
	var success = randf() <= chance
	return {
		"ok": true,
		"success": success,
		"item_id": item_id,
		"item_name": String(item.get("name", item_id)),
		"rarity": rarity,
		"chance": chance,
		"area_name": String(selected_area.get("name", area_id)),
		"message": _result_message(success, item, rarity, chance)
	}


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


static func _rarity_capture_modifier(rarity):
	match rarity:
		"rare":
			return 0.65
		"legendary":
			return 0.22
		"uncommon":
			return 0.82
		_:
			return 1.0


static func _result_message(success, item, rarity, chance):
	var name = String(item.get("name", "目标"))
	var rarity_name = _rarity_name(rarity)
	if success:
		return "捕获成功：%s（%s）。本次成功率 %.0f%%。" % [name, rarity_name, chance * 100.0]
	return "%s受惊逃走了（%s）。本次成功率 %.0f%%。" % [name, rarity_name, chance * 100.0]


static func _rarity_name(rarity):
	match rarity:
		"rare":
			return "优良"
		"legendary":
			return "稀世"
		"uncommon":
			return "精巧"
		_:
			return "普通"
