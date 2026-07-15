# Auto-split from main_screen.gd.
#
# Design rule:
# - main_screen.gd remains the public router/facade.
# - Controller methods are static and receive `ctx`, the MainScreen instance.
# - This keeps existing callbacks and external calls compatible while reducing file size.

const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const SceneEntryCard = preload("res://scripts/ui/components/scene_entry_card.gd")
const LedgerShell = preload("res://scripts/ui/components/ledger_shell.gd")
const ArtResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")


static func _show_developer_debugger(ctx):
	ctx._show_modal("开发/调试器")
	ctx._set_modal_restore(ctx._show_developer_debugger)
	var player = World.get_npc("player_001")
	var stats = player.get("stats", {})
	var family = World.get_player_family()
	var resources = family.get("resources", {})
	ctx._add_label("开发调试面板\n境界%s｜灵根%s\n个人资金%d｜家族资%d｜家族粮%d｜体力%d\n%s" % [String(World.state.player_cultivation_stage), String(World.state.player_spiritual_root), World.get_player_carried_money(), int(resources.get("money", 0)), int(resources.get("food", 0)), int(World.state.player_vitality), ctx._format_character_stats(stats)])
	var stage_row = HBoxContainer.new()
	stage_row.add_theme_constant_override("separation", 6)
	ctx.modal_body.add_child(stage_row)
	ctx._add_button(stage_row, "设为凡人", ctx._debug_set_stage.bind("凡人"))
	ctx._add_button(stage_row, "设为凡人", ctx._debug_set_stage.bind("凡人"))
	ctx._add_button(stage_row, "设为凡人", ctx._debug_set_stage.bind("凡人"))
	var resource_row = HBoxContainer.new()
	resource_row.add_theme_constant_override("separation", 6)
	ctx.modal_body.add_child(resource_row)
	ctx._add_button(resource_row, "资产金 +1000", ctx._debug_add_personal_money.bind(1000))
	ctx._add_button(resource_row, "国库 +1000", ctx._debug_add_family_resource.bind("money", 1000))
	ctx._add_button(resource_row, "家族粮 +1000", ctx._debug_add_family_resource.bind("food", 1000))
	ctx._add_button(resource_row, "士兵气", ctx._debug_set_vitality.bind(100))
	var stat_row = HBoxContainer.new()
	stat_row.add_theme_constant_override("separation", 6)
	ctx.modal_body.add_child(stat_row)
	for stat_id in ["martial", "intelligence", "endurance", "stamina", "command", "charm", "riding"]:
		ctx._add_button(stat_row, "%s +10" % ctx._format_stat_name(stat_id), ctx._debug_add_player_stat.bind(stat_id, 10))
	var item_row = HBoxContainer.new()
	item_row.add_theme_constant_override("separation", 6)
	ctx.modal_body.add_child(item_row)
	for item_id in ["grain", "herb", "iron_sword", "leather_armor", "horse", "war_horse", "mount_spirit_deer", "spirit_jade"]:
		var item = World.get_item(item_id)
		ctx._add_button(item_row, "%s +10" % String(item.get("name", item_id)), ctx._debug_add_item.bind(item_id, 10))
	var codex_mark = "已" if World.is_debug_codex_revealed() else ""
	ctx._add_button(ctx.modal_body, "物品图鉴 %s" % codex_mark, ctx._debug_toggle_reveal_all_codex)
	ctx._add_button(ctx.modal_body, "关闭", ctx._hide_modal)

static func _debug_set_stage(ctx, stage):
	World.state.player_cultivation_stage = String(stage)
	ctx._show_notice("开发/调试器：境界已设为%s。" % String(stage))
	ctx._show_developer_debugger()

static func _debug_add_personal_money(ctx, amount):
	World.state.personal_money["player"] = int(World.state.personal_money.get("player", 0)) + int(amount)
	ctx._show_developer_debugger()

static func _debug_add_family_resource(ctx, resource_id, amount):
	World.state.change_player_family_resource(String(resource_id), int(amount))
	ctx._show_developer_debugger()

static func _debug_set_vitality(ctx, value):
	World.state.player_vitality = int(value)
	ctx._show_developer_debugger()

static func _debug_add_player_stat(ctx, stat_id, amount):
	var player = World.get_npc("player_001")
	var stats = player.get("stats", {})
	stats[String(stat_id)] = int(stats.get(String(stat_id), 0)) + int(amount)
	if String(stat_id) == "intelligence":
		stats["wisdom"] = int(stats.get("intelligence", 0))
	player["stats"] = stats
	World.set_npc("player_001", player)
	ctx._show_developer_debugger()

static func _debug_add_item(ctx, item_id, amount):
	World.state.inventory[String(item_id)] = int(World.state.inventory.get(String(item_id), 0)) + int(amount)
	World.discover_item(String(item_id))
	ctx._show_developer_debugger()

static func _debug_toggle_reveal_all_codex(ctx):
	World.toggle_debug_codex_reveal()
	ctx._show_developer_debugger()
