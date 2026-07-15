class_name NpcDialogueSystem
extends RefCounted


static func ensure_dialogue_runtime(state):
	if not state.flags.has("ai_dialogue"):
		state.flags["ai_dialogue"] = {"model_site": "", "model_name": "", "api_key": ""}
	for npc_id in state.npcs.keys():
		var npc = state.npcs[npc_id]
		if not npc.has("default_opening"):
			var lines = npc.get("dialogue", [])
			if lines.size() > 0:
				npc["default_opening"] = String(lines[0])
			else:
				npc["default_opening"] = "%s看向你，等待你开口。" % String(npc.get("name", "对方"))
		state.npcs[npc_id] = npc


static func get_opening(state, npc_id):
	var npc = state.npcs.get(npc_id, {})
	var history = state.npc_dialogue_history.get(npc_id, [])
	if history.is_empty():
		return String(npc.get("default_opening", "..."))
	return generate_ai_text(state, npc, "请根据过往对话生成下一次见面的开场白。")


static func reply_to_player(state, npc_id, player_text):
	var npc = state.npcs.get(npc_id, {})
	var history = state.npc_dialogue_history.get(npc_id, [])
	history.append({"speaker": "player", "text": player_text, "time": _time_text(state)})
	var reply = generate_ai_text(state, npc, player_text)
	history.append({"speaker": "npc", "text": reply, "time": _time_text(state)})
	state.npc_dialogue_history[npc_id] = history
	return reply


static func generate_ai_text(state, npc, player_text):
	var cfg = state.flags.get("ai_dialogue", {})
	var model_name = String(cfg.get("model_name", ""))
	var prefix = ""
	if model_name != "":
		prefix = "【%s】" % model_name
	var event_text = "暂无重大事件"
	if state.chronicle_records.size() > 0:
		event_text = String(state.chronicle_records[state.chronicle_records.size() - 1].get("summary", "暂无重大事件"))
	var tone = "平静"
	if int(npc.get("relation_to_player", 0)) < 0:
		tone = "戒备"
	elif int(npc.get("relation_to_player", 0)) > 40:
		tone = "亲近"
	return "%s%s以%s的语气回应：我记得现在是%s，近来%s。你说“%s”，这事我会按我的身份与处境仔细考虑。" % [prefix, String(npc.get("name", "对方")), tone, _time_text(state), event_text, player_text]


static func build_deepseek_payload(state, npc_id, player_text):
	var npc = state.npcs.get(npc_id, {})
	var cfg = state.flags.get("ai_dialogue", {})
	var model_name = String(cfg.get("model_name", "deepseek-chat"))
	if model_name == "":
		model_name = "deepseek-chat"
	var player_family = state.families.get(state.player_family_id, {})
	var base_prompt = _read_dialogue_prompt()
	var system_text = "%s\n\n玩家名：%s；玩家家族：%s；玩家境界：%s；玩家灵根：%s。" % [base_prompt, String(state.player_name), String(player_family.get("name", state.player_family_id)), String(state.player_cultivation_stage), String(state.player_spiritual_root)]
	var user_text = get_prompt_preview(state, npc_id, player_text)
	return {
		"model": model_name,
		"messages": [
			{"role": "system", "content": system_text},
			{"role": "user", "content": user_text}
		],
		"temperature": 0.7,
		"stream": false
	}


static func commit_ai_reply(state, npc_id, player_text, reply):
	var history = state.npc_dialogue_history.get(npc_id, [])
	history.append({"speaker": "player", "text": player_text, "time": _time_text(state)})
	history.append({"speaker": "npc", "text": reply, "time": _time_text(state)})
	state.npc_dialogue_history[npc_id] = history


static func get_prompt_preview(state, npc_id, player_text):
	var npc = state.npcs.get(npc_id, {})
	var player_family = state.families.get(state.player_family_id, {})
	var npc_family = state.families.get(String(npc.get("family_id", "")), {})
	var npc_kingdom = state.kingdoms.get(String(npc.get("kingdom_id", "")), {})
	var player_kingdom = state.kingdoms.get(String(player_family.get("kingdom_id", "")), {})
	var player_info = {
		"id": "player",
		"name": state.player_name,
		"family_id": state.player_family_id,
		"role": "族长",
		"spiritual_root": state.player_spiritual_root,
		"cultivation_stage": state.player_cultivation_stage,
		"personal_money": state.personal_money.get("player", 0),
		"vitality": state.player_vitality,
		"equipment": state.equipment
	}
	var payload = {
		"player": player_info,
		"player_family_json": player_family,
		"player_kingdom_json": player_kingdom,
		"npc_json": npc,
		"npc_family_json": npc_family,
		"npc_kingdom_json": npc_kingdom,
		"all_family_relation_summary": _family_relation_summary(state),
		"current_time": _time_text(state),
		"recent_events": state.chronicle_records,
		"dialogue_history": state.npc_dialogue_history.get(npc_id, []),
		"player_message": player_text
	}
	return JSON.stringify(payload, "\t")


static func _family_relation_summary(state):
	var parts = []
	for family_id in state.families.keys():
		var family = state.families[family_id]
		parts.append("%s：王国%s，资源%s，成员%s" % [String(family.get("name", family_id)), String(family.get("kingdom_id", "")), str(family.get("resources", {})), str(family.get("members", []))])
	return "；".join(parts)


static func _read_dialogue_prompt():
	var path = "res://data/ai_prompts/dialogue/npc_dialogue_default.md"
	if not FileAccess.file_exists(path):
		return "你正在扮演一款开放世界修仙三国游戏中的NPC。必须只以该NPC身份回应，不要跳出角色。"
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return "你正在扮演一款开放世界修仙三国游戏中的NPC。必须只以该NPC身份回应，不要跳出角色。"
	return file.get_as_text()


static func _time_text(state):
	return "%d年%d月%d日%d时" % [int(state.current_year), int(state.current_month), int(state.current_day), int(state.current_hour)]
