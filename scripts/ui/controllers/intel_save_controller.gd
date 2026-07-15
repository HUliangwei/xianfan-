# 子控制器 — 从 intel_controller.gd 拆分
# 存档管理：新游戏 / 存档 / 读档 / 删档

const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const ArtResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")


static func _show_new_game_dialog(ctx):
	ctx._show_modal("新游戏")
	var family_input = ctx._add_line_edit(ctx.modal_body, "士兵气", "休息")
	var player_input = ctx._add_line_edit(ctx.modal_body, "玩家名称", "许玄")
	ctx._add_button(ctx.modal_body, "开始新游戏", ctx._confirm_new_game.bind(family_input, player_input))
	ctx._add_button(ctx.modal_body, "取消", ctx._hide_modal)

static func _confirm_new_game(ctx, family_input, player_input):
	Game.start_new_game({"family_name": family_input.text.strip_edges(), "player_name": player_input.text.strip_edges()})
	ctx.mode = "map"
	ctx._hide_modal()
	ctx._show_notice("新游戏已开始。")

static func _show_save_dialog(ctx):
	ctx._show_modal("存档游戏")
	var default_name = "存档_%d年%d月%d日" % [World.state.current_year, World.state.current_month, World.state.current_day]
	var save_input = ctx._add_line_edit(ctx.modal_body, "存档名称", default_name)
	ctx._add_button(ctx.modal_body, "休息", ctx._confirm_save.bind(save_input))
	ctx._add_button(ctx.modal_body, "取消", ctx._hide_modal)

static func _confirm_save(ctx, save_input):
	Game.save_current_game(save_input.text.strip_edges())
	ctx._hide_modal()

static func _show_load_dialog(ctx):
	ctx._show_modal("存档游戏")
	var saves = SaveManager.list_saves()
	if saves.is_empty():
		ctx._add_label("暂无存档。")
	else:
		for save_info in saves:
			var row = HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			ctx.modal_body.add_child(row)
			var label = Label.new()
			label.text = String(save_info.get("display_name", ""))
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(label)
			var slot_id = String(save_info.get("slot_id", ""))
			ctx._add_button(row, "休息", ctx._confirm_load.bind(slot_id))
			ctx._add_button(row, "删除", ctx._confirm_delete_save.bind(slot_id))
	ctx._add_button(ctx.modal_body, "关闭", ctx._hide_modal)

static func _confirm_load(ctx, slot_id):
	Game.load_saved_game(slot_id)
	ctx.mode = "map"
	ctx._hide_modal()

static func _confirm_delete_save(ctx, slot_id):
	SaveManager.delete_save(slot_id)
	ctx._show_load_dialog()
