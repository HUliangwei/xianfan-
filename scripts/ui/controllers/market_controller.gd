extends RefCounted
class_name MarketController

## 市场交易控制器 - 从 main_screen.gd 提取的市场相关业务逻辑
## 所有函数接受 screen 参数（main_screen 实例），通过 screen 访问 UI 节点和方法。

## 标签页分类常量
const TAB_FOOD = "粮食"
const TAB_WEAPON_ARMOR = "防具与武器"
const TAB_MOUNT_PET = "坐骑与宠物"
const TAB_RAW_MATERIAL = "原材料"
const TAB_OTHER = "其他商品"
const TAB_SPECIAL = "特殊商品"
const TAB_ALL = "全部"

## 所有标签页列表（顺序决定显示顺序）
const TAB_LIST = [TAB_ALL, TAB_FOOD, TAB_WEAPON_ARMOR, TAB_MOUNT_PET, TAB_RAW_MATERIAL, TAB_OTHER, TAB_SPECIAL]


## 判断商品所属分类标签页
static func _classify_item(item: Dictionary, item_id: String) -> String:
	var item_type = String(item.get("type", ""))
	var item_name = String(item.get("name", ""))
	var is_raw_material = item.get("raw_material", false) == true
	var rarity = String(item.get("rarity", ""))

	# 特殊商品：稀有度高于普通的商品
	if rarity != "" and rarity != "普通" and rarity != "common":
		return TAB_SPECIAL

	# 粮食
	if item_type == "food":
		return TAB_FOOD
	for keyword in ["粮", "米", "麦", "豆", "粟"]:
		if item_name.find(keyword) >= 0:
			return TAB_FOOD

	# 防具与武器
	if item_type == "weapon" or item_type == "armor":
		return TAB_WEAPON_ARMOR
	for keyword in ["剑", "刀", "枪", "弓", "甲", "盾"]:
		if item_name.find(keyword) >= 0:
			return TAB_WEAPON_ARMOR

	# 坐骑与宠物
	if item_type == "mount" or item_type == "pet":
		return TAB_MOUNT_PET
	for keyword in ["马", "驴", "牛"]:
		if item_name.find(keyword) >= 0:
			return TAB_MOUNT_PET

	# 原材料
	if is_raw_material or item_type == "material":
		return TAB_RAW_MATERIAL

	# 其他商品
	return TAB_OTHER


## 获取商品图标纹理
static func _get_item_texture(item: Dictionary, item_id: String) -> Texture2D:
	# 优先检查 item 的 image 字段
	var image_path = String(item.get("image", ""))
	if image_path != "" and ResourceLoader.exists(image_path):
		var tex = load(image_path)
		if tex != null:
			return tex

	# 检查 res://assets/items/{item_id}.png
	var id_path = "res://assets/items/%s.png" % item_id
	if ResourceLoader.exists(id_path):
		var tex = load(id_path)
		if tex != null:
			return tex

	# 检查 res://assets/items/{item_type}.png
	var item_type = String(item.get("type", ""))
	if item_type != "":
		var type_path = "res://assets/items/%s.png" % item_type
		if ResourceLoader.exists(type_path):
			var tex = load(type_path)
			if tex != null:
				return tex

	return null


## 创建可点击的商品图标
static func _add_clickable_item_icon(parent: Control, item: Dictionary, item_id: String, screen) -> TextureRect:
	var icon = TextureRect.new()
	var tex = _get_item_texture(item, item_id)
	if tex != null:
		icon.texture = tex
	icon.custom_minimum_size = Vector2(32, 32)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_SCALE

	# 使图标可交互
	var button = Button.new()
	button.custom_minimum_size = Vector2(36, 36)
	button.flat = true
	# 将 TextureRect 作为按钮的子节点来居中显示
	icon.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	button.add_child(icon)
	parent.add_child(button)

	# 添加点击事件
	button.pressed.connect(MarketController.show_item_detail.bind(screen, item_id))

	return icon


static func show_market_screen(screen):
	screen._show_modal("市场")
	screen._set_modal_restore(MarketController.show_market_screen.bind(screen))
	screen.market_state.pending_buy.clear()
	screen.market_state.pending_sell.clear()

	# 收集所有商品ID
	var location = World.get_current_location()
	var goods = location.get("market_goods", {})
	var all_item_ids = []
	for item_id in goods.keys():
		if not all_item_ids.has(String(item_id)):
			all_item_ids.append(String(item_id))
	for item_id in World.get_inventory().keys():
		if not all_item_ids.has(String(item_id)):
			all_item_ids.append(String(item_id))

	# 顶部操作按钮行
	var action_row = HBoxContainer.new()
	action_row.alignment = BoxContainer.ALIGNMENT_END
	action_row.add_theme_constant_override("separation", 6)
	screen.modal_body.add_child(action_row)
	screen._add_button(action_row, "成交", MarketController.confirm_market_plan.bind(screen))

	# 标签页按钮行
	var tab_row = HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 4)
	screen.modal_body.add_child(tab_row)

	# 存储标签页按钮和商品列表容器，供切换时使用
	var market_box = VBoxContainer.new()
	market_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	screen.modal_body.add_child(market_box)

	# 市场标题和状态标签
	var market_title = Label.new()
	market_title.text = "%s市场" % String(location.get("name", "当前地点"))
	market_box.add_child(market_title)
	screen.market_status_label = Label.new()
	market_box.add_child(screen.market_status_label)

	# 用于存放商品行的容器（标签页切换时清空并重新填充）
	var items_container = VBoxContainer.new()
	items_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	market_box.add_child(items_container)

	# 创建标签页切换闭包
	var _switch_tab = func(tab_name: String):
		# 更新标签页按钮样式
		for btn in tab_row.get_children():
			if btn is Button:
				if String(btn.text) == tab_name:
					btn.modulate = Color(1.0, 0.92, 0.55, 1.0)
				else:
					btn.modulate = Color(1.0, 1.0, 1.0, 1.0)
		# 清空商品列表
		screen._clear_children(items_container)
		# 按分类过滤并重新添加商品行
		for item_id in all_item_ids:
			if tab_name == TAB_ALL:
				add_unified_market_row(screen, items_container, String(item_id), round(goods.get(item_id, 0)), round(World.get_inventory().get(item_id, 0)))
			else:
				var item = World.get_item(String(item_id))
				var category = _classify_item(item, String(item_id))
				if category == tab_name:
					add_unified_market_row(screen, items_container, String(item_id), round(goods.get(item_id, 0)), round(World.get_inventory().get(item_id, 0)))
		refresh_market_plan_status(screen)

	# 创建标签页按钮
	for tab_name in TAB_LIST:
		var btn = screen._add_button(tab_row, tab_name, _switch_tab.bind(tab_name))

	# 默认显示"全部"标签页
	_switch_tab.call(TAB_ALL)


static func add_unified_market_row(screen, parent, item_id, market_count, backpack_count):
	var item = World.get_item(item_id)
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	parent.add_child(row)

	# 添加可点击的商品图标
	_add_clickable_item_icon(row, item, item_id, screen)

	var label = Label.new()
	label.text = "%s｜市场%d｜背包%d｜当前单价%d" % [String(item.get("name", item_id)), market_count, backpack_count, World.get_market_price(String(World.get_current_location().get("id", "")), item_id)]
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	var slider = HSlider.new()
	slider.min_value = 0
	slider.max_value = max(1, market_count + backpack_count)
	slider.step = 1
	slider.value = backpack_count
	slider.custom_minimum_size = Vector2(220, 0)
	row.add_child(slider)
	var preview = Label.new()
	preview.custom_minimum_size = Vector2(300, 0)
	row.add_child(preview)
	slider.value_changed.connect(MarketController.update_unified_market_preview.bind(screen, item_id, market_count, backpack_count, label, preview))
	slider.value_changed.connect(screen._play_slider_tick)
	update_unified_market_preview(slider.value, screen, item_id, market_count, backpack_count, label, preview)
	screen._add_button(row, "详情", MarketController.show_item_detail.bind(screen, item_id))


static func update_unified_market_preview(value, screen, item_id, market_count, backpack_count, label, preview):
	var item = World.get_item(item_id)
	var final_count = round(value)
	var delta = final_count - round(backpack_count)
	label.text = "%s｜市场%d｜背包%d｜当前单价%d" % [String(item.get("name", item_id)), round(market_count) - delta, final_count, World.get_market_price(String(World.get_current_location().get("id", "")), item_id)]
	if delta > 0:
		screen.market_state.pending_buy[item_id] = delta
		screen.market_state.pending_sell.erase(item_id)
		var result = World.preview_market_transaction(item_id, delta, true)
		preview.text = "买入数量%d｜总价%d｜下一件价%d" % [round(result.get("count", 0)), round(result.get("money", 0)), round(result.get("next_price", 0))]
	elif delta < 0:
		screen.market_state.pending_sell[item_id] = -delta
		screen.market_state.pending_buy.erase(item_id)
		var result = World.preview_market_transaction(item_id, -delta, false)
		preview.text = "卖出数量%d｜总价%d｜下一件价%d" % [round(result.get("count", 0)), round(result.get("money", 0)), round(result.get("next_price", 0))]
	else:
		screen.market_state.pending_buy.erase(item_id)
		screen.market_state.pending_sell.erase(item_id)
		preview.text = "不交易"
	refresh_market_plan_status(screen)


static func add_trade_row(screen, parent, item_id, count, price, is_market):
	var item = World.get_item(item_id)
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	parent.add_child(row)
	screen._add_item_icon(row, item)
	var label = Label.new()
	label.text = "%s｜数量 %d｜单重 %.1f｜单价 %d" % [String(item.get("name", item_id)), count, float(item.get("weight", 0.0)), price]
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	var slider = HSlider.new()
	slider.min_value = 1
	slider.max_value = max(1, count)
	slider.value = 1
	slider.custom_minimum_size = Vector2(120, 0)
	row.add_child(slider)
	var preview = Label.new()
	preview.custom_minimum_size = Vector2(260, 0)
	row.add_child(preview)
	slider.value_changed.connect(MarketController.update_trade_preview.bind(screen, item_id, slider, is_market, preview))
	slider.value_changed.connect(screen._play_slider_tick)
	update_trade_preview(slider.value, screen, item_id, slider, is_market, preview)
	if is_market:
		screen._add_button(row, "计划买入", MarketController.trade_buy.bind(screen, item_id, slider))
	else:
		screen._add_button(row, "计划卖出", MarketController.trade_sell.bind(screen, item_id, slider))
	screen._add_button(row, "详情", MarketController.show_item_detail.bind(screen, item_id))


static func update_trade_preview(value, screen, item_id, slider, is_market, preview):
	var result = World.preview_market_transaction(item_id, round(slider.value), is_market)
	preview.text = "数量 %d｜总价 %d｜下一件价 %d" % [round(result.get("count", 0)), round(result.get("money", 0)), round(result.get("next_price", 0))]
	if String(screen.modal_title.text) == "市场":
		if is_market:
			if round(slider.value) <= 0:
				screen.market_state.pending_buy.erase(item_id)
			else:
				screen.market_state.pending_buy[item_id] = round(slider.value)
		else:
			if round(slider.value) <= 0:
				screen.market_state.pending_sell.erase(item_id)
			else:
				screen.market_state.pending_sell[item_id] = round(slider.value)
		refresh_market_plan_status(screen)


static func trade_buy(screen, item_id, slider):
	var count = round(slider.value)
	if count <= 0:
		screen.market_state.pending_buy.erase(item_id)
	else:
		screen.market_state.pending_buy[item_id] = count
	refresh_market_plan_status(screen)


static func trade_sell(screen, item_id, slider):
	var count = round(slider.value)
	if count <= 0:
		screen.market_state.pending_sell.erase(item_id)
	else:
		screen.market_state.pending_sell[item_id] = count
	refresh_market_plan_status(screen)


static func refresh_market_plan_status(screen):
	if screen.market_status_label == null:
		return
	var market_gold = round(World.get_current_location().get("market_gold", 0))
	var player_money = World.get_market_player_total_money()
	var carried = World.get_player_carried_money()
	var home_money = World.get_local_home_money()
	var buy_total = 0
	var sell_total = 0
	for item_id in screen.market_state.pending_buy.keys():
		var result = World.preview_market_transaction(String(item_id), round(screen.market_state.pending_buy[item_id]), true)
		buy_total += round(result.get("money", 0))
	for item_id in screen.market_state.pending_sell.keys():
		var result = World.preview_market_transaction(String(item_id), round(screen.market_state.pending_sell[item_id]), false)
		sell_total += round(result.get("money", 0))
	var home_after = max(0, home_money - buy_total)
	var carried_after = carried - max(0, buy_total - home_money) + sell_total
	screen.market_status_label.text = "市场金库：%d → %d｜背包金币：%d → %d｜住宅金库：%d → %d｜可用金币：%d → %d｜计划买入 %s｜计划卖出 %s" % [market_gold, market_gold + buy_total - sell_total, carried, carried_after, home_money, home_after, player_money, player_money - buy_total + sell_total, FormatUtils.format_goods_dict(screen.market_state.pending_buy), FormatUtils.format_goods_dict(screen.market_state.pending_sell)]


static func confirm_market_plan(screen):
	if commit_market_plan(screen):
		show_market_screen(screen)


static func commit_market_plan(screen):
	var player_money = World.get_market_player_total_money()
	var sell_total = 0
	for item_id in screen.market_state.pending_sell.keys():
		var result = World.preview_market_transaction(String(item_id), round(screen.market_state.pending_sell[item_id]), false)
		sell_total += round(result.get("money", 0))
	var buy_total = 0
	for item_id in screen.market_state.pending_buy.keys():
		var result = World.preview_market_transaction(String(item_id), round(screen.market_state.pending_buy[item_id]), true)
		buy_total += round(result.get("money", 0))
	if buy_total > player_money + sell_total:
		screen._play_ui_sound("ui_error")
		screen._show_notice("金币不足，无法完成计划买入。")
		return false
	for item_id in screen.market_state.pending_sell.keys():
		World.sell_item(String(item_id), round(screen.market_state.pending_sell[item_id]))
	for item_id in screen.market_state.pending_buy.keys():
		World.buy_item(String(item_id), round(screen.market_state.pending_buy[item_id]))
	screen.market_state.pending_buy.clear()
	screen.market_state.pending_sell.clear()
	screen._play_ui_sound("ui_confirm_trade")
	return true


static func show_item_detail(screen, item_id):
	var item = World.get_item(item_id)
	screen._show_modal("商品｜%s" % String(item.get("name", item_id)))
	screen._set_modal_restore(MarketController.show_item_detail.bind(screen, item_id))
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	screen.modal_body.add_child(row)
	screen._add_item_icon(row, item)
	var text = "类型：%s\n重量：%.1f\n默认单价：%d\n说明：%s\n" % [String(item.get("type", "")), float(item.get("weight", 0.0)), World.get_item_base_price(item_id), String(item.get("description", ""))]
	var item_type = String(item.get("type", ""))
	if item_type == "pet" or item_type == "mount":
		text += "可骑乘：%s\n" % ("是" if bool(item.get("is_rideable", false)) else "否")
	var ingredients = item.get("ingredients", {})
	if ingredients.is_empty():
		text += "原料：无\n"
	else:
		text += "原料：%s\n" % FormatUtils.format_goods_dict(ingredients)
		text += "默认价公式：产品默认价 = 原材料默认价之和 = %d\n" % World.get_item_base_price(item_id)
	text += "默认单户需求：%.3f｜默认市场需求：%d\n" % [float(item.get("household_demand", 0.0)), round(item.get("market_demand", 0))]
	if round(item.get("added_value", 0)) > 0:
		text += "原工艺增值记录：%d（旧数据备注；当前默认价按原材料合计）。\n" % round(item.get("added_value", 0))
	var origins = item.get("origin_locations", [])
	if origins.is_empty():
		text += "原材料产地：无固定产地\n"
	else:
		var names = []
		for loc_id in origins:
			var loc = World.get_location(String(loc_id))
			names.append(String(loc.get("name", loc_id)))
		text += "原材料产地：%s\n" % "、".join(names)
	text += "\n%s" % FormatUtils.format_market_price_breakdown(World.get_market_price_breakdown(String(World.get_current_location().get("id", "")), item_id))
	screen._add_label(text)
	screen._add_button(screen.modal_body, "关闭", screen._hide_modal)
