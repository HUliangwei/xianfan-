class_name MilitaryRoutes
extends RefCounted

## 军事系统路由定义

const ROUTES = {
	"military.transfer": {
		"page_id": "military_transfer",
		"description": "士兵调整界面",
		"required_context": [],
		"implemented": true,
		"permission_rule": "",
	},
	"military.location_garrison": {
		"page_id": "military_transfer",
		"description": "地点驻军管理",
		"required_context": ["location_id"],
		"default_context": {
			"left_type": "location_garrison",
			"right_type": "player_team",
			"allowed_panels": ["location_garrison", "player_team", "disband"],
		},
		"implemented": true,
		"permission_rule": "",
	},
	"military.caravan_guard": {
		"page_id": "military_transfer",
		"description": "商队护卫调整",
		"required_context": ["caravan_id"],
		"default_context": {
			"left_type": "caravan_guard",
			"right_type": "player_team",
			"allowed_panels": ["caravan_guard", "player_team", "disband"],
		},
		"implemented": true,
		"permission_rule": "",
	},
	"military.soldier_recruit": {
		"page_id": "military_transfer",
		"description": "士兵招募",
		"required_context": [],
		"default_context": {"action": "soldier_recruit"},
		"implemented": true,
		"permission_rule": "",
	},
}

static func get_route(route_id: String) -> Dictionary:
	return ROUTES.get(route_id, {})

static func get_all_routes() -> Dictionary:
	return ROUTES
