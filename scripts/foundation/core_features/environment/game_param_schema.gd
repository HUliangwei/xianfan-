class_name GameParamSchema
extends RefCounted

const GameParamRegistry = preload("res://scripts/foundation/core_features/environment/game_param_registry.gd")

var _schema: Dictionary = {}


func _init() -> void:
	_schema = GameParamRegistry.load_schema()


func has_param(key: String) -> bool:
	return _schema.has(key)


func get_schema(key: String) -> Dictionary:
	return _schema.get(key, {}).duplicate(true)


func get_all() -> Dictionary:
	return _schema.duplicate(true)
