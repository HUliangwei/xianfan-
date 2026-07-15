# 子控制器 — 从 npc_interaction_controller.gd 拆分
# 对话 / AI 相关（8 个函数）
const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const ArtResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")


# ─── 主卡片入口（包含对话输入框） ────────────────────────────────────────

static func _show_npc_card(ctx, npc_id):
	if String(npc_id) == "player_001":
		ctx._open_shell_page(&"character", {"npc_id": "player_001"})
		return
	var npc = World.get_npc(npc_id)
	ctx._show_modal(String(npc.get("name", "NPC")), false)
	ctx.modal_state.return_stack.clear()
	ctx._set_modal_restore(ctx._show_npc_card.bind(npc_id))
	var switch_row = HBoxContainer.new()
	switch_row.alignment = BoxContainer.ALIGNMENT_END
	switch_row.add_theme_constant_override("separation", 6)
	ctx.modal_body.add_child(switch_row)
	ctx._add_button(switch_row, "切换详情", func():
		ctx._close_modal()
		ctx._open_shell_page(&"character", {"npc_id": String(npc_id), "tab": 1})
	)
	ctx._add_button(switch_row, "关闭", ctx._close_modal)
	var layout = HBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	ctx.modal_body.add_child(layout)
	var left = VBoxContainer.new()
	left.custom_minimum_size = Vector2(430, 0)
	layout.add_child(left)
	var portrait = TextureRect.new()
	portrait.custom_minimum_size = Vector2(410, 280)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var portrait_path = ctx._get_npc_portrait_path(npc)
	portrait.texture = ctx._load_runtime_texture(portrait_path)
	left.add_child(portrait)
	var can_interact = World.can_interact_with_npc(String(npc_id))
	var dialogue_panel = PanelContainer.new()
	dialogue_panel.custom_minimum_size = Vector2(410, 210)
	left.add_child(dialogue_panel)
	var dialogue_box = VBoxContainer.new()
	dialogue_box.add_theme_constant_override("separation", 5)
	ctx._margin(dialogue_panel, 8).add_child(dialogue_box)
	var dialogue = Label.new()
	dialogue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue.text = "对话：%s" % World.get_npc_opening(npc_id)
	dialogue_box.add_child(dialogue)
	var input_row = HBoxContainer.new()
	input_row.add_theme_constant_override("separation", 6)
	dialogue_box.add_child(input_row)
	var input = LineEdit.new()
	input.placeholder_text = "输入你想对NPC说的话"
	input.editable = can_interact
	input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	input.text_submitted.connect(ctx._send_npc_dialogue_by_enter.bind(npc_id, input, dialogue))
	input_row.add_child(input)
	var send_button = ctx._add_button(input_row, "发送", ctx._send_npc_dialogue.bind(npc_id, input, dialogue))
	ctx._set_button_enabled(send_button, can_interact, "必须在NPC附近才能对话。可先使用定位。")
	ctx._add_npc_standard_event_grid(dialogue_box, npc_id)
	var right = VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(right)
	var info = Label.new()
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var equipment = npc.get("equipment", {"weapon": "", "armor": "", "mount": "", "accessory": ""})
	var family = World.get_family(String(npc.get("family_id", "")))
	var kingdom = World.get_kingdom(String(npc.get("kingdom_id", "")))
	info.text = "职务%s\n年龄%d｜性别%s\n境界%s｜灵根：%s\n家族%s｜王国：%s\n当前位置%s\n关系%d\n背包%s\n人物描述：%s" % [String(npc.get("role", "")), int(npc.get("age", 0)), String(npc.get("gender", "")), String(npc.get("cultivation_stage", "凡人")), String(npc.get("spiritual_root", "无灵")), String(family.get("name", npc.get("family_id", ""))), String(kingdom.get("name", npc.get("kingdom_id", ""))), ctx._npc_location_summary(npc), int(npc.get("relation_to_player", 0)), ctx._format_inventory_with_descriptions(npc.get("inventory", {})), String(npc.get("biography", ""))]
	right.add_child(info)
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	right.add_child(row)
	ctx._add_button(row, "家族", func(): ctx._open_shell_page(&"family", {"family_id": String(npc.get("family_id", ""))}))
	ctx._add_button(row, "王国", func(): ctx._open_shell_page(&"kingdom", {"kingdom_id": String(npc.get("kingdom_id", ""))}))
	ctx._add_button(row, "灵根：%s" % String(npc.get("spiritual_root", "无灵")), ctx._show_concept_detail.bind("灵根", ctx._concept_text("灵根")))
	ctx._add_button(row, "返回", ctx._show_npc_card.bind(npc_id))
	var sect_button = ctx._add_button(row, "仙门", ctx._show_notice.bind("仙门界面后续接入"))
	ctx._set_button_enabled(sect_button, not ctx._is_player_mortal(), "玩家仍是凡人，仙门相关入口暂不可用。")
	var manual = HBoxContainer.new()
	manual.add_theme_constant_override("separation", 6)
	right.add_child(manual)
	ctx._add_button(manual, "定位", ctx._locate_npc_from_card.bind(String(npc_id)))
	var invite_button = ctx._add_button(manual, "邀请同行", ctx._manual_invite_npc.bind(npc_id))
	ctx._set_button_enabled(invite_button, can_interact, "必须在NPC附近才能邀请同行。")
	var gift_button = ctx._add_button(manual, "休息", ctx._show_gift_dialog.bind(npc_id))
	ctx._set_button_enabled(gift_button, can_interact, "必须在NPC附近才能送礼。")
	var martial_button = ctx._add_button(manual, "武斗", ctx._show_martial_duel_rps.bind(npc_id))
	ctx._set_button_enabled(martial_button, can_interact, "必须在NPC附近才能武斗。")
	var wit_button = ctx._add_button(manual, "智斗", ctx._show_wit_duel_sudoku.bind(npc_id))
	ctx._set_button_enabled(wit_button, can_interact, "必须在NPC附近才能智斗。")
	var loot_button = ctx._add_button(manual, "掠夺", ctx._npc_action.bind(npc_id, "掠夺"))
	ctx._set_button_enabled(loot_button, can_interact, "必须在NPC附近才能掠夺。")
	var role_options = World.get_role_options_for_npc(npc_id)
	if not role_options.is_empty():
		var option_label = Label.new()
		option_label.text = "职位选项"
		right.add_child(option_label)
		var options = HBoxContainer.new()
		options.add_theme_constant_override("separation", 6)
		right.add_child(options)
		for option in role_options:
			ctx._add_button(options, String(option), ctx._npc_role_option.bind(npc_id, String(option), dialogue))


# ─── 对话发送 ─────────────────────────────────────────────────────────────

static func _send_npc_dialogue(ctx, npc_id, input, dialogue):
	var text = input.text.strip_edges()
	if text == "":
		ctx._show_notice("请输入对话内容。")
		return
	dialogue.text = "你：%s\n%s：回复中…" % [text, String(World.get_npc(npc_id).get("name", "NPC"))]
	ctx._request_deepseek_dialogue(npc_id, text, dialogue, input)
	input.text = ""

static func _send_npc_dialogue_by_enter(ctx, _submitted_text, npc_id, input, dialogue):
	ctx._send_npc_dialogue(npc_id, input, dialogue)


# ─── DeepSeek AI 对话 ────────────────────────────────────────────────────

static func _request_deepseek_dialogue(ctx, npc_id, player_text, dialogue, input):
	var cfg = World.state.flags.get("ai_dialogue", {})
	var api_key = String(cfg.get("api_key", "")).strip_edges()
	if api_key == "":
		var fallback = World.send_npc_message(npc_id, player_text)
		dialogue.text = "你：%s\n%s回复%s" % [player_text, String(World.get_npc(npc_id).get("name", "NPC")), fallback]
		return
	var url = String(cfg.get("model_site", "https://api.deepseek.com")).strip_edges()
	if url == "":
		url = "https://api.deepseek.com"
	if not url.ends_with("/chat/completions"):
		while url.ends_with("/"):
			url = url.rstrip("/")
		url = url + "/chat/completions"
	var http = HTTPRequest.new()
	ctx.add_child(http)
	var payload = World.build_npc_deepseek_payload(npc_id, player_text)
	var headers = ["Content-Type: application/json", "Authorization: Bearer %s" % api_key]
	http.request_completed.connect(ctx._on_deepseek_dialogue_completed.bind(npc_id, player_text, dialogue, http))
	var err = http.request(url, headers, HTTPClient.METHOD_POST, JSON.stringify(payload))
	if err != OK:
		http.queue_free()
		var fallback = World.send_npc_message(npc_id, player_text)
		dialogue.text = "你：%s\n%s回复%s" % [player_text, String(World.get_npc(npc_id).get("name", "NPC")), fallback]

static func _on_deepseek_dialogue_completed(ctx, result, response_code, headers, body, npc_id, player_text, dialogue, http):
	if http != null:
		http.queue_free()
	var reply = ""
	if result == HTTPRequest.RESULT_SUCCESS and response_code >= 200 and response_code < 300:
		var parsed = JSON.parse_string(body.get_string_from_utf8())
		if parsed is Dictionary:
			var choices = parsed.get("choices", [])
			if choices.size() > 0:
				reply = String(choices[0].get("message", {}).get("content", ""))
	if reply == "":
		reply = World.send_npc_message(npc_id, player_text)
	else:
		World.commit_npc_ai_reply(npc_id, player_text, reply)
	dialogue.text = "你：%s\n%s回复%s" % [player_text, String(World.get_npc(npc_id).get("name", "NPC")), reply]


# ─── NPC 职位选项 ──────────────────────────────────────────────────────

static func _npc_role_option(ctx, npc_id, option, dialogue):
	if String(option) == "产业蓝图构建":
		ctx._show_butler_industry_ai_panel(npc_id)
		return
	var text = "我想选择职位选项%s" % option
	dialogue.text = "你：%s\n%s：回复中…" % [text, String(World.get_npc(npc_id).get("name", "NPC"))]
	ctx._request_deepseek_dialogue(npc_id, text, dialogue, null)


# ─── 概念文本 / 概念详情 ──────────────────────────────────────────────────

static func _concept_text(ctx, name):
	var concepts = {
		"招揽": "招揽：尝试让NPC加入队伍、家族或阵营的标准事件。正式判定会读取关系、利益、家族立场、王国归属和AI对话承诺。",
		"过户": "过户：NPC、资产、产业、村庄或城镇改变归属的标准事件。正式判定会关注合法性、价格、双方权力和见证人。",
		"求娶": "求娶：婚姻与联姻事件入口。它会影响夫妻关系、生育、家族外交和继承谱系。",
		"刺杀": "刺杀：高风险敌对事件。正式系统会读取仇恨、护送地点治安、情报暴露和失败反噬。",
		"和好": "和好：恢复关系的标准事件。AI会判断道歉、赔偿、共同敌人和家族压力是否足以改变关系。",
		"武斗": "武斗：武力切磋小游戏。双方武力值由武力值决定，通过石头剪刀布轮决胜，输者扣武力值。胜利后获得武力经验、好感度，并完成相关任务或事件。",
		"智斗": "智斗：智力切磋小游戏。玩家智力高于NPC越多，数独时限越长。完成数独胜利，胜利后获得智力经验、好感度，并完成相关任务或事件。",
		"切磋仙法": "切磋仙法属于仙法事件，玩家为凡人时不可用。后续读取境界、法术灵根和法器。",
		"未知": "掠夺：夺取资源事件，会影响关系、治安、缉查和战斗风险。",
		"装备": "装备分为武器、防具、坐骑、饰品。装备可以提供六维属性或特殊事件修正，后续会接入打造、掉落、持久和专属词条。",
		"灵根": "灵根是感应、吸纳和运用天地灵气的先天资质。凡人也会显示灵根字样，但只能通过灵根检测、仙门接触或特殊事件后，灵根才会成为突破境界、学习仙法、使用法器和加入仙门的重要条件。无灵根代表暂不能按常规修炼成长，后续通过奇遇、经脉、丹药等特殊历史事件改变。"
	}
	return String(concepts.get(String(name), "该概念尚待充分说明。"))

static func _show_concept_detail(ctx, title, text, return_callable = Callable()):
	ctx._show_modal("概念：%s" % String(title))
	if return_callable.is_valid():
		ctx._set_modal_restore(return_callable)
	else:
		ctx._set_modal_restore(ctx._show_concept_codex)
	ctx._add_label(String(text))
	if String(title) == "商品":
		ctx._add_button(ctx.modal_body, "打开商品百科", ctx._show_concept_items)
	elif String(title) == "产业":
		ctx._add_button(ctx.modal_body, "查看产业", ctx._show_concept_industries)
	ctx._add_button(ctx.modal_body, "休息", return_callable if return_callable.is_valid() else ctx._show_concept_codex)
