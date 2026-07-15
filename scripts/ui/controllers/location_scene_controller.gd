## DEPRECATED: 旧地点场景控制器。
## 新入口统一使用 location.scene -> scripts/ui/pages/location_scene_page.gd。
## 本文件仅保留兼容转发，不再新增业务逻辑。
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


static func _refresh_scene_panel(ctx):
	if ctx.mode == "map":
		return
	var current_location: Dictionary = World.get_current_location()
	var current_location_id: String = String(current_location.get("id", ""))
	if current_location_id != "" and ctx.has_method("_open_shell_action"):
		ctx.mode = "map"
		ctx._refresh_mode_visibility()
		ctx._open_shell_action(&"location.scene", {"location_id": current_location_id})
		return
	var location = World.get_current_location()
	ctx.scene_info_label.text = ctx._location_text_background(location)
	ctx._clear_children(ctx.scene_cards)
	ctx.scene_state.card_buttons = []
	ctx.scene_state.card_data = ctx._get_scene_cards(String(location.get("type", "")))
	for i in range(ctx.scene_state.card_data.size()):
		var card = ctx.scene_state.card_data[i]
		var button = SceneEntryCard.new()
		button.setup(card)
		button.pressed.connect(ctx._on_scene_card_pressed.bind(card))
		button.mouse_entered.connect(ctx._on_scene_card_hover.bind(i))
		ctx.scene_cards.add_child(button)
		ctx.scene_state.card_buttons.append(button)
	if ctx.scene_state.card_selected_index >= ctx.scene_state.card_data.size():
		ctx.scene_state.card_selected_index = 0
	ctx._apply_scene_card_selection(false)

static func _on_scene_card_hover(ctx, index):
	if index == ctx.scene_state.card_selected_index:
		return
	ctx.scene_state.card_selected_index = index
	ctx._apply_scene_card_selection(true)

static func _apply_scene_card_selection(ctx, play_sound):
	for i in range(ctx.scene_state.card_buttons.size()):
		var button = ctx.scene_state.card_buttons[i]
		if not is_instance_valid(button):
			continue
		var selected = (i == ctx.scene_state.card_selected_index)
		var target_y = -10.0 if selected else 0.0
		var tween = ctx.create_tween()
		tween.tween_property(button, "position:y", target_y, 0.12)
		if selected:
			button.modulate = Color(1.0, 0.95, 0.7)
			button.grab_focus()
		else:
			button.modulate = Color(1, 1, 1)
	if play_sound:
		ctx._play_ui_sound("ui_open_panel")

static func _location_text_background(ctx, location):
	var name = String(location.get("name", "未知地点"))
	var description = String(location.get("text_background", location.get("description", "")))
	var history = String(location.get("history", ""))
	if description.find(history) >= 0:
		history = ""
	var image_notes = String(location.get("image_notes", ""))
	var hooks = location.get("story_hooks", [])
	var hook_text = ""
	if hooks is Array and not hooks.is_empty():
		hook_text = "\n传闻：%s" % "".join(hooks)
	var visual_text = ""
	if image_notes != "":
		visual_text = "\n背景：%s" % image_notes
	return "当前场景：%s\n%s\n%s%s%s\n选择下方卡片进入具体区域。" % [name, description, history, hook_text, visual_text]

static func _get_scene_cards(ctx, location_type):
	var base = [
		{"id": "residence", "name": "NPC住լ"},
		{"id": "market", "name": "市场"},
		{"id": "tavern", "name": "酒馆"},
		{"id": "home", "name": "玩家住宅"},
		{"id": "industry", "name": "产业"},
		{"id": "leave", "name": "关闭"}
	]
	if ctx.npc_state.resting_active:
		base.insert(0, {"id": "stop_rest", "name": "⏹停止停留"})
	if location_type == "town":
		base.insert(0, {"id": "magistrate_office", "name": "城管"})
		# 如果有都，增加王国选项
		var current_loc: Dictionary = World.get_current_location()
		var current_loc_id: String = String(current_loc.get("id", ""))
		for k_id in World.state.kingdoms:
			var k: Dictionary = World.state.kingdoms[k_id]
			if String(k.get("capital_location_id", "")) == current_loc_id:
				base.insert(1, {"id": "palace", "name": "王宫"})
				break
		base.insert(3, {"id": "auction", "name": "拍卖"})
		base.insert(4, {"id": "recruit_soldiers", "name": "招募士兵"})
		base.insert(5, {"id": "rest", "name": "停留休息"})
	if location_type == "village":
		base.insert(0, {"id": "village_head_home", "name": "村管"})
		for i in range(base.size() - 1, -1, -1):
			var cid = String(base[i].get("id", ""))
			if cid == "industry" or cid == "tavern" or cid == "home":
				base.remove_at(i)
		base.insert(3, {"id": "pet_capture", "name": "抓宠物"})
		base.insert(4, {"id": "village_production", "name": "资源"})
		base.insert(5, {"id": "recruit_soldiers", "name": "招募士兵"})
		base.insert(6, {"id": "rest", "name": "停留休息"})
	if location_type == "sect_village":
		base[0]["name"] = "仙门办事处"
		for i in range(base.size() - 1, -1, -1):
			if String(base[i].get("id", "")) == "industry":
				base.remove_at(i)
		base.insert(3, {"id": "pet_capture", "name": "寻灵"})
	return base

static func _on_scene_card_pressed(ctx, card):
	var card_id = String(card.get("id", ""))
	var location: Dictionary = World.get_current_location()
	var location_id: String = String(location.get("id", ""))
	if card_id == "residence":
		ctx._open_shell_action(&"intel.npc_residence", {"location_id": location_id})
	elif card_id == "magistrate_office":
		ctx._open_shell_action(&"location.office", {"location_id": location_id, "mode": "office", "sub_panel": "overview", "office_type": "town_office", "manager_type": "city_manager"})
	elif card_id == "village_head_home":
		ctx._open_shell_action(&"location.office", {"location_id": location_id, "mode": "office", "sub_panel": "overview", "office_type": "village_head_house", "manager_type": "village_manager"})
	elif card_id == "tavern":
		ctx._show_tavern_scene()
	elif card_id == "market":
		ctx._open_shell_action(&"economy.market", {"location_id": location_id})
	elif card_id == "auction":
		ctx._open_shell_action(&"economy.auction", {"location_id": location_id})
	elif card_id == "home":
		ctx._open_shell_action(&"intel.player_home", {"location_id": location_id})
	elif card_id == "industry":
		ctx._open_shell_action(&"economy.industry", {"location_id": location_id})
	elif card_id == "pet_capture":
		ctx._open_shell_action(&"companions.pet_capture", {"location_id": location_id})
	elif card_id == "village_production":
		ctx._open_shell_action(&"economy.village_production", {"location_id": location_id, "mode": "office", "sub_panel": "village_production"})
	elif card_id == "recruit_soldiers":
		ctx._open_shell_action(&"intel.soldier_recruit", {"location_id": location_id})
	elif card_id == "stop_rest":
		ctx._stop_resting()
	elif card_id == "rest":
		ctx._show_rest_screen()
	elif card_id == "palace":
		var kingdom_id: String = String(location.get("kingdom_id", ""))
		ctx._open_shell_action(&"location.palace", {"location_id": location_id, "kingdom_id": kingdom_id})
	elif card_id == "leave":
		ctx._open_shell_action(&"location.close_scene", {"location_id": location_id})
	else:
		ctx._show_notice("进入%s。该功能稍后接入。" % String(card.get("name", "")))

static func _show_palace_screen(ctx) -> void:
	ctx._show_modal("王宫")
	ctx._set_modal_restore(ctx._show_palace_screen)
	var location = World.get_current_location()
	var loc_id: String = String(location.get("id", ""))

	# 找到对应的王国
	var kingdom_id: String = ""
	for k_id in World.state.kingdoms:
		var k: Dictionary = World.state.kingdoms[k_id]
		if String(k.get("capital_location_id", "")) == loc_id:
			kingdom_id = String(k_id)
			break

	if kingdom_id == "":
		ctx._add_label("此地无王国管辖。")
		return

	var kingdom: Dictionary = World.get_kingdom(kingdom_id)
	ctx._add_label("%s王国" % String(kingdom.get("name", "")))
	ctx._add_label("统治者：%s" % String(kingdom.get("ruler_family_id", "未知")))
	ctx._add_label("国库资金：%d" % int(kingdom.get("resources", {}).get("treasury", 0)))
	ctx._add_label("王国粮%d" % World.get_kingdom_food_total(kingdom_id))

	# 国库按钮
	var treasury_btn = Button.new()
	treasury_btn.text = "查看国库"
	var captured_kid: String = kingdom_id
	treasury_btn.pressed.connect(func():
		ctx._hide_modal()
		ctx._open_shell_page(&"kingdom", {"kingdom_id": captured_kid})
	)
	ctx.modal_body.add_child(treasury_btn)

static func _show_npc_residence_dialog(ctx, tavern_only):
	ctx._show_modal("拜访 NPC")
	ctx._set_modal_restore(ctx._show_npc_residence_dialog.bind(tavern_only))
	var location = World.get_current_location()
	var scene_id = "residence"
	if tavern_only:
		scene_id = "tavern"
	var npcs = World.get_npcs_at_scene(String(location.get("id", "")), scene_id)
	var wait_row = HBoxContainer.new()
	wait_row.add_theme_constant_override("separation", 6)
	ctx.modal_body.add_child(wait_row)
	var wait_input = SpinBox.new()
	wait_input.min_value = 1
	wait_input.max_value = 24
	wait_input.step = 1
	wait_input.value = 1
	wait_input.custom_minimum_size = Vector2(90, 0)
	wait_row.add_child(wait_input)
	ctx._add_button(wait_row, "等待指定小时", ctx._wait_hours_button_pressed.bind(tavern_only, wait_input))
	if npcs.is_empty():
		ctx._add_label("此时没有可用NPC。NPC会随时间在住宅、酒馆和大地图之间移动。")
		return
	for npc in npcs:
		var button = Button.new()
		button.text = "%s｜%s｜%s" % [String(npc.get("name", "")), String(npc.get("role", "")), String(npc.get("residence", ""))]
		button.pressed.connect(func(): ctx._open_shell_page(&"character", {"npc_id": String(npc.get("id", ""))}))
		ctx.modal_body.add_child(button)

static func _wait_one_hour_and_reopen(ctx, tavern_only):
	# 不直接调用等待函数，避免 Godot 4 对协程调用链做严格检查。
	ctx.call_deferred("_wait_hours_and_reopen", tavern_only, null)

static func _wait_hours_and_reopen(ctx, tavern_only, wait_input):
	# 不暂停执行，避免调用 main_screen.gd 路由函数时把调用链变成协程。
	# 这里改用 Timer 回调，解析阶段不会报错。
	var hours = 1
	if wait_input != null:
		hours = clampi(int(wait_input.value), 1, 24)
	var before = World.get_display_date()
	ctx._show_modal("等待中")
	var label = Label.new()
	label.text = "时间流逝：%s" % before
	ctx.modal_body.add_child(label)
	var timer = ctx.get_tree().create_timer(0.35)
	timer.timeout.connect(func():
		if not is_instance_valid(ctx) or not is_instance_valid(label):
			return
		World.set_paused(false)
		for i in range(hours):
			World.update_simulation(1.1 / max(1.0, float(World.get_time_scale())))
		World.set_paused(true)
		label.text = "时间流逝：%s →%s" % [before, World.get_display_date()]
		var reopen_timer = ctx.get_tree().create_timer(0.45)
		reopen_timer.timeout.connect(func():
			if is_instance_valid(ctx):
				ctx._show_npc_residence_dialog(tavern_only)
		)
	)

static func _show_dedicated_official_dialog(ctx, kind):
	var location = World.get_current_location()
	if location == null:
		return
	var loc_id: String = String(location.get("id", ""))
	var service_type: String = ""
	var display_name: String = ""
	var actions: Array = []

	if String(kind) == "town_lord":
		service_type = "city_clerk"
		display_name = "城管"
		actions = [
			{"name": "打开城镇仓库", "id": "town_warehouse"},
			{"name": "打开城镇驻军", "id": "town_garrison"},
			{"name": "打开城镇税收", "id": "town_tax"},
			{"name": "查看下辖村庄", "id": "town_villages"},
			{"name": "查看城主信息", "id": "town_lord_info"},
		]
	else:
		service_type = "village_clerk"
		display_name = "村管"
		actions = [
			{"name": "打开村庄仓库", "id": "village_warehouse"},
			{"name": "打开村庄驻军", "id": "village_garrison"},
			{"name": "打开村庄税收", "id": "village_tax"},
			{"name": "打开村庄资源点", "id": "village_resources"},
			{"name": "查看村长信息", "id": "village_head_info"},
		]

	ctx.show_page("location_service", {
		"location_id": loc_id,
		"service_type": service_type,
	})
