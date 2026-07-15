class_name IntelRoutes
extends RefCounted

## 情报系统路由定义

const ROUTES = {
	"intel.concept": {
		"page_id": "intel",
		"description": "概念百科",
		"required_context": [],
		"implemented": true,
		"permission_rule": "",
	},
	"intel.location_overview": {
		"page_id": "intel",
		"description": "地点一览",
		"required_context": [],
		"default_context": {"action": "location_overview"},
		"implemented": true,
		"permission_rule": "",
	},
	"intel.player_home": {
		"page_id": "intel",
		"description": "玩家住宅情报",
		"required_context": ["location_id"],
		"default_context": {"action": "player_home"},
		"implemented": true,
		"permission_rule": "",
	},
	"intel.soldier_recruit": {
		"page_id": "intel",
		"description": "士兵招募情报",
		"required_context": ["location_id"],
		"default_context": {"action": "soldier_recruit"},
		"implemented": true,
		"permission_rule": "",
	},
	"intel.npc_residence": {
		"page_id": "intel",
		"description": "NPC 住宅情报",
		"required_context": ["location_id"],
		"default_context": {"action": "npc_residence"},
		"implemented": true,
		"permission_rule": "",
	},
}

static func get_route(route_id: String) -> Dictionary:
	return ROUTES.get(route_id, {})

static func get_all_routes() -> Dictionary:
	return ROUTES
