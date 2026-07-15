class_name NpcService
extends RefCounted

## NPC 修改服务 —— 从 World 中提取的 NPC 写入函数
## 所有方法均为静态，接收 state 参数，可触发 EventBus。


# ---------------------------------------------------------------------------
# NPC 基础修改
# ---------------------------------------------------------------------------

static func set_npc(state, npc_id, npc_data):
	if state == null:
		return
	state.npcs[String(npc_id)] = npc_data
	EventBus.world_state_changed.emit()


# ---------------------------------------------------------------------------
# NPC 关系
# ---------------------------------------------------------------------------

static func change_npc_relation(state, npc_id, delta):
	if state == null:
		return
	var new_value = state.change_npc_relation(npc_id, delta)
	EventBus.npc_relation_changed.emit(npc_id, new_value)
	EventBus.world_state_changed.emit()


# ---------------------------------------------------------------------------
# 赠送物品
# ---------------------------------------------------------------------------

static func give_item_to_npc(state, npc_id, item_id, amount):
	if state == null:
		return {"ok": false, "message": "世界尚未初始化。"}
	var npc = WorldQueryService.get_npc(state, String(npc_id))
	if npc.is_empty():
		return {"ok": false, "message": "找不到NPC。"}
	var count = min(max(0, int(amount)), int(state.inventory.get(String(item_id), 0)))
	if count <= 0:
		return {"ok": false, "message": "物品不足。"}
	var item = InventoryService.get_item(state, String(item_id))
	var value = EconomyBridge.get_item_base_price(state, String(item_id)) * count
	var multiplier = WorldQueryService._npc_gift_multiplier(npc, item)
	var relation_gain = max(1, int(round(float(value) * multiplier / 20.0)))
	state.inventory[String(item_id)] = int(state.inventory.get(String(item_id), 0)) - count
	if int(state.inventory.get(String(item_id), 0)) <= 0:
		state.inventory.erase(String(item_id))
	var inv = npc.get("inventory", {})
	inv[String(item_id)] = int(inv.get(String(item_id), 0)) + count
	npc["inventory"] = inv
	state.npcs[String(npc_id)] = npc
	change_npc_relation(state, String(npc_id), relation_gain)
	return {"ok": true, "relation_gain": relation_gain, "value": value, "effective_value": int(round(float(value) * multiplier)), "multiplier": multiplier}


# ---------------------------------------------------------------------------
# 赠送金钱
# ---------------------------------------------------------------------------

static func give_money_to_npc(state, npc_id, amount):
	if state == null:
		return {"ok": false, "message": "世界尚未初始化。"}
	var npc = WorldQueryService.get_npc(state, String(npc_id))
	if npc.is_empty():
		return {"ok": false, "message": "找不到NPC。"}
	var count = min(max(0, int(amount)), EconomyBridge.get_market_player_total_money(state))
	if count <= 0:
		return {"ok": false, "message": "金币不足。"}
	EconomyBridge.spend_market_player_money(state, count)
	state.personal_money[String(npc_id)] = int(state.personal_money.get(String(npc_id), 0)) + count
	var relation_gain = max(1, int(round(float(count) / 25.0)))
	change_npc_relation(state, String(npc_id), relation_gain)
	return {"ok": true, "relation_gain": relation_gain, "value": count, "effective_value": count, "multiplier": 1.0}


# ---------------------------------------------------------------------------
# 玩家属性经验
# ---------------------------------------------------------------------------

static func add_player_stat_exp(state, stat_id, amount):
	if state == null:
		return
	var player = state.npcs.get("player_001", {})
	var stat_exp = player.get("stat_exp", {})
	stat_exp[String(stat_id)] = clampi(int(stat_exp.get(String(stat_id), 0)) + int(amount), 0, 100)
	player["stat_exp"] = stat_exp
	state.npcs["player_001"] = player
	EventBus.world_state_changed.emit()
