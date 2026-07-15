extends UiPage
class_name LocationServicePage

const LocationInfoController = preload("res://scripts/ui/pages/location_info_controller.gd")
const LocationTaxController = preload("res://scripts/ui/pages/location_tax_controller.gd")
const LocationWarehouseController = preload("res://scripts/ui/pages/location_warehouse_controller.gd")
const LocationGarrisonController = preload("res://scripts/ui/pages/location_garrison_controller.gd")
const LocationInfoBarService = preload("res://scripts/location/location_info_bar_service.gd")
const LocationMarketSummaryService = preload("res://scripts/location/location_market_summary_service.gd")
const LocationPermissionService = preload("res://scripts/location/location_permission_service.gd")

@onready var title_label: Label = %TitleLabel
@onready var close_button: Button = %CloseButton
@onready var content_container: ScrollContainer = %ContentContainer
@onready var dim: ColorRect = %Dim

var _location_id: String = ""
var _location: Dictionary = {}
var _service_type: String = ""  # city_clerk / village_clerk / general
var _sub_panel: String = ""  # warehouse / garrison / tax / info / villages / overview / market / households / caravan
var _mode: String = ""

func _ready() -> void:
	page_id = &"location_service"
	close_button.pressed.connect(_return_to_location_scene)
	dim.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed:
			_return_to_location_scene()
	)
	close_button.add_theme_font_size_override("font_size", 14)
	var btn_style = StyleBoxFlat.new()
	btn_style.bg_color = Color(0.208, 0.133, 0.086, 0.9)
	btn_style.border_color = Color(0.463, 0.314, 0.169, 1)
	btn_style.set_border_width_all(1)
	btn_style.set_corner_radius_all(4)
	btn_style.content_margin_left = 10.0
	btn_style.content_margin_top = 4.0
	btn_style.content_margin_right = 10.0
	btn_style.content_margin_bottom = 4.0
	close_button.add_theme_stylebox_override("normal", btn_style)
	var hover_style = StyleBoxFlat.new()
	hover_style.bg_color = Color(0.286, 0.188, 0.114, 0.95)
	hover_style.border_color = Color(0.82, 0.604, 0.294, 1)
	hover_style.set_border_width_all(1)
	hover_style.set_corner_radius_all(4)
	hover_style.content_margin_left = 10.0
	hover_style.content_margin_top = 4.0
	hover_style.content_margin_right = 10.0
	hover_style.content_margin_bottom = 4.0
	close_button.add_theme_stylebox_override("hover", hover_style)

func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	set_meta("context", _context)
	_location_id = String(context.get("location_id", ""))
	_service_type = String(context.get("service_type", ""))
	_sub_panel = String(context.get("sub_panel", ""))
	_mode = String(context.get("mode", ""))
	_location = World.get_location(_location_id)
	visible = true
	refresh()


func on_hide() -> void:
	visible = false
	remove_meta("context")

func refresh() -> void:
	# 清空旧内容
	var old_content = content_container.get_child(0)
	if old_content != null:
		old_content.queue_free()

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	content_container.add_child(vbox)

	if _location.is_empty():
		var hint = Label.new()
		hint.text = "地点不存在。"
		hint.add_theme_color_override("font_color", Color("c8b896"))
		vbox.add_child(hint)
		return

	var loc_name: String = String(_location.get("name", _location_id))
	var loc_type: String = String(_location.get("type", ""))
	var type_text: String = "村庄"
	if loc_type == "town":
		type_text = "城镇"

	title_label.text = "%s管理 - %s" % [type_text, loc_name]
	title_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	title_label.add_theme_font_size_override("font_size", 18)

	if _mode == "office":
		if _sub_panel == "":
			_sub_panel = "overview"
		_render_office_mode(vbox, loc_type)
		return

	# 当 sub_panel 不为空时直接渲染对应面板
	if _sub_panel != "":
		_render_sub_panel(vbox, _sub_panel)
		return

	# 服务类型描述
	var desc_label = Label.new()
	desc_label.text = "%s管理界面" % type_text
	desc_label.add_theme_color_override("font_color", Color("c8b896"))
	desc_label.add_theme_font_size_override("font_size", 13)
	vbox.add_child(desc_label)

	# 统一按钮列表
	var sep = HSeparator.new()
	vbox.add_child(sep)

	_add_service_button(vbox, "地点信息", "查看%s基本信息" % type_text, func():
		action_requested.emit(&"location_info", {"location_id": _location_id})
	)
	_add_service_button(vbox, "地点税收", "管理本地税率", func():
		action_requested.emit(&"location_tax", {"location_id": _location_id})
	)
	_add_service_button(vbox, "地点驻军", "管理地点守军", func():
		action_requested.emit(&"location_garrison", {"location_id": _location_id})
	)
	_add_service_button(vbox, "地点仓库", "管理地点库存", func():
		action_requested.emit(&"location_warehouse", {"location_id": _location_id})
	)

	# 城镇额外：下辖村庄
	if loc_type == "town":
		_add_service_button(vbox, "下辖村庄", "管理城镇下属村庄", func():
			action_requested.emit(&"location_villages", {"location_id": _location_id})
		)

	# 村庄额外：资源点
	if loc_type == "village":
		_add_service_button(vbox, "村庄资源点", "配置村庄产出", func():
			action_requested.emit(&"economy.village_production", {"location_id": _location_id, "mode": "office", "sub_panel": "village_production"})
		)

	# 地点所属角色
	var char_id: String = ""
	if loc_type == "town":
		char_id = String(_location.get("lord_character_id", ""))
	else:
		char_id = String(_location.get("head_character_id", ""))
	if char_id != "":
		var manager_title: String = "村长"
		if loc_type == "town":
			manager_title = "城主"
		_add_service_button(vbox, "查看%s" % manager_title, "查看角色详情", func():
			action_requested.emit(&"character", {"npc_id": char_id})
		)

	# 离开按钮
	sep = HSeparator.new()
	vbox.add_child(sep)
	var leave_row = HBoxContainer.new()
	leave_row.alignment = BoxContainer.ALIGNMENT_END
	var leave_btn = Button.new()
	leave_btn.text = "离开"
	leave_btn.pressed.connect(_return_to_location_scene)
	leave_row.add_child(leave_btn)
	vbox.add_child(leave_row)


func _return_to_location_scene() -> void:
	close_requested.emit()


func _render_office_mode(vbox: VBoxContainer, loc_type: String) -> void:
	var can_manage: bool = LocationPermissionService.can_player_manage(_location_id)
	var layout: HBoxContainer = HBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	vbox.add_child(layout)

	var left_panel: PanelContainer = _make_panel()
	left_panel.custom_minimum_size = Vector2(220, 0)
	layout.add_child(left_panel)
	var left_box: VBoxContainer = VBoxContainer.new()
	left_box.add_theme_constant_override("separation", 8)
	left_panel.add_child(left_box)
	var manager_name: String = "村管"
	if loc_type == "town":
		manager_name = "城管"
	left_box.add_child(_make_title_label(manager_name))
	left_box.add_child(_make_desc_label("专属办事入口，不进入角色页。"))
	var model_box: PanelContainer = _make_panel()
	model_box.custom_minimum_size = Vector2(0, 180)
	var model_label: Label = _make_title_label("%s模型占位" % manager_name)
	model_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	model_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	model_box.add_child(model_label)
	left_box.add_child(model_box)
	left_box.add_child(_make_desc_label("“有事请讲。”"))
	var input_row: HBoxContainer = HBoxContainer.new()
	var line_edit: LineEdit = LineEdit.new()
	line_edit.placeholder_text = "输入要咨询的事项"
	line_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	input_row.add_child(line_edit)
	var send_btn: Button = Button.new()
	send_btn.text = "发送"
	send_btn.pressed.connect(func():
		line_edit.text = ""
	)
	input_row.add_child(send_btn)
	left_box.add_child(input_row)

	var right_panel: PanelContainer = _make_panel()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(right_panel)
	var right_box: VBoxContainer = VBoxContainer.new()
	right_box.add_theme_constant_override("separation", 8)
	right_panel.add_child(right_box)
	if not can_manage:
		right_box.add_child(_make_desc_label("你不是该地点拥有者，只能查看，不能调整。"))
	_render_office_tabs(right_box, loc_type)
	var content: VBoxContainer = VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	right_box.add_child(content)
	_render_office_tab_content(content, _sub_panel, loc_type, can_manage)


func _render_office_tabs(parent: VBoxContainer, loc_type: String) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	parent.add_child(row)
	var tabs: Array[Dictionary] = [
		{"id": "overview", "name": "概览"},
		{"id": "market", "name": "市场盈亏"},
		{"id": "households", "name": "户口分配"},
		{"id": "warehouse", "name": "仓库"},
		{"id": "garrison", "name": "驻军"},
		{"id": "tax", "name": "税收"},
		{"id": "caravan", "name": "商队"},
	]
	if loc_type == "town":
		tabs.insert(1, {"id": "villages", "name": "下辖村庄"})
	else:
		tabs.insert(1, {"id": "village_production", "name": "资源"})
	for tab in tabs:
		var btn: Button = Button.new()
		btn.text = String(tab.get("name", ""))
		btn.disabled = _sub_panel == String(tab.get("id", ""))
		var tab_id: String = String(tab.get("id", ""))
		btn.pressed.connect(func():
			_sub_panel = tab_id
			refresh()
		)
		_style_button(btn)
		row.add_child(btn)


func _render_office_tab_content(parent: VBoxContainer, tab_id: String, loc_type: String, can_manage: bool) -> void:
	match tab_id:
		"overview":
			_render_office_overview(parent)
		"market":
			_render_market_detail(parent)
		"households":
			_render_household_panel(parent, can_manage)
		"warehouse":
			LocationWarehouseController.render(parent, _location_id)
		"garrison":
			LocationGarrisonController.render(parent, _location_id)
		"tax":
			LocationTaxController.render(parent, _location_id)
		"villages":
			_render_villages_panel(parent, _location_id)
		"village_production":
			_render_village_production_panel(parent, can_manage)
		"caravan":
			_render_caravan_entry(parent)
		_:
			parent.add_child(_make_desc_label("未知页签：%s" % tab_id))


func _render_office_overview(parent: VBoxContainer) -> void:
	var info: Dictionary = LocationInfoBarService.build_info_bar(_location_id)
	parent.add_child(_make_title_label("地点概览"))
	parent.add_child(_make_desc_label("名称：%s" % String(info.get("name", _location_id))))
	parent.add_child(_make_desc_label("类型：%s" % String(info.get("type_label", ""))))
	parent.add_child(_make_desc_label("王国：%s｜家族：%s" % [String(info.get("kingdom_name", "无")), String(info.get("family_name", "无"))]))
	parent.add_child(_make_desc_label("%s：%s" % [String(info.get("standard_npc_title", "管理者")), String(info.get("standard_npc_name", "无"))]))
	parent.add_child(_make_desc_label("户口：%d｜驻军：%d｜食物：%d" % [int(info.get("households", 0)), int(info.get("garrison_total", 0)), int(info.get("food_total", 0))]))
	parent.add_child(_make_desc_label("当地资金：%d｜市场总资产：%d" % [int(info.get("local_money", 0)), int(info.get("market_total_assets", 0))]))


func _render_market_detail(parent: VBoxContainer) -> void:
	var info: Dictionary = LocationInfoBarService.build_info_bar(_location_id)
	parent.add_child(_make_title_label("市场盈亏详细"))
	parent.add_child(_make_desc_label("所属市场：%s" % String(info.get("market_name", "无"))))
	parent.add_child(_make_desc_label("当地资金：%d" % int(info.get("local_money", 0))))
	parent.add_child(_make_desc_label("市场总资产：%d" % int(info.get("market_total_assets", 0))))
	parent.add_child(_make_desc_label("本地收入：暂无盈亏明细"))
	parent.add_child(_make_desc_label("本地支出：暂无盈亏明细"))
	parent.add_child(_make_desc_label("本地盈亏：暂无盈亏明细"))
	parent.add_child(_make_desc_label("市场内资金明细："))
	for line in info.get("market_tooltip_lines", []):
		parent.add_child(_make_desc_label("  %s" % String(line)))


func _render_household_panel(parent: VBoxContainer, can_manage: bool) -> void:
	parent.add_child(_make_title_label("户口分配"))
	var households: int = int(_location.get("households", 0))
	var distribution: Dictionary = _location.get("household_distribution", {})
	if distribution.is_empty():
		distribution = {
			"农户": int(households * 0.55),
			"工匠": int(households * 0.15),
			"商户": int(households * 0.12),
			"士卒家属": int(households * 0.10),
			"流民": max(0, households - int(households * 0.92)),
		}
	for key in distribution.keys():
		parent.add_child(_make_desc_label("%s：%d" % [String(key), int(distribution[key])]))
	if not can_manage:
		parent.add_child(_make_desc_label("只读占位：无管理权限，暂不可调整户口。"))
	else:
		parent.add_child(_make_desc_label("户口调整后续接入人口模拟，本轮先显示分布。"))


func _render_caravan_entry(parent: VBoxContainer) -> void:
	parent.add_child(_make_title_label("商队"))
	parent.add_child(_make_desc_label("进入玩家家族私商/家族商队。"))
	var btn: Button = Button.new()
	btn.text = "打开家族商队"
	btn.pressed.connect(func():
		action_requested.emit(&"economy.family_caravan", {"family_id": World.state.player_family_id, "location_id": _location_id})
	)
	_style_button(btn)
	parent.add_child(btn)


func _render_sub_panel(vbox: VBoxContainer, panel_type: String) -> void:
	# 标题区域
	var loc_name: String = String(_location.get("name", _location_id))
	var panel_title: String = ""
	match panel_type:
		"warehouse":
			panel_title = "地点仓库 - %s" % loc_name
		"garrison":
			panel_title = "地点驻军 - %s" % loc_name
		"tax":
			panel_title = "地点税收 - %s" % loc_name
		"info":
			panel_title = "地点信息 - %s" % loc_name
		"villages":
			panel_title = "下辖村庄 - %s" % loc_name
		"village_production":
			panel_title = "村庄资源点 - %s" % loc_name
		_:
			panel_title = "未知面板 - %s" % loc_name

	var desc_label = Label.new()
	desc_label.text = panel_title
	desc_label.add_theme_color_override("font_color", Color("c8b896"))
	desc_label.add_theme_font_size_override("font_size", 13)
	vbox.add_child(desc_label)

	# 返回按钮
	var back_row = HBoxContainer.new()
	var back_btn = Button.new()
	back_btn.text = "返回服务列表"
	back_btn.pressed.connect(func():
		_sub_panel = ""
		refresh()
	)
	_style_button(back_btn)
	back_row.add_child(back_btn)
	vbox.add_child(back_row)

	var sep = HSeparator.new()
	vbox.add_child(sep)

	# 根据类型渲染对应控制器
	match panel_type:
		"warehouse":
			LocationWarehouseController.render(vbox, _location_id)
		"garrison":
			LocationGarrisonController.render(vbox, _location_id)
		"tax":
			LocationTaxController.render(vbox, _location_id)
		"info":
			LocationInfoController.render(vbox, _location_id)
		"villages":
			_render_villages_panel(vbox, _location_id)
		"village_production":
			_render_village_production_panel(vbox, LocationPermissionService.can_player_manage(_location_id))
		_:
			var hint = Label.new()
			hint.text = "未知面板类型：%s" % panel_type
			hint.add_theme_color_override("font_color", Color("c8b896"))
			vbox.add_child(hint)

func _render_village_production_panel(parent: VBoxContainer, can_manage: bool) -> void:
	parent.add_child(_make_title_label("村庄资源点"))
	if String(_location.get("type", "")) == "town":
		parent.add_child(_make_desc_label("城镇没有村庄资源点，请从下辖村庄进入。"))
		return
	var profile: Dictionary = World.get_location_production_profile(_location_id)
	var resources: Array = profile.get("resources", [])
	var permission_text: String = "只读"
	if can_manage:
		permission_text = "可管理"
	parent.add_child(_make_desc_label("当前权限：%s" % permission_text))
	if resources.is_empty():
		parent.add_child(_make_desc_label("暂无资源点配置。"))
	else:
		for resource in resources:
			if resource is Dictionary:
				var type_label: String = String(resource.get("type", "未知资源"))
				var weight: int = int(float(resource.get("weight", 0.0)) * 100.0)
				var output: String = String(resource.get("output", resource.get("item_id", "待配置产出")))
				parent.add_child(_make_desc_label("%s｜资源权重：%d%%｜当前产出：%s｜本月预计产出：待结算" % [type_label, weight, output]))
	if can_manage:
		parent.add_child(_make_desc_label("调整暂未开放，本轮先提供只读验收入口。"))
	else:
		parent.add_child(_make_desc_label("你无权调整本村资源点，仅可查看。"))

func _render_villages_panel(content: VBoxContainer, loc_id: String) -> void:
	var loc: Dictionary = World.get_location(loc_id)
	var loc_name: String = String(loc.get("name", loc_id))

	var overview_panel = PanelContainer.new()
	var ov_style = StyleBoxFlat.new()
	ov_style.bg_color = Color(0.13, 0.086, 0.059, 0.6)
	ov_style.border_color = Color(0.463, 0.314, 0.169, 0.5)
	ov_style.set_border_width_all(1)
	ov_style.set_corner_radius_all(6)
	ov_style.content_margin_left = 12.0
	ov_style.content_margin_top = 10.0
	ov_style.content_margin_right = 12.0
	ov_style.content_margin_bottom = 10.0
	overview_panel.add_theme_stylebox_override("panel", ov_style)
	content.add_child(overview_panel)

	var ov_vbox = VBoxContainer.new()
	ov_vbox.add_theme_constant_override("separation", 6)
	overview_panel.add_child(ov_vbox)
	var ov_title = Label.new()
	ov_title.text = "【%s下辖村庄】" % loc_name
	ov_title.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	ov_title.add_theme_font_size_override("font_size", 15)
	ov_vbox.add_child(ov_title)

	var has_village: bool = false
	for vid in World.state.locations.keys():
		var v: Dictionary = World.state.locations[vid]
		if String(v.get("type", "")) == "village" and String(v.get("parent_town_id", "")) == loc_id:
			has_village = true
			var v_entry_panel = PanelContainer.new()
			var v_style = StyleBoxFlat.new()
			v_style.bg_color = Color(0.13, 0.086, 0.059, 0.6)
			v_style.border_color = Color(0.463, 0.314, 0.169, 0.5)
			v_style.set_border_width_all(1)
			v_style.set_corner_radius_all(4)
			v_style.content_margin_left = 10.0
			v_style.content_margin_top = 6.0
			v_style.content_margin_right = 10.0
			v_style.content_margin_bottom = 6.0
			v_entry_panel.add_theme_stylebox_override("panel", v_style)
			content.add_child(v_entry_panel)
			var v_label = Label.new()
			v_label.text = "%s（户口：%d，粮食：%d）" % [
				String(v.get("name", vid)),
				int(v.get("households", 0)),
				int(v.get("grain", 0))
			]
			v_label.add_theme_color_override("font_color", Color("c8b896"))
			v_label.add_theme_font_size_override("font_size", 13)
			v_entry_panel.add_child(v_label)

	if not has_village:
		var empty_label = Label.new()
		empty_label.text = "暂无下辖村庄。"
		empty_label.add_theme_color_override("font_color", Color("c8b896"))
		empty_label.add_theme_font_size_override("font_size", 13)
		ov_vbox.add_child(empty_label)

func _add_service_button(parent: VBoxContainer, title: String, desc: String, callback: Callable) -> void:
	var btn = Button.new()
	btn.text = "%s - %s" % [title, desc]
	btn.pressed.connect(callback)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_button(btn)
	btn.add_theme_color_override("font_color", Color("c8b896"))
	btn.add_theme_font_size_override("font_size", 14)
	parent.add_child(btn)


func _make_panel() -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.086, 0.059, 0.6)
	style.border_color = Color(0.463, 0.314, 0.169, 0.5)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 12.0
	style.content_margin_top = 10.0
	style.content_margin_right = 12.0
	style.content_margin_bottom = 10.0
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _make_title_label(text: String) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	label.add_theme_font_size_override("font_size", 15)
	return label


func _make_desc_label(text: String) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color("c8b896"))
	label.add_theme_font_size_override("font_size", 13)
	return label


func _style_button(btn: Button) -> void:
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
