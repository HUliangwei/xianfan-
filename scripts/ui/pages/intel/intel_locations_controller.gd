## 地点一览子控制器 — 从 intel_page.gd 拆分
class_name IntelLocationsController
extends RefCounted

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const ExpandableEntry = preload("res://scripts/ui/components/expandable_entry.gd")


static func _get_player_homes() -> Dictionary:
	if World.state == null:
		return {}
	if World.state.player_homes is Dictionary:
		return World.state.player_homes
	return {}


static func _show_locations_intel(page: Control) -> void:
	page._clear(page.content_container)
	var desc = Label.new()
	desc.text = "点击城镇条目可展开/折叠其附属村庄。"
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	desc.add_theme_font_size_override("font_size", 13)
	page.content_container.add_child(desc)

	var search_row = page._make_search_row("搜索地点...")
	page.content_container.add_child(search_row)

	var list_container = VBoxContainer.new()
	list_container.add_theme_constant_override("separation", 2)
	list_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.content_container.add_child(list_container)

	var towns: Array[String] = []
	for loc_id in World.state.locations.keys():
		var loc: Dictionary = World.get_location(String(loc_id))
		if String(loc.get("type", "")) == "town":
			towns.append(String(loc_id))
	towns.sort()

	for town_id in towns:
		_add_location_entry(page, town_id, list_container)


static func show_npc_residence(page: Control, location_id: String, context: Dictionary = {}) -> void:
	_show_action_shell(page, "NPC住宅")
	if location_id == "":
		_add_action_message(page, "缺少 location_id，无法查看 NPC 住宅。")
		return
	var tavern_only: bool = bool(context.get("tavern_only", false))
	_show_npc_residence(page, location_id, tavern_only)


static func show_player_home(page: Control, location_id: String, context: Dictionary = {}) -> void:
	_show_action_shell(page, "玩家府")
	if location_id == "":
		_add_action_message(page, "缺少 location_id，无法查看玩家府。")
		return
	_show_player_home(page, location_id)


static func show_soldier_recruit(page: Control, location_id: String, context: Dictionary = {}) -> void:
	_show_action_shell(page, "招募")
	if location_id == "":
		_add_action_message(page, "缺少 location_id，无法查看招募。")
		return
	_show_soldier_recruit(page, location_id)


static func show_village_production(page: Control, location_id: String, context: Dictionary = {}) -> void:
	_show_action_shell(page, "村庄资源")
	if location_id == "":
		_add_action_message(page, "缺少 location_id，无法查看村庄资源。")
		return
	_show_village_production(page, location_id)


static func _show_action_shell(page: Control, title: String) -> void:
	page._clear(page.content_container)
	page.title_label.text = title


static func _add_action_message(page: Control, text: String) -> void:
	var label: Label = Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color("c8b896"))
	label.add_theme_font_size_override("font_size", 14)
	page.content_container.add_child(label)



static func _add_location_entry(page: Control, town_id: String, parent: Control) -> void:
	var loc: Dictionary = World.get_location(town_id)
	var kingdom: Dictionary = World.get_kingdom(String(loc.get("kingdom_id", "")))

	var entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
	var entry: ExpandableEntry = entry_scene.instantiate() as ExpandableEntry
	entry.name = String(loc.get("name", town_id))

	# Header：城镇信息 + 详细 + 定位按钮
	var header_label = Label.new()
	header_label.text = "%s｜%s｜王国：%s｜户口%d｜驻军%d" % [
		String(loc.get("name", town_id)),
		String(loc.get("type", "")),
		String(kingdom.get("name", loc.get("kingdom_id", ""))),
		int(loc.get("households", 0)),
		World.get_location_garrison_total(town_id)
	]
	header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	header_label.add_theme_font_size_override("font_size", 14)

	var detail_btn = page._make_button("详细")
	detail_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		_show_location_detail(page, town_id)
	)

	var locate_btn = page._make_button("定位")
	locate_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		page.emit_signal("action_requested", &"locate_location", {"location_id": town_id})
	)

	entry.set_header([header_label, detail_btn, locate_btn])

	# 收集该城镇的村庄（使用 nearby_town_id 字段）
	var has_villages = false
	for loc_id in World.state.locations.keys():
		var village: Dictionary = World.get_location(String(loc_id))
		if String(village.get("type", "")) == "village" and String(village.get("nearby_town_id", "")) == town_id:
			has_villages = true
			var v_kingdom: Dictionary = World.get_kingdom(String(village.get("kingdom_id", "")))
			var v_text = "└ %s｜%s｜王国：%s｜户口%d｜驻军%d" % [
				String(village.get("name", loc_id)),
				String(village.get("type", "")),
				String(v_kingdom.get("name", village.get("kingdom_id", ""))),
				int(village.get("households", 0)),
				World.get_location_garrison_total(String(village.get("id", "")))
			]
			var v_id = String(loc_id)
			# 村庄子条目：文本 + 详细 + 定位
			var v_row_panel = PanelContainer.new()
			var vp_style = StyleBoxFlat.new()
			vp_style.bg_color = Color(0.13, 0.086, 0.059, 0.7)
			vp_style.border_color = Color(0.463, 0.314, 0.169, 0.5)
			vp_style.set_border_width_all(1)
			vp_style.set_corner_radius_all(4)
			vp_style.content_margin_left = 10.0
			vp_style.content_margin_top = 4.0
			vp_style.content_margin_right = 10.0
			vp_style.content_margin_bottom = 4.0
			v_row_panel.add_theme_stylebox_override("panel", vp_style)
			entry.add_detail(v_row_panel)

			var v_hbox = HBoxContainer.new()
			v_hbox.add_theme_constant_override("separation", 8)
			v_row_panel.add_child(v_hbox)

			var v_label = Label.new()
			v_label.text = v_text
			v_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			v_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v_label.add_theme_color_override("font_color", Color("c8b896"))
			v_label.add_theme_font_size_override("font_size", 13)
			v_hbox.add_child(v_label)

			var v_detail_btn = page._make_button("详细")
			v_detail_btn.pressed.connect(func():
				page._play_ui_sound("ui_click")
				_show_location_detail(page, v_id)
			)
			v_hbox.add_child(v_detail_btn)

			var v_locate_btn = page._make_button("定位")
			v_locate_btn.pressed.connect(func():
				page._play_ui_sound("ui_click")
				page.emit_signal("action_requested", &"locate_location", {"location_id": v_id})
			)
			v_hbox.add_child(v_locate_btn)

	if not has_villages:
		var no_village = Label.new()
		no_village.text = "  （无附属村庄）"
		no_village.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
		no_village.add_theme_font_size_override("font_size", 12)
		entry.add_detail(no_village)
		entry.set_expandable(false)

	parent.add_child(entry)


# ============================================================
# 地点详情弹窗
# ============================================================


static func _show_location_detail(page: Control, location_id: String) -> void:
	_remove_detail_overlay(page)
	var loc: Dictionary = World.get_location(location_id)
	var kingdom: Dictionary = World.get_kingdom(String(loc.get("kingdom_id", "")))
	var parent_town: Dictionary = World.get_location(String(loc.get("nearby_town_id", "")))
	var detail: Dictionary = loc.get("detail", {})

	# 创建半透明遮罩
	var overlay_dim = ColorRect.new()
	overlay_dim.color = Color(0, 0, 0, 0.5)
	overlay_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay_dim.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			_remove_detail_overlay(page)
	)
	page.add_child(overlay_dim)

	# 详情面板
	var detail_overlay = PanelContainer.new()
	detail_overlay.set_anchors_preset(Control.PRESET_CENTER)
	detail_overlay.offset_left = -320
	detail_overlay.offset_top = -260
	detail_overlay.offset_right = 320
	detail_overlay.offset_bottom = 260
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.086, 0.059, 0.98)
	style.border_color = Color(0.608, 0.427, 0.208, 1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 20.0
	style.content_margin_top = 16.0
	style.content_margin_right = 20.0
	style.content_margin_bottom = 16.0
	detail_overlay.add_theme_stylebox_override("panel", style)
	page.add_child(detail_overlay)
	page.set_meta("_detail_overlay", detail_overlay)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	detail_overlay.add_child(vbox)

	# 标题行
	var header = HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	vbox.add_child(header)
	var title = Label.new()
	title.text = "地点详情｜%s" % String(loc.get("name", location_id))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	header.add_child(title)
	var close_btn = page._make_button("关闭")
	close_btn.pressed.connect(func():
		_remove_detail_overlay(page)
	)
	header.add_child(close_btn)

	# 地点图片
	var image_path: String = String(loc.get("image", ""))
	if image_path == "":
		image_path = "res://assets/locations/%s.png" % location_id
	var icon = TextureRect.new()
	icon.custom_minimum_size = Vector2(200, 120)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if image_path != "" and ResourceLoader.exists(image_path):
		icon.texture = load(image_path)
	else:
		icon.texture = null
	vbox.add_child(icon)

	# 详细信息
	var info_text = "名称：%s\n类型：%s\n王国：%s\n隶属城镇：%s\n户口：%d\n驻军：%d\n市场库存：%s\n标签：%s" % [
		String(loc.get("name", location_id)),
		String(loc.get("type", "")),
		String(kingdom.get("name", loc.get("kingdom_id", ""))),
		String(parent_town.get("name", loc.get("nearby_town_id", "无"))),
		int(loc.get("households", 0)),
		World.get_location_garrison_total(location_id),
		FormatUtils.format_goods_dict(loc.get("market_goods", {})),
		"、".join(loc.get("tags", []))
	]
	var info_label = Label.new()
	info_label.text = info_text
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.add_theme_color_override("font_color", Color("c8b896"))
	info_label.add_theme_font_size_override("font_size", 14)
	vbox.add_child(info_label)

	# detail 字段中的描述
	if detail is Dictionary and not detail.is_empty():
		var desc_parts: Array[String] = []
		if String(detail.get("terrain", "")) != "":
			desc_parts.append("地形：%s" % String(detail.get("terrain", "")))
		var spec = detail.get("specialty", "")
		if spec is Array:
			if not spec.is_empty():
				desc_parts.append("特产：%s" % "、".join(spec))
		elif spec is String and spec != "":
			desc_parts.append("特产：%s" % spec)
		if String(detail.get("public_order", "")) != "":
			desc_parts.append("治安：%s" % String(detail.get("public_order", "")))
		if String(detail.get("note", "")) != "":
			desc_parts.append("备注：%s" % String(detail.get("note", "")))
		if not desc_parts.is_empty():
			var desc_label = Label.new()
			desc_label.text = "\n".join(desc_parts)
			desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			desc_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
			desc_label.add_theme_font_size_override("font_size", 13)
			vbox.add_child(desc_label)

	# 操作按钮行
	var btn_row = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 8)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_row)

	var locate_btn = page._make_button("定位")
	locate_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		_remove_detail_overlay(page)
		page.emit_signal("action_requested", &"locate_location", {"location_id": location_id})
	)
	btn_row.add_child(locate_btn)

	var back_btn = page._make_button("返回列表")
	back_btn.pressed.connect(func():
		page._play_ui_sound("ui_back")
		_remove_detail_overlay(page)
	)
	btn_row.add_child(back_btn)

	# 场景交互按钮行
	var loc_type: String = String(loc.get("type", ""))
	var scene_btn_row = HBoxContainer.new()
	scene_btn_row.add_theme_constant_override("separation", 8)
	scene_btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(scene_btn_row)

	# 玩家住宅按钮（城镇/村庄均可）
	if loc_type == "town" or loc_type == "village":
		var home_btn = page._make_button("玩家住宅")
		home_btn.pressed.connect(func():
			page._play_ui_sound("ui_click")
			_show_player_home(page, location_id)
		)
		scene_btn_row.add_child(home_btn)

	# 村庄专属按钮
	if loc_type == "village":
		var recruit_btn = page._make_button("村庄招募")
		recruit_btn.pressed.connect(func():
			page._play_ui_sound("ui_click")
			_show_soldier_recruit(page, location_id)
		)
		scene_btn_row.add_child(recruit_btn)

		var prod_btn = page._make_button("村庄资源点")
		prod_btn.pressed.connect(func():
			page._play_ui_sound("ui_click")
			_show_village_production(page, location_id)
		)
		scene_btn_row.add_child(prod_btn)

		var pet_btn = page._make_button("村野抓宠")
		pet_btn.pressed.connect(func():
			page._play_ui_sound("ui_click")
			page.emit_signal("action_requested", &"pet_capture", {"location_id": location_id})
		)
		scene_btn_row.add_child(pet_btn)

	# 地点管理按钮
	var manage_btn = page._make_button("地点管理")
	manage_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		page.emit_signal("action_requested", &"location_service", {"location_id": location_id})
	)
	scene_btn_row.add_child(manage_btn)

	# 拜访NPC按钮（所有地点类型）
	var npc_btn = page._make_button("拜访NPC")
	var is_tavern = String(loc.get("type", "")) == "tavern"
	npc_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		_show_npc_residence(page, location_id, is_tavern)
	)
	scene_btn_row.add_child(npc_btn)



static func _remove_detail_overlay(page: Control) -> void:
	var detail_overlay = page.get_meta("_detail_overlay") if page.has_meta("_detail_overlay") else null
	if detail_overlay != null:
		# 同时移除遮罩
		if detail_overlay.get_parent() != null:
			for child in detail_overlay.get_parent().get_children():
				if child is ColorRect:
					child.queue_free()
			detail_overlay.queue_free()
		page.remove_meta("_detail_overlay")


# ============================================================
# 场景交互 - 共用弹窗辅助
# ============================================================



static func _make_scene_popup(page: Control, title_text: String, size: Vector2 = Vector2(520, 480)) -> VBoxContainer:
	_remove_scene_popup(page)

	# 半透明遮罩
	var overlay_dim = ColorRect.new()
	overlay_dim.color = Color(0.035, 0.027, 0.021, 0.88)
	overlay_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay_dim.name = "_scene_popup_dim"
	overlay_dim.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			_remove_scene_popup(page)
	)
	page.add_child(overlay_dim)

	# 面板
	var popup = PanelContainer.new()
	popup.set_anchors_preset(Control.PRESET_CENTER)
	popup.offset_left = -size.x / 2
	popup.offset_top = -size.y / 2
	popup.offset_right = size.x / 2
	popup.offset_bottom = size.y / 2
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.086, 0.059, 0.95)
	style.border_color = Color(0.608, 0.427, 0.208, 1)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 20.0
	style.content_margin_top = 16.0
	style.content_margin_right = 20.0
	style.content_margin_bottom = 16.0
	popup.add_theme_stylebox_override("panel", style)
	page.add_child(popup)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	popup.add_child(vbox)

	# 标题行
	var header = HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	vbox.add_child(header)
	var title = Label.new()
	title.text = title_text
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	header.add_child(title)
	var close_btn = page._make_button("关闭")
	close_btn.pressed.connect(_close_popup_and_return_to_location.bind(page))
	header.add_child(close_btn)

	page.set_meta("_scene_popup", popup)

	return vbox



static func _close_popup_and_return_to_location(page: Control) -> void:
	"""弹窗关闭按钮：移除弹窗，然后关闭 IntelPage（由 game_shell 统一处理返回地点）。"""
	_remove_scene_popup(page)
	page.emit_signal("close_requested")


static func _remove_scene_popup(page: Control) -> void:
	var popup = page.get_meta("_scene_popup", null) if page.has_meta("_scene_popup") else null
	if popup != null:
		if popup.get_parent() != null:
			for child in popup.get_parent().get_children():
				if child is ColorRect and child.name == "_scene_popup_dim":
					child.queue_free()
		popup.queue_free()
		page.remove_meta("_scene_popup")



static func _make_section_label(page: Control, text: String, parent: Control) -> Label:
	var label = Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	label.add_theme_font_size_override("font_size", 14)
	parent.add_child(label)
	return label



static func _make_title_label(page: Control, text: String, parent: Control) -> Label:
	var label = Label.new()
	label.text = text
	label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	label.add_theme_font_size_override("font_size", 16)
	parent.add_child(label)
	return label


# ============================================================
# 场景交互 - 玩家住宅
# ============================================================


static func _show_player_home(page: Control, location_id: String) -> void:
	var loc: Dictionary = World.get_location(location_id)
	var loc_name: String = String(loc.get("name", location_id))
	var vbox = _make_scene_popup(page, "玩家住宅｜%s" % loc_name, Vector2(440, 440))

	# 检查是否有住宅
	if World.has_method("player_has_home_here") and World.player_has_home_here():
		_show_home_management(page, location_id, vbox)
	else:
		_show_home_purchase(page, location_id, vbox)



static func _show_home_purchase(page: Control, location_id: String, vbox: VBoxContainer) -> void:
	var prompt = _make_section_label(page, "此地尚无您的住宅。\n是否花费300金币购入住宅？", vbox)

	var btn_row = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_row)

	var buy_btn = page._make_button("购入住宅")
	buy_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		if World.has_method("buy_home_here"):
			World.buy_home_here()
		_remove_scene_popup(page)
		# 重新打开以刷新状态
		_show_player_home(page, location_id)
	)
	btn_row.add_child(buy_btn)

	var leave_btn = page._make_button("离开")
	leave_btn.pressed.connect(func():
		page._play_ui_sound("ui_back")
		_remove_scene_popup(page)
	)
	btn_row.add_child(leave_btn)



static func _show_home_management(page: Control, location_id: String, vbox: VBoxContainer) -> void:
	var loc: Dictionary = World.get_location(location_id)
	var loc_name: String = String(loc.get("name", location_id))
	var family: Dictionary = World.get_player_family()
	var resources: Dictionary = family.get("resources", {})
	var personal_money: int = World.get_player_carried_money()
	var family_money: int = int(resources.get("money", 0))
	var family_food: int = int(resources.get("food", 0))
	var family_grain: int = int(resources.get("grain", 0))

	# 获取住宅存储
	var home_storage: Dictionary = {"money": 0, "food": 0, "grain": 0}
	if World.has_method("get_player_home_location"):
		var home_loc: Dictionary = World.get_player_home_location()
		if home_loc.is_empty() or String(home_loc.get("id", location_id)) == location_id:
			var player_homes: Dictionary = _get_player_homes()
			if player_homes.has(location_id):
				var home: Dictionary = player_homes[location_id]
				home_storage = home.get("storage", home_storage)

	var home_money: int = int(home_storage.get("money", 0))
	var home_food: int = int(home_storage.get("food", 0))
	var home_grain: int = int(home_storage.get("grain", 0))

	# 显示资源信息
	_make_title_label(page, "资源总览", vbox)
	var info_text = "所在地：%s\n个人金币：%d\n家族资金：%d\n家族粮食：%d\n家族谷物：%d\n本宅存钱：%d\n本宅存粮：%d" % [
		loc_name, personal_money, family_money, family_food, family_grain,
		home_money, home_food + home_grain
	]
	_make_section_label(page, info_text, vbox)

	# 金币操作
	_make_title_label(page, "金币操作", vbox)
	var money_row = HBoxContainer.new()
	money_row.add_theme_constant_override("separation", 8)
	money_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(money_row)

	var deposit_money_btn = page._make_button("存入100金币")
	deposit_money_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		if World.has_method("transfer_between_home"):
			World.transfer_between_home("money", 100, true)
		_remove_scene_popup(page)
		_show_player_home(page, location_id)
	)
	money_row.add_child(deposit_money_btn)

	var withdraw_money_btn = page._make_button("取出100金币")
	withdraw_money_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		if World.has_method("transfer_between_home"):
			World.transfer_between_home("money", 100, false)
		_remove_scene_popup(page)
		_show_player_home(page, location_id)
	)
	money_row.add_child(withdraw_money_btn)

	# 粮食操作
	_make_title_label(page, "粮食操作", vbox)
	var food_row = HBoxContainer.new()
	food_row.add_theme_constant_override("separation", 8)
	food_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(food_row)

	var deposit_food_btn = page._make_button("存入100粮食")
	deposit_food_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		if World.has_method("transfer_between_home"):
			World.transfer_between_home("food", 100, true)
		_remove_scene_popup(page)
		_show_player_home(page, location_id)
	)
	food_row.add_child(deposit_food_btn)

	var withdraw_food_btn = page._make_button("取出100粮食")
	withdraw_food_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		if World.has_method("transfer_between_home"):
			World.transfer_between_home("food", 100, false)
		_remove_scene_popup(page)
		_show_player_home(page, location_id)
	)
	food_row.add_child(withdraw_food_btn)


# ============================================================
# 场景交互 - 村庄招募
# ============================================================


static func _show_soldier_recruit(page: Control, location_id: String) -> void:
	var loc: Dictionary = World.get_location(location_id)
	var loc_name: String = String(loc.get("name", location_id))
	var households: int = int(loc.get("households", 0))
	var vbox = _make_scene_popup(page, "村庄招募｜%s" % loc_name, Vector2(460, 380))

	# 招募规则说明
	var cfg: Dictionary = {}
	if World.state != null and World.state.soldier_config is Dictionary:
		cfg = World.state.soldier_config.get("recruit", {})
	var cost_per: int = int(cfg.get("village_recruit_cost", 18))
	var hh_per: int = int(cfg.get("households_per_soldier", 1))

	_make_section_label(page, "地点：%s\n招募规则：每名士兵消耗%d金币、%d户村庄户口\n当前村庄户口：%d" % [
		loc_name, cost_per, hh_per, households
	], vbox)

	# SpinBox 选择数量
	var spin_row = HBoxContainer.new()
	spin_row.add_theme_constant_override("separation", 8)
	spin_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(spin_row)

	var spin_label = Label.new()
	spin_label.text = "招募数量："
	spin_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	spin_label.add_theme_font_size_override("font_size", 14)
	spin_row.add_child(spin_label)

	var spin_box = SpinBox.new()
	spin_box.min_value = 1
	spin_box.max_value = min(100, households)
	spin_box.value = min(1, min(100, households))
	spin_box.step = 1
	spin_box.custom_minimum_size = Vector2(100, 0)
	spin_row.add_child(spin_box)

	# 费用预览
	var cost_preview = Label.new()
	cost_preview.text = "预计花费：%d金币，消耗%d户口" % [
		int(spin_box.value) * cost_per, int(spin_box.value) * hh_per
	]
	cost_preview.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	cost_preview.add_theme_font_size_override("font_size", 13)
	vbox.add_child(cost_preview)
	spin_box.value_changed.connect(func(val):
		cost_preview.text = "预计花费：%d金币，消耗%d户口" % [
			int(val) * cost_per, int(val) * hh_per
		]
	)

	# 操作按钮
	var btn_row = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_row)

	var recruit_btn = page._make_button("招募")
	recruit_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		var amount: int = int(spin_box.value)
		if World.has_method("recruit_soldiers_from_current_village"):
			World.recruit_soldiers_from_current_village(amount)
		elif World.has_method("recruit_soldiers"):
			World.recruit_soldiers(amount)
		_remove_scene_popup(page)
		_show_soldier_recruit(page, location_id)
	)
	btn_row.add_child(recruit_btn)

	var team_btn = page._make_button("查看队伍")
	team_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		_remove_scene_popup(page)
		page.emit_signal("action_requested", &"team", {})
	)
	btn_row.add_child(team_btn)


# ============================================================
# 场景交互 - 村管议产
# ============================================================


static func _show_village_production(page: Control, location_id: String) -> void:
	var loc: Dictionary = World.get_location(location_id)
	var loc_name: String = String(loc.get("name", location_id))
	var vbox = _make_scene_popup(page, "村管议产｜%s" % loc_name, Vector2(620, 540))

	# 权限检查
	var can_manage = false
	if World.has_method("can_manage_location"):
		can_manage = World.can_manage_location(location_id)

	if not can_manage:
		var perm_label = Label.new()
		perm_label.text = "（您无权调整该村庄的产出策略）"
		perm_label.add_theme_color_override("font_color", Color(0.8, 0.3, 0.3, 1))
		perm_label.add_theme_font_size_override("font_size", 13)
		vbox.add_child(perm_label)

	_make_section_label(page, "拖动滑条调整各资源产出权重，保存时自动归一化为100%。", vbox)

	# 获取 production_profile
	var profile = loc.get("production_profile", {})
	var resources = profile.get("resources", [])

	if resources.is_empty():
		_make_section_label(page, "该村庄暂无产出配置。", vbox)
		return

	# 滚动区域
	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	var list_vbox = VBoxContainer.new()
	list_vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(list_vbox)

	var households = int(loc.get("households", 0))
	var slider_refs: Array[Dictionary] = []

	for i in range(resources.size()):
		var entry = resources[i] as Dictionary
		var res_id = String(entry.get("id", ""))
		var res_name = String(entry.get("name", res_id))
		var category = String(entry.get("category", ""))
		var weight = int(entry.get("weight", 0))

		# 从物品配置获取 yield
		var item_data = World.get_item(res_id)
		var yield_per_household = float(item_data.get("monthly_yield", 1.0)) if not item_data.is_empty() else 1.0
		var estimated = int(households * weight / 100.0 * yield_per_household)

		# 行面板
		var row_panel = PanelContainer.new()
		var row_style = StyleBoxFlat.new()
		row_style.bg_color = Color(0.13, 0.086, 0.059, 0.7)
		row_style.border_color = Color(0.463, 0.314, 0.169, 0.5)
		row_style.set_border_width_all(1)
		row_style.set_corner_radius_all(4)
		row_style.content_margin_left = 10.0
		row_style.content_margin_top = 6.0
		row_style.content_margin_right = 10.0
		row_style.content_margin_bottom = 6.0
		row_panel.add_theme_stylebox_override("panel", row_style)
		list_vbox.add_child(row_panel)

		var row_vbox = VBoxContainer.new()
		row_vbox.add_theme_constant_override("separation", 4)
		row_panel.add_child(row_vbox)

		# 第一行：名称 + 类别 + 权重 + 预计产量
		var header_hbox = HBoxContainer.new()
		header_hbox.add_theme_constant_override("separation", 8)
		row_vbox.add_child(header_hbox)

		var name_label = Label.new()
		var cat_text = "食物" if category == "food" else "原材料"
		name_label.text = "%s｜%s" % [res_name, cat_text]
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		name_label.add_theme_font_size_override("font_size", 14)
		header_hbox.add_child(name_label)

		var info_label = Label.new()
		info_label.text = "权重:%d%%  预计月产:%d" % [weight, estimated]
		info_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
		info_label.add_theme_font_size_override("font_size", 13)
		header_hbox.add_child(info_label)

		# 第二行：HSlider
		var slider = HSlider.new()
		slider.min_value = 0
		slider.max_value = 100
		slider.value = weight
		slider.step = 1
		slider.custom_minimum_size = Vector2(300, 24)
		slider.editable = can_manage
		row_vbox.add_child(slider)

		slider_refs.append({
			"slider": slider,
			"entry": entry,
			"info_label": info_label,
			"category": category,
			"yield_per_household": yield_per_household
		})

		# 滑条变化时更新标签
		var captured_entry = entry
		var captured_info = info_label
		var captured_cat = category
		var captured_yield = yield_per_household
		slider.value_changed.connect(func(new_val: float):
			if not can_manage:
				return
			captured_entry["weight"] = int(new_val)
			var est = int(households * int(new_val) / 100.0 * captured_yield)
			var cat_t = "食物" if captured_cat == "food" else "原材料"
			captured_info.text = "权重:%d%%  预计月产:%d" % [int(new_val), est]
		)

	# 保存按钮（仅 can_manage 时可用）
	var save_btn = page._make_button("保存调整")
	save_btn.disabled = not can_manage
	save_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		# 归一化权重
		var total = 0
		for e in resources:
			total += int(e.get("weight", 0))
		if total != 100 and total > 0:
			for e in resources:
				e["weight"] = int(round(int(e.get("weight", 0)) * 100.0 / total))
			# 处理舍入误差
			var new_total = 0
			for e in resources:
				new_total += int(e.get("weight", 0))
			if new_total != 100 and resources.size() > 0:
				var diff = 100 - new_total
				resources[0]["weight"] = int(resources[0].get("weight", 0)) + diff
		World.state.locations[location_id]["production_profile"] = profile
		EventBus.world_state_changed.emit()
		_remove_scene_popup(page)
		_show_village_production(page, location_id)
	)
	vbox.add_child(save_btn)



static func _adjust_production_policy_fallback(page: Control, location_id: String, item_id: String, delta: int) -> void:
	# 如果 World 没有 adjust_village_raw_output 方法，直接修改 location 的 production_policy
	if not World.state.locations.has(location_id):
		return
	var loc: Dictionary = World.state.locations[location_id]
	var policy: Dictionary = loc.get("production_policy", {})
	var current: float = float(policy.get(item_id, float(loc.get("raw_outputs", {}).get(item_id, 1))))
	policy[item_id] = max(0.1, current + float(delta))
	loc["production_policy"] = policy
	World.state.locations[location_id] = loc
	if World.has_method("world_state_changed"):
		World.world_state_changed.emit()


# ============================================================
# 场景交互 - NPC拜访
# ============================================================


static func _show_npc_residence(page: Control, location_id: String, tavern_only: bool) -> void:
	var loc: Dictionary = World.get_location(location_id)
	var loc_name: String = String(loc.get("name", location_id))
	var scene_id: String = "tavern" if tavern_only else "residence"
	var vbox = _make_scene_popup(page, "拜访NPC｜%s" % loc_name, Vector2(480, 500))

	# 等待时间设置
	_make_title_label(page, "等待时间", vbox)
	var wait_row = HBoxContainer.new()
	wait_row.add_theme_constant_override("separation", 8)
	wait_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(wait_row)

	var wait_label = Label.new()
	wait_label.text = "等待小时数："
	wait_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	wait_label.add_theme_font_size_override("font_size", 14)
	wait_row.add_child(wait_label)

	var wait_spin = SpinBox.new()
	wait_spin.min_value = 1
	wait_spin.max_value = 24
	wait_spin.value = 1
	wait_spin.step = 1
	wait_spin.custom_minimum_size = Vector2(100, 0)
	wait_row.add_child(wait_spin)

	var wait_btn = page._make_button("等待指定小时")
	wait_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		var hours: int = int(wait_spin.value)
		if World.has_method("advance_time"):
			World.advance_time(hours)
		_remove_scene_popup(page)
		_show_npc_residence(page, location_id, tavern_only)
	)
	wait_row.add_child(wait_btn)

	# NPC列表
	_make_title_label(page, "在此处的NPC", vbox)
	var npcs: Array = []
	if World.has_method("get_npcs_at_scene"):
		npcs = World.get_npcs_at_scene(location_id, scene_id)

	if npcs.is_empty():
		_make_section_label(page, "当前没有NPC在此处。尝试等待一段时间后再来。", vbox)
		return

	var scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	var npc_list = VBoxContainer.new()
	npc_list.add_theme_constant_override("separation", 4)
	scroll.add_child(npc_list)

	for npc in npcs:
		var npc_id: String = String(npc.get("id", ""))
		var npc_name: String = String(npc.get("name", npc_id))
		var npc_role: String = String(npc.get("role", ""))

		var row = PanelContainer.new()
		var row_style = StyleBoxFlat.new()
		row_style.bg_color = Color(0.13, 0.086, 0.059, 0.7)
		row_style.border_color = Color(0.463, 0.314, 0.169, 0.5)
		row_style.set_border_width_all(1)
		row_style.set_corner_radius_all(4)
		row_style.content_margin_left = 10.0
		row_style.content_margin_top = 6.0
		row_style.content_margin_right = 10.0
		row_style.content_margin_bottom = 6.0
		row.add_theme_stylebox_override("panel", row_style)
		npc_list.add_child(row)

		var row_hbox = HBoxContainer.new()
		row_hbox.add_theme_constant_override("separation", 8)
		row.add_child(row_hbox)

		var npc_label = Label.new()
		npc_label.text = "%s｜%s" % [npc_name, npc_role]
		npc_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		npc_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
		npc_label.add_theme_font_size_override("font_size", 13)
		row_hbox.add_child(npc_label)

		var captured_npc_id = npc_id
		var talk_btn = page._make_button("交谈")
		talk_btn.pressed.connect(func():
			page._play_ui_sound("ui_click")
			_remove_scene_popup(page)
			page.emit_signal("action_requested", &"character", {"npc_id": captured_npc_id})
		)
		row_hbox.add_child(talk_btn)


# ============================================================
# 商品百科
# ============================================================
