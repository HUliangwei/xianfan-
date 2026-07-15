## 功能访问权限检查服务
class_name FeatureAccessService
extends RefCounted


## 检查是否拥有指定权限
## context 中可包含额外的权限判断上下文
static func check(permission_rule: String, context: Dictionary = {}) -> bool:
	# TODO: 实现完整的权限系统
	# 当前阶段：所有权限检查通过（开发阶段）
	# 后续根据 permission_rule 实现角色职位、家族权限、王国权限等判断

	if permission_rule == "":
		return true

	# 开发阶段全部放行
	return true
