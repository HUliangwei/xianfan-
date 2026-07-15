extends Control

const ArtAssetResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const SceneMovementController = preload("res://scripts/ui/components/scene_movement_controller.gd")

signal npc_selected(npc_id)
signal boss_requested
signal ui_action_requested(action_name)
signal leave_requested

const PLAYER_SPEED = 230.0
const NPC_SPEED = 48.0
const PLAYER_SIZE = Vector2(76, 104)
const PLAYER_COLLISION_SIZE = Vector2(24, 18)
const NPC_COLLISION_SIZE = Vector2(20, 14)

var player_marker
var npc_layer
var npc_targets = {}
var npc_exiting = {}
var entrance_position = Vector2(960, 210)
var entrance_size = Vector2(112, 150)
var exit_target_position = Vector2(1016, 285)
var player_spawn_position = Vector2(966, 292)
var spawn_accumulator = 0.0
var info_label
var bar_area
var seat_positions = []
var collision_rects = []
var npc_ids_by_button = {}
var pending_bar_dialog = false
var pending_npc_id = ""
var pending_npc_button = null
var pending_leave = false
var player_step_sound_accumulator = 0.0
var boss_buttons = []
var _position_save_timer = 0.0

var _movement_controller: SceneMovementController


func _ready():
	custom_minimum_size = Vector2(1180, 680)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_build_scene()


func _process(delta):
	_refresh_info_bar()
	if player_marker != null and _movement_controller != null:
		# WASD输入处理
		_movement_controller.handle_wasd_input(delta)
		# 移动更新
		var result = _movement_controller.update_movement(delta)
		var player_moved = result.moved
		var reached = result.reached
		player_marker.set_motion(player_moved, result.position - player_marker.position)
		if player_moved:
			_update_player_step_sound(delta, true)
		# 到达检测
		if pending_bar_dialog and reached:
			pending_bar_dialog = false
			boss_requested.emit()
		if pending_leave and reached:
			pending_leave = false
			_save_tavern_positions()
			leave_requested.emit()
		if pending_npc_id != "" and pending_npc_button != null and is_instance_valid(pending_npc_button):
			if player_marker.position.distance_to(pending_npc_button.position) < 36.0:
				var npc_id = pending_npc_id
				pending_npc_id = ""
				_clear_pending_npc_highlight()
				pending_npc_button = null
				npc_selected.emit(npc_id)
	if World.is_paused():
		return
	for npc_button in npc_layer.get_children():
		if boss_buttons.has(npc_button):
			npc_button.position = Vector2(480, 100)
			npc_button.set_motion(false)
			continue
		if npc_targets.has(npc_button):
			var old_position = npc_button.position
			npc_button.position = _move_npc_with_collision(npc_button.position, npc_targets[npc_button], NPC_SPEED * delta)
			npc_button.set_motion(npc_button.position.distance_to(old_position) > 0.1, npc_targets[npc_button] - old_position)
			if npc_button.position.distance_to(npc_targets[npc_button]) < 2.0:
				npc_button.set_motion(false)
				if bool(npc_exiting.get(npc_button, false)):
					npc_exiting.erase(npc_button)
					npc_targets[npc_button] = _random_activity_position()
				elif _npc_can_stroll_to_door(npc_button) and randi() % 12 == 0:
					npc_exiting[npc_button] = true
					npc_targets[npc_button] = exit_target_position
				else:
					npc_targets[npc_button] = _random_activity_position()
	spawn_accumulator += delta
	if spawn_accumulator >= 8.0:
		spawn_accumulator = 0.0
		_spawn_tavern_npcs(true)
	_position_save_timer += delta
	if _position_save_timer >= 5.0:
		_position_save_timer = 0.0
		_save_tavern_positions()


func _play_step_sound():
	if has_node("/root/AudioManager"):
		AudioManager.play("tavern_move_step")

func _update_player_step_sound(delta, player_moved):
	if not player_moved:
		player_step_sound_accumulator = 0.0
		return
	player_step_sound_accumulator += float(delta)
	if player_step_sound_accumulator >= 0.26:
		player_step_sound_accumulator = 0.0
		_play_step_sound()


func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _movement_controller != null:
			_movement_controller.handle_mouse_click(event.position)
		pending_leave = false
		pending_bar_dialog = false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE:
			get_viewport().set_input_as_handled()


func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if (event.keycode == KEY_F or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER) and _is_player_near_exit():
			_start_leave()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_F:
			# 先检测附近NPC，但酒馆老板按F应触发吧台交互而非角色界面
			var nearby_npc_id = _find_nearby_tavern_npc()
			if nearby_npc_id != "":
				var nearby_npc = World.get_npc(nearby_npc_id)
				if not nearby_npc.is_empty() and (nearby_npc.get("tags", []).has("酒馆老板") or String(nearby_npc.get("name", "")) == "酒馆老板"):
					_move_to_bar()
					get_viewport().set_input_as_handled()
				else:
					ui_action_requested.emit("open_character:%s" % nearby_npc_id)
					get_viewport().set_input_as_handled()
			elif _is_player_near_bar():
				_move_to_bar()
				get_viewport().set_input_as_handled()


func _build_scene():
	var bg = TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.texture = ArtAssetResolver.load_texture("res://assets/scenes/tavern_pingyuan_base.png", "scene")
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	# 顶部信息栏（与大地图一致）
	var top_bar = PanelContainer.new()
	top_bar.name = "TopInfoBar"
	top_bar.position = Vector2(8, 8)
	top_bar.custom_minimum_size = Vector2(1160, 36)
	add_child(top_bar)
	info_label = Label.new()
	info_label.name = "InfoLabel"
	info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top_bar.add_child(info_label)
	_refresh_info_bar()

	var instruction_panel = PanelContainer.new()
	instruction_panel.name = "InstructionOverlay"
	instruction_panel.position = Vector2(18, 52)
	instruction_panel.custom_minimum_size = Vector2(620, 40)
	add_child(instruction_panel)
	var title = Label.new()
	title.text = "酒馆｜点击或 WASD 移动；靠近人物交谈；门口按 F 离开"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	instruction_panel.add_child(title)

	bar_area = ColorRect.new()
	bar_area.color = Color(0.95, 0.68, 0.32, 0.08)
	bar_area.position = Vector2(150, 85)
	bar_area.custom_minimum_size = Vector2(700, 62)
	bar_area.gui_input.connect(_on_bar_input)
	add_child(bar_area)
	collision_rects.append(Rect2(bar_area.position, bar_area.custom_minimum_size).grow(8.0))
	var bar_label = Label.new()
	bar_label.text = "吧台"
	bar_label.position = Vector2(480, 105)
	add_child(bar_label)

	seat_positions = [Vector2(190, 235), Vector2(340, 235), Vector2(490, 235), Vector2(640, 235), Vector2(790, 235), Vector2(270, 390), Vector2(480, 390), Vector2(690, 390)]
	for i in range(seat_positions.size()):
		var seat = TextureRect.new()
		if ResourceLoader.exists("res://assets/props/tavern/extracted/wooden-table/prop.png"):
			seat.texture = load("res://assets/props/tavern/extracted/wooden-table/prop.png")
		seat.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		seat.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		seat.position = seat_positions[i]
		seat.custom_minimum_size = Vector2(112, 82)
		seat.gui_input.connect(_on_seat_input.bind(seat_positions[i]))
		add_child(seat)
		_add_table_leg_collisions(seat.position, seat.custom_minimum_size)

	var entrance = ColorRect.new()
	entrance.color = Color(0.95, 0.68, 0.32, 0.12)
	entrance.position = entrance_position
	entrance.custom_minimum_size = entrance_size
	entrance.gui_input.connect(_on_entrance_input)
	add_child(entrance)
	var exit_panel = PanelContainer.new()
	exit_panel.name = "ExitPrompt"
	exit_panel.position = entrance_position + Vector2(-18, -34)
	exit_panel.custom_minimum_size = Vector2(150, 34)
	exit_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(exit_panel)
	var entrance_label = Label.new()
	entrance_label.text = "出口｜靠近后按 F"
	entrance_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	exit_panel.add_child(entrance_label)

	player_marker = CharacterMarker.new()
	var player_npc = World.get_npc("player_001")
	var player_sprite_path = "res://assets/models2d/characters/extracted/player-xu-xuan/prop.png"
	var player_cols = 1
	var player_rows = 1
	if not player_npc.is_empty():
		var player_sprite_id = String(player_npc.get("character_sprite_id", ""))
		if player_sprite_id != "":
			var model = World.get_character_model_path(player_sprite_id)
			if model != "" and ResourceLoader.exists(model):
				player_sprite_path = model
		var custom_sprites = player_npc.get("custom_sprites", {})
		if custom_sprites is Dictionary:
			var custom_idle = String(custom_sprites.get("idle", ""))
			if custom_idle != "" and (ResourceLoader.exists(custom_idle) or FileAccess.file_exists(ProjectSettings.globalize_path(custom_idle))):
				player_sprite_path = custom_idle
		var player_model_2d = String(player_npc.get("model_2d", ""))
		if player_model_2d != "" and (ResourceLoader.exists(player_model_2d) or FileAccess.file_exists(ProjectSettings.globalize_path(player_model_2d))):
			player_sprite_path = player_model_2d
	player_marker.setup(World.get_player_name(), player_sprite_path, player_cols, player_rows, PLAYER_SIZE)
	player_marker.position = _get_saved_player_position()
	player_marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(player_marker)

	# 初始化统一移动控制器
	_movement_controller = SceneMovementController.new()
	_movement_controller.setup(self, player_marker, PLAYER_SPEED, Vector2(42, 68), Vector2(1088, 552))
	_movement_controller.set_collision_params(PLAYER_SIZE, PLAYER_COLLISION_SIZE)
	_movement_controller.set_collision_rects(collision_rects)
	_movement_controller.set_step_sound_callback(_play_step_sound)
	_movement_controller.set_time_should_run(true)

	npc_layer = Control.new()
	npc_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	npc_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(npc_layer)
	_spawn_tavern_npcs()


func _add_table_leg_collisions(position, size):
	var leg_size = Vector2(6, 6)
	var padding = Vector2(24, 18)
	var points = [
		position + padding,
		position + Vector2(size.x - padding.x - leg_size.x, padding.y),
		position + Vector2(padding.x, size.y - padding.y - leg_size.y),
		position + Vector2(size.x - padding.x - leg_size.x, size.y - padding.y - leg_size.y)
	]
	for point in points:
		collision_rects.append(Rect2(point, leg_size))


func _spawn_tavern_npcs(only_new = false):
	var saved = _get_saved_tavern_positions()
	var npcs = World.get_npcs_at_scene(String(World.get_current_location().get("id", "")), "tavern")
	# 只保留酒馆老板NPC
	var boss_only_npcs = []
	for npc in npcs:
		if npc.get("tags", []).has("酒馆老板"):
			boss_only_npcs.append(npc)
	if boss_only_npcs.is_empty():
		boss_only_npcs.push_front(_virtual_tavern_boss())
	npcs = boss_only_npcs
	var saved_npcs = saved.get("npcs", {})
	var index = 0
	for npc in npcs:
		var npc_id = String(npc.get("id", ""))
		if only_new and _has_npc_button(npc_id):
			continue
		var tags = npc.get("tags", [])
		var button = CharacterMarker.new()
		button.name = npc_id
		button.position = _to_vec2(saved_npcs.get(npc_id, {}).get("position", entrance_position))
		npc_ids_by_button[button] = npc_id
		if "酒馆老板" in tags:
			var npc_path = _get_npc_model_2d_path(npc)
			var npc_cols = 4 if npc_path.find("sprites/") >= 0 else 1
			button.setup(String(npc.get("name", "NPC")), npc_path, npc_cols, 1, Vector2(86, 110))
			button.position = Vector2(480, 100)
			button.pressed.connect(_move_to_bar)
			boss_buttons.append(button)
			_add_boss_bubble(button)
		else:
			var npc_path = _get_npc_model_2d_path(npc)
			var npc_cols = 4 if npc_path.find("sprites/") >= 0 else 1
			button.setup(String(npc.get("name", "NPC")), npc_path, npc_cols, 1, Vector2(76, 104))
			button.pressed.connect(_on_npc_pressed.bind(npc_id))
		npc_layer.add_child(button)
		npc_targets[button] = Vector2(480, 100) if "酒馆老板" in tags else _to_vec2(saved_npcs.get(npc_id, {}).get("target", _random_activity_position()))
		index += 1


func _add_boss_bubble(button):
	var panel = PanelContainer.new()
	panel.name = "BossMessageBubble"
	panel.position = Vector2(-96, -72)
	panel.custom_minimum_size = Vector2(280, 58)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(panel)
	var bubble = Label.new()
	bubble.text = _boss_broadcast_text()
	bubble.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble.custom_minimum_size = Vector2(268, 48)
	bubble.add_theme_font_size_override("font_size", 12)
	bubble.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	bubble.add_theme_constant_override("shadow_offset_x", 1)
	bubble.add_theme_constant_override("shadow_offset_y", 1)
	panel.add_child(bubble)


func _boss_broadcast_text():
	var loc = World.get_current_location()
	var market_goods = loc.get("market_goods", {})
	var best = ""
	var best_price = -1
	for item_id in market_goods.keys():
		var price = World.get_market_price(String(loc.get("id", "")), String(item_id))
		if price > best_price:
			best_price = price
			best = String(World.get_item(String(item_id)).get("name", item_id))
	var npcs = World.get_npcs_at_scene(String(loc.get("id", "")), "tavern")
	var npc_names = []
	for npc in npcs:
		if not npc.get("tags", []).has("酒馆老板"):
			npc_names.append(String(npc.get("name", "客人")))
	var hook_text = ""
	var hooks = loc.get("story_hooks", [])
	if hooks is Array and not hooks.is_empty():
		hook_text = String(hooks[0])
	var parts = []
	if best != "":
		parts.append("%s今日%s价高" % [String(loc.get("name", "本地")), best])
	if not npc_names.is_empty():
		parts.append("%s在店里" % "、".join(npc_names.slice(0, 2)))
	if hook_text != "":
		parts.append("还听说%s" % hook_text)
	if parts.is_empty():
		parts.append("商旅都在打听路况")
	return "老板：%s。" % "；".join(parts)


func _has_tavern_boss(npcs):
	for npc in npcs:
		if npc.get("tags", []).has("酒馆老板"):
			return true
	return false


func _virtual_tavern_boss():
	return {
		"id": "exclusive_tavern_boss_%s" % String(World.get_current_location().get("id", "")),
		"name": "酒馆老板",
		"tags": ["酒馆老板"],
		"model_2d": "res://assets/models2d/characters/extracted/tavern-boss-du/prop.png"
	}


func _has_npc_button(npc_id):
	return npc_layer != null and npc_layer.has_node(NodePath(npc_id))


func _add_small_button(parent, text):
	var button = Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.custom_minimum_size = Vector2(56, 32)
	button.pressed.connect(_emit_ui_action.bind(text))
	parent.add_child(button)


func _emit_ui_action(action_name):
	ui_action_requested.emit(action_name)


func _refresh_info_bar():
	if info_label == null:
		return
	var family = World.get_player_family()
	var resources = family.get("resources", {})
	var pause_text = "运行"
	if World.is_paused():
		pause_text = "暂停"
	info_label.text = "玩家：%s｜家族：%s｜个人资金 %d｜家族资金 %d｜%s｜%d倍｜%s" % [World.get_player_name(), String(family.get("name", "")), World.get_player_carried_money(), int(resources.get("money", 0)), pause_text, World.get_time_scale(), World.get_display_date()]


func _on_npc_pressed(npc_id):
	_clear_pending_npc_highlight()
	for child in npc_layer.get_children():
		if String(child.name) == npc_id:
			pending_npc_id = npc_id
			pending_npc_button = child
			pending_npc_button.set_highlighted(true)
			if _movement_controller != null:
				_movement_controller.set_target_position(child.position)
			return


func _clear_pending_npc_highlight():
	if pending_npc_button != null and is_instance_valid(pending_npc_button) and pending_npc_button.has_method("set_highlighted"):
		pending_npc_button.set_highlighted(false)


func _on_bar_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_move_to_bar()


func _on_entrance_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_start_leave()


func _move_to_bar():
	if _movement_controller != null:
		_movement_controller.set_target_position(Vector2(500, 165))
	pending_bar_dialog = true


func _start_leave():
	World.set_paused(false)
	if _is_player_near_exit():
		pending_leave = false
		_save_tavern_positions()
		leave_requested.emit()
		return
	if _movement_controller != null:
		_movement_controller.set_target_position(exit_target_position)
	pending_leave = true


func _on_seat_input(event, seat_position):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _movement_controller != null:
			_movement_controller.set_target_position(Vector2(float(seat_position.x), float(seat_position.y) + 72.0))


func _random_activity_position():
	if randi() % 4 == 0:
		return Vector2(190 + randi() % 620, 160)
	if seat_positions.is_empty():
		return Vector2(180 + randi() % 360, 95 + randi() % 140)
	return seat_positions[randi() % seat_positions.size()] + Vector2(8 + randi() % 30, 58)


func _get_saved_tavern_positions():
	if not World.has_world():
		return {}
	var all = World.state.flags.get("tavern_scene_positions", {})
	return all.get(String(World.get_current_location().get("id", "")), {})


func _save_tavern_positions():
	if not World.has_world():
		return
	var all = World.state.flags.get("tavern_scene_positions", {})
	var npcs = {}
	for child in npc_layer.get_children():
		var target = npc_targets.get(child, child.position)
		npcs[String(child.name)] = {"position": [child.position.x, child.position.y], "target": [target.x, target.y]}
	all[String(World.get_current_location().get("id", ""))] = {"hour": World.get_display_date(), "player": [player_marker.position.x, player_marker.position.y], "npcs": npcs}
	World.state.flags["tavern_scene_positions"] = all


func _to_vec2(value):
	if value is Vector2:
		return value
	if value is Array and value.size() >= 2:
		return Vector2(float(value[0]), float(value[1]))
	return entrance_position


func _get_npc_model_2d_path(npc):
	# 优先从 character_sprite_id 查配置获取立绘模型
	var sprite_id = String(npc.get("character_sprite_id", ""))
	if sprite_id != "":
		var model = World.get_character_model_path(sprite_id)
		if model != "" and ResourceLoader.exists(model):
			return model
	# 检查自定义精灵（支持外部立绘）
	var custom_sprites = npc.get("custom_sprites", {})
	if custom_sprites is Dictionary:
		var idle_sprite = String(custom_sprites.get("idle", ""))
		if idle_sprite != "" and ResourceLoader.exists(idle_sprite):
			return idle_sprite
	# 其次直接读 npc.model_2d
	var configured = String(npc.get("model_2d", ""))
	if configured != "" and ResourceLoader.exists(configured):
		return configured
	# 按角色类型回退到特殊立绘
	var role = String(npc.get("role", ""))
	if role.contains("道人") or role.contains("散修") or role.contains("仙门"):
		return "res://assets/models2d/characters/extracted/taoist-qingpao/prop.png"
	# 按性别回退到通用立绘
	if String(npc.get("gender", "")) == "女":
		return "res://assets/models2d/characters/extracted/generic-female/prop.png"
	return "res://assets/models2d/characters/extracted/generic-male/prop.png"


func _get_saved_player_position():
	var saved = _get_saved_tavern_positions()
	return _to_vec2(saved.get("player", player_spawn_position))


func _npc_can_stroll_to_door(npc_button):
	var npc_id = String(npc_button.name)
	var npc = World.get_npc(npc_id)
	return not npc.get("tags", []).has("酒馆老板")


func _update_keyboard_movement(delta):
	## 已废弃：使用 _movement_controller.handle_wasd_input() 代替
	pass


func _notification(what):
	if what == NOTIFICATION_RESIZED:
		var scale_value = min(size.x / 1180.0, size.y / 680.0)
		scale_value = clamp(scale_value, 0.72, 1.35)
		set_meta("presentation_scale", scale_value)


func _move_with_collision(from_pos, to_pos, distance):
	## 已废弃：使用 _movement_controller 处理碰撞
	var next_pos = from_pos.move_toward(to_pos, distance)
	next_pos = _clamp_walk_position(next_pos)
	var player_rect = _actor_collision_rect(next_pos, PLAYER_SIZE, PLAYER_COLLISION_SIZE)
	for rect in collision_rects:
		if player_rect.intersects(rect):
			return from_pos
	return next_pos


func _move_npc_with_collision(from_pos, to_pos, distance):
	var next_pos = from_pos.move_toward(to_pos, distance)
	next_pos = _clamp_walk_position(next_pos)
	var npc_rect = _actor_collision_rect(next_pos, Vector2(76, 104), NPC_COLLISION_SIZE)
	for rect in collision_rects:
		if npc_rect.intersects(rect):
			return from_pos
	return next_pos


func _actor_collision_rect(position, visual_size, collision_size):
	return Rect2(position + Vector2((visual_size.x - collision_size.x) * 0.5, visual_size.y - collision_size.y - 4.0), collision_size)


func _is_player_near_exit():
	if player_marker == null:
		return false
	var player_feet = player_marker.position + Vector2(PLAYER_SIZE.x * 0.5, PLAYER_SIZE.y - 12.0)
	var exit_rect = Rect2(entrance_position, entrance_size).grow(40.0)
	return exit_rect.has_point(player_feet) or player_feet.distance_to(exit_target_position) < 120.0


func _is_player_near_bar():
	if player_marker == null:
		return false
	var bar_pos = Vector2(500, 125)
	return player_marker.position.distance_to(bar_pos) < 60.0


func _find_nearby_tavern_npc() -> String:
	if player_marker == null or npc_layer == null:
		return ""
	var player_pos: Vector2 = player_marker.position + Vector2(PLAYER_SIZE.x * 0.5, PLAYER_SIZE.y * 0.5)
	var nearest_id = ""
	var nearest_distance: float = INF
	for child in npc_layer.get_children():
		var npc_pos: Vector2 = child.position + Vector2(PLAYER_SIZE.x * 0.5, PLAYER_SIZE.y * 0.5)
		var distance: float = player_pos.distance_to(npc_pos)
		if distance < nearest_distance and distance <= 60.0:
			nearest_distance = distance
			nearest_id = String(child.name)
	return nearest_id


func _clamp_walk_position(position):
	var x = clamp(float(position.x), 42.0, 1088.0)
	var y = clamp(float(position.y), 68.0, 552.0)
	return Vector2(x, y)
