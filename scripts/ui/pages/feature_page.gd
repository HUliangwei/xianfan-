extends "res://scripts/ui/navigation/ui_page.gd"
class_name FeaturePage

@export var page_title := "功能页面"
@export_multiline var page_summary := ""
@export var section_titles: PackedStringArray = []
@export var detail_lines: PackedStringArray = []
@export var action_labels: PackedStringArray = []
@export var accent_color := Color("b89462")

@onready var title_label: Label = %TitleLabel
@onready var summary_label: Label = %SummaryLabel
@onready var world_status_label: Label = %WorldStatusLabel
@onready var section_list: VBoxContainer = %SectionList
@onready var detail_list: VBoxContainer = %DetailList
@onready var action_bar: HBoxContainer = %ActionBar
@onready var close_button: Button = %CloseButton
@onready var refresh_button: Button = %RefreshButton


func _ready() -> void:
	visible = false
	close_button.pressed.connect(func(): close_requested.emit())
	refresh_button.pressed.connect(refresh)
	_build_sections()
	_build_actions()


func refresh() -> void:
	if not is_node_ready():
		return
	title_label.text = page_title
	summary_label.text = page_summary
	world_status_label.text = _build_world_status()
	_build_details()


func _build_sections() -> void:
	_clear(section_list)
	for index in section_titles.size():
		var button = Button.new()
		button.text = section_titles[index]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size = Vector2(170, 40)
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(_select_section.bind(index))
		section_list.add_child(button)
	if section_titles.is_empty():
		var empty = Label.new()
		empty.text = "概览"
		section_list.add_child(empty)


func _select_section(index: int) -> void:
	_context["section"] = index
	for child_index in section_list.get_child_count():
		var button = section_list.get_child(child_index) as Button
		if button != null:
			button.disabled = child_index == index
	_build_details()


func _build_details() -> void:
	_clear(detail_list)
	var selected = int(_context.get("section", 0))
	var section_name = "概览"
	if selected >= 0 and selected < section_titles.size():
		section_name = section_titles[selected]
	var heading = Label.new()
	heading.text = section_name
	heading.add_theme_font_size_override("font_size", 24)
	heading.modulate = accent_color
	detail_list.add_child(heading)
	var rendered_lines: Array[String] = _build_dynamic_lines()
	for configured_line in detail_lines:
		rendered_lines.append(String(configured_line))
	for line in rendered_lines:
		var panel = PanelContainer.new()
		panel.custom_minimum_size = Vector2(0, 56)
		var margin = MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 14)
		margin.add_theme_constant_override("margin_right", 14)
		margin.add_theme_constant_override("margin_top", 10)
		margin.add_theme_constant_override("margin_bottom", 10)
		panel.add_child(margin)
		var label = Label.new()
		label.text = line
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		margin.add_child(label)
		detail_list.add_child(panel)
	if rendered_lines.is_empty():
		var empty = Label.new()
		empty.text = "此处等待世界数据。页面结构已经独立，可单独实例化与测试。"
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		detail_list.add_child(empty)


func _build_actions() -> void:
	_clear(action_bar)
	for label in action_labels:
		var button = Button.new()
		button.text = label
		button.custom_minimum_size = Vector2(110, 38)
		button.pressed.connect(func(): action_requested.emit(StringName(label), get_context()))
		action_bar.add_child(button)


func _build_world_status() -> String:
	if not World.has_world():
		return "世界状态：尚未开始新游戏｜页面可独立预览"
	var location = World.get_current_location()
	return "玩家：%s　地点：%s　时间：%s" % [World.get_player_name(), String(location.get("name", "旅途")), World.get_display_date()]


func _build_dynamic_lines() -> Array[String]:
	var lines: Array[String] = []
	if not World.has_world():
		return lines
	var location = World.get_current_location()
	match String(page_id):
		"character":
			var player = World.get_npc("player_001")
			lines.append("%s｜%s｜境界：%s" % [World.get_player_name(), String(player.get("role", "主角")), String(World.state.player_cultivation_stage)])
			lines.append("个人资金：%d｜体力：%d｜属性：%s" % [World.get_player_carried_money(), int(World.state.player_vitality), str(player.get("stats", {}))])
		"team":
			lines.append("队伍人数：%d｜同行 NPC：%d｜士兵：%d｜士气：%d" % [World.get_team_count(), World.state.followers.size(), int(World.state.player_soldiers), int(World.state.player_morale)])
			lines.append("士兵编制：%s" % str(World.get_player_soldier_summary()))
		"inventory":
			lines.append("背包种类：%d｜装备：%s" % [World.state.inventory.size(), str(World.get_equipment())])
			for item_id in World.state.inventory.keys().slice(0, 6):
				var item = World.get_item(String(item_id))
				lines.append("%s × %d" % [String(item.get("name", item_id)), int(World.state.inventory[item_id])])
		"pet":
			lines.append("随行宠物：%s" % str(World.get_companions()))
			lines.append("灵宠实例：%d｜坐骑速度倍率：%.2f" % [World.get_pet_instances().size(), World.get_player_mount_speed_multiplier()])
		"task":
			lines.append("当前位置：%s｜任务入口已经独立，后续任务数据可直接绑定本页。" % String(location.get("name", "未知")))
		"market":
			lines.append("市场：%s｜个人资金：%d" % [String(location.get("name", "未知地点")), World.get_market_player_total_money()])
			lines.append("本页负责筛选和展示；成交仍通过世界交易系统校验。")
		"auction":
			var listings = World.get_auction_listings_for_location(String(location.get("id", "")))
			lines.append("当地拍品：%d｜可用资金：%d" % [listings.size(), World.get_player_carried_money()])
		"industry":
			lines.append("名下/本地产业：%d｜公共投资者资金：%d" % [World.state.local_industries.size(), int(World.state.common_investor_treasury)])
		"caravan":
			lines.append("世界商队：%d｜当前位置：%s" % [World.get_caravans().size(), String(location.get("name", "未知"))])
		"family":
			var family = World.get_player_family()
			lines.append("%s｜成员：%d｜家主：%s" % [String(family.get("name", "未加入家族")), family.get("members", []).size(), String(family.get("head_npc_id", "未知"))])
			lines.append("家族资源：%s" % str(family.get("resources", {})))
		"kingdom":
			var family = World.get_player_family()
			var kingdom = World.get_kingdom(String(family.get("kingdom_id", "")))
			lines.append("%s｜都城：%s" % [String(kingdom.get("name", "未知王国")), String(kingdom.get("capital_location_id", "未知"))])
			lines.append("王国资源：%s" % str(kingdom.get("resources", {})))
		"intelligence":
			lines.append("已知地点：%d｜人物：%d｜家族：%d｜王国：%d" % [World.state.locations.size(), World.state.npcs.size(), World.state.families.size(), World.state.kingdoms.size()])
		"codex":
			lines.append("图鉴条目：%d｜通过探索、交易、任务和事件逐步发现。" % World.state.codex_entries.size())
		"system":
			lines.append("世界版本：%d｜当前状态：%s｜时间倍率：%d" % [int(World.state.version), "暂停" if World.is_paused() else "运行", World.get_time_scale()])
		"settings":
			lines.append("UI、音效、AI 与游戏环境设置继续由统一设置服务保存。")
		"save_load":
			lines.append("可用存档：%d｜当前进度：%s" % [SaveManager.list_saves().size(), World.get_display_date()])
		"war_battle":
			lines.append("当前队伍士兵：%d｜士气：%d" % [int(World.state.player_soldiers), int(World.state.player_morale)])
		"pet_game":
			lines.append("可用灵宠：%d｜本页面按局创建，退出时不保留对局状态。" % World.get_pet_instances().size())
	return lines


func _clear(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()
