class_name CompanionsRoutes
extends RefCounted

## 伙伴系统路由定义

const ROUTES = {
	"companions.pet_capture": {
		"page_id": "pet",
		"description": "宠物捕捉",
		"required_context": [],
		"default_context": {"action": "pet_capture"},
		"implemented": true,
		"permission_rule": "",
	},
}

static func get_route(route_id: String) -> Dictionary:
	return ROUTES.get(route_id, {})

static func get_all_routes() -> Dictionary:
	return ROUTES
