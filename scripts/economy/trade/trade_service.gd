class_name TradeService
extends RefCounted

## 交易服务 —— 从 World 中提取的装备/买卖函数
## 所有方法均为静态，接收 state 参数，可触发 EventBus。
## 商队/拍卖/买卖的薄代理（委托给 CaravanSystem/AuctionSystem/EconomyBridge）保留在 world.gd 中。


# ---------------------------------------------------------------------------
# 装备
# ---------------------------------------------------------------------------

static func equip_item(state, item_id):
	if state == null:
		return
	var item = InventoryService.get_item(state, item_id)
	var slot = String(item.get("equip_slot", ""))
	if slot == "":
		EventBus.notice_requested.emit("该物品不能装备。")
		return
	if int(state.inventory.get(item_id, 0)) <= 0:
		return
	var old_item = String(state.equipment.get(slot, ""))
	if old_item != "":
		state.inventory[old_item] = int(state.inventory.get(old_item, 0)) + 1
	state.inventory[item_id] = int(state.inventory.get(item_id, 0)) - 1
	if int(state.inventory[item_id]) <= 0:
		state.inventory.erase(item_id)
	state.equipment[slot] = item_id
	EventBus.notice_requested.emit("已装备：%s" % String(item.get("name", item_id)))
	EventBus.world_state_changed.emit()


static func unequip_item(state, slot):
	if state == null:
		return
	slot = String(slot)
	if not state.equipment.has(slot):
		return
	var item_id = String(state.equipment.get(slot, ""))
	if item_id == "":
		EventBus.notice_requested.emit("该部位没有已装备物品。")
		return
	state.equipment[slot] = ""
	state.inventory[item_id] = int(state.inventory.get(item_id, 0)) + 1
	var item = InventoryService.get_item(state, item_id)
	EventBus.notice_requested.emit("已卸下：%s" % String(item.get("name", item_id)))
	EventBus.world_state_changed.emit()
