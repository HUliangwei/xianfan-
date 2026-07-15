class_name PlayerRoutes
extends RefCounted

static func get_all_routes() -> Dictionary:
	return {
		"player.inventory": {
			"page_id": "inventory",
			"title": "背包",
		},
		"player.team": {
			"page_id": "team",
			"title": "队伍",
		},
		"player.codex": {
			"page_id": "codex",
			"title": "图鉴",
		},
	}
