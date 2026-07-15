## 存档核心服务
## 保存、读取、自动存档的统一入口
## 不修改存档格式，仅封装 SaveManager autoload 的核心操作
class_name SaveService
extends RefCounted


## 保存当前游戏
## slot_name: 存档名称（用于生成 slot_id）
static func save_game(slot_name: String) -> bool:
	if slot_name.strip_edges() == "":
		push_warning("SaveService.save_game: slot_name 为空")
		return false
	return SaveManager.save_game(slot_name, _get_world_state())


## 读取存档
## slot_id: 存档槽 ID
## 返回 WorldState 或 null
static func load_game(slot_id: String) -> Variant:
	if slot_id.strip_edges() == "":
		push_warning("SaveService.load_game: slot_id 为空")
		return null
	return SaveManager.load_game(slot_id)


## 检查存档是否存在
static func has_save(slot_id: String) -> bool:
	return SaveManager.has_save(slot_id)


## 删除存档
static func delete_save(slot_id: String) -> bool:
	return SaveManager.delete_save(slot_id)


## 列出所有存档
## 返回 Array[Dictionary]，每项包含 slot_id 和 display_name
static func list_saves() -> Array:
	return SaveManager.list_saves()


## 自动存档
## 使用固定 slot_id "autosave"，在关键节点调用
static func auto_save() -> bool:
	# TODO: 在合适时机（月份推进、进入/退出地点等）调用此方法
	# TODO: 可配置自动存档频率（关联 Game Parameters）
	if not Engine.has_singleton("SaveManager") and not ClassDB.class_exists("SaveManager"):
		return false
	return SaveManager.save_game("autosave", _get_world_state())


## 快速存档（简易入口，由 Game autoload 转发）
static func quick_save(slot_name: String) -> bool:
	return save_game(slot_name)


## 快速读取（简易入口，由 Game autoload 转发）
static func quick_load(slot_id: String) -> Variant:
	return load_game(slot_id)


## 获取存档目录路径
static func get_save_dir() -> String:
	return "user://saves"


## 获取存档版本号
static func get_save_version() -> int:
	return 1  # 与 SaveManager.SAVE_VERSION 保持同步


## 获取世界状态引用
static func _get_world_state():
	if Engine.has_singleton("World"):
		return World.state
	return null
