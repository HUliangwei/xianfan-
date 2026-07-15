extends UiPage
class_name CodexPage

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")

const TAB_EQUIPMENT = 0
const TAB_PET = 1
const TAB_SPELL = 2
const TAB_CONCEPT = 3
const TAB_NAMES := ["装备图鉴", "宠物图鉴", "仙术图鉴", "概念百科"]

@onready var title_label: Label = %TitleLabel
@onready var close_button: Button = %CloseButton
@onready var dim: ColorRect = %Dim
@onready var tab_bar: TabBar = %TabBar
@onready var content_container: VBoxContainer = %ContentContainer

var _current_tab: int = TAB_EQUIPMENT


func _ready() -> void:
	page_id = &"codex"
	visible = false
	_apply_page_style()
	close_button.pressed.connect(func(): _play_ui_sound("ui_back"); close_requested.emit())
	tab_bar.tab_changed.connect(_on_tab_changed)


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	_current_tab = int(context.get("tab", TAB_EQUIPMENT))
	visible = true
	tab_bar.current_tab = _current_tab
	refresh()
	_play_ui_sound("ui_open_panel")


func on_hide() -> void:
	visible = false


func refresh() -> void:
	if not is_node_ready():
		return
	match _current_tab:
		TAB_EQUIPMENT:
			title_label.text = "装备图鉴"
			_show_equipment_codex()
		TAB_PET:
			title_label.text = "宠物图鉴"
			_show_codex_category("pet", "宠物图鉴")
		TAB_SPELL:
			title_label.text = "仙术图鉴"
			_show_codex_category("spell", "仙术图鉴")
		TAB_CONCEPT:
			title_label.text = "概念百科"
			_show_concept_codex()


func _on_tab_changed(tab: int) -> void:
	_current_tab = tab
	_play_ui_sound("ui_click")
	refresh()


# ============================================================
# 装备图鉴
# ============================================================

func _show_equipment_codex() -> void:
	_clear(content_container)
	var search_row = HBoxContainer.new()
	search_row.add_theme_constant_override("separation", 8)
	content_container.add_child(search_row)
	var search_input = LineEdit.new()
	search_input.placeholder_text = "搜索装备..."
	search_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search_input.text_changed.connect(_filter_list.bind(content_container, search_input))
	search_row.add_child(search_input)

	var list_container = VBoxContainer.new()
	list_container.add_theme_constant_override("separation", 4)
	list_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_container.add_child(list_container)

	var hidden_count = 0
	for item_id in World.state.items.keys():
		var iid: String = String(item_id)
		var item: Dictionary = World.get_item(iid)
		var item_type: String = String(item.get("type", ""))
		if item_type != "weapon" and item_type != "armor":
			continue
		if not World.is_item_discovered(iid):
			hidden_count += 1
			continue
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		row.name = String(item.get("name", iid))
		list_container.add_child(row)
		_add_item_icon(row, item, iid)
		var label = Label.new()
		label.text = "%s｜类型 %s｜默认价 %d｜重量 %.1f｜属性 %s" % [
			String(item.get("name", iid)), item_type,
			int(item.get("base_price", 0)), float(item.get("weight", 0.0)),
			_format_stats_dict(item.get("stats", {}))
		]
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_color_override("font_color", Color("c8b896"))
		label.add_theme_font_size_override("font_size", 13)
		row.add_child(label)
		var detail_btn = _make_button("详情")
		detail_btn.pressed.connect(func():
			_play_ui_sound("ui_click")
			action_requested.emit(&"item_detail", {"item_id": iid})
		)
		row.add_child(detail_btn)

	if hidden_count > 0:
		var hint = Label.new()
		hint.text = "未发现武器防具条目：%d。通过获得、购买或开发者调试器解锁。" % hidden_count
		hint.add_theme_color_override("font_color", Color(0.6, 0.6, 0.5, 1))
		hint.add_theme_font_size_override("font_size", 11)
		content_container.add_child(hint)


# ============================================================
# 通用图鉴分类（宠物/仙术）
# ============================================================

func _show_codex_category(category: String, title: String) -> void:
	_clear(content_container)
	var search_row = HBoxContainer.new()
	search_row.add_theme_constant_override("separation", 8)
	content_container.add_child(search_row)
	var search_input = LineEdit.new()
	search_input.placeholder_text = "搜索..."
	search_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search_input.text_changed.connect(_filter_list.bind(content_container, search_input))
	search_row.add_child(search_input)

	var list_container = VBoxContainer.new()
	list_container.add_theme_constant_override("separation", 4)
	list_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_container.add_child(list_container)

	var hidden_count = 0
	var visible_count = 0
	var entries: Array = World.get_codex_entries(category)
	for entry in entries:
		var entry_id: String = String(entry.get("id", ""))
		if not World.is_codex_discovered(entry_id):
			hidden_count += 1
			continue
		visible_count += 1
		var row = PanelContainer.new()
		var row_style = StyleBoxFlat.new()
		row_style.bg_color = Color(0.13, 0.086, 0.059, 0.6)
		row_style.border_color = Color(0.463, 0.314, 0.169, 0.4)
		row_style.set_border_width_all(1)
		row_style.set_corner_radius_all(4)
		row_style.content_margin_left = 8.0
		row_style.content_margin_top = 6.0
		row_style.content_margin_right = 8.0
		row_style.content_margin_bottom = 6.0
		row.add_theme_stylebox_override("panel", row_style)
		row.name = String(entry.get("name", entry_id))
		list_container.add_child(row)

		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 8)
		row.add_child(hbox)
		_add_item_icon(hbox, entry, entry_id)

		var label = Label.new()
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var rideable_text = ""
		if category == "pet":
			rideable_text = "可骑乘：%s\n" % ("是" if bool(entry.get("is_rideable", false)) else "否")
		label.text = "%s｜品阶 %s｜来源 %s\n%s%s效果：%s" % [
			String(entry.get("name", entry_id)),
			String(entry.get("rank", "未定")),
			String(entry.get("source", "未知")),
			rideable_text,
			String(entry.get("description", "")),
			_format_stats_dict(entry.get("effects", {}))
		]
		label.add_theme_color_override("font_color", Color("c8b896"))
		label.add_theme_font_size_override("font_size", 13)
		hbox.add_child(label)

	if visible_count == 0:
		var hint = Label.new()
		hint.text = "尚未发现相关图鉴。通过探索、交易、任务或开发者调试器解锁。"
		hint.add_theme_color_override("font_color", Color(0.6, 0.6, 0.5, 1))
		hint.add_theme_font_size_override("font_size", 12)
		content_container.add_child(hint)
	if hidden_count > 0:
		var hint = Label.new()
		hint.text = "未发现条目：%d" % hidden_count
		hint.add_theme_color_override("font_color", Color(0.6, 0.6, 0.5, 1))
		hint.add_theme_font_size_override("font_size", 11)
		content_container.add_child(hint)


# ============================================================
# 概念百科
# ============================================================

func _show_concept_codex() -> void:
	_clear(content_container)
	var desc = Label.new()
	desc.text = "概念百科整合NPC互动、家族王国、市场商品和修行等说明。"
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	desc.add_theme_font_size_override("font_size", 13)
	content_container.add_child(desc)

	# 二级分类按钮
	var cat_row = HBoxContainer.new()
	cat_row.add_theme_constant_override("separation", 6)
	cat_row.alignment = BoxContainer.ALIGNMENT_CENTER
	content_container.add_child(cat_row)

	var categories = [
		{"name": "NPC互动类", "key": "npc_interaction"},
		{"name": "家族王国", "key": "family_kingdom"},
		{"name": "市场商品", "key": "market_goods"},
		{"name": "其他", "key": "other"},
	]
	for cat in categories:
		var btn = _make_button(String(cat["name"]))
		btn.pressed.connect(_show_concept_category.bind(String(cat["key"])))
		cat_row.add_child(btn)

	# 默认显示第一个分类
	_show_concept_category("npc_interaction")


func _show_concept_category(category: String) -> void:
	# 清除分类按钮之后的内容
	var children = content_container.get_children()
	for i in range(2, children.size()):
		children[i].queue_free()

	var search_row = HBoxContainer.new()
	search_row.add_theme_constant_override("separation", 8)
	content_container.add_child(search_row)
	var search_input = LineEdit.new()
	search_input.placeholder_text = "搜索概念..."
	search_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search_input.text_changed.connect(_filter_list.bind(content_container, search_input))
	search_row.add_child(search_input)

	var grid = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_container.add_child(grid)

	var concept_map = {
		"npc_interaction": ["招揽", "过户", "求婚", "刺杀", "和好", "武斗", "智斗", "劫掠"],
		"family_kingdom": ["产业", "装备"],
		"market_goods": ["商品"],
		"other": ["灵根", "切磋仙法"],
	}
	var names: Array = concept_map.get(category, [])
	var is_mortal: bool = String(World.state.player_cultivation_stage) == "凡人"
	for name in names:
		var btn = _make_button(String(name))
		btn.name = String(name)
		if name == "切磋仙法" and is_mortal:
			btn.disabled = true
			btn.tooltip_text = "玩家仍是凡人，仙法概念暂不可展开。"
		else:
			var n = String(name)
			btn.pressed.connect(func():
				_play_ui_sound("ui_click")
				action_requested.emit(&"concept_detail", {"title": n, "text": _concept_text(n)})
			)
		grid.add_child(btn)


# ============================================================
# 搜索筛选
# ============================================================

func _filter_list(input: LineEdit, list_container: Control) -> void:
	var keyword: String = input.text.strip_edges().to_lower()
	for child in list_container.get_children():
		if child is Control:
			if keyword == "":
				child.visible = true
			else:
				child.visible = child.name.to_lower().find(keyword) >= 0


# ============================================================
# 辅助函数
# ============================================================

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
		"招揽": "招揽是尝试让NPC加入队伍、家族或阵营的标准事件。正式判定会读取关系、利益、家族立场、王国归属和AI对话承诺。",
		"过户": "过户是让NPC、资产、产业、村庄或城镇改变归属的标准事件。正式判定会关注合法性、价格、双方权力和见证人。",
		"求婚": "求婚是婚姻与联姻事件入口。它会影响夫妻关系、生育、家族外交和继承谱系。",
		"刺杀": "刺杀是高风险敌对事件。正式系统会读取仇恨、护卫、地点治安、情报暴露和失败反噬。",
		"和好": "和好是修复关系的标准事件。AI会判断道歉、赔偿、共同敌人和家族压力是否足以改变关系。",
		"武斗": "武斗是基于石刀布的即时决斗。双方血量=武力/18，胜利方获得对应属性经验+15、好感+6；失败方好感-4、体力-5。",
		"智斗": "智斗是基于4x4数独的限时对决。时限=60+双方智力差秒。正确完成获得智力经验+15、好感+6；失败好感-4。",
		"劫掠": "劫掠是强制获取NPC物品和金币的敌对事件。必须在NPC身边才能执行，关系-18，正式掉落与反击判定稍后接入。",
		"灵根": "灵根是角色感应、吸纳和转化天地灵气的先天资质。凡人也可以显示灵根字段，但只有通过灵根检测、仙门接触或修行事件后，灵根才会成为突破境界、学习仙术、使用法器和加入仙门的重要条件。",
		"切磋仙法": "切磋仙法属于修行事件，玩家为凡人时不可用。后续会读取境界、法术、灵根和法器。",
		"产业": "产业是家族或个人拥有的生产设施。通过蓝图构思、投资建设、升级生产线来生产商品。产业利润受原材料、市场需求、工人效率和税率影响。",
		"装备": "装备分为武器、防具、坐骑和饰品四大类。装备影响角色六维属性和战斗表现。可通过市场购买、任务奖励、打怪掉落或产业生产获得。",
		"商品": "商品是游戏中可交易的基本单位，包括粮食、原材料、制成品等。每个商品有默认单价、重量、市场需求和产地属性。价格受供需关系动态影响。",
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
