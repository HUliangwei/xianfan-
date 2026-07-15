extends UiPage
class_name IndustryPage

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")

@onready var title_label: Label = %TitleLabel
@onready var close_button: Button = %CloseButton
@onready var dim: ColorRect = %Dim
@onready var content_container: VBoxContainer = %ContentContainer

var _detail_overlay: PanelContainer = null


func _ready() -> void:
	page_id = &"industry"
	visible = false
	_apply_page_style()
	close_button.pressed.connect(func(): _play_ui_sound("ui_back"); close_requested.emit())


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	visible = true
	refresh()
	# 处理 action context
	var action: String = String(_context.get("action", ""))
	match action:
		"blueprints":
			var industry_id: String = String(_context.get("industry_id", ""))
			if industry_id != "":
				_show_blueprints(industry_id)
		"line_upgrade":
			var industry_id: String = String(_context.get("industry_id", ""))
			if industry_id != "":
				_show_line_upgrade(industry_id)
		"butler_ai":
			var npc_id: String = String(_context.get("npc_id", ""))
			if npc_id != "":
				_show_butler_ai_panel(npc_id)
	_play_ui_sound("ui_open_panel")


func on_hide() -> void:
	visible = false
	_close_detail_overlay()


func refresh() -> void:
	if not is_node_ready():
		return
	title_label.text = "产业"
	_clear(content_container)

	var location: Dictionary = World.get_current_location()
	var location_id: String = String(location.get("id", ""))

	# ── 区域一：当前地点产业 ──
	var section_header = _make_section_header("当前地点产业")
	content_container.add_child(section_header)

	var industry_ids: Array = []
	for iid in World.state.local_industries.keys():
		var industry: Dictionary = World.state.local_industries[iid]
		if String(industry.get("location_id", "")) == location_id:
			industry_ids.append(String(iid))

	if industry_ids.is_empty():
		var hint = Label.new()
		hint.text = "当前地点暂无产业。"
		hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
		hint.add_theme_font_size_override("font_size", 13)
		content_container.add_child(hint)
	else:
		for industry_id in industry_ids:
			_add_local_industry_row(content_container, industry_id)

	# ── 区域二：玩家家族持股产业 ──
	var section_header2 = _make_section_header("玩家家族持股产业")
	content_container.add_child(section_header2)

	var player_family_id: String = String(World.state.player_family_id)
	var found = false
	for iid in World.state.local_industries.keys():
		var industry: Dictionary = World.state.local_industries[iid]
		var shares: Dictionary = industry.get("shares", {})
		var share: int = int(shares.get(player_family_id, 0))
		if share <= 0:
			continue
		found = true
		_add_player_industry_row(content_container, String(iid), player_family_id)

	if not found:
		var hint = Label.new()
		hint.text = "玩家家族当前没有持股产业。"
		hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
		hint.add_theme_font_size_override("font_size", 13)
		content_container.add_child(hint)

	# ── 底部：散户公共金库余额 ──
	var treasury_label = Label.new()
	treasury_label.text = "散户公共金库：%d" % int(World.state.common_investor_treasury)
	treasury_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	treasury_label.add_theme_font_size_override("font_size", 13)
	content_container.add_child(treasury_label)


# ============================================================
# 当前地点产业行
# ============================================================

func _add_local_industry_row(parent: Control, industry_id: String) -> void:
	var industry: Dictionary = World.state.local_industries.get(industry_id, {})
	if industry.is_empty():
		return

	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	parent.add_child(row)

	var label = Label.new()
	label.text = "%s｜当前规模 %d｜预期规模 %d｜输入 %s｜输出 %s" % [
		String(industry.get("name", industry_id)),
		int(industry.get("scale", 0)),
		int(industry.get("expected_scale", industry.get("scale", 0))),
		FormatUtils.format_goods_dict(industry.get("input_goods", {})),
		FormatUtils.format_goods_dict(industry.get("output_goods", {}))
	]
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color("c8b896"))
	label.add_theme_font_size_override("font_size", 13)
	row.add_child(label)

	var detail_btn = _make_button("详情")
	detail_btn.pressed.connect(func():
		_play_ui_sound("ui_click")
		_show_industry_detail(industry_id)
	)
	row.add_child(detail_btn)


# ============================================================
# 玩家家族持股产业行
# ============================================================

func _add_player_industry_row(parent: Control, industry_id: String, player_family_id: String) -> void:
	var industry: Dictionary = World.state.local_industries.get(industry_id, {})
	if industry.is_empty():
		return

	var shares: Dictionary = industry.get("shares", {})
	var share: int = int(shares.get(player_family_id, 0))
	var loc: Dictionary = World.get_location(String(industry.get("location_id", "")))

	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	parent.add_child(row)

	var label = Label.new()
	label.text = "%s｜所在地 %s｜占比 %d%%｜上月利润 %d｜输入 %s｜输出 %s" % [
		String(industry.get("name", industry_id)),
		String(loc.get("name", industry.get("location_id", ""))),
		share,
		int(industry.get("last_month_profit", 0)),
		FormatUtils.format_goods_dict(industry.get("input_goods", {})),
		FormatUtils.format_goods_dict(industry.get("output_goods", {}))
	]
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color("c8b896"))
	label.add_theme_font_size_override("font_size", 13)
	row.add_child(label)

	var detail_btn = _make_button("详情")
	detail_btn.pressed.connect(func():
		_play_ui_sound("ui_click")
		_show_industry_detail(industry_id)
	)
	row.add_child(detail_btn)

	var invest_btn = _make_button("增加投资100")
	invest_btn.pressed.connect(func():
		_play_ui_sound("industry_invest")
		World.invest_industry(industry_id, 100)
		refresh()
	)
	row.add_child(invest_btn)

	var divest_btn = _make_button("减少投资100")
	divest_btn.pressed.connect(func():
		_play_ui_sound("industry_divest")
		World.divest_industry(industry_id, 100)
		refresh()
	)
	row.add_child(divest_btn)


# ============================================================
# 产业详情弹窗
# ============================================================

func _show_industry_detail(industry_id: String) -> void:
	_close_detail_overlay()

	var industry: Dictionary = World.state.local_industries.get(industry_id, {})
	if industry.is_empty():
		action_requested.emit(&"notice", {"text": "未找到产业：%s" % industry_id})
		return

	var input_goods: Dictionary = industry.get("input_goods", {})
	var output_goods: Dictionary = industry.get("output_goods", {})
	var location_id: String = String(industry.get("location_id", ""))

	var profit = 0
	for output_id in output_goods.keys():
		profit += int(output_goods[output_id]) * World.get_market_price(location_id, String(output_id))
	for input_id in input_goods.keys():
		profit -= int(input_goods[input_id]) * World.get_market_price(location_id, String(input_id))

	var loc: Dictionary = World.get_location(location_id)
	var formula = "计算公式：\n产业当前规模每月向产业预期规模靠近，靠近速度 = 所在地建造力 build_power。\n产业产出上限 = min(产业当前规模 / 产业线价格, 产业月产出上限, 当地市场可购买原料数量 / 单位原料需求, 产业预期规模 / 单位原料成本)\n产业预期规模由投资决定；玩家或 NPC 增加投资会提高预期规模。\n产业线价格是默认设置，后续可由事件影响。\n单位原料成本 = Σ(输入商品数量 × 当地实时价格)\n单位销售收入 = Σ(输出商品数量 × 当地实时价格)\n当前单产出利润 = 单位销售收入 - 单位原料成本\n月利润 = 当前单产出利润 × 实际产出数量\n分红 = 月利润 × 持股占比 / 100\n若月利润为负，则不分红，并按 当月亏损 / 产业线价格 扣除产业预期规模，同时同比削减各方占比。"

	var detail_text = "所在地：%s\n当前规模：%d\n预期规模：%d\n产业线价格：%d\n建造力：%d\n每月产出上限：%d\n合成：%s -> %s\n当前单产出商品利润：%d\n持股占比：%s\n\n%s" % [
		String(loc.get("name", location_id)),
		int(industry.get("scale", 0)),
		int(industry.get("expected_scale", industry.get("scale", 0))),
		int(industry.get("line_price", 100)),
		int(industry.get("build_power", 0)),
		int(industry.get("monthly_cap", 0)),
		FormatUtils.format_goods_dict(input_goods),
		FormatUtils.format_goods_dict(output_goods),
		profit,
		FormatUtils.format_share_dict(industry.get("shares", {})),
		formula
	]

	# 创建弹窗
	var overlay_dim = ColorRect.new()
	overlay_dim.color = Color(0, 0, 0, 0.6)
	overlay_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay_dim)

	_detail_overlay = PanelContainer.new()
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
	_detail_overlay.set_anchors_preset(Control.PRESET_CENTER)
	_detail_overlay.offset_left = -400
	_detail_overlay.offset_top = -280
	_detail_overlay.offset_right = 400
	_detail_overlay.offset_bottom = 280
	_detail_overlay.z_index = 100
	add_child(_detail_overlay)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_detail_overlay.add_child(vbox)

	# 标题行
	var header = HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	vbox.add_child(header)
	var title = Label.new()
	title.text = "产业｜%s" % String(industry.get("name", industry_id))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	header.add_child(title)
	var close_btn = _make_button("关闭")
	close_btn.pressed.connect(func():
		_play_ui_sound("ui_back")
		_close_detail_overlay()
	)
	header.add_child(close_btn)

	# 详情文本
	var info_label = Label.new()
	info_label.text = detail_text
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	info_label.add_theme_color_override("font_color", Color("c8b896"))
	info_label.add_theme_font_size_override("font_size", 12)
	vbox.add_child(info_label)

	# 操作按钮行
	var btn_row = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_row)

	var invest_btn = _make_button("增加投资100")
	invest_btn.pressed.connect(func():
		_play_ui_sound("industry_invest")
		World.invest_industry(industry_id, 100)
		_close_detail_overlay()
		refresh()
	)
	btn_row.add_child(invest_btn)

	var divest_btn = _make_button("减少投资100")
	divest_btn.pressed.connect(func():
		_play_ui_sound("industry_divest")
		World.divest_industry(industry_id, 100)
		_close_detail_overlay()
		refresh()
	)
	btn_row.add_child(divest_btn)

	var blueprint_btn = _make_button("蓝图管理")
	blueprint_btn.pressed.connect(func():
		_play_ui_sound("ui_click")
		_close_detail_overlay()
		_show_blueprints(industry_id)
	)
	btn_row.add_child(blueprint_btn)

	var line_upgrade_btn = _make_button("产业线升级")
	line_upgrade_btn.pressed.connect(func():
		_play_ui_sound("ui_click")
		_close_detail_overlay()
		_show_line_upgrade(industry_id)
	)
	btn_row.add_child(line_upgrade_btn)


func _close_detail_overlay() -> void:
	if _detail_overlay != null:
		# 同时清理 overlay_dim
		for child in get_children():
			if child is ColorRect and child != dim:
				child.queue_free()
		_detail_overlay.queue_free()
		_detail_overlay = null


# ============================================================
# 共用组件
# ============================================================

func _make_section_header(text: String) -> Label:
	var label = Label.new()
	label.text = "── %s ──" % text
	label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	label.add_theme_font_size_override("font_size", 15)
	return label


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


# ============================================================
# 蓝图管理弹窗
# ============================================================

func _show_blueprints(industry_id: String) -> void:
	var industry: Dictionary = World.state.local_industries.get(industry_id, {})
	if industry.is_empty():
		action_requested.emit(&"notice", {"text": "未找到产业：%s" % industry_id})
		return

	# 弹窗遮罩
	var overlay_dim = ColorRect.new()
	overlay_dim.color = Color(0.035, 0.027, 0.021, 0.88)
	overlay_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay_dim)

	# 弹窗面板
	var panel = PanelContainer.new()
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.086, 0.059, 0.95)
	style.border_color = Color(0.608, 0.427, 0.208, 1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 20.0
	style.content_margin_top = 16.0
	style.content_margin_right = 20.0
	style.content_margin_bottom = 16.0
	panel.add_theme_stylebox_override("panel", style)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -380
	panel.offset_top = -260
	panel.offset_right = 380
	panel.offset_bottom = 260
	panel.z_index = 100
	add_child(panel)

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	panel.add_child(margin)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	# 标题行
	var header = HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	vbox.add_child(header)
	var title = Label.new()
	title.text = "蓝图管理｜%s" % String(industry.get("name", industry_id))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	header.add_child(title)

	# ── 产业蓝图列表 ──
	var bp_section = Label.new()
	bp_section.text = "── 产业蓝图 ──"
	bp_section.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	bp_section.add_theme_font_size_override("font_size", 15)
	vbox.add_child(bp_section)

	var industry_blueprints: Dictionary = World.state.flags.get("industry_blueprints", {})
	var bp_found = false
	for bp_id in industry_blueprints.keys():
		var bp: Dictionary = industry_blueprints[bp_id]
		var bp_src: String = String(bp.get("source_industry_id", ""))
		var bp_ind: String = String(bp.get("industry_id", ""))
		if bp_src != industry_id and bp_ind != industry_id:
			continue
		bp_found = true

		var bp_row = HBoxContainer.new()
		bp_row.add_theme_constant_override("separation", 8)
		vbox.add_child(bp_row)

		var bp_label = Label.new()
		bp_label.text = "%s" % String(bp.get("name", bp_id))
		bp_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bp_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bp_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
		bp_label.add_theme_font_size_override("font_size", 13)
		bp_row.add_child(bp_label)

	if not bp_found:
		var hint = Label.new()
		hint.text = "暂无该产业的蓝图。"
		hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
		hint.add_theme_font_size_override("font_size", 13)
		vbox.add_child(hint)

	# ── 产业线蓝图列表 ──
	var line_section = Label.new()
	line_section.text = "── 产业线蓝图 ──"
	line_section.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	line_section.add_theme_font_size_override("font_size", 15)
	vbox.add_child(line_section)

	var line_blueprints: Dictionary = World.state.flags.get("industry_line_upgrade_blueprints", {})
	var line_found = false
	for upgrade_id in line_blueprints.keys():
		var ubp: Dictionary = line_blueprints[upgrade_id]
		var ubp_ind: String = String(ubp.get("industry_id", ""))
		if ubp_ind != industry_id:
			continue
		line_found = true

		var line_row = HBoxContainer.new()
		line_row.add_theme_constant_override("separation", 8)
		vbox.add_child(line_row)

		var line_label = Label.new()
		var cost_ratio: float = float(ubp.get("cost_ratio", 1.0))
		line_label.text = "%s｜降本比例 %.1f%%" % [
			String(ubp.get("name", upgrade_id)),
			(1.0 - cost_ratio) * 100.0
		]
		line_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
		line_label.add_theme_font_size_override("font_size", 13)
		line_row.add_child(line_label)

		var apply_btn = _make_button("应用")
		apply_btn.pressed.connect(func():
			_play_ui_sound("ui_click")
			World.apply_line_upgrade(String(upgrade_id))
			overlay_dim.queue_free()
			panel.queue_free()
			refresh()
		)
		line_row.add_child(apply_btn)

	if not line_found:
		var hint = Label.new()
		hint.text = "暂无该产业的产业线蓝图。"
		hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
		hint.add_theme_font_size_override("font_size", 13)
		vbox.add_child(hint)

	# ── 底部按钮行 ──
	var btn_row = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_row)

	var buy_btn = _make_button("购买该产业蓝图")
	buy_btn.pressed.connect(func():
		_play_ui_sound("ui_click")
		overlay_dim.queue_free()
		panel.queue_free()
		_show_line_upgrade(industry_id)
	)
	btn_row.add_child(buy_btn)

	var back_btn = _make_button("返回产业")
	back_btn.pressed.connect(func():
		_play_ui_sound("ui_back")
		overlay_dim.queue_free()
		panel.queue_free()
		_show_industry_detail(industry_id)
	)
	btn_row.add_child(back_btn)


# ============================================================
# 产业线升级弹窗
# ============================================================

func _show_line_upgrade(industry_id: String) -> void:
	var industry: Dictionary = World.state.local_industries.get(industry_id, {})
	if industry.is_empty():
		action_requested.emit(&"notice", {"text": "未找到产业：%s" % industry_id})
		return

	# 弹窗遮罩
	var overlay_dim = ColorRect.new()
	overlay_dim.color = Color(0.035, 0.027, 0.021, 0.88)
	overlay_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay_dim)

	# 弹窗面板
	var panel = PanelContainer.new()
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.086, 0.059, 0.95)
	style.border_color = Color(0.608, 0.427, 0.208, 1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 20.0
	style.content_margin_top = 16.0
	style.content_margin_right = 20.0
	style.content_margin_bottom = 16.0
	panel.add_theme_stylebox_override("panel", style)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -360
	panel.offset_top = -200
	panel.offset_right = 360
	panel.offset_bottom = 200
	panel.z_index = 100
	add_child(panel)

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	panel.add_child(margin)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	# 标题行
	var header = HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	vbox.add_child(header)
	var title = Label.new()
	title.text = "产业线升级｜%s" % String(industry.get("name", industry_id))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	header.add_child(title)

	# TextEdit 输入框
	var input = TextEdit.new()
	input.placeholder_text = "改进水力锻造、统一模具、优化窑炉..."
	input.custom_minimum_size = Vector2(600, 120)
	input.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	vbox.add_child(input)

	# 按钮行
	var btn_row = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_row)

	var generate_btn = _make_button("生成升级蓝图")
	generate_btn.pressed.connect(func():
		_play_ui_sound("ui_click")
		var text: String = input.text.strip_edges()
		if text.is_empty():
			action_requested.emit(&"notice", {"text": "请输入升级描述。"})
			return
		# 调用 World 生成产业线升级蓝图
		if World.has_method("generate_line_upgrade_blueprint"):
			World.generate_line_upgrade_blueprint(industry_id, text)
		overlay_dim.queue_free()
		panel.queue_free()
		refresh()
	)
	btn_row.add_child(generate_btn)

	var back_btn = _make_button("返回产业")
	back_btn.pressed.connect(func():
		_play_ui_sound("ui_back")
		overlay_dim.queue_free()
		panel.queue_free()
		_show_industry_detail(industry_id)
	)
	btn_row.add_child(back_btn)


# ============================================================
# 管家AI蓝图弹窗
# ============================================================

func _show_butler_ai_panel(npc_id: String) -> void:
	# 弹窗遮罩
	var overlay_dim = ColorRect.new()
	overlay_dim.color = Color(0.035, 0.027, 0.021, 0.88)
	overlay_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay_dim)

	# 弹窗面板
	var panel = PanelContainer.new()
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.086, 0.059, 0.95)
	style.border_color = Color(0.608, 0.427, 0.208, 1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 20.0
	style.content_margin_top = 16.0
	style.content_margin_right = 20.0
	style.content_margin_bottom = 16.0
	panel.add_theme_stylebox_override("panel", style)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -380
	panel.offset_top = -240
	panel.offset_right = 380
	panel.offset_bottom = 240
	panel.z_index = 100
	add_child(panel)

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	panel.add_child(margin)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	# 标题行
	var header = HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	vbox.add_child(header)
	var title = Label.new()
	title.text = "管家AI蓝图"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	header.add_child(title)

	# 管家AI提示词显示
	var prompt_label = Label.new()
	var ai_prompt: String = ""
	if World.has_method("get_butler_industry_ai_prompt"):
		ai_prompt = String(World.get_butler_industry_ai_prompt())
	prompt_label.text = ai_prompt if not ai_prompt.is_empty() else "暂无管家AI提示词。"
	prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	prompt_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	prompt_label.add_theme_font_size_override("font_size", 13)
	vbox.add_child(prompt_label)

	# TextEdit 输入框
	var input = TextEdit.new()
	input.placeholder_text = "描述你想要的产业、武器、原材料探索..."
	input.custom_minimum_size = Vector2(600, 100)
	input.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	vbox.add_child(input)

	# 按钮行
	var btn_row = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_row)

	var gen_bp_btn = _make_button("生成产业/武器蓝图")
	gen_bp_btn.pressed.connect(func():
		_play_ui_sound("ui_click")
		var text: String = input.text.strip_edges()
		if text.is_empty():
			action_requested.emit(&"notice", {"text": "请输入描述。"})
			return
		if World.has_method("generate_butler_blueprint"):
			World.generate_butler_blueprint(npc_id, text)
		overlay_dim.queue_free()
		panel.queue_free()
		refresh()
	)
	btn_row.add_child(gen_bp_btn)

	var explore_btn = _make_button("探索原材料")
	explore_btn.pressed.connect(func():
		_play_ui_sound("ui_click")
		var text: String = input.text.strip_edges()
		if text.is_empty():
			action_requested.emit(&"notice", {"text": "请输入描述。"})
			return
		if World.has_method("explore_raw_materials"):
			World.explore_raw_materials(npc_id, text)
		overlay_dim.queue_free()
		panel.queue_free()
		refresh()
	)
	btn_row.add_child(explore_btn)

	var back_btn = _make_button("返回角色")
	back_btn.pressed.connect(func():
		_play_ui_sound("ui_back")
		overlay_dim.queue_free()
		panel.queue_free()
		action_requested.emit(&"character", {})
	)
	btn_row.add_child(back_btn)
