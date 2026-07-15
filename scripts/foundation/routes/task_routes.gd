class_name TaskRoutes
extends RefCounted

static func get_all_routes() -> Dictionary:
	return {
		"task.main": {
			"page_id": "task",
			"title": "任务",
		},
	}
