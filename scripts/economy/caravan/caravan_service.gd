class_name CaravanService
extends RefCounted

## 获取指定类型的商队列表
static func get_by_type(state, caravan_type: String) -> Array:
	var result = []
	if state == null or not state.caravans is Dictionary:
		return result
	for c_id in state.caravans:
		var c = state.caravans[c_id]
		if String(c.get("caravan_type", "")) == caravan_type:
			result.append(c)
	return result

## 获取王国的官商列表
static func get_kingdom_caravans(state, kingdom_id: String) -> Array:
	var result = []
	if state == null or not state.caravans is Dictionary:
		return result
	for c_id in state.caravans:
		var c = state.caravans[c_id]
		if String(c.get("caravan_type", "")) == "kingdom" and String(c.get("owner_id", "")) == kingdom_id:
			result.append(c)
	return result

## 获取家族的私商列表
static func get_family_caravans(state, family_id: String) -> Array:
	var result = []
	if state == null or not state.caravans is Dictionary:
		return result
	for c_id in state.caravans:
		var c = state.caravans[c_id]
		if String(c.get("caravan_type", "")) == "family" and String(c.get("owner_id", "")) == family_id:
			result.append(c)
	return result

## 获取城镇市场对应的 location_id
## 村庄映射到其所属城镇
static func get_market_location_id(state, location_id: String) -> String:
	if state == null:
		return location_id
	var loc = state.get_location(location_id)
	if loc.is_empty():
		return location_id
	var loc_type: String = String(loc.get("type", ""))
	if loc_type == "town":
		return location_id
	# 村庄 -> 找到所属城镇
	var parent_id: String = String(loc.get("parent_town_id", ""))
	if parent_id == "":
		parent_id = String(loc.get("nearby_town_id", ""))
	if parent_id == "":
		parent_id = String(loc.get("town_id", ""))
	if parent_id == "":
		return location_id
	var parent_loc = state.get_location(parent_id)
	if parent_loc.is_empty():
		return location_id
	return parent_id

## 获取城镇的所有下辖村庄（包括自身）
static func get_town_and_villages(state, town_id: String) -> Array:
	var result = [town_id]
	for lid in state.locations:
		var loc = state.locations[lid]
		var pid: String = String(loc.get("parent_town_id", ""))
		if pid == "":
			pid = String(loc.get("nearby_town_id", ""))
		if pid == "":
			pid = String(loc.get("town_id", ""))
		if pid == town_id and String(loc.get("type", "")) == "village":
			result.append(String(lid))
	return result

## 更新商队模式
static func set_mode(state, caravan_id: String, new_mode: String) -> void:
	if state == null or not state.caravans.has(caravan_id):
		return
	var c = state.caravans[caravan_id]
	c["mode"] = String(new_mode)
	state.caravans[caravan_id] = c
	EventBus.world_state_changed.emit()

## 更新商队目的地
static func set_destination(state, caravan_id: String, dest_id: String) -> void:
	if state == null or not state.caravans.has(caravan_id):
		return
	var c = state.caravans[caravan_id]
	c["to_location_id"] = String(dest_id)
	c["target_location_id"] = String(dest_id)
	var rp: Dictionary = c.get("route_plan", {})
	rp["destination_location_id"] = String(dest_id)
	c["route_plan"] = rp
	state.caravans[caravan_id] = c
	EventBus.world_state_changed.emit()

## 设置商队绑定
static func set_origin_binding(state, caravan_id: String, kind: String, location_id: String, scope: String) -> void:
	if state == null or not state.caravans.has(caravan_id):
		return
	var c = state.caravans[caravan_id]
	c["origin_binding"] = {
		"kind": kind,
		"location_id": location_id,
	}
	c["warehouse_scope"] = scope
	c["from_location_id"] = location_id
	var rp: Dictionary = c.get("route_plan", {})
	rp["origin_location_id"] = location_id
	c["route_plan"] = rp
	state.caravans[caravan_id] = c
	EventBus.world_state_changed.emit()
