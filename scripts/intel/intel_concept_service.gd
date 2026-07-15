## Intel Concept Service
## 只读：从 feature.json 读取概念百科数据
## 管理操作必须通过 Foundation.open_feature
class_name IntelConceptService
extends RefCounted

const FeatureMetadataService = preload("res://scripts/foundation/feature/feature_metadata_service.gd")


## 系统名称映射
const SYSTEM_NAMES := {
	"system": "基础系统",
	"economy": "经济系统",
	"military": "军事系统",
	"character": "角色系统",
	"location": "地点系统",
	"family": "家族系统",
	"kingdom": "王国系统",
	"intel": "情报系统",
	"companions": "伙伴系统",
	"incubator": "待开发 / 未接入",
}

## 系统排列顺序
const SYSTEM_ORDER := [
	"system", "economy", "military", "character",
	"location", "family", "kingdom", "intel",
	"companions", "incubator",
]

## 游戏内概念定义（非 feature.json 管理的硬编码概念）
const GAME_CONCEPTS := {
	"npc_interaction": [
		{"name": "招揽", "description": "招揽是尝试让NPC加入队伍、家族或阵营的标准事件。"},
		{"name": "过户", "description": "过户是让NPC、资产、产业、村庄或城镇改变归属的标准事件。"},
		{"name": "求婚", "description": "求婚是婚姻与联姻事件入口。"},
		{"name": "刺杀", "description": "刺杀是高风险敌对事件。"},
		{"name": "和好", "description": "和好是修复关系的标准事件。"},
		{"name": "武斗", "description": "武斗是基于石刀布的即时决斗。"},
		{"name": "智斗", "description": "智斗是基于4x4数独的限时对决。"},
		{"name": "劫掠", "description": "劫掠是强制获取NPC物品和金币的敌对事件。"},
	],
	"family_kingdom": [
		{"name": "产业", "description": "产业是家族或个人拥有的生产设施。"},
		{"name": "装备", "description": "装备分为武器、防具、坐骑和饰品四大类。"},
		{"name": "官职", "description": "官职是王国治理体系中的核心角色。"},
		{"name": "商队", "description": "商队是运送货物和资金的运输队伍，分为官商和私商两类。"},
	],
	"market_goods": [
		{"name": "商品", "description": "商品是游戏中可交易的基本单位。"},
	],
	"other": [
		{"name": "灵根", "description": "灵根是角色感应、吸纳和转化天地灵气的先天资质。"},
		{"name": "切磋仙法", "description": "切磋仙法属于修行事件，玩家为凡人时不可用。"},
	],
}


## 获取所有 visible_in_concept=true 的功能列表（从 feature.json 读取）
## 返回 Dictionary[full_id] = Dictionary(元数据)
static func get_visible_features() -> Dictionary:
	var service = FeatureMetadataService.new()
	return service.get_visible_features()


## 按系统分组返回可见功能
## 返回 Dictionary[system_id] = Array[Dictionary]
static func get_features_grouped_by_system() -> Dictionary:
	var visible = get_visible_features()
	var grouped: Dictionary = {}
	for full_id in visible:
		var meta: Dictionary = visible[full_id]
		var system_id: String = String(meta.get("system", meta.get("system_id", "unknown")))
		if not grouped.has(system_id):
			grouped[system_id] = []
		grouped[system_id].append(meta)
	return grouped


## 获取按系统排序的功能列表（概念百科渲染用）
## 返回 Array[Dictionary]，每项包含 system_name, features
static func get_ordered_system_features() -> Array:
	var grouped = get_features_grouped_by_system()
	var result: Array = []
	for system_id in SYSTEM_ORDER:
		if not grouped.has(system_id):
			continue
		result.append({
			"system_id": system_id,
			"system_name": SYSTEM_NAMES.get(system_id, system_id),
			"features": grouped[system_id],
		})
	# 处理未在 SYSTEM_ORDER 中的系统
	for system_id in grouped:
		var found = false
		for s in SYSTEM_ORDER:
			if s == system_id:
				found = true
				break
		if not found:
			result.append({
				"system_id": system_id,
				"system_name": SYSTEM_NAMES.get(system_id, system_id),
				"features": grouped[system_id],
			})
	return result


## 获取游戏内硬编码概念列表
## 返回 Dictionary[category] = Array[Dictionary]
static func get_game_concepts() -> Dictionary:
	return GAME_CONCEPTS.duplicate(true)


## 获取指定分类的游戏概念
static func get_game_concepts_by_category(category: String) -> Array:
	return GAME_CONCEPTS.get(category, [])


## 获取指定功能元数据
static func get_feature_metadata(full_id: String) -> Dictionary:
	var service = FeatureMetadataService.new()
	return service.get_metadata(full_id)


## 按关键字搜索可见功能
static func search_features(keyword: String) -> Array:
	var visible = get_visible_features()
	if keyword.strip_edges() == "":
		return visible.values()
	var lower_keyword = keyword.strip_edges().to_lower()
	var result: Array = []
	for full_id in visible:
		var meta: Dictionary = visible[full_id]
		var name: String = String(meta.get("name", ""))
		var desc: String = String(meta.get("description", ""))
		if name.to_lower().find(lower_keyword) >= 0 or desc.to_lower().find(lower_keyword) >= 0:
			result.append(meta)
	return result
