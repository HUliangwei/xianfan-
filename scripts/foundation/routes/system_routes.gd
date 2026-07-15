class_name SystemRoutes
extends RefCounted

## 基础系统路由定义

const ROUTES = {
	"system.settings": {
		"page_id": "settings",
		"description": "设置",
		"required_context": [],
		"implemented": true,
		"permission_rule": "",
	},
	"system.api_settings": {
		"page_id": "settings",
		"description": "API 设置（AI 模型配置）",
		"required_context": [],
		"implemented": true,
		"permission_rule": "",
	},
	"system.environment": {
		"page_id": "game_environment_page",
		"description": "游戏环境参数",
		"required_context": [],
		"implemented": true,
		"permission_rule": "",
	},
	"system.developer": {
		"page_id": "system",
		"description": "开发者模式",
		"required_context": [],
		"implemented": false,
		"permission_rule": "",
	},
	"system.feature_stub": {
		"page_id": "feature_stub",
		"description": "功能未接入提示",
		"required_context": [],
		"implemented": true,
		"permission_rule": "",
	},
	"system.save_load": {
		"page_id": "save_load",
		"description": "存读档",
		"required_context": [],
		"implemented": true,
		"permission_rule": "",
	},
	"system.feature_audit": {
		"page_id": "system",
		"description": "检查功能登记",
		"required_context": [],
		"implemented": true,
		"permission_rule": "",
	},
}

static func get_route(route_id: String) -> Dictionary:
	return ROUTES.get(route_id, {})

static func get_all_routes() -> Dictionary:
	return ROUTES
