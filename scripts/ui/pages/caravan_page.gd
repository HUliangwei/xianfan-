extends UiPage
class_name CaravanPage

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")

@onready var title_label: Label = %TitleLabel
@onready var close_button: Button = %CloseButton
@onready var dim: ColorRect = %Dim
@onready var content_container: VBoxContainer = %ContentContainer

var _detail_overlay: PanelContainer = null


func _ready() -> void:
	page_id = &"caravan"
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
	_remove_detail_overlay()


func refresh() -> void:
	if not is_node_ready():
		return
	title_label.text = "商队"
	_clear(content_container)
	_render_caravan_list()


# ============================================================
# 商队列表
# ============================================================

func _render_caravan_list() -> void:
	var caravans: Dictionary = World.get_caravans()
	if caravans.is_empty():
		_add_desc_label("当前无商队记录。")
		return

	# 表头
	var header = Label.new()
	header.text = "名称｜类型｜所属｜出发地｜目的地｜商品计划｜护卫｜状态"
	header.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	header.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	header.add_theme_font_size_override("font_size", 14)
	content_container.add_child(header)

	for caravan_id in caravans.keys():
		var caravan: Dictionary = caravans[caravan_id]
		_add_caravan_row(String(caravan_id), caravan)


func _add_caravan_row(caravan_id: String, caravan: Dictionary) -> void:
	var c_type: String = String(caravan.get("caravan_type", "family"))
	var owner_id: String = String(caravan.get("owner_id", ""))
	var rp: Dictionary = caravan.get("route_plan", {})
	var tp: Dictionary = caravan.get("trade_plan", {})
	var gp: Dictionary = caravan.get("guard_plan", {})
	var from_id: String = String(rp.get("origin_location_id", String(caravan.get("from_location_id", ""))))
	var to_id: String = String(rp.get("destination_location_id", String(caravan.get("to_location_id", ""))))
	var goods: Array = tp.get("goods", [])
	var soldiers: Dictionary = gp.get("soldiers", {})
	var total_guard: int = 0
	for stype in soldiers:
		total_guard = total_guard + int(soldiers[stype])
	var c_mode: String = String(caravan.get("mode", "travel"))
	var auto_del: bool = bool(caravan.get("auto_delegate", false))

	var from_loc: Dictionary = World.get_location(from_id)
	var to_loc: Dictionary = World.get_location(to_id)

	# 获取所有者名称
	var owner_name: String = ""
	if c_type == "kingdom":
		var kingdom: Dictionary = World.get_kingdom(owner_id)
		owner_name = String(kingdom.get("name", owner_id))
	else:
		var family: Dictionary = World.get_family(owner_id)
		owner_name = String(family.get("name", owner_id))

	var type_text: String = "官商" if c_type == "kingdom" else "私商"
	var mode_text: String = "行商" if c_mode == "travel" else "待命"

	# 商品计划摘要
	var goods_parts: Array = []
	for g in goods:
		if g is Dictionary:
			var item_id: String = String(g.get("item_id", ""))
			var action: String = String(g.get("action", ""))
			if item_id != "":
				var item: Dictionary = World.get_item(item_id)
				var i_name: String = String(item.get("name", item_id))
				var act_text: String = "售" if action == "sell_at_destination" else "购"
				goods_parts.append("%s(%s)" % [i_name, act_text])
	var goods_text: String = ""
	for i in range(goods_parts.size()):
		if i > 0:
			goods_text += " "
		goods_text += String(goods_parts[i])
	if goods_text == "":
		goods_text = "无"

	var row = _make_row_panel()
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	row.add_child(hbox)

	var label = Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.text = "%s｜%s｜%s｜%s→%s｜%s｜护卫%d｜%s%s" % [
		String(caravan.get("name", caravan_id)),
		type_text,
		owner_name,
		String(from_loc.get("name", from_id)),
		String(to_loc.get("name", to_id)),
		goods_text,
		total_guard,
		mode_text,
		" [自动]" if auto_del else ""
	]
	label.add_theme_color_override("font_color", Color("c8b896"))
	label.add_theme_font_size_override("font_size", 13)
	hbox.add_child(label)

	var view_btn = _make_button("查看")
	view_btn.pressed.connect(func():
		_play_ui_sound("ui_click")
		_show_caravan_detail(caravan_id)
	)
	hbox.add_child(view_btn)

	var locate_btn = _make_button("定位")
	locate_btn.pressed.connect(func():
		_play_ui_sound("ui_click")
		_locate_caravan(caravan_id)
	)
	hbox.add_child(locate_btn)

	content_container.add_child(row)


# ============================================================
# 商队详情弹窗
# ============================================================

func _show_caravan_detail(caravan_id: String) -> void:
	var caravan: Dictionary = World.get_caravans().get(caravan_id, {})
	if caravan.is_empty():
		return

	_remove_detail_overlay()
	_create_detail_overlay()

	var vbox: VBoxContainer = _detail_overlay.get_child(0) as VBoxContainer

	var c_type: String = String(caravan.get("caravan_type", "family"))
	var owner_id: String = String(caravan.get("owner_id", ""))
	var rp: Dictionary = caravan.get("route_plan", {})
	var tp: Dictionary = caravan.get("trade_plan", {})
	var fp: Dictionary = caravan.get("fund_plan", {})
	var gp: Dictionary = caravan.get("guard_plan", {})
	var from_id: String = String(rp.get("origin_location_id", String(caravan.get("from_location_id", ""))))
	var to_id: String = String(rp.get("destination_location_id", String(caravan.get("to_location_id", ""))))
	var goods: Array = tp.get("goods", [])
	var soldiers: Dictionary = gp.get("soldiers", {})
	var total_guard: int = 0
	for stype in soldiers:
		total_guard = total_guard + int(soldiers[stype])
	var c_mode: String = String(caravan.get("mode", "travel"))

	var from_loc: Dictionary = World.get_location(from_id)
	var to_loc: Dictionary = World.get_location(to_id)

	var owner_name: String = ""
	if c_type == "kingdom":
		var kingdom: Dictionary = World.get_kingdom(owner_id)
		owner_name = String(kingdom.get("name", owner_id))
	else:
		var family: Dictionary = World.get_family(owner_id)
		owner_name = String(family.get("name", owner_id))

	var type_text: String = "官商" if c_type == "kingdom" else "私商"
	var mode_text: String = "行商" if c_mode == "travel" else "待命"

	var title = Label.new()
	title.text = "%s（%s）" % [String(caravan.get("name", "商队")), type_text]
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	vbox.add_child(title)

	var info = Label.new()
	info.text = "所属：%s\n出发地：%s\n目的地：%s\n携带金币：%d\n储备粮食：%d\n护卫：%d\n状态：%s" % [
		owner_name,
		String(from_loc.get("name", from_id)),
		String(to_loc.get("name", to_id)),
		int(fp.get("carried_money", 0)),
		int(fp.get("reserve_food", 0)),
		total_guard,
		mode_text
	]
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_theme_color_override("font_color", Color("c8b896"))
	info.add_theme_font_size_override("font_size", 14)
	vbox.add_child(info)

	# 商品计划
	var plan_header = Label.new()
	plan_header.text = "━━ 商品计划 ━━"
	plan_header.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	plan_header.add_theme_font_size_override("font_size", 15)
	vbox.add_child(plan_header)

	if goods.is_empty():
		var hint = Label.new()
		hint.text = "无商品计划。"
		hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
		vbox.add_child(hint)
	else:
		for idx in range(goods.size()):
			var g = goods[idx]
			if not g is Dictionary:
				continue
			var item_id: String = String(g.get("item_id", ""))
			var action: String = String(g.get("action", ""))
			var item: Dictionary = World.get_item(item_id)
			var i_name: String = String(item.get("name", item_id))
			var act_text: String = "在目的地售出" if action == "sell_at_destination" else "在目的地收购"
			var g_label = Label.new()
			g_label.text = "  商品%d：%s — %s" % [idx + 1, i_name, act_text]
			g_label.add_theme_color_override("font_color", Color("c8b896"))
			g_label.add_theme_font_size_override("font_size", 13)
			vbox.add_child(g_label)

	# 绑定仓库信息
	var binding: Dictionary = caravan.get("origin_binding", {})
	var scope: String = String(caravan.get("warehouse_scope", ""))
	if not binding.is_empty():
		var bind_loc_id: String = String(binding.get("location_id", ""))
		var bind_loc: Dictionary = World.get_location(bind_loc_id)
		var bind_text: String = String(binding.get("kind", ""))
		if scope == "kingdom_capital":
			bind_text = "王国首都仓库"
		elif scope == "family_home":
			bind_text = "家族住宅仓库"
		var bind_label = Label.new()
		bind_label.text = "绑定仓库：%s（%s）" % [bind_text, String(bind_loc.get("name", bind_loc_id))]
		bind_label.add_theme_color_override("font_color", Color("c8b896"))
		bind_label.add_theme_font_size_override("font_size", 13)
		vbox.add_child(bind_label)

	# 背包货物列表
	var inv: Dictionary = caravan.get("inventory", {})
	if not inv.is_empty():
		var inv_header = Label.new()
		inv_header.text = "━━ 背包货物 ━━"
		inv_header.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		inv_header.add_theme_font_size_override("font_size", 15)
		vbox.add_child(inv_header)

		for item_id in inv.keys():
			var item: Dictionary = World.get_item(String(item_id))
			var count: int = int(inv[item_id])
			var goods_row = HBoxContainer.new()
			goods_row.add_theme_constant_override("separation", 6)
			vbox.add_child(goods_row)

			var goods_label = Label.new()
			goods_label.text = "%s x %d | 基准价 %d" % [
				String(item.get("name", item_id)),
				count,
				int(item.get("base_price", 1))
			]
			goods_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			goods_label.add_theme_color_override("font_color", Color("c8b896"))
			goods_label.add_theme_font_size_override("font_size", 13)
			goods_row.add_child(goods_label)

			var slider = HSlider.new()
			slider.min_value = 1
			slider.max_value = max(1, count)
			slider.value = 1
			slider.custom_minimum_size = Vector2(120, 0)
			slider.value_changed.connect(func(_v): _play_ui_sound("ui_slider_tick"))
			goods_row.add_child(slider)

			var buy_btn = _make_button("购买")
			var iid = String(item_id)
			buy_btn.pressed.connect(func():
				_play_ui_sound("ui_confirm_trade")
				World.buy_from_caravan(caravan_id, iid, int(slider.value))
				_show_caravan_detail(caravan_id)
			)
			goods_row.add_child(buy_btn)

	# 按钮行
	var btn_row = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_row)

	var rob_btn = _make_button("打劫商队")
	rob_btn.pressed.connect(func():
		_play_ui_sound("ui_confirm_trade")
		_rob_caravan(caravan_id)
	)
	btn_row.add_child(rob_btn)

	var back_btn = _make_button("返回列表")
	back_btn.pressed.connect(func():
		_play_ui_sound("ui_back")
		_remove_detail_overlay()
		refresh()
	)
	btn_row.add_child(back_btn)


func _rob_caravan(caravan_id: String) -> void:
	var guards_data: Dictionary = World.get_caravans().get(caravan_id, {}).get("guards", {})
	var guards_count: int = 0
	if guards_data is Dictionary:
		for gtype in guards_data:
			guards_count = guards_count + int(guards_data[gtype])
	if int(World.state.player_soldiers) < guards_count:
		_play_ui_sound("ui_error")
		action_requested.emit(&"notice", {"text": "士兵数量不足，当前战斗按兵力判定，无法战胜商队护卫。"})
		return
	World.rob_caravan(caravan_id)
	_remove_detail_overlay()
	refresh()


func _locate_caravan(caravan_id: String) -> void:
	action_requested.emit(&"locate_caravan", {"caravan_id": caravan_id})


# ============================================================
# 弹窗覆盖层
# ============================================================

func _create_detail_overlay() -> void:
	_remove_detail_overlay()
	var overlay_dim = ColorRect.new()
	overlay_dim.color = Color(0, 0, 0, 0.6)
	overlay_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay_dim)

	_detail_overlay = PanelContainer.new()
	_detail_overlay.set_anchors_preset(Control.PRESET_CENTER)
	_detail_overlay.offset_left = -320
	_detail_overlay.offset_top = -260
	_detail_overlay.offset_right = 320
	_detail_overlay.offset_bottom = 260
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.086, 0.059, 0.98)
	style.border_color = Color(0.608, 0.427, 0.208, 1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 20.0
	style.content_margin_top = 16.0
	style.content_margin_right = 20.0
	style.content_margin_bottom = 16.0
	_detail_overlay.add_theme_stylebox_override("panel", style)
	add_child(_detail_overlay)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_detail_overlay.add_child(vbox)


func _remove_detail_overlay() -> void:
	if _detail_overlay != null:
		if _detail_overlay.get_parent() != null:
			for child in _detail_overlay.get_parent().get_children():
				if child is ColorRect and child != dim:
					child.queue_free()
		_detail_overlay.queue_free()
		_detail_overlay = null


# ============================================================
# 共用组件
# ============================================================

func _make_row_panel() -> PanelContainer:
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
	return row


func _add_desc_label(text: String) -> void:
	var label = Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
	label.add_theme_font_size_override("font_size", 13)
	content_container.add_child(label)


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


func _apply_page_style() -> void:
	if title_label != null:
		title_label.add_theme_font_size_override("font_size", 28)
		title_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	if close_button != null:
		close_button.add_theme_font_size_override("font_size", 14)


func _clear(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()


func _play_ui_sound(action_name: String) -> void:
	if Engine.has_singleton("AudioManager") or has_node("/root/AudioManager"):
		AudioManager.play(action_name)
