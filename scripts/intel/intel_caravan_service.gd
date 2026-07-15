## Intel Caravan Service
## 只读：组装情报系统中商队总览数据
## 管理操作必须通过 Foundation.open_feature
class_name IntelCaravanService
extends RefCounted


## 获取所有商队的只读总览列表
## 返回 Array[Dictionary]，每项包含商队摘要信息
static func get_caravan_overview() -> Array:
	if World.state == null:
		return []
	var caravans: Array = []
	for caravan_id in World.get_caravans().keys():
		var cid: String = String(caravan_id)
		var caravan: Dictionary = World.get_caravans()[caravan_id]
		caravans.append(_build_caravan_summary(cid, caravan))
	return caravans


## 按出发城镇分组商队
## 返回 Dictionary[town_id] = Array[Dictionary]
static func get_caravans_grouped_by_town() -> Dictionary:
	if World.state == null:
		return {}
	var result: Dictionary = {}
	for caravan_id in World.get_caravans().keys():
		var cid: String = String(caravan_id)
		var caravan: Dictionary = World.get_caravans()[caravan_id]
		var from_loc_id: String = String(caravan.get("from_location_id", ""))
		if from_loc_id == "":
			continue
		if not result.has(from_loc_id):
			result[from_loc_id] = []
		result[from_loc_id].append(_build_caravan_summary(cid, caravan))
	return result


## 按城镇和家族两级分组商队
## 返回 Dictionary[town_id][family_id] = Array[Dictionary]
static func get_caravans_grouped_by_town_and_family() -> Dictionary:
	if World.state == null:
		return {}
	var result: Dictionary = {}
	for caravan_id in World.get_caravans().keys():
		var cid: String = String(caravan_id)
		var caravan: Dictionary = World.get_caravans()[caravan_id]
		var from_loc_id: String = String(caravan.get("from_location_id", ""))
		var family_id: String = String(caravan.get("family_id", ""))
		if from_loc_id == "":
			continue
		if not result.has(from_loc_id):
			result[from_loc_id] = {}
		if not result[from_loc_id].has(family_id):
			result[from_loc_id][family_id] = []
		result[from_loc_id][family_id].append(_build_caravan_summary(cid, caravan))
	return result


## 获取指定商队的详细只读数据
## 返回 Dictionary，包含商队的完整只读视图
static func get_caravan_detail(caravan_id: String) -> Dictionary:
	if World.state == null:
		return {}
	var caravans: Dictionary = World.get_caravans()
	if not caravans.has(caravan_id):
		return {}
	var caravan: Dictionary = caravans[caravan_id]
	var rp: Dictionary = caravan.get("route_plan", {})
	var tp: Dictionary = caravan.get("trade_plan", {})
	var fp: Dictionary = caravan.get("fund_plan", {})
	var gp: Dictionary = caravan.get("guard_plan", {})
	var from_id: String = String(rp.get("origin_location_id", String(caravan.get("from_location_id", ""))))
	var to_id: String = String(rp.get("destination_location_id", String(caravan.get("to_location_id", ""))))
	var c_type: String = String(caravan.get("caravan_type", "family"))
	var owner_id: String = String(caravan.get("owner_id", ""))
	var family_id: String = String(caravan.get("family_id", ""))

	# 所有者名称
	var owner_name: String = ""
	if c_type == "kingdom":
		var kingdom: Dictionary = World.get_kingdom(owner_id)
		owner_name = String(kingdom.get("name", owner_id))
	else:
		var family: Dictionary = World.get_family(family_id)
		owner_name = String(family.get("name", family_id))

	# 出发地和目的地名称
	var from_loc: Dictionary = World.get_location(from_id)
	var to_loc: Dictionary = World.get_location(to_id)

	# 商品计划摘要
	var goods_summary: Array = []
	var goods: Array = tp.get("goods", [])
	for g in goods:
		if g is Dictionary:
			var g_item_id: String = String(g.get("item_id", ""))
			var g_item: Dictionary = World.get_item(g_item_id)
			goods_summary.append({
				"item_id": g_item_id,
				"item_name": String(g_item.get("name", g_item_id)),
				"action": String(g.get("action", "")),
			})

	# 护卫总数
	var soldiers: Dictionary = gp.get("soldiers", caravan.get("guards", {}))
	if not soldiers is Dictionary:
		soldiers = {}
	var total_guard: int = 0
	for stype in soldiers:
		total_guard += int(soldiers[stype])

	return {
		"id": String(caravan.get("id", caravan_id)),
		"name": String(caravan.get("name", "")),
		"caravan_type": c_type,
		"type_text": "官商" if c_type == "kingdom" else "私商",
		"owner_name": owner_name,
		"mode": String(caravan.get("mode", "travel")),
		"mode_text": "行商" if String(caravan.get("mode", "travel")) == "travel" else "待命",
		"auto_delegate": bool(caravan.get("auto_delegate", false)),
		"from_location_id": from_id,
		"from_location_name": String(from_loc.get("name", "")),
		"to_location_id": to_id,
		"to_location_name": String(to_loc.get("name", "")),
		"carried_money": int(fp.get("carried_money", int(caravan.get("money", 0)))),
		"reserve_food": int(fp.get("reserve_food", 0)),
		"total_guard": total_guard,
		"goods_plan": goods_summary,
		"inventory": caravan.get("inventory", {}),
		"position": caravan.get("position", [0, 0]),
	}


## 按关键字搜索商队
static func search_caravans(keyword: String) -> Array:
	var all = get_caravan_overview()
	if keyword.strip_edges() == "":
		return all
	var lower_keyword = keyword.strip_edges().to_lower()
	var result: Array = []
	for entry in all:
		if String(entry.get("name", "")).to_lower().find(lower_keyword) >= 0:
			result.append(entry)
	return result


## 构建商队摘要字典
static func _build_caravan_summary(caravan_id: String, caravan: Dictionary) -> Dictionary:
	var c_type: String = String(caravan.get("caravan_type", "family"))
	var rp: Dictionary = caravan.get("route_plan", {})
	var from_id: String = String(rp.get("origin_location_id", String(caravan.get("from_location_id", ""))))
	var to_id: String = String(rp.get("destination_location_id", String(caravan.get("to_location_id", ""))))
	var from_loc: Dictionary = World.get_location(from_id)
	var to_loc: Dictionary = World.get_location(to_id)
	return {
		"id": caravan_id,
		"name": String(caravan.get("name", "")),
		"caravan_type": c_type,
		"family_id": String(caravan.get("family_id", "")),
		"from_location_id": from_id,
		"from_location_name": String(from_loc.get("name", "")),
		"to_location_id": to_id,
		"to_location_name": String(to_loc.get("name", "")),
		"mode": String(caravan.get("mode", "travel")),
		"auto_delegate": bool(caravan.get("auto_delegate", false)),
		"position": caravan.get("position", [0, 0]),
	}
