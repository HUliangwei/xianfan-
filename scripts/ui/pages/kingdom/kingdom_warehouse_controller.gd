class_name KingdomWarehouseController
extends RefCounted


static func render(page: Control) -> void:
	var kingdom: Dictionary = World.get_kingdom(page._current_kingdom_id)
	var warehouse: Dictionary = kingdom.get("warehouse", {})
	var loc: Dictionary = World.get_location(String(warehouse.get("location_id", kingdom.get("capital_location_id", ""))))
	var storage: Dictionary = warehouse.get("storage", {})

	var entry = page._create_entry()
	entry.set_header_text("王国仓库 - %s" % String(loc.get("name", warehouse.get("location_id", "未知首都"))), 15, Color(0.82, 0.604, 0.294, 1))
	entry.set_expandable(false)
	page.content_container.add_child(entry)

	if storage.is_empty():
		page._add_desc_label("仓库为空。")
		return

	var _item_name_map = {
		"money": "金币", "food": "食物", "grain": "粟米", "herb": "草药",
		"wine": "酒", "iron_ore": "铁矿石", "timber": "木材", "stone": "石材",
		"charcoal": "木炭", "fish": "鱼", "rice": "稻米", "leather": "皮革",
		"raw_silk": "生丝", "silk_cloth": "丝绸", "paper": "纸张",
		"iron_sword": "铁剑", "farm_tools": "农具", "wound_medicine": "伤药",
		"escort_contract": "镖单", "river_freight_token": "水运凭单",
		"short_bow": "短弓", "war_horse": "战马", "horse": "马匹",
		"ceramic": "陶瓷", "hemp": "麻", "spirit_jade": "灵玉",
		"ore": "矿石"
	}

	# 金币统计
	var gold_amount: int = int(storage.get("money", 0))
	var gold_summary = page._create_entry()
	gold_summary.set_header_text("金币：%d" % gold_amount, 15, Color(0.82, 0.604, 0.294, 1))
	gold_summary.set_expandable(false)
	page.content_container.add_child(gold_summary)

	# 统计食物总和
	var food_total = 0
	for item_id_check in storage.keys():
		var item_check: Dictionary = World.get_item(String(item_id_check))
		if String(item_check.get("type", "")) == "food":
			food_total += int(storage[item_id_check])

	# 食物统计条目
	var food_summary = page._create_entry()
	food_summary.set_header_text("食物统计（共%d）" % food_total, 15, Color(0.82, 0.604, 0.294, 1))
	food_summary.set_expandable(false)
	page.content_container.add_child(food_summary)

	# 按商品类别分组
	var category_map = {}  # category_name -> [{item_id, item_name, amount}]
	for item_id in storage.keys():
		var item_id_str: String = String(item_id)
		if item_id_str == "food" or item_id_str == "money":
			continue  # 跳过抽象字段
		var amount: int = int(storage[item_id])
		if amount <= 0:
			continue
		var item: Dictionary = World.get_item(String(item_id))
		var item_name: String = String(item.get("name", _item_name_map.get(String(item_id), String(item_id))))
		var category: String = String(item.get("type", "其他"))
		# 中文类别名
		var cat_display: String = category
		match category:
			"food": cat_display = "食物"
			"raw_material": cat_display = "原材料"
			"manufactured": cat_display = "制成品"
			"weapon": cat_display = "武器"
			"armor": cat_display = "防具"
			"medicine": cat_display = "药品"
			"tool": cat_display = "工具"
			"mount": cat_display = "坐骑"
			"accessory": cat_display = "饰品"
			_: cat_display = "其他"
		if not category_map.has(cat_display):
			category_map[cat_display] = []
		category_map[cat_display].append({"item_id": String(item_id), "item_name": item_name, "amount": amount})

	for cat_name in category_map:
		var items: Array = category_map[cat_name]
		var cat_total = 0
		for it in items:
			cat_total += int(it["amount"])
		var cat_entry = page._create_entry()
		cat_entry.set_header_text("%s（%d种，共%d）" % [cat_name, items.size(), cat_total], 14, Color(0.82, 0.604, 0.294, 1))
		for it in items:
			var item_entry = page._create_entry()
			item_entry.set_expandable(false)
			item_entry.set_header_text("%s × %d" % [String(it["item_name"]), int(it["amount"])])
			cat_entry.add_detail(item_entry)
		page.content_container.add_child(cat_entry)
