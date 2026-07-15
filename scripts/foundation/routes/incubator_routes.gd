class_name IncubatorRoutes
extends RefCounted

## 孵化区路由定义
## 尚未稳定、未归类的新功能临时存放在此

const ROUTES = {
	"incubator.cultivation_entry": {
		"page_id": "",
		"description": "修仙入口（未接入）",
		"required_context": [],
		"implemented": false,
		"permission_rule": "",
	},
	"incubator.sect": {
		"page_id": "",
		"description": "仙门（未接入）",
		"required_context": [],
		"implemented": false,
		"permission_rule": "",
	},
	"incubator.secret_realm": {
		"page_id": "",
		"description": "秘境（未接入）",
		"required_context": [],
		"implemented": false,
		"permission_rule": "",
	},
}

static func get_route(route_id: String) -> Dictionary:
	return ROUTES.get(route_id, {})

static func get_all_routes() -> Dictionary:
	return ROUTES
