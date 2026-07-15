extends Control

const PageRegistry = preload("res://scripts/ui/navigation/ui_page_registry.gd")

@onready var page_host: Control = %PageHost
@onready var popup_host: Control = %PopupHost
@onready var notification_host: Control = %NotificationHost
@onready var ui_router: Node = %UiRouter
@onready var bottom_navigation: Control = %BottomNavigation
@onready var legacy_screen: Control = %LegacyMain


func _ready() -> void:
	theme = UiThemeFactory.build_theme()
	ui_router.page_host = page_host
	PageRegistry.register_all(ui_router)
	bottom_navigation.page_requested.connect(open_page)
	ui_router.page_opened.connect(_on_page_opened)
	bottom_navigation.visible = false


func open_page(page_id: StringName, context: Dictionary = {}):
	return ui_router.open_page(page_id, context)


func close_page() -> void:
	ui_router.close_page()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if popup_host.has_popup():
			popup_host.close_top()
		elif ui_router.current_page != null:
			_go_back_or_close()
		else:
			open_page(&"system")


func _on_page_opened(_page_id: StringName, page) -> void:
	if not page.action_requested.is_connected(_on_page_action):
		page.action_requested.connect(_on_page_action)
	# 连接关闭信号：关闭按钮和ESC统一走 go_back
	if not page.close_requested.is_connected(_on_page_close_requested):
		page.close_requested.connect(_on_page_close_requested)


func _on_page_action(action: StringName, payload: Dictionary) -> void:
	match String(action):
		"打开设置":
			open_page(&"settings", payload)
		"存读档":
			open_page(&"save_load", payload)
		"打开拍卖行":
			open_page(&"auction", payload)
		"查看产业":
			open_page(&"industry", payload)
		"new_game":
			_handle_new_game()
		"debugger":
			_handle_debugger()
		"ai_dialogue_settings":
			_handle_ai_dialogue_settings()
		"ai_event_settings":
			_handle_ai_event_settings()
		"env_settings":
			_handle_env_settings()
		"ai_prompts_settings":
			_handle_ai_prompts_settings()
		# === 页面间导航 ===
		"family":
			var family_id: String = String(payload.get("family_id", World.state.player_family_id))
			if family_id != "":
				open_page(&"family", {"family_id": family_id})
			else:
				notification_host.show_message("无家族信息。")
		"family_info":
			var family_id: String = String(payload.get("family_id", World.state.player_family_id))
			if family_id != "":
				open_page(&"family", {"family_id": family_id})
			else:
				notification_host.show_message("无家族信息。")
		"kingdom":
			var kingdom_id: String = String(payload.get("kingdom_id", ""))
			if kingdom_id != "":
				open_page(&"kingdom", {"kingdom_id": kingdom_id})
			else:
				notification_host.show_message("无王国信息。")
		"character":
			var npc_id: String = String(payload.get("npc_id", "player_001"))
			var tab: int = int(payload.get("tab", 0))
			if npc_id == "player_001":
				open_page(&"character", {})
			else:
				open_page(&"character", {"npc_id": npc_id, "tab": tab})
		# === 通知/提示 ===
		"notice":
			notification_host.show_message(String(payload.get("text", "")))
		"concept_detail":
			notification_host.show_message(String(payload.get("text", "该概念尚未补充说明。")))
		# === 物品详情 ===
		"item_detail":
			notification_host.show_message("物品详情：%s（后续接入）" % String(payload.get("item_id", "")))
		# === NPC互动 ===
		"martial_duel":
			notification_host.show_message("请在角色界面中进行武斗。")
		"wit_duel":
			notification_host.show_message("请在角色界面中进行智斗。")
		"gift":
			notification_host.show_message("请在角色界面中送礼。")
		"diplomacy":
			notification_host.show_message("请在角色界面中使用外交话术。")
		"locate_npc":
			_call_legacy("_locate_npc_from_card", [String(payload.get("npc_id", ""))])
		"locate_location":
			_call_legacy("_locate_location_from_intel", [String(payload.get("location_id", ""))])
		# === 情报/内政路由 ===
		"player_home":
			open_page(&"intel", {"action": "player_home"})
		"soldier_recruit":
			open_page(&"intel", {"action": "soldier_recruit"})
		"village_production":
			open_page(&"intel", {"action": "village_production"})
		"npc_residence":
			open_page(&"intel", {"action": "npc_residence", "tavern_only": payload.get("tavern_only", false)})
		# === 宠物 ===
		"pet_capture":
			open_page(&"pet", {"action": "pet_capture"})
		# === 产业路由 ===
		"blueprints":
			open_page(&"industry", {"action": "blueprints", "industry_id": payload.get("industry_id", "")})
		"line_upgrade":
			open_page(&"industry", {"action": "line_upgrade", "industry_id": payload.get("industry_id", "")})
		"butler_ai":
			open_page(&"industry", {"action": "butler_ai", "npc_id": payload.get("npc_id", "")})
		# === 商队 ===
		"locate_caravan":
			_call_legacy("_locate_caravan_from_intel", [String(payload.get("caravan_id", ""))])
		_:
			_open_legacy_feature(ui_router.current_page_id, action)


func _open_legacy_feature(page_id: StringName, action: StringName) -> void:
	match String(page_id):
		"character":
			_call_legacy("_show_player_role_screen")
		"team":
			open_page(&"team", {})
		"inventory":
			open_page(&"inventory", {})
		"pet":
			open_page(&"pet", {})
		"task":
			open_page(&"task", {"tab": 0})
		"market":
			open_page(&"market", {})
		"auction":
			open_page(&"auction", {})
		"industry":
			open_page(&"industry", {})
		"caravan":
			open_page(&"caravan", {})
		"family":
			open_page(&"family", {"family_id": World.state.player_family_id})
		"kingdom":
			open_page(&"kingdom", {"kingdom_id": String(World.get_player_family().get("kingdom_id", ""))})
		"intelligence":
			open_page(&"intel", {})
		"codex":
			open_page(&"intel", {})
		"system":
			if String(action) == "继续游戏":
				close_page()
			else:
				_open_legacy_feature(&"system", action)
		"settings":
			if String(action) == "继续游戏":
				close_page()
			else:
				_open_legacy_feature(&"settings", action)
		"war_battle":
			_call_legacy("_start_war_battle", ["", "操练对手", 20])
		_:
			notification_host.show_message("%s：页面事件已发送" % action)


func _call_legacy(method_name: StringName, arguments: Array = []) -> void:
	close_page()
	if legacy_screen != null and legacy_screen.has_method(method_name):
		legacy_screen.callv(method_name, arguments)
		return
	notification_host.show_message("兼容入口不可用：%s" % method_name)


func _handle_new_game() -> void:
	close_page()
	if legacy_screen != null and legacy_screen.has_method("_show_new_game_dialog"):
		legacy_screen.call("_show_new_game_dialog")
		return
	notification_host.show_message("新游戏功能暂不可用")


func _handle_debugger() -> void:
	close_page()
	if legacy_screen != null and legacy_screen.has_method("_show_developer_debugger"):
		legacy_screen.call("_show_developer_debugger")
		return
	notification_host.show_message("调试器暂不可用")


func _handle_ai_dialogue_settings() -> void:
	close_page()
	if legacy_screen != null and legacy_screen.has_method("_show_ai_dialogue_settings"):
		legacy_screen.call("_show_ai_dialogue_settings")
		return
	notification_host.show_message("AI对话设置暂不可用")


func _handle_ai_event_settings() -> void:
	close_page()
	if legacy_screen != null and legacy_screen.has_method("_show_ai_config_settings"):
		legacy_screen.call("_show_ai_config_settings", "ai_event", "专攻事件判定的 AI 模型", "外交、内政、产业蓝图、原材料探索、历史事件和基础功能事件统一走事件AI。各类提示词文件放在 data/ai_prompts/events 下。")
		return
	notification_host.show_message("AI事件设置暂不可用")


func _handle_env_settings() -> void:
	close_page()
	if legacy_screen != null and legacy_screen.has_method("_show_game_environment_settings"):
		legacy_screen.call("_show_game_environment_settings")
		return
	notification_host.show_message("环境参数暂不可用")


func _handle_ai_prompts_settings() -> void:
	close_page()
	if legacy_screen != null and legacy_screen.has_method("_show_ai_prompts_settings"):
		legacy_screen.call("_show_ai_prompts_settings")
		return
	notification_host.show_message("AI提示词设置暂不可用")


func _go_back_or_close() -> void:
	# 优先返回历史页面（如设置页返回系统页），没有历史则直接关闭
	var previous = ui_router.go_back()
	if previous == null:
		ui_router.close_page()


func _on_page_close_requested() -> void:
	_go_back_or_close()
