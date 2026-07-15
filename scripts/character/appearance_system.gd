class_name WorldAppearanceSystem
extends RefCounted


## 确保所有 NPC 都有外观数据，缺失时自动填充默认值。
static func ensure_npc_appearances(state):
	for npc_id in state.npcs.keys():
		var npc = state.npcs[npc_id]
		if not npc.has("appearance") or not (npc.get("appearance", {}) is Dictionary) or npc.get("appearance", {}).is_empty():
			npc["appearance"] = get_default_appearance_for_npc(state, String(npc_id), npc)
		else:
			npc["appearance"] = merge_appearance_defaults(npc.get("appearance", {}), get_default_appearance_for_npc(state, String(npc_id), npc))
		state.npcs[npc_id] = npc


## 根据 NPC 性别、角色等属性生成默认外观。
static func get_default_appearance_for_npc(state, npc_id, npc = {}):
	var app = state.appearance_config.get("default_appearance", {}).duplicate(true)
	if app.is_empty():
		app = {"body_template": "male_normal", "gender": "男", "height": 1.0, "shoulder": 1.0, "waist": 0.94, "chest": 1.0, "leg_length": 1.0, "arm_length": 1.0, "skin_color": "#d8b184", "face": {"shape": "face_oval", "eyes": "eyes_calm", "brows": "brows_sword", "nose": "nose_straight", "mouth": "mouth_neutral", "beard": "none", "scar": "none", "spirit_mark": "none", "eye_offset_x": 0, "eye_offset_y": 0, "mouth_offset_y": 0}, "hair": {"front": "hair_front_scholar", "back": "hair_back_bun", "color": "#18120e"}, "equipment_visual": {"helmet": "", "clothes": "robe_common_01", "armor": "", "gloves": "", "shoes": "cloth_shoes_01", "accessory": "", "weapon": "ring_pommel_sword_01"}, "preview_action": "idle"}
	var gender = String(npc.get("gender", app.get("gender", "男")))
	app["gender"] = gender
	if gender == "女":
		app["body_template"] = "female_normal"
		app["height"] = 0.98
		app["shoulder"] = 0.9
		app["waist"] = 0.78
		app["chest"] = 0.96
		app["hair"] = {"front": "hair_front_scholar", "back": "hair_back_long", "color": "#18120e"}
	if String(npc_id) == "player_001":
		app["equipment_visual"]["weapon"] = "ring_pommel_sword_01"
	elif String(npc.get("role", "")).find("道人") >= 0 or npc.get("tags", []).has("仙门"):
		app["equipment_visual"]["clothes"] = "robe_taoist_01"
		app["equipment_visual"]["weapon"] = "wood_staff_01"
	elif String(npc.get("role", "")).find("铁匠") >= 0:
		app["body_template"] = "male_strong"
		app["equipment_visual"]["clothes"] = "underwear_plain"
		app["equipment_visual"]["armor"] = "leather_armor_01"
	return app


## 将 current 中已有的键覆盖到 defaults 上，嵌套字典递归合并。
static func merge_appearance_defaults(current, defaults):
	var result = defaults.duplicate(true)
	for key in current.keys():
		if current[key] is Dictionary and result.get(key, {}) is Dictionary:
			var sub = result[key]
			for sub_key in current[key].keys():
				sub[sub_key] = current[key][sub_key]
			result[key] = sub
		else:
			result[key] = current[key]
	return result


## 公共查询：获取外观配置。
static func get_appearance_config(state):
	return state.appearance_config


## 公共查询：获取肖像模型映射。
static func get_portrait_model_map(state):
	return state.portrait_model_map


## 公共查询：获取肖像模型条目列表。
static func get_portrait_model_entries(state):
	var map_data = state.portrait_model_map
	if map_data is Dictionary:
		return map_data.get("entries", [])
	return []


## 公共查询：获取精灵表配置。
static func get_sprite_sheet_config(state):
	return state.sprite_sheet_config


## 公共查询：获取角色精灵数据。
static func get_character_sprite_data(state, char_id: String) -> Dictionary:
	var config = state.sprite_sheet_config
	if config is Dictionary:
		return config.get("characters", {}).get(char_id, {})
	return {}


## 公共查询：获取角色肖像路径。
static func get_character_portrait_path(state, char_id: String) -> String:
	var data = get_character_sprite_data(state, char_id)
	return data.get("portrait", "")


## 公共查询：获取角色模型路径。
static func get_character_model_path(state, char_id: String) -> String:
	var data = get_character_sprite_data(state, char_id)
	return data.get("model", "")


## 公共查询：获取角色精灵路径。
static func get_character_sprite_path(state, char_id: String, action: String) -> String:
	var data = get_character_sprite_data(state, char_id)
	var sprites = data.get("sprites", {})
	return sprites.get(action, "")


## 获取 NPC 外观（缺失时自动填充默认值）。
static func get_npc_appearance(state, npc_id):
	var npc = state.npcs.get(npc_id, {})
	if npc.is_empty():
		return {}
	var app = npc.get("appearance", {})
	if app.is_empty():
		app = get_default_appearance_for_npc(state, String(npc_id), npc)
	return merge_appearance_defaults(app, get_default_appearance_for_npc(state, String(npc_id), npc))


## 设置 NPC 外观。
static func set_npc_appearance(state, npc_id, appearance):
	var npc = state.npcs.get(String(npc_id), {})
	if npc.is_empty():
		return
	npc["appearance"] = merge_appearance_defaults(appearance, get_default_appearance_for_npc(state, String(npc_id), npc))
	state.npcs[String(npc_id)] = npc


## 重置 NPC 外观为默认值。
static func reset_npc_appearance(state, npc_id):
	var npc = state.npcs.get(String(npc_id), {})
	if npc.is_empty():
		return
	npc["appearance"] = get_default_appearance_for_npc(state, String(npc_id), npc)
	state.npcs[String(npc_id)] = npc


## 随机化 NPC 外观。
static func randomize_npc_appearance(state, npc_id):
	var npc = state.npcs.get(String(npc_id), {})
	if npc.is_empty():
		return
	var cfg = get_appearance_config(state)
	var app = get_default_appearance_for_npc(state, String(npc_id), npc)
	var templates = cfg.get("body_templates", {}).keys()
	if not templates.is_empty():
		var gender = String(npc.get("gender", "男"))
		var filtered = []
		for template_id in templates:
			if String(cfg.get("body_templates", {}).get(template_id, {}).get("gender", gender)) == gender:
				filtered.append(template_id)
		if not filtered.is_empty():
			app["body_template"] = String(filtered[randi() % filtered.size()])
	app["height"] = randf_range(0.92, 1.1)
	app["shoulder"] = randf_range(0.82, 1.18)
	app["waist"] = randf_range(0.72, 1.08)
	app["chest"] = randf_range(0.82, 1.18)
	app["leg_length"] = randf_range(0.92, 1.12)
	app["arm_length"] = randf_range(0.92, 1.1)
	app["skin_color"] = _pick_random(cfg.get("palettes", {}).get("skin", ["#d8b184"]))
	var face_parts = cfg.get("face_parts", {})
	for k in ["face_shape", "eyes", "brows", "nose", "mouth", "beard", "scar", "spirit_mark"]:
		var target_key = "shape" if k == "face_shape" else k
		app["face"][target_key] = _pick_random(face_parts.get(k, [app["face"].get(target_key, "")]))
	var hair_parts = cfg.get("hair_parts", {})
	app["hair"]["front"] = _pick_random(hair_parts.get("front", [app["hair"].get("front", "")]))
	app["hair"]["back"] = _pick_random(hair_parts.get("back", [app["hair"].get("back", "")]))
	app["hair"]["color"] = _pick_random(cfg.get("palettes", {}).get("hair", ["#18120e"]))
	set_npc_appearance(state, String(npc_id), app)


## 辅助：从数组中随机选一个元素。
static func _pick_random(values):
	if not (values is Array) or values.is_empty():
		return ""
	return values[randi() % values.size()]
