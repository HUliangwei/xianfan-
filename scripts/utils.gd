extends RefCounted
class_name Utils

## 加权随机选择
## items: 字典数组，每个字典需包含 "weight" 字段
## 返回: 选中的字典项，若输入为空返回空字典
static func weighted_pick(items: Array) -> Dictionary:
	if items.is_empty():
		return {}
	var total_weight = 0
	for item in items:
		total_weight += int(item.get("weight", 0))
	if total_weight <= 0:
		return {}
	var roll = randi() % total_weight
	var cumulative = 0
	for item in items:
		cumulative += int(item.get("weight", 0))
		if roll < cumulative:
			return item
	return items.back() if items.size() > 0 else {}


## 截断列表到最大长度，超出时从头部移除
static func trim_list(arr: Array, max_size: int) -> void:
	while arr.size() > max_size:
		arr.pop_front()


## 格式化货物字典为可读文本
## goods: {"grain": 5, "wine": 3} -> "粮食×5 酒×3"
static func format_goods(goods: Dictionary) -> String:
	if goods.is_empty():
		return "无"
	var parts = []
	for key in goods.keys():
		var amount = int(goods.get(key, 0))
		if amount > 0:
			parts.append("%s×%d" % [String(key), amount])
	if parts.is_empty():
		return "无"
	return " ".join(parts)


## 将数组转为以 id 为键的字典
## 支持嵌套结构 {"value": [...]} 和直接 {"id": ...} 两种格式
static func array_to_dictionary(items: Array) -> Dictionary:
	var result = {}
	for item in items:
		if item is Dictionary and item.has("value") and item.get("value", []) is Array:
			for child in item.get("value", []):
				if child is Dictionary and child.has("id"):
					result[String(child.get("id", ""))] = child
		elif item is Dictionary and item.has("id"):
			result[String(item.get("id", result.size()))] = item
	return result


## 规范化百科条目为统一字典格式
static func normalize_codex_entries(entries) -> Dictionary:
	var result = {}
	if entries is Array:
		return array_to_dictionary(entries)
	if entries is Dictionary:
		for key in entries.keys():
			var entry = entries[key]
			if entry is Dictionary and entry.has("value") and entry.get("value", []) is Array:
				for child in entry.get("value", []):
					if child is Dictionary and String(child.get("id", "")) != "":
						result[String(child.get("id", ""))] = child
			elif entry is Dictionary and String(entry.get("id", "")) != "":
				result[String(entry.get("id", ""))] = entry
	return result


## 生成排序后的关系键（确保 A-B 和 B-A 返回相同键）
static func relation_key(id_a: String, id_b: String) -> String:
	if id_a < id_b:
		return "%s_%s" % [id_a, id_b]
	return "%s_%s" % [id_b, id_a]


## 格式化游戏时间为可读文本
static func format_time_text(year: int, month: int, day: int, hour: int) -> String:
	return "%d年%d月%d日 %02d时" % [year, month, day, hour]
