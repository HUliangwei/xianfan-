class_name WorldState
extends RefCounted

const GameParamService = preload("res://scripts/foundation/core_features/environment/game_param_service.gd")

var version = 1
var current_year = 184
var current_month = 1
var current_day = 1
var current_hour = 8
var current_location_id = "town_pingyuan_001"
var player_family_id = "family_player_001"
var player_name = "许玄"
var player_spiritual_root = "五行杂灵根"
var player_cultivation_stage = "凡人"
var time_scale = 1
var is_paused = true
var is_staying_at_location = false
var stay_location_id = ""
var stay_started_day = 0
var player_map_position = [420.0, 240.0]
var target_location_id = ""

var locations = {}
var npcs = {}
var families = {}
var kingdoms = {}
var industries = {}
var items = {}
var codex_entries = {}
var flags = {}
var family_relations = {}
var kingdom_relations = {}
var game_environment = {}
var pregnancies = {}
var dead_npcs = {}
var chronicle_records = []
var player_home_location_id = "town_pingyuan_001"
var player_homes = {
	"town_pingyuan_001": {"owner_family_id": "family_player_001", "storage": {"money": 300, "food": 300, "grain": 50}, "treasury": 0, "level": 1}
}
var player_vitality = 80
var home_storage = {"money": 300, "food": 300}
var inventory = {"grain": 20, "herb": 5}
var equipment = {"weapon": "", "armor": "", "mount": "", "accessory": ""}
var companions = {}
var pet_instances = []
var pet_capture_config = {}
var appearance_config = {}
var portrait_model_map = {}
var sprite_sheet_config = {}
var caravans = {}
var auction_listings = {}
var local_industries = {}
var common_investor_treasury = 2000
var npc_dialogue_history = {}
var item_sink = {}
var personal_money = {}
var player_family_distribution_ratio = 0.35
var map_messages = []
var followers = []
var player_soldiers = 0
var soldier_config = {}
var player_soldier_units = []
var player_morale = 80
var ai_prompts = {}


func setup_from_data(data, config = {}):
	locations = _array_to_dictionary(data.get("locations", []))
	npcs = _array_to_dictionary(data.get("npcs", []))
	for npc_id in npcs.keys():
		var npc = npcs[npc_id]
		if not npc.has("equipment"):
			npc["equipment"] = {"weapon": "", "armor": "", "mount": "", "accessory": ""}
		if not npc.has("spiritual_root"):
			npc["spiritual_root"] = "无灵根"
		if not npc.has("model"):
			npc["model"] = _default_npc_model_path(npc)
		# 自动分配 character_sprite_id（如果缺失）
		if not npc.has("character_sprite_id") or String(npc.get("character_sprite_id", "")) == "":
			npc["character_sprite_id"] = _auto_assign_sprite_id(npc)
		# 同步 portrait 和 model 路径（如果缺失或仍指向旧占位图）
		var sid = String(npc.get("character_sprite_id", ""))
		if sid != "":
			if not npc.has("portrait") or String(npc.get("portrait", "")).find("models2d") < 0:
				var gender = String(npc.get("gender", ""))
				npc["portrait"] = "res://assets/models2d/characters/extracted/%s/prop.png" % ("generic-female" if gender == "女" else "generic-male")
			if not npc.has("model") or String(npc.get("model", "")).find("models2d") < 0:
				var gender = String(npc.get("gender", ""))
				npc["model"] = "res://assets/models2d/characters/extracted/%s/prop.png" % ("generic-female" if gender == "女" else "generic-male")
		var stats = npc.get("stats", {})
		stats["endurance"] = int(stats.get("endurance", 45))
		stats["stamina"] = int(stats.get("stamina", 60))
		stats["intelligence"] = int(stats.get("intelligence", stats.get("wisdom", 0)))
		stats["riding"] = int(stats.get("riding", 10 if String(npc_id) == "player_001" else 5))
		npc["stats"] = stats
		if not npc.has("offices"):
			npc["offices"] = []
		npcs[npc_id] = npc
	NpcScheduleSystem.ensure_npc_runtime(self)
	NpcDialogueSystem.ensure_dialogue_runtime(self)
	families = _array_to_dictionary(data.get("families", []))
	kingdoms = _array_to_dictionary(data.get("kingdoms", []))
	flags = {}
	_ensure_game_environment_settings()
	_ensure_diplomacy_state()
	_ensure_kingdom_policy_cards()
	_ensure_kingdom_official_caravans()
	_ensure_town_village_network()
	_ensure_location_discovery_attributes()
	items = _array_to_dictionary(data.get("items", []))
	pet_capture_config = data.get("pet_capture", {})
	appearance_config = data.get("appearance", {})
	portrait_model_map = data.get("portrait_model_map", {})
	sprite_sheet_config = data.get("sprite_sheet_config", {})
	for npc_id in npcs.keys():
		var npc = npcs[npc_id]
		if not npc.has("appearance"):
			npc["appearance"] = _default_appearance_for_npc(npc_id, npc)
		npcs[npc_id] = npc
	soldier_config = data.get("soldiers", {})
	codex_entries = _array_to_dictionary(data.get("codex", []))
	industries = _array_to_dictionary(data.get("industries", []))
	_initialize_discovery_flags()
	chronicle_records = []
	caravans = {
		"caravan_pingyuan_qingxi_001": {
			"id": "caravan_pingyuan_qingxi_001",
			"name": "平原商队",
			"position": [420.0, 240.0],
			"from_location_id": "town_pingyuan_001",
			"to_location_id": "village_qingxi_001",
			"target_location_id": "village_qingxi_001",
			"family_id": "family_player_001",
			"reserve_money": 500,
			"guards": {"soldier": 20},
			"money": 800,
			"inventory": {"grain": 80, "wine": 20}
		},
		"caravan_heyang_pingyuan_001": {
			"id": "caravan_heyang_pingyuan_001",
			"name": "河阳商队",
			"position": [690.0, 250.0],
			"from_location_id": "town_heyang_001",
			"to_location_id": "town_pingyuan_001",
			"target_location_id": "town_pingyuan_001",
			"family_id": "family_ruler_heyang_001",
			"reserve_money": 600,
			"guards": {"soldier": 30},
			"money": 1000,
			"inventory": {"grain": 120, "herb": 20}
		}
	}
	auction_listings = {
		"auction_npc_001": {"id": "auction_npc_001", "seller_type": "npc", "seller_id": "npc_merchant_lu_001", "location_id": "town_pingyuan_001", "item_id": "spirit_jade", "amount": 1, "price": 420, "remaining_hours": 0},
		"auction_npc_002": {"id": "auction_npc_002", "seller_type": "npc", "seller_id": "npc_wang_head_001", "location_id": "town_heyang_001", "item_id": "war_horse", "amount": 1, "price": 720, "remaining_hours": 0}
	}
	local_industries = {
		"industry_pingyuan_winery_001": {"id": "industry_pingyuan_winery_001", "name": "酒坊", "location_id": "town_pingyuan_001", "input_goods": {"grain": 2, "ceramic": 1}, "output_goods": {"wine": 2}, "monthly_cap": 28, "scale": 1000, "expected_scale": 1400, "line_price": 60, "build_power": 120, "monthly_cost": 55, "shares": {"family_player_001": 25, "npc_merchant_lu_001": 35, "common_investors": 40}},
		"industry_pingyuan_medicine_001": {"id": "industry_pingyuan_medicine_001", "name": "药铺", "location_id": "town_pingyuan_001", "input_goods": {"herb": 2, "wine": 1}, "output_goods": {"wound_medicine": 1}, "monthly_cap": 16, "scale": 650, "expected_scale": 900, "line_price": 70, "build_power": 90, "monthly_cost": 70, "shares": {"family_player_001": 20, "npc_steward_xu_001": 15, "common_investors": 65}},
		"industry_pingyuan_smithy_001": {"id": "industry_pingyuan_smithy_001", "name": "铁匠铺", "location_id": "town_pingyuan_001", "input_goods": {"iron_ore": 3, "charcoal": 2}, "output_goods": {"iron_sword": 1, "farm_tools": 1}, "monthly_cap": 10, "scale": 900, "expected_scale": 1200, "line_price": 120, "build_power": 100, "monthly_cost": 95, "shares": {"family_common_pingyuan_001": 35, "family_player_001": 15, "common_investors": 50}},
		"industry_pingyuan_escort_001": {"id": "industry_pingyuan_escort_001", "name": "镖局", "location_id": "town_pingyuan_001", "input_goods": {"paper": 1, "grain": 2}, "output_goods": {"escort_contract": 1}, "monthly_cap": 12, "scale": 720, "expected_scale": 960, "line_price": 80, "build_power": 80, "monthly_cost": 120, "shares": {"family_player_001": 30, "npc_wanderer_yue_001": 20, "common_investors": 50}},
		"industry_heyang_stable_001": {"id": "industry_heyang_stable_001", "name": "马坊", "location_id": "town_heyang_001", "input_goods": {"horse": 2, "grain": 10}, "output_goods": {"war_horse": 1}, "monthly_cap": 3, "scale": 1800, "expected_scale": 2400, "line_price": 600, "build_power": 160, "monthly_cost": 130, "shares": {"family_ruler_heyang_001": 45, "npc_wang_head_001": 20, "common_investors": 35}},
		"industry_heyang_silk_001": {"id": "industry_heyang_silk_001", "name": "绢帛坊", "location_id": "town_heyang_001", "input_goods": {"raw_silk": 2}, "output_goods": {"silk_cloth": 1}, "monthly_cap": 18, "scale": 900, "expected_scale": 1200, "line_price": 75, "build_power": 110, "monthly_cost": 90, "shares": {"family_ruler_heyang_001": 30, "family_common_heyang_002": 25, "common_investors": 45}},
		"industry_heyang_freight_001": {"id": "industry_heyang_freight_001", "name": "水运脚行", "location_id": "town_heyang_001", "input_goods": {"paper": 1, "rice": 2}, "output_goods": {"river_freight_token": 1}, "monthly_cap": 18, "scale": 1100, "expected_scale": 1500, "line_price": 90, "build_power": 140, "monthly_cost": 110, "shares": {"family_common_heyang_002": 45, "family_ruler_heyang_001": 20, "common_investors": 35}},
		"industry_qingxi_bow_001": {"id": "industry_qingxi_bow_001", "name": "弓作坊", "location_id": "village_qingxi_001", "input_goods": {"timber": 2, "leather": 1}, "output_goods": {"short_bow": 1}, "monthly_cap": 8, "scale": 500, "expected_scale": 700, "line_price": 80, "build_power": 60, "monthly_cost": 45, "shares": {"family_common_heyang_001": 50, "family_player_001": 10, "common_investors": 40}},
		"industry_qingxi_charcoal_001": {"id": "industry_qingxi_charcoal_001", "name": "炭窑", "location_id": "village_qingxi_001", "input_goods": {"timber": 1}, "output_goods": {"charcoal": 1}, "monthly_cap": 24, "scale": 420, "expected_scale": 600, "line_price": 40, "build_power": 45, "monthly_cost": 30, "shares": {"family_common_heyang_001": 45, "family_player_001": 15, "common_investors": 40}},
		"industry_heyang_paper_001": {"id": "industry_heyang_paper_001", "name": "纸契坊", "location_id": "town_heyang_001", "input_goods": {"timber": 1, "hemp": 1}, "output_goods": {"paper": 2}, "monthly_cap": 20, "scale": 760, "expected_scale": 1000, "line_price": 70, "build_power": 100, "monthly_cost": 65, "shares": {"family_common_heyang_002": 30, "family_player_001": 10, "common_investors": 60}}
	}
	player_name = String(config.get("player_name", player_name))
	var family_name = String(config.get("family_name", ""))
	if family_name != "" and families.has(player_family_id):
		var family = families[player_family_id]
		family["name"] = family_name
		families[player_family_id] = family
	personal_money["player"] = 500
	# 调试存档默认内容：村民士兵、妻子管家随从、马匹宠物
	_add_debug_defaults()
	_ensure_location_default_food()
	_ensure_location_ownership()
	_ensure_village_production_profile()
	_ensure_location_garrison()
	_ensure_town_default_industries()
	var start_location = get_location(current_location_id)
	if not start_location.is_empty():
		player_map_position = start_location.get("position", player_map_position)


func to_dictionary():
	return {
		"version": version,
		"current_year": current_year,
		"current_month": current_month,
		"current_day": current_day,
		"current_hour": current_hour,
		"current_location_id": current_location_id,
		"player_family_id": player_family_id,
		"player_name": player_name,
		"player_spiritual_root": player_spiritual_root,
		"player_cultivation_stage": player_cultivation_stage,
		"time_scale": time_scale,
		"is_paused": is_paused,
		"is_staying_at_location": is_staying_at_location,
		"stay_location_id": stay_location_id,
		"stay_started_day": stay_started_day,
		"player_map_position": player_map_position,
		"target_location_id": target_location_id,
		"locations": locations,
		"npcs": npcs,
		"families": families,
		"kingdoms": kingdoms,
		"industries": industries,
		"items": items,
		"codex_entries": codex_entries,
		"flags": flags,
		"family_relations": family_relations,
		"kingdom_relations": kingdom_relations,
		"game_environment": game_environment,
		"pregnancies": pregnancies,
		"dead_npcs": dead_npcs,
		"chronicle_records": chronicle_records,
		"player_home_location_id": player_home_location_id,
		"player_homes": player_homes,
		"player_vitality": player_vitality,
		"home_storage": home_storage,
		"inventory": inventory,
		"equipment": equipment,
		"companions": companions,
		"pet_instances": pet_instances,
		"pet_capture_config": pet_capture_config,
		"appearance_config": appearance_config,
		"portrait_model_map": portrait_model_map,
		"sprite_sheet_config": sprite_sheet_config,
		"caravans": caravans,
		"auction_listings": auction_listings,
		"local_industries": local_industries,
		"common_investor_treasury": common_investor_treasury,
		"npc_dialogue_history": npc_dialogue_history,
		"item_sink": item_sink,
		"personal_money": personal_money,
		"player_family_distribution_ratio": player_family_distribution_ratio,
		"map_messages": map_messages,
		"followers": followers,
		"player_soldiers": player_soldiers,
		"soldier_config": soldier_config,
		"player_soldier_units": player_soldier_units,
		"player_morale": player_morale
	}


static func from_dictionary(data):
	var state = WorldState.new()
	state.version = int(data.get("version", 1))
	state.current_year = int(data.get("current_year", 184))
	state.current_month = int(data.get("current_month", 1))
	state.current_day = int(data.get("current_day", 1))
	state.current_hour = int(data.get("current_hour", 8))
	state.current_location_id = String(data.get("current_location_id", "town_pingyuan_001"))
	state.player_family_id = String(data.get("player_family_id", "family_player_001"))
	state.player_name = String(data.get("player_name", "许玄"))
	state.player_spiritual_root = String(data.get("player_spiritual_root", "五行杂灵根"))
	state.player_cultivation_stage = String(data.get("player_cultivation_stage", "凡人"))
	state.time_scale = int(data.get("time_scale", 1))
	state.is_paused = bool(data.get("is_paused", true))
	state.is_staying_at_location = bool(data.get("is_staying_at_location", false))
	state.stay_location_id = String(data.get("stay_location_id", ""))
	state.stay_started_day = int(data.get("stay_started_day", 0))
	state.player_map_position = data.get("player_map_position", [420.0, 240.0])
	state.target_location_id = String(data.get("target_location_id", ""))
	state.locations = data.get("locations", {})
	state.npcs = data.get("npcs", {})
	for npc_id in state.npcs.keys():
		var npc = state.npcs[npc_id]
		if not npc.has("model"):
			npc["model"] = state._default_npc_model_path(npc)
		var stats = npc.get("stats", {})
		stats["endurance"] = int(stats.get("endurance", 45))
		stats["stamina"] = int(stats.get("stamina", 60))
		stats["intelligence"] = int(stats.get("intelligence", stats.get("wisdom", 0)))
		stats["riding"] = int(stats.get("riding", 10 if String(npc_id) == "player_001" else 5))
		npc["stats"] = stats
		if not npc.has("offices"):
			npc["offices"] = []
		state.npcs[npc_id] = npc
	state.families = data.get("families", {})
	state.kingdoms = data.get("kingdoms", {})
	state.flags = data.get("flags", {})
	state.family_relations = data.get("family_relations", state.flags.get("family_relations", {}))
	state.kingdom_relations = data.get("kingdom_relations", state.flags.get("kingdom_relations", {}))
	state.game_environment = data.get("game_environment", state.flags.get("game_environment", {}))
	state.pregnancies = data.get("pregnancies", state.flags.get("pregnancies", {}))
	state.dead_npcs = data.get("dead_npcs", state.flags.get("dead_npcs", {}))
	state._ensure_game_environment_settings()
	state._ensure_diplomacy_state()
	state._ensure_kingdom_policy_cards()
	state.local_industries = data.get("local_industries", {})
	state._ensure_town_default_industries()
	state._ensure_location_default_food()
	state._ensure_kingdom_official_caravans()
	state._ensure_town_village_network()
	state._ensure_location_discovery_attributes()
	state._ensure_location_ownership()
	state._ensure_village_production_profile()
	state._ensure_location_garrison()
	state.industries = data.get("industries", {})
	state.items = _normalize_codex_entries_static(data.get("items", {}))
	state.codex_entries = data.get("codex_entries", {})
	state.codex_entries = _normalize_codex_entries_static(state.codex_entries)
	state._initialize_discovery_flags()
	state.chronicle_records = data.get("chronicle_records", [])
	state.player_home_location_id = String(data.get("player_home_location_id", "town_pingyuan_001"))
	state.player_homes = data.get("player_homes", {"town_pingyuan_001": {"owner": "family_player_001", "storage": {"money": 300, "food": 300, "grain": 50}, "treasury": 0, "level": 1}})
	state.player_vitality = int(data.get("player_vitality", 80))
	state.home_storage = data.get("home_storage", {"money": 300, "food": 300})
	state.inventory = data.get("inventory", {"grain": 20, "herb": 5})
	state.equipment = data.get("equipment", {"weapon": "", "armor": "", "mount": "", "accessory": ""})
	state.companions = data.get("companions", {})
	state.pet_instances = data.get("pet_instances", [])
	state.pet_capture_config = data.get("pet_capture_config", {})
	state.appearance_config = data.get("appearance_config", {})
	state.portrait_model_map = data.get("portrait_model_map", {})
	state.sprite_sheet_config = data.get("sprite_sheet_config", {})
	state.caravans = data.get("caravans", {})
	state.auction_listings = data.get("auction_listings", {})
	state.common_investor_treasury = int(data.get("common_investor_treasury", 2000))
	state.npc_dialogue_history = data.get("npc_dialogue_history", {})
	state.item_sink = data.get("item_sink", {})
	state.personal_money = data.get("personal_money", {})
	state.player_family_distribution_ratio = float(data.get("player_family_distribution_ratio", 0.35))
	state.map_messages = data.get("map_messages", [])
	state.followers = data.get("followers", [])
	state.player_soldiers = int(data.get("player_soldiers", 0))
	state.soldier_config = data.get("soldier_config", {})
	state.player_soldier_units = data.get("player_soldier_units", [])
	state.player_morale = int(data.get("player_morale", 80))
	NpcScheduleSystem.ensure_npc_runtime(state)
	NpcDialogueSystem.ensure_dialogue_runtime(state)
	return state


func get_player_family():
	return families.get(player_family_id, {})


func _initialize_discovery_flags():
	var discovered_items = flags.get("discovered_item_ids", [])
	for item_id in inventory.keys():
		if not discovered_items.has(String(item_id)):
			discovered_items.append(String(item_id))
	for item_id in equipment.values():
		if String(item_id) != "" and not discovered_items.has(String(item_id)):
			discovered_items.append(String(item_id))
	flags["discovered_item_ids"] = discovered_items
	var discovered_codex = flags.get("discovered_codex_ids", [])
	for entry in codex_entries.values():
		var entry_id = String(entry.get("id", ""))
		if bool(entry.get("discovered_by_default", false)) and not discovered_codex.has(entry_id):
			discovered_codex.append(entry_id)
	flags["discovered_codex_ids"] = discovered_codex


func get_visible_locations():
	var result = []
	for location in locations.values():
		if bool(location.get("visible", false)):
			result.append(location)
	result.sort_custom(Callable(self, "_sort_locations"))
	return result


func get_location(location_id):
	return locations.get(location_id, {})


func _ensure_town_default_industries():
	# 为没有产业的城镇生成默认产业
	var templates = [
		{"name": "酒坊", "input_goods": {"grain": 2, "ceramic": 1}, "output_goods": {"wine": 2}, "monthly_cap": 20, "scale": 800, "expected_scale": 1000, "line_price": 60, "build_power": 100, "monthly_cost": 50},
		{"name": "药铺", "input_goods": {"herb": 2, "wine": 1}, "output_goods": {"wound_medicine": 1}, "monthly_cap": 12, "scale": 600, "expected_scale": 800, "line_price": 70, "build_power": 80, "monthly_cost": 60},
		{"name": "铁匠铺", "input_goods": {"iron_ore": 3, "charcoal": 2}, "output_goods": {"iron_sword": 1, "farm_tools": 1}, "monthly_cap": 8, "scale": 700, "expected_scale": 900, "line_price": 120, "build_power": 90, "monthly_cost": 80},
		{"name": "绢帛坊", "input_goods": {"raw_silk": 2}, "output_goods": {"silk_cloth": 1}, "monthly_cap": 14, "scale": 700, "expected_scale": 900, "line_price": 75, "build_power": 90, "monthly_cost": 70},
		{"name": "纸契坊", "input_goods": {"timber": 1, "hemp": 1}, "output_goods": {"paper": 2}, "monthly_cap": 16, "scale": 600, "expected_scale": 800, "line_price": 70, "build_power": 80, "monthly_cost": 55},
		{"name": "水运脚行", "input_goods": {"paper": 1, "rice": 2}, "output_goods": {"river_freight_token": 1}, "monthly_cap": 14, "scale": 900, "expected_scale": 1200, "line_price": 90, "build_power": 120, "monthly_cost": 90}
	]
	for loc_id in locations.keys():
		var loc = locations[loc_id]
		if String(loc.get("type", "")) != "town":
			continue
		# 检查是否已有产业
		var has_industry = false
		if local_industries is Dictionary:
			for ind_id in local_industries:
				if String(local_industries[ind_id].get("location_id", "")) == String(loc_id):
					has_industry = true
					break
		if has_industry:
			continue
		# 根据城镇名选择2-3个默认产业
		var loc_name = String(loc.get("name", ""))
		var chosen = []
		if loc_name.find("河") >= 0 or loc_name.find("水") >= 0:
			chosen = [5, 0, 1]  # 水运脚行、酒坊、药铺
		elif loc_name.find("山") >= 0 or loc_name.find("矿") >= 0:
			chosen = [2, 0, 4]  # 铁匠铺、酒坊、纸契坊
		elif loc_name.find("林") >= 0 or loc_name.find("木") >= 0:
			chosen = [3, 4, 1]  # 绢帛坊、纸契坊、药铺
		else:
			chosen = [0, 1, 2]  # 酒坊、药铺、铁匠铺
		for idx in chosen:
			if idx >= templates.size():
				continue
			var tpl = templates[idx]
			var ind_id = "industry_default_%s_%03d" % [String(loc_id), chosen.find(idx) + 1]
			local_industries[ind_id] = {
				"id": ind_id,
				"name": tpl["name"],
				"location_id": String(loc_id),
				"input_goods": tpl["input_goods"].duplicate(true),
				"output_goods": tpl["output_goods"].duplicate(true),
				"monthly_cap": tpl["monthly_cap"],
				"scale": tpl["scale"],
				"expected_scale": tpl["expected_scale"],
				"line_price": tpl["line_price"],
				"build_power": tpl["build_power"],
				"monthly_cost": tpl["monthly_cost"],
				"shares": {"common_investors": 100}
			}


func _add_debug_defaults():
	# 村民士兵 × 5
	player_soldier_units.append({"type_id": "villager", "count": 5})
	player_soldiers = 5

	# 妻子NPC作为随从
	var spouse_id = "npc_player_spouse_001"
	if npcs.has(spouse_id):
		npcs[spouse_id]["current_scene"] = "player"
		npcs[spouse_id]["location_id"] = current_location_id
		if not npcs[spouse_id].get("tags", []).has("玩家"):
			npcs[spouse_id]["tags"].append("玩家")
		followers.append(spouse_id)

	# 管家NPC作为随从
	var steward_id = "npc_steward_xu_001"
	if npcs.has(steward_id):
		npcs[steward_id]["current_scene"] = "player"
		npcs[steward_id]["location_id"] = current_location_id
		if not npcs[steward_id].get("tags", []).has("玩家"):
			npcs[steward_id]["tags"].append("玩家")
		followers.append(steward_id)

	# 一匹驽马作为宠物
	var horse_id = "horse"
	if items.has(horse_id):
		pet_instances.append({
			"id": "pet_debug_horse_001",
			"item_id": horse_id,
			"name": "驽马",
			"grade": "普通",
			"species_value": 60,
			"base_species_value": 60,
			"lowest_species_value": 60,
			"stats": {"wisdom": 10, "body": 35, "martial": 8, "riding": 40, "command": 5, "charm": 15},
			"stat_exp": {},
			"price": 120,
			"is_rideable": true,
			"captured_at": "%d年%d月" % [current_year, current_month]
		})


func _ensure_town_village_network():
	var town_ids = []
	for location_id in locations.keys():
		var location = locations[location_id]
		if String(location.get("type", "")) == "town":
			town_ids.append(String(location_id))
	for town_id in town_ids:
		var villages = []
		for location_id in locations.keys():
			var location = locations[location_id]
			if String(location.get("type", "")) == "village" and String(location.get("nearby_town_id", "")) == town_id:
				villages.append(String(location_id))
		var missing = max(0, 2 - villages.size())
		for i in range(missing):
			var auto_id = "village_%s_auto_%d" % [town_id.replace("town_", ""), i + 1]
			if locations.has(auto_id):
				continue
			var town = locations.get(town_id, {})
			var town_pos = town.get("position", [420, 240])
			var offset_x = 34.0 * (1 if i % 2 == 0 else -1)
			var offset_y = 28.0 + 18.0 * i
			var village_name = _generated_village_name(town_id, i)
			var village = {
				"id": auto_id,
				"name": village_name,
				"type": "village",
				"kingdom_id": String(town.get("kingdom_id", "")),
				"owner_family_id": String(town.get("owner_family_id", "")),
				"nearby_town_id": town_id,
				"position": [float(town_pos[0]) + offset_x, float(town_pos[1]) + offset_y],
				"visible": false,
				"discoverable": true,
				"discovery_radius": 115,
				"households": 60 + i * 15,
				"market_gold": 120 + i * 40,
				"garrison": 8 + i * 4,
				"grain": 180 + i * 60,
				"description": "%s隶属于%s，向城镇提供粮食、役夫和地方传闻。" % [village_name, String(town.get("name", town_id))],
				"text_background": "%s隶属于%s，村民围绕田垄、村舍和通往城镇的道路生活。" % [village_name, String(town.get("name", town_id))],
				"image_notes": "文字背景：城镇属村，以田垄、村舍和通往城镇的道路为主视觉。",
				"roads": [{"to": town_id, "speed_bonus": 1.2}]
			}
			locations[auto_id] = village
			var town_roads = town.get("roads", [])
			town_roads.append({"to": auto_id, "speed_bonus": 1.2})
			town["roads"] = town_roads
			locations[town_id] = town


func _generated_village_name(town_id, index):
	var names = ["青溪村", "柳湾村", "石桥村", "河畔村", "桑林村", "北塬村", "南陌村", "白沙村", "桃丘村", "竹里村", "槐阴村", "新田村"]
	var name_seed = abs(hash(String(town_id))) + int(index) * 7
	return names[name_seed % names.size()]


func _ensure_location_discovery_attributes():
	for location_id in locations.keys():
		var location = locations[location_id]
		var location_type = String(location.get("type", ""))
		if location_type == "town" or location_type == "village" or location_type == "sect_village":
			location["discoverable"] = bool(location.get("discoverable", true))
			location["discovery_radius"] = float(location.get("discovery_radius", 120.0))
			if not location.has("visible"):
				location["visible"] = false
		if String(location_id) == current_location_id:
			location["visible"] = true
		locations[location_id] = location


func _ensure_diplomacy_state():
	if family_relations.is_empty():
		family_relations = {}
	if kingdom_relations.is_empty():
		kingdom_relations = {}
	if not flags.has("diplomacy_events"):
		flags["diplomacy_events"] = []
	var family_ids = families.keys()
	for i in range(family_ids.size()):
		for j in range(i + 1, family_ids.size()):
			var a = String(family_ids[i])
			var b = String(family_ids[j])
			var key = _relation_key(a, b)
			if not family_relations.has(key):
				family_relations[key] = {"value": 0, "status": "普通", "events": []}
	var kingdom_ids = kingdoms.keys()
	for i in range(kingdom_ids.size()):
		for j in range(i + 1, kingdom_ids.size()):
			var a = String(kingdom_ids[i])
			var b = String(kingdom_ids[j])
			var key = _relation_key(a, b)
			if not kingdom_relations.has(key):
				kingdom_relations[key] = {"value": 0, "status": "和平", "embargo_goods": [], "events": []}


func _ensure_game_environment_settings():
	var defaults = {
		"base_price_multiplier": GameParamService.get_float("economy.market.base_price_multiplier", 1.0),
		"market_max_price_multiplier": 6.0,
		"village_output_per_household": 0.42,
		"village_output_floor_ratio": 0.12,
		"map_move_speed": 15.0 * GameParamService.get_float("world.time.default_speed", 1.0),
		"npc_map_speed": 8.0,
		"caravan_speed_factor": 0.2 * GameParamService.get_float("caravan.default_speed", 1.0),
		"caravan_base_robbery_chance": 0.04,
		"caravan_load_robbery_factor": 0.055,
		"caravan_guard_robbery_factor": 0.018,
		"caravan_min_robbery_chance": 0.015,
		"caravan_max_robbery_chance": 0.22,
		"caravan_capacity_demand_ratio": 0.75,
		"caravan_guard_capacity_divisor": max(1.0, float(GameParamService.get_int("caravan.default_guard_capacity", 10))),
		"soldier_monthly_wage": int(GameParamService.get_float("military.soldier.default_militia_maintenance", 1.0) * 2.0),
		"soldier_monthly_food": int(GameParamService.get_float("caravan.default_food_consumption", 1.0)),
		"family_base_monthly_income": 8,
		"default_head_tax": max(1, int(round(GameParamService.get_float("economy.tax.default_location_tax_rate", 0.1) * 10.0))),
		"weapon_regulation_base_chance": 0.04,
		"weapon_regulation_pressure_factor": 0.001,
		"market_fixed_demand_weight": 0.0,
		"battle_time_factor": 1.0,
		"battle_min_hour": 1.0
	}
	for key in defaults.keys():
		if not game_environment.has(key):
			game_environment[key] = defaults[key]


func _relation_key(a, b):
	var left = String(a)
	var right = String(b)
	if left < right:
		return "%s|%s" % [left, right]
	return "%s|%s" % [right, left]


func _ensure_kingdom_policy_cards():
	for kingdom_id in kingdoms.keys():
		var kingdom = kingdoms[kingdom_id]
		var cards = kingdom.get("policy_cards", [])
		if cards.is_empty():
			cards = _default_policy_cards_for_kingdom(String(kingdom_id), kingdom)
		kingdom["policy_cards"] = cards
		kingdoms[kingdom_id] = kingdom


func _ensure_location_default_food() -> void:
	var food_ids = ["grain", "rice", "fish", "wine", "herb"]
	for loc_id in locations:
		var loc = locations[loc_id]
		var loc_type = String(loc.get("type", ""))
		if not loc.has("storage"):
			loc["storage"] = {}
		var storage: Dictionary = loc.get("storage", {})
		if not storage is Dictionary:
			storage = {}
		var has_food = false
		for fid in food_ids:
			if storage.has(fid) and int(storage[fid]) > 0:
				has_food = true
				break
		if not has_food:
			if loc_type == "town":
				storage["grain"] = int(storage.get("grain", 0)) + 300
				storage["fish"] = int(storage.get("fish", 0)) + 100
			elif loc_type == "village" or loc_type == "sect_village":
				var households: int = int(loc.get("households", 50))
				storage["grain"] = int(storage.get("grain", 0)) + households * 3
				storage["fish"] = int(storage.get("fish", 0)) + households
			else:
				storage["grain"] = int(storage.get("grain", 0)) + 50
			loc["storage"] = storage
			locations[loc_id] = loc
	# 确保王国仓库有默认食物
	for k_id in kingdoms:
		var kingdom = kingdoms[k_id]
		if not kingdom.has("warehouse"):
			kingdom["warehouse"] = {}
		var wh: Dictionary = kingdom.get("warehouse", {})
		if not wh.has("storage"):
			wh["storage"] = {}
		var k_storage: Dictionary = wh.get("storage", {})
		if not k_storage.is_empty():
			var k_has_food = false
			for fid in food_ids:
				if k_storage.has(fid) and int(k_storage[fid]) > 0:
					k_has_food = true
					break
			if not k_has_food:
				k_storage["grain"] = int(k_storage.get("grain", 0)) + 500
				k_storage["fish"] = int(k_storage.get("fish", 0)) + 200
				wh["storage"] = k_storage
				kingdom["warehouse"] = wh
				kingdoms[k_id] = kingdom


func _ensure_kingdom_official_caravans() -> void:
	for k_id in kingdoms:
		var kingdom = kingdoms[k_id]
		var capital_id: String = String(kingdom.get("capital_location_id", ""))
		var ruler_family_id: String = String(kingdom.get("ruler_family_id", ""))
		if capital_id == "" or ruler_family_id == "":
			continue
		# 查找是否已有 kingdom 类型的官商
		var has_official = false
		for c_id in caravans:
			var caravan = caravans[c_id]
			var ct: String = String(caravan.get("caravan_type", ""))
			if (ct == "official" or ct == "kingdom") and String(caravan.get("owner_id", caravan.get("family_id", ""))) == ruler_family_id:
				has_official = true
				break
		if has_official:
			continue
		var oc_id = "caravan_official_%s" % k_id
		var capital_loc = locations.get(capital_id, {})
		var capital_pos = capital_loc.get("position", [400.0, 300.0])
		caravans[oc_id] = {
			"id": oc_id,
			"name": "%s官商" % String(kingdom.get("name", k_id)),
			"position": capital_pos,
			"origin_binding": {
				"kind": "capital",
				"location_id": capital_id,
			},
			"warehouse_scope": "kingdom_capital",
			"from_location_id": capital_id,
			"to_location_id": "",
			"target_location_id": "",
			"current_location_id": capital_id,
			"family_id": ruler_family_id,
			"caravan_type": "kingdom",
			"owner_id": k_id,
			"map_label": "王国",
			"reserve_money": 300,
			"guards": {"soldier": 10},
			"money": 500,
			"inventory": {},
			"mode": "standby",
			"auto_delegate": true,
			"route_plan": {
				"origin_location_id": capital_id,
				"destination_location_id": "",
			},
			"trade_plan": {
				"goods": [],
			},
			"fund_plan": {
				"carried_money": 500,
				"reserve_food": 20,
			},
			"guard_plan": {
				"soldiers": {"soldier": 10},
				"soldier_type_id": "soldier",
				"soldier_count": 10,
			},
		}


## 确保地点有所有权和管理者字段
func _ensure_location_ownership() -> void:
	for loc_id in locations:
		var loc: Dictionary = locations[loc_id]
		var loc_type: String = String(loc.get("type", ""))
		
		# 城镇：lord_character_id + lord_title = "城主"
		if loc_type == "town":
			if not loc.has("lord_title"):
				loc["lord_title"] = "城主"
			# 确保地点有 owner_family_id
			if String(loc.get("owner_family_id", "")) == "":
				var kingdom_id: String = String(loc.get("kingdom_id", ""))
				if kingdom_id != "" and kingdoms.has(kingdom_id):
					var k_ruler_family: String = String(kingdoms.get(kingdom_id, {}).get("ruler_family_id", ""))
					if k_ruler_family != "":
						loc["owner_family_id"] = k_ruler_family
						loc["family_id"] = k_ruler_family
			if not loc.has("lord_character_id") or String(loc.get("lord_character_id", "")) == "":
				var family_id: String = String(loc.get("owner_family_id", ""))
				if family_id == "":
					var kingdom_id: String = String(loc.get("kingdom_id", ""))
					if kingdom_id != "":
						var kingdom: Dictionary = kingdoms.get(kingdom_id, {})
						family_id = String(kingdom.get("ruler_family_id", ""))
				if family_id != "":
					for npc_id in npcs:
						var npc: Dictionary = npcs[npc_id]
						if String(npc.get("family_id", "")) == family_id and (String(npc.get("family_role", "")) == "族长" or String(npc.get("role", "")) == "族长"):
							loc["lord_character_id"] = String(npc_id)
							break
					if (not loc.has("lord_character_id") or String(loc.get("lord_character_id", "")) == ""):
						var family_data: Dictionary = families.get(family_id, {})
						var head_npc: String = String(family_data.get("head_npc_id", ""))
						if head_npc != "" and npcs.has(head_npc):
							loc["lord_character_id"] = head_npc
				if not loc.has("lord_character_id") or String(loc.get("lord_character_id", "")) == "":
					loc["lord_character_id"] = ""
			# 兼容：同步到旧字段
			loc["owner_npc_id"] = String(loc.get("lord_character_id", ""))
			loc["governor_npc_id"] = String(loc.get("lord_character_id", ""))
			loc["governor_title"] = "城主"
			# 专属NPC：城管
			loc["service_npc_type"] = "city_clerk"
			loc["service_npc_display_name"] = "城管"
		
		# 村庄：head_character_id + head_title = "村长"
		elif loc_type == "village" or loc_type == "sect_village":
			if not loc.has("head_title"):
				loc["head_title"] = "村长"
			# 确保地点有 owner_family_id
			if String(loc.get("owner_family_id", "")) == "":
				var kingdom_id: String = String(loc.get("kingdom_id", ""))
				if kingdom_id != "" and kingdoms.has(kingdom_id):
					var k_ruler_family: String = String(kingdoms.get(kingdom_id, {}).get("ruler_family_id", ""))
					if k_ruler_family != "":
						loc["owner_family_id"] = k_ruler_family
						loc["family_id"] = k_ruler_family
			if not loc.has("head_character_id") or String(loc.get("head_character_id", "")) == "":
				var family_id: String = String(loc.get("owner_family_id", ""))
				if family_id == "":
					var kingdom_id: String = String(loc.get("kingdom_id", ""))
					if kingdom_id != "":
						var kingdom: Dictionary = kingdoms.get(kingdom_id, {})
						family_id = String(kingdom.get("ruler_family_id", ""))
				if family_id != "":
					for npc_id in npcs:
						var npc: Dictionary = npcs[npc_id]
						if String(npc.get("family_id", "")) == family_id and (String(npc.get("family_role", "")) == "族长" or String(npc.get("role", "")) == "族长"):
							loc["head_character_id"] = String(npc_id)
							break
					if (not loc.has("head_character_id") or String(loc.get("head_character_id", "")) == ""):
						var family_data: Dictionary = families.get(family_id, {})
						var head_npc: String = String(family_data.get("head_npc_id", ""))
						if head_npc != "" and npcs.has(head_npc):
							loc["head_character_id"] = head_npc
				if not loc.has("head_character_id") or String(loc.get("head_character_id", "")) == "":
					loc["head_character_id"] = ""
			# 兼容：同步到旧字段
			loc["owner_npc_id"] = String(loc.get("head_character_id", ""))
			loc["governor_npc_id"] = String(loc.get("head_character_id", ""))
			loc["governor_title"] = "村长"
			# 专属NPC：村管
			loc["service_npc_type"] = "village_clerk"
			loc["service_npc_display_name"] = "村管"
		
		# 同步设置 NPC 的 offices 数组（城主/村长职务）
		var role_char_id: String = ""
		var role_title: String = ""
		if loc_type == "town":
			role_char_id = String(loc.get("lord_character_id", ""))
			role_title = "城主"
		elif loc_type == "village" or loc_type == "sect_village":
			role_char_id = String(loc.get("head_character_id", ""))
			role_title = "村长"
		
		if role_char_id != "" and npcs.has(role_char_id):
			var npc: Dictionary = npcs[role_char_id]
			var offices: Array = npc.get("offices", [])
			var has_office = false
			for i in range(offices.size()):
				var office = offices[i]
				if office is Dictionary and String(office.get("location_id", "")) == String(loc_id):
					has_office = true
					office["title"] = role_title
					offices[i] = office
					break
			if not has_office:
				offices.append({
					"location_id": String(loc_id),
					"title": role_title
				})
			npc["offices"] = offices
		
		locations[loc_id] = loc


## 确保村庄有 production_profile
func _ensure_village_production_profile() -> void:
	# 候选物品池
	var food_candidates: Array = [
		{"item_id": "grain", "name": "粟米"},
		{"item_id": "wheat", "name": "麦"},
		{"item_id": "rice", "name": "稻米"},
	]
	var material_candidates: Array = [
		{"item_id": "timber", "name": "木材"},
		{"item_id": "hemp", "name": "麻"},
		{"item_id": "herb", "name": "草药"},
		{"item_id": "iron_ore", "name": "铁矿石"},
		{"item_id": "leather", "name": "熟皮"},
		{"item_id": "raw_silk", "name": "生丝"},
		{"item_id": "tea", "name": "粗茶"},
	]
	
	for loc_id in locations:
		var loc: Dictionary = locations[loc_id]
		var loc_type: String = String(loc.get("type", ""))
		if loc_type != "village" and loc_type != "sect_village":
			continue
		
		# 如果已有 production_profile，只做合法性校验
		if loc.has("production_profile"):
			var pp: Dictionary = loc.get("production_profile", {})
			if pp is Dictionary and bool(pp.get("enabled", false)):
				var resources: Array = pp.get("resources", [])
				if resources is Array and resources.size() >= 2:
					# 校验权重总和
					var total_weight: int = 0
					for r in resources:
						total_weight += int(r.get("weight", 0))
					if total_weight != 100:
						_normalize_production_weights(resources)
					locations[loc_id] = loc
					continue
		
		# 根据地点已有的 raw_outputs 或 origin_locations 推断
		var resources: Array = []
		var loc_name: String = String(loc.get("name", ""))
		
		# 检查该村庄已有的产出物品
		var existing_items: Dictionary = {}
		if loc.has("raw_outputs"):
			var raw: Dictionary = loc.get("raw_outputs", {})
			for item_id in raw:
				existing_items[String(item_id)] = true
		# 也检查 items 中 origin_locations 包含该村庄的
		for item_id in items:
			var item: Dictionary = items[item_id]
			var origins = item.get("origin_locations", [])
			if origins is Array:
				for origin_id in origins:
					if String(origin_id) == loc_id:
						existing_items[String(item_id)] = true
		
		# 从已有物品构建 resources
		var has_food: bool = false
		var has_material: bool = false
		for item_id in existing_items:
			var item: Dictionary = items.get(item_id, {})
			var item_type: String = String(item.get("type", ""))
			var is_raw: bool = bool(item.get("raw_material", false))
			if item_type == "food" or is_raw:
				var category: String = "food" if item_type == "food" else "raw_material"
				resources.append({"item_id": String(item_id), "category": category, "weight": 0})
				if category == "food":
					has_food = true
				else:
					has_material = true
		
		# 如果没有找到已有物品，使用默认分配
		if resources.is_empty():
			resources.append({"item_id": "grain", "category": "food", "weight": 0})
			resources.append({"item_id": "wheat", "category": "food", "weight": 0})
			resources.append({"item_id": "timber", "category": "raw_material", "weight": 0})
			resources.append({"item_id": "hemp", "category": "raw_material", "weight": 0})
			has_food = true
			has_material = true
		
		# 确保至少有 1 food 和 1 raw_material
		if not has_food:
			resources.insert(0, {"item_id": "grain", "category": "food", "weight": 0})
		if not has_material:
			resources.append({"item_id": "timber", "category": "raw_material", "weight": 0})
		
		# 均分权重并归一化到 100
		var per_weight: int = 100 / resources.size()
		var remainder: int = 100 - per_weight * resources.size()
		for i in range(resources.size()):
			resources[i]["weight"] = per_weight + (1 if i < remainder else 0)
		
		loc["production_profile"] = {
			"enabled": true,
			"base_monthly_output": 100,
			"resources": resources
		}
		locations[loc_id] = loc


## 归一化产出权重到 100
func _normalize_production_weights(resources: Array) -> void:
	if resources.is_empty():
		return
	var total: int = 0
	for r in resources:
		total += int(r.get("weight", 0))
	if total <= 0:
		var per: int = 100 / resources.size()
		var rem: int = 100 - per * resources.size()
		for i in range(resources.size()):
			resources[i]["weight"] = per + (1 if i < rem else 0)
		return
	if total == 100:
		return
	# 按比例缩放
	var scale: float = 100.0 / float(total)
	var running: int = 0
	for i in range(resources.size()):
		var w: int = round(float(int(resources[i].get("weight", 0))) * scale)
		if i == resources.size() - 1:
			w = 100 - running
		resources[i]["weight"] = w
		running += w


## 确保村庄/城镇有结构化驻军字段
func _ensure_location_garrison() -> void:
	for loc_id in locations:
		var loc: Dictionary = locations[loc_id]
		var loc_type: String = String(loc.get("type", ""))
		
		if loc_type != "village" and loc_type != "town" and loc_type != "sect_village":
			continue
		
		# 如果已有结构化 garrison（Dictionary），跳过
		if loc.has("garrison") and loc.get("garrison") is Dictionary:
			continue
		
		# 旧数据 garrison 是整数，需要迁移
		var old_garrison: int = int(loc.get("garrison", 0))
		var max_capacity: int = 80
		if loc_type == "town":
			max_capacity = 600
		
		loc["garrison"] = {
			"enabled": true,
			"soldiers": {},
			# 如果旧数据有驻军数，放入 soldier 类型
			"max_capacity": max_capacity
		}
		if old_garrison > 0:
			loc["garrison"]["soldiers"] = {"soldier": old_garrison}
		
		locations[loc_id] = loc


func _default_policy_cards_for_kingdom(kingdom_id, kingdom):
	var cards = []
	cards.append({
		"id": "%s_policy_agriculture" % kingdom_id,
		"name": "重农稳仓",
		"description": "鼓励农桑和粮仓登记，粮价更稳，民生更安；弊端是商货流通受限。",
		"enabled": true,
		"benefit": "粮食类默认价 -8%，稳定 +3。",
		"drawback": "商货类默认价 +6%，商旅利润下降。",
		"effects": [
			{"type": "base_price_percent", "item_types": ["food"], "percent": -8},
			{"type": "base_price_percent", "item_types": ["trade_good"], "percent": 6},
			{"type": "stability", "value": 3}
		]
	})
	cards.append({
		"id": "%s_policy_armament" % kingdom_id,
		"name": "军备优先",
		"description": "优先供给兵器、皮甲和马政，士兵战力更强；弊端是军需挤占民用价格。",
		"enabled": true,
		"benefit": "兵器、防具、坐骑相关战备效率 +5%。",
		"drawback": "武器、防具、坐骑默认价 +10%，粮食默认价 +4%。",
		"effects": [
			{"type": "base_price_percent", "item_types": ["weapon", "armor", "mount"], "percent": 10},
			{"type": "base_price_percent", "item_types": ["food"], "percent": 4},
			{"type": "soldier_attack_percent", "value": 5}
		]
	})
	cards.append({
		"id": "%s_policy_trade" % kingdom_id,
		"name": "开市通商",
		"description": "放宽集市与商队登记，外货更容易流入；弊端是奢侈品和稀罕物更易被炒高。",
		"enabled": true,
		"benefit": "药材、材料、普通商货默认价 -5%。",
		"drawback": "稀有货默认价 +8%，治安压力 +2。",
		"effects": [
			{"type": "base_price_percent", "item_types": ["medicine", "material", "trade_good"], "percent": -5},
			{"type": "base_price_percent", "item_types": ["rare_good"], "percent": 8},
			{"type": "public_order", "value": -2}
		]
	})
	return cards


static func _normalize_codex_entries_static(entries):
	var result = {}
	if entries is Array:
		for entry in entries:
			if entry is Dictionary and String(entry.get("id", "")) != "":
				result[String(entry.get("id", ""))] = entry
		return result
	for key in entries.keys():
		var entry = entries[key]
		if entry is Dictionary and entry.has("value") and entry.get("value", []) is Array:
			for child in entry.get("value", []):
				if child is Dictionary and String(child.get("id", "")) != "":
					result[String(child.get("id", ""))] = child
		elif entry is Dictionary and String(entry.get("id", "")) != "":
			result[String(entry.get("id", ""))] = entry
	return result


func get_npc(npc_id: String) -> Dictionary:
	return npcs.get(npc_id, {})


func get_npcs_for_location(location_id):
	var result = []
	for npc in npcs.values():
		if String(npc.get("location_id", "")) == location_id:
			result.append(npc)
	result.sort_custom(Callable(self, "_sort_npcs"))
	return result


func change_player_family_resource(resource_id, delta):
	var family = get_player_family()
	if family.is_empty():
		return
	var resources = family.get("resources", {})
	resources[resource_id] = int(resources.get(resource_id, 0)) + delta
	family["resources"] = resources
	families[player_family_id] = family


func change_npc_relation(npc_id, delta):
	var npc = npcs.get(npc_id, {})
	if npc.is_empty():
		return 0
	var old_value = int(npc.get("relation_to_player", 0))
	var new_value = clampi(old_value + delta, -100, 100)
	npc["relation_to_player"] = new_value
	npcs[npc_id] = npc
	return new_value


func add_chronicle_record(record):
	chronicle_records.append(record)


func _array_to_dictionary(items):
	var result = {}
	for item in items:
		if item is Dictionary and item.has("value") and item.get("value", []) is Array:
			for child in item.get("value", []):
				if child is Dictionary and child.has("id"):
					result[String(child["id"])] = child
		elif item is Dictionary and item.has("id"):
			result[String(item["id"])] = item
	return result


func _default_npc_model_path(npc):
	if String(npc.get("id", "")) == "player_001" or npc.get("tags", []).has("玩家"):
		return "res://assets/models/player/player_placeholder.gltf"
	if npc.get("tags", []).has("散修") or npc.get("tags", []).has("仙门"):
		return "res://assets/models/npcs/npc_taoist_placeholder.gltf"
	if String(npc.get("gender", "")) == "女":
		return "res://assets/models/npcs/npc_female_placeholder.gltf"
	return "res://assets/models/npcs/npc_male_placeholder.gltf"


func _auto_assign_sprite_id(npc):
	var gender = String(npc.get("gender", "男"))
	var age = int(npc.get("age", 30))
	var role = String(npc.get("role", ""))
	var tags = npc.get("tags", [])
	var npc_id = String(npc.get("id", ""))
	# 玩家及家属固定分配
	if npc_id == "player_001":
		return "adult_male_1"
	if npc_id.find("spouse") >= 0:
		return "adult_female_1" if gender == "女" else "adult_male_1"
	if npc_id.find("child") >= 0:
		if age <= 12:
			return "youth_female_1" if gender == "女" else "youth_male_1"
		return "youth_female_2" if gender == "女" else "youth_male_2"
	# 根据角色关键词分配
	if role.find("夫人") >= 0 or role.find("主母") >= 0 or role.find("婆") >= 0:
		return "elder_female_1"
	if role.find("老爷") >= 0 or role.find("族长") >= 0:
		return "elder_male_1" if age >= 50 else "adult_male_1"
	if role.find("小姐") >= 0 or role.find("少女") >= 0 or role.find("丫头") >= 0:
		return "youth_female_1"
	if role.find("公子") >= 0 or role.find("少年") >= 0 or role.find("书生") >= 0:
		return "youth_male_1"
	if role.find("道人") >= 0 or role.find("仙") >= 0:
		return "elder_male_2" if age >= 50 else "adult_male_1"
	if role.find("酒馆") >= 0 or role.find("老板") >= 0:
		return "adult_female_1" if gender == "女" else "adult_male_1"
	if tags.has("武将") or tags.has("战士") or role.find("铁匠") >= 0 or role.find("猎户") >= 0:
		return "adult_male_2" if gender == "男" else "adult_female_2"
	if tags.has("谋臣") or tags.has("文官") or role.find("主簿") >= 0 or role.find("行商") >= 0:
		return "adult_male_1" if gender == "男" else "adult_female_1"
	# 按年龄和性别分配
	if age >= 50:
		return "elder_male_1" if gender == "男" else "elder_female_1"
	if age >= 25:
		return "adult_male_1" if gender == "男" else "adult_female_1"
	if age < 18:
		return "youth_male_1" if gender == "男" else "youth_female_1"
	return "adult_male_1" if gender == "男" else "adult_female_1"


func _default_appearance_for_npc(npc_id, npc):
	var app = appearance_config.get("default_appearance", {}).duplicate(true)
	if app.is_empty():
		app = {
			"body_template": "male_normal",
			"gender": "男",
			"height": 1.0,
			"shoulder": 1.0,
			"waist": 0.94,
			"chest": 1.0,
			"leg_length": 1.0,
			"arm_length": 1.0,
			"skin_color": "#d8b184",
			"face": {"shape": "face_oval", "eyes": "eyes_calm", "brows": "brows_sword", "nose": "nose_straight", "mouth": "mouth_neutral", "beard": "none", "scar": "none", "spirit_mark": "none", "eye_offset_x": 0, "eye_offset_y": 0, "mouth_offset_y": 0},
			"hair": {"front": "hair_front_scholar", "back": "hair_back_bun", "color": "#18120e"},
			"equipment_visual": {"helmet": "", "clothes": "robe_common_01", "armor": "", "gloves": "", "shoes": "cloth_shoes_01", "accessory": "", "weapon": "ring_pommel_sword_01"},
			"preview_action": "idle"
		}
	var gender = String(npc.get("gender", "男"))
	app["gender"] = gender
	if gender == "女":
		app["body_template"] = "female_normal"
		app["height"] = 0.96
		app["weight"] = 0.92
		app["shoulder"] = 0.86
		app["waist"] = 0.74
		app["chest"] = 0.96
		app["hip"] = 1.02
		app["leg_length"] = 1.04
		app["hair"] = {"front": "hair_front_scholar", "back": "hair_back_long", "color": "#18120e"}
	if String(npc_id) == "player_001":
		app["body_template"] = "male_normal"
		app["equipment_visual"]["weapon"] = "ring_pommel_sword_01"
	elif String(npc.get("role", "")).find("道人") >= 0 or npc.get("tags", []).has("仙门"):
		app["equipment_visual"]["clothes"] = "robe_taoist_01"
		app["equipment_visual"]["weapon"] = "wood_staff_01"
	elif String(npc.get("role", "")).find("铁匠") >= 0:
		app["body_template"] = "male_strong"
		app["equipment_visual"]["clothes"] = "underwear_plain"
		app["equipment_visual"]["armor"] = "leather_armor_01"
	return app


func _sort_locations(a, b):
	return int(a.get("sort_order", 0)) < int(b.get("sort_order", 0))


func _sort_npcs(a, b):
	return String(a.get("name", "")) < String(b.get("name", ""))
