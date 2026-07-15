# npc_interaction_controller.gd — NPC 交互路由器
# 已拆分为子控制器，本文件仅保留转发函数。
const NpcDialogueController = preload("res://scripts/ui/controllers/npc_dialogue_controller.gd")
const NpcDuelController = preload("res://scripts/ui/controllers/npc_duel_controller.gd")
const NpcGiftController = preload("res://scripts/ui/controllers/npc_gift_controller.gd")

# ─── 对话 / AI（→ NpcDialogueController） ────────────────────────────────

static func _show_npc_card(ctx, npc_id):
	return NpcDialogueController._show_npc_card(ctx, npc_id)

static func _send_npc_dialogue(ctx, npc_id, input, dialogue):
	return NpcDialogueController._send_npc_dialogue(ctx, npc_id, input, dialogue)

static func _send_npc_dialogue_by_enter(ctx, _submitted_text, npc_id, input, dialogue):
	return NpcDialogueController._send_npc_dialogue_by_enter(ctx, _submitted_text, npc_id, input, dialogue)

static func _request_deepseek_dialogue(ctx, npc_id, player_text, dialogue, input):
	return NpcDialogueController._request_deepseek_dialogue(ctx, npc_id, player_text, dialogue, input)

static func _on_deepseek_dialogue_completed(ctx, result, response_code, headers, body, npc_id, player_text, dialogue, http):
	return NpcDialogueController._on_deepseek_dialogue_completed(ctx, result, response_code, headers, body, npc_id, player_text, dialogue, http)

static func _npc_role_option(ctx, npc_id, option, dialogue):
	return NpcDialogueController._npc_role_option(ctx, npc_id, option, dialogue)

static func _concept_text(ctx, name):
	return NpcDialogueController._concept_text(ctx, name)

static func _show_concept_detail(ctx, title, text, return_callable = Callable()):
	return NpcDialogueController._show_concept_detail(ctx, title, text, return_callable)

# ─── 武斗 / 智斗（→ NpcDuelController） ─────────────────────────────────

static func _show_martial_duel_rps(ctx, npc_id):
	return NpcDuelController._show_martial_duel_rps(ctx, npc_id)

static func _start_martial_duel_rps(ctx, npc_id, player_hp, npc_hp):
	return NpcDuelController._start_martial_duel_rps(ctx, npc_id, player_hp, npc_hp)

static func _show_martial_duel_round(ctx):
	return NpcDuelController._show_martial_duel_round(ctx)

static func _martial_duel_choose(ctx, choice):
	return NpcDuelController._martial_duel_choose(ctx, choice)

static func _rps_result(ctx, a, b):
	return NpcDuelController._rps_result(ctx, a, b)

static func _show_wit_duel_sudoku(ctx, npc_id):
	return NpcDuelController._show_wit_duel_sudoku(ctx, npc_id)

static func _start_wit_duel_sudoku(ctx, npc_id, limit):
	return NpcDuelController._start_wit_duel_sudoku(ctx, npc_id, limit)

static func _update_wit_countdown(ctx, label):
	return NpcDuelController._update_wit_countdown(ctx, label)

static func _update_wit_countdown_tick(ctx, label):
	return NpcDuelController._update_wit_countdown_tick(ctx, label)

static func _submit_wit_duel_sudoku(ctx, npc_id, inputs):
	return NpcDuelController._submit_wit_duel_sudoku(ctx, npc_id, inputs)

static func _apply_duel_reward(ctx, npc_id, stat_id, label):
	return NpcDuelController._apply_duel_reward(ctx, npc_id, stat_id, label)

static func _apply_duel_failure(ctx, npc_id, label, reason):
	return NpcDuelController._apply_duel_failure(ctx, npc_id, label, reason)

# ─── 送礼 / 交互 / 事件 / 外交 / 管家 / 通用工具（→ NpcGiftController） ──

static func _show_gift_dialog(ctx, npc_id):
	return NpcGiftController._show_gift_dialog(ctx, npc_id)

static func _give_gift_to_npc(ctx, npc_id, item_id, amount_input):
	return NpcGiftController._give_gift_to_npc(ctx, npc_id, item_id, amount_input)

static func _give_money_gift_to_npc(ctx, npc_id, money_input):
	return NpcGiftController._give_money_gift_to_npc(ctx, npc_id, money_input)

static func _format_gift_tags(ctx, tags):
	return NpcGiftController._format_gift_tags(ctx, tags)

static func _gift_preview_multiplier(ctx, npc, item):
	return NpcGiftController._gift_preview_multiplier(ctx, npc, item)

static func _add_npc_standard_event_grid(ctx, parent, npc_id):
	return NpcGiftController._add_npc_standard_event_grid(ctx, parent, npc_id)

static func _npc_action(ctx, npc_id, action_name):
	return NpcGiftController._npc_action(ctx, npc_id, action_name)

static func _is_player_mortal(ctx):
	return NpcGiftController._is_player_mortal(ctx)

static func _show_npc_diplomacy_panel(ctx, npc_id):
	return NpcGiftController._show_npc_diplomacy_panel(ctx, npc_id)

static func _diplomacy_ai_prototype_action(ctx, npc_id, tactic):
	return NpcGiftController._diplomacy_ai_prototype_action(ctx, npc_id, tactic)

static func _show_butler_industry_ai_panel(ctx, npc_id):
	return NpcGiftController._show_butler_industry_ai_panel(ctx, npc_id)

static func _create_butler_blueprint_from_input(ctx, input):
	return NpcGiftController._create_butler_blueprint_from_input(ctx, input)

static func _discover_raw_material_from_input(ctx, input):
	return NpcGiftController._discover_raw_material_from_input(ctx, input)

static func _invite_npc_to_team(ctx, npc_id):
	return NpcGiftController._invite_npc_to_team(ctx, npc_id)

static func _format_inventory_with_descriptions(ctx, inventory):
	return NpcGiftController._format_inventory_with_descriptions(ctx, inventory)

static func _set_button_enabled(ctx, button, enabled, tooltip_text = ""):
	return NpcGiftController._set_button_enabled(ctx, button, enabled, tooltip_text)

static func _npc_location_summary(ctx, npc):
	return NpcGiftController._npc_location_summary(ctx, npc)

static func _locate_npc_from_card(ctx, npc_id):
	return NpcGiftController._locate_npc_from_card(ctx, npc_id)

static func _add_equipment_links(ctx, parent, equipment):
	return NpcGiftController._add_equipment_links(ctx, parent, equipment)

static func _manual_invite_npc(ctx, npc_id):
	return NpcGiftController._manual_invite_npc(ctx, npc_id)

static func _get_npc_model_2d_path(ctx, npc):
	return NpcGiftController._get_npc_model_2d_path(ctx, npc)

static func _get_npc_portrait_path(ctx, npc):
	return NpcGiftController._get_npc_portrait_path(ctx, npc)

static func _load_runtime_texture(ctx, path):
	return NpcGiftController._load_runtime_texture(ctx, path)
