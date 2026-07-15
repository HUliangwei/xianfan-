# main_ui_build_controller.gd
# 职责：处理 main_screen.gd 的 UI 节点构建（_build_* 系列函数）。
# 注意：当前阶段仍通过 ctx 访问 main_screen.gd 的节点和状态。
#       本 Controller 的函数在 _build_ui() 阶段被调用，此时 UI 节点正在创建。

const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")
const WarBattleUiController = preload("res://scripts/ui/controllers/war_battle_ui_controller.gd")


## 构建完整 UI 结构（入口函数）
static func build_ui(ctx):
	ctx.set_anchors_preset(Control.PRESET_FULL_RECT)
	_apply_ui_theme(ctx)
	_build_world_map(ctx)
	_build_location_scene(ctx)
	_build_top_hud(ctx)
	_build_scene_panel(ctx)
	_build_bottom_menus(ctx)
	_build_notice(ctx)
	_build_modal_layer(ctx)
	_build_battle_layer(ctx)
	WarBattleUiController._build_war_battle_layer(ctx)


## 构建大地图区域
static func _build_world_map(ctx):
	ctx.world_map = Control.new()
	ctx.world_map.set_anchors_preset(Control.PRESET_FULL_RECT)
	ctx.world_map.clip_contents = true
	ctx.world_map.gui_input.connect(ctx._on_map_gui_input)
	ctx.add_child(ctx.world_map)

	ctx.map_background = TextureRect.new()
	ctx.map_background.set_anchors_preset(Control.PRESET_TOP_LEFT)
	ctx.map_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ctx.map_background.stretch_mode = TextureRect.STRETCH_SCALE
	ctx.map_background.texture = load("res://assets/maps/world_map_three_kingdoms.png")
	if ctx.map_background.texture != null:
		ctx.map_background.size = Vector2(ctx.map_background.texture.get_width(), ctx.map_background.texture.get_height())
		ctx.map_background.custom_minimum_size = ctx.map_background.size
	ctx.world_map.add_child(ctx.map_background)

	ctx.map_placeholder_label = Label.new()
	ctx.map_placeholder_label.text = "大地图占位符｜滚轮缩放"
	ctx.map_placeholder_label.position = Vector2(18, 92)
	ctx.map_placeholder_label.modulate = Color(1.0, 0.92, 0.72, 0.55)
	ctx.map_placeholder_label.add_theme_font_size_override("font_size", 18)
	ctx.map_placeholder_label.visible = false
	ctx.world_map.add_child(ctx.map_placeholder_label)

	_build_player_marker(ctx)


## 构建玩家地图标记
static func _build_player_marker(ctx):
	ctx.player_marker = CharacterMarker.new()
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
	ctx.player_marker.setup(World.get_player_name(), player_sprite_path, player_cols, player_rows, Vector2(50, 70))
	ctx.player_marker.focus_mode = Control.FOCUS_NONE
	ctx.player_marker.pressed.connect(ctx._focus_map_on_player)
	ctx.world_map.add_child(ctx.player_marker)

	ctx.player_mount_placeholder = Label.new()
	ctx.player_mount_placeholder.text = "坐骑"
	ctx.player_mount_placeholder.add_theme_font_size_override("font_size", 28)
	ctx.player_mount_placeholder.modulate = Color(0.72, 0.5, 0.28, 0.9)
	ctx.player_mount_placeholder.position = Vector2(-10, 48)
	ctx.player_mount_placeholder.visible = false
	ctx.player_marker.add_child(ctx.player_mount_placeholder)


## 构建地点场景背景层
static func _build_location_scene(ctx):
	ctx.location_scene = Control.new()
	ctx.location_scene.name = "LocationScene"
	ctx.location_scene.set_anchors_preset(Control.PRESET_FULL_RECT)
	ctx.location_scene.visible = false
	ctx.add_child(ctx.location_scene)

	ctx.location_background = TextureRect.new()
	ctx.location_background.set_anchors_preset(Control.PRESET_FULL_RECT)
	ctx.location_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ctx.location_background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	ctx.location_background.texture = load("res://assets/scenes/town_background.png")
	ctx.location_scene.add_child(ctx.location_background)

	var shade = ColorRect.new()
	shade.color = Color(0, 0, 0, 0.18)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	ctx.location_scene.add_child(shade)


## 构建顶部 HUD
static func _build_top_hud(ctx):
	ctx.top_hud = PanelContainer.new()
	ctx.top_hud.name = "TopHud"
	ctx.top_hud.set_anchors_preset(Control.PRESET_TOP_WIDE)
	ctx.top_hud.offset_left = 12
	ctx.top_hud.offset_top = 10
	ctx.top_hud.offset_right = -12
	ctx.top_hud.offset_bottom = 78
	ctx.top_hud.mouse_filter = Control.MOUSE_FILTER_STOP
	ctx.add_child(ctx.top_hud)
	var margin = UiHelpers.margin(ctx.top_hud, 14)
	ctx.top_stat_row = HBoxContainer.new()
	ctx.top_stat_row.name = "TopStatRow"
	ctx.top_stat_row.add_theme_constant_override("separation", 10)
	margin.add_child(ctx.top_stat_row)
	ctx.top_label = Label.new()
	ctx.top_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ctx.top_label.add_theme_font_size_override("font_size", 16)


## 构建场景面板（地点内底部卡片区域）
static func _build_scene_panel(ctx):
	ctx.scene_panel = PanelContainer.new()
	ctx.scene_panel.name = "ScenePanel"
	ctx.scene_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	ctx.scene_panel.offset_left = 20
	ctx.scene_panel.offset_right = -20
	ctx.scene_panel.offset_top = -300
	ctx.scene_panel.offset_bottom = -100
	ctx.add_child(ctx.scene_panel)
	var margin = UiHelpers.margin(ctx.scene_panel, 12)
	var box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	margin.add_child(box)
	ctx.scene_info_label = Label.new()
	ctx.scene_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ctx.scene_info_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(ctx.scene_info_label)
	ctx.scene_cards = HBoxContainer.new()
	ctx.scene_cards.alignment = BoxContainer.ALIGNMENT_CENTER
	ctx.scene_cards.add_theme_constant_override("separation", 5)
	box.add_child(ctx.scene_cards)


## 构建底部菜单（左菜单、右菜单、时间面板）
static func _build_bottom_menus(ctx):
	ctx.left_menu = PanelContainer.new()
	ctx.left_menu.name = "LeftMenu"
	ctx.left_menu.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	ctx.left_menu.offset_left = 12
	ctx.left_menu.offset_top = -86
	ctx.left_menu.offset_right = 300
	ctx.left_menu.offset_bottom = -12
	ctx.add_child(ctx.left_menu)
	UiHelpers.fill_menu(ctx.left_menu, ["角色", "宠物", "队伍", "背包"], ctx._on_left_menu_pressed)

	ctx.right_menu = PanelContainer.new()
	ctx.right_menu.name = "RightMenu"
	ctx.right_menu.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	ctx.right_menu.offset_left = -444
	ctx.right_menu.offset_top = -86
	ctx.right_menu.offset_right = -12
	ctx.right_menu.offset_bottom = -12
	ctx.add_child(ctx.right_menu)
	UiHelpers.fill_menu(ctx.right_menu, ["家族", "王国", "情报", "任务", "史记", "系统"], ctx._on_right_menu_pressed)

	ctx.bottom_time_panel = PanelContainer.new()
	ctx.bottom_time_panel.name = "TimePanel"
	ctx.bottom_time_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	ctx.bottom_time_panel.offset_left = 312
	ctx.bottom_time_panel.offset_top = -86
	ctx.bottom_time_panel.offset_right = -468
	ctx.bottom_time_panel.offset_bottom = -12
	ctx.add_child(ctx.bottom_time_panel)
	var margin = UiHelpers.margin(ctx.bottom_time_panel, 8)
	var box = VBoxContainer.new()
	margin.add_child(box)
	ctx.time_label = Label.new()
	ctx.time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(ctx.time_label)
	var row = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	ctx._add_button(row, "暂停/继续", ctx._toggle_pause)
	ctx._add_button(row, "1倍", ctx._set_speed_1)
	ctx._add_button(row, "10倍", ctx._set_speed_10)
	ctx._add_button(row, "30倍", ctx._set_speed_30)
	ctx.speed_label = Label.new()
	row.add_child(ctx.speed_label)


## 构建通知标签
static func _build_notice(ctx):
	ctx.notice_label = Label.new()
	ctx.notice_label.name = "NoticeLabel"
	ctx.notice_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	ctx.notice_label.offset_left = 18
	ctx.notice_label.offset_top = 82
	ctx.notice_label.offset_right = -18
	ctx.notice_label.offset_bottom = 116
	ctx.notice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ctx.notice_label.text = "提示：大地图点击任意区域移动，抵达后自动暂停"
	ctx.notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ctx.notice_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	ctx.notice_label.add_theme_constant_override("shadow_offset_x", 1)
	ctx.notice_label.add_theme_constant_override("shadow_offset_y", 1)
	ctx.add_child(ctx.notice_label)


## 构建主模态弹窗层
static func _build_modal_layer(ctx):
	ctx.modal_layer = PanelContainer.new()
	ctx.modal_layer.name = "ModalLayer"
	ctx.modal_layer.visible = false
	ctx.modal_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	ctx.modal_layer.offset_left = 24
	ctx.modal_layer.offset_top = 24
	ctx.modal_layer.offset_right = -24
	ctx.modal_layer.offset_bottom = -24
	ctx.add_child(ctx.modal_layer)
	var margin = UiHelpers.margin(ctx.modal_layer, 16)
	var box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	margin.add_child(box)
	var header = HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	box.add_child(header)
	ctx.modal_title = Label.new()
	ctx.modal_title.add_theme_font_size_override("font_size", 20)
	ctx.modal_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(ctx.modal_title)
	var close_button = Button.new()
	close_button.text = "关闭"
	close_button.custom_minimum_size = Vector2(72, 34)
	close_button.focus_mode = Control.FOCUS_ALL
	close_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_button.pressed.connect(ctx._play_ui_sound.bind("关闭"))
	close_button.pressed.connect(ctx._hide_modal)
	header.add_child(close_button)
	ctx.main_modal_title = ctx.modal_title

	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(scroll)

	ctx.modal_body = VBoxContainer.new()
	ctx.modal_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ctx.modal_body.add_theme_constant_override("separation", 8)
	scroll.add_child(ctx.modal_body)
	ctx.main_modal_body = ctx.modal_body
	_build_sub_modal_layer(ctx)


## 构建子模态弹窗层
static func _build_sub_modal_layer(ctx):
	ctx.sub_modal_layer = PanelContainer.new()
	ctx.sub_modal_layer.name = "SubModalLayer"
	ctx.sub_modal_layer.visible = false
	ctx.sub_modal_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	ctx.sub_modal_layer.offset_left = 110
	ctx.sub_modal_layer.offset_top = 70
	ctx.sub_modal_layer.offset_right = -110
	ctx.sub_modal_layer.offset_bottom = -70
	ctx.add_child(ctx.sub_modal_layer)
	var margin = UiHelpers.margin(ctx.sub_modal_layer, 14)
	var box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	margin.add_child(box)
	var header = HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	box.add_child(header)
	ctx.sub_modal_title = Label.new()
	ctx.sub_modal_title.add_theme_font_size_override("font_size", 19)
	ctx.sub_modal_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(ctx.sub_modal_title)
	var close_button = Button.new()
	close_button.text = "关闭"
	close_button.custom_minimum_size = Vector2(72, 34)
	close_button.focus_mode = Control.FOCUS_ALL
	close_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_button.pressed.connect(ctx._play_ui_sound.bind("关闭"))
	close_button.pressed.connect(ctx._hide_modal)
	header.add_child(close_button)
	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(scroll)
	ctx.sub_modal_body = VBoxContainer.new()
	ctx.sub_modal_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ctx.sub_modal_body.add_theme_constant_override("separation", 8)
	scroll.add_child(ctx.sub_modal_body)


## 构建战斗层
static func _build_battle_layer(ctx):
	ctx.battle_layer = PanelContainer.new()
	ctx.battle_layer.visible = false
	ctx.battle_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	ctx.add_child(ctx.battle_layer)


## 应用 UI 主题
static func _apply_ui_theme(ctx):
	ctx.theme = UiThemeFactory.build_theme()

	if ctx.left_menu == null or ctx.right_menu == null or ctx.bottom_time_panel == null:
		return
	var compact = ctx.size.x < UiTokens.BREAKPOINT_COMPACT
	if ctx.left_menu != null:
		ctx.left_menu.offset_right = 250.0 if compact else 300.0
	if ctx.right_menu != null:
		ctx.right_menu.offset_left = -360.0 if compact else -444.0
	if ctx.bottom_time_panel != null:
		ctx.bottom_time_panel.offset_left = 262.0 if compact else 312.0
		ctx.bottom_time_panel.offset_right = -372.0 if compact else -468.0
	if ctx.scene_panel != null:
		ctx.scene_panel.offset_left = 12.0 if compact else 20.0
		ctx.scene_panel.offset_right = -12.0 if compact else -20.0
		ctx.scene_panel.offset_top = -286.0 if compact else -300.0
	if ctx.top_hud != null:
		ctx.top_hud.offset_bottom = 86.0 if compact else 78.0
	if ctx.modal_layer != null and ctx.modal_layer.visible and ctx.main_modal_title != null and String(ctx.main_modal_title.text) != "酒馆":
		var edge = 12.0 if compact else 24.0
		ctx.modal_layer.offset_left = edge
		ctx.modal_layer.offset_top = edge
		ctx.modal_layer.offset_right = -edge
		ctx.modal_layer.offset_bottom = -edge
	if ctx.mode == "map" and not ctx.map_state.initialized_view:
		ctx._fit_map_to_view()


## 响应式布局（窗口大小变化时调用）
static func apply_responsive_layout(ctx):
	_apply_ui_theme(ctx)
