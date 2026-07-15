## 功能描述符
## 标准化的功能定义数据结构
class_name FeatureDescriptor
extends RefCounted

var system_id: StringName = &""
var feature_id: StringName = &""
var full_id: String = ""
var name: String = ""
var description: String = ""
var implemented: bool = false
var page_id: String = ""
var required_context: Array = []
var permission_rule: String = ""
var entry_sources: Array = []
var default_context: Dictionary = {}


static func from_dict(data: Dictionary) -> FeatureDescriptor:
	var desc = FeatureDescriptor.new()
	desc.system_id = data.get("system_id", &"")
	desc.feature_id = data.get("feature_id", &"")
	desc.full_id = data.get("full_id", data.get("id", data.get("route", "")))
	desc.name = data.get("name", "")
	desc.description = data.get("description", "")
	desc.implemented = data.get("implemented", false)
	desc.page_id = data.get("page_id", "")
	desc.required_context = data.get("required_context", data.get("required_context", []))
	desc.permission_rule = data.get("permission_rule", "")
	desc.entry_sources = data.get("entry_sources", data.get("entry_points", []))
	desc.default_context = data.get("default_context", {})
	return desc


func to_dict() -> Dictionary:
	return {
		"system_id": String(system_id),
		"feature_id": String(feature_id),
		"full_id": full_id,
		"name": name,
		"description": description,
		"implemented": implemented,
		"page_id": page_id,
		"required_context": required_context,
		"permission_rule": permission_rule,
		"entry_sources": entry_sources,
		"default_context": default_context,
	}
