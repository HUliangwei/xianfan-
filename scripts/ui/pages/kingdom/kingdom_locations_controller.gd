class_name KingdomLocationsController
extends RefCounted


static func render(page: Control) -> void:
	page._add_desc_label("王国地点：点击城镇展开查看下属村庄。")
	var kingdom: Dictionary = World.get_kingdom(page._current_kingdom_id)
	if kingdom.is_empty():
		page._add_desc_label("未找到王国数据。")
		return

	var towns = []
	var villages = []
	for loc in World.state.locations.values():
		if String(loc.get("kingdom_id", "")) != String(kingdom.get("id", "")):
			continue
		var loc_type = String(loc.get("type", ""))
		if loc_type == "town":
			towns.append(loc)
		elif loc_type == "village" or loc_type == "sect_village":
			villages.append(loc)

	if towns.is_empty():
		page._add_desc_label("王国下暂无城镇。")
		return

	for town in towns:
		var town_id = String(town.get("id", ""))
		var town_name = String(town.get("name", "未知城镇"))

		var entry = page._create_entry()
		var header_label = Label.new()
		header_label.text = "%s" % town_name
		header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		header_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		header_label.add_theme_font_size_override("font_size", 14)
		entry.set_header([header_label])
		entry.add_detail_row("资金：%d｜驻军：%d｜粮食：%d｜户口：%d" % [
			int(town.get("market_gold", 0)),
			World.get_location_garrison_total(town_id),
			int(town.get("food", 0)),
			int(town.get("households", 0))
		])

		var has_villages = false
		for village in villages:
			if String(village.get("nearby_town_id", "")) == town_id or String(village.get("parent_town_id", "")) == town_id or String(village.get("town_id", "")) == town_id:
				has_villages = true
				entry.add_detail_row("└ %s  户口：%d｜粮食：%d" % [
					String(village.get("name", "未知村庄")),
					int(village.get("households", 0)),
					int(village.get("food", 0))
				])

		if not has_villages:
			entry.add_detail_row("（暂无下属村庄）")

		page.content_container.add_child(entry)
