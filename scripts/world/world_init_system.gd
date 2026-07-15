class_name WorldInitSystem
extends RefCounted

## 从 world.gd 提取的初始化逻辑
## 所有函数都是 static，第一个参数为 state (WorldState 实例)


static func _ensure_world_expansion(state):
	var env: Dictionary = state.game_environment
	if float(env.get("map_move_speed", 58.0)) > 15.0:
		env["map_move_speed"] = 15.0
	if float(env.get("npc_map_speed", 8.0)) > 30.0:
		env["npc_map_speed"] = 30.0
	if float(env.get("caravan_speed_factor", 0.2)) > 1.0:
		env["caravan_speed_factor"] = 1.0
	state.game_environment = env
	WorldInitSystem._ensure_jiuzhou_kingdoms(state)
	WorldInitSystem._ensure_town_villages(state)
	WorldInitSystem._ensure_family_and_kingdom_warehouses(state)
	WorldInitSystem._ensure_family_rule_cards(state)
	WorldInitSystem._ensure_npc_inventories(state)
	WorldAppearanceSystem.ensure_npc_appearances(state)
	LifeCycleSystem.ensure_life_marriage_inheritance(state)


static func _ensure_jiuzhou_kingdoms(state):
	var specs: Array = [
		{"id": "kingdom_ji_001", "name": "冀州国", "capital": "town_pingyuan_001", "pos": [960, 260]},
		{"id": "kingdom_yan_001", "name": "兖州国", "capital": "town_yanzhou_auto_001", "pos": [895, 430]},
		{"id": "kingdom_qing_001", "name": "青州国", "capital": "town_qingzhou_auto_001", "pos": [1085, 340]},
		{"id": "kingdom_xu_001", "name": "徐州国", "capital": "town_xuzhou_auto_001", "pos": [1100, 470]},
		{"id": "kingdom_yang_001", "name": "扬州国", "capital": "town_yangzhou_auto_001", "pos": [1125, 700]},
		{"id": "kingdom_jing_001", "name": "荆州国", "capital": "town_jingzhou_auto_001", "pos": [790, 650]},
		{"id": "kingdom_yu_001", "name": "豫州国", "capital": "town_heyang_001", "pos": [740, 385]},
		{"id": "kingdom_liang_001", "name": "梁州国", "capital": "town_liangzhou_auto_001", "pos": [430, 610]},
		{"id": "kingdom_yong_001", "name": "雍州国", "capital": "town_yongzhou_auto_001", "pos": [540, 385]}
	]
	var old_map: Dictionary = {"kingdom_pingyuan_001": "kingdom_ji_001", "kingdom_heyang_001": "kingdom_yu_001"}
	for location_id in state.locations.keys():
		var location: Dictionary = state.locations[location_id]
		var old_id: String = String(location.get("kingdom_id", ""))
		if old_map.has(old_id):
			location["kingdom_id"] = old_map[old_id]
			location["kingdom_name"] = WorldInitSystem._jiuzhou_name_for_id(old_map[old_id])
		var auto_kingdom: String = WorldInitSystem._kingdom_for_location_id(String(location_id))
		if auto_kingdom != "":
			location["kingdom_id"] = auto_kingdom
			location["kingdom_name"] = WorldInitSystem._jiuzhou_name_for_id(auto_kingdom)
		state.locations[location_id] = location
	for family_id in state.families.keys():
		var family: Dictionary = state.families[family_id]
		var old_id: String = String(family.get("kingdom_id", ""))
		if old_map.has(old_id):
			family["kingdom_id"] = old_map[old_id]
		state.families[family_id] = family
	for npc_id in state.npcs.keys():
		var npc: Dictionary = state.npcs[npc_id]
		var old_id: String = String(npc.get("kingdom_id", ""))
		if old_map.has(old_id):
			npc["kingdom_id"] = old_map[old_id]
		state.npcs[npc_id] = npc
	WorldInitSystem._spread_locations_for_readability(state)
	var new_kingdoms: Dictionary = {}
	for spec in specs:
		var kid: String = String(spec.get("id", ""))
		var capital_id: String = String(spec.get("capital", ""))
		if not state.locations.has(capital_id):
			WorldInitSystem._create_auto_town(state, capital_id, String(spec.get("name", "")), kid, WorldInitSystem._shift_location_right_up(spec.get("pos", [400, 300])))
		else:
			var capital_location: Dictionary = state.locations[capital_id]
			capital_location["position"] = WorldInitSystem._shift_location_right_up(spec.get("pos", [400, 300]))
			state.locations[capital_id] = capital_location
		var ruler_family_id: String = WorldInitSystem._ensure_kingdom_families(state, kid, String(spec.get("name", "")), capital_id)
		var old_kingdom: Dictionary = state.kingdoms.get(kid, {})
		new_kingdoms[kid] = {
			"id": kid,
			"name": String(spec.get("name", "")),
			"capital_location_id": capital_id,
			"ruler_family_id": ruler_family_id,
			"ruler_npc_id": String(state.families.get(ruler_family_id, {}).get("head_npc_id", "")),
			"cities": WorldInitSystem._locations_for_kingdom(state, kid, "town"),
			"villages": WorldInitSystem._locations_for_kingdom(state, kid, "village"),
			"resources": old_kingdom.get("resources", {"treasury": 8000, "grain": 7000, "troops": 1500}),
			"warehouse": old_kingdom.get("warehouse", {"location_id": capital_id, "storage": {"money": 8000, "food": 7000, "grain": 7000}}),
			"positions": old_kingdom.get("positions", [
				{"title": "州牧", "npc_id": String(state.families.get(ruler_family_id, {}).get("head_npc_id", "")), "salary": 100},
				{"title": "长史", "npc_id": "", "salary": 60},
				{"title": "司马", "npc_id": "", "salary": 60},
				{"title": "从事中郎", "npc_id": "", "salary": 40},
				{"title": "主簿", "npc_id": "", "salary": 30},
				{"title": "功曹", "npc_id": "", "salary": 30}
			]),
			"economy": WorldInitSystem._ensure_kingdom_tax_settings(state, old_kingdom.get("economy", {"tax_rate": 0.1, "trade_policy": "州郡按户收税，保护商路与官仓。"})),
			"politics": old_kingdom.get("politics", {"stability": 55, "public_order": 50, "military_pressure": 35, "current_goal": "巩固州内城镇与商队。"}),
			"description": "%s以州名建国，首都与一般城镇无本质区别，但后续政策卡会优先作用于首都。" % String(spec.get("name", ""))
		}
	state.kingdoms = new_kingdoms


static func _ensure_kingdom_tax_settings(state, economy):
	if not economy.has("head_tax"):
		economy["head_tax"] = int(state.game_environment.get("default_head_tax", 1))
	if not economy.has("land_tax_rate"):
		economy["land_tax_rate"] = 0.04
	if not economy.has("family_tax_rate"):
		economy["family_tax_rate"] = 0.03
	if not economy.has("grain_tax_rate"):
		economy["grain_tax_rate"] = 0.05
	return economy


static func _spread_locations_for_readability(state):
	var positions: Dictionary = {
		"town_changan_historical_001": [555, 355],
		"town_luoyang_historical_001": [760, 405],
		"town_xuchang_historical_001": [820, 500],
		"town_ye_historical_001": [850, 225],
		"town_pingyuan_001": [960, 260],
		"town_heyang_001": [740, 385],
		"town_wancheng_historical_001": [735, 560],
		"town_xiangyang_historical_001": [755, 640],
		"town_jiangling_historical_001": [820, 710],
		"town_chengdu_historical_001": [480, 690],
		"town_hanzhong_historical_001": [560, 570],
		"town_jianye_historical_001": [1135, 720],
		"town_wuchang_historical_001": [900, 720],
		"town_hefei_historical_001": [1020, 610],
		"town_shouchun_historical_001": [960, 560],
		"town_xiapi_historical_001": [1085, 480],
		"town_kuaiji_historical_001": [1260, 785],
		"sect_qingyun_gate_001": [420, 500],
		"village_xianmen_001": [455, 525],
		"mystery_misty_valley_001": [390, 555],
		"village_qingxi_001": [1000, 305],
		"village_heyang_001": [720, 430],
		"village_longzhong_historical_001": [720, 670],
		"village_guandu_historical_001": [830, 430],
		"village_chibi_historical_001": [900, 755],
		"village_dingjunshan_historical_001": [575, 610],
		"village_wuzhangyuan_historical_001": [530, 430],
		"village_bowangpo_historical_001": [755, 585],
		"village_xiaopei_historical_001": [1055, 510],
		"village_maicheng_historical_001": [835, 670],
		"village_yiling_historical_001": [760, 720]
	}
	for location_id in positions.keys():
		if state.locations.has(location_id):
			var location: Dictionary = state.locations[location_id]
			location["position"] = WorldInitSystem._shift_location_right_up(positions[location_id])
			state.locations[location_id] = location


static func _shift_location_right_up(pos):
	return [int(pos[0]), int(pos[1])]


static func _jiuzhou_name_for_id(kingdom_id):
	var names: Dictionary = {"kingdom_ji_001": "冀州国", "kingdom_yan_001": "兖州国", "kingdom_qing_001": "青州国", "kingdom_xu_001": "徐州国", "kingdom_yang_001": "扬州国", "kingdom_jing_001": "荆州国", "kingdom_yu_001": "豫州国", "kingdom_liang_001": "梁州国", "kingdom_yong_001": "雍州国"}
	return String(names.get(String(kingdom_id), String(kingdom_id)))


static func _kingdom_for_location_id(location_id):
	if location_id.contains("ye") or location_id.contains("pingyuan") or location_id.contains("guandu") or location_id.contains("qingxi"):
		return "kingdom_ji_001"
	if location_id.contains("luoyang") or location_id.contains("xuchang") or location_id.contains("heyang"):
		return "kingdom_yu_001"
	if location_id.contains("wancheng") or location_id.contains("xiangyang") or location_id.contains("jiangling") or location_id.contains("longzhong") or location_id.contains("maicheng") or location_id.contains("yiling") or location_id.contains("bowangpo"):
		return "kingdom_jing_001"
	if location_id.contains("chengdu") or location_id.contains("hanzhong") or location_id.contains("dingjunshan"):
		return "kingdom_liang_001"
	if location_id.contains("changan") or location_id.contains("wuzhangyuan"):
		return "kingdom_yong_001"
	if location_id.contains("jianye") or location_id.contains("kuaiji"):
		return "kingdom_yang_001"
	if location_id.contains("wuchang") or location_id.contains("chibi"):
		return "kingdom_jing_001"
	if location_id.contains("hefei") or location_id.contains("shouchun"):
		return "kingdom_yang_001"
	if location_id.contains("xiapi") or location_id.contains("xiaopei"):
		return "kingdom_xu_001"
	return ""


static func _create_auto_town(state, town_id, kingdom_name, kingdom_id, pos):
	state.locations[town_id] = {
		"id": town_id,
		"name": kingdom_name.replace("国", "城"),
		"type": "town",
		"description": "%s首府城镇，承担州内市场、官仓和商队集散功能。" % kingdom_name,
		"background": "res://assets/scenes/town_background.png",
		"position": pos,
		"visible": false,
		"discoverable": true,
		"discovery_radius": 180,
		"households": 520,
		"market_gold": 2600,
		"garrison": {"enabled": true, "soldiers": {}, "max_capacity": 600},
		"grain": 2200,
		"kingdom_id": kingdom_id,
		"kingdom_name": kingdom_name,
		"owner_family_id": "",
		"nearby_town_id": town_id,
		"market_goods": {"grain": 420, "wheat": 180, "herb": 50, "timber": 80, "iron_ore": 20, "wine": 60, "paper": 25},
		"roads": [],
		"tags": ["城镇", "州府", "酒馆"],
		"text_background": "%s首府。城镇、市场、官仓与民居围绕州府展开。" % kingdom_name
	}


static func _ensure_town_villages(state):
	for town_id in state.locations.keys():
		var town: Dictionary = state.locations[town_id]
		if String(town.get("type", "")) != "town":
			continue
		var existing: Array = []
		for loc_id in state.locations.keys():
			var loc: Dictionary = state.locations[loc_id]
			if String(loc.get("type", "")) == "village" and String(loc.get("nearby_town_id", "")) == String(town_id):
				existing.append(String(loc_id))
		while existing.size() < 3:
			var idx: int = existing.size() + 1
			var village_id: String = "village_%s_auto_%d" % [String(town_id).replace("town_", "").replace("_historical", "").replace("_001", ""), idx]
			if state.locations.has(village_id):
				existing.append(village_id)
				continue
			WorldInitSystem._create_auto_village(state, village_id, town, idx)
			existing.append(village_id)


static func _create_auto_village(state, village_id, town, index):
	var town_pos: Array = town.get("position", [400, 300])
	var offsets: Array = [[-55, -35], [62, -28], [0, 62], [-70, 38], [72, 42]]
	var offset: Array = offsets[(int(index) - 1) % offsets.size()]
	state.locations[village_id] = {
		"id": village_id,
		"name": "%s属村%d" % [String(town.get("name", "城镇")), int(index)],
		"type": "village",
		"description": "%s周边村落，为该城镇提供粮食和原材料。" % String(town.get("name", "城镇")),
		"background": "res://assets/scenes/village_background.png",
		"position": [int(town_pos[0]) + int(offset[0]), int(town_pos[1]) + int(offset[1])],
		"visible": false,
		"discoverable": true,
		"discovery_radius": 140,
		"households": 120 + int(index) * 25,
		"market_gold": 320 + int(index) * 60,
		"garrison": {"enabled": true, "soldiers": {}, "max_capacity": 80},
		"grain": 500 + int(index) * 100,
		"kingdom_id": String(town.get("kingdom_id", "")),
		"kingdom_name": String(town.get("kingdom_name", "")),
		"owner_family_id": String(town.get("owner_family_id", "")),
		"nearby_town_id": String(town.get("id", "")),
		"market_goods": {"grain": 120 + int(index) * 30, "wheat": 50 + int(index) * 10, "herb": 12 + int(index) * 5, "timber": 30 + int(index) * 8},
		"roads": [String(town.get("id", ""))],
		"tags": ["村庄", "原材料"],
		"text_background": "围绕%s耕作与采集的村落。" % String(town.get("name", "城镇"))
	}


static func _ensure_kingdom_families(state, kingdom_id, kingdom_name, capital_id):
	var existing: Array = []
	for family_id in state.families.keys():
		if String(state.families[family_id].get("kingdom_id", "")) == String(kingdom_id):
			existing.append(String(family_id))
	while existing.size() < 3:
		var idx: int = existing.size() + 1
		var fid: String = "family_%s_auto_%d" % [String(kingdom_id).replace("kingdom_", "").replace("_001", ""), idx]
		var npc_id: String = "npc_%s_head_auto_%d" % [String(kingdom_id).replace("kingdom_", "").replace("_001", ""), idx]
		if not state.npcs.has(npc_id):
			state.npcs[npc_id] = {"id": npc_id, "name": "%s第%d族长" % [kingdom_name.replace("国", ""), idx], "role": "族长", "family_id": fid, "kingdom_id": kingdom_id, "location_id": capital_id, "current_scene": "town", "age": 36 + idx, "gender": "男", "relation_to_player": 0, "stats": {"force": 30 + idx * 3, "intelligence": 40, "politics": 45, "charisma": 35}, "inventory": {"grain": 5 + idx, "paper": idx}}
		state.families[fid] = {"id": fid, "name": "%s第%d氏" % [kingdom_name.replace("国", ""), idx], "title": "%s家族" % kingdom_name, "kingdom_id": kingdom_id, "head_npc_id": npc_id, "members": [npc_id], "resources": {"money": 900 + idx * 250, "food": 500, "reputation": 20 + idx}, "residences": [capital_id], "warehouse": {"location_id": capital_id, "storage": {"money": 900 + idx * 250, "food": 500, "grain": 500}}, "industries": [], "industry_locations": [capital_id], "social_rank": "州内家族", "strategy": "经营州内仓储、商队和地方关系。", "relations": {}, "description": "%s自动补齐家族，用于保证每国至少三个家族。" % kingdom_name}
		existing.append(fid)
	var ruler: String = existing[0]
	var capital: Dictionary = state.locations.get(capital_id, {})
	capital["owner_family_id"] = ruler
	state.locations[capital_id] = capital
	return ruler


static func _locations_for_kingdom(state, kingdom_id, type_name):
	var ids: Array = []
	for location_id in state.locations.keys():
		if String(state.locations[location_id].get("kingdom_id", "")) == String(kingdom_id) and String(state.locations[location_id].get("type", "")) == String(type_name):
			ids.append(String(location_id))
	return ids


static func _ensure_family_and_kingdom_warehouses(state):
	for family_id in state.families.keys():
		var family: Dictionary = state.families[family_id]
		if not family.has("warehouse"):
			var residence: String = ""
			var residences: Array = family.get("residences", [])
			if residences.size() > 0:
				residence = String(residences[0])
			family["warehouse"] = {"location_id": residence, "storage": {"money": int(family.get("resources", {}).get("money", 0)), "food": int(family.get("resources", {}).get("food", 0)), "grain": int(family.get("resources", {}).get("food", 0))}}
		state.families[family_id] = family
	for kingdom_id in state.kingdoms.keys():
		var kingdom: Dictionary = state.kingdoms[kingdom_id]
		if not kingdom.has("warehouse"):
			kingdom["warehouse"] = {"location_id": String(kingdom.get("capital_location_id", "")), "storage": {"money": int(kingdom.get("resources", {}).get("treasury", 0)), "food": int(kingdom.get("resources", {}).get("grain", 0)), "grain": int(kingdom.get("resources", {}).get("grain", 0))}}
		state.kingdoms[kingdom_id] = kingdom


static func _ensure_family_rule_cards(state):
	for family_id in state.families.keys():
		var family: Dictionary = state.families[family_id]
		if not family.has("rule_cards") or family.get("rule_cards", []).is_empty():
			family["rule_cards"] = [
				{"id": "rule_frugal", "name": "节用持家", "enabled": true, "description": "减少家族日常耗费，但成员个人分润略保守。", "benefit": "家族资金更稳定", "drawback": "成员积极性下降"},
				{"id": "rule_trade", "name": "重商互利", "enabled": true, "description": "鼓励私商、仓储和产业合作。", "benefit": "商队和产业更容易获得支持", "drawback": "家族税负争议增加"},
				{"id": "rule_lineage", "name": "宗法名分", "enabled": true, "description": "强调族长、嫡系和认宗秩序。", "benefit": "认宗、族内职位更稳定", "drawback": "分家冲突更尖锐"}
			]
		state.families[family_id] = family


static func _ensure_npc_inventories(state):
	for npc_id in state.npcs.keys():
		var npc: Dictionary = state.npcs[npc_id]
		if not npc.has("inventory"):
			if String(npc.get("role", "")).contains("商"):
				npc["inventory"] = {"grain": 2, "wine": 1}
			else:
				npc["inventory"] = {"grain": 1}
		state.npcs[npc_id] = npc
