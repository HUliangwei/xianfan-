class_name LocationWarehouseController
extends RefCounted

## 地点仓库界面控制器
## 在 popup 内渲染，page 参数为内容 VBoxContainer。
## 简化版：左列地点仓库，右列玩家随行物品及个人资金。


static func render(page: Control, location_id: String) -> void:
	var loc: Dictionary = World.get_location(location_id)
	if loc.is_empty():
		_add_label(page, "地点不存在或数据为空。")
		return

	var loc_name: String = String(loc.get("name", location_id))
	var can_manage: bool = World.can_manage_location(location_id)

	var wh: Dictionary = World.get_location_warehouse(location_id)
	var treasury: int = World.get_location_treasury(location_id)

	# ---- 概览 ----
	var overview_panel = _make_panel()
	page.add_child(overview_panel)
	var ov_vbox = VBoxContainer.new()
	ov_vbox.add_theme_constant_override("separation", 6)
	overview_panel.add_child(ov_vbox)
	ov_vbox.add_child(_make_title_label("【%s仓库】" % loc_name))
	ov_vbox.add_child(_make_desc_label("金库：%d金币" % treasury))
	ov_vbox.add_child(_make_desc_label("管理权限：%s" % ("有" if can_manage else "无")))

	# ---- 两列布局 ----
	var columns = HBoxContainer.new()
	columns.add_theme_constant_override("separation", 12)
	page.add_child(columns)

	# 左列：地点仓库
	var left_panel = _make_panel()
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(left_panel)
	var left_vbox = VBoxContainer.new()
	left_vbox.add_theme_constant_override("separation", 6)
	left_panel.add_child(left_vbox)
	left_vbox.add_child(_make_title_label("地点仓库"))

	if wh.is_empty():
		left_vbox.add_child(_make_desc_label("（空）"))
	else:
		for item_id in wh.keys():
			var item: Dictionary = World.get_item(String(item_id))
			var item_name: String = String(item.get("name", item_id))
			var item_amount: int = int(wh[item_id])

			var entry = _make_entry()
			entry.set_header_text("%s x %d" % [item_name, item_amount])
			if can_manage:
				var btn_row = HBoxContainer.new()
				btn_row.add_theme_constant_override("separation", 6)
				var transfer_out_btn = _make_button("转出")
				var captured_item_id: String = String(item_id)
				var captured_amount: int = item_amount
				transfer_out_btn.pressed.connect(func():
					_transfer_out(location_id, captured_item_id, 1)
				)
				btn_row.add_child(transfer_out_btn)
				entry.add_detail(btn_row)
			else:
				entry.set_expandable(false)
			left_vbox.add_child(entry)

	# 右列：玩家随行物品和个人资金
	var right_panel = _make_panel()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(right_panel)
	var right_vbox = VBoxContainer.new()
	right_vbox.add_theme_constant_override("separation", 6)
	right_panel.add_child(right_vbox)
	right_vbox.add_child(_make_title_label("玩家物品"))

	var player_money: int = World.get_player_carried_money()
	var player_npc: Dictionary = World.get_npc("player_001")
	var player_inventory: Dictionary = player_npc.get("inventory", {})

	right_vbox.add_child(_make_desc_label("个人资金：%d金币" % player_money))

	if player_inventory.is_empty():
		right_vbox.add_child(_make_desc_label("（无随身物品）"))
	else:
		for p_item_id in player_inventory.keys():
			var p_item: Dictionary = World.get_item(String(p_item_id))
			var p_name: String = String(p_item.get("name", p_item_id))
			var p_amount: int = int(player_inventory[p_item_id])

			var entry = _make_entry()
			entry.set_header_text("%s x %d" % [p_name, p_amount])
			if can_manage:
				var btn_row = HBoxContainer.new()
				btn_row.add_theme_constant_override("separation", 6)
				var transfer_in_btn = _make_button("转入")
				var captured_loc_id: String = location_id
				var captured_p_item_id: String = String(p_item_id)
				transfer_in_btn.pressed.connect(func():
					_transfer_in(captured_loc_id, captured_p_item_id, 1)
				)
				btn_row.add_child(transfer_in_btn)
				entry.add_detail(btn_row)
			else:
				entry.set_expandable(false)
			right_vbox.add_child(entry)


# ============================================================
# 物品转移逻辑
# ============================================================
# TODO(location-services): 下沉到 scripts/economy/warehouse/location_warehouse_service.gd。
# UI controller 目前保留历史写操作，后续只调用业务 service。

static func _transfer_out(location_id: String, item_id: String, amount: int) -> void:
	var wh: Dictionary = World.get_location_warehouse(location_id)
	var current: int = int(wh.get(item_id, 0))
	if current < amount:
		return
	World.set_location_warehouse_item(location_id, item_id, current - amount)
	# 增加到玩家背包
	var player_npc: Dictionary = World.get_npc("player_001")
	var inv: Dictionary = player_npc.get("inventory", {})
	inv[item_id] = int(inv.get(item_id, 0)) + amount
	player_npc["inventory"] = inv
	EventBus.world_state_changed.emit()


static func _transfer_in(location_id: String, item_id: String, amount: int) -> void:
	var player_npc: Dictionary = World.get_npc("player_001")
	var inv: Dictionary = player_npc.get("inventory", {})
	var current: int = int(inv.get(item_id, 0))
	if current < amount:
		return
	inv[item_id] = current - amount
	player_npc["inventory"] = inv
	# 增加到地点仓库
	var wh: Dictionary = World.get_location_warehouse(location_id)
	var wh_amount: int = int(wh.get(item_id, 0))
	World.set_location_warehouse_item(location_id, item_id, wh_amount + amount)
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
