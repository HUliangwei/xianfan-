# 路由器 — 从 location_services_controller.gd 拆分
# 所有函数均转发到子控制器，保持外部调用兼容。
# 子控制器：TavernController / HomeController / CaravanController

const TavernController = preload("res://scripts/ui/controllers/tavern_controller.gd")
const HomeController = preload("res://scripts/ui/controllers/home_controller.gd")
const CaravanController = preload("res://scripts/ui/controllers/caravan_controller.gd")


# ── 酒馆（TavernController） ──

static func _show_tavern_scene(ctx):
	TavernController._show_tavern_scene(ctx)

static func _leave_tavern_scene(ctx):
	TavernController._leave_tavern_scene(ctx)

static func _show_tavern_npc_card(ctx, npc_id):
	TavernController._show_tavern_npc_card(ctx, npc_id)

static func _return_to_existing_tavern_scene(ctx):
	TavernController._return_to_existing_tavern_scene(ctx)

static func _show_tavern_boss_quick_menu(ctx):
	TavernController._show_tavern_boss_quick_menu(ctx)

static func _tavern_boss_dialog(ctx):
	TavernController._tavern_boss_dialog(ctx)

static func _tavern_boss_local_info(ctx):
	return TavernController._tavern_boss_local_info(ctx)

static func _tavern_recruit_soldiers(ctx):
	TavernController._tavern_recruit_soldiers(ctx)

static func _tavern_lodge(ctx):
	TavernController._tavern_lodge(ctx)

static func _tavern_entertain(ctx):
	TavernController._tavern_entertain(ctx)

static func _show_shared_bottom_bar_over_modal(ctx):
	TavernController._show_shared_bottom_bar_over_modal(ctx)

static func _on_tavern_ui_action(ctx, action_name):
	TavernController._on_tavern_ui_action(ctx, action_name)

# ── 住宅 + 休息 + 村庄资源点 + 村长/城主（HomeController） ──

static func _show_player_home(ctx):
	HomeController._show_player_home(ctx)

static func _home_transfer(ctx, resource_id, amount, to_home):
	HomeController._home_transfer(ctx, resource_id, amount, to_home)

static func _move_home_here(ctx):
	HomeController._move_home_here(ctx)

static func _buy_home_here(ctx):
	HomeController._buy_home_here(ctx)

static func _show_rest_screen(ctx):
	HomeController._show_rest_screen(ctx)

static func _stop_resting(ctx):
	HomeController._stop_resting(ctx)

static func _process_rest_daily(ctx):
	HomeController._process_rest_daily(ctx)

static func _show_village_production_screen(ctx):
	HomeController._show_village_production_screen(ctx)

static func _generate_default_village_outputs_for_display(ctx, loc: Dictionary) -> Dictionary:
	return HomeController._generate_default_village_outputs_for_display(ctx, loc)

static func _adjust_village_raw_output(ctx, location_id, item_id, delta):
	HomeController._adjust_village_raw_output(ctx, location_id, item_id, delta)

static func _show_village_head_quick_menu(ctx):
	HomeController._show_village_head_quick_menu(ctx)

static func _show_town_lord_quick_menu(ctx):
	HomeController._show_town_lord_quick_menu(ctx)

# ── 商队 + 招募士兵（CaravanController） ──

static func _show_caravan_dialog(ctx, caravan_id):
	CaravanController._show_caravan_dialog(ctx, caravan_id)

static func _buy_from_caravan(ctx, caravan_id, item_id, slider):
	CaravanController._buy_from_caravan(ctx, caravan_id, item_id, slider)

static func _rob_caravan(ctx, caravan_id):
	CaravanController._rob_caravan(ctx, caravan_id)

static func _add_caravan_table(ctx, filter):
	CaravanController._add_caravan_table(ctx, filter)

static func _add_caravan_table_to(ctx, filter, parent):
	CaravanController._add_caravan_table_to(ctx, filter, parent)

static func _add_caravan_row(ctx, caravan_id, caravan):
	CaravanController._add_caravan_row(ctx, caravan_id, caravan)

static func _add_caravan_row_to(ctx, caravan_id, caravan, parent):
	CaravanController._add_caravan_row_to(ctx, caravan_id, caravan, parent)

static func _show_soldier_recruit_screen(ctx):
	CaravanController._show_soldier_recruit_screen(ctx)

static func _do_recruit_soldiers(ctx, soldier_type: String, count: int, cost_per_unit: int):
	CaravanController._do_recruit_soldiers(ctx, soldier_type, count, cost_per_unit)
