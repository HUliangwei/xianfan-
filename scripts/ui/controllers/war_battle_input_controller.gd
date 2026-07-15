# 子控制器 — 从 war_battle_controller.gd 拆分
# war_battle_input_controller.gd — 输入处理、速度控制、结束
const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const ArtResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")


static func _handle_war_battle_input(ctx, event):
	if event is InputEventMouseButton:
		var field = ctx.battle_state_dict.war_layer.find_child("WarBattleField", true, false)
		if field == null: return
		var local_pos = field.get_global_mouse_position() - field.global_position

		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			# 左键：选择单位（点选）
			# 点击之前的坐标
			for u in ctx.battle_state_dict.war_state.get("player_units", []):
				if not is_instance_valid(u): continue
				var s = u.get_theme_stylebox("panel")
				if s is StyleBoxFlat:
					s.set_border_width_all(0)
			ctx.battle_state_dict.war_state["selected_units"] = []
			for u in ctx.battle_state_dict.war_state.get("player_units", []):
				if not is_instance_valid(u): continue
				if Rect2(u.position, u.size).has_point(local_pos):
					ctx.battle_state_dict.war_state["selected_units"].append(u)
					# 点选
					var style = u.get_theme_stylebox("panel")
					if style is StyleBoxFlat:
						style.border_color = Color(1, 1, 0)
						style.set_border_width_all(2)

		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			# 右键：命令移动/攻击
			var selected = ctx.battle_state_dict.war_state.get("selected_units", [])
			if selected.is_empty(): return

			# 检查是否点击了敌方单位
			var target_unit = null
			for u in ctx.battle_state_dict.war_state.get("enemy_units", []):
				if not is_instance_valid(u): continue
				if Rect2(u.position, u.size).has_point(local_pos):
					target_unit = u
					break

			for u in selected:
				if not is_instance_valid(u): continue
				if target_unit != null:
					u.set_meta("state", "moving")
					u.set_meta("attack_target", target_unit)
					var approach_pos = target_unit.position + (u.position - target_unit.position).normalized() * 40
					u.set_meta("target_pos", approach_pos)
				else:
					u.set_meta("state", "moving")
					u.set_meta("attack_target", null)
					u.set_meta("target_pos", local_pos)

		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			ctx.battle_state_dict.war_state["camera_zoom"] = min(2.0, float(ctx.battle_state_dict.war_state.get("camera_zoom", 1.0)) + 0.1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			ctx.battle_state_dict.war_state["camera_zoom"] = max(0.5, float(ctx.battle_state_dict.war_state.get("camera_zoom", 1.0)) - 0.1)

	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			ctx._on_war_retreat_pressed()

static func _set_war_speed(ctx, speed: float):
	ctx.battle_state_dict.war_speed_multiplier = speed
	ctx._update_war_speed_buttons()
	ctx._show_notice("全面战争加速 x%s" % str(speed))

static func _on_war_pause_toggle(ctx):
	World.set_paused(not World.is_paused())
	ctx._update_war_speed_buttons()
	ctx._show_notice("战斗%s" % ("暂停" if World.is_paused() else "继续"))

static func _check_war_battle_end(ctx):
	if ctx.battle_state_dict.war_state.get("is_over", false):
		return

	# 计算双方总兵力和战斗
	var player_total = 0
	var player_npc_alive = false
	var player_alive = false
	for u in ctx.battle_state_dict.war_state.get("player_units", []):
		if not is_instance_valid(u): continue
		if u.get_meta("state") == "dead": continue
		player_total += int(u.get_meta("count"))
		if u.get_meta("type") == "npc":
			player_npc_alive = true
		if u.get_meta("type") == "player":
			player_alive = true

	var enemy_total = 0
	var enemy_npc_alive = false
	for u in ctx.battle_state_dict.war_state.get("enemy_units", []):
		if not is_instance_valid(u): continue
		if u.get_meta("state") == "dead": continue
		enemy_total += int(u.get_meta("count"))
		if u.get_meta("type") == "npc":
			enemy_npc_alive = true

	var player_morale = int(ctx.battle_state_dict.war_state.get("player_morale", 0))
	var enemy_morale = int(ctx.battle_state_dict.war_state.get("enemy_morale", 0))

	# 胜利条件：敌方士气为0 或敌方+NPC数量
	var enemy_defeated = enemy_morale <= 0 or (enemy_total == 0 and not enemy_npc_alive)
	# 失败条件：我方士气为0 或我方+NPC+玩家数量
	var player_defeated = player_morale <= 0 or (player_total == 0 and not player_npc_alive and not player_alive)

	if enemy_defeated:
		ctx.battle_state_dict.war_state["is_over"] = true
		ctx.battle_state_dict.war_state["result"] = "victory"
		ctx._show_battle_result("全面战争胜利", true)
	elif player_defeated:
		ctx.battle_state_dict.war_state["is_over"] = true
		ctx.battle_state_dict.war_state["result"] = "defeat"
		ctx._show_battle_result("全面战争失败", false)

static func _on_battle_claim_reward(ctx, is_victory):
	if is_victory:
		World.state.player_morale = min(100, int(World.state.player_morale) + 8)
	else:
		World.state.player_morale = max(0, int(World.state.player_morale) - 25)

	# 资源产出
	var result_panel = ctx.battle_state_dict.war_layer.find_child("BattleResultPanel", true, false)
	if result_panel != null:
		result_panel.queue_free()

	ctx._end_war_battle("战斗结束", "已结算战斗惩罚。")

static func _end_war_battle(ctx, title, text):
	ctx.battle_state_dict.war_layer.visible = false
	ctx.battle_state_dict.war_state = {}
	ctx.mode = "map"
	World.set_paused(false)
	if title != "":
		ctx._show_modal(title)
		ctx._add_label(text)
		ctx._add_button(ctx.modal_body, "回到大地图", ctx._hide_modal)

static func _on_war_retreat_pressed(ctx):
	ctx._end_war_battle("撤退", "你选择撤退，脱离了战斗。无胜败惩罚。")

## 别名 — main_screen.gd 旧接口兼容
static func _on_retreat_pressed(ctx):
	_on_war_retreat_pressed(ctx)

static func _restart_war_battle(ctx):
	# 资源产出
	var result_panel = ctx.battle_state_dict.war_layer.find_child("BattleResultPanel", true, false)
	if result_panel != null:
		result_panel.queue_free()

	var enemy_id = ctx.battle_state_dict.war_state.get("enemy_npc_id", "")
	var enemy_label = ctx.battle_state_dict.war_state.get("enemy_label", "敌方队伍")
	var enemy_count = 0
	for u in ctx.battle_state_dict.war_state.get("enemy_units", []):
		if is_instance_valid(u):
			enemy_count += int(u.get_meta("count"))

	ctx._start_war_battle(enemy_id, enemy_label, enemy_count)

# ---- 空桩函数（保持接口兼容） ----

static func _refresh_battle_layer(ctx, extra = ""):
	pass

static func _handle_battle_key(ctx, event):
	pass

static func _handle_battle_mouse(ctx, event):
	pass

static func _tick_battle_ai(ctx, extra):
	pass

static func _check_battle_end(ctx):
	return false

static func _end_battle(ctx, title, text):
	pass
