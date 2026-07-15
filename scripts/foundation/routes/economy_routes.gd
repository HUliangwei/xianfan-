class_name EconomyRoutes
extends RefCounted

## 经济系统路由定义

const ROUTES = {
	"economy.location_tax": {
		"page_id": "location_service",
		"description": "地点税收管理",
		"required_context": ["location_id"],
		"default_context": {"mode": "office", "sub_panel": "tax"},
		"implemented": true,
		"permission_rule": "",
	},
	"economy.location_warehouse": {
		"page_id": "location_service",
		"description": "地点仓库管理",
		"required_context": ["location_id"],
		"default_context": {"mode": "office", "sub_panel": "warehouse"},
		"implemented": true,
		"permission_rule": "",
	},
	"economy.market": {
		"page_id": "market",
		"description": "市场交易",
		"required_context": [],
		"implemented": true,
		"permission_rule": "",
	},
	"economy.kingdom_caravan": {
		"page_id": "caravan",
		"description": "王国官商",
		"required_context": ["kingdom_id"],
		"implemented": true,
		"permission_rule": "",
	},
	"economy.family_caravan": {
		"page_id": "caravan",
		"description": "家族私商",
		"required_context": ["family_id"],
		"implemented": true,
		"permission_rule": "",
	},
	"economy.auction": {
		"page_id": "auction",
		"description": "拍卖行",
		"required_context": [],
		"implemented": true,
		"permission_rule": "",
	},
	"economy.industry": {
		"page_id": "industry",
		"description": "产业管理",
		"required_context": [],
		"implemented": true,
		"permission_rule": "",
	},
	"economy.industry_blueprints": {
		"page_id": "industry",
		"description": "产业蓝图",
		"required_context": [],
		"default_context": {"action": "blueprints"},
		"implemented": true,
		"permission_rule": "",
	},
	"economy.line_upgrade": {
		"page_id": "industry",
		"description": "产线升级",
		"required_context": ["industry_id"],
		"default_context": {"action": "line_upgrade"},
		"implemented": true,
		"permission_rule": "",
	},
	"economy.butler_ai": {
		"page_id": "industry",
		"description": "管家 AI 配置",
		"required_context": ["npc_id"],
		"default_context": {"action": "butler_ai"},
		"implemented": true,
		"permission_rule": "",
	},
	"economy.village_production": {
		"page_id": "location_service",
		"description": "村庄资源点",
		"required_context": ["location_id"],
		"default_context": {"mode": "office", "sub_panel": "village_production"},
		"implemented": true,
		"permission_rule": "",
	},
}

static func get_route(route_id: String) -> Dictionary:
	return ROUTES.get(route_id, {})

static func get_all_routes() -> Dictionary:
	return ROUTES
