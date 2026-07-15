class_name WorldQueryService
extends RefCounted

## 纯查询服务 —— 从 World 中提取的只读函数
## 所有方法均为静态，接收 state 参数，不修改 state，不触发 EventBus。


# ---------------------------------------------------------------------------
# 地点查询
# ---------------------------------------------------------------------------

static func get_visible_locations(state) -> Array:
	if state == null:
		return []
	return state.get_visible_locations()


static func get_location(state, location_id) -> Dictionary:
	if state == null:
		return {}
	return state.get_location(location_id)


static func get_current_location(state) -> Dictionary:
	if state == null:
		return {}
	return state.get_location(state.current_location_id)


static func get_industries_for_location(state, location_id) -> Array:
	return WorldIndustrySystem.get_industries_for_location(state, location_id)


# ---------------------------------------------------------------------------
# 王国查询
# ---------------------------------------------------------------------------

static func get_kingdom(state, kingdom_id) -> Dictionary:
	if state == null:
		return {}
	return state.kingdoms.get(kingdom_id, {})


static func is_player_king_of(state, kingdom_id) -> bool:
	if state == null:
		return false
	var kingdom: Dictionary = state.kingdoms.get(String(kingdom_id), {})
	if String(kingdom.get("ruler_npc_id", "")) == "player_001":
		return true
	if String(kingdom.get("ruler_family_id", "")) == String(state.player_family_id):
		var player_family: Dictionary = state.get_player_family()
		return String(player_family.get("head_npc_id", "")) == "player_001"
	return false


# ---------------------------------------------------------------------------
# 家族查询
# ---------------------------------------------------------------------------

static func get_family(state, family_id) -> Dictionary:
	if state == null:
		return {}
	return state.families.get(family_id, {})


static func get_families_for_kingdom(state, kingdom_id) -> Array:
	var result: Array = []
	if state == null:
		return result
	for family in state.families.values():
		if String(family.get("kingdom_id", "")) == kingdom_id:
			result.append(family)
	return result


static func get_player_family(state) -> Dictionary:
	if state == null:
		return {}
	return state.get_player_family()


static func get_team_count(state) -> int:
	if state == null:
		return 0
	return int(state.followers.size()) + int(state.player_soldiers)


# ---------------------------------------------------------------------------
# 粮食查询
# ---------------------------------------------------------------------------

## 计算粮食（所有食物类商品的总和）
static func get_food_total(state, storage: Dictionary) -> int:
	var total: int = 0
	if storage is Dictionary:
		for item_id in storage:
			var item: Dictionary = InventoryService.get_item(state, String(item_id))
			if String(item.get("type", "")) == "food":
				total += int(storage[item_id])
	return total


## 获取地点粮食（仓库+市场食物总和）
static func get_location_food_total(state, loc_id: String) -> int:
	var loc: Dictionary = get_location(state, loc_id)
	if loc.is_empty():
		return 0
	var total: int = 0
	# 仓库存储
	var storage = loc.get("storage", {})
	if storage is Dictionary:
		total += get_food_total(state, storage)
	# 市场货物
	var market = loc.get("market_goods", {})
	if market is Dictionary:
		for goods_id in market:
			var goods_data = market[goods_id]
			if goods_data is Dictionary:
				var item: Dictionary = InventoryService.get_item(state, String(goods_id))
				if String(item.get("type", "")) == "food":
					total += int(goods_data.get("count", goods_data.get("stock", 0)))
	return total


## 获取王国粮食（国库+所有地点仓库食物总和）
static func get_kingdom_food_total(state, kingdom_id: String) -> int:
	var kingdom: Dictionary = get_kingdom(state, kingdom_id)
	if kingdom.is_empty():
		return 0
	var total: int = 0
	# 国库
	var warehouse = kingdom.get("warehouse", {})
	var storage = warehouse.get("storage", {})
	if storage is Dictionary:
		total += get_food_total(state, storage)
	# 所有地点
	for loc in state.locations.values():
		if String(loc.get("kingdom_id", "")) == kingdom_id:
			total += get_location_food_total(state, String(loc.get("id", "")))
	return total


# ---------------------------------------------------------------------------
# NPC 查询
# ---------------------------------------------------------------------------

static func get_npcs_for_location(state, location_id) -> Array:
	if state == null:
		return []
	return state.get_npcs_for_location(location_id)


static func get_npcs_at_scene(state, location_id, scene_id) -> Array:
	if state == null:
		return []
	return NpcScheduleSystem.get_npcs_at_scene(state, location_id, scene_id)


static func get_npc(state, npc_id) -> Dictionary:
	if state == null:
		return {}
	return state.npcs.get(npc_id, {})


static func get_all_npcs(state) -> Dictionary:
	if state == null:
		return {}
	return state.npcs


static func get_npc_opening(state, npc_id):
	return WorldAIConfigSystem.get_npc_opening(state, npc_id)


static func get_role_options_for_npc(state, npc_id) -> Array:
	var npc: Dictionary = get_npc(state, npc_id)
	var tags: Array = npc.get("tags", [])
	var role: String = String(npc.get("role", ""))
	var options: Array = []
	if "酒馆老板" in tags:
		options.append("住宿")
		options.append("娱乐")
		options.append("打听消息")
	if "族长" in role or "国主" in role or "国相" in role:
		options.append("谈论家族")
		options.append("谈论政务")
	if "商人" in tags or "行商" in role:
		options.append("购买情报")
		options.append("谈生意")
	if "管家" in role or "管家" in tags:
		options.append("产业蓝图构思")
	if "统治者" in tags:
		options.append("拜见")
		options.append("请求任务")
	# 族长可对家族成员任命/撤换管家
	var player_family_id: String = String(state.get_player_family().get("id", ""))
	if String(npc.get("family_id", "")) == player_family_id and player_family_id != "":
		if String(npc.get("role", "")) == "家族管家":
			options.append("撤换管家")
		else:
			options.append("任命管家")
	return options


static func can_interact_with_npc(state, npc_id) -> bool:
	var npc: Dictionary = get_npc(state, npc_id)
	if npc.is_empty():
		return false
	var scene: String = String(npc.get("current_scene", ""))
	if scene == "map":
		var pos = npc.get("map_position", [999999.0, 999999.0])
		var player: Vector2 = Vector2(float(state.player_map_position[0]), float(state.player_map_position[1]))
		return player.distance_to(Vector2(float(pos[0]), float(pos[1]))) <= 35.0
	var current: Dictionary = get_current_location(state)
	if String(npc.get("location_id", "")) != String(current.get("id", "")):
		return false
	if scene == "tavern":
		return _is_player_near_tavern_npc(state, String(npc_id))
	return true


static func _is_player_near_tavern_npc(state, npc_id) -> bool:
	var all = state.flags.get("tavern_scene_positions", {})
	var saved = all.get(String(state.current_location_id), {})
	var npcs = saved.get("npcs", {})
	if not npcs.has(String(npc_id)):
		return false
	var player_pos = saved.get("player", [])
	var npc_pos = npcs.get(String(npc_id), {}).get("position", [])
	if not (player_pos is Array) or player_pos.size() < 2 or not (npc_pos is Array) or npc_pos.size() < 2:
		return false
	return Vector2(float(player_pos[0]), float(player_pos[1])).distance_to(Vector2(float(npc_pos[0]), float(npc_pos[1]))) <= 42.0


static func get_npc_map_position(state, npc_id):
	var npc: Dictionary = get_npc(state, npc_id)
	return npc.get("map_position", [0, 0])


# ---------------------------------------------------------------------------
# 关系查询
# ---------------------------------------------------------------------------

static func relation_key(a, b) -> String:
	return WorldDiplomacySystem.relation_key(a, b)


# ---------------------------------------------------------------------------
# NPC 礼物倍率计算（纯计算）
# ---------------------------------------------------------------------------

static func _npc_gift_multiplier(npc, item) -> float:
	var item_id: String = String(item.get("id", ""))
	var item_type: String = String(item.get("type", ""))
	var likes: Array = npc.get("gift_likes", [])
	var dislikes: Array = npc.get("gift_dislikes", [])
	if likes.has(item_id) or likes.has(item_type):
		return 1.6
	if dislikes.has(item_id) or dislikes.has(item_type):
		return 0.45
	return 1.0


# ---------------------------------------------------------------------------
# 环境设置
# ---------------------------------------------------------------------------

static func get_env_setting(state, key, default_value):
	if state == null:
		return default_value
	if state.game_environment.is_empty():
		state._ensure_game_environment_settings()
	var settings = state.game_environment
	return settings.get(String(key), default_value)


# ---------------------------------------------------------------------------
# 显示辅助
# ---------------------------------------------------------------------------

static func get_display_date(state) -> String:
	if state == null:
		return "未开始"
	return "%d年%d月%d日 %02d时" % [state.current_year, state.current_month, state.current_day, state.current_hour]


static func get_player_name(state) -> String:
	if state == null:
		return ""
	return String(state.player_name)
