class_name MilitaryTransferService
extends RefCounted

## 士兵调整统一服务
## 整合调度所有士兵调动逻辑

const SoldierTransferService = preload("res://scripts/military/soldiers/soldier_transfer_service.gd")
const SoldierRosterService = preload("res://scripts/military/soldiers/soldier_roster_service.gd")
const SoldierDisbandService = preload("res://scripts/military/soldiers/soldier_disband_service.gd")

## 执行士兵转移
static func execute_transfer(state, from_type: String, to_type: String, from_data: Dictionary, to_data: Dictionary, soldier_type: String, count: int) -> Dictionary:
	if count <= 0:
		return {"success": false, "message": "数量必须大于0"}
	if from_type == to_type:
		return {"success": false, "message": "不能转移到同一栏位"}
	if from_type == "disband":
		return {"success": false, "message": "解散栏位不能转出"}

	if not SoldierTransferService.can_move(state, from_type, from_data, soldier_type, count):
		return {"success": false, "message": "来源士兵不足"}

	if to_type == "disband":
		return SoldierDisbandService.disband(state, from_type, from_data, soldier_type, count)

	SoldierTransferService.remove_from(state, from_type, from_data, soldier_type, count)
	SoldierTransferService.add_to(state, to_type, to_data, soldier_type, count)
	EventBus.world_state_changed.emit()
	return {"success": true, "message": "转移成功"}

## 获取面板数据
static func get_panel_data(state, panel_type: String, data: Dictionary) -> Dictionary:
	return SoldierRosterService.get_soldiers_dict(state, panel_type, data)

## 获取面板标题
static func get_panel_title(state, panel_type: String, data: Dictionary) -> String:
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
			if state.caravans.has(cid):
				var c = state.caravans[cid]
				return "%s护卫" % String(c.get("name", "商队"))
			return "商队护卫"
	return "未知"
