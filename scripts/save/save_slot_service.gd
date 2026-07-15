## 存档槽管理服务
## 存档槽创建、枚举、信息查询
## 不修改存档格式，仅提供槽位管理接口
class_name SaveSlotService
extends RefCounted

const SaveService = preload("res://scripts/save/save_service.gd")

## 默认存档槽前缀
const SLOT_PREFIX: String = "save_"

## 自动存档槽 ID
const AUTO_SAVE_SLOT: String = "autosave"

## 快速存档槽 ID
const QUICK_SAVE_SLOT: String = "quicksave"

## 最大存档数量限制（0 表示不限制）
const MAX_SAVE_SLOTS: int = 100


## 获取所有存档槽信息
## 返回 Array[Dictionary]，按保存时间排序
static func get_all_slots() -> Array:
	var saves: Array = SaveService.list_saves()
	return saves


## 获取存档槽详情
## slot_id: 存档槽 ID
## 返回包含 slot_id, display_name, year, month, day, player_name 等字段的字典
static func get_slot_info(slot_id: String) -> Dictionary:
	var saves: Array = SaveService.list_saves()
	for save_info in saves:
		if String(save_info.get("slot_id", "")) == slot_id:
			return save_info
	return {}


## 生成下一个可用存档槽 ID
## 返回格式: save_NNN
static func get_next_slot_id() -> String:
	var saves: Array = SaveService.list_saves()
	var max_num: int = 0
	for save_info in saves:
		var sid: String = String(save_info.get("slot_id", ""))
		if sid.begins_with(SLOT_PREFIX):
			var num_str: String = sid.trim_prefix(SLOT_PREFIX)
			if num_str.is_valid_int():
				max_num = max(max_num, int(num_str))
	return "%s%03d" % [SLOT_PREFIX, max_num + 1]


## 从用户输入名称生成存档槽 ID
## 对特殊字符做安全替换
static func sanitize_slot_name(raw_name: String) -> String:
	var text: String = raw_name.strip_edges()
	if text == "":
		text = "未命名"
	var output: String = ""
	for i in range(text.length()):
		var code: int = text.unicode_at(i)
		# 替换常见危险字符
		if code == 32 or code == 34 or code == 42 or code == 47 or \
		   code == 58 or code == 60 or code == 62 or code == 63 or \
		   code == 92 or code == 124:
			output += "_"
		else:
			output += text.substr(i, 1)
	if output == "":
		output = "save_001"
	return output


## 检查存档槽 ID 是否合法
static func is_valid_slot_id(slot_id: String) -> bool:
	if slot_id.strip_edges() == "":
		return false
	# 不允许包含路径分隔符
	if "/" in slot_id or "\\" in slot_id:
		return false
	# 不允许以点开头
	if slot_id.begins_with("."):
		return false
	return true


## 检查是否达到存档槽上限
static func is_slot_limit_reached() -> bool:
	if MAX_SAVE_SLOTS <= 0:
		return false
	return SaveService.list_saves().size() >= MAX_SAVE_SLOTS


## 检查是否为自动存档槽
static func is_auto_save_slot(slot_id: String) -> bool:
	return slot_id == AUTO_SAVE_SLOT


## 检查是否为快速存档槽
static func is_quick_save_slot(slot_id: String) -> bool:
	return slot_id == QUICK_SAVE_SLOT


## 获取自动存档信息
static func get_auto_save_info() -> Dictionary:
	return get_slot_info(AUTO_SAVE_SLOT)


## 检查自动存档是否存在
static func has_auto_save() -> bool:
	return SaveService.has_save(AUTO_SAVE_SLOT)


## 格式化存档显示名称
## 从存档数据中提取关键信息生成可读名称
static func format_display_name(slot_id: String, data: Dictionary) -> String:
	var year: int = int(data.get("current_year", 0))
	var month: int = int(data.get("current_month", 0))
	var day: int = int(data.get("current_day", 0))
	var player_name: String = String(data.get("player_name", ""))
	return "%s|%d年%d月%d日|%s" % [slot_id, year, month, day, player_name]
