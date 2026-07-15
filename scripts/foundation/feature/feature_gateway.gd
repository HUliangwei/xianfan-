## 功能网关
## 统一处理功能打开、权限检查、上下文验证
class_name FeatureGateway
extends RefCounted

const FeatureRouteRegistry = preload("res://scripts/foundation/feature/feature_route_registry.gd")
const FeatureAccessService = preload("res://scripts/foundation/feature/feature_access_service.gd")
const FeatureStubService = preload("res://scripts/foundation/feature/feature_stub_service.gd")

var _router: Node = null
var _registry: FeatureRouteRegistry = null


func setup(router: Node) -> void:
	_router = router
	_registry = FeatureRouteRegistry.new()


## 通过 system_id + feature_id 打开功能
func open_feature(system_id: StringName, feature_id: StringName, context: Dictionary = {}) -> void:
	# 1. 检查 system_id 是否存在
	if not _registry.has_system(system_id):
		FeatureStubService.open_stub(_router, {
			"system_id": system_id,
			"feature_id": feature_id,
			"reason": "未知系统",
			"detail": "system_id '%s' 未在路由注册表中登记" % system_id,
			"original_context": context,
		})
		return

	# 2. 获取路由配置
	var route = _registry.get_route(system_id, feature_id)
	if route.is_empty():
		FeatureStubService.open_stub(_router, {
			"system_id": system_id,
			"feature_id": feature_id,
			"reason": "未知功能",
			"detail": "feature_id '%s' 未在系统 '%s' 中登记" % [feature_id, system_id],
			"original_context": context,
		})
		return

	# 3. 检查 implemented
	if route.get("implemented", true) == false:
		FeatureStubService.open_stub(_router, {
			"system_id": system_id,
			"feature_id": feature_id,
			"page_id": route.get("page_id", ""),
			"reason": "功能尚未接入",
			"detail": route.get("description", "该功能尚未实现"),
			"required_context": route.get("required_context", []),
			"original_context": context,
		})
		return

	# 4. 检查 required_context
	var required: Array = route.get("required_context", [])
	var missing_fields: Array = []
	for field_name in required:
		if not context.has(field_name):
			missing_fields.append(field_name)
	if not missing_fields.is_empty():
		FeatureStubService.open_stub(_router, {
			"system_id": system_id,
			"feature_id": feature_id,
			"page_id": route.get("page_id", ""),
			"reason": "缺少必要参数",
			"detail": "缺少上下文字段：%s" % ", ".join(missing_fields),
			"required_context": required,
			"received_context_keys": context.keys(),
			"original_context": context,
		})
		return

	# 5. 检查权限
	var permission_rule: String = route.get("permission_rule", "")
	if permission_rule != "":
		var has_access = FeatureAccessService.check(permission_rule, context)
		if not has_access:
			FeatureStubService.open_stub(_router, {
				"system_id": system_id,
				"feature_id": feature_id,
				"page_id": route.get("page_id", ""),
				"reason": "权限不足",
				"detail": "需要权限 '%s'" % permission_rule,
				"permission_rule": permission_rule,
				"original_context": context,
			})
			return

	# 6. 合并 default_context
	var final_context: Dictionary = context.duplicate(true)
	var default_ctx = route.get("default_context", {})
	for key in default_ctx:
		if not final_context.has(key):
			final_context[key] = default_ctx[key]

	# 7. 打开页面
	var page_id: StringName = route.get("page_id", "")
	if page_id == "":
		FeatureStubService.open_stub(_router, {
			"system_id": system_id,
			"feature_id": feature_id,
			"reason": "缺少页面配置",
			"detail": "该功能未配置 page_id",
			"original_context": context,
		})
		return
	if _router != null and _router.has_method("get_registered_page_ids"):
		var registered_pages: Array = _router.get_registered_page_ids()
		if not registered_pages.has(page_id):
			FeatureStubService.open_stub(_router, {
				"system_id": system_id,
				"feature_id": feature_id,
				"page_id": page_id,
				"reason": "页面未注册",
				"detail": "page_id '%s' 未在 UiPageRegistry 中注册" % page_id,
				"original_context": context,
			})
			return

	_router.open_page(page_id, final_context)


## 通过 "system.feature" 格式的 action 打开功能
func open_action(action: StringName, context: Dictionary = {}) -> void:
	var action_str: String = String(action)
	var parts = action_str.split(".", true, 1)
	if parts.size() != 2:
		FeatureStubService.open_stub(_router, {
			"system_id": &"unknown",
			"feature_id": action,
			"reason": "无效的 action 格式",
			"detail": "action '%s' 不符合 'system.feature' 格式" % action_str,
			"original_context": context,
		})
		return
	open_feature(parts[0], parts[1], context)


## 获取路由注册表（供审计使用）
func get_registry() -> FeatureRouteRegistry:
	return _registry
