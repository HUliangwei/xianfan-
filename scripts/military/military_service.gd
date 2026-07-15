class_name MilitaryService
extends RefCounted

## 子服务
const SoldierTransferService = preload("res://scripts/military/soldiers/soldier_transfer_service.gd")
const SoldierRosterService = preload("res://scripts/military/soldiers/soldier_roster_service.gd")

## 士兵移动规则检查
## 支持的移动类型：
## player_team -> location_garrison
## location_garrison -> player_team
## player_team -> caravan_guard
## location_garrison -> caravan_guard
## caravan_guard -> player_team
## caravan_guard -> location_garrison
## 任意 -> disband (普通士兵可解散，NPC/玩家不可解散)
static func can_transfer(from_type: String, to_type: String, data: Dictionary) -> bool:
	if from_type == to_type:
		return false
	# 所有类型都可以转入 disband
	if to_type == "disband":
		return true
	# 所有类型都可以相互转移（除 disband 外）
	if from_type == "disband":
		return false
	return true

## 执行士兵转移（委托给 SoldierTransferService）
## 返回 {"success": bool, "message": String}
static func transfer(state, from_type: String, to_type: String, from_data: Dictionary, to_data: Dictionary, soldier_type: String, count: int) -> Dictionary:
	if not can_transfer(from_type, to_type, {}):
		return {"success": false, "message": "不可转移"}

	# 委托验证
	if not SoldierTransferService.can_move(state, from_type, from_data, soldier_type, count):
		return {"success": false, "message": "来源士兵不足"}

	# 委托执行移除与添加
	SoldierTransferService.remove_from(state, from_type, from_data, soldier_type, count)
	SoldierTransferService.add_to(state, to_type, to_data, soldier_type, count)
	return {"success": true, "message": "转移成功"}

## 获取面板中士兵数据（委托给 SoldierRosterService）
static func get_panel_soldiers(state, panel_type: String, data: Dictionary) -> Dictionary:
	return SoldierRosterService.get_soldiers_dict(state, panel_type, data)

## 获取面板标题（保留在此处，纯展示逻辑）
static func get_panel_title(panel_type: String, data: Dictionary) -> String:
	match panel_type:
		"player_team":
			return "玩家队伍"
		"disband":
			return "解散"
		"location_garrison":
			var loc_id: String = String(data.get("location_id", ""))
			var loc = World.get_location(loc_id)
			if not loc.is_empty():
				return "%s驻军" % String(loc.get("name", "地点"))
			return "地点驻军"
		"caravan_guard":
			var cid: String = String(data.get("caravan_id", ""))
			if World.state.caravans.has(cid):
				var c = World.state.caravans[cid]
				return "%s护卫" % String(c.get("name", "商队"))
			return "商队护卫"
	return "未知"
