extends Control

const PageRegistry = preload("res://scripts/ui/navigation/ui_page_registry.gd")
const TransferPanelResolver = preload("res://scripts/military/transfer/transfer_panel_resolver.gd")
const Foundation = preload("res://scripts/foundation/foundation.gd")
const LocationStayService = preload("res://scripts/location/location_stay_service.gd")

@onready var page_host: Control = %PageHost
@onready var popup_host: Control = %PopupHost
@onready var notification_host: Control = %NotificationHost
@onready var ui_router: Node = %UiRouter
@onready var bottom_navigation: Control = %BottomNavigation
@onready var legacy_screen: Control = %LegacyMain

var _foundation: Node = null


func _ready() -> void:
	theme = UiThemeFactory.build_theme()
	ui_router.page_host = page_host
	PageRegistry.register_all(ui_router)
	bottom_navigation.page_requested.connect(open_page)
	ui_router.page_opened.connect(_on_page_opened)
	bottom_navigation.visible = false
	# 初始化 Foundation
	_foundation = Foundation.new()
	add_child(_foundation)
	_foundation.setup(ui_router)


func open_page(page_id: StringName, context: Dictionary = {}):
	return ui_router.open_page(page_id, context)


func open_action(action: StringName, context: Dictionary = {}) -> void:
	_on_page_action(action, context)


func close_page() -> void:
	ui_router.close_page()


func is_ui_page_open() -> bool:
	return ui_router.current_page != null and ui_router.current_page.visible


func _ensure_location_payload(payload: Dictionary, action_name: String = "") -> Dictionary:
	var out: Dictionary = payload.duplicate(true)
	var location_id: String = String(out.get("location_id", ""))
	if location_id == "" and World != null and World.state != null:
		out["location_id"] = String(World.state.current_location_id)
	if action_name != "":
		out["action"] = action_name
	return out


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
	# === 基础 action：仍由 game_shell 直接处理 ===
	match String(action):
		"notice":
			notification_host.show_message(String(payload.get("text", "")))
		"打开设置", "system.settings":
			_foundation.open_feature(&"system", &"settings", payload)
		"存读档":
			_foundation.open_feature(&"system", &"save_load", payload)
		"new_game":
			_handle_new_game()
		"debugger", "system.developer":
			_handle_debugger()
		"ai_dialogue_settings":
			_handle_ai_dialogue_settings()
		"ai_event_settings":
			_handle_ai_event_settings()
		"env_settings", "system.environment":
			_handle_env_settings()
		"feature_audit", "system.feature_audit":
			_handle_feature_audit()
		"ai_prompts_settings":
			_handle_ai_prompts_settings()
		# === 旧格式中文 action 兼容 ===
		"打开拍卖行":
			_foundation.open_feature(&"economy", &"auction", payload)
		"查看产业":
			_foundation.open_feature(&"economy", &"industry", payload)
		# === 经济系统标准路由兼容（显式声明便于追踪）===
		"economy.market":
			_foundation.open_feature(&"economy", &"market", payload)
		"economy.auction":
			_foundation.open_feature(&"economy", &"auction", payload)
		"economy.industry":
			_foundation.open_feature(&"economy", &"industry", payload)
		"economy.kingdom_caravan", "economy.family_caravan":
			_foundation.open_feature(&"economy", &"caravan", payload)
		# === 玩家系统标准路由兼容 ===
		"player.inventory":
			_foundation.open_feature(&"player", &"inventory", payload)
		"player.team":
			_foundation.open_feature(&"player", &"team", payload)
		"player.codex":
			_foundation.open_feature(&"player", &"codex", payload)
		# === 任务/史记系统标准路由兼容 ===
		"task.main":
			_foundation.open_feature(&"task", &"main", payload)
		"chronicle.main":
			_foundation.open_feature(&"chronicle", &"main", payload)
		# === 需要特殊 context 处理的 action ===
		"location_warehouse":
			_foundation.open_action(&"economy.location_warehouse", _ensure_location_payload(payload))
		"location_villages":
			_foundation.open_action(&"location.villages", _ensure_location_payload(payload))
		"location.close_scene":
			if ui_router != null and ui_router.has_method("close_page"):
				ui_router.close_page()
			return
		"location.scene":
			_foundation.open_action(&"location.scene", _ensure_location_payload(payload))
			return
		"location.office":
			_foundation.open_action(&"location.office", _ensure_location_payload(payload))
			return
		"location.palace":
			_foundation.open_action(&"location.palace", _ensure_location_payload(payload))
			return
		"location.outskirts":
			_foundation.open_action(&"location.outskirts", _ensure_location_payload(payload))
			return
		"location.tavern":
			_foundation.open_action(&"location.tavern", _ensure_location_payload(payload))
			return
		"concept_detail":
			notification_host.show_message(String(payload.get("text", "该概念尚未补充说明。")))
		"item_detail":
			notification_host.show_message("物品详情：%s（后续接入）" % String(payload.get("item_id", "")))
		# === 遗留功能兼容 ===
		"locate_npc":
			_call_legacy("_locate_npc_from_card", [String(payload.get("npc_id", ""))])
			return
		"locate_location":
			_call_legacy("_locate_location_from_intel", [String(payload.get("location_id", ""))])
			return
		"locate_caravan":
			_call_legacy("_locate_caravan_from_intel", [String(payload.get("caravan_id", ""))])
			return
		"player_home":
			_foundation.open_action(&"intel.player_home", _ensure_location_payload(payload, "player_home"))
			return
		"soldier_recruit":
			_foundation.open_action(&"intel.soldier_recruit", _ensure_location_payload(payload, "soldier_recruit"))
			return
		"village_production":
			_foundation.open_action(&"economy.village_production", _ensure_location_payload(payload, "village_production"))
			return
		"npc_residence":
			_foundation.open_action(&"intel.npc_residence", _ensure_location_payload(payload, "npc_residence"))
			return
		"blueprints":
			_foundation.open_action(&"economy.industry_blueprints", payload)
			return
		"line_upgrade":
			_foundation.open_action(&"economy.line_upgrade", payload)
			return
		"butler_ai":
			_foundation.open_action(&"economy.butler_ai", payload)
			return
		"pet_capture":
			_foundation.open_action(&"companions.pet_capture", payload)
			return
		"martial_duel":
			notification_host.show_message("请在角色界面中进行武斗。")
			return
		"wit_duel":
			notification_host.show_message("请在角色界面中进行智斗。")
			return
		"gift":
			notification_host.show_message("请在角色界面中送礼。")
			return
		"diplomacy":
			notification_host.show_message("请在角色界面中使用外交话术。")
			return
		# === 标准格式 action：通过 Foundation 路由 ===
		"family", "family_info":
			var family_id: String = String(payload.get("family_id", World.state.player_family_id))
			if family_id != "":
				_foundation.open_feature(&"family", &"info", {"family_id": family_id})
			else:
				notification_host.show_message("无家族信息。")
		"kingdom":
			var kingdom_id: String = String(payload.get("kingdom_id", ""))
			if kingdom_id != "":
				_foundation.open_feature(&"kingdom", &"info", {"kingdom_id": kingdom_id})
			else:
				notification_host.show_message("无王国信息。")
		"character":
			var npc_id: String = String(payload.get("npc_id", "player_001"))
			var tab: int = int(payload.get("tab", 0))
			if npc_id == "player_001":
				_foundation.open_feature(&"character", &"detail", {})
			else:
				_foundation.open_feature(&"character", &"detail", {"npc_id": npc_id, "tab": tab})
		"service_npc":
			_foundation.open_action(&"character.service_npc", payload)
		"intel.soldier_recruit":
			_foundation.open_action(&"intel.soldier_recruit", _ensure_location_payload(payload, "soldier_recruit"))
			return
		"intel.player_home":
			_foundation.open_action(&"intel.player_home", _ensure_location_payload(payload, "player_home"))
			return
		"intel.npc_residence":
			_foundation.open_action(&"intel.npc_residence", _ensure_location_payload(payload, "npc_residence"))
			return
		"location_service":
			_foundation.open_action(&"location.service", _ensure_location_payload(payload))
		"location.stay":
			var stay_payload: Dictionary = _ensure_location_payload(payload)
			LocationStayService.start_stay(String(stay_payload.get("location_id", "")))
			close_page()
			notification_host.show_message("已开始停留。")
		"location.stop_stay":
			LocationStayService.stop_stay(String(payload.get("location_id", "")))
			notification_host.show_message("已停止停留。")
		"location_garrison":
			_foundation.open_action(&"military.location_garrison", _ensure_location_payload(payload))
		"location_tax":
			_foundation.open_action(&"economy.location_tax", _ensure_location_payload(payload))
		"location_info":
			_foundation.open_action(&"location.info", _ensure_location_payload(payload))
		"military_transfer":
			_foundation.open_feature(&"military", &"transfer", payload)
		"team_transfer":
			var ctx_t = TransferPanelResolver.resolve("team_transfer", payload)
			_foundation.open_feature(&"military", &"transfer", ctx_t)
		"caravan_guard":
			var ctx_c = TransferPanelResolver.resolve("caravan_guard", payload)
			_foundation.open_feature(&"military", &"caravan_guard", ctx_c)
		# === 其他 action 全部转给 Foundation，走两级路由 ===
		_:
			_foundation.open_action(action, payload)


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
	if ui_router.current_page_id == &"settings":
		ui_router.current_page.on_show({"tab": "dialogue"})
		return
	close_page()
	_foundation.open_feature(&"system", &"api_settings", {"tab": "dialogue"})


func _handle_ai_event_settings() -> void:
	if ui_router.current_page_id == &"settings":
		ui_router.current_page.on_show({"tab": "event"})
		return
	close_page()
	_foundation.open_feature(&"system", &"api_settings", {"tab": "event"})


func _handle_env_settings() -> void:
	close_page()
	_foundation.open_feature(&"system", &"environment", {})


func _handle_feature_audit() -> void:
	var result: Dictionary = _foundation.audit_features()
	var errors: Array = result.get("errors", [])
	var warnings: Array = result.get("warnings", [])
	var text := "功能登记检查：route %d / metadata %d\n错误：%d，警告：%d" % [
		int(result.get("route_count", 0)),
		int(result.get("metadata_count", 0)),
		errors.size(),
		warnings.size(),
	]
	if not errors.is_empty():
		text += "\n首个错误：%s" % String(errors[0].get("message", ""))
	elif not warnings.is_empty():
		text += "\n首个警告：%s" % String(warnings[0].get("message", ""))
	notification_host.show_message(text)


func _handle_ai_prompts_settings() -> void:
	if ui_router.current_page_id == &"settings":
		ui_router.current_page.on_show({"tab": "prompts"})
		return
	close_page()
	_foundation.open_feature(&"system", &"api_settings", {"tab": "prompts"})


func _go_back_or_close() -> void:
	# 优先返回历史页面（如设置页返回系统页），没有历史则直接关闭
	var previous = ui_router.go_back()
	if previous == null:
		ui_router.close_page()


func _on_page_close_requested() -> void:
	if ui_router != null and ui_router.current_page != null and ui_router.current_page.has_meta("context"):
		var context = ui_router.current_page.get_meta("context")
		if context is Dictionary and bool(context.get("from_location_scene", false)):
			var location_id: String = String(context.get("location_id", ""))
			if location_id != "":
				_foundation.open_action(&"location.scene", {"location_id": location_id})
				return
	_go_back_or_close()


func _show_village_production(payload: Dictionary) -> void:
	_foundation.open_action(&"economy.village_production", payload)
