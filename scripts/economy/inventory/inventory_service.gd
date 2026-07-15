class_name InventoryService
extends RefCounted


## 获取物品数据
static func get_item(state, item_id: String) -> Dictionary:
	if state == null:
		return {}
	return state.items.get(item_id, {})


## 发现物品（添加到已发现列表）
static func discover_item(state, item_id: String) -> void:
	if state == null:
		return
	var discovered: Array = state.flags.get("discovered_item_ids", [])
	var key: String = String(item_id)
	if key != "" and not discovered.has(key):
		discovered.append(key)
	state.flags["discovered_item_ids"] = discovered


## 检查物品是否已发现
static func is_item_discovered(state, item_id: String) -> bool:
	if state == null:
		return false
	return state.flags.get("discovered_item_ids", []).has(String(item_id))


## 获取指定分类的图鉴条目
static func get_codex_entries(state, category: String) -> Array:
	var result: Array = []
	if state == null:
		return result
	for entry in state.codex_entries.values():
		if String(entry.get("category", "")) == category:
			result.append(entry)
	return result


## 检查图鉴条目是否已发现
static func is_codex_discovered(state, entry_id: String) -> bool:
	if state == null:
		return false
	return state.flags.get("discovered_codex_ids", []).has(String(entry_id))


## 发现图鉴条目（添加到已发现列表）
static func discover_codex(state, entry_id: String) -> void:
	if state == null:
		return
	var discovered: Array = state.flags.get("discovered_codex_ids", [])
	var key: String = String(entry_id)
	if key != "" and not discovered.has(key):
		discovered.append(key)
	state.flags["discovered_codex_ids"] = discovered


## 获取玩家背包
static func get_inventory(state) -> Dictionary:
	if state == null:
		return {}
	return state.inventory


## 获取玩家装备
static func get_equipment(state) -> Dictionary:
	if state == null:
		return {}
	return state.equipment
