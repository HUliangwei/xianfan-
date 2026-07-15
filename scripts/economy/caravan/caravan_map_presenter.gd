class_name CaravanMapPresenter
extends RefCounted

## 构建商队 tooltip 文本
static func build_tooltip(state, caravan: Dictionary) -> String:
	var c_type: String = String(caravan.get("caravan_type", ""))
	var type_desc: String = "官商" if c_type == "kingdom" else "私商"
	var owner_name: String = _get_owner_name(state, caravan)
	var money: int = int(caravan.get("money", 0))
	var guards = caravan.get("guards", {})
	var guard_count: int = 0
	var guard_type: String = ""
	if guards is Dictionary:
		for gtype in guards:
			guard_count = int(guards[gtype])
			guard_type = String(gtype)
	var from_loc = state.get_location(String(caravan.get("from_location_id", "")))
	var to_loc = state.get_location(String(caravan.get("to_location_id", "")))
	var from_name: String = String(from_loc.get("name", "??")) if not from_loc.is_empty() else "??"
	var to_name: String = String(to_loc.get("name", "??")) if not to_loc.is_empty() else "未设定"
	var mode: String = String(caravan.get("mode", "travel"))
	var mode_text: String = "行商" if mode == "travel" else "待命"

	# 货物信息
	var inventory = caravan.get("inventory", {})
	var goods_parts = []
	if inventory is Dictionary:
		for item_id in inventory:
			var item = state.items.get(String(item_id), {})
			var item_name: String = String(item.get("name", item_id))
			goods_parts.append("%s x%d" % [item_name, int(inventory[item_id])])
	var goods_text: String = ""
	if not goods_parts.is_empty():
		goods_text = ""
		for i in range(goods_parts.size()):
			if i > 0:
				goods_text += ", "
			goods_text += String(goods_parts[i])
	else:
		goods_text = "无"

	var lines = []
	lines.append(String(caravan.get("name", "商队")))
	lines.append("类型：%s" % type_desc)
	lines.append("所属：%s" % owner_name)
	lines.append("资金：%d" % money)
	lines.append("货物：%s" % goods_text)
	lines.append("出发地：%s" % from_name)
	lines.append("目的地：%s" % to_name)
	lines.append("状态：%s" % mode_text)
	lines.append("护卫：%s x%d" % [guard_type, guard_count])
	var result_text: String = ""
	for i in range(lines.size()):
		if i > 0:
			result_text += "\n"
		result_text += String(lines[i])
	return result_text

## 构建商队地图标记文本
static func build_map_label(state, caravan: Dictionary) -> String:
	var c_type: String = String(caravan.get("caravan_type", ""))
	var label: String = "王" if c_type == "kingdom" else "族"
	var c_mode: String = String(caravan.get("mode", "travel"))
	var from_loc = state.get_location(String(caravan.get("from_location_id", "")))
	var to_loc = state.get_location(String(caravan.get("to_location_id", "")))
	var from_name: String = String(from_loc.get("name", "")).substr(0, 2) if not from_loc.is_empty() else "??"
	var to_name: String = String(to_loc.get("name", "")).substr(0, 2) if not to_loc.is_empty() else "??"
	if c_mode == "standby":
		return "[%s]%s（待命）" % [label, from_name]
	else:
		return "[%s]%s→%s" % [label, from_name, to_name]

static func _get_owner_name(state, caravan: Dictionary) -> String:
	var c_type: String = String(caravan.get("caravan_type", ""))
	if c_type == "family":
		var family_id: String = String(caravan.get("owner_id", ""))
		var family: Dictionary = state.families.get(family_id, {})
		if not family.is_empty():
			return String(family.get("name", ""))
		return String(caravan.get("owner_id", ""))
	else:
		var kingdom_id: String = String(caravan.get("owner_id", ""))
		var kingdom: Dictionary = state.kingdoms.get(kingdom_id, {})
		if not kingdom.is_empty():
			return String(kingdom.get("name", ""))
		var family_id2: String = String(caravan.get("family_id", ""))
		var family2: Dictionary = state.families.get(family_id2, {})
		if not family2.is_empty():
			return String(family2.get("name", ""))
		return String(caravan.get("owner_id", ""))
