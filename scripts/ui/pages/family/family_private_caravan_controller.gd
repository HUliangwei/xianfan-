class_name FamilyPrivateCaravanController
extends RefCounted

## 私商 Tab 控制器 — 委托给统一 CaravanListPanel

static func render(page: Control, family_id: String) -> void:
	var family: Dictionary = World.get_family(family_id)
	if family.is_empty():
		var hint = Label.new()
		hint.text = "未找到家族数据。"
		hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
		hint.add_theme_font_size_override("font_size", 13)
		page.content_container.add_child(hint)
		return

	var resources: Dictionary = family.get("resources", {})
	var family_money: int = int(resources.get("money", 0))
	var home_locations: Array = _get_family_home_locations(family_id)

	# 如果无商队，自动创建
	var caravans: Dictionary = World.get_caravans()
	var has_caravan: bool = false
	for cid in caravans:
		var c: Dictionary = caravans[cid]
		if String(c.get("caravan_type", "")) == "family" and String(c.get("owner_id", "")) == family_id:
			has_caravan = true
			break
	if not has_caravan:
		_create_default_private_caravan(family_id)

	# 收集所有城镇
	var all_towns: Array = []
	for loc in World.state.locations.values():
		if String(loc.get("type", "")) == "town":
			all_towns.append(loc)

	# 收集所有物品
	var all_items: Array = []
	if World.state.items is Dictionary:
		for item_id in World.state.items:
			all_items.append(World.state.items[item_id])

	CaravanListPanel.render(page, {
		"caravan_type": "family",
		"owner_id": family_id,
		"display_name": "私商",
		"treasury": family_money,
		"origin_locations": home_locations,
		"all_towns": all_towns,
		"all_items": all_items,
		"max_caravans": 3,
	})


static func _create_default_private_caravan(family_id: String) -> void:
	var family: Dictionary = World.get_family(family_id)
	if family.is_empty():
		return
	var home_locations: Array = _get_family_home_locations(family_id)
	if home_locations.is_empty():
		EventBus.notice_requested.emit("家族没有住宅，无法创建私商。")
		return
	var first_loc: Dictionary = home_locations[0] as Dictionary
	var first_loc_id: String = String(first_loc.get("id", ""))
	var caravan_id: String = "family_private_%s" % family_id
	var state = World.state
	if state.caravans.has(caravan_id):
		return
	var position: Array = first_loc.get("position", [420.0, 240.0])
	var init_money: int = 0
	var caravan: Dictionary = {
		"id": caravan_id,
		"name": "%s私商" % String(family.get("name", family_id)),
		"caravan_type": "family",
		"owner_id": family_id,
		"mode": "standby",
		"position": position,
		"current_location_id": first_loc_id,
		"origin_binding": {
			"kind": "family_home",
			"location_id": first_loc_id,
		},
		"warehouse_scope": "family_home",
		"from_location_id": first_loc_id,
		"to_location_id": "",
		"target_location_id": "",
		"family_id": family_id,
		"money": 0,
		"inventory": {},
		"guards": {},
		"auto_delegate": false,
		"route_plan": {
			"origin_location_id": first_loc_id,
			"destination_location_id": "",
		},
		"trade_plan": {
			"goods": [],
		},
		"fund_plan": {
			"carried_money": 0,
			"reserve_food": 0,
		},
		"guard_plan": {
			"soldiers": {},
			"soldier_type_id": "soldier",
			"soldier_count": 0,
		},
	}
	state.caravans[caravan_id] = caravan
	EventBus.notice_requested.emit("已创建%s私商。" % String(family.get("name", family_id)))
	EventBus.world_state_changed.emit()


static func _get_family_home_locations(family_id: String) -> Array:
	var result: Array = []
	if World.state == null:
		return result
	if World.state.player_homes is Dictionary:
		for loc_id in World.state.player_homes:
			var home_data: Dictionary = World.state.player_homes[loc_id]
			if String(home_data.get("owner_family_id", "")) == family_id:
				var loc: Dictionary = World.get_location(String(loc_id))
				if not loc.is_empty():
					result.append(loc)
	for loc_id in World.state.locations:
		var loc: Dictionary = World.state.locations[loc_id]
		if String(loc.get("owner_family_id", "")) == family_id:
			var found: bool = false
			for existing in result:
				if String(existing.get("id", "")) == String(loc_id):
					found = true
					break
			if not found:
				result.append(loc)
	return result
