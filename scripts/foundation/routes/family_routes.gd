class_name FamilyRoutes
extends RefCounted

## 家族系统路由定义

const ROUTES = {
	"family.info": {
		"page_id": "family",
		"description": "家族信息",
		"required_context": ["family_id"],
		"implemented": true,
		"permission_rule": "",
	},
	"family.private_caravan": {
		"page_id": "caravan",
		"description": "家族私商",
		"required_context": ["family_id"],
		"default_context": {"caravan_scope": "family"},
		"implemented": true,
		"permission_rule": "",
	},
}

static func get_route(route_id: String) -> Dictionary:
	return ROUTES.get(route_id, {})

static func get_all_routes() -> Dictionary:
	return ROUTES
