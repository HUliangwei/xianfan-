class_name LocationGarrisonController
extends RefCounted

## 地点驻军界面控制器
## 在 popup 内渲染，page 参数为内容 VBoxContainer。
## 简化版：左侧地点驻军，右侧玩家队伍士兵，支持调入/调出。


static func render(page: Control, location_id: String) -> void:
	var loc: Dictionary = World.get_location(location_id)
	if loc.is_empty():
		_add_label(page, "地点不存在或数据为空。")
		return

	var loc_name: String = String(loc.get("name", location_id))
	var can_manage: bool = World.can_manage_location(location_id)

	var garrison_total: int = World.get_location_garrison_total(location_id)
	var garrison_capacity: int = World.get_location_garrison_capacity(location_id)
	var loc_garrison = loc.get("garrison", {})
	var soldiers: Dictionary = {}
	if loc_garrison is Dictionary:
		soldiers = loc_garrison.get("soldiers", {})

	# ---- 概览 ----
	var overview_panel = _make_panel()
	page.add_child(overview_panel)
	var ov_vbox = VBoxContainer.new()
	ov_vbox.add_theme_constant_override("separation", 6)
	overview_panel.add_child(ov_vbox)
	ov_vbox.add_child(_make_title_label("【%s驻军】" % loc_name))
	ov_vbox.add_child(_make_desc_label("总兵力：%d / %d" % [garrison_total, garrison_capacity]))
	ov_vbox.add_child(_make_desc_label("管理权限：%s" % ("有" if can_manage else "无")))

	if not can_manage:
		ov_vbox.add_child(_make_desc_label("（无管理权限，驻军为只读）"))

	# ---- 两列布局 ----
	var columns = HBoxContainer.new()
	columns.add_theme_constant_override("separation", 12)
	page.add_child(columns)

	# 左侧：地点驻军
	var left_panel = _make_panel()
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(left_panel)
	var left_vbox = VBoxContainer.new()
	left_vbox.add_theme_constant_override("separation", 6)
	left_panel.add_child(left_vbox)
	left_vbox.add_child(_make_title_label("地点驻军"))

	if soldiers.is_empty():
		left_vbox.add_child(_make_desc_label("（无驻军）"))
	else:
		for s_type in soldiers.keys():
			var s_amount: int = int(soldiers[s_type])
			var entry = _make_entry()
			entry.set_header_text("%s：%d" % [String(s_type), s_amount])
			if can_manage:
				var btn_row = HBoxContainer.new()
				btn_row.add_theme_constant_override("separation", 6)
				var transfer_out_btn = _make_button("调出")
				var captured_type: String = String(s_type)
				transfer_out_btn.pressed.connect(func():
					_garrison_out(location_id, captured_type, 1)
				)
				btn_row.add_child(transfer_out_btn)
				entry.add_detail(btn_row)
			else:
				entry.set_expandable(false)
			left_vbox.add_child(entry)

	# 右侧：玩家队伍士兵
	var right_panel = _make_panel()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(right_panel)
	var right_vbox = VBoxContainer.new()
	right_vbox.add_theme_constant_override("separation", 6)
	right_panel.add_child(right_vbox)
	right_vbox.add_child(_make_title_label("玩家队伍"))

	var player_npc: Dictionary = World.get_npc("player_001")
	var player_soldiers: Dictionary = player_npc.get("soldiers", {})
	var player_total: int = 0

	if player_soldiers.is_empty():
		right_vbox.add_child(_make_desc_label("（无士兵）"))
	else:
		for ps_type in player_soldiers.keys():
			var ps_amount: int = int(player_soldiers[ps_type])
			player_total += ps_amount
			var entry = _make_entry()
			entry.set_header_text("%s：%d" % [String(ps_type), ps_amount])
			if can_manage:
				var btn_row = HBoxContainer.new()
				btn_row.add_theme_constant_override("separation", 6)
				var transfer_in_btn = _make_button("调入")
				var captured_ps_type: String = String(ps_type)
				transfer_in_btn.pressed.connect(func():
					_garrison_in(location_id, captured_ps_type, 1)
				)
				btn_row.add_child(transfer_in_btn)
				entry.add_detail(btn_row)
			else:
				entry.set_expandable(false)
			right_vbox.add_child(entry)

	right_vbox.add_child(_make_desc_label("玩家兵力合计：%d" % player_total))


# ============================================================
# 驻军调入/调出逻辑
# ============================================================
# TODO(location-services): 下沉到 scripts/military/garrison/location_garrison_service.gd。
# UI controller 目前保留历史写操作，后续只调用业务 service。

static func _garrison_out(location_id: String, soldier_type: String, amount: int) -> void:
	var loc: Dictionary = World.get_location(location_id)
	if loc.is_empty():
		return
	var garrison = loc.get("garrison", {})
	if not (garrison is Dictionary):
		return
	var soldiers: Dictionary = garrison.get("soldiers", {})
	var current: int = int(soldiers.get(soldier_type, 0))
	if current < amount:
		return
	soldiers[soldier_type] = current - amount
	garrison["soldiers"] = soldiers
	loc["garrison"] = garrison
	World.state.locations[location_id] = loc
	# 增加到玩家队伍
	var player_npc: Dictionary = World.get_npc("player_001")
	var player_soldiers: Dictionary = player_npc.get("soldiers", {})
	player_soldiers[soldier_type] = int(player_soldiers.get(soldier_type, 0)) + amount
	player_npc["soldiers"] = player_soldiers
	EventBus.world_state_changed.emit()


static func _garrison_in(location_id: String, soldier_type: String, amount: int) -> void:
	# 从玩家队伍调入地点驻军
	var player_npc: Dictionary = World.get_npc("player_001")
	var player_soldiers: Dictionary = player_npc.get("soldiers", {})
	var current: int = int(player_soldiers.get(soldier_type, 0))
	if current < amount:
		return
	player_soldiers[soldier_type] = current - amount
	player_npc["soldiers"] = player_soldiers

	var loc: Dictionary = World.get_location(location_id)
	if loc.is_empty():
		return
	var garrison = loc.get("garrison", {})
	if not (garrison is Dictionary):
		garrison = {"soldiers": {}, "max_capacity": 100}
	var soldiers: Dictionary = garrison.get("soldiers", {})
	soldiers[soldier_type] = int(soldiers.get(soldier_type, 0)) + amount
	garrison["soldiers"] = soldiers
	loc["garrison"] = garrison
	World.state.locations[location_id] = loc
	EventBus.world_state_changed.emit()


# ============================================================
# 辅助函数
# ============================================================

static func _make_entry() -> ExpandableEntry:
	var entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
	var entry: ExpandableEntry = entry_scene.instantiate() as ExpandableEntry
	return entry


static func _make_panel() -> PanelContainer:
	var panel = PanelContainer.new()
	var style = StyleBoxFlat.new()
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


static func _make_title_label(text: String) -> Label:
	var label = Label.new()
	label.text = text
	label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	label.add_theme_font_size_override("font_size", 15)
	return label


static func _make_desc_label(text: String) -> Label:
	var label = Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color("c8b896"))
	label.add_theme_font_size_override("font_size", 13)
	return label


static func _make_button(text: String) -> Button:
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


static func _add_label(parent: Control, text: String) -> void:
	var label = Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
	label.add_theme_font_size_override("font_size", 13)
	parent.add_child(label)
