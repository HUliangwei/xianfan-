## 功能未接入/失败兜底服务
## 所有无法正常打开的功能统一进入 FeatureStubPage
class_name FeatureStubService
extends RefCounted


## 打开 FeatureStubPage，显示失败原因
static func open_stub(router: Node, stub_info: Dictionary) -> void:
	var context: Dictionary = {
		"stub_system_id": stub_info.get("system_id", ""),
		"stub_feature_id": stub_info.get("feature_id", ""),
		"stub_page_id": stub_info.get("page_id", ""),
		"stub_reason": stub_info.get("reason", "功能访问失败"),
		"stub_detail": stub_info.get("detail", ""),
		"stub_required_context": stub_info.get("required_context", []),
		"stub_received_context_keys": stub_info.get("received_context_keys", []),
		"stub_permission_rule": stub_info.get("permission_rule", ""),
		"original_context": stub_info.get("original_context", {}),
	}
	router.open_page(&"feature_stub", context)
