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
const LocationStayService = preload("res://scripts/location/location_stay_service.gd")


static func _move_scene_card_selection(ctx, delta):
	if ctx.scene_state.card_buttons.is_empty():
		return
	var count = ctx.scene_state.card_buttons.size()
	ctx.scene_state.card_selected_index = (ctx.scene_state.card_selected_index + delta + count) % count
	ctx._apply_scene_card_selection(true)

static func _update_wasd_movement(ctx, delta):
	if ctx.npc_state.resting_active:
		return
	if World.is_paused():
		if ctx.map_state.wasd_moving:
			ctx.map_state.wasd_moving = false
			ctx._stop_map_travel_loop()
		return
	var modal_open = ctx.modal_layer != null and ctx.modal_layer.visible
	if modal_open:
		if ctx.map_state.wasd_moving:
			ctx.map_state.wasd_moving = false
			ctx._stop_map_travel_loop()
		return
	var direction = Vector2.ZERO
	if Input.is_key_pressed(KEY_W):
		direction.y -= 1.0
	if Input.is_key_pressed(KEY_S):
		direction.y += 1.0
	if Input.is_key_pressed(KEY_A):
		direction.x -= 1.0
	if Input.is_key_pressed(KEY_D):
		direction.x += 1.0
	if direction == Vector2.ZERO:
		if ctx.map_state.wasd_moving:
			ctx.map_state.wasd_moving = false
			ctx._stop_map_travel_loop()
		return
	if not ctx.map_state.wasd_moving:
		ctx.map_state.wasd_moving = true
		ctx._cancel_map_chase()
		ctx.map_state.focus_active = false
		ctx._play_map_travel_loop()
		World.set_paused(false)
		World.state.target_location_id = ""
		World.target_map_position = []
	var speed = World.get_env_setting("map_move_speed", 58.0) * max(1.0, float(World.state.time_scale)) * World.get_player_mount_speed_multiplier()
	var current = ctx._raw_map_vector(World.get_player_map_position())
	var step = direction.normalized() * speed * delta
	var next = current + step
	World.state.player_map_position = [next.x, next.y]

static func _move_player_on_map(ctx, direction):
	ctx._cancel_map_chase()
	ctx.map_state.focus_active = false
	var current = ctx._raw_map_vector(World.get_player_map_position())
	var target = current + Vector2(direction).normalized() * 90.0
	ctx._play_map_travel_loop()
	World.begin_travel_to_position(target)
	World.set_paused(false)

static func _refresh_map_locations(ctx):
	if ctx.mode != "map":
		return
	for button in ctx.map_state.location_buttons.values():
		button.queue_free()
	ctx.map_state.location_buttons.clear()
	for button in ctx.map_state.caravan_buttons.values():
		button.queue_free()
	ctx.map_state.caravan_buttons.clear()
	for button in ctx.map_state.npc_map_buttons.values():
		button.queue_free()
	ctx.map_state.npc_map_buttons.clear()
	for label in ctx.map_state.map_message_labels:
		label.queue_free()
	ctx.map_state.map_message_labels.clear()
	for location in World.get_visible_locations():
		var button = Button.new()
		var location_id = String(location.get("id", ""))
		button.text = ctx._short_location_label(location)
		button.tooltip_text = String(location.get("name", "未知地点"))
		button.add_theme_font_size_override("font_size", 11)
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size = Vector2(54, 22)
		button.icon = ArtResolver.load_texture(String(location.get("icon", "")), "marker")
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", 22)
		button.position = ctx._map_position(location.get("position", [0, 0])) - Vector2(27, 11)
		button.pressed.connect(ctx._on_location_pressed.bind(location_id))
		button.gui_input.connect(ctx._on_location_gui_input.bind(location_id))
		ctx.world_map.add_child(button)
		ctx.map_state.location_buttons[location_id] = button
		# 如果正在休息/地点停留且是当前地点，在标记上方添加停止停留按钮
		var is_location_stay: bool = LocationStayService.is_staying() and location_id == LocationStayService.get_stay_location_id()
		if (ctx.npc_state.resting_active and location_id == String(World.state.current_location_id)) or is_location_stay:
			var stop_btn = Button.new()
			stop_btn.text = "停止停留" if is_location_stay else "停止"
			stop_btn.position = Vector2(0, -30)
			stop_btn.custom_minimum_size = Vector2(76, 24)
			stop_btn.add_theme_font_size_override("font_size", 11)
			stop_btn.focus_mode = Control.FOCUS_NONE
			button.add_child(stop_btn)
			if is_location_stay:
				stop_btn.pressed.connect(func():
					LocationStayService.stop_stay(location_id)
					ctx._refresh_map_locations()
				)
			else:
				stop_btn.pressed.connect(ctx._stop_resting)
	for caravan_id in World.get_caravans().keys():
		var caravan = World.get_caravans()[caravan_id]
		if ctx._distance_to_player(caravan.get("position", [0, 0])) > 180.0 and String(caravan_id) != String(ctx.map_state.chase_caravan_id):
			continue
		var from_loc = World.get_location(String(caravan.get("from_location_id", "")))
		var to_loc = World.get_location(String(caravan.get("to_location_id", "")))
		var from_name = String(from_loc.get("name", "")).substr(0, 2) if not from_loc.is_empty() else "??"
		var to_name = String(to_loc.get("name", "")).substr(0, 2) if not to_loc.is_empty() else "??"
		var c_mode = String(caravan.get("mode", "travel"))
		var c_type = String(caravan.get("caravan_type", ""))
		var treasury_scope = String(caravan.get("treasury_scope", ""))
		# 商队标记类型
		var type_label = "王"
		var type_desc = "官商"
		if c_type == "family":
			type_label = "族"
			type_desc = "私商"
		elif treasury_scope == "family":
			type_label = "族"
			type_desc = "族商"
		# 待命商队获取偏移位置
		var caravan_pos = caravan.get("position", [0, 0])
		if c_mode == "standby":
			caravan_pos = CaravanSystem.get_standby_position(World.state, caravan, 0)
		var button = Button.new()
		if c_mode == "standby":
			button.text = "[%s]%s（待命）" % [type_label, from_name]
		else:
			button.text = "[%s]%s→%s" % [type_label, from_name, to_name]
		# 构建增强悬停提示
		var inventory = caravan.get("inventory", {})
		var goods_parts = []
		if inventory is Dictionary:
			for item_id in inventory:
				var item = World.get_item(String(item_id))
				goods_parts.append("%s x%d" % [String(item.get("name", item_id)), int(inventory[item_id])])
		var goods_text = ", ".join(goods_parts) if not goods_parts.is_empty() else "无"
		var guards = int(caravan.get("guards", {}).get("soldier", 0))
		var money = int(caravan.get("money", 0))
		# 所属信息
		var owner_name = ""
		if c_type == "family":
			var owner_family = World.get_family(String(caravan.get("owner_id", "")))
			if not owner_family.is_empty():
				owner_name = String(owner_family.get("name", ""))
			else:
				owner_name = String(caravan.get("owner_id", ""))
		else:
			var owner_kingdom = World.get_kingdom(String(caravan.get("owner_id", "")))
			if not owner_kingdom.is_empty():
				owner_name = String(owner_kingdom.get("name", ""))
			else:
				var owner_family = World.get_family(String(caravan.get("family_id", "")))
				if not owner_family.is_empty():
					owner_name = String(owner_family.get("name", ""))
				else:
					owner_name = String(caravan.get("owner_id", ""))
		var mode_display = "行商" if c_mode == "travel" else "待命"
		var tooltip_lines = []
		tooltip_lines.append(String(caravan.get("name", "商队")))
		tooltip_lines.append("类型：%s" % type_desc)
		tooltip_lines.append("所属：%s" % owner_name)
		tooltip_lines.append("资金：%d" % money)
		tooltip_lines.append("货物：%s" % goods_text)
		tooltip_lines.append("出发地：%s" % String(from_loc.get("name", "??") if not from_loc.is_empty() else "??"))
		tooltip_lines.append("目的地：%s" % String(to_loc.get("name", "??") if not to_loc.is_empty() else "??"))
		tooltip_lines.append("状态：%s" % mode_display)
		tooltip_lines.append("护卫：%d" % guards)
		button.tooltip_text = "\n".join(tooltip_lines)
		button.add_theme_font_size_override("font_size", 11)
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size = Vector2(100, 36)
		button.icon = ArtResolver.load_texture("res://assets/ui/icons/party.png", "ui")
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", 18)
		button.position = ctx._map_position(caravan_pos) - Vector2(50, 18)
		button.pressed.connect(ctx._chase_caravan.bind(String(caravan_id)))
		ctx.world_map.add_child(button)
		ctx.map_state.caravan_buttons[caravan_id] = button
	for npc in World.get_all_npcs().values():
		if String(npc.get("current_scene", "")) != "map":
			continue
		var loc = World.get_location(String(npc.get("location_id", "")))
		if loc.is_empty():
			loc = {"position": npc.get("map_position", [0, 0])}
		var npc_position = npc.get("map_position", loc.get("position", [0, 0]))
		if ctx._distance_to_player(npc_position) > 58.0 and String(npc.get("id", "")) != String(ctx.map_state.chase_npc_id):
			continue
		var marker = CharacterMarker.new()
		var npc_path = ctx._get_npc_model_2d_path(npc)
		var npc_cols = 4 if npc_path.find("sprites/") >= 0 else 1
		marker.setup(String(npc.get("name", "NPC")), npc_path, npc_cols, 1, Vector2(50, 70))
		marker.focus_mode = Control.FOCUS_NONE
		marker.position = ctx._map_position(npc_position) - marker.get_center_offset()
		marker.pressed.connect(ctx._chase_npc.bind(String(npc.get("id", ""))))
		ctx.world_map.add_child(marker)
		ctx.map_state.npc_map_buttons[String(npc.get("id", ""))] = marker
	if ctx._should_show_trade_messages() and World.has_world():
		for message in World.state.map_messages:
			if not (message is Dictionary):
				continue
			var loc = World.get_location(String(message.get("location_id", "")))
			if loc.is_empty():
				continue
			var loc_id = String(message.get("location_id", ""))
			var lane = ctx._newer_message_count_for_location(loc_id, message)
			var label = Label.new()
			label.text = String(message.get("text", ""))
			label.add_theme_font_size_override("font_size", 12)
			label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
			label.add_theme_constant_override("shadow_offset_x", 1)
			label.add_theme_constant_override("shadow_offset_y", 1)
			var ttl = float(message.get("ttl", 0.0))
			label.modulate = Color(1, 1, 1, clamp(ttl / 2.2, 0.0, 1.0))
			label.position = ctx._map_position(loc.get("position", [0, 0])) + Vector2(-70, -34 - lane * 24)
			ctx.world_map.add_child(label)
			ctx.map_state.map_message_labels.append(label)
	ctx.player_marker.move_to_front()

static func _short_location_label(ctx, location):
	var prefix = "城"
	if String(location.get("type", "")) == "village":
		prefix = "村"
	elif String(location.get("type", "")) == "sect_village":
		prefix = "仙"
	var name = String(location.get("name", "地点"))
	if name.length() > 2:
		name = name.substr(0, 2)
	return "%s·%s" % [prefix, name]

static func _refresh_location_background(ctx):
	if not World.has_world():
		return
	var location = World.get_current_location()
	var background_path = String(location.get("background", "res://assets/scenes/town_background.png"))
	var tex = null
	if ResourceLoader.exists(background_path):
		tex = load(background_path)
	if tex != null:
		ctx.location_background.texture = tex

static func _refresh_player_marker(ctx):
	if not World.has_world():
		return
	var player_map_position = ctx._map_position(World.get_player_map_position())
	var player_delta = player_map_position - ctx.map_state.last_player_marker_position
	ctx.player_marker.position = player_map_position - ctx.player_marker.get_center_offset()
	ctx.player_marker.set_motion(ctx.map_state.last_player_marker_position != Vector2.ZERO and player_delta.length() > 0.1, player_delta)
	if ctx.player_mount_placeholder != null:
		var mount_id = String(World.get_equipment().get("mount", ""))
		ctx.player_mount_placeholder.visible = mount_id != ""
		if mount_id != "":
			ctx.player_mount_placeholder.tooltip_text = "坐骑占位模型：%s" % String(World.get_item(mount_id).get("name", mount_id))
	ctx.map_state.last_player_marker_position = player_map_position
	for caravan_id in ctx.map_state.caravan_buttons.keys():
		var caravan = World.get_caravans().get(caravan_id, {})
		if not caravan.is_empty():
			var c_pos = caravan.get("position", [0, 0])
			if String(caravan.get("mode", "travel")) == "standby":
				c_pos = CaravanSystem.get_standby_position(World.state, caravan, 0)
			ctx.map_state.caravan_buttons[caravan_id].position = ctx._map_position(c_pos) - Vector2(50, 18)
			ctx.map_state.caravan_buttons[caravan_id].visible = ctx._distance_to_player(c_pos) <= 180.0 or String(caravan_id) == String(ctx.map_state.chase_caravan_id)
	for npc_id in ctx.map_state.npc_map_buttons.keys():
		var npc = World.get_npc(String(npc_id))
		if not npc.is_empty():
			var marker = ctx.map_state.npc_map_buttons[npc_id]
			var map_position = ctx._map_position(npc.get("map_position", [0, 0]))
			var old_position = ctx.map_state.last_npc_marker_positions.get(npc_id, map_position)
			var delta = map_position - old_position
			marker.position = map_position - marker.get_center_offset()
			marker.visible = ctx._distance_to_player(npc.get("map_position", [0, 0])) <= 58.0 or String(npc_id) == String(ctx.map_state.chase_npc_id)
			marker.set_motion(delta.length() > 0.1, delta)
			ctx.map_state.last_npc_marker_positions[npc_id] = map_position
	ctx.player_marker.move_to_front()

static func _refresh_map_message_labels(ctx):
	if not ctx._should_show_trade_messages():
		for label in ctx.map_state.map_message_labels:
			label.visible = false
		return
	var count = min(ctx.map_state.map_message_labels.size(), World.state.map_messages.size())
	for i in range(count):
		var message = World.state.map_messages[i]
		var loc = World.get_location(String(message.get("location_id", "")))
		if loc.is_empty():
			continue
		var loc_id = String(message.get("location_id", ""))
		var lane = ctx._newer_message_count_for_location(loc_id, message)
		var ttl = float(message.get("ttl", 0.0))
		ctx.map_state.map_message_labels[i].modulate = Color(1, 1, 1, clamp(ttl / 2.2, 0.0, 1.0))
		ctx.map_state.map_message_labels[i].position = ctx._map_position(loc.get("position", [0, 0])) + Vector2(-70, -34 - lane * 24)

static func _should_show_trade_messages(ctx):
	return ctx.map_state.zoom >= 2.2

static func _newer_message_count_for_location(ctx, loc_id, message):
	var count = 0
	var found = false
	for candidate in World.state.map_messages:
		if candidate == message:
			found = true
			continue
		if found and String(candidate.get("location_id", "")) == String(loc_id):
			count += 1
	return count

static func _chase_npc(ctx, npc_id):
	ctx.map_state.chase_npc_id = npc_id
	ctx.map_state.chase_caravan_id = ""
	ctx._play_ui_sound("map_target_set")
	World.set_paused(false)
	ctx._show_notice("正在追赶 NPC，追上后会自动打开对话界面。")

static func _chase_caravan(ctx, caravan_id):
	ctx.map_state.chase_caravan_id = caravan_id
	ctx.map_state.chase_npc_id = ""
	ctx._play_ui_sound("map_target_set")
	World.set_paused(false)
	ctx._show_notice("正在追赶商队，追上后会自动打开商队界面。")

static func _cancel_map_chase(ctx):
	ctx.map_state.chase_npc_id = ""
	ctx.map_state.chase_caravan_id = ""

static func _update_chase_target(ctx):
	if ctx.map_state.chase_npc_id != "":
		ctx._update_chase_entity("npc", ctx.map_state.chase_npc_id)
	elif ctx.map_state.chase_caravan_id != "":
		ctx._update_chase_entity("caravan", ctx.map_state.chase_caravan_id)

static func _update_chase_entity(ctx, kind, entity_id):
	if String(kind) == "npc":
		if World.get_npc(String(entity_id)).is_empty():
			ctx.map_state.chase_npc_id = ""
			return
		World.follow_map_position(ctx._raw_map_vector(World.get_npc_map_position(String(entity_id))))
		World.set_paused(false)
		if World.can_interact_with_npc(String(entity_id)):
			ctx.map_state.chase_npc_id = ""
			World.set_paused(true)
			ctx._open_shell_page(&"character", {"npc_id": String(entity_id)})
	else:
		if not World.get_caravans().has(String(entity_id)):
			ctx.map_state.chase_caravan_id = ""
			return
		World.follow_map_position(ctx._raw_map_vector(World.get_caravan_position(String(entity_id))))
		World.set_paused(false)
		if World.can_interact_with_caravan(String(entity_id)):
			ctx.map_state.chase_caravan_id = ""
			World.set_paused(true)
			ctx._show_caravan_dialog(String(entity_id))

static func _on_map_gui_input(ctx, event):
	if ctx.mode != "map":
		return
	if event is InputEventMouseButton and event.pressed and (event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN):
		var old_zoom = ctx.map_state.zoom
		var focus_world = ctx._screen_to_world_map_position(event.position)
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			ctx.map_state.zoom = min(3.0, ctx.map_state.zoom + 0.16)
		else:
			ctx.map_state.zoom = max(0.12, ctx.map_state.zoom - 0.16)
		if abs(old_zoom - ctx.map_state.zoom) > 0.001:
			ctx.map_state.focus_active = false
			ctx.map_state.offset = event.position - focus_world * ctx.map_state.zoom
			ctx._apply_map_zoom_visuals()
			ctx._refresh_map_locations()
			ctx._refresh_player_marker()
		ctx.get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		ctx._cancel_map_chase()
		ctx._play_map_travel_loop()
		World.begin_travel_to_position(ctx._screen_to_world_map_position(event.position))
		World.set_paused(false)

static func _on_location_pressed(ctx, location_id):
	ctx._cancel_map_chase()
	ctx._play_map_travel_loop()
	World.begin_travel_to_location(location_id)
	World.set_paused(false)

static func _on_location_gui_input(ctx, event: InputEvent, location_id: String) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		ctx._open_shell_page(&"intel", {"tab": 0, "show_location_detail": location_id})

static func _apply_map_zoom_visuals(ctx):
	if ctx.map_background != null:
		ctx.map_background.scale = Vector2(ctx.map_state.zoom, ctx.map_state.zoom)
		ctx.map_background.position = ctx.map_state.offset

static func _fit_map_to_view(ctx):
	if ctx.world_map == null or ctx.map_background == null or ctx.map_background.texture == null:
		return
	var tex_size = Vector2(ctx.map_background.texture.get_width(), ctx.map_background.texture.get_height())
	if tex_size.x <= 0 or tex_size.y <= 0 or ctx.world_map.size.x <= 0 or ctx.world_map.size.y <= 0:
		return
	var usable_height = max(240.0, ctx.world_map.size.y - 164.0)
	var usable_width = max(360.0, ctx.world_map.size.x - 24.0)
	ctx.map_state.zoom = min(usable_width / tex_size.x, usable_height / tex_size.y)
	ctx.map_state.zoom = clamp(ctx.map_state.zoom, 0.28, 0.72)
	ctx.map_state.offset = Vector2((ctx.world_map.size.x - tex_size.x * ctx.map_state.zoom) * 0.5, 92.0)
	ctx.map_state.focus_active = false
	ctx.map_state.initialized_view = true
	ctx._apply_map_zoom_visuals()
	ctx._refresh_map_locations()
	ctx._refresh_player_marker()

static func _try_enter_nearest_location(ctx):
	var nearest_id = ""
	var nearest_distance = INF
	var player_pos = ctx._raw_map_vector(World.get_player_map_position())
	for location in World.get_visible_locations():
		var loc_pos = ctx._raw_map_vector(location.get("position", [0, 0]))
		var distance = player_pos.distance_to(loc_pos)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_id = String(location.get("id", ""))
	if nearest_id != "" and nearest_distance <= 42.0:
		var loc: Dictionary = World.get_location(nearest_id)
		World.enter_location(nearest_id)
		ctx.mode = "map"
		World.set_paused(true)
		ctx._focus_map_on_world_position(loc.get("position", World.get_player_map_position()))
		ctx._refresh_all()
		ctx._open_shell_action(&"location.scene", {"location_id": nearest_id})
		return true
	ctx._show_notice("靠近城镇或村庄后按F进入；Home聚焦玩家。")
	return false

static func _find_nearby_interactable_npc(ctx) -> String:
	var player_pos: Vector2 = ctx._raw_map_vector(World.get_player_map_position())
	var nearest_id = ""
	var nearest_distance: float = INF
	for npc in World.get_all_npcs().values():
		if String(npc.get("current_scene", "")) != "map":
			continue
		var npc_pos: Vector2 = ctx._raw_map_vector(npc.get("map_position", [999999.0, 999999.0]))
		var distance: float = player_pos.distance_to(npc_pos)
		if distance < nearest_distance and distance <= 20.0:
			nearest_distance = distance
			nearest_id = String(npc.get("id", ""))
	return nearest_id

static func _interact_with_npc(ctx, npc_id: String) -> void:
	var npc: Dictionary = World.get_npc(npc_id)
	if npc.is_empty():
		return
	var tags: Array = npc.get("tags", [])
	# 专属NPC（专属NPC）简介
	if tags.has("酒馆老板"):
		ctx._show_tavern_boss_quick_menu()
		return
	if tags.has("村管"):
		ctx._show_village_head_quick_menu()
		return
	if tags.has("标准"):
		ctx._show_town_lord_quick_menu()
		return
	# 打开NPC角色详情
	ctx._open_shell_page(&"character", {"npc_id": npc_id, "tab": 0})

static func _play_map_travel_loop(ctx):
	ctx.map_state.travel_sound_accumulator = 0.0
	if ctx.has_node("/root/AudioManager"):
		AudioManager.play("map_target_set")
		AudioManager.play_loop("map_move_step", -13.0)

static func _stop_map_travel_loop(ctx):
	ctx.map_state.travel_sound_accumulator = 0.0
	if ctx.has_node("/root/AudioManager"):
		AudioManager.stop_loop()

static func _update_map_travel_sound(ctx, delta):
	if not World.is_player_traveling():
		return
	ctx.map_state.travel_sound_accumulator += float(delta)
	if ctx.has_node("/root/AudioManager") and not AudioManager.is_loop_playing("map_move_step"):
		AudioManager.play_loop("map_move_step", -13.0)
	if ctx.map_state.travel_sound_accumulator >= 0.38:
		ctx.map_state.travel_sound_accumulator = 0.0
		if ctx.has_node("/root/AudioManager"):
			AudioManager.play("map_move_step")

static func _focus_map_on_player(ctx):
	if ctx.world_map == null or not World.has_world():
		return
	ctx.map_state.zoom = 3.0
	var center = ctx.world_map.size * 0.5
	var raw = ctx._raw_map_vector(World.get_player_map_position())
	ctx.map_state.focus_target_offset = center - raw * ctx.map_state.zoom
	ctx.map_state.focus_active = true

static func _focus_map_on_world_position(ctx, pos):
	if ctx.world_map == null or not World.has_world():
		return
	ctx.map_state.zoom = 3.0
	var center = ctx.world_map.size * 0.5
	var raw = ctx._raw_map_vector(pos)
	ctx.map_state.focus_target_offset = center - raw * ctx.map_state.zoom
	ctx.map_state.focus_active = true

static func _update_smooth_map_focus(ctx, delta):
	if not ctx.map_state.focus_active:
		return
	ctx.map_state.offset = ctx.map_state.offset.lerp(ctx.map_state.focus_target_offset, clamp(float(delta) * 7.0, 0.0, 1.0))
	ctx._apply_map_zoom_visuals()
	ctx._refresh_map_locations()
	ctx._refresh_player_marker()
	if ctx.map_state.offset.distance_to(ctx.map_state.focus_target_offset) <= 1.0:
		ctx.map_state.offset = ctx.map_state.focus_target_offset
		ctx.map_state.focus_active = false

static func _on_travel_finished(ctx, _location_id):
	ctx._stop_map_travel_loop()
	ctx._play_ui_sound("map_arrive")
	ctx.mode = "map"
	World.set_paused(true)
	var loc: Dictionary = World.get_location(String(_location_id))
	if not loc.is_empty():
		ctx._focus_map_on_world_position(loc.get("position", World.get_player_map_position()))
	ctx._refresh_all()
	ctx._open_shell_action(&"location.scene", {"location_id": String(_location_id)})

static func _on_map_position_reached(ctx):
	ctx._stop_map_travel_loop()
	ctx._play_ui_sound("map_arrive")

static func _check_hostile_map_collision(ctx):
	if ctx.mode != "map" or not ctx.battle_state_dict.state.is_empty():
		return
	var player_pos = ctx._raw_map_vector(World.get_player_map_position())
	for npc in World.get_all_npcs().values():
		if String(npc.get("id", "")) == "player_001" or String(npc.get("current_scene", "")) != "map":
			continue
		if not ctx._is_hostile_npc(npc):
			continue
		var npc_pos = ctx._raw_map_vector(World.get_npc_map_position(String(npc.get("id", ""))))
		if player_pos.distance_to(npc_pos) <= 32.0:
			ctx._start_grass_battle(String(npc.get("id", "")), String(npc.get("name", "敌方队伍")), int(npc.get("soldiers", 16)))
			return
	for caravan_id in World.get_caravans().keys():
		var caravan = World.get_caravans().get(String(caravan_id), {})
		if not ctx._is_hostile_family_or_kingdom(String(caravan.get("family_id", "")), ""):
			continue
		if player_pos.distance_to(ctx._raw_map_vector(caravan.get("position", [0, 0]))) <= 32.0:
			ctx._start_grass_battle("", String(caravan.get("name", "敌方队伍")), int(caravan.get("guards", {}).get("soldier", 20)))
			return

static func _is_hostile_npc(ctx, npc):
	var family_id = String(npc.get("family_id", ""))
	return ctx._is_hostile_family_or_kingdom(family_id, String(npc.get("kingdom_id", "")))

static func _is_hostile_family_or_kingdom(ctx, family_id, kingdom_id):
	if family_id == "" or family_id == String(World.state.player_family_id):
		return false
	var rel = World.get_family_diplomacy(String(World.state.player_family_id), family_id)
	if String(rel.get("status", "")) == "敌对" or int(rel.get("value", 0)) <= -60:
		return true
	var player_kingdom = String(World.get_player_family().get("kingdom_id", ""))
	if player_kingdom != "" and kingdom_id != "":
		var krel = World.get_kingdom_diplomacy(player_kingdom, kingdom_id)
		return String(krel.get("status", "")) == "战斗"
	return false

static func _map_position(ctx, value):
	if value is Array and value.size() >= 2:
		return Vector2(float(value[0]), float(value[1])) * ctx.map_state.zoom + ctx.map_state.offset
	return Vector2.ZERO

static func _screen_to_world_map_position(ctx, position):
	var zoom = max(0.01, ctx.map_state.zoom)
	return (Vector2(float(position.x), float(position.y)) - ctx.map_state.offset) / zoom

static func _distance_to_player(ctx, value):
	if not World.has_world():
		return 999999.0
	var player = ctx._raw_map_vector(World.get_player_map_position())
	return player.distance_to(ctx._raw_map_vector(value))

static func _raw_map_vector(ctx, value):
	if value is Array and value.size() >= 2:
		return Vector2(float(value[0]), float(value[1]))
	return Vector2.ZERO

# ============================================================
# 战争战斗系统（全面战争风格）
# ============================================================
