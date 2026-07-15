## 存档数据迁移和版本兼容服务
## 处理存档版本升级、旧字段兼容、数据格式转换
## 不修改存档格式，仅在读取时做运行时补全
class_name SaveMigrationService
extends RefCounted


## 当前存档版本号
const CURRENT_VERSION: int = 1

## 版本迁移记录（未来扩展）
## key: 旧版本号, value: 迁移目标版本号
const MIGRATION_MAP: Dictionary = {}

## 已知需补全的默认字段
const DEFAULT_FIELDS: Dictionary = {
	"version": CURRENT_VERSION,
	"personal_money": {"player": 0},
	"followers": [],
	"player_soldiers": 0,
	"player_soldier_units": [],
	"flags": {},
	"codex_entries": {},
	"items": {},
	"equipment": {},
	"inventory": {},
	"map_messages": [],
}


## 对存档字典执行迁移
## data: 原始存档字典
## 返回: 迁移后的字典（不修改原始数据）
static func migrate_save_data(data: Dictionary) -> Dictionary:
	if data.is_empty():
		return data
	var result: Dictionary = data.duplicate(true)
	var save_version: int = int(result.get("version", 0))

	# 按版本顺序执行迁移
	if save_version < 1:
		result = _migrate_v0_to_v1(result)

	return result


## 检查存档是否需要迁移
static func needs_migration(data: Dictionary) -> bool:
	var save_version: int = int(data.get("version", 0))
	return save_version < CURRENT_VERSION


## 获取存档版本号
static func get_save_version(data: Dictionary) -> int:
	return int(data.get("version", 0))


## 补全缺失字段（运行时补全，不写回存档）
## 在读取存档后、创建 WorldState 前调用
static func backfill_missing_fields(data: Dictionary) -> Dictionary:
	if data.is_empty():
		return data
	var result: Dictionary = data.duplicate(true)
	for key in DEFAULT_FIELDS:
		if not result.has(key):
			result[key] = DEFAULT_FIELDS[key].duplicate(true)
	return result


## 检查存档数据是否完整（用于调试）
## 返回缺失字段列表
static func get_missing_fields(data: Dictionary) -> Array:
	var missing: Array = []
	for key in DEFAULT_FIELDS:
		if not data.has(key):
			missing.append(key)
	return missing


## 验证存档数据基本合法性
## 返回验证结果字典，包含 valid: bool 和 errors: Array
static func validate_save_data(data: Dictionary) -> Dictionary:
	var errors: Array = []
	if not data.has("player_name"):
		errors.append("缺少 player_name")
	if not data.has("current_year"):
		errors.append("缺少 current_year")
	if not data.has("current_month"):
		errors.append("缺少 current_month")
	if not data.has("families"):
		errors.append("缺少 families")
	if not data.has("npcs"):
		errors.append("缺少 npcs")
	if not data.has("locations"):
		errors.append("缺少 locations")
	if not data.has("kingdoms"):
		errors.append("缺少 kingdoms")
	return {
		"valid": errors.is_empty(),
		"errors": errors
	}


## v0 → v1 迁移
## 初始版本标记
static func _migrate_v0_to_v1(data: Dictionary) -> Dictionary:
	# TODO: 未来需要时添加具体迁移逻辑
	data["version"] = 1
	return data
