class_name PalaceSceneService
extends RefCounted


static func build_palace_context(location_id: String, kingdom_id: String) -> Dictionary:
	if World.state == null:
		return {}
	var kingdom: Dictionary = World.get_kingdom(kingdom_id)
	var capital_location_id: String = ""
	if not kingdom.is_empty():
		capital_location_id = String(kingdom.get("capital_location_id", ""))
	var kingdom_fallback: String = "无王国"
	if kingdom_id != "":
		kingdom_fallback = kingdom_id
	return {
		"location_id": location_id,
		"kingdom_id": kingdom_id,
		"kingdom_name": String(kingdom.get("name", kingdom_fallback)),
		"capital_location_id": capital_location_id,
		"is_capital": location_id != "" and location_id == capital_location_id,
		"civil_officials": get_civil_official_slots(kingdom_id),
		"military_officials": get_military_official_slots(kingdom_id),
		"treasury": int(kingdom.get("resources", {}).get("treasury", 0)),
	}


static func get_civil_official_slots(kingdom_id: String) -> Array:
	return _official_slots(kingdom_id, ["国主", "国相", "主簿", "粮曹", "治中", "从事"])


static func get_military_official_slots(kingdom_id: String) -> Array:
	return _official_slots(kingdom_id, ["都尉", "骑督", "校尉", "将军", "护军", "司马"])


static func can_show_official_model(npc_id: String, capital_location_id: String) -> bool:
	if npc_id == "":
		return false
	var npc: Dictionary = World.get_npc(npc_id)
	if npc.is_empty():
		return false
	return String(npc.get("location_id", "")) == capital_location_id


static func recall_official(npc_id: String, capital_location_id: String) -> Dictionary:
	if World.state == null or npc_id == "":
		return {"ok": false, "message": "没有选择官员。"}
	var npc: Dictionary = World.get_npc(npc_id)
	if npc.is_empty():
		return {"ok": false, "message": "官员不存在。"}
	if String(npc.get("location_id", "")) == capital_location_id:
		return {"ok": true, "message": "%s已在首都。" % String(npc.get("name", npc_id))}
	npc["target_location_id"] = capital_location_id
	npc["recall_until_day"] = int(World.state.current_day) + 1
	World.set_npc(npc_id, npc)
	return {"ok": true, "message": "已召回%s，预计一日内抵达首都。" % String(npc.get("name", npc_id))}


static func summon_npc(npc_id: String, capital_location_id: String) -> Dictionary:
	if npc_id == "":
		return {"ok": false, "message": "没有选择 NPC。"}
	var npc: Dictionary = World.get_npc(npc_id)
	if npc.is_empty():
		return {"ok": false, "message": "NPC 不存在。"}
	if String(npc.get("location_id", "")) != capital_location_id:
		return {"ok": false, "message": "%s不在首都，需先召回。" % String(npc.get("name", npc_id))}
	return {"ok": true, "message": "宣见%s。" % String(npc.get("name", npc_id)), "npc": npc}


static func _official_slots(kingdom_id: String, preferred_titles: Array[String]) -> Array:
	var kingdom: Dictionary = World.get_kingdom(kingdom_id)
	var positions: Array = kingdom.get("positions", [])
	var slots: Array = []
	for title in preferred_titles:
		var npc_id: String = ""
		for pos in positions:
			if pos is Dictionary and String(pos.get("title", "")) == title:
				npc_id = String(pos.get("npc_id", ""))
				break
		slots.append(_slot(title, npc_id, String(kingdom.get("capital_location_id", ""))))
	return slots


static func _slot(title: String, npc_id: String, capital_location_id: String) -> Dictionary:
	var npc: Dictionary = {}
	if npc_id != "":
		npc = World.get_npc(npc_id)
	var npc_name_fallback: String = "空缺"
	if npc_id != "":
		npc_name_fallback = npc_id
	return {
		"title": title,
		"npc_id": npc_id,
		"npc_name": String(npc.get("name", npc_name_fallback)),
		"at_capital": can_show_official_model(npc_id, capital_location_id),
		"enabled": npc_id != "" and can_show_official_model(npc_id, capital_location_id),
	}
