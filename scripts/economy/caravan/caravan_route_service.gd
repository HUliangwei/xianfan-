class_name CaravanRouteService
extends RefCounted

## 获取所有城镇 market_location_id
static func get_all_market_towns(state) -> Array:
	var result = []
	if state == null or not state.locations is Dictionary:
		return result
	for lid in state.locations:
		var loc = state.locations[lid]
		if String(loc.get("type", "")) == "town":
			result.append(String(lid))
	return result

## 计算两个地点之间的路程（基于直线距离）
static func calc_distance(state, loc_a: String, loc_b: String) -> float:
	if state == null:
		return 99999.0
	var a = state.get_location(loc_a)
	var b = state.get_location(loc_b)
	if a.is_empty() or b.is_empty():
		return 99999.0
	var pos_a = a.get("position", [0.0, 0.0])
	var pos_b = b.get("position", [0.0, 0.0])
	var dx: float = float(pos_a[0]) - float(pos_b[0])
	var dy: float = float(pos_a[1]) - float(pos_b[1])
	return sqrt(dx * dx + dy * dy)

## 获取距离出发地最近的 N 个城镇市场
static func get_nearest_towns(state, origin_id: String, count: int = 3) -> Array:
	var towns = get_all_market_towns(state)
	var scored = []
	for tid in towns:
		if tid == origin_id:
			continue
		var dist: float = calc_distance(state, origin_id, tid)
		scored.append({"id": tid, "distance": dist})
	scored.sort_custom(func(a, b): return float(a.get("distance", 0)) < float(b.get("distance", 0)))
	var result = []
	for i in range(min(count, scored.size())):
		result.append(scored[i])
	return result

## 估算往返天数（基于距离和速度）
static func estimate_round_trip_days(state, origin_id: String, dest_id: String) -> int:
	var dist: float = calc_distance(state, origin_id, dest_id)
	var env = state.game_environment
	var move_speed: float = float(env.get("map_move_speed", 58.0))
	var caravan_speed: float = float(env.get("caravan_speed_factor", 0.2))
	var one_way_time: float = dist / (move_speed * caravan_speed)
	# 假设 1 day = 6 game hours of travel, 0.2s real time
	var days: int = int(ceil(one_way_time * 2 / 10.0))
	return max(1, days)
