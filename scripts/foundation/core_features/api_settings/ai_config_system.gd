class_name WorldAIConfigSystem
extends RefCounted

const AI_CONFIG_PATH = "user://ai_dialogue_config.json"
const AI_EVENT_CONFIG_PATH = "user://ai_event_config.json"
const AI_DIPLOMACY_CONFIG_PATH = "user://ai_diplomacy_config.json"
const AI_INTERNAL_CONFIG_PATH = "user://ai_internal_affairs_config.json"


## 获取 NPC 开场白。
static func get_npc_opening(state, npc_id):
	if state == null:
		return ""
	return NpcDialogueSystem.get_opening(state, npc_id)


## 发送 NPC 消息并获取回复。
static func send_npc_message(state, npc_id, player_text):
	if state == null:
		return ""
	var reply = NpcDialogueSystem.reply_to_player(state, npc_id, player_text)
	return reply


## 构建 NPC DeepSeek API 载荷。
static func build_npc_deepseek_payload(state, npc_id, player_text):
	if state == null:
		return {}
	return NpcDialogueSystem.build_deepseek_payload(state, npc_id, player_text)


## 保存 AI 对话配置（快捷方式）。
static func save_ai_dialogue_config(state, config):
	save_ai_config(state, "ai_dialogue", config)


## 保存 AI 配置到对应文件。
static func save_ai_config(state, config_key, config):
	if state != null:
		state.flags[String(config_key)] = config
	var path = AI_CONFIG_PATH
	if String(config_key) == "ai_event":
		path = AI_EVENT_CONFIG_PATH
	var file = FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(config, "\t"))


## 加载所有 AI 对话配置。
static func load_ai_dialogue_config(state):
	if state == null:
		return
	_load_ai_config_file(state, "ai_dialogue", AI_CONFIG_PATH)
	_load_ai_config_file(state, "ai_event", AI_EVENT_CONFIG_PATH)
	_load_ai_config_file(state, "ai_diplomacy", AI_DIPLOMACY_CONFIG_PATH)
	_load_ai_config_file(state, "ai_internal_affairs", AI_INTERNAL_CONFIG_PATH)


## 从文件加载 AI 配置到 state.flags。
static func _load_ai_config_file(state, config_key, path):
	if state == null:
		return
	if not FileAccess.file_exists(path):
		return
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		state.flags[String(config_key)] = parsed


## 提交 NPC AI 回复。
static func commit_npc_ai_reply(state, npc_id, player_text, reply):
	if state == null:
		return
	NpcDialogueSystem.commit_ai_reply(state, npc_id, player_text, reply)


## 测试 AI 对话连接。
static func test_ai_dialogue_connection(state):
	var cfg = state.flags.get("ai_dialogue", {})
	if String(cfg.get("model_site", "")).strip_edges() == "":
		return {"ok": false, "message": "模型网站为空。"}
	if String(cfg.get("api_key", "")).strip_edges() == "":
		return {"ok": false, "message": "API Key 为空。"}
	return {"ok": true, "message": "已读取模型网站与 API Key，当前原型使用本地模拟响应；正式接入 HTTP 后会在这里返回真实连通结果。"}


## 获取外交 AI 提示词。
static func get_diplomacy_ai_prompt(state):
	var custom = _get_custom_prompt(state, "diplomacy")
	if custom != "":
		return custom
	return _read_ai_prompt("events/diplomacy.md", "你是王国与家族外交AI。你只能基于NPC可知情报判定外交事件。")


## 获取管家产业 AI 提示词。
static func get_butler_industry_ai_prompt(state):
	var custom = _get_custom_prompt(state, "industry")
	if custom != "":
		return custom
	return _read_ai_prompt("events/industry_blueprint.md", "你是玩家家族管家AI。你要按现实工艺和当前世界商品生成产业蓝图。")


## 获取内政 AI 提示词。
static func get_internal_affairs_ai_prompt(state):
	var custom = _get_custom_prompt(state, "internal_affairs")
	if custom != "":
		return custom
	return _read_ai_prompt("events/internal_affairs.md", "你是王国内政AI。你要生成有利有弊的政策与内政事件。")


## 获取原材料探索 AI 提示词。
static func get_raw_material_exploration_ai_prompt(state):
	var custom = _get_custom_prompt(state, "raw_material")
	if custom != "":
		return custom
	return _read_ai_prompt("events/raw_material_exploration.md", "你是原材料探索AI。你要把现实原材料发现落到某个村庄。")


## 获取 NPC 对话 AI 提示词。
static func get_npc_dialogue_prompt(state):
	var custom = _get_custom_prompt(state, "dialogue")
	if custom != "":
		return custom
	return _read_ai_prompt("dialogue/npc_dialogue_default.md", "你是NPC对话AI。你要保持角色代入感。")


## 从 World.state.ai_prompts 获取自定义提示词，不存在则返回空字符串。
static func _get_custom_prompt(state, prompt_key):
	if state == null:
		return ""
	var prompts = state.ai_prompts if "ai_prompts" in state else {}
	if prompts == null:
		return ""
	return String(prompts.get(String(prompt_key), ""))


## 读取 AI 提示词文件，不存在时返回 fallback。
static func _read_ai_prompt(relative_path, fallback):
	var path = "res://data/ai_prompts/%s" % String(relative_path)
	if not FileAccess.file_exists(path):
		return fallback
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return fallback
	return file.get_as_text()
