class_name CharacterRoutes
extends RefCounted

## 角色系统路由定义

const ROUTES = {
	"character.detail": {
		"page_id": "character",
		"description": "角色详情",
		"required_context": [],
		"implemented": true,
		"permission_rule": "",
	},
	"character.service_npc": {
		"page_id": "service_npc",
		"description": "专属 NPC 互动",
		"required_context": ["npc_id"],
		"implemented": true,
		"permission_rule": "",
	},
}

static func get_route(route_id: String) -> Dictionary:
	return ROUTES.get(route_id, {})

static func get_all_routes() -> Dictionary:
	return ROUTES
