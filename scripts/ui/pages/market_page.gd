extends UiPage
class_name MarketPage

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")

const TAB_ALL = "全部"
const TAB_FOOD = "粮食"
const TAB_WEAPON_ARMOR = "防具与武器"
const TAB_MOUNT_PET = "坐骑与宠物"
const TAB_RAW_MATERIAL = "原材料"
const TAB_OTHER = "其他商品"
const TAB_SPECIAL = "特殊商品"
const TAB_LIST := [TAB_ALL, TAB_FOOD, TAB_WEAPON_ARMOR, TAB_MOUNT_PET, TAB_RAW_MATERIAL, TAB_OTHER, TAB_SPECIAL]

@onready var title_label: Label = %TitleLabel
@onready var close_button: Button = %CloseButton
@onready var status_label: Label = %StatusLabel
@onready var tab_bar: TabBar = %TabBar
@onready var items_list: VBoxContainer = %ItemsList
@onready var items_scroll: ScrollContainer = %ItemsScroll
@onready var confirm_button: Button = %ConfirmButton
@onready var dim: ColorRect = %Dim

var _pending_buy: Dictionary = {}
var _pending_sell: Dictionary = {}
var _all_item_ids: Array[String] = []
var _current_tab: String = TAB_ALL
var _detail_overlay: Control = null


func _ready() -> void:
	page_id = &"market"
	visible = false
	_apply_page_style()
	close_button.pressed.connect(func(): _play_ui_sound("ui_back"); close_requested.emit())
	tab_bar.tab_changed.connect(_on_tab_changed)
	confirm_button.pressed.connect(_on_confirm)


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	visible = true
	_pending_buy.clear()
	_pending_sell.clear()
	refresh()
	_play_ui_sound("ui_open_panel")


func on_hide() -> void:
	visible = false
	_close_detail_overlay()


func refresh() -> void:
	if not is_node_ready():
		return
	var location: Dictionary = World.get_current_location()
	var location_type: String = String(location.get("type", ""))
	if location_type == "village":
		var market_id: String = World.get_market_location_id(String(location.get("id", "")))
		var market_loc: Dictionary = World.get_location(market_id)
		var market_name: String = String(market_loc.get("name", "")) if not market_loc.is_empty() else ""
		if market_name != "" and market_name != String(location.get("name", "")):
			title_label.text = "%s市场（所属市场：%s城镇市场）" % [String(location.get("name", "当前地点")), market_name]
		else:
			title_label.text = "%s市场" % String(location.get("name", "当前地点"))
	else:
		title_label.text = "%s市场" % String(location.get("name", "当前地点"))
	_collect_items()
	_refresh_items()
	_refresh_status()


func _apply_page_style() -> void:
	if title_label != null:
		title_label.add_theme_font_size_override("font_size", 28)
		title_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	if close_button != null:
		close_button.add_theme_font_size_override("font_size", 14)
	if status_label != null:
		status_label.add_theme_color_override("font_color", Color("c8b896"))
		status_label.add_theme_font_size_override("font_size", 11)
	if confirm_button != null:
		confirm_button.add_theme_font_size_override("font_size", 16)


func _collect_items() -> void:
	_all_item_ids.clear()
	var location: Dictionary = World.get_current_location()
	var goods: Dictionary = location.get("market_goods", {})
	for item_id in goods.keys():
		var id: String = String(item_id)
		if not _all_item_ids.has(id):
			_all_item_ids.append(id)
	for item_id in World.get_inventory().keys():
		var id: String = String(item_id)
		if not _all_item_ids.has(id):
			_all_item_ids.append(id)


func _on_tab_changed(tab: int) -> void:
	if tab >= 0 and tab < TAB_LIST.size():
		_current_tab = TAB_LIST[tab]
		_play_ui_sound("ui_click")
		_refresh_items()


func _refresh_items() -> void:
	_clear(items_list)
	var location: Dictionary = World.get_current_location()
	var goods: Dictionary = location.get("market_goods", {})
	var inventory: Dictionary = World.get_inventory()
	for item_id in _all_item_ids:
		if _current_tab != TAB_ALL:
			var item: Dictionary = World.get_item(item_id)
			if _classify_item(item, item_id) != _current_tab:
				continue
		var market_count: int = int(goods.get(item_id, 0))
		var backpack_count: int = int(inventory.get(item_id, 0))
		_add_item_row(item_id, market_count, backpack_count)


func _add_item_row(item_id: String, market_count: int, backpack_count: int) -> void:
	var item: Dictionary = World.get_item(item_id)
	var location: Dictionary = World.get_current_location()
	var location_id: String = String(location.get("id", ""))
	var price: int = World.get_market_price(location_id, item_id)

	var row = PanelContainer.new()
	var row_style = StyleBoxFlat.new()
	row_style.bg_color = Color(0.13, 0.086, 0.059, 0.6)
	row_style.border_color = Color(0.463, 0.314, 0.169, 0.4)
	row_style.set_border_width_all(1)
	row_style.set_corner_radius_all(4)
	row.add_theme_stylebox_override("panel", row_style)
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_bottom", 4)
	row.add_child(margin)
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	margin.add_child(hbox)

	# 物品图标（可点击查看详情）
	var icon = _create_item_icon(item, item_id)
	hbox.add_child(icon)

	# 名称+数量+价格
	var name_label = Label.new()
	name_label.text = "%s｜市场%d｜背包%d｜单价%d" % [
		String(item.get("name", item_id)), market_count, backpack_count, price
	]
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.add_theme_color_override("font_color", Color("c8b896"))
	name_label.add_theme_font_size_override("font_size", 13)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hbox.add_child(name_label)

	# 滑条
	var slider = HSlider.new()
	slider.min_value = 0
	slider.max_value = max(1, market_count + backpack_count)
	slider.step = 1
	slider.value = backpack_count
	slider.custom_minimum_size = Vector2(140, 0)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(slider)

	# 预览
	var preview = Label.new()
	preview.custom_minimum_size = Vector2(200, 0)
	preview.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	preview.add_theme_font_size_override("font_size", 11)
	preview.text = "不交易"
	hbox.add_child(preview)

	slider.value_changed.connect(_on_slider_changed.bind(item_id, market_count, backpack_count, name_label, preview))
	slider.value_changed.connect(func(_v): _play_ui_sound("market_slider_tick"))

	# 详情按钮
	var detail_btn = Button.new()
	detail_btn.text = "详情"
	detail_btn.pressed.connect(_on_item_detail.bind(item_id))
	_apply_btn_style(detail_btn)
	hbox.add_child(detail_btn)

	items_list.add_child(row)


func _on_slider_changed(value: float, item_id: String, market_count: int, backpack_count: int, label: Label, preview: Label) -> void:
	var location: Dictionary = World.get_current_location()
	var location_id: String = String(location.get("id", ""))
	var final_count: int = int(round(value))
	var delta: int = final_count - backpack_count
	var price: int = World.get_market_price(location_id, item_id)
	var item: Dictionary = World.get_item(item_id)

	label.text = "%s｜市场%d｜背包%d｜单价%d" % [
		String(item.get("name", item_id)),
		market_count - delta, final_count, price
	]

	if delta > 0:
		_pending_buy[item_id] = delta
		_pending_sell.erase(item_id)
		var result: Dictionary = World.preview_market_transaction(item_id, delta, true)
		preview.text = "买入%d｜总价%d｜下件价%d" % [int(result.get("count", 0)), int(result.get("money", 0)), int(result.get("next_price", 0))]
	elif delta < 0:
		_pending_sell[item_id] = -delta
		_pending_buy.erase(item_id)
		var result: Dictionary = World.preview_market_transaction(item_id, -delta, false)
		preview.text = "卖出%d｜总价%d｜下件价%d" % [int(result.get("count", 0)), int(result.get("money", 0)), int(result.get("next_price", 0))]
	else:
		_pending_buy.erase(item_id)
		_pending_sell.erase(item_id)
		preview.text = "不交易"
	_refresh_status()


func _refresh_status() -> void:
	if status_label == null:
		return
	var location: Dictionary = World.get_current_location()
	var market_gold: int = int(location.get("market_gold", 0))
	var player_money: int = World.get_market_player_total_money()
	var carried: int = World.get_player_carried_money()
	var home_money: int = World.get_local_home_money()

	var buy_total = 0
	var sell_total = 0
	for item_id in _pending_buy:
		var result: Dictionary = World.preview_market_transaction(String(item_id), int(_pending_buy[item_id]), true)
		buy_total += int(result.get("money", 0))
	for item_id in _pending_sell:
		var result: Dictionary = World.preview_market_transaction(String(item_id), int(_pending_sell[item_id]), false)
		sell_total += int(result.get("money", 0))

	var home_after: int = max(0, home_money - buy_total)
	var carried_after: int = carried - max(0, buy_total - home_money) + sell_total

	status_label.text = "市场金库：%d→%d｜背包金币：%d→%d｜住宅金库：%d→%d｜可用金币：%d→%d" % [
		market_gold, market_gold + buy_total - sell_total,
		carried, carried_after,
		home_money, home_after,
		player_money, player_money - buy_total + sell_total
	]


func _on_confirm() -> void:
	var player_money: int = World.get_market_player_total_money()
	var sell_total = 0
	for item_id in _pending_sell:
		var result: Dictionary = World.preview_market_transaction(String(item_id), int(_pending_sell[item_id]), false)
		sell_total += int(result.get("money", 0))
	var buy_total = 0
	for item_id in _pending_buy:
		var result: Dictionary = World.preview_market_transaction(String(item_id), int(_pending_buy[item_id]), true)
		buy_total += int(result.get("money", 0))

	if buy_total > player_money + sell_total:
		_play_ui_sound("ui_error")
		return

	for item_id in _pending_sell:
		World.sell_item(String(item_id), int(_pending_sell[item_id]))
	for item_id in _pending_buy:
		World.buy_item(String(item_id), int(_pending_buy[item_id]))
	_pending_buy.clear()
	_pending_sell.clear()
	_play_ui_sound("ui_confirm_trade")
	refresh()


func _on_item_detail(item_id: String) -> void:
	_play_ui_sound("ui_open_panel")
	_show_item_detail_overlay(item_id)


func _show_item_detail_overlay(item_id: String) -> void:
	_close_detail_overlay()
	var item: Dictionary = World.get_item(item_id)
	var location: Dictionary = World.get_current_location()
	var location_id: String = String(location.get("id", ""))

	_detail_overlay = PanelContainer.new()
	var overlay_style = StyleBoxFlat.new()
	overlay_style.bg_color = Color(0.13, 0.086, 0.059, 0.98)
	overlay_style.border_color = Color(0.608, 0.427, 0.208, 1)
	overlay_style.set_border_width_all(2)
	overlay_style.set_corner_radius_all(6)
	overlay_style.content_margin_left = 20.0
	overlay_style.content_margin_top = 16.0
	overlay_style.content_margin_right = 20.0
	overlay_style.content_margin_bottom = 16.0
	_detail_overlay.add_theme_stylebox_override("panel", overlay_style)
	_detail_overlay.set_anchors_preset(Control.PRESET_CENTER)
	_detail_overlay.offset_left = -300
	_detail_overlay.offset_top = -220
	_detail_overlay.offset_right = 300
	_detail_overlay.offset_bottom = 220
	_detail_overlay.z_index = 100

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	_detail_overlay.add_child(vbox)

	# 标题行
	var header = HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	vbox.add_child(header)
	var title = Label.new()
	title.text = "商品｜%s" % String(item.get("name", item_id))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	header.add_child(title)
	var close_btn = Button.new()
	close_btn.text = "关闭"
	close_btn.custom_minimum_size = Vector2(80, 32)
	_apply_btn_style(close_btn)
	close_btn.pressed.connect(func(): _play_ui_sound("ui_back"); _close_detail_overlay())
	header.add_child(close_btn)

	# 图标+信息行
	var info_row = HBoxContainer.new()
	info_row.add_theme_constant_override("separation", 10)
	vbox.add_child(info_row)
	var icon = _create_item_icon(item, item_id)
	icon.custom_minimum_size = Vector2(48, 48)
	info_row.add_child(icon)

	var item_type: String = String(item.get("type", ""))
	var text = "类型：%s\n重量：%.1f\n默认单价：%d\n说明：%s" % [
		item_type,
		float(item.get("weight", 0.0)),
		World.get_item_base_price(item_id),
		String(item.get("description", ""))
	]
	if item_type == "pet" or item_type == "mount":
		text += "\n可骑乘：%s" % ("是" if bool(item.get("is_rideable", false)) else "否")
	var ingredients: Dictionary = item.get("ingredients", {})
	if ingredients.is_empty():
		text += "\n原料：无"
	else:
		text += "\n原料：%s" % FormatUtils.format_goods_dict(ingredients)
		text += "\n默认价公式：产品默认价 = 原材料默认价之和 = %d" % World.get_item_base_price(item_id)
	text += "\n默认单户需求：%.3f｜默认市场需求：%d" % [
		float(item.get("household_demand", 0.0)),
		int(item.get("market_demand", 0))
	]
	if int(item.get("added_value", 0)) > 0:
		text += "\n原工艺增值记录：%d（旧数据备注）" % int(item.get("added_value", 0))
	var origins: Array = item.get("origin_locations", [])
	if origins.is_empty():
		text += "\n原材料产地：无固定产地"
	else:
		var names: Array[String] = []
		for loc_id in origins:
			var loc: Dictionary = World.get_location(String(loc_id))
			names.append(String(loc.get("name", loc_id)))
		text += "\n原材料产地：%s" % "、".join(names)
	text += "\n\n%s" % FormatUtils.format_market_price_breakdown(World.get_market_price_breakdown(location_id, item_id))

	var info_label = Label.new()
	info_label.text = text
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info_label.add_theme_color_override("font_color", Color("c8b896"))
	info_label.add_theme_font_size_override("font_size", 12)
	info_row.add_child(info_label)

	add_child(_detail_overlay)


func _close_detail_overlay() -> void:
	if _detail_overlay != null:
		_detail_overlay.queue_free()
		_detail_overlay = null


func _classify_item(item: Dictionary, item_id: String) -> String:
	var item_type: String = String(item.get("type", ""))
	var item_name: String = String(item.get("name", ""))
	var is_raw: bool = item.get("raw_material", false) == true
	var rarity: String = String(item.get("rarity", ""))

	if rarity != "" and rarity != "普通" and rarity != "common":
		return TAB_SPECIAL
	if item_type == "food":
		return TAB_FOOD
	for keyword in ["粮", "米", "麦", "豆", "粟"]:
		if item_name.find(keyword) >= 0:
			return TAB_FOOD
	if item_type == "weapon" or item_type == "armor":
		return TAB_WEAPON_ARMOR
	for keyword in ["剑", "刀", "枪", "弓", "甲", "盾"]:
		if item_name.find(keyword) >= 0:
			return TAB_WEAPON_ARMOR
	if item_type == "mount" or item_type == "pet":
		return TAB_MOUNT_PET
	for keyword in ["马", "驴", "牛"]:
		if item_name.find(keyword) >= 0:
			return TAB_MOUNT_PET
	if is_raw or item_type == "material":
		return TAB_RAW_MATERIAL
	return TAB_OTHER


func _create_item_icon(item: Dictionary, item_id: String) -> TextureRect:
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
		else:
			var type_path = "res://assets/items/%s.png" % String(item.get("type", ""))
			if type_path != "" and ResourceLoader.exists(type_path):
				icon.texture = load(type_path)
	return icon


func _apply_btn_style(btn: Button) -> void:
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.208, 0.133, 0.086, 0.9)
	style.border_color = Color(0.463, 0.314, 0.169, 1)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 10.0
	style.content_margin_top = 6.0
	style.content_margin_right = 10.0
	style.content_margin_bottom = 6.0
	btn.add_theme_stylebox_override("normal", style)
	var hover = StyleBoxFlat.new()
	hover.bg_color = Color(0.286, 0.188, 0.114, 0.95)
	hover.border_color = Color(0.82, 0.604, 0.294, 1)
	hover.set_border_width_all(1)
	hover.set_corner_radius_all(4)
	hover.content_margin_left = 10.0
	hover.content_margin_top = 6.0
	hover.content_margin_right = 10.0
	hover.content_margin_bottom = 6.0
	btn.add_theme_stylebox_override("hover", hover)


func _clear(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()


func _play_ui_sound(action_name: String) -> void:
	if Engine.has_singleton("AudioManager") or has_node("/root/AudioManager"):
		AudioManager.play(action_name)
