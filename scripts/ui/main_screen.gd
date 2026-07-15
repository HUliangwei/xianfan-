extends Control

# ============================================================
# main_screen.gd — UI 总入口和路由层
# ============================================================
# 本文件职责：
# 1. 持有 UI 节点和状态变量。
# 2. 保留旧函数名，转发到对应 Controller。
# 3. 生命周期管理（_ready, _process, _input）。
#
# 设计规则：
# - 路由函数只做转发，不包含业务逻辑。
# - 不在路由函数中使用 await。
# - 状态变量按模块归类到结构化字典中。
# ============================================================

# --- Controller preload ---
# 状态标记：
#   [ACTIVE]    — 无对应 UiPage，功能唯一在此实现
#   [DEPRECATED]— 已有 UiPage 完全替代，仅保留兼容转发
#   [PARTIAL]   — 部分功能已迁移到 UiPage，部分仍在此实现
#
# === 家族/王国 [PARTIAL] → FamilyPage / KingdomPage ===
const FamilyTabsController = preload("res://scripts/ui/controllers/family_tabs_controller.gd")
const FamilyBusinessController = preload("res://scripts/ui/controllers/family_business_controller.gd")
const KingdomTabsController = preload("res://scripts/ui/controllers/kingdom_tabs_controller.gd")
const KingdomBusinessController = preload("res://scripts/ui/controllers/kingdom_business_controller.gd")
# === 市场/商队 [PARTIAL] → MarketPage / CaravanPage ===
const MarketController = preload("res://scripts/ui/controllers/market_controller.gd")
const CaravanController = preload("res://scripts/ui/controllers/caravan_controller.gd")
# === NPC 交互 [PARTIAL] → CharacterPage ===
const NpcDialogueController = preload("res://scripts/ui/controllers/npc_dialogue_controller.gd")
const NpcDuelController = preload("res://scripts/ui/controllers/npc_duel_controller.gd")
const NpcGiftController = preload("res://scripts/ui/controllers/npc_gift_controller.gd")
# === 情报/存档 [DEPRECATED] → IntelPage ===
const IntelDataController = preload("res://scripts/ui/controllers/intel_data_controller.gd")
const IntelCodexController = preload("res://scripts/ui/controllers/intel_codex_controller.gd")
const IntelSaveController = preload("res://scripts/ui/controllers/intel_save_controller.gd")
# === 核心场景 [ACTIVE] — 无替代页面 ===
const MainMapController = preload("res://scripts/ui/controllers/main_map_controller.gd")
const LocationSceneController = preload("res://scripts/ui/controllers/location_scene_controller.gd")
const TavernController = preload("res://scripts/ui/controllers/tavern_controller.gd")
const HomeController = preload("res://scripts/ui/controllers/home_controller.gd")
# === 战斗 [ACTIVE] — 无替代页面 ===
const WarBattleUiController = preload("res://scripts/ui/controllers/war_battle_ui_controller.gd")
const WarBattleLogicController = preload("res://scripts/ui/controllers/war_battle_logic_controller.gd")
const WarBattleInputController = preload("res://scripts/ui/controllers/war_battle_input_controller.gd")
# === 基础设施 [ACTIVE] ===
const MainMenuController = preload("res://scripts/ui/controllers/main_menu_controller.gd")
const MainModalController = preload("res://scripts/ui/controllers/main_modal_controller.gd")
const MainHudController = preload("res://scripts/ui/controllers/main_hud_controller.gd")
const MainUiBuildController = preload("res://scripts/ui/controllers/main_ui_build_controller.gd")
const DebugController = preload("res://scripts/ui/controllers/debug_controller.gd")

# --- 工具类 preload（供旧代码兼容使用）---
const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")
const ArtResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")

# ============================================================
# 状态变量 — 按模块归类
# ============================================================
# 第二阶段：将零散变量整理为结构化字典。
# 旧变量名保留为顶层 var，通过 _ready() 中的初始化赋值，
# Controller 仍可通过 ctx.xxx 访问，无需修改引用。
# 后续阶段可逐步让 Controller 直接访问字典字段。

## --- 当前模式 ---
var mode = "map"

## --- UI 节点（由 _build_ui 创建）---
var top_hud
var top_label
var top_stat_row
var notice_label
var world_map
var map_background
var player_marker
var player_mount_placeholder
var location_scene
var location_background
var scene_panel
var scene_info_label
var scene_cards
var left_menu
var right_menu
var bottom_time_panel
var time_label
var speed_label
var modal_layer
var main_modal_title
var main_modal_body
var sub_modal_layer
var sub_modal_title
var sub_modal_body
var modal_title
var modal_body
var market_status_label
var map_placeholder_label
var battle_layer
var war_battle_layer = null

## --- 地图状态 ---
var map_state = {
	"zoom": 1.0,
	"offset": Vector2.ZERO,
	"focus_target_offset": Vector2.ZERO,
	"focus_active": false,
	"wasd_moving": false,
	"refresh_accumulator": 0.0,
	"initialized_view": false,
	"travel_sound_accumulator": 0.0,
	"last_player_marker_position": Vector2.ZERO,
	"last_npc_marker_positions": {},
	"location_buttons": {},
	"caravan_buttons": {},
	"npc_map_buttons": {},
	"map_message_labels": [],
	"chase_npc_id": "",
	"chase_caravan_id": "",
	"dirty": true
}

## --- 弹窗状态 ---
var modal_state = {
	"return_stack": [],
	"current_restore": Callable(),
	"restoring": false,
	"using_sub": false,
	"system_pause_restore_active": false,
	"system_pause_was_paused": false
}

## --- 战斗状态 ---
var battle_state_dict = {
	"layer": null,
	"state": {},
	"war_layer": null,
	"war_state": {},
	"war_speed_multiplier": 1.0,
	"command_mode": false
}

## --- 场景卡片状态 ---
var scene_state = {
	"card_buttons": [],
	"card_data": [],
	"card_selected_index": 0
}

## --- NPC 交互状态 ---
var npc_state = {
	"duel_state": {},
	"leaving_tavern": false,
	"resting_active": false,
	"resting_cost_per_day": 10,
	"resting_last_settlement_day": -1
}

## --- HUD 状态 ---
var hud_state = {
	"top_segments_signature": ""
}

## --- 市场/交易状态 ---
var market_state = {
	"pending_discard": {},
	"pending_buy": {},
	"pending_sell": {}
}
# 兼容别名（market_controller.gd 通过 ctx.pending_market_buy 等访问）
var pending_discard: Dictionary:
	get: return market_state.pending_discard
	set(v): market_state.pending_discard = v
var pending_market_buy: Dictionary:
	get: return market_state.pending_buy
	set(v): market_state.pending_buy = v
var pending_market_sell: Dictionary:
	get: return market_state.pending_sell
	set(v): market_state.pending_sell = v

## --- 以下变量已在子页面独立维护，main_screen 中不再需要 ---
## pet_match_state → pet_page.gd 中独立声明
## pet_reward_queue → pet_page.gd 中独立声明
## auction_slot_state → 未使用，已清理

func _ready():
	ProjectSettings.set_setting("gui/timers/tooltip_delay_sec", 0.18)
	MainUiBuildController.build_ui(self)
	_connect_event_bus_signals()
	resized.connect(_on_resized)
	_on_resized()
	if not World.has_world():
		Game.start_new_game({"player_name": "许玄", "family_name": "许氏"})
	_fit_map_to_view()
	_refresh_all()

func _on_resized():
	MainUiBuildController.apply_responsive_layout(self)

func _connect_event_bus_signals():
	# EventBus 只在启动时连接一次，避免 _show_notice 后重复连接导致回调执行多次。
	if not EventBus.world_state_changed.is_connected(_refresh_all):
		EventBus.world_state_changed.connect(_refresh_all)
	if not EventBus.notice_requested.is_connected(_show_notice):
		EventBus.notice_requested.connect(_show_notice)
	if not EventBus.travel_finished.is_connected(_on_travel_finished):
		EventBus.travel_finished.connect(_on_travel_finished)
	if not EventBus.map_position_reached.is_connected(_on_map_position_reached):
		EventBus.map_position_reached.connect(_on_map_position_reached)

func _process(delta):
	World.update_simulation(delta)
	_refresh_realtime()
	if mode == "war_battle":
		_update_war_battle(delta)
	elif mode == "map":
		_update_wasd_movement(delta)
		_update_smooth_map_focus(delta)
		_update_map_travel_sound(delta)
		_update_chase_target()
		_check_hostile_map_collision()
		_refresh_player_marker()
		_refresh_map_message_labels()
		if map_state.dirty:
			map_state.dirty = false
			_refresh_map_locations()

func _input(event):
	if mode == "war_battle" and not battle_state_dict.war_state.is_empty():
		_handle_war_battle_input(event)
		return
	# UiPage 打开时阻止大地图 WASD/空格操作
	if _is_ui_page_open():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			return  # ESC 由GameShell 统一处理，跳过旧逻辑
		var modal_open = modal_layer != null and modal_layer.visible
		if mode == "map" and not modal_open:
			var pan = Vector2.ZERO
			if event.keycode == KEY_LEFT:
				pan.x += 80
			elif event.keycode == KEY_RIGHT:
				pan.x -= 80
			elif event.keycode == KEY_UP:
				pan.y += 80
			elif event.keycode == KEY_DOWN:
				pan.y -= 80
			elif event.keycode == KEY_HOME or event.keycode == KEY_F:
				if event.keycode == KEY_F:
					# 优先检测附近可交互NPC
					var nearby_npc_id = _find_nearby_interactable_npc()
					if nearby_npc_id != "":
						_interact_with_npc(nearby_npc_id)
						get_viewport().set_input_as_handled()
						return
					if _try_enter_nearest_location():
						get_viewport().set_input_as_handled()
						return
				_focus_map_on_player()
				get_viewport().set_input_as_handled()
				return
			if pan != Vector2.ZERO:
				map_state.focus_active = false
				map_state.offset += pan
				_apply_map_zoom_visuals()
				_refresh_map_locations()
				_refresh_player_marker()
				get_viewport().set_input_as_handled()

func _unhandled_input(event):
	if mode == "war_battle":
		_handle_war_battle_input(event)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if mode == "battle":
			_handle_battle_key(event)
			return
		if event.keycode == KEY_SPACE and (mode == "map" or String(modal_title.text) == "酒馆"):
			World.toggle_pause()
		var modal_open = modal_layer != null and modal_layer.visible
		if mode == "location" and not modal_open and not scene_state.card_buttons.is_empty():
			if event.keycode == KEY_LEFT or event.keycode == KEY_A:
				_move_scene_card_selection(-1)
				get_viewport().set_input_as_handled()
			elif event.keycode == KEY_RIGHT or event.keycode == KEY_D:
				_move_scene_card_selection(1)
				get_viewport().set_input_as_handled()
			elif event.keycode == KEY_F:
				if scene_state.card_selected_index >= 0 and scene_state.card_selected_index < scene_state.card_data.size():
					_play_ui_sound("ui_confirm_trade")
					_on_scene_card_pressed(scene_state.card_data[scene_state.card_selected_index])
					get_viewport().set_input_as_handled()
	if mode == "battle" and event is InputEventMouseButton and event.pressed:
		_handle_battle_mouse(event)

func _move_scene_card_selection(delta):
	return MainMapController._move_scene_card_selection(self, delta)

func _update_wasd_movement(delta):
	return MainMapController._update_wasd_movement(self, delta)

func _move_player_on_map(direction):
	return MainMapController._move_player_on_map(self, direction)

func _build_ui():
	MainUiBuildController.build_ui(self)

func _build_battle_layer():
	MainUiBuildController._build_battle_layer(self)

func _apply_ui_theme():
	MainUiBuildController._apply_ui_theme(self)

func _build_top_hud():
	MainUiBuildController._build_top_hud(self)

func _build_location_scene():
	MainUiBuildController._build_location_scene(self)

func _build_scene_panel():
	MainUiBuildController._build_scene_panel(self)

func _build_bottom_menus():
	MainUiBuildController._build_bottom_menus(self)

func _build_notice():
	MainUiBuildController._build_notice(self)

func _build_modal_layer():
	MainUiBuildController._build_modal_layer(self)

func _build_sub_modal_layer():
	MainUiBuildController._build_sub_modal_layer(self)

func _margin(parent, value):
	return UiHelpers.margin(parent, value)

func _fill_menu(panel, names, callable):
	UiHelpers.fill_menu(panel, names, callable)

func _add_button(parent, text, callable):
	# 统一按钮创建入口：保留 UiHelpers 的样式，同时在点击时播放合适音效。
	var button = UiHelpers.add_button(parent, String(text), callable)
	if button == null:
		return null
	button.pressed.connect(_play_button_sound.bind(String(text)))
	return button

func _play_button_sound(label):
	var text = String(label)
	if text.contains("撤资"):
		_play_ui_sound("industry_divest")
	elif text.contains("投资") or text.contains("应答"):
		_play_ui_sound("industry_invest")
	elif text.contains("成交") or text.contains("保存") or text.contains("确认") or text.contains("买入") or text.contains("招募") or text.contains("住宿") or text.contains("申请"):
		_play_ui_sound("ui_confirm_trade")
	elif text.contains("拒绝") or text.contains("关闭") or text.contains("取消") or text.contains("返回") or text.contains("离开"):
		_play_ui_sound("ui_back")
	elif text.contains("地图") or text.contains("情报") or text.contains("市场") or text.contains("设置") or text.contains("系统"):
		_play_ui_sound("ui_open_panel")
	else:
		_play_ui_click()

func _play_ui_click():
	_play_ui_sound("ui_click")
	if notice_label == null:
		return
	notice_label.modulate = Color(1.0, 0.92, 0.55, 1.0)
	var tween = create_tween()
	tween.tween_property(notice_label, "modulate", Color.WHITE, 0.16)

func _play_ui_sound(action_name, loop = false):
	if has_node("/root/AudioManager"):
		AudioManager.play(action_name, loop)

func _apply_responsive_layout():
	MainUiBuildController.apply_responsive_layout(self)

func _play_slider_tick(_value):
	_play_ui_sound("market_slider_tick")

func _play_notice_sound(message):
	var text = String(message)
	if text.contains("不足") or text.contains("失败") or text.contains("无法") or text.contains("没有更多"):
		_play_ui_sound("ui_error")

func _refresh_all():
	_refresh_realtime()
	_refresh_location_background()
	_refresh_mode_visibility()
	_refresh_scene_panel()
	# 标记地图 marker 需要重建（下帧 _process 中处理）
	if mode == "map":
		map_state.dirty = true

func _refresh_realtime():
	return MainHudController.refresh_realtime(self)

func _set_top_segments(segments):
	return MainHudController._set_top_segments(self, segments)

func _build_personal_money_tooltip():
	return MainHudController._build_personal_money_tooltip(self)

func _build_family_money_tooltip(family, resources):
	return MainHudController._build_family_money_tooltip(self, family, resources)

func _build_family_food_tooltip(family, resources):
	return MainHudController._build_family_food_tooltip(self, family, resources)

func _build_reputation_tooltip(resources):
	return MainHudController._build_reputation_tooltip(resources)

func _build_mortal_awakening_tooltip():
	return MainHudController._build_mortal_awakening_tooltip()

func _current_player_kingdom_treasury():
	return MainHudController._current_player_kingdom_treasury(self)

func _current_kingdom_treasury(kingdom):
	return MainHudController._current_kingdom_treasury_for(self, kingdom)

func _build_kingdom_money_tooltip(kingdom_id):
	return MainHudController._build_kingdom_money_tooltip(self, kingdom_id)

func _build_current_industry_tooltip_lines():
	return MainHudController._build_current_industry_tooltip_lines(self)

func _estimate_player_family_industry_dividend():
	return MainHudController._estimate_player_family_industry_dividend(self)

func _refresh_mode_visibility():
	var is_map = mode == "map"
	var is_tavern_open = modal_layer != null and modal_layer.visible and main_modal_title != null and String(main_modal_title.text) == "酒馆"
	world_map.visible = is_map
	location_scene.visible = not is_map
	bottom_time_panel.visible = is_map or is_tavern_open
	left_menu.visible = is_map or is_tavern_open
	right_menu.visible = is_map or is_tavern_open
	scene_panel.visible = not is_map and not is_tavern_open
	if is_tavern_open:
		bottom_time_panel.move_to_front()
		left_menu.move_to_front()
		right_menu.move_to_front()

func _refresh_map_locations():
	return MainMapController._refresh_map_locations(self)

func _short_location_label(location):
	return MainMapController._short_location_label(self, location)

func _refresh_location_background():
	return MainMapController._refresh_location_background(self)

func _refresh_player_marker():
	return MainMapController._refresh_player_marker(self)

func _refresh_map_message_labels():
	return MainMapController._refresh_map_message_labels(self)

func _should_show_trade_messages():
	return MainMapController._should_show_trade_messages(self)

func _newer_message_count_for_location(loc_id, message):
	return MainMapController._newer_message_count_for_location(self, loc_id, message)

func _chase_npc(npc_id):
	return MainMapController._chase_npc(self, npc_id)

func _chase_caravan(caravan_id):
	return MainMapController._chase_caravan(self, caravan_id)

func _cancel_map_chase():
	return MainMapController._cancel_map_chase(self)

func _update_chase_target():
	return MainMapController._update_chase_target(self)

func _update_chase_entity(kind, entity_id):
	return MainMapController._update_chase_entity(self, kind, entity_id)

func _refresh_scene_panel():
	return LocationSceneController._refresh_scene_panel(self)

func _on_scene_card_hover(index):
	return LocationSceneController._on_scene_card_hover(self, index)

func _apply_scene_card_selection(play_sound):
	return LocationSceneController._apply_scene_card_selection(self, play_sound)

func _location_text_background(location):
	return LocationSceneController._location_text_background(self, location)

func _get_scene_cards(location_type):
	return LocationSceneController._get_scene_cards(self, location_type)

func _on_map_gui_input(event):
	return MainMapController._on_map_gui_input(self, event)

func _on_location_pressed(location_id):
	return MainMapController._on_location_pressed(self, location_id)

func _on_location_gui_input(event: InputEvent, location_id: String) -> void:
	MainMapController._on_location_gui_input(self, event, location_id)

func _apply_map_zoom_visuals():
	return MainMapController._apply_map_zoom_visuals(self)

func _fit_map_to_view():
	return MainMapController._fit_map_to_view(self)

func _try_enter_nearest_location():
	return MainMapController._try_enter_nearest_location(self)

func _find_nearby_interactable_npc() -> String:
	return MainMapController._find_nearby_interactable_npc(self)

func _interact_with_npc(npc_id: String) -> void:
	MainMapController._interact_with_npc(self, npc_id)

func _play_map_travel_loop():
	return MainMapController._play_map_travel_loop(self)

func _stop_map_travel_loop():
	return MainMapController._stop_map_travel_loop(self)

func _update_map_travel_sound(delta):
	return MainMapController._update_map_travel_sound(self, delta)

func _focus_map_on_player():
	return MainMapController._focus_map_on_player(self)

func _focus_map_on_world_position(pos):
	return MainMapController._focus_map_on_world_position(self, pos)

func _update_smooth_map_focus(delta):
	return MainMapController._update_smooth_map_focus(self, delta)

func _on_travel_finished(_location_id):
	return MainMapController._on_travel_finished(self, _location_id)

func _on_map_position_reached():
	return MainMapController._on_map_position_reached(self)

func _check_hostile_map_collision():
	return MainMapController._check_hostile_map_collision(self)

func _is_hostile_npc(npc):
	return MainMapController._is_hostile_npc(self, npc)

func _is_hostile_family_or_kingdom(family_id, kingdom_id):
	return MainMapController._is_hostile_family_or_kingdom(self, family_id, kingdom_id)

func _start_grass_battle(enemy_npc_id = "", enemy_label = "敌方队伍", enemy_soldiers = 16):
	return WarBattleLogicController._start_grass_battle(self, enemy_npc_id, enemy_label, enemy_soldiers)

func _refresh_battle_layer(extra = ""):
	return WarBattleInputController._refresh_battle_layer(self, extra)

func _handle_battle_key(event):
	return WarBattleInputController._handle_battle_key(self, event)

func _handle_battle_mouse(event):
	return WarBattleInputController._handle_battle_mouse(self, event)

func _tick_battle_ai(extra):
	return WarBattleInputController._tick_battle_ai(self, extra)

func _check_battle_end():
	return WarBattleInputController._check_battle_end(self)

func _end_battle(title, text):
	return WarBattleInputController._end_battle(self, title, text)

func _on_retreat_pressed():
	return WarBattleInputController._on_retreat_pressed(self)

func _on_scene_card_pressed(card):
	return LocationSceneController._on_scene_card_pressed(self, card)

func _show_palace_screen() -> void:
	LocationSceneController._show_palace_screen(self)

func _show_npc_residence_dialog(tavern_only):
	return LocationSceneController._show_npc_residence_dialog(self, tavern_only)

func _wait_one_hour_and_reopen(tavern_only):
	# 兼容旧调用：不要直接调用可能被 Godot 识别为协程的等待函数。
	# 使用 call_deferred 可以把执行推迟到当前帧之后，避免协程调用链解析错误。
	call_deferred("_wait_hours_and_reopen", tavern_only, null)


func _is_ui_page_open() -> bool:
	# main_screen 路径: GameShell > WorldLayer > ScreenHost > LegacyMain
	var game_shell = get_parent()
	if game_shell != null:
		game_shell = game_shell.get_parent()
	if game_shell != null:
		game_shell = game_shell.get_parent()
	if game_shell != null and game_shell.has_method(&"is_ui_page_open"):
		return game_shell.is_ui_page_open()
	return false

func _wait_hours_button_pressed(tavern_only, wait_input):
	# 供按钮 pressed 信号绑定使用。按钮信号只做转发。
	call_deferred("_wait_hours_and_reopen", tavern_only, wait_input)

func _wait_hours_and_reopen(tavern_only, wait_input):
	# 本函数不暂停执行，也不 return 其他 Controller 的等待函数。
	# 等待流程全部通过 Timer.timeout.connect 完成，确保它是普通函数。
	var hours = 1
	if wait_input != null:
		hours = clampi(int(wait_input.value), 1, 24)
	var before = World.get_display_date()
	_show_modal("等待中")
	var label = Label.new()
	label.text = "时间流逝：%s" % before
	modal_body.add_child(label)
	var timer = get_tree().create_timer(0.35)
	timer.timeout.connect(func():
		if not is_instance_valid(self) or not is_instance_valid(label):
			return
		World.set_paused(false)
		for i in range(hours):
			World.update_simulation(1.1 / max(1.0, float(World.get_time_scale())))
		World.set_paused(true)
		label.text = "时间流逝：%s → %s" % [before, World.get_display_date()]
		var reopen_timer = get_tree().create_timer(0.45)
		reopen_timer.timeout.connect(func():
			if is_instance_valid(self):
				_show_npc_residence_dialog(tavern_only)
		)
	)

func _show_dedicated_official_dialog(kind):
	return LocationSceneController._show_dedicated_official_dialog(self, kind)

func _show_npc_card(npc_id):
	return NpcDialogueController._show_npc_card(self, npc_id)

func _format_inventory_with_descriptions(inventory):
	return NpcGiftController._format_inventory_with_descriptions(self, inventory)

func _add_npc_standard_event_grid(parent, npc_id):
	return NpcGiftController._add_npc_standard_event_grid(self, parent, npc_id)

func _is_player_mortal():
	return NpcGiftController._is_player_mortal(self)

func _show_wit_duel_sudoku(npc_id):
	return NpcDuelController._show_wit_duel_sudoku(self, npc_id)

func _start_wit_duel_sudoku(npc_id, limit):
	return NpcDuelController._start_wit_duel_sudoku(self, npc_id, limit)

func _update_wit_countdown(label):
	# 兼容旧调用：智斗界面普通调用这里，不要求调用方参与等待链。
	# 使用 call_deferred 避免 Godot 把调用点当作“直接调用协程”。
	call_deferred("_update_wit_countdown_tick", label)

func _update_wit_countdown_tick(label):
	if not is_instance_valid(label):
		return
	if modal_layer == null or not modal_layer.visible:
		return
	if main_modal_title == null or String(main_modal_title.text) != "智斗｜数独：":
		return
	var left = max(0, int(ceil(float(int(npc_state.duel_state.get("deadline", 0)) - Time.get_ticks_msec()) / 1000.0)))
	label.text = "剩余时间：%d 秒" % left
	if left <= 0:
		return
	var timer = get_tree().create_timer(1.0)
	timer.timeout.connect(func():
		if is_instance_valid(self):
			_update_wit_countdown_tick(label)
	)

func _submit_wit_duel_sudoku(npc_id, inputs):
	return NpcDuelController._submit_wit_duel_sudoku(self, npc_id, inputs)

func _show_martial_duel_rps(npc_id):
	return NpcDuelController._show_martial_duel_rps(self, npc_id)

func _start_martial_duel_rps(npc_id, player_hp, npc_hp):
	return NpcDuelController._start_martial_duel_rps(self, npc_id, player_hp, npc_hp)

func _show_martial_duel_round():
	return NpcDuelController._show_martial_duel_round(self)

func _martial_duel_choose(choice):
	return NpcDuelController._martial_duel_choose(self, choice)

func _rps_result(a, b):
	return NpcDuelController._rps_result(self, a, b)

func _apply_duel_reward(npc_id, stat_id, label):
	return NpcDuelController._apply_duel_reward(self, npc_id, stat_id, label)

func _apply_duel_failure(npc_id, label, reason):
	return NpcDuelController._apply_duel_failure(self, npc_id, label, reason)

func _set_button_enabled(button, enabled, tooltip_text = ""):
	return NpcGiftController._set_button_enabled(self, button, enabled, tooltip_text)

func _npc_location_summary(npc):
	return NpcGiftController._npc_location_summary(self, npc)

func _locate_npc_from_card(npc_id):
	return NpcGiftController._locate_npc_from_card(self, npc_id)

func _manual_invite_npc(npc_id):
	return NpcGiftController._manual_invite_npc(self, npc_id)

func _add_equipment_links(parent, equipment):
	return NpcGiftController._add_equipment_links(self, parent, equipment)

func _concept_text(name):
	return NpcDialogueController._concept_text(self, name)

func _show_concept_detail(title, text, return_callable = Callable()):
	return NpcDialogueController._show_concept_detail(self, title, text, return_callable)

func _show_gift_dialog(npc_id):
	return NpcGiftController._show_gift_dialog(self, npc_id)

func _give_gift_to_npc(npc_id, item_id, amount_input):
	return NpcGiftController._give_gift_to_npc(self, npc_id, item_id, amount_input)

func _give_money_gift_to_npc(npc_id, money_input):
	return NpcGiftController._give_money_gift_to_npc(self, npc_id, money_input)

func _format_gift_tags(tags):
	return NpcGiftController._format_gift_tags(self, tags)

func _gift_preview_multiplier(npc, item):
	return NpcGiftController._gift_preview_multiplier(self, npc, item)

func _get_npc_model_2d_path(npc):
	return NpcGiftController._get_npc_model_2d_path(self, npc)

func _get_npc_portrait_path(npc):
	return NpcGiftController._get_npc_portrait_path(self, npc)

func _load_runtime_texture(path):
	return NpcGiftController._load_runtime_texture(self, path)

func _invite_npc_to_team(npc_id):
	return NpcGiftController._invite_npc_to_team(self, npc_id)

func _show_npc_diplomacy_panel(npc_id):
	return NpcGiftController._show_npc_diplomacy_panel(self, npc_id)

func _diplomacy_ai_prototype_action(npc_id, tactic):
	return NpcGiftController._diplomacy_ai_prototype_action(self, npc_id, tactic)

func _fill_family_tab(family_id, tab):
	FamilyTabsController.fill_family_tab(self, family_id, tab)

func _show_all_families_tab(current_family_id = ""):
	FamilyTabsController.show_all_families_tab(self, current_family_id)

func _add_family_genealogy_tab(family_id, family):
	FamilyTabsController.add_family_genealogy_tab(self, family_id, family)

func _add_genealogy_graph(family_id, family):
	FamilyTabsController.add_genealogy_graph(self, family_id, family)

func _genealogy_depth(npc_id, family, depth_map):
	return FamilyTabsController.genealogy_depth(npc_id, family, depth_map)

func _add_genealogy_parent_line(graph, parent_center, child_center):
	FamilyTabsController.add_genealogy_parent_line(graph, parent_center, child_center)

func _add_genealogy_spouse_line(graph, a, b):
	FamilyTabsController.add_genealogy_spouse_line(graph, a, b)

func _save_heir_from_select(family_id, heir_select):
	FamilyBusinessController.save_heir_from_select(self, family_id, heir_select)

func _add_genealogy_tree_item(tree, parent_item, npc_id, family_id):
	FamilyTabsController.add_genealogy_tree_item(self, tree, parent_item, npc_id, family_id)

func _add_genealogy_node(npc_id, depth, family_id):
	FamilyTabsController.add_genealogy_node(self, npc_id, depth, family_id)

func _add_npc_portrait_small(parent, npc):
	FamilyTabsController.add_npc_portrait_small(self, parent, npc)

func _npc_display_name(npc_id):
	return FormatUtils.npc_display_name(npc_id)

func _set_heir_and_reopen(family_id, npc_id):
	FamilyBusinessController.set_heir_and_reopen(self, family_id, npc_id)

func _add_family_warehouse_tab(family):
	FamilyBusinessController.add_family_warehouse_tab(self, family)

func _add_residence_npcs(family):
	FamilyBusinessController.add_residence_npcs(self, family)

func _add_family_industry_tab(family_id, family):
	FamilyBusinessController.add_family_industry_tab(self, family_id, family)

func _change_member_distribution_in_industry_tab(family_id, npc_id, delta):
	FamilyBusinessController.change_member_distribution_in_industry_tab(self, family_id, npc_id, delta)

func _on_family_money_slider_changed(value, slider):
	FamilyBusinessController.on_family_money_slider_changed(self, value, slider)

func _on_family_money_slider_ended(value_changed, slider):
	FamilyBusinessController.on_family_money_slider_ended(self, value_changed, slider)

func _on_kingdom_money_slider_changed(value, slider):
	KingdomBusinessController.on_kingdom_money_slider_changed(value, slider)

func _on_kingdom_money_slider_ended(value_changed, slider):
	KingdomBusinessController.on_kingdom_money_slider_ended(self, value_changed, slider)

func _add_family_rule_tab(family_id, family):
	FamilyBusinessController.add_family_rule_tab(self, family_id, family)

func _toggle_family_rule(family_id, rule_id):
	FamilyBusinessController.toggle_family_rule(self, family_id, rule_id)

func _add_family_diplomacy_tab(family_id):
	FamilyBusinessController.add_family_diplomacy_tab(self, family_id)

func _family_diplomacy_action(a, b, action_name):
	FamilyBusinessController.family_diplomacy_action(self, a, b, action_name)

func _fill_kingdom_tab(kingdom_id, tab):
	KingdomTabsController.fill_kingdom_tab(self, kingdom_id, tab)

func _change_position_salary(kingdom_id, index, delta):
	KingdomBusinessController.change_position_salary(self, kingdom_id, index, delta)

func _add_kingdom_family_graph(kingdom_id):
	KingdomTabsController.add_kingdom_family_graph(self, kingdom_id)

func _family_relation_route(start, finish, card_size, line_index):
	return KingdomTabsController.family_relation_route(start, finish, card_size, line_index)

func _add_kingdom_tax_tab(kingdom_id, kingdom):
	KingdomBusinessController.add_kingdom_tax_tab(self, kingdom_id, kingdom)

func _add_tax_adjust_row(title, key, display_value, step, kingdom_id, is_king):
	KingdomBusinessController.add_tax_adjust_row(self, title, key, display_value, step, kingdom_id, is_king)

func _tax_slider_drag_ended(value_changed, kingdom_id, key, slider):
	KingdomBusinessController.tax_slider_drag_ended(self, value_changed, kingdom_id, key, slider)

func _change_kingdom_tax_and_reopen(kingdom_id, key, delta):
	KingdomBusinessController.change_kingdom_tax_and_reopen(self, kingdom_id, key, delta)

func _add_kingdom_money_transfer_controls(kingdom_id, is_king):
	KingdomBusinessController.add_kingdom_money_transfer_controls(self, kingdom_id, is_king)

func _add_kingdom_raw_materials(kingdom_id):
	KingdomBusinessController.add_kingdom_raw_materials(self, kingdom_id)

func _show_all_kingdoms_tab(current_kingdom_id = ""):
	KingdomTabsController.show_all_kingdoms_tab(self, current_kingdom_id)

func _add_kingdom_internal_affairs(kingdom_id, kingdom):
	KingdomBusinessController.add_kingdom_internal_affairs(self, kingdom_id, kingdom)

func _format_policy_effects(card):
	return FormatUtils.format_policy_effects(card)

func _toggle_policy_card(kingdom_id, policy_id):
	KingdomBusinessController.toggle_policy_card(self, kingdom_id, policy_id)

func _show_policy_proposal_dialog(kingdom_id):
	KingdomBusinessController.show_policy_proposal_dialog(self, kingdom_id)

func _create_balanced_policy_from_text(kingdom_id, input):
	KingdomBusinessController.create_balanced_policy_from_text(self, kingdom_id, input)

func _add_kingdom_diplomacy(kingdom_id, kingdom):
	KingdomBusinessController.add_kingdom_diplomacy(self, kingdom_id, kingdom)

func _kingdom_diplomacy_action(a, b, action_name):
	KingdomBusinessController.kingdom_diplomacy_action(self, a, b, action_name)

func _show_player_home():
	return HomeController._show_player_home(self)

func _show_tavern_scene():
	return TavernController._show_tavern_scene(self)

func _leave_tavern_scene():
	return TavernController._leave_tavern_scene(self)

func _show_shared_bottom_bar_over_modal():
	return TavernController._show_shared_bottom_bar_over_modal(self)

func _on_tavern_ui_action(action_name):
	return TavernController._on_tavern_ui_action(self, action_name)

func _show_tavern_npc_card(npc_id):
	return TavernController._show_tavern_npc_card(self, npc_id)

func _return_to_existing_tavern_scene():
	return TavernController._return_to_existing_tavern_scene(self)

func _show_tavern_boss_quick_menu():
	return TavernController._show_tavern_boss_quick_menu(self)

func _show_village_head_quick_menu():
	return HomeController._show_village_head_quick_menu(self)

func _show_town_lord_quick_menu():
	return HomeController._show_town_lord_quick_menu(self)

func _tavern_boss_dialog():
	return TavernController._tavern_boss_dialog(self)

func _tavern_boss_local_info():
	return TavernController._tavern_boss_local_info(self)

func _tavern_recruit_soldiers():
	return TavernController._tavern_recruit_soldiers(self)

func _show_soldier_recruit_screen():
	return CaravanController._show_soldier_recruit_screen(self)

func _do_recruit_soldiers(soldier_type: String, count: int, cost_per_unit: int):
	return CaravanController._do_recruit_soldiers(self, soldier_type, count, cost_per_unit)

func _tavern_lodge():
	return TavernController._tavern_lodge(self)

func _show_rest_screen():
	return HomeController._show_rest_screen(self)

func _stop_resting():
	return HomeController._stop_resting(self)

func _process_rest_daily():
	return HomeController._process_rest_daily(self)

func _tavern_entertain():
	return TavernController._tavern_entertain(self)

func _show_village_production_screen():
	return HomeController._show_village_production_screen(self)

func _generate_default_village_outputs_for_display(loc: Dictionary) -> Dictionary:
	return HomeController._generate_default_village_outputs_for_display(self, loc)

func _adjust_village_raw_output(location_id, item_id, delta):
	return HomeController._adjust_village_raw_output(self, location_id, item_id, delta)

func _home_transfer(resource_id, amount, to_home):
	return HomeController._home_transfer(self, resource_id, amount, to_home)

func _move_home_here():
	return HomeController._move_home_here(self)

func _buy_home_here():
	return HomeController._buy_home_here(self)

func _add_trade_row(parent, item_id, count, price, is_market):
	MarketController.add_trade_row(self, parent, item_id, count, price, is_market)

func _update_trade_preview(value, item_id, slider, is_market, preview):
	MarketController.update_trade_preview(self, value, item_id, slider, is_market, preview)

func _show_caravan_dialog(caravan_id):
	return CaravanController._show_caravan_dialog(self, caravan_id)

func _buy_from_caravan(caravan_id, item_id, slider):
	return CaravanController._buy_from_caravan(self, caravan_id, item_id, slider)

func _rob_caravan(caravan_id):
	return CaravanController._rob_caravan(self, caravan_id)

func _add_label_to(parent, text):
	return UiHelpers.add_label_to(parent, text)

func _show_item_detail(item_id):
	MarketController.show_item_detail(self, item_id)

func _format_market_price_breakdown(breakdown):
	return FormatUtils.format_market_price_breakdown(breakdown)

func _add_item_icon(parent, item):
	UiHelpers.add_item_icon(parent, item)

func _format_goods_dict(goods):
	return FormatUtils.format_goods_dict(goods)

func _add_caravan_table(filter):
	return CaravanController._add_caravan_table(self, filter)

func _add_caravan_table_to(filter, parent):
	return CaravanController._add_caravan_table_to(self, filter, parent)

func _add_caravan_row(caravan_id, caravan):
	return CaravanController._add_caravan_row(self, caravan_id, caravan)

func _add_caravan_row_to(caravan_id, caravan, parent):
	return CaravanController._add_caravan_row_to(self, caravan_id, caravan, parent)

func _format_stats_dict(stats):
	return FormatUtils.format_stats_dict(stats)

func _format_rarity(rarity):
	return FormatUtils.format_rarity(rarity)

func _format_character_stats(stats):
	return FormatUtils.format_character_stats(stats)

func _six_stat_label(stat_id):
	return FormatUtils.six_stat_label(stat_id)

func _stat_value(stats, stat_id):
	return FormatUtils.stat_value(stats, stat_id)

func _format_stat_name(stat_id):
	return FormatUtils.format_stat_name(stat_id)

func _format_share_dict(shares):
	return FormatUtils.format_share_dict(shares)

func _format_equipment_dict(equipment):
	return FormatUtils.format_equipment_dict(equipment)

func _equipment_slot_name(slot):
	return FormatUtils.equipment_slot_name(slot)

func _item_name(item_id):
	return FormatUtils.item_name(item_id)

func _npc_action(npc_id, action_name):
	return NpcGiftController._npc_action(self, npc_id, action_name)

func _send_npc_dialogue(npc_id, input, dialogue):
	return NpcDialogueController._send_npc_dialogue(self, npc_id, input, dialogue)

func _send_npc_dialogue_by_enter(_submitted_text, npc_id, input, dialogue):
	return NpcDialogueController._send_npc_dialogue_by_enter(self, _submitted_text, npc_id, input, dialogue)

func _npc_role_option(npc_id, option, dialogue):
	return NpcDialogueController._npc_role_option(self, npc_id, option, dialogue)

func _show_butler_industry_ai_panel(npc_id):
	return NpcGiftController._show_butler_industry_ai_panel(self, npc_id)

func _create_butler_blueprint_from_input(input):
	return NpcGiftController._create_butler_blueprint_from_input(self, input)

func _discover_raw_material_from_input(input):
	return NpcGiftController._discover_raw_material_from_input(self, input)

func _request_deepseek_dialogue(npc_id, player_text, dialogue, input):
	return NpcDialogueController._request_deepseek_dialogue(self, npc_id, player_text, dialogue, input)

func _on_deepseek_dialogue_completed(result, response_code, headers, body, npc_id, player_text, dialogue, http):
	return NpcDialogueController._on_deepseek_dialogue_completed(self, result, response_code, headers, body, npc_id, player_text, dialogue, http)

func _show_modal(title, push_previous = true):
	return MainModalController._show_modal(self, title, push_previous)

func _hide_modal():
	return MainModalController._hide_modal(self)

func _close_modal():
	return MainModalController._close_modal(self)

func _set_modal_restore(callable):
	return MainModalController._set_modal_restore(self, callable)

func _close_sub_modal():
	return MainModalController._close_sub_modal(self)

func _add_label(text):
	return MainModalController._add_label(self, text)

func _add_recent_records(title, records):
	return MainModalController._add_recent_records(self, title, records)

func _toggle_pause():
	return MainMenuController._toggle_pause(self)

func _set_speed_1():
	return MainMenuController._set_speed_1(self)

func _set_speed_10():
	return MainMenuController._set_speed_10(self)

func _set_speed_30():
	return MainMenuController._set_speed_30(self)

func _on_left_menu_pressed(name):
	return MainMenuController._on_left_menu_pressed(self, name)

func _show_team_screen():
	return MainMenuController._show_team_screen(self)

func _soldier_monthly_costs():
	return MainMenuController._soldier_monthly_costs(self)

func _upgrade_soldier_and_reopen(from_type, to_type, amount):
	return MainMenuController._upgrade_soldier_and_reopen(self, from_type, to_type, amount)

func _on_right_menu_pressed(name):
	return MainMenuController._on_right_menu_pressed(self, name)

func _open_shell_page(page_id: StringName, context: Dictionary = {}) -> bool:
	return MainMenuController._open_shell_page(self, page_id, context)

func _open_shell_action(action: StringName, context: Dictionary = {}) -> bool:
	return MainMenuController._open_shell_action(self, action, context)

func _show_player_industries_screen():
	return MainMenuController._show_player_industries_screen(self)

func _change_distribution_ratio(delta):
	return MainMenuController._change_distribution_ratio(self, delta)

func _request_family_money_100():
	return MainMenuController._request_family_money_100(self)

func _add_family_money_transfer_controls():
	return MainMenuController._add_family_money_transfer_controls(self)

func _update_family_money_transfer_preview(value, label):
	return MainMenuController._update_family_money_transfer_preview(self, value, label)

func _confirm_family_money_transfer(slider):
	return MainMenuController._confirm_family_money_transfer(self, slider)

func _reset_family_money_transfer(slider, label):
	return MainMenuController._reset_family_money_transfer(self, slider, label)

func _transfer_player_family_money(amount):
	return MainMenuController._transfer_player_family_money(self, amount)

func _restore_system_pause_if_needed():
	return MainMenuController._restore_system_pause_if_needed(self)

func _show_developer_debugger():
	return DebugController._show_developer_debugger(self)

func _debug_set_stage(stage):
	return DebugController._debug_set_stage(self, stage)

func _debug_add_personal_money(amount):
	return DebugController._debug_add_personal_money(self, amount)

func _debug_add_family_resource(resource_id, amount):
	return DebugController._debug_add_family_resource(self, resource_id, amount)

func _debug_set_vitality(value):
	return DebugController._debug_set_vitality(self, value)

func _debug_add_player_stat(stat_id, amount):
	return DebugController._debug_add_player_stat(self, stat_id, amount)

func _debug_add_item(item_id, amount):
	return DebugController._debug_add_item(self, item_id, amount)

func _debug_toggle_reveal_all_codex():
	return DebugController._debug_toggle_reveal_all_codex(self)

func _add_intel_tabs(parent):
	return IntelDataController._add_intel_tabs(self, parent)

func _show_locations_intel():
	return IntelDataController._show_locations_intel(self)

func _add_location_intel_row(location_id, indent):
	return IntelDataController._add_location_intel_row(self, location_id, indent)

func _add_location_intel_row_to(location_id, indent, parent):
	return IntelDataController._add_location_intel_row_to(self, location_id, indent, parent)

func _show_location_intel_detail(location_id):
	return IntelDataController._show_location_intel_detail(self, location_id)

func _locate_location_from_intel(location_id):
	return IntelDataController._locate_location_from_intel(self, location_id)

func _show_game_events_intel():
	return IntelDataController._show_game_events_intel(self)

func _show_concept_codex():
	return IntelCodexController._show_concept_codex(self)

func _show_concept_codex_category(category):
	return IntelCodexController._show_concept_codex_category(self, category)

func _show_concept_items():
	return IntelCodexController._show_concept_items(self)

func _show_concept_item_detail(item_id):
	return IntelCodexController._show_concept_item_detail(self, item_id)

func _show_concept_industries():
	return IntelCodexController._show_concept_industries(self)

func _goods_default_price_sum(goods):
	return IntelCodexController._goods_default_price_sum(self, goods)

func _show_officials_intel():
	return IntelDataController._show_officials_intel(self)

func _official_diplomacy_permissions(title):
	return IntelDataController._official_diplomacy_permissions(self, title)

func _request_weapon_regulation_from_official(kingdom_id, npc_id):
	return IntelDataController._request_weapon_regulation_from_official(self, kingdom_id, npc_id)

func _show_market_intel():
	return IntelDataController._show_market_intel(self)

func _show_equipment_codex():
	return IntelCodexController._show_equipment_codex(self)

func _show_pet_codex():
	return IntelCodexController._show_pet_codex(self)

func _show_spell_codex():
	return IntelCodexController._show_spell_codex(self)

func _show_codex_category(category, title):
	return IntelCodexController._show_codex_category(self, category, title)

func _show_npc_codex():
	return IntelCodexController._show_npc_codex(self)

func _show_caravan_intel():
	return IntelDataController._show_caravan_intel(self)

func _locate_caravan_from_intel(caravan_id):
	return IntelDataController._locate_caravan_from_intel(self, caravan_id)

func _show_new_game_dialog():
	return IntelSaveController._show_new_game_dialog(self)

func _confirm_new_game(family_input, player_input):
	return IntelSaveController._confirm_new_game(self, family_input, player_input)

func _show_save_dialog():
	return IntelSaveController._show_save_dialog(self)

func _confirm_save(save_input):
	return IntelSaveController._confirm_save(self, save_input)

func _show_load_dialog():
	return IntelSaveController._show_load_dialog(self)

func _confirm_load(slot_id):
	return IntelSaveController._confirm_load(self, slot_id)

func _confirm_delete_save(slot_id):
	return IntelSaveController._confirm_delete_save(self, slot_id)

func _add_line_edit(parent, label_text, default_text):
	return MainModalController._add_line_edit(self, parent, label_text, default_text)

func _show_notice(message):
	return MainModalController._show_notice(self, message)

func _filter_list(input, list_container):
	return MainModalController._filter_list(self, input, list_container)

func _clear_children(node):
	return MainModalController._clear_children(self, node)

func _map_position(value):
	return MainMapController._map_position(self, value)

func _screen_to_world_map_position(position):
	return MainMapController._screen_to_world_map_position(self, position)

func _distance_to_player(value):
	return MainMapController._distance_to_player(self, value)

func _raw_map_vector(value):
	return MainMapController._raw_map_vector(self, value)

func _build_war_battle_layer():
	return WarBattleUiController._build_war_battle_layer(self)

func _start_war_battle(enemy_npc_id, enemy_label, enemy_soldiers):
	return WarBattleLogicController._start_war_battle(self, enemy_npc_id, enemy_label, enemy_soldiers)

func _get_equipment_defense(equipment):
	return WarBattleLogicController._get_equipment_defense(self, equipment)

func _spawn_war_units(side, enemy_count = 0):
	return WarBattleLogicController._spawn_war_units(self, side, enemy_count)

func _create_war_unit_node(parent, side, unit_type, count, martial, defense, hp, index):
	return WarBattleLogicController._create_war_unit_node(self, parent, side, unit_type, count, martial, defense, hp, index)

func _update_war_battle(delta):
	return WarBattleLogicController._update_war_battle(self, delta)

func _war_battle_tick():
	return WarBattleLogicController._war_battle_tick(self)

func _resolve_combat(attacker, defender):
	return WarBattleLogicController._resolve_combat(self, attacker, defender)

func _update_unit_label(unit):
	return WarBattleUiController._update_unit_label(self, unit)

func _find_nearest_enemy(unit, target_side):
	return WarBattleLogicController._find_nearest_enemy(self, unit, target_side)

func _cleanup_dead_units():
	return WarBattleLogicController._cleanup_dead_units(self)

func _check_war_battle_end():
	return WarBattleInputController._check_war_battle_end(self)

func _handle_war_battle_input(event):
	return WarBattleInputController._handle_war_battle_input(self, event)

func _update_war_unit_movement(delta):
	return WarBattleLogicController._update_war_unit_movement(self, delta)

func _update_war_battle_ui():
	return WarBattleUiController._update_war_battle_ui(self)

func _set_war_speed(speed: float):
	return WarBattleInputController._set_war_speed(self, speed)

func _update_war_speed_buttons():
	return WarBattleUiController._update_war_speed_buttons(self)

func _on_war_pause_toggle():
	return WarBattleInputController._on_war_pause_toggle(self)

func _on_war_retreat_pressed():
	return WarBattleInputController._on_war_retreat_pressed(self)

func _show_battle_result(title, is_victory):
	return WarBattleUiController._show_battle_result(self, title, is_victory)

func _on_battle_claim_reward(is_victory):
	return WarBattleInputController._on_battle_claim_reward(self, is_victory)

func _restart_war_battle():
	return WarBattleInputController._restart_war_battle(self)

func _end_war_battle(title, text):
	return WarBattleInputController._end_war_battle(self, title, text)
