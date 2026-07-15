## Foundation 基础系统门面
## 所有跨系统 UI 访问必须经过 Foundation
extends Node

const FeatureGateway = preload("res://scripts/foundation/feature/feature_gateway.gd")
const FeatureAuditService = preload("res://scripts/foundation/feature/feature_audit_service.gd")
const FeatureRouteRegistry = preload("res://scripts/foundation/feature/feature_route_registry.gd")
const FeatureMetadataService = preload("res://scripts/foundation/feature/feature_metadata_service.gd")

var ui_router: Node = null
var is_setup: bool = false
var _gateway: FeatureGateway = null

func setup(router: Node) -> void:
	ui_router = router
	_gateway = FeatureGateway.new()
	_gateway.setup(router)
	is_setup = true

## 通过 system_id + feature_id 打开功能
func open_feature(system_id: StringName, feature_id: StringName, context: Dictionary = {}) -> void:
	if _gateway == null:
		push_error("Foundation not set up. Call setup() first.")
		return
	_gateway.open_feature(system_id, feature_id, context)

## 通过 "system.feature" 格式的 action 打开功能
func open_action(action: StringName, context: Dictionary = {}) -> void:
	if _gateway == null:
		push_error("Foundation not set up. Call setup() first.")
		return
	_gateway.open_action(action, context)


## 检查功能是否在路由中登记
func has_feature(system_id: StringName, feature_id: StringName) -> bool:
	var registry: FeatureRouteRegistry = _gateway.get_registry() if _gateway != null else FeatureRouteRegistry.new()
	return not registry.get_route(system_id, feature_id).is_empty()


## 获取功能描述，优先合并 feature.json，再补充 route 默认值
func get_feature_descriptor(full_id: StringName) -> Dictionary:
	var action_str: String = String(full_id)
	var parts: PackedStringArray = action_str.split(".", true, 1)
	if parts.size() != 2:
		return {}
	var registry: FeatureRouteRegistry = _gateway.get_registry() if _gateway != null else FeatureRouteRegistry.new()
	var route: Dictionary = registry.get_route(parts[0], parts[1])
	if route.is_empty():
		return {}
	var metadata_service = FeatureMetadataService.new()
	var metadata: Dictionary = metadata_service.get_metadata(action_str)
	var descriptor: Dictionary = route.duplicate(true)
	for key in metadata:
		descriptor[key] = metadata[key]
	descriptor["system_id"] = String(parts[0])
	descriptor["feature_id"] = String(parts[1])
	descriptor["full_id"] = action_str
	return descriptor

## 执行功能审计，返回审计结果
func audit_features() -> Dictionary:
	return FeatureAuditService.audit_all()
