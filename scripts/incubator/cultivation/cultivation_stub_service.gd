## 修仙系统存根服务
## 修仙功能尚未稳定，暂时使用存根服务
class_name CultivationStubService
extends RefCounted


## 返回修仙系统当前状态
static func get_status() -> Dictionary:
	return {
		"implemented": false,
		"status": "planned",
		"message": "修仙系统尚未接入，设计未稳定",
	}
