extends UiPage
class_name IntelPage

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const ExpandableEntry = preload("res://scripts/ui/components/expandable_entry.gd")

# 子控制器
const IntelLocationsController = preload("res://scripts/ui/pages/intel/intel_locations_controller.gd")
const IntelGoodsController = preload("res://scripts/ui/pages/intel/intel_goods_controller.gd")
const IntelOfficialsController = preload("res://scripts/ui/pages/intel/intel_officials_controller.gd")
const IntelCodexController = preload("res://scripts/ui/pages/intel/intel_codex_controller.gd")
const IntelCaravanController = preload("res://scripts/ui/pages/intel/intel_caravan_controller.gd")
const IntelConceptController = preload("res://scripts/ui/pages/intel/intel_concept_controller.gd")
const IntelEventsController = preload("res://scripts/ui/pages/intel/intel_events_controller.gd")
const IntelKingdomFamilyController = preload("res://scripts/ui/pages/intel/intel_kingdom_family_controller.gd")

const TAB_LOCATIONS = 0
const TAB_MARKET = 1
const TAB_OFFICIALS = 2
const TAB_EQUIPMENT = 3
const TAB_PET = 4
const TAB_SPELL = 5
const TAB_CARAVAN = 6
const TAB_CONCEPT = 7
const TAB_EVENTS = 8
const TAB_KINGDOM_FAMILY = 9
const TAB_NAMES := ["地点一览", "商品一览", "官职人员", "装备图鉴", "宠物图鉴", "仙术图鉴", "商队一览", "概念百科", "事件记录", "王国家族"]

@onready var title_label: Label = %TitleLabel
@onready var close_button: Button = %CloseButton
@onready var dim: ColorRect = %Dim
@onready var tab_bar: TabBar = %TabBar
@onready var content_container: VBoxContainer = %ContentContainer

var _current_tab: int = TAB_LOCATIONS
var _current_action: String = ""
var _detail_overlay: PanelContainer = null
var _scene_popup_container: Control = null


func _ready() -> void:
	visible = false
	_apply_page_style()
	close_button.pressed.connect(func(): _play_ui_sound("ui_back"); _request_close())
	tab_bar.tab_changed.connect(_on_tab_changed)


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	set_meta("context", _context)
	_current_action = String(context.get("action", ""))
	if _current_action != "":
		_current_tab = TAB_LOCATIONS
	else:
		_current_tab = int(context.get("tab", TAB_LOCATIONS))
	visible = true
	tab_bar.current_tab = _current_tab
	refresh()
	_play_ui_sound("ui_open_panel")


func on_hide() -> void:
	visible = false
	remove_meta("context")
	_remove_detail_overlay()
	_remove_scene_popup()


func refresh() -> void:
	if not is_node_ready():
		return
	title_label.text = TAB_NAMES[_current_tab]
	_clear(content_container)
	match _current_tab:
		TAB_LOCATIONS: _show_locations_intel()
		TAB_MARKET: _show_market_intel()
		TAB_OFFICIALS: _show_officials_intel()
		TAB_EQUIPMENT: _show_equipment_codex()
		TAB_PET: _show_codex_category("pet", "宠物图鉴")
		TAB_SPELL: _show_codex_category("spell", "仙术图鉴")
		TAB_CARAVAN: _show_caravan_intel()
		TAB_CONCEPT: _show_concept_codex()
		TAB_EVENTS: _show_game_events_intel()
		TAB_KINGDOM_FAMILY: _show_kingdom_family_intel()


func _on_tab_changed(tab: int) -> void:
	_current_tab = tab
	_current_action = ""
	_play_ui_sound("ui_click")
	refresh()


func _request_close() -> void:
	close_requested.emit()


# ============================================================
# 各 Tab 渲染 — 委托子控制器
# ============================================================

func _show_locations_intel() -> void:
	match _current_action:
		"", "location_overview":
			IntelLocationsController._show_locations_intel(self)
		"npc_residence":
			IntelLocationsController.show_npc_residence(self, String(_context.get("location_id", "")), _context)
		"player_home":
			IntelLocationsController.show_player_home(self, String(_context.get("location_id", "")), _context)
		"soldier_recruit":
			IntelLocationsController.show_soldier_recruit(self, String(_context.get("location_id", "")), _context)
		"village_production":
			IntelLocationsController.show_village_production(self, String(_context.get("location_id", "")), _context)
		_:
			_show_unknown_intel_action(_current_action)


func _show_unknown_intel_action(action_name: String) -> void:
	_clear(content_container)
	title_label.text = "情报入口"
	_add_placeholder("未知情报入口：%s" % action_name)
	_add_placeholder("context：%s" % str(_context))


func _show_market_intel() -> void:
	IntelGoodsController._show_market_intel(self)


func _show_officials_intel() -> void:
	IntelOfficialsController._show_officials_intel(self)


func _show_equipment_codex() -> void:
	IntelCodexController.show_equipment_codex(self)


func _show_codex_category(category: String, title: String) -> void:
	IntelCodexController.show_codex_category(self, category, title)


func _show_caravan_intel() -> void:
	IntelCaravanController._show_caravan_intel(self)


func _show_concept_codex() -> void:
	IntelConceptController._show_concept_codex(self)


func _show_game_events_intel() -> void:
	IntelEventsController._show_game_events_intel(self)


func _show_kingdom_family_intel() -> void:
	IntelKingdomFamilyController._show_kingdom_family_intel(self)


func _add_placeholder(text: String) -> void:
	var lbl = Label.new()
	lbl.text = text
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	lbl.add_theme_font_size_override("font_size", 14)
	content_container.add_child(lbl)


# ============================================================
# 公共工具方法
# ============================================================

func _remove_detail_overlay() -> void:
	if _detail_overlay != null:
		_detail_overlay.queue_free()
		_detail_overlay = null
	for child in get_children():
		if child is ColorRect and child.mouse_filter == Control.MOUSE_FILTER_STOP:
			child.queue_free()
			break


func _remove_scene_popup() -> void:
	if _scene_popup_container != null:
		_scene_popup_container.queue_free()
		_scene_popup_container = null


func _close_popup_and_return_to_location() -> void:
	"""弹窗关闭按钮：移除弹窗，然后关闭 IntelPage（由 game_shell 统一处理返回地点）。"""
	_remove_scene_popup()
	close_requested.emit()


func _make_scene_popup(title_text: String, size: Vector2 = Vector2(520, 480)) -> VBoxContainer:
	_remove_scene_popup()
	var popup_dim = ColorRect.new()
	popup_dim.color = Color(0, 0, 0, 0.5)
	popup_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	popup_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(popup_dim)

	_scene_popup_container = PanelContainer.new()
	_scene_popup_container.set_anchors_preset(Control.PRESET_CENTER)
	_scene_popup_container.offset_left = -size.x / 2
	_scene_popup_container.offset_top = -size.y / 2
	_scene_popup_container.offset_right = size.x / 2
	_scene_popup_container.offset_bottom = size.y / 2
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.086, 0.059, 0.98)
	style.border_color = Color(0.608, 0.427, 0.208, 1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 20.0
	style.content_margin_top = 16.0
	style.content_margin_right = 20.0
	style.content_margin_bottom = 16.0
	_scene_popup_container.add_theme_stylebox_override("panel", style)
	add_child(_scene_popup_container)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_scene_popup_container.add_child(vbox)

	var header = HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	vbox.add_child(header)
	var title = Label.new()
	title.text = title_text
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	header.add_child(title)
	var close_btn = _make_button("关闭")
	close_btn.pressed.connect(_close_popup_and_return_to_location)
	header.add_child(close_btn)

	return vbox


func _make_section_label(text: String, parent: Control) -> Label:
	var lbl = Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", 15)
	lbl.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	parent.add_child(lbl)
	return lbl


func _make_title_label(text: String, parent: Control) -> Label:
	var lbl = Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", 17)
	lbl.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	parent.add_child(lbl)
	return lbl


func _make_search_row(placeholder: String) -> HBoxContainer:
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var search_input = LineEdit.new()
	search_input.placeholder_text = placeholder
	search_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search_input.text_changed.connect(_filter_list.bind(search_input))
	row.add_child(search_input)
	return row


func _filter_list(input: LineEdit) -> void:
	var keyword: String = input.text.strip_edges().to_lower()
	for container in content_container.get_children():
		if container is VBoxContainer and container != content_container:
			for child in container.get_children():
				if child is Control:
					if keyword == "":
						child.visible = true
					else:
						child.visible = child.name.to_lower().find(keyword) >= 0


func _add_item_icon(parent: Control, item: Dictionary, item_id: String) -> void:
	var icon = TextureRect.new()
	icon.custom_minimum_size = Vector2(32, 32)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_SCALE
	var image_path: String = String(item.get("image", ""))
	if image_path != "" and ResourceLoader.exists(image_path):
		icon.texture = load(image_path)
	else:
		var id_path = "res://assets/items/%s.png" % item_id
		if ResourceLoader.exists(id_path):
			icon.texture = load(id_path)
	parent.add_child(icon)


func _format_stats_dict(stats) -> String:
	if not stats is Dictionary:
		return ""
	var parts: Array[String] = []
	for key in stats.keys():
		var val = stats[key]
		if val is Dictionary:
			for sub_key in val.keys():
				parts.append("%s%s:%d" % [key, sub_key, int(val[sub_key])])
		elif val is int and int(val) != 0:
			parts.append("%s:%d" % [key, int(val)])
	if parts.is_empty():
		return "无"
	return " ".join(parts)


func _concept_text(name: String) -> String:
	var concepts = {
		"招揽": "招揽是尝试让NPC加入队伍、家族或阵营的标准事件。",
		"过户": "过户是让NPC、资产、产业、村庄或城镇改变归属的标准事件。",
		"求婚": "求婚是婚姻与联姻事件入口。",
		"刺杀": "刺杀是高风险敌对事件。",
		"和好": "和好是修复关系的标准事件。",
		"武斗": "武斗是基于石刀布的即时决斗。",
		"智斗": "智斗是基于4x4数独的限时对决。",
		"劫掠": "劫掠是强制获取NPC物品和金币的敌对事件。",
		"灵根": "灵根是角色感应、吸纳和转化天地灵气的先天资质。",
		"切磋仙法": "切磋仙法属于修行事件，玩家为凡人时不可用。",
		"产业": "产业是家族或个人拥有的生产设施。",
		"装备": "装备分为武器、防具、坐骑和饰品四大类。",
		"官职": "官职是王国治理体系中的核心角色。",
		"商品": "商品是游戏中可交易的基本单位。",
		"商队": "商队是运送货物和资金的运输队伍，分为官商和私商两类。"
			+ "\n\n【官商】隶属于王国，从首都仓库调取食物和资金，只能从首都出发。由国王/城主管理。"
			+ "\n【私商】隶属于家族，从家族住宅仓库调取资源，只能从该家族有住宅的地点出发。"
			+ "\n\n商队数据包含：路线计划(route_plan)、商品计划(trade_plan)、资金计划(fund_plan)、护卫计划(guard_plan)。"
			+ "\n商品计划最多两个商品，每个商品独立选择在目的地售出或收购。"
			+ "\n\n自动委托：系统根据出发地和目的地市场的商品差价，自动选择利润最高的目的地和商品，"
			+ "并计算携带金币、护卫数量和食物储备。若仓库/金库资源不足，会逐步降低携带金币和护卫，最终设为待命模式。",
	}
	return String(concepts.get(name, "该概念尚未补充说明。"))


func _apply_page_style() -> void:
	if title_label != null:
		title_label.add_theme_font_size_override("font_size", 28)
		title_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	if close_button != null:
		close_button.add_theme_font_size_override("font_size", 14)


func _make_button(text: String) -> Button:
	var btn = Button.new()
	btn.text = text
	_apply_btn_style(btn)
	return btn


func _apply_btn_style(btn: Button) -> void:
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.208, 0.133, 0.086, 0.9)
	style.border_color = Color(0.463, 0.314, 0.169, 1)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 10.0
	style.content_margin_top = 4.0
	style.content_margin_right = 10.0
	style.content_margin_bottom = 4.0
	btn.add_theme_stylebox_override("normal", style)
	var hover = StyleBoxFlat.new()
	hover.bg_color = Color(0.286, 0.188, 0.114, 0.95)
	hover.border_color = Color(0.82, 0.604, 0.294, 1)
	hover.set_border_width_all(1)
	hover.set_corner_radius_all(4)
	hover.content_margin_left = 10.0
	hover.content_margin_top = 4.0
	hover.content_margin_right = 10.0
	hover.content_margin_bottom = 4.0
	btn.add_theme_stylebox_override("hover", hover)


func _clear(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()


func _play_ui_sound(action_name: String) -> void:
	if Engine.has_singleton("AudioManager") or has_node("/root/AudioManager"):
		AudioManager.play(action_name)
