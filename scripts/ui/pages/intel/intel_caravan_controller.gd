# 子控制器 — 从 intel_page.gd 拆分
class_name IntelCaravanController
extends RefCounted

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const ExpandableEntry = preload("res://scripts/ui/components/expandable_entry.gd")

static func _show_caravan_intel(page: Control) -> void:
	page._clear(page.content_container)
	var desc = Label.new()
	desc.text = "按城镇和家族分组展示商队信息。"
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	desc.add_theme_font_size_override("font_size", 13)
	page.content_container.add_child(desc)

	var search_row = page._make_search_row("搜索商队...")
	page.content_container.add_child(search_row)

	var list_container = VBoxContainer.new()
	list_container.add_theme_constant_override("separation", 2)
	list_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.content_container.add_child(list_container)

	# 按城镇（from_location_id）分组，再按家族分组
	var town_family_caravans: Dictionary = {}
	for caravan_id in World.get_caravans().keys():
		var cid: String = String(caravan_id)
		var caravan: Dictionary = World.get_caravans()[caravan_id]
		var from_loc_id: String = String(caravan.get("from_location_id", ""))
		var family_id: String = String(caravan.get("family_id", ""))
		if from_loc_id == "":
			continue
		if not town_family_caravans.has(from_loc_id):
			town_family_caravans[from_loc_id] = {}
		if not town_family_caravans[from_loc_id].has(family_id):
			town_family_caravans[from_loc_id][family_id] = []
		town_family_caravans[from_loc_id][family_id].append(caravan)

	if town_family_caravans.is_empty():
		var hint = Label.new()
		hint.text = "暂无商队记录。"
		hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
		hint.add_theme_font_size_override("font_size", 13)
		page.content_container.add_child(hint)
		return

	for town_id in town_family_caravans.keys():
		var t_id: String = String(town_id)
		var town: Dictionary = World.get_location(t_id)
		var t_name: String = String(town.get("name", t_id))
		var families_dict: Dictionary = town_family_caravans[t_id]
		var total_caravans: int = 0
		for _f in families_dict.values():
			total_caravans += (_f as Array).size()

		# Level 1: 城镇
		var town_entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
		var town_entry: ExpandableEntry = town_entry_scene.instantiate() as ExpandableEntry
		town_entry.name = "caravan_town_%s" % t_id
		town_entry.set_header_text("城镇：%s｜商队数：%d" % [t_name, total_caravans], 15, Color(0.82, 0.604, 0.294, 1))

		for family_id in families_dict.keys():
			var f_id: String = String(family_id)
			var family: Dictionary = World.get_family(f_id)
			var f_name: String = String(family.get("name", f_id))
			var caravans: Array = families_dict[f_id]

			# Level 2: 家族
			var family_entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
			var family_entry: ExpandableEntry = family_entry_scene.instantiate() as ExpandableEntry
			family_entry.name = "caravan_family_%s_%s" % [t_id, f_id]
			family_entry.set_header_text("家族：%s｜商队数：%d" % [f_name, caravans.size()], 14, Color("c8b896"))

			for caravan in caravans:
				var c_dict: Dictionary = caravan as Dictionary
				var c_name: String = String(c_dict.get("name", ""))
				var c_type: String = String(c_dict.get("caravan_type", "family"))
				var c_owner_id: String = String(c_dict.get("owner_id", ""))
				var rp: Dictionary = c_dict.get("route_plan", {})
				var tp: Dictionary = c_dict.get("trade_plan", {})
				var fp: Dictionary = c_dict.get("fund_plan", {})
				var gp: Dictionary = c_dict.get("guard_plan", {})
				var c_from_id: String = String(rp.get("origin_location_id", String(c_dict.get("from_location_id", ""))))
				var c_to_id: String = String(rp.get("destination_location_id", String(c_dict.get("to_location_id", ""))))
				var c_target_id: String = String(c_dict.get("target_location_id", ""))
				var c_current_id: String = String(c_dict.get("current_location_id", c_target_id))
				var c_inventory: Dictionary = c_dict.get("inventory", {})
				var c_money: int = int(fp.get("carried_money", int(c_dict.get("money", 0))))
				var goods: Array = tp.get("goods", [])
				var soldiers: Dictionary = gp.get("soldiers", c_dict.get("guards", {}))
				if not soldiers is Dictionary:
					soldiers = {}
				var total_guard: int = 0
				for stype in soldiers:
					total_guard = total_guard + int(soldiers[stype])
				var c_mode: String = String(c_dict.get("mode", "travel"))
				var auto_del: bool = bool(c_dict.get("auto_delegate", false))
				var c_position = c_dict.get("position", [0, 0])
				var c_pos_text: String = "(%d, %d)" % [int(c_position[0]), int(c_position[1])] if c_position is Array and c_position.size() >= 2 else "未知"

				var from_loc: Dictionary = World.get_location(c_from_id)
				var to_loc: Dictionary = World.get_location(c_to_id)
				var cargo_types: int = c_inventory.size()

				# 获取所有者名称
				var owner_name: String = ""
				if c_type == "kingdom":
					var kingdom: Dictionary = World.get_kingdom(c_owner_id)
					owner_name = String(kingdom.get("name", c_owner_id))
				else:
					owner_name = f_name

				var type_text: String = "官商" if c_type == "kingdom" else "私商"
				var mode_text: String = "行商" if c_mode == "travel" else "待命"

				# 商品计划摘要
				var goods_parts: Array = []
				for g in goods:
					if g is Dictionary:
						var g_item_id: String = String(g.get("item_id", ""))
						var g_action: String = String(g.get("action", ""))
						if g_item_id != "":
							var g_item: Dictionary = World.get_item(g_item_id)
							var g_i_name: String = String(g_item.get("name", g_item_id))
							var g_act_text: String = "售" if g_action == "sell_at_destination" else "购"
							goods_parts.append("%s(%s)" % [g_i_name, g_act_text])
				var goods_text: String = ""
				for gi in range(goods_parts.size()):
					if gi > 0:
						goods_text += " "
					goods_text += String(goods_parts[gi])
				if goods_text == "":
					goods_text = "无"

				# Level 3: 商队
				var caravan_entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
				var caravan_entry: ExpandableEntry = caravan_entry_scene.instantiate() as ExpandableEntry
				caravan_entry.name = "caravan_%s" % c_name

				# Header: 商队名、类型、出发地→目的地、商品计划、护卫、状态
				var header_label = Label.new()
				header_label.text = "%s(%s) | %s->%s | %s | 护卫%d | %s%s" % [
					c_name,
					type_text,
					String(from_loc.get("name", "")).substr(0, 4),
					String(to_loc.get("name", "")).substr(0, 4),
					goods_text,
					total_guard,
					mode_text,
					" [自动]" if auto_del else ""
				]
				header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				header_label.add_theme_color_override("font_color", Color("c8b896"))
				header_label.add_theme_font_size_override("font_size", 13)
				caravan_entry.set_header([header_label])

				# Detail: 所属、资金、粮食、护卫、运载货物、定位按钮
				caravan_entry.add_detail_row("所属：%s | 金币：%d | 粮食：%d | 护卫：%d" % [owner_name, c_money, int(fp.get("reserve_food", 0)), total_guard], 13, Color("c8b896"))
				caravan_entry.add_detail_row("运载货物：%s" % FormatUtils.format_goods_dict(c_inventory), 13, Color("c8b896"))

				# 绑定仓库
				var binding: Dictionary = c_dict.get("origin_binding", {})
				var scope: String = String(c_dict.get("warehouse_scope", ""))
				if not binding.is_empty():
					var bind_text: String = "首都仓库" if scope == "kingdom_capital" else "住宅仓库"
					var bind_loc_id: String = String(binding.get("location_id", ""))
					var bind_loc: Dictionary = World.get_location(bind_loc_id)
					caravan_entry.add_detail_row("绑定：%s（%s）" % [bind_text, String(bind_loc.get("name", bind_loc_id))], 13, Color("c8b896"))

				var captured_caravan_id: String = String(c_dict.get("id", ""))
				var locate_btn_row = HBoxContainer.new()
				locate_btn_row.add_theme_constant_override("separation", 8)
				var locate_btn = Button.new()
				locate_btn.text = "定位商队"
				locate_btn.pressed.connect(func():
					page._play_ui_sound("ui_click")
					page.emit_signal("action_requested", &"locate_caravan", {"caravan_id": captured_caravan_id})
				)
				locate_btn_row.add_child(locate_btn)
				caravan_entry.add_detail(locate_btn_row)

				family_entry.add_detail(caravan_entry)

			town_entry.add_detail(family_entry)

		list_container.add_child(town_entry)


# ============================================================
# 概念百科
# ============================================================
