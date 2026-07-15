extends Control
class_name UiPage

signal close_requested
signal action_requested(action: StringName, payload: Dictionary)

enum CachePolicy {
	PERSISTENT,
	CACHE_AFTER_OPEN,
	CACHE_WHILE_LOCATION_ACTIVE,
	NO_CACHE,
}

@export var page_id: StringName
@export var cache_policy: CachePolicy = CachePolicy.CACHE_AFTER_OPEN

var _context: Dictionary = {}


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	visible = true
	refresh()


func on_hide() -> void:
	visible = false


func refresh() -> void:
	pass


func reset_page_state() -> void:
	_context.clear()


func get_context() -> Dictionary:
	return _context.duplicate(true)
