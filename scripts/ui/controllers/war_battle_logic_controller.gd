# 子控制器 — 从 war_battle_controller.gd 拆分
# war_battle_logic_controller.gd — 战斗核心逻辑
const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const ArtResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")


static func _start_grass_battle(ctx, enemy_npc_id = "", enemy_label = "敌方队伍", enemy_soldiers = 16):
	ctx._start_war_battle(enemy_npc_id, enemy_label, enemy_soldiers)
	return

static func _start_war_battle(ctx, enemy_npc_id, enemy_label, enemy_soldiers):
	ctx._build_war_battle_layer()
	World.set_paused(true)
	ctx.mode = "war_battle"
	ctx.battle_state_dict.war_speed_multiplier = 1.0

	# 战斗角色的攻击
	var field = ctx.battle_state_dict.war_layer.find_child("WarBattleField", true, false)
	if field == null:
		return
	var bg = ColorRect.new()
	bg.color = Color(0.18, 0.36, 0.16)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	field.add_child(bg)

	# 初始化战斗状态	var min_hour = World.get_env_setting("battle_min_hour", 1.0)
	ctx.battle_state_dict.war_state = {
		"enemy_npc_id": enemy_npc_id,
		"enemy_label": enemy_label,
		"player_morale": int(World.state.player_morale),
		"enemy_morale": 80,
		"player_units": [],
		"enemy_units": [],
		"selected_units": [],
		"camera_offset": Vector2.ZERO,
		"camera_zoom": 1.0,
		"battle_timer": 0.0,
		"tick_interval": 0.5,
		"battle_log": [],
		"player_kills": 0,
		"enemy_kills": 0,
		"player_losses": 0,
		"enemy_losses": 0,
		"is_over": false,
		"elapsed_hours": 0.0,
		"min_hour": 0,
		"hour_timer": 0.0,
		"hour_interval": 2.0  # 每秒游戏时间结算小时
	}

	# 生成玩家单位
	ctx._spawn_war_units("player")

	# 最近的市场位置
	ctx._spawn_war_units("enemy", enemy_soldiers)

	ctx.battle_state_dict.war_layer.visible = true
	ctx.battle_state_dict.war_layer.move_to_front()
	ctx._update_war_battle_ui()

static func _get_equipment_defense(ctx, equipment):
	var defense = 0
	var armor_id = String(equipment.get("armor", ""))
	if armor_id != "":
		var armor = World.get_item(armor_id)
		var stats = armor.get("stats", {})
		defense += int(stats.get("defense", 0))
	var weapon_id = String(equipment.get("weapon", ""))
	if weapon_id != "":
		var weapon = World.get_item(weapon_id)
		var stats = weapon.get("stats", {})
		defense += int(stats.get("defense", 0))
	return defense

static func _spawn_war_units(ctx, side, enemy_count = 0):
	var field = ctx.battle_state_dict.war_layer.find_child("WarBattleField", true, false)
	if field == null:
		return
	var units = []

	if side == "player":
		var idx = 0

		# 玩家单位
		var player_npc = World.get_npc("player_001")
		var player_martial = int(player_npc.get("stats", {}).get("martial", 10))
		var player_body = int(player_npc.get("stats", {}).get("body", 10))
		var player_defense = ctx._get_equipment_defense(World.state.equipment)
		var player_unit = ctx._create_war_unit_node(field, side, "player", 1, player_martial, player_defense, player_body * 5, idx)
		units.append(player_unit)
		idx += 1

		# 生成玩家NPC
		for follower_id in World.state.followers:
			var follower = World.get_npc(String(follower_id))
			if follower.is_empty(): continue
			var f_martial = int(follower.get("stats", {}).get("martial", 8))
			var f_body = int(follower.get("stats", {}).get("body", 8))
			var f_defense = ctx._get_equipment_defense(follower.get("equipment", {}))
			var f_unit = ctx._create_war_unit_node(field, side, "npc", 1, f_martial, f_defense, f_body * 5, idx)
			units.append(f_unit)
			idx += 1

		# 战斗
		if World.state.player_soldier_units != null:
			for unit_data in World.state.player_soldier_units:
				var count = int(unit_data.get("count", 0))
				if count <= 0:
					continue
				var soldier_type = World.get_soldier_type(String(unit_data.get("type_id", "villager")))
				var s_martial = int(soldier_type.get("martial", 10))
				var s_hp = int(soldier_type.get("hp", 35))
				var s_defense = 2  # 村民基础防御
				var remaining = count
				while remaining > 0:
					var batch = min(remaining, 50)
					remaining -= batch
					var s_unit = ctx._create_war_unit_node(field, side, "soldier", batch, s_martial, s_defense, s_hp * batch, idx)
					units.append(s_unit)
					idx += 1
	else:
		# 敌方NPC（如果有）		var idx = 0
		var enemy_npc_id = ctx.battle_state_dict.war_state.get("enemy_npc_id", "")
		if enemy_npc_id != "":
			var enemy = World.get_npc(enemy_npc_id)
			if not enemy.is_empty():
				var idx = 0
				var e_martial = int(enemy.get("stats", {}).get("martial", 10))
				var e_body = int(enemy.get("stats", {}).get("body", 10))
				var e_defense = ctx._get_equipment_defense(enemy.get("equipment", {}))
				var e_unit = ctx._create_war_unit_node(field, side, "npc", 1, e_martial, e_defense, e_body * 5, idx)
				units.append(e_unit)
				idx += 1

		# 敌方战斗
		var total = enemy_count
		var idx = 0
		while total > 0:
			var batch = min(total, 40)
			total -= batch
			var e_martial = 8 + randi() % 12
			var e_defense = 2
			var e_unit = ctx._create_war_unit_node(field, side, "soldier", batch, e_martial, e_defense, 35 * batch, idx)
			units.append(e_unit)
			idx += 1

	ctx.battle_state_dict.war_state[side + "_units"] = units

static func _create_war_unit_node(ctx, parent, side, unit_type, count, martial, defense, hp, index):
	var unit_node = PanelContainer.new()
	unit_node.name = "Unit_%s_%s_%d" % [side, unit_type, index]

	# 外部
	var color
	if side == "player":
		color = Color(0.2, 0.4, 0.8) if unit_type == "soldier" else Color(0.2, 0.7, 0.4)
	else:
		color = Color(0.8, 0.2, 0.2) if unit_type == "soldier" else Color(0.7, 0.5, 0.2)

	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(3)
	unit_node.add_theme_stylebox_override("panel", style)

	unit_node.custom_minimum_size = Vector2(30, 20)
	unit_node.set_meta("side", side)
	unit_node.set_meta("type", unit_type)
	unit_node.set_meta("count", count)
	unit_node.set_meta("hp", hp)
	unit_node.set_meta("max_hp", hp)
	unit_node.set_meta("martial", martial)
	unit_node.set_meta("defense", defense)
	unit_node.set_meta("attack", max(1, int(martial * 0.8)))
	unit_node.set_meta("state", "idle")
	unit_node.set_meta("target_pos", Vector2.ZERO)
	unit_node.set_meta("attack_target", null)

	# 标记
	var label = Label.new()
	if unit_type == "soldier":
		label.text = "%d" % count
	else:
		label.text = unit_type.substr(0, 1).to_upper()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	unit_node.add_child(label)

	# 战斗
	if side == "player":
		if unit_type == "player":
			unit_node.position = Vector2(200, 400)
		elif unit_type == "npc":
			unit_node.position = Vector2(150 + (index % 3) * 40, 380)
		else:
			unit_node.position = Vector2(80 + (index % 5) * 40, 350 + (index / 5) * 30)
	else:
		if unit_type == "npc":
			unit_node.position = Vector2(650 + (index % 3) * 40, 80)
		else:
			unit_node.position = Vector2(600 + (index % 5) * 40, 50 + (index / 5) * 30)

	parent.add_child(unit_node)
	return unit_node

static func _update_war_battle(ctx, delta):
	if ctx.mode != "war_battle" or ctx.battle_state_dict.war_state.is_empty():
		return
	if World.is_paused():
		return

	var scaled_delta = delta * ctx.battle_state_dict.war_speed_multiplier
	ctx.battle_state_dict.war_state["battle_timer"] += scaled_delta

	# 每小时结算战斗	war_battle_state["hour_timer"] += scaled_delta
	var hour_interval = ctx.battle_state_dict.war_state.get("hour_interval", 2.0)
	if ctx.battle_state_dict.war_state["hour_timer"] >= hour_interval:
		ctx.battle_state_dict.war_state["hour_timer"] = 0.0
		ctx.battle_state_dict.war_state["elapsed_hours"] = ctx.battle_state_dict.war_state.get("elapsed_hours", 0.0) + 1.0
		# 每平移一次更新1小时
		World.advance_time(1.0)

	# 每隔 tick_interval 处理一次战斗逻辑
	if ctx.battle_state_dict.war_state["battle_timer"] >= ctx.battle_state_dict.war_state["tick_interval"]:
		ctx.battle_state_dict.war_state["battle_timer"] = 0.0
		ctx._war_battle_tick()

	# 每次平移更新位置
	ctx._update_war_unit_movement(scaled_delta)

	# WASD 平移视角
	var field = ctx.battle_state_dict.war_layer.find_child("WarBattleField", true, false)
	if field:
		var pan = Vector2.ZERO
		if Input.is_key_pressed(KEY_W): pan.y -= 200 * delta
		if Input.is_key_pressed(KEY_S): pan.y += 200 * delta
		if Input.is_key_pressed(KEY_A): pan.x -= 200 * delta
		if Input.is_key_pressed(KEY_D): pan.x += 200 * delta
		if pan != Vector2.ZERO:
			for u in ctx.battle_state_dict.war_state.get("player_units", []) + ctx.battle_state_dict.war_state.get("enemy_units", []):
				if is_instance_valid(u):
					u.position += pan

	# 战斗UI
	ctx._update_war_battle_ui()

static func _war_battle_tick(ctx):
	if ctx.battle_state_dict.war_state.get("is_over", false):
		return

	var player_units = ctx.battle_state_dict.war_state.get("player_units", [])
	var enemy_units = ctx.battle_state_dict.war_state.get("enemy_units", [])

	# 处理攻击（带范围检测）
	for p_unit in player_units:
		if not is_instance_valid(p_unit): continue
		if p_unit.get_meta("state") == "dead": continue
		var target = p_unit.get_meta("attack_target")
		if target != null and is_instance_valid(target) and target.get_meta("state") != "dead":
			var dist = p_unit.position.distance_to(target.position)
			if dist <= 50:
				ctx._resolve_combat(p_unit, target)
			else:
				p_unit.set_meta("target_pos", target.position)
				p_unit.set_meta("state", "moving")

	for e_unit in enemy_units:
		if not is_instance_valid(e_unit): continue
		if e_unit.get_meta("state") == "dead": continue
		var target = e_unit.get_meta("attack_target")
		if target != null and is_instance_valid(target) and target.get_meta("state") != "dead":
			var dist = e_unit.position.distance_to(target.position)
			if dist <= 50:
				ctx._resolve_combat(e_unit, target)
			else:
				e_unit.set_meta("target_pos", target.position)
				e_unit.set_meta("state", "moving")

	# AI：敌方空闲单位寻找最近的玩家单位攻击
	for e_unit in enemy_units:
		if not is_instance_valid(e_unit): continue
		if e_unit.get_meta("state") != "idle": continue
		var nearest = ctx._find_nearest_enemy(e_unit, "player")
		if nearest != null:
			e_unit.set_meta("state", "moving")
			e_unit.set_meta("attack_target", nearest)
			e_unit.set_meta("target_pos", nearest.position)

	# 每tick战斗衰减
	var player_alive_count = 0
	var enemy_alive_count = 0
	for u in ctx.battle_state_dict.war_state.get("player_units", []):
		if is_instance_valid(u) and u.get_meta("state") != "dead":
			player_alive_count += 1
	for u in ctx.battle_state_dict.war_state.get("enemy_units", []):
		if is_instance_valid(u) and u.get_meta("state") != "dead":
			enemy_alive_count += 1

	# 如果对方损失严重，下降降
	var player_total = ctx.battle_state_dict.war_state.get("player_units", []).size()
	var enemy_total = ctx.battle_state_dict.war_state.get("enemy_units", []).size()
	if player_total > 0 and float(player_alive_count) / player_total < 0.3:
		ctx.battle_state_dict.war_state["player_morale"] = max(0, int(ctx.battle_state_dict.war_state["player_morale"]) - 2)
	if enemy_total > 0 and float(enemy_alive_count) / enemy_total < 0.3:
		ctx.battle_state_dict.war_state["enemy_morale"] = max(0, int(ctx.battle_state_dict.war_state["enemy_morale"]) - 2)

	# 清理已消单户位
	ctx._cleanup_dead_units()

	# 检查胜负	_check_war_battle_end()

static func _resolve_combat(ctx, attacker, defender):
	var atk_martial = int(attacker.get_meta("martial"))
	var atk_count = int(attacker.get_meta("count"))
	var def_martial = int(defender.get_meta("martial"))
	var def_count = int(defender.get_meta("count"))
	var def_defense = int(defender.get_meta("defense"))

	# 攻击力 = 武力 * 人数 * 随机波动(0.8~1.2)
	var atk_power = atk_martial * atk_count * (0.8 + randf() * 0.4)
	# 士兵气
	var time_factor = World.get_env_setting("battle_time_factor", 1.0)
	var damage_reduction = 1.0 - min(0.8, def_defense * 0.02)

	# 对防御方造成的伤害（乘以战斗时间因子）	var time_factor = World.get_env_setting("battle_time_factor", 1.0)
	var def_damage = max(1, int(atk_power * damage_reduction / max(1, def_count) * time_factor))
	var def_hp = int(defender.get_meta("hp"))
	def_hp = max(0, def_hp - def_damage)
	defender.set_meta("hp", def_hp)

	# 反击（对攻击方造成的伤害，只有NPC和玩家能反击）
	var atk_hp = int(attacker.get_meta("hp"))
	if defender.get_meta("type") != "soldier" or attacker.get_meta("type") != "soldier":
		var counter_power = def_martial * def_count * (0.3 + randf() * 0.3)
		var atk_damage = max(0, int(counter_power / max(1, atk_count)))
		atk_hp = max(0, atk_hp - atk_damage)
		attacker.set_meta("hp", atk_hp)

	# 更新标记
	ctx._update_unit_label(attacker)
	ctx._update_unit_label(defender)

	# 记录战斗志
	var log_entry = "%s 对%s造成%d伤害。" % [attacker.name, defender.name, def_damage]
	ctx.battle_state_dict.war_state["battle_log"].append(log_entry)
	if ctx.battle_state_dict.war_state["battle_log"].size() > 20:
		ctx.battle_state_dict.war_state["battle_log"].remove_at(0)

	# 检查死亡	if def_hp <= 0:
		defender.set_meta("state", "dead")
		defender.visible = false
		if attacker.get_meta("side") == "player":
			ctx.battle_state_dict.war_state["player_kills"] += 1
		else:
			ctx.battle_state_dict.war_state["enemy_kills"] += 1
		if defender.get_meta("side") == "player":
			ctx.battle_state_dict.war_state["player_losses"] += 1
		else:
			ctx.battle_state_dict.war_state["enemy_losses"] += 1

	if atk_hp <= 0:
		attacker.set_meta("state", "dead")
		attacker.visible = false

static func _update_war_unit_movement(ctx, delta):
	for side in ["player", "enemy"]:
		for u in ctx.battle_state_dict.war_state.get(side + "_units", []):
			if not is_instance_valid(u): continue
			var state = u.get_meta("state")
			if state != "moving": continue

			var target = u.get_meta("target_pos")
			if target == null or target == Vector2.ZERO:
				u.set_meta("state", "idle")
				continue

			var speed = 60.0 * delta
			var new_pos = u.position.move_toward(target, speed)
			u.position = new_pos

			# 到达战斗
			if u.position.distance_to(target) < 5.0:
				var attack_target = u.get_meta("attack_target")
				if attack_target != null and is_instance_valid(attack_target):
					u.set_meta("state", "attacking")
					u.set_meta("target_pos", attack_target.position)
				else:
					u.set_meta("state", "idle")

static func _cleanup_dead_units(ctx):
	for side in ["player", "enemy"]:
		var units = ctx.battle_state_dict.war_state.get(side + "_units", [])
		var alive = []
		for u in units:
			if is_instance_valid(u) and u.get_meta("state") != "dead":
				alive.append(u)
		ctx.battle_state_dict.war_state[side + "_units"] = alive

static func _find_nearest_enemy(ctx, unit, target_side):
	var units = ctx.battle_state_dict.war_state.get(target_side + "_units", [])
	var nearest = null
	var nearest_dist = INF
	for u in units:
		if not is_instance_valid(u) or u.get_meta("state") == "dead": continue
		var dist = unit.position.distance_to(u.position)
		if dist < nearest_dist:
			nearest_dist = dist
			nearest = u
	return nearest if nearest_dist < 150 else null
