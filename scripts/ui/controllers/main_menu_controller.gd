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


static func _toggle_pause(ctx):
	World.toggle_pause()

static func _set_speed_1(ctx):
	World.set_time_scale(1)

static func _set_speed_10(ctx):
	World.set_time_scale(10)

static func _set_speed_30(ctx):
	World.set_time_scale(30)

static func _on_left_menu_pressed(ctx, name):
	var page_ids = {"角色": &"character", "宠物": &"pet", "队伍": &"military_transfer", "背包": &"inventory"}
	if page_ids.has(name):
		if name == "队伍":
			ctx._open_shell_page(&"military_transfer", {
				"left_type": "disband",
				"left_data": {},
				"right_type": "player_team",
				"right_data": {},
				"allowed_panels": ["player_team", "disband"],
			})
			return
		if ctx._open_shell_page(page_ids[name]):
			return
	ctx._show_notice("打开%s面板失败。" % name)

static func _show_team_screen(ctx):
	ctx._show_modal("休息")
	ctx._set_modal_restore(ctx._show_team_screen)
	var summary = World.get_player_soldier_summary()
	var monthly = ctx._soldier_monthly_costs()
	ctx._add_label("队伍人数%d｜同行NPC%d｜士兵：%d｜士气：%d\n每月军饷%d金币｜每月耗粮%d\n士兵隶属于同队伍的玩家或NPC；装备由兵种锁定，后续仙法等单位会接入同一战斗框架。" % [World.get_team_count(), World.state.followers.size(), int(World.state.player_soldiers), int(World.state.player_morale), int(monthly.get("money", 0)), int(monthly.get("food", 0))])
	for type_id in summary.keys():
		var t = World.get_soldier_type(String(type_id))
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		ctx.modal_body.add_child(row)
		var label = Label.new()
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.text = "%s × %d｜阶%d｜体%d｜武%d｜薪%d｜粮%d｜装备：%s" % [String(t.get("name", type_id)), int(summary[type_id]), int(t.get("tier", 0)), int(t.get("hp", 0)), int(t.get("martial", 0)), int(t.get("salary", 0)), int(t.get("food", 0)), ",".join(t.get("equipment", []))]
		row.add_child(label)
		for next_id in t.get("can_upgrade_to", []):
			ctx._add_button(row, "%s" % String(World.get_soldier_type(String(next_id)).get("name", next_id)), ctx._upgrade_soldier_and_reopen.bind(String(type_id), String(next_id), 5))
	if World.state.followers.is_empty():
		ctx._add_label("同行NPC：无")
	else:
		for npc_id in World.state.followers:
			var npc = World.get_npc(String(npc_id))
			ctx._add_label("%s%s｜关系%d" % [String(npc.get("name", npc_id)), String(npc.get("role", "")), int(npc.get("relation_to_player", 0))])
	ctx._add_button(ctx.modal_body, "士兵气", ctx._start_war_battle.bind("", "士兵气", 20))
	ctx._add_button(ctx.modal_body, "关闭", ctx._hide_modal)

static func _soldier_monthly_costs(ctx):
	var money = 0
	var food = 0
	for unit in World.state.player_soldier_units:
		var t = World.get_soldier_type(String(unit.get("type_id", "villager")))
		var count = int(unit.get("count", 0))
		money += count * int(t.get("salary", 1))
		food += count * int(t.get("food", 1))
	return {"money": money, "food": food}

static func _upgrade_soldier_and_reopen(ctx, from_type, to_type, amount):
	World.upgrade_soldiers(String(from_type), String(to_type), int(amount))
	ctx._open_shell_page(&"military_transfer")

static func _on_right_menu_pressed(ctx, name):
	var page_ids = {"家族": &"family", "王国": &"kingdom", "任务": &"task", "情报": &"intelligence", "史记": &"chronicle", "系统": &"system"}
	if page_ids.has(name) and ctx._open_shell_page(page_ids[name]):
		return
	if name == "产业":
		ctx._open_shell_page(&"industry")
		return
	ctx._show_notice("打开%s面板失败。" % name)

static func _open_shell_page(ctx, page_id: StringName, context: Dictionary = {}) -> bool:
	var current: Node = ctx.get_parent()
	while current != null:
		if current.has_method("open_page"):
			current.call("open_page", page_id, context)
			return true
		current = current.get_parent()
	return false


static func _open_shell_action(ctx, action: StringName, context: Dictionary = {}) -> bool:
	var current: Node = ctx.get_parent()
	while current != null:
		if current.has_method("open_action"):
			current.call("open_action", action, context)
			return true
		current = current.get_parent()
	return false

static func _show_player_industries_screen(ctx):
	ctx._show_modal("查看产业")
	ctx._set_modal_restore(ctx._show_player_industries_screen)
	ctx._add_family_money_transfer_controls()
	var found = false
	for industry_id in World.state.local_industries.keys():
		var industry = World.state.local_industries[industry_id]
		var shares = industry.get("shares", {})
		var share = int(shares.get(World.state.player_family_id, 0))
		if share <= 0:
			continue
		found = true
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		ctx.modal_body.add_child(row)
		var label = Label.new()
		var loc = World.get_location(String(industry.get("location_id", "")))
		label.text = "%s｜所在地%s｜占%d%%｜周期%d｜上月利润%d｜输入%s｜输出%s" % [String(industry.get("name", industry_id)), String(loc.get("name", industry.get("location_id", ""))), share, int(industry.get("expected_scale", 0)), int(industry.get("last_month_profit", 0)), ctx._format_goods_dict(industry.get("input_goods", {})), ctx._format_goods_dict(industry.get("output_goods", {}))]
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(label)
		ctx._add_button(row, "休息", func(): ctx._open_shell_page(&"industry", {"industry_id": String(industry_id)}))
		ctx._add_button(row, "投资100", func(): World.invest_industry(String(industry_id), 100); ctx._open_shell_page(&"industry"))
		ctx._add_button(row, "撤资100", func(): World.divest_industry(String(industry_id), 100); ctx._open_shell_page(&"industry"))
	if not found:
		ctx._add_label("玩家家族当前没有持股产业。")
	ctx._add_button(ctx.modal_body, "关闭", ctx._hide_modal)

static func _change_distribution_ratio(ctx, delta):
	World.set_player_family_distribution_ratio(float(World.state.player_family_distribution_ratio) + float(delta))
	ctx._open_shell_page(&"industry")

static func _request_family_money_100(ctx):
	World.request_family_money(100)
	ctx._open_shell_page(&"industry")

static func _add_family_money_transfer_controls(ctx):
	var family = World.get_player_family()
	var resources = family.get("resources", {})
	var is_head = String(family.get("head_npc_id", "")) == "player_001"
	var personal_money = World.get_player_carried_money()
	var family_money = int(resources.get("money", 0))
	if not is_head:
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		ctx.modal_body.add_child(row)
		ctx._add_button(row, "申请国库100", ctx._request_family_money_100)
		ctx._add_button(row, "捐献资产金100", ctx._transfer_player_family_money.bind(-100))
		return
	var box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	ctx.modal_body.add_child(box)
	var label = Label.new()
	label.text = "资金调拨："
	box.add_child(label)
	var slider = HSlider.new()
	slider.min_value = -personal_money
	slider.max_value = family_money
	slider.step = 10
	slider.value = 0
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(ctx._update_family_money_transfer_preview.bind(label))
	box.add_child(slider)
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	ctx._add_button(row, "确认调拨", ctx._confirm_family_money_transfer.bind(slider))
	ctx._add_button(row, "休息", ctx._reset_family_money_transfer.bind(slider, label))
	ctx._update_family_money_transfer_preview(0.0, label)

static func _update_family_money_transfer_preview(ctx, value, label):
	var amount = int(round(float(value) / 10.0) * 10)
	if amount > 0:
		label.text = "资金调拨：家族资金 -> 个人资金 %d" % amount
	elif amount < 0:
		label.text = "资金调拨：个人资金 -> 家族资金 %d" % -amount
	else:
		label.text = "资金调拨："

static func _confirm_family_money_transfer(ctx, slider):
	var amount = int(round(float(slider.value) / 10.0) * 10)
	World.transfer_player_family_money(amount)
	ctx._open_shell_page(&"industry")

static func _reset_family_money_transfer(ctx, slider, label):
	slider.value = 0
	ctx._update_family_money_transfer_preview(0.0, label)

static func _transfer_player_family_money(ctx, amount):
	World.transfer_player_family_money(int(amount))
	ctx._open_shell_page(&"industry")

static func _restore_system_pause_if_needed(ctx):
	if ctx.modal_state.system_pause_restore_active:
		World.set_paused(ctx.modal_state.system_pause_was_paused)
		ctx.modal_state.system_pause_restore_active = false
