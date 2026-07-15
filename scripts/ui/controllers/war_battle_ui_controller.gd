# 子控制器 — 从 war_battle_controller.gd 拆分
# war_battle_ui_controller.gd — UI构建和刷新
const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const ArtResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")


static func _build_war_battle_layer(ctx):
	if ctx.battle_state_dict.war_layer != null:
		ctx.battle_state_dict.war_layer.queue_free()
	ctx.battle_state_dict.war_layer = PanelContainer.new()
	ctx.battle_state_dict.war_layer.name = "WarBattleLayer"
	ctx.battle_state_dict.war_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ctx.battle_state_dict.war_layer.visible = false
	ctx.add_child(ctx.battle_state_dict.war_layer)

	var main_vbox = VBoxContainer.new()
	main_vbox.name = "MainVBox"
	main_vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ctx.battle_state_dict.war_layer.add_child(main_vbox)

	# 顶部提示（原底部提示移到顶部）
	var hint = Label.new()
	hint.name = "WarBattleHint"
	hint.text = "左键选单位 | 右键移动/攻击 | WASD平移 | 暂停"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main_vbox.add_child(hint)

	# 顶部信息栏
	var top_bar = HBoxContainer.new()
	top_bar.name = "TopBar"
	main_vbox.add_child(top_bar)

	var title_label = Label.new()
	title_label.name = "BattleTitle"
	title_label.text = "全面战争"
	top_bar.add_child(title_label)

	top_bar.add_child(VSeparator.new())

	var morale_label = Label.new()
	morale_label.name = "PlayerMoraleLabel"
	morale_label.text = "我方士气: 80"
	top_bar.add_child(morale_label)

	var enemy_morale_label = Label.new()
	enemy_morale_label.name = "EnemyMoraleLabel"
	enemy_morale_label.text = "敌方士气: 80"
	top_bar.add_child(enemy_morale_label)

	top_bar.add_child(VSeparator.new())

	var soldier_label = Label.new()
	soldier_label.name = "SoldierCountLabel"
	soldier_label.text = "玩家: 0 | 敌方: 0"
	top_bar.add_child(soldier_label)

	var top_spacer = Control.new()
	top_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(top_spacer)

	ctx._add_button(top_bar, "撤退", ctx._on_war_retreat_pressed)

	# 战斗
	var field = Control.new()
	field.name = "WarBattleField"
	field.size_flags_vertical = Control.SIZE_EXPAND_FILL
	field.clip_contents = true
	main_vbox.add_child(field)

	# 碰撞时生成粒子图
	var bottom_bar = HBoxContainer.new()
	bottom_bar.name = "BottomTimeBar"
	bottom_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	main_vbox.add_child(bottom_bar)

	var pause_btn = Button.new()
	pause_btn.name = "PauseBtn"
	pause_btn.text = "暂停"
	pause_btn.pressed.connect(ctx._on_war_pause_toggle)
	bottom_bar.add_child(pause_btn)

	var speed_1x = Button.new()
	speed_1x.name = "Speed1x"
	speed_1x.text = "1x"
	speed_1x.pressed.connect(ctx._set_war_speed.bind(1.0))
	bottom_bar.add_child(speed_1x)

	var speed_5x = Button.new()
	speed_5x.name = "Speed5x"
	speed_5x.text = "5x"
	speed_5x.pressed.connect(ctx._set_war_speed.bind(5.0))
	bottom_bar.add_child(speed_5x)

	var speed_10x = Button.new()
	speed_10x.name = "Speed10x"
	speed_10x.text = "10x"
	speed_10x.pressed.connect(ctx._set_war_speed.bind(10.0))
	bottom_bar.add_child(speed_10x)

static func _update_war_battle_ui(ctx):
	if ctx.battle_state_dict.war_layer == null: return
	var morale_label = ctx.battle_state_dict.war_layer.find_child("PlayerMoraleLabel", true, false)
	if morale_label:
		morale_label.text = "我方士气: %d" % ctx.battle_state_dict.war_state.get("player_morale", 0)
	var enemy_morale = ctx.battle_state_dict.war_layer.find_child("EnemyMoraleLabel", true, false)
	if enemy_morale:
		enemy_morale.text = "敌方士气: %d" % ctx.battle_state_dict.war_state.get("enemy_morale", 0)

	var p_count = 0
	var e_count = 0
	for u in ctx.battle_state_dict.war_state.get("player_units", []):
		if is_instance_valid(u) and u.get_meta("state") != "dead": p_count += int(u.get_meta("count"))
	for u in ctx.battle_state_dict.war_state.get("enemy_units", []):
		if is_instance_valid(u) and u.get_meta("state") != "dead": e_count += int(u.get_meta("count"))
	var soldier_label = ctx.battle_state_dict.war_layer.find_child("SoldierCountLabel", true, false)
	if soldier_label:
		soldier_label.text = "玩家: %d | 敌方: %d" % [p_count, e_count]

	# 更新时间控制按钮状态	ctx._update_war_speed_buttons()

static func _update_war_speed_buttons(ctx):
	if ctx.battle_state_dict.war_layer == null:
		return
	var pause_btn = ctx.battle_state_dict.war_layer.find_child("PauseBtn", true, false)
	if pause_btn:
		pause_btn.text = "继续" if World.is_paused() else "暂停"
	for btn_name in ["Speed1x", "Speed5x", "Speed10x"]:
		var btn = ctx.battle_state_dict.war_layer.find_child(btn_name, true, false)
		if btn:
			btn.disabled = false
			btn.modulate = Color.WHITE
	var active_btn_name = ""
	if ctx.battle_state_dict.war_speed_multiplier == 1.0:
		active_btn_name = "Speed1x"
	elif ctx.battle_state_dict.war_speed_multiplier == 5.0:
		active_btn_name = "Speed5x"
	elif ctx.battle_state_dict.war_speed_multiplier == 10.0:
		active_btn_name = "Speed10x"
	var active_btn = ctx.battle_state_dict.war_layer.find_child(active_btn_name, true, false)
	if active_btn:
		active_btn.modulate = Color(1.0, 0.8, 0.4)

static func _update_unit_label(ctx, unit):
	var label = unit.get_child(0)
	if unit.get_meta("type") == "soldier":
		var count = int(unit.get_meta("count"))
		var hp = int(unit.get_meta("hp"))
		var max_hp = int(unit.get_meta("max_hp"))
		label.text = "%d\n%d%%" % [count, int(hp * 100.0 / max_hp)]
	else:
		var hp = int(unit.get_meta("hp"))
		var max_hp = int(unit.get_meta("max_hp"))
		label.text = "%d%%" % int(hp * 100.0 / max_hp)

static func _show_battle_result(ctx, title, is_victory):
	# 暂停战斗
	ctx.battle_state_dict.war_speed_multiplier = 0.0

	# 战斗总结
	var result_panel = PanelContainer.new()
	result_panel.name = "BattleResultPanel"
	result_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	result_panel.custom_minimum_size = Vector2(400, 300)
	ctx.battle_state_dict.war_layer.add_child(result_panel)

	var vbox = VBoxContainer.new()
	result_panel.add_child(vbox)

	var title_label = Label.new()
	title_label.text = title
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 24)
	vbox.add_child(title_label)

	# 战斗总结
	var summary = Label.new()
	var p_kills = ctx.battle_state_dict.war_state.get("player_kills", 0)
	var e_kills = ctx.battle_state_dict.war_state.get("enemy_kills", 0)
	var p_losses = ctx.battle_state_dict.war_state.get("player_losses", 0)
	var e_losses = ctx.battle_state_dict.war_state.get("enemy_losses", 0)
	summary.text = "玩家击杀: %d | 玩家战败: %d\n敌方击杀: %d | 敌方战败: %d" % [p_kills, p_losses, e_kills, e_losses]
	summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(summary)

	# 战斗/体力
	var reward_label = Label.new()
	if is_victory:
		reward_label.text = "奖励: 士气 +8 | 威望提升"
	else:
		reward_label.text = "惩罚: 士气 -25 | 威望下降"
	reward_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(reward_label)

	# 按钮
	var button_row = HBoxContainer.new()
	vbox.add_child(button_row)

	if is_victory:
		ctx._add_button(button_row, "领取奖励并返回", ctx._on_battle_claim_reward.bind(true))
	else:
		ctx._add_button(button_row, "接受惩罚并返回", ctx._on_battle_claim_reward.bind(false))

	ctx._add_button(button_row, "休息", ctx._restart_war_battle)
	ctx._add_button(button_row, "撤出（不结算）", ctx._on_war_retreat_pressed)
