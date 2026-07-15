class_name SoldierDisbandService
extends RefCounted

## 士兵解散服务

const SoldierTransferService = preload("res://scripts/military/soldiers/soldier_transfer_service.gd")

## 解散士兵
## 玩家和标准NPC不可解散
static func disband(state, from_type: String, from_data: Dictionary, soldier_type: String, count: int) -> Dictionary:
	if count <= 0:
		return {"success": false, "message": "数量必须大于0"}

	# 检查是否为特殊角色（玩家NPC不可解散）
	if from_type == "player_team":
		if soldier_type == "player" or soldier_type == "npc":
			return {"success": false, "message": "玩家和NPC不可解散"}

	if not SoldierTransferService.can_move(state, from_type, from_data, soldier_type, count):
		return {"success": false, "message": "来源士兵不足"}

	SoldierTransferService.remove_from(state, from_type, from_data, soldier_type, count)
	EventBus.world_state_changed.emit()
	return {"success": true, "message": "已解散%d名%s" % [count, soldier_type]}
