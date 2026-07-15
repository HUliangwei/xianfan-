# 子控制器 — 从 location_services_controller.gd 拆分
# 酒馆相关：场景、NPC卡片、老板对话、住宿/娱乐/招募

const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const ArtResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")


static func _show_tavern_scene(ctx):
	ctx._show_modal("酒馆")
	ctx._set_modal_restore(ctx._show_tavern_scene)
	ctx.scene_panel.visible = false
	World.set_paused(false)
	World.lock_time_scale(1, "tavern")  # 酒馆内锁定为最慢倍速
	if ctx.has_node("/root/AudioManager"):
		AudioManager.play_ambient("tavern_ambient_loop")
	# 酒馆老板有专属标签
	var tavern_npcs = World.get_npcs_at_scene(String(World.state.current_location_id), "tavern")
	for npc in tavern_npcs:
		var npc_id = String(npc.get("id", ""))
		if npc_id == "":
			continue
		var tags: Array = npc.get("tags", [])
		if not tags.has("酒馆老板"):
			tags.append("酒馆老板")
			npc["tags"] = tags
	var tavern_scene = load("res://scenes/tavern/tavern_scene.tscn").instantiate()
	tavern_scene.npc_selected.connect(ctx._show_tavern_npc_card)
	tavern_scene.boss_requested.connect(ctx._tavern_boss_dialog)
	tavern_scene.ui_action_requested.connect(ctx._on_tavern_ui_action)
	tavern_scene.leave_requested.connect(ctx._leave_tavern_scene)
	ctx.modal_body.add_child(tavern_scene)
	ctx._add_label("点击酒馆出入口可离开酒馆")
	ctx._show_shared_bottom_bar_over_modal()

static func _leave_tavern_scene(ctx):
	if ctx.npc_state.leaving_tavern:
		return
	ctx.npc_state.leaving_tavern = true
	var tavern_scene = ctx.modal_body.find_child("TavernScene", true, false)
	if tavern_scene != null:
		if tavern_scene.leave_requested.is_connected(ctx._leave_tavern_scene):
			tavern_scene.leave_requested.disconnect(ctx._leave_tavern_scene)
		if tavern_scene.npc_selected.is_connected(ctx._show_tavern_npc_card):
			tavern_scene.npc_selected.disconnect(ctx._show_tavern_npc_card)
		if tavern_scene.boss_requested.is_connected(ctx._tavern_boss_dialog):
			tavern_scene.boss_requested.disconnect(ctx._tavern_boss_dialog)
		if tavern_scene.ui_action_requested.is_connected(ctx._on_tavern_ui_action):
			tavern_scene.ui_action_requested.disconnect(ctx._on_tavern_ui_action)
		tavern_scene.queue_free()
	ctx.mode = "map"
	World.unlock_time_scale("tavern")  # 离开酒馆解除时间锁定
	World.enter_location(World.state.current_location_id)
	World.set_paused(true)
	ctx._refresh_all()
	ctx._open_shell_action(&"location.scene", {"location_id": String(World.state.current_location_id)})
	ctx._play_ui_sound("tavern_step_exit")
	if ctx.has_node("/root/AudioManager"):
		AudioManager.stop_ambient()
	ctx._close_modal()
	ctx._show_notice("已离开酒馆，回到当前地点。")
	ctx.npc_state.leaving_tavern = false

static func _show_tavern_npc_card(ctx, npc_id):
	ctx._open_shell_page(&"character", {"npc_id": npc_id, "tab": 0, "force_interact": true})
	ctx._add_button(ctx.modal_body, "返回酒馆", ctx._return_to_existing_tavern_scene)

static func _return_to_existing_tavern_scene(ctx):
	ctx._close_sub_modal()
	ctx.modal_title = ctx.main_modal_title
	ctx.modal_body = ctx.main_modal_body
	if ctx.main_modal_title != null:
		ctx.main_modal_title.text = "酒馆"
	if ctx.modal_layer != null:
		ctx.modal_layer.visible = true
		ctx.modal_layer.move_to_front()
	ctx._show_shared_bottom_bar_over_modal()

static func _show_tavern_boss_quick_menu(ctx):
	ctx._show_modal("酒馆老板")
	ctx._set_modal_restore(ctx._show_tavern_boss_quick_menu)
	ctx._add_label("欢迎光临！请问需要什么服务？")
	ctx._add_button(ctx.modal_body, "住宿：每日恢复10体力（10金币/天）", func():
		if World.get_market_player_total_money() < 10:
			ctx._show_notice("资金不足，住宿需10金币。")
			return
		ctx.npc_state.resting_active = true
		ctx.npc_state.resting_cost_per_day = 10
		ctx._hide_modal()
		ctx._show_notice("已办理入住。每日恢复10体力，自动扣除10金币。点击「停止停留」退出住宿。")
		World.set_paused(false)
		ctx.mode = "location"
		# 刷新界面，scene_cards 会出现「停留」按钮
		ctx._refresh_all()
	)

	ctx._add_button(ctx.modal_body, "请客：提升在场NPC好感（50金币）", func():
		if World.get_market_player_total_money() >= 50:
			World.spend_market_player_money(50)
			var location = World.get_current_location()
			for npc in World.get_npcs_at_scene(String(location.get("id", "")), "tavern"):
				World.change_npc_relation(String(npc.get("id", "")), 3)
			ctx._hide_modal()
			ctx._show_notice("宴请完成，在场NPC好感+3。花费50金币。")
		else:
			ctx._show_notice("资金不足，请客需50金币。")
	)
	ctx._add_button(ctx.modal_body, "招募士兵", func():
		ctx._hide_modal()
		ctx._show_soldier_recruit_screen()
	)
	ctx._add_button(ctx.modal_body, "停留休息", func():
		ctx._hide_modal()
		ctx._show_rest_screen()
	)
	ctx._add_button(ctx.modal_body, "关闭", ctx._hide_modal)

static func _tavern_boss_dialog(ctx):
	# 关闭酒馆模态的shell页面
	var current: Node = ctx.get_parent()
	while current != null:
		if current.has_method("close_page"):
			current.call("close_page")
			break
		current = current.get_parent()
	ctx._show_modal("酒馆老板")
	ctx._set_modal_restore(ctx._tavern_boss_dialog)
	ctx._add_label(ctx._tavern_boss_local_info())
	ctx._add_button(ctx.modal_body, "住宿：恢复体力", ctx._tavern_lodge)
	ctx._add_button(ctx.modal_body, "请客：提升在场NPC好感", ctx._tavern_entertain)
	ctx._add_button(ctx.modal_body, "招募士兵", ctx._show_soldier_recruit_screen)
	ctx._add_button(ctx.modal_body, "关闭", ctx._hide_modal)

static func _tavern_boss_local_info(ctx):
	var location = World.get_current_location()
	var parts = []
	parts.append("酒馆老板：客官是住宿，还是娱乐？")
	parts.append("%s｜户%d｜驻%d" % [String(location.get("name", "未知")), int(location.get("households", 0)), World.get_location_garrison_total(String(location.get("id", "")))])
	var best_item = ""
	var best_price = -1
	for item_id in location.get("market_goods", {}).keys():
		var price = World.get_market_price(String(location.get("id", "")), String(item_id))
		if price > best_price:
			best_price = price
			best_item = String(item_id)
	if best_item != "":
		parts.append("老板压低声音说：今日%s单价%d，商贩多半会囤这门货。" % [String(World.get_item(best_item).get("name", best_item)), best_price])
	parts.append("提示词来源：对话代入感AI。正式联网后，老板会按市场、商队、NPC和近期事件个性化回复。")
	return "\n".join(parts)

static func _tavern_recruit_soldiers(ctx):
	var before = 0
	for unit in World.state.player_soldier_units:
		before += int(unit.get("count", 0))
	World.recruit_soldiers(10)
	var after = 0
	for unit in World.state.player_soldier_units:
		after += int(unit.get("count", 0))
	if after > before:
		ctx._show_notice("招募成功！新增%d名士兵，当前总数%d" % [after - before, after])
	else:
		ctx._show_notice("招募失败：金币不足或条件不满足。")
	ctx._tavern_boss_dialog()

static func _tavern_lodge(ctx):
	World.state.player_vitality = 100
	ctx._show_notice("你在酒馆住宿，体力恢复到100。")
	ctx._hide_modal()

static func _tavern_entertain(ctx):
	var location = World.get_current_location()
	for npc in World.get_npcs_at_scene(String(location.get("id", "")), "tavern"):
		World.change_npc_relation(String(npc.get("id", "")), 1)
	ctx._show_notice("你在酒馆宴饮娱乐，在场NPC好感略有提升。")
	ctx._hide_modal()

static func _show_shared_bottom_bar_over_modal(ctx):
	ctx.bottom_time_panel.visible = true
	ctx.left_menu.visible = true
	ctx.right_menu.visible = true
	ctx.bottom_time_panel.move_to_front()
	ctx.left_menu.move_to_front()
	ctx.right_menu.move_to_front()

static func _on_tavern_ui_action(ctx, action_name):
	if action_name.begins_with("open_character:"):
		var parts: Array = action_name.split(":")
		var npc_id: String = parts[1] if parts.size() > 1 else ""
		ctx._open_shell_page(&"character", {"npc_id": npc_id, "tab": 0, "force_interact": true})
	elif action_name == "角色":
		ctx._open_shell_page(&"character")
	elif action_name == "休息":
		ctx._open_shell_page(&"inventory")
	elif action_name == "休息":
		ctx._open_shell_page(&"military_transfer")
	elif action_name == "休息":
		ctx._open_shell_page(&"family", {"family_id": World.state.player_family_id})
	elif action_name == "休息":
		ctx._open_shell_page(&"kingdom", {"kingdom_id": String(World.get_player_family().get("kingdom_id", ""))})
	elif action_name == "产业":
		ctx._open_shell_page(&"industry")
	elif action_name == "情报":
		ctx._open_shell_page(&"intelligence")
	elif action_name == "休息":
		ctx._open_shell_page(&"task")
	elif action_name == "系统":
		ctx._open_shell_page(&"system")
	elif action_name == "存档":
		ctx._tavern_recruit_soldiers()
	else:
		ctx._show_notice("打开%s面板。稍后接入功能。" % action_name)
