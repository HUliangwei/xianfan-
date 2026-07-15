class_name TransferPanelResolver
extends RefCounted

## 解析入口参数，返回左右栏配置

## 从 action 和 payload 解析出 MilitaryTransferPage 需要的 context
static func resolve(action: String, payload: Dictionary) -> Dictionary:
	match action:
		"team_transfer":
			return {
				"left_type": "disband",
				"left_data": {},
				"right_type": "player_team",
				"right_data": {},
				"allowed_panels": ["player_team", "disband"],
			}
		"location_garrison":
			var loc_id: String = String(payload.get("location_id", ""))
			return {
				"left_type": "location_garrison",
				"left_data": {"location_id": loc_id},
				"right_type": "player_team",
				"right_data": {},
				"allowed_panels": ["location_garrison", "player_team", "disband"],
			}
		"caravan_guard":
			var caravan_id: String = String(payload.get("caravan_id", ""))
			var state = World.state
			var allowed: Array = ["caravan_guard", "player_team", "disband"]
			if state.caravans.has(caravan_id):
				var c = state.caravans[caravan_id]
				var cur_loc_id: String = String(c.get("current_location_id", ""))
				if cur_loc_id != "":
					var loc = World.get_location(cur_loc_id)
					if not loc.is_empty():
						allowed.append("location_garrison")
			return {
				"caravan_id": caravan_id,
				"left_type": "caravan_guard",
				"left_data": {"caravan_id": caravan_id},
				"right_type": "player_team",
				"right_data": {},
				"allowed_panels": allowed,
			}
		"military_transfer":
			return payload.duplicate(true)
	return payload.duplicate(true)
