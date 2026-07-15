class_name KingdomRoutes
extends RefCounted

## 王国系统路由定义

const ROUTES = {
	"kingdom.info": {
		"page_id": "kingdom",
		"description": "王国信息",
		"required_context": ["kingdom_id"],
		"implemented": true,
		"permission_rule": "",
	},
	"kingdom.official_caravan": {
		"page_id": "caravan",
		"description": "王国官商",
		"required_context": ["kingdom_id"],
		"default_context": {"caravan_scope": "kingdom"},
		"implemented": true,
		"permission_rule": "",
	},
}

static func get_route(route_id: String) -> Dictionary:
	return ROUTES.get(route_id, {})

static func get_all_routes() -> Dictionary:
	return ROUTES
