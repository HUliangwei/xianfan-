extends UiPage
class_name AuctionPage

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")

@onready var title_label: Label = %TitleLabel
@onready var close_button: Button = %CloseButton
@onready var dim: ColorRect = %Dim
@onready var content_container: VBoxContainer = %ContentContainer

var _slot_state: Dictionary = {}
var _slot_overlay: PanelContainer = null
var _slot_timer: Timer = null
var _slot_rolling: bool = false


func _ready() -> void:
	page_id = &"auction"
	visible = false
	_apply_page_style()
	close_button.pressed.connect(func(): _play_ui_sound("ui_back"); close_requested.emit())


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	visible = true
	refresh()
	_play_ui_sound("ui_open_panel")


func on_hide() -> void:
	visible = false
	_remove_slot_overlay()
	_stop_slot_timer()


func refresh() -> void:
	if not is_node_ready():
		return
	title_label.text = "拍卖行"
	_clear(content_container)

	var location: Dictionary = World.get_current_location()
	var location_name: String = String(location.get("name", "当前地点"))

	var desc = Label.new()
	desc.text = "%s拍卖行 — 玩家与NPC挂售商品，挂售需要等待成交。" % location_name
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	desc.add_theme_font_size_override("font_size", 13)
	content_container.add_child(desc)

	# 两栏布局：拍卖列表 + 背包挂售
	var layout = HBoxContainer.new()
	layout.add_theme_constant_override("separation", 14)
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_container.add_child(layout)

	# 左侧：拍卖列表
	var auction_box = VBoxContainer.new()
	auction_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(auction_box)

	var auction_title = _make_section_header("正在拍卖")
	auction_box.add_child(auction_title)

	var listings: Array = World.get_auction_listings_for_location(String(location.get("id", "")))
	if listings.is_empty():
		var hint = Label.new()
		hint.text = "当前无拍品。"
		hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
		hint.add_theme_font_size_override("font_size", 13)
		auction_box.add_child(hint)
	else:
		for listing in listings:
			_add_listing_row(auction_box, listing)

	# 右侧：背包挂售
	var backpack_box = VBoxContainer.new()
	backpack_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(backpack_box)

	var sell_title = _make_section_header("挂售（背包中市场没有的商品）")
	backpack_box.add_child(sell_title)

	var inventory: Dictionary = World.get_inventory()
	var market_goods: Dictionary = location.get("market_goods", {})
	var has_sellable = false
	for item_id in inventory.keys():
		if int(inventory[item_id]) <= 0:
			continue
		if market_goods.has(item_id):
			continue
		has_sellable = true
		_add_sell_row(backpack_box, String(item_id), int(inventory[item_id]))

	if not has_sellable:
		var hint = Label.new()
		hint.text = "没有可挂售的商品。"
		hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
		hint.add_theme_font_size_override("font_size", 13)
		backpack_box.add_child(hint)


# ============================================================
# 拍卖列表行
# ============================================================

func _add_listing_row(parent: Control, listing: Dictionary) -> void:
	var item_id: String = String(listing.get("item_id", ""))
	var item: Dictionary = World.get_item(item_id)
	var listing_id: String = String(listing.get("id", ""))

	var row = PanelContainer.new()
	var row_style = StyleBoxFlat.new()
	row_style.bg_color = Color(0.13, 0.086, 0.059, 0.6)
	row_style.border_color = Color(0.463, 0.314, 0.169, 0.5)
	row_style.set_border_width_all(1)
	row_style.set_corner_radius_all(4)
	row_style.content_margin_left = 10.0
	row_style.content_margin_top = 6.0
	row_style.content_margin_right = 10.0
	row_style.content_margin_bottom = 6.0
	row.add_theme_stylebox_override("panel", row_style)
	parent.add_child(row)

	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	row.add_child(hbox)

	_add_item_icon(hbox, item, item_id)

	var label = Label.new()
	label.text = "%s｜卖家：%s｜数量：%d｜重量：%.1f｜单价：%d" % [
		String(item.get("name", item_id)),
		String(listing.get("seller_id", "")),
		int(listing.get("amount", 0)),
		float(item.get("weight", 0.0)),
		int(listing.get("price", 0))
	]
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color("c8b896"))
	label.add_theme_font_size_override("font_size", 13)
	hbox.add_child(label)

	var slider = HSlider.new()
	slider.min_value = 1
	slider.max_value = max(1, int(listing.get("amount", 0)))
	slider.value = 1
	slider.custom_minimum_size = Vector2(120, 0)
	slider.value_changed.connect(func(_v): _play_ui_sound("ui_slider_tick"))
	hbox.add_child(slider)

	var bid_btn = _make_button("竞拍定价")
	bid_btn.pressed.connect(func():
		_play_ui_sound("ui_click")
		_show_slot_game("buy", item_id, listing_id, slider)
	)
	hbox.add_child(bid_btn)

	var detail_btn = _make_button("详情")
	detail_btn.pressed.connect(func():
		_play_ui_sound("ui_click")
		action_requested.emit(&"item_detail", {"item_id": item_id})
	)
	hbox.add_child(detail_btn)


# ============================================================
# 挂售行
# ============================================================

func _add_sell_row(parent: Control, item_id: String, count: int) -> void:
	var item: Dictionary = World.get_item(item_id)
	var high_price: int = int(item.get("base_price", 1)) * 2

	var row = PanelContainer.new()
	var row_style = StyleBoxFlat.new()
	row_style.bg_color = Color(0.13, 0.086, 0.059, 0.6)
	row_style.border_color = Color(0.463, 0.314, 0.169, 0.5)
	row_style.set_border_width_all(1)
	row_style.set_corner_radius_all(4)
	row_style.content_margin_left = 10.0
	row_style.content_margin_top = 6.0
	row_style.content_margin_right = 10.0
	row_style.content_margin_bottom = 6.0
	row.add_theme_stylebox_override("panel", row_style)
	parent.add_child(row)

	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	row.add_child(hbox)

	_add_item_icon(hbox, item, item_id)

	var label = Label.new()
	label.text = "%s｜数量：%d｜重量：%.1f｜建议价：%d" % [
		String(item.get("name", item_id)),
		count,
		float(item.get("weight", 0.0)),
		high_price
	]
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color("c8b896"))
	label.add_theme_font_size_override("font_size", 13)
	hbox.add_child(label)

	var slider = HSlider.new()
	slider.min_value = 0
	slider.max_value = max(1, count)
	slider.value = 1
	slider.custom_minimum_size = Vector2(120, 0)
	slider.value_changed.connect(func(_v): _play_ui_sound("ui_slider_tick"))
	hbox.add_child(slider)

	var sell_btn = _make_button("挂售定价")
	sell_btn.pressed.connect(func():
		_play_ui_sound("ui_click")
		_show_slot_game("sell", item_id, "", slider)
	)
	hbox.add_child(sell_btn)

	var detail_btn = _make_button("详情")
	detail_btn.pressed.connect(func():
		_play_ui_sound("ui_click")
		action_requested.emit(&"item_detail", {"item_id": item_id})
	)
	hbox.add_child(detail_btn)


# ============================================================
# 老虎机小游戏
# ============================================================

func _show_slot_game(mode_name: String, item_id: String, listing_id: String, slider: HSlider) -> void:
	var amount: int = max(1, int(slider.value))
	var item: Dictionary = World.get_item(item_id)
	var base_price: int = World.get_item_base_price(item_id)
	var player: Dictionary = World.get_npc("player_001")
	var wisdom: int = FormatUtils.stat_value(player.get("stats", {}), "wisdom")
	var speed_text: String = "慢" if wisdom >= 70 else ("中" if wisdom >= 45 else "快")

	# 使用费用：商品默认单价的10%
	var fee: int = max(1, int(round(float(base_price) * 0.1)))
	var player_money: int = int(World.state.personal_money.get("player", 0))
	if player_money < fee:
		action_requested.emit(&"notice", {"text": "资金不足！使用老虎机需要%d金币。" % fee})
		return
	World.state.personal_money["player"] = player_money - fee

	_slot_state = {
		"mode": mode_name,
		"item_id": item_id,
		"listing_id": listing_id,
		"amount": amount,
		"base_price": base_price,
		"wisdom": wisdom,
		"speed_text": speed_text,
		"symbols": ["玉", "鼎", "马", "剑", "谷"],
		"rolls": ["滚动", "滚动", "滚动"],
		"paused": 0
	}

	_show_slot_intro(item, amount, wisdom, speed_text)


func _show_slot_intro(item: Dictionary, amount: int, wisdom: int, speed_text: String) -> void:
	_remove_slot_overlay()
	_create_slot_overlay()

	var vbox: VBoxContainer = _slot_overlay.get_child(0) as VBoxContainer

	var title = Label.new()
	title.text = "拍卖小游戏｜开始"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	vbox.add_child(title)

	var info = Label.new()
	var fee: int = max(1, int(round(float(_slot_state.get("base_price", 1)) * 0.1)))
	info.text = "物品：%s｜数量：%d\n智力：%d｜图标滚动速度：%s\n使用费：%d金币（已扣除）\n\n玩法：开始后从第一列到第三列轮流滚动，\n点击「暂停第N列」锁定图标。\n三个图标相同：高价卖、低价买；\n没有相同：低价卖、高价买。" % [
		String(item.get("name", "")),
		amount, wisdom, speed_text, fee
	]
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_theme_color_override("font_color", Color("c8b896"))
	info.add_theme_font_size_override("font_size", 14)
	vbox.add_child(info)

	var btn_row = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_row)

	var start_btn = _make_button("开始老虎机")
	start_btn.pressed.connect(_start_slot_game)
	btn_row.add_child(start_btn)

	var back_btn = _make_button("返回拍卖行")
	back_btn.pressed.connect(func():
		_play_ui_sound("ui_back")
		_remove_slot_overlay()
		refresh()
	)
	btn_row.add_child(back_btn)


func _start_slot_game() -> void:
	_slot_state["paused"] = 0
	_slot_state["rolls"] = ["滚动", "滚动", "滚动"]
	_slot_rolling = true
	# 根据智力决定滚动速度
	var wisdom: int = int(_slot_state.get("wisdom", 50))
	var interval: float = 0.15 if wisdom >= 70 else (0.1 if wisdom >= 45 else 0.06)
	_slot_timer = Timer.new()
	_slot_timer.wait_time = interval
	_slot_timer.autostart = true
	add_child(_slot_timer)
	_slot_timer.timeout.connect(_slot_tick)
	_render_slot_game()


func _slot_tick() -> void:
	if not _slot_rolling:
		return
	var symbols: Array = _slot_state.get("symbols", ["玉", "鼎", "马", "剑", "谷"])
	var paused: int = int(_slot_state.get("paused", 0))
	var rolls: Array = _slot_state.get("rolls", [])
	for i in range(3):
		if i >= paused:
			rolls[i] = symbols[randi() % symbols.size()]
	_slot_state["rolls"] = rolls
	_update_slot_display()


func _update_slot_display() -> void:
	if _slot_overlay == null:
		return
	var vbox: VBoxContainer = _slot_overlay.get_child(0) as VBoxContainer
	# 找到符号行（第2个子节点）
	if vbox.get_child_count() < 2:
		return
	var symbols_row: HBoxContainer = vbox.get_child(1) as HBoxContainer
	var rolls: Array = _slot_state.get("rolls", ["滚动", "滚动", "滚动"])
	for i in range(min(3, symbols_row.get_child_count())):
		var panel: PanelContainer = symbols_row.get_child(i) as PanelContainer
		if panel.get_child_count() > 0:
			var label: Label = panel.get_child(0) as Label
			label.text = String(rolls[i])


func _stop_slot_timer() -> void:
	_slot_rolling = false
	if _slot_timer != null:
		_slot_timer.timeout.disconnect(_slot_tick)
		_slot_timer.queue_free()
		_slot_timer = null


func _render_slot_game() -> void:
	_remove_slot_overlay()
	_create_slot_overlay()

	var vbox: VBoxContainer = _slot_overlay.get_child(0) as VBoxContainer
	var rolls: Array = _slot_state.get("rolls", ["滚动", "滚动", "滚动"])
	var paused: int = int(_slot_state.get("paused", 0))

	var title = Label.new()
	title.text = "拍卖小游戏｜老虎机"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	vbox.add_child(title)

	# 三列图标显示
	var symbols_row = HBoxContainer.new()
	symbols_row.add_theme_constant_override("separation", 20)
	symbols_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(symbols_row)

	for i in range(3):
		var sym_panel = PanelContainer.new()
		var sym_style = StyleBoxFlat.new()
		sym_style.bg_color = Color(0.18, 0.12, 0.08, 0.9)
		sym_style.border_color = Color(0.608, 0.427, 0.208, 0.8)
		sym_style.set_border_width_all(2)
		sym_style.set_corner_radius_all(6)
		sym_style.content_margin_left = 20.0
		sym_style.content_margin_top = 12.0
		sym_style.content_margin_right = 20.0
		sym_style.content_margin_bottom = 12.0
		sym_panel.add_theme_stylebox_override("panel", sym_style)
		sym_panel.custom_minimum_size = Vector2(80, 60)
		symbols_row.add_child(sym_panel)

		var sym_label = Label.new()
		sym_label.text = String(rolls[i])
		sym_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sym_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		sym_label.add_theme_font_size_override("font_size", 24)
		sym_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		sym_panel.add_child(sym_label)

	var info = Label.new()
	info.text = "智力：%d｜滚动速度：%s\n依次暂停每一列，全部暂停后结算。" % [
		int(_slot_state.get("wisdom", 0)),
		String(_slot_state.get("speed_text", ""))
	]
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_theme_color_override("font_color", Color("c8b896"))
	info.add_theme_font_size_override("font_size", 14)
	vbox.add_child(info)

	var btn_row = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_row)

	if paused < 3:
		var pause_btn = _make_button("暂停第%d列" % (paused + 1))
		pause_btn.pressed.connect(_pause_slot_column)
		btn_row.add_child(pause_btn)

	var back_btn = _make_button("返回拍卖行")
	back_btn.pressed.connect(func():
		_play_ui_sound("ui_back")
		_remove_slot_overlay()
		refresh()
	)
	btn_row.add_child(back_btn)


func _pause_slot_column() -> void:
	var symbols: Array = _slot_state.get("symbols", ["玉", "鼎", "马", "剑", "谷"])
	var rolls: Array = _slot_state.get("rolls", ["滚动", "滚动", "滚动"])
	var paused: int = int(_slot_state.get("paused", 0))
	var wisdom: int = int(_slot_state.get("wisdom", 0))

	var chosen: String = symbols[randi() % symbols.size()]
	# 智力影响：已暂停的列有概率匹配
	if paused > 0 and randi() % 100 < clampi(wisdom / 2, 12, 48):
		chosen = String(rolls[paused - 1])
	rolls[paused] = chosen
	_slot_state["rolls"] = rolls
	_slot_state["paused"] = paused + 1
	_play_ui_sound("ui_confirm_trade")

	# 如果全部暂停，停止滚动
	if int(_slot_state["paused"]) >= 3:
		_stop_slot_timer()
		_finish_slot_game()
	else:
		_render_slot_game()


func _finish_slot_game() -> void:
	var rolls: Array = _slot_state.get("rolls", ["", "", ""])
	var multiplier: float = 1.5
	var result_text: String = "没有相同图标：低价卖、高价买"

	if rolls[0] == rolls[1] and rolls[1] == rolls[2]:
		multiplier = 4.0
		result_text = "三个图标相同：高价卖、低价买"
	elif rolls[0] == rolls[1] or rolls[1] == rolls[2] or rolls[0] == rolls[2]:
		multiplier = 2.5
		result_text = "两个图标相同：中等优势价格"

	var base_price: int = int(_slot_state.get("base_price", 1))
	var price: int = max(1, int(round(float(base_price) * multiplier)))
	var mode: String = String(_slot_state.get("mode", ""))

	if mode == "buy":
		var listing: Dictionary = World.state.auction_listings.get(String(_slot_state.get("listing_id", "")), {})
		var listing_price: int = int(listing.get("price", price))
		if rolls[0] == rolls[1] and rolls[1] == rolls[2]:
			price = max(1, int(round(float(listing_price) * 0.55)))
		elif rolls[0] == rolls[1] or rolls[1] == rolls[2] or rolls[0] == rolls[2]:
			price = max(1, int(round(float(listing_price) * 0.8)))
		else:
			price = max(1, int(round(float(listing_price) * 1.25)))

	# 显示结算
	_remove_slot_overlay()
	_create_slot_overlay()

	var vbox: VBoxContainer = _slot_overlay.get_child(0) as VBoxContainer

	var title = Label.new()
	title.text = "拍卖小游戏｜结算"
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	vbox.add_child(title)

	# 图标结果
	var symbols_row = HBoxContainer.new()
	symbols_row.add_theme_constant_override("separation", 20)
	symbols_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(symbols_row)
	for i in range(3):
		var sym_panel = PanelContainer.new()
		var sym_style = StyleBoxFlat.new()
		sym_style.bg_color = Color(0.18, 0.12, 0.08, 0.9)
		sym_style.border_color = Color(0.82, 0.604, 0.294, 1)
		sym_style.set_border_width_all(2)
		sym_style.set_corner_radius_all(6)
		sym_style.content_margin_left = 20.0
		sym_style.content_margin_top = 12.0
		sym_style.content_margin_right = 20.0
		sym_style.content_margin_bottom = 12.0
		sym_panel.add_theme_stylebox_override("panel", sym_style)
		sym_panel.custom_minimum_size = Vector2(80, 60)
		symbols_row.add_child(sym_panel)
		var sym_label = Label.new()
		sym_label.text = String(rolls[i])
		sym_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sym_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		sym_label.add_theme_font_size_override("font_size", 24)
		sym_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		sym_panel.add_child(sym_label)

	var info = Label.new()
	info.text = "结果：%s\n%s单价：%d｜数量：%d" % [
		result_text,
		"竞拍成交" if mode == "buy" else "挂售",
		price, int(_slot_state.get("amount", 1))
	]
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_theme_color_override("font_color", Color("c8b896"))
	info.add_theme_font_size_override("font_size", 14)
	vbox.add_child(info)

	var btn_row = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_row)

	if mode == "buy":
		var confirm_btn = _make_button("按此价竞拍")
		var lid: String = String(_slot_state.get("listing_id", ""))
		var amt: int = int(_slot_state.get("amount", 1))
		confirm_btn.pressed.connect(func():
			_play_ui_sound("ui_confirm_trade")
			World.buy_auction_listing_with_price(lid, amt, price)
			_remove_slot_overlay()
			refresh()
		)
		btn_row.add_child(confirm_btn)
	else:
		var confirm_btn = _make_button("按此价挂售")
		var iid: String = String(_slot_state.get("item_id", ""))
		var amt: int = int(_slot_state.get("amount", 1))
		confirm_btn.pressed.connect(func():
			_play_ui_sound("ui_confirm_trade")
			World.auction_sell_item(iid, amt, price)
			_remove_slot_overlay()
			refresh()
		)
		btn_row.add_child(confirm_btn)

	var back_btn = _make_button("返回拍卖行")
	back_btn.pressed.connect(func():
		_play_ui_sound("ui_back")
		_remove_slot_overlay()
		refresh()
	)
	btn_row.add_child(back_btn)


func _create_slot_overlay() -> void:
	_remove_slot_overlay()
	var overlay_dim = ColorRect.new()
	overlay_dim.color = Color(0, 0, 0, 0.6)
	overlay_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay_dim)

	_slot_overlay = PanelContainer.new()
	_slot_overlay.set_anchors_preset(Control.PRESET_CENTER)
	_slot_overlay.offset_left = -280
	_slot_overlay.offset_top = -220
	_slot_overlay.offset_right = 280
	_slot_overlay.offset_bottom = 220
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.086, 0.059, 0.98)
	style.border_color = Color(0.608, 0.427, 0.208, 1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 20.0
	style.content_margin_top = 16.0
	style.content_margin_right = 20.0
	style.content_margin_bottom = 16.0
	_slot_overlay.add_theme_stylebox_override("panel", style)
	add_child(_slot_overlay)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	_slot_overlay.add_child(vbox)


func _remove_slot_overlay() -> void:
	if _slot_overlay != null:
		if _slot_overlay.get_parent() != null:
			for child in _slot_overlay.get_parent().get_children():
				if child is ColorRect and child != dim:
					child.queue_free()
		_slot_overlay.queue_free()
		_slot_overlay = null


# ============================================================
# 共用组件
# ============================================================

func _make_section_header(text: String) -> Label:
	var label = Label.new()
	label.text = "── %s ──" % text
	label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	label.add_theme_font_size_override("font_size", 15)
	return label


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


func _apply_page_style() -> void:
	if title_label != null:
		title_label.add_theme_font_size_override("font_size", 28)
		title_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	if close_button != null:
		close_button.add_theme_font_size_override("font_size", 14)


func _make_button(text: String) -> Button:
	var btn = Button.new()
	btn.text = text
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
	return btn


func _clear(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()


func _play_ui_sound(action_name: String) -> void:
	if Engine.has_singleton("AudioManager") or has_node("/root/AudioManager"):
		AudioManager.play(action_name)
