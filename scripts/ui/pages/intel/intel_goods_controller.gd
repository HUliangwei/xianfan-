# 子控制器 — 从 intel_page.gd 拆分
class_name IntelGoodsController
extends RefCounted

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const ExpandableEntry = preload("res://scripts/ui/components/expandable_entry.gd")

static func _show_market_intel(page: Control) -> void:
	page._clear(page.content_container)
	var current_location_id: String = String(World.get_current_location().get("id", ""))

	var search_row = page._make_search_row("搜索商品...")
	page.content_container.add_child(search_row)

	var list_container = VBoxContainer.new()
	list_container.add_theme_constant_override("separation", 2)
	list_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.content_container.add_child(list_container)

	# 按 type 分组商品
	var type_groups: Dictionary = {}
	for item_id in World.state.items.keys():
		var iid: String = String(item_id)
		var item: Dictionary = World.get_item(iid)
		if not item is Dictionary:
			continue
		if String(item.get("type", "")) == "pet":
			continue
		var item_type: String = String(item.get("type", "other"))
		if not type_groups.has(item_type):
			type_groups[item_type] = []
		type_groups[item_type].append(iid)

	# 商品类型名称映射
	var type_names: Dictionary = {
		"raw_material": "原材料",
		"food": "食物",
		"manufactured": "加工品",
		"weapon": "武器",
		"armor": "防具",
		"medicine": "药品",
		"tool": "工具",
		"other": "其他",
	}

	for item_type in type_groups.keys():
		var item_ids: Array = type_groups[item_type]
		var type_display: String = String(type_names.get(item_type, item_type))

		# Level 1: 商品类型
		var type_entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
		var type_entry: ExpandableEntry = type_entry_scene.instantiate() as ExpandableEntry
		type_entry.name = "type_%s" % item_type
		type_entry.set_header_text("%s｜商品数：%d" % [type_display, item_ids.size()], 15, Color(0.82, 0.604, 0.294, 1))

		if item_ids.is_empty():
			type_entry.set_expandable(false)
			type_entry.add_detail_row("  （无商品）", 12, Color(0.5, 0.5, 0.5, 1))
		else:
			for iid in item_ids:
				var item_id_str: String = String(iid)
				var item: Dictionary = World.get_item(item_id_str)
				if not item is Dictionary:
					continue
				var item_name: String = String(item.get("name", item_id_str))
				var current_price: int = int(World.get_market_price(current_location_id, item_id_str))
				var total_stock: int = int(World.get_total_market_stock(item_id_str))

				# Level 2: 商品
				var item_entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
				var item_entry: ExpandableEntry = item_entry_scene.instantiate() as ExpandableEntry
				item_entry.name = "item_%s" % item_id_str

				var item_header_hbox = HBoxContainer.new()
				item_header_hbox.add_theme_constant_override("separation", 6)
				page._add_item_icon(item_header_hbox, item, item_id_str)

				var item_header_label = Label.new()
				item_header_label.text = "%s｜当前价%d｜库存%d" % [item_name, current_price, total_stock]
				item_header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				item_header_label.add_theme_color_override("font_color", Color("c8b896"))
				item_header_label.add_theme_font_size_override("font_size", 13)
				item_header_hbox.add_child(item_header_label)

				item_entry.set_header([item_header_hbox])

				# Detail: 基础价格、配方、需求、管制
				var ingredient_text: String = FormatUtils.format_goods_dict(item.get("ingredients", {}))
				if ingredient_text == "无":
					ingredient_text = "原材料/基础商品"
				var base_price: int = int(World.get_item_base_price(item_id_str))
				var demand: float = float(item.get("household_demand", 0.0))
				item_entry.add_detail_row("默认价：%d｜配方：%s｜需求：%.3f" % [base_price, ingredient_text, demand], 13, Color("c8b896"))

				# 按王国分组地点
				var kingdom_towns: Dictionary = {}
				for loc_id in World.state.locations.values():
					var loc: Dictionary = World.get_location(String(loc_id.get("id", "")))
					if not loc is Dictionary:
						continue
					var market_raw = loc.get("market_goods", {})
					if not (market_raw is Dictionary):
						continue
					var market: Dictionary = market_raw
					if not market.has(item_id_str):
						continue
					var loc_kingdom_id: String = String(loc.get("kingdom_id", ""))
					var loc_town_id: String = String(loc.get("town_id", ""))
					if loc_town_id == "":
						loc_town_id = String(loc.get("id", ""))
					if not kingdom_towns.has(loc_kingdom_id):
						kingdom_towns[loc_kingdom_id] = {}
					if not kingdom_towns[loc_kingdom_id].has(loc_town_id):
						kingdom_towns[loc_kingdom_id][loc_town_id] = []
					kingdom_towns[loc_kingdom_id][loc_town_id].append(loc)

				if kingdom_towns.is_empty():
					item_entry.set_expandable(false)
					item_entry.add_detail_row("  （无地点售卖此商品）", 12, Color(0.5, 0.5, 0.5, 1))
				else:
					for kingdom_id in kingdom_towns.keys():
						var k_id: String = String(kingdom_id)
						var kingdom: Dictionary = World.get_kingdom(k_id)
						var k_name: String = String(kingdom.get("name", k_id))
						var towns_dict: Dictionary = kingdom_towns[k_id]
						var total_kingdom_locs: int = 0
						for _t in towns_dict.values():
							total_kingdom_locs += (_t as Array).size()

						# Level 3: 王国
						var kingdom_entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
						var kingdom_entry: ExpandableEntry = kingdom_entry_scene.instantiate() as ExpandableEntry
						kingdom_entry.name = "kingdom_%s_%s" % [item_id_str, k_id]
						kingdom_entry.set_header_text("王国：%s｜售卖点：%d" % [k_name, total_kingdom_locs], 14, Color(0.784, 0.722, 0.588, 1))

						for town_id in towns_dict.keys():
							var t_id: String = String(town_id)
							var town_locs: Array = towns_dict[t_id]
							var town: Dictionary = World.get_location(t_id)
							var t_name: String = String(town.get("name", t_id))
							var t_type: String = String(town.get("type", ""))

							# Level 4: 城镇/村庄（聚合展示）
							var tv_entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
							var tv_entry: ExpandableEntry = tv_entry_scene.instantiate() as ExpandableEntry
							tv_entry.name = "tv_%s_%s_%s" % [item_id_str, k_id, t_id]

							# 聚合价格和库存
							var agg_price: int = 0
							var agg_stock: int = 0
							var valid_price_count: int = 0
							for loc in town_locs:
								var loc_dict: Dictionary = loc as Dictionary
								var loc_price: int = int(World.get_market_price(String(loc_dict.get("id", "")), item_id_str))
								var loc_stock: int = 0
								var market_raw = loc_dict.get("market_goods", {})
								if market_raw is Dictionary and market_raw.has(item_id_str):
									var goods_raw = market_raw.get(item_id_str, {})
									if goods_raw is Dictionary:
										loc_stock = int(goods_raw.get("count", 0))
								var wh: Dictionary = loc_dict.get("warehouse", {})
								if wh.has(item_id_str):
									loc_stock += int(wh[item_id_str])
								if loc_price > 0:
									agg_price += loc_price
									valid_price_count += 1
								agg_stock += loc_stock

							if valid_price_count > 0:
								agg_price = agg_price / valid_price_count

							var loc_type_label: String = "城镇" if t_type == "town" else "村庄"
							tv_entry.set_header_text("%s：%s｜总库存%d｜均价%d" % [loc_type_label, t_name, agg_stock, agg_price], 13, Color("c8b896"))

							# Level 5: 地点级（本地库存，本地单价）
							for loc in town_locs:
								var loc_dict: Dictionary = loc as Dictionary
								var loc_id_str: String = String(loc_dict.get("id", ""))
								var loc_name: String = String(loc_dict.get("name", loc_id_str))
								var local_price: int = int(World.get_market_price(loc_id_str, item_id_str))
								var local_stock: int = 0
								var market_raw2 = loc_dict.get("market_goods", {})
								if market_raw2 is Dictionary and market_raw2.has(item_id_str):
									var goods_raw2 = market_raw2.get(item_id_str, {})
									if goods_raw2 is Dictionary:
										local_stock = int(goods_raw2.get("count", 0))
								var wh2: Dictionary = loc_dict.get("warehouse", {})
								if wh2.has(item_id_str):
									local_stock += int(wh2[item_id_str])

								var loc_entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
								var loc_entry: ExpandableEntry = loc_entry_scene.instantiate() as ExpandableEntry
								loc_entry.name = "loc_%s_%s" % [item_id_str, loc_id_str]
								loc_entry.set_header_text("%s｜本地库存%d｜本地单价%d" % [loc_name, local_stock, local_price], 12, Color("c8b896"))
								loc_entry.set_expandable(false)
								tv_entry.add_detail(loc_entry)

							kingdom_entry.add_detail(tv_entry)

						item_entry.add_detail(kingdom_entry)

				type_entry.add_detail(item_entry)

		list_container.add_child(type_entry)


# ============================================================
# 官职人员
# ============================================================


