# war_battle_controller.gd — 战争战斗路由器
# Design rule:
# - main_screen.gd remains the public router/facade.
# - Controller methods are static and receive `ctx`, the MainScreen instance.
# - This keeps existing callbacks and external calls compatible while reducing file size.
# - All logic delegated to sub-controllers.

const WarBattleUiController = preload("res://scripts/ui/controllers/war_battle_ui_controller.gd")
const WarBattleLogicController = preload("res://scripts/ui/controllers/war_battle_logic_controller.gd")
const WarBattleInputController = preload("res://scripts/ui/controllers/war_battle_input_controller.gd")

# ---- UI 子控制器 (WarBattleUiController) ----

static func _build_war_battle_layer(ctx):
	return WarBattleUiController._build_war_battle_layer(ctx)

static func _update_war_battle_ui(ctx):
	return WarBattleUiController._update_war_battle_ui(ctx)

static func _update_war_speed_buttons(ctx):
	return WarBattleUiController._update_war_speed_buttons(ctx)

static func _update_unit_label(ctx, unit):
	return WarBattleUiController._update_unit_label(ctx, unit)

static func _show_battle_result(ctx, title, is_victory):
	return WarBattleUiController._show_battle_result(ctx, title, is_victory)

# ---- Logic 子控制器 (WarBattleLogicController) ----

static func _start_grass_battle(ctx, enemy_npc_id = "", enemy_label = "敌方队伍", enemy_soldiers = 16):
	return WarBattleLogicController._start_grass_battle(ctx, enemy_npc_id, enemy_label, enemy_soldiers)

static func _start_war_battle(ctx, enemy_npc_id, enemy_label, enemy_soldiers):
	return WarBattleLogicController._start_war_battle(ctx, enemy_npc_id, enemy_label, enemy_soldiers)

static func _spawn_war_units(ctx, side, enemy_count = 0):
	return WarBattleLogicController._spawn_war_units(ctx, side, enemy_count)

static func _create_war_unit_node(ctx, parent, side, unit_type, count, martial, defense, hp, index):
	return WarBattleLogicController._create_war_unit_node(ctx, parent, side, unit_type, count, martial, defense, hp, index)

static func _get_equipment_defense(ctx, equipment):
	return WarBattleLogicController._get_equipment_defense(ctx, equipment)

static func _update_war_battle(ctx, delta):
	return WarBattleLogicController._update_war_battle(ctx, delta)

static func _war_battle_tick(ctx):
	return WarBattleLogicController._war_battle_tick(ctx)

static func _resolve_combat(ctx, attacker, defender):
	return WarBattleLogicController._resolve_combat(ctx, attacker, defender)

static func _update_war_unit_movement(ctx, delta):
	return WarBattleLogicController._update_war_unit_movement(ctx, delta)

static func _cleanup_dead_units(ctx):
	return WarBattleLogicController._cleanup_dead_units(ctx)

static func _find_nearest_enemy(ctx, unit, target_side):
	return WarBattleLogicController._find_nearest_enemy(ctx, unit, target_side)

# ---- Input 子控制器 (WarBattleInputController) ----

static func _handle_war_battle_input(ctx, event):
	return WarBattleInputController._handle_war_battle_input(ctx, event)

static func _set_war_speed(ctx, speed: float):
	return WarBattleInputController._set_war_speed(ctx, speed)

static func _on_war_pause_toggle(ctx):
	return WarBattleInputController._on_war_pause_toggle(ctx)

static func _check_war_battle_end(ctx):
	return WarBattleInputController._check_war_battle_end(ctx)

static func _on_battle_claim_reward(ctx, is_victory):
	return WarBattleInputController._on_battle_claim_reward(ctx, is_victory)

static func _end_war_battle(ctx, title, text):
	return WarBattleInputController._end_war_battle(ctx, title, text)

static func _on_war_retreat_pressed(ctx):
	return WarBattleInputController._on_war_retreat_pressed(ctx)

static func _restart_war_battle(ctx):
	return WarBattleInputController._restart_war_battle(ctx)

# ---- 空桩函数 ----

static func _refresh_battle_layer(ctx, extra = ""):
	return WarBattleInputController._refresh_battle_layer(ctx, extra)

static func _handle_battle_key(ctx, event):
	return WarBattleInputController._handle_battle_key(ctx, event)

static func _handle_battle_mouse(ctx, event):
	return WarBattleInputController._handle_battle_mouse(ctx, event)

static func _tick_battle_ai(ctx, extra):
	return WarBattleInputController._tick_battle_ai(ctx, extra)

static func _check_battle_end(ctx):
	return WarBattleInputController._check_battle_end(ctx)

static func _end_battle(ctx, title, text):
	return WarBattleInputController._end_battle(ctx, title, text)

static func _on_retreat_pressed(ctx):
	pass
