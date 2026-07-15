class_name LocationRoutes
extends RefCounted

## 地点系统路由定义

const ROUTES = {
	"location.scene": {
		"page_id": "location_scene",
		"description": "地点小场景",
		"required_context": ["location_id"],
		"implemented": true,
		"permission_rule": "",
	},
	"location.palace": {
		"page_id": "palace_scene",
		"description": "王宫界面",
		"required_context": ["location_id", "kingdom_id"],
		"implemented": true,
		"permission_rule": "enter_palace",
	},
	"location.office": {
		"page_id": "location_service",
		"description": "城主府/村长家办事界面",
		"required_context": ["location_id"],
		"default_context": {"mode": "office", "sub_panel": "overview"},
		"implemented": true,
		"permission_rule": "",
	},
	"location.outskirts": {
		"page_id": "village_outskirts",
		"description": "村庄郊外",
		"required_context": ["location_id"],
		"implemented": true,
		"permission_rule": "",
	},
	"location.tavern": {
		"page_id": "tavern",
		"description": "酒馆场景",
		"required_context": ["location_id"],
		"default_context": {"from_location_scene": true, "return_action": "location.scene"},
		"implemented": true,
		"permission_rule": "",
	},
	"location.stay": {
		"page_id": "feature_stub",
		"description": "地点停留",
		"required_context": ["location_id"],
		"implemented": true,
		"permission_rule": "",
	},
	"location.service": {
		"page_id": "location_service",
		"description": "地点服务面板",
		"required_context": ["location_id"],
		"implemented": true,
		"permission_rule": "",
	},
	"location.info": {
		"page_id": "location_service",
		"description": "地点信息",
		"required_context": ["location_id"],
		"default_context": {"sub_panel": "info"},
		"implemented": true,
		"permission_rule": "",
	},
	"location.villages": {
		"page_id": "location_service",
		"description": "地点下辖村庄",
		"required_context": ["location_id"],
		"default_context": {"sub_panel": "villages"},
		"implemented": true,
		"permission_rule": "",
	},
}

static func get_route(route_id: String) -> Dictionary:
	return ROUTES.get(route_id, {})

static func get_all_routes() -> Dictionary:
	return ROUTES
