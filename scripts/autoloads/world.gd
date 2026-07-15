extends Node

const DISCOVERY_DISTANCE = 150.0
const WorldInitSystem = preload("res://scripts/world/world_init_system.gd")
const InventoryService = preload("res://scripts/economy/inventory/inventory_service.gd")
const MonthSettleSystem = preload("res://scripts/economy/settlement/month_settle_system.gd")
const WorldQueryService = preload("res://scripts/world/world_query_service.gd")
const KingdomService = preload("res://scripts/kingdom/kingdom_service.gd")
const IndustryService = preload("res://scripts/economy/industry/industry_service.gd")
const NpcService = preload("res://scripts/character/npc_service.gd")
const GameEventService = preload("res://scripts/world/game_event_service.gd")
const TradeService = preload("res://scripts/economy/trade/trade_service.gd")
const CaravanService = preload("res://scripts/economy/caravan/caravan_service.gd")
const CaravanDelegateAI = preload("res://scripts/economy/caravan/caravan_delegate_ai.gd")

var state = null
var hour_accumulator = 0.0
var target_map_position = []


func create_new_world(config = {}):
	var data = DataManager.load_all()
	state = WorldState.new()
	state.setup_from_data(data, config)
	_backfill_static_data()
	load_ai_dialogue_config()
	hour_accumulator = 0.0
	target_map_position = []
	var family = state.get_player_family()
	var family_name = String(family.get("name", "玩家家族"))
	MonthSettleSystem.record_chronicle(state, "game_started", "黄巾乱起，家业初立", "中平元年，天下动荡。%s在平原一带立下根基，家主%s开始经营乱世中的第一份基业。" % [family_name, state.player_name], [state.player_family_id])
	EventBus.game_started.emit()
	CaravanDelegateAI.run_all_auto_delegates(state)
	EventBus.world_state_changed.emit()


func has_world():
	return state != null


func set_state(new_state):
	state = new_state
	_backfill_static_data()
	load_ai_dialogue_config()
	NpcScheduleSystem.ensure_npc_runtime(state)
	NpcDialogueSystem.ensure_dialogue_runtime(state)
	hour_accumulator = 0.0
	target_map_position = []
	CaravanDelegateAI.run_all_auto_delegates(state)
	EventBus.world_state_changed.emit()


func _backfill_static_data():
	if state == null:
		return
	var data = DataManager.reload()
	if state.codex_entries.is_empty():
		state.codex_entries = _array_to_dictionary(data.get("codex", []))
	state.codex_entries = _normalize_codex_entries(state.codex_entries)
	if state.items.is_empty():
		state.items = _array_to_dictionary(data.get("items", []))
	state.items = _normalize_codex_entries(state.items)
	if state.pet_capture_config.is_empty():
		state.pet_capture_config = data.get("pet_capture", {})
	if state.appearance_config.is_empty():
		state.appearance_config = data.get("appearance", {})
	if state.soldier_config.is_empty():
		state.soldier_config = data.get("soldiers", {})
	_ensure_npc_appearances()
	_ensure_player_soldier_units()
	_ensure_player_default_spouse_family()
	state._ensure_game_environment_settings()
	_ensure_world_expansion()
	state._ensure_location_ownership()
	state._ensure_village_production_profile()
	state._ensure_location_garrison()
	state._ensure_town_default_industries()
	state._ensure_location_default_food()
	state._ensure_kingdom_official_caravans()
	state._ensure_kingdom_policy_cards()
	state._ensure_diplomacy_state()
	state._initialize_discovery_flags()
	CaravanLogisticsSystem.ensure_default_caravans(state)
	CaravanSystem.ensure_caravan_data_structure(state)


func _ensure_world_expansion():
	WorldInitSystem._ensure_world_expansion(state)


func _ensure_jiuzhou_kingdoms():
	WorldInitSystem._ensure_jiuzhou_kingdoms(state)


func _ensure_kingdom_tax_settings(economy):
	return WorldInitSystem._ensure_kingdom_tax_settings(state, economy)


func _spread_locations_for_readability():
	WorldInitSystem._spread_locations_for_readability(state)


func _shift_location_right_up(pos):
	return WorldInitSystem._shift_location_right_up(pos)


func _jiuzhou_name_for_id(kingdom_id):
	return WorldInitSystem._jiuzhou_name_for_id(kingdom_id)


func _kingdom_for_location_id(location_id):
	return WorldInitSystem._kingdom_for_location_id(location_id)


func _create_auto_town(town_id, kingdom_name, kingdom_id, pos):
	WorldInitSystem._create_auto_town(state, town_id, kingdom_name, kingdom_id, pos)


func _ensure_town_villages():
	WorldInitSystem._ensure_town_villages(state)


func _create_auto_village(village_id, town, index):
	WorldInitSystem._create_auto_village(state, village_id, town, index)


func _ensure_kingdom_families(kingdom_id, kingdom_name, capital_id):
	return WorldInitSystem._ensure_kingdom_families(state, kingdom_id, kingdom_name, capital_id)


func _locations_for_kingdom(kingdom_id, type_name):
	return WorldInitSystem._locations_for_kingdom(state, kingdom_id, type_name)


func _ensure_family_and_kingdom_warehouses():
	WorldInitSystem._ensure_family_and_kingdom_warehouses(state)


func _ensure_family_rule_cards():
	WorldInitSystem._ensure_family_rule_cards(state)


func _ensure_npc_inventories():
	WorldInitSystem._ensure_npc_inventories(state)


func _ensure_npc_appearances():
	WorldAppearanceSystem.ensure_npc_appearances(state)


func get_default_appearance_for_npc(npc_id, npc = {}):
	return WorldAppearanceSystem.get_default_appearance_for_npc(state, npc_id, npc)


func _merge_appearance_defaults(current, defaults):
	return WorldAppearanceSystem.merge_appearance_defaults(current, defaults)


func get_appearance_config():
	return WorldAppearanceSystem.get_appearance_config(state)


func get_portrait_model_map():
	return WorldAppearanceSystem.get_portrait_model_map(state)


func get_portrait_model_entries():
	return WorldAppearanceSystem.get_portrait_model_entries(state)


func get_sprite_sheet_config():
	return WorldAppearanceSystem.get_sprite_sheet_config(state)


func get_character_sprite_data(char_id: String) -> Dictionary:
	return WorldAppearanceSystem.get_character_sprite_data(state, char_id)


func get_character_portrait_path(char_id: String) -> String:
	return WorldAppearanceSystem.get_character_portrait_path(state, char_id)


func get_character_model_path(char_id: String) -> String:
	return WorldAppearanceSystem.get_character_model_path(state, char_id)


func get_character_sprite_path(char_id: String, action: String) -> String:
	return WorldAppearanceSystem.get_character_sprite_path(state, char_id, action)


func get_npc_appearance(npc_id):
	return WorldAppearanceSystem.get_npc_appearance(state, npc_id)


func set_npc_appearance(npc_id, appearance):
	WorldAppearanceSystem.set_npc_appearance(state, npc_id, appearance)
	EventBus.world_state_changed.emit()


func reset_npc_appearance(npc_id):
	WorldAppearanceSystem.reset_npc_appearance(state, npc_id)
	EventBus.world_state_changed.emit()


func randomize_npc_appearance(npc_id):
	WorldAppearanceSystem.randomize_npc_appearance(state, npc_id)
	EventBus.world_state_changed.emit()


func _pick_random(values):
	return WorldAppearanceSystem._pick_random(values)


func _ensure_life_marriage_inheritance():
	LifeCycleSystem.ensure_life_marriage_inheritance(state)


func _ensure_player_default_spouse_family():
	LifeCycleSystem.ensure_player_default_spouse_family(state)


func _default_lifespan_for_npc(npc_id, npc):
	return LifeCycleSystem.default_lifespan_for_npc(state, npc_id, npc)


func _default_spiritual_root_for_npc(npc_id, npc):
	return LifeCycleSystem.default_spiritual_root_for_npc(state, npc_id, npc)


func _default_heir_for_family(family):
	return LifeCycleSystem.default_heir_for_family(state, family)


func _array_to_dictionary(items):
	return Utils.array_to_dictionary(items)


func _normalize_codex_entries(entries):
	return Utils.normalize_codex_entries(entries)


func update_simulation(delta):
	if state == null:
		return
	if bool(state.is_paused):
		return
	_update_player_movement(delta)
	CaravanSystem.update_caravans(state, delta)
	NpcScheduleSystem.update_npc_movement(state, delta)
	hour_accumulator += delta * float(state.time_scale)
	while hour_accumulator >= 1.0:
		hour_accumulator -= 1.0
		_advance_hour()


func set_time_scale(scale):
	if state == null:
		return
	# 检查是否有场景锁定时间流速
	var locks: Dictionary = state.flags.get("time_scale_locks", {})
	if not locks.is_empty():
		var reasons: Array = []
		for reason in locks.keys():
			reasons.append(String(reason))
		EventBus.notice_requested.emit("当前场景锁定时间流速：%s" % ", ".join(reasons))
		return
	state.time_scale = max(1, int(scale))
	EventBus.time_scale_changed.emit(state.time_scale)
	EventBus.world_state_changed.emit()


func lock_time_scale(scale: int, reason: String) -> void:
	if state == null:
		return
	var locks: Dictionary = state.flags.get("time_scale_locks", {})
	locks[String(reason)] = max(1, int(scale))
	state.flags["time_scale_locks"] = locks
	state.time_scale = max(1, int(scale))
	EventBus.time_scale_changed.emit(state.time_scale)
	EventBus.world_state_changed.emit()


func unlock_time_scale(reason: String) -> void:
	if state == null:
		return
	var locks: Dictionary = state.flags.get("time_scale_locks", {})
	locks.erase(String(reason))
	state.flags["time_scale_locks"] = locks
	EventBus.world_state_changed.emit()


## 检查时间流速是否被锁定
func is_time_scale_locked() -> bool:
	if state == null:
		return false
	var locks: Dictionary = state.flags.get("time_scale_locks", {})
	return not locks.is_empty()


func set_paused(paused):
	if state == null:
		return
	state.is_paused = bool(paused)
	EventBus.world_state_changed.emit()


func toggle_pause():
	if state == null:
		return
	state.is_paused = not bool(state.is_paused)
	EventBus.world_state_changed.emit()


func is_paused():
	if state == null:
		return true
	return bool(state.is_paused)


func get_time_scale():
	if state == null:
		return 0
	return int(state.time_scale)


func get_env_setting(key, default_value):
	return WorldQueryService.get_env_setting(state, key, default_value)


func set_env_setting(key, value):
	if state == null:
		return
	state._ensure_game_environment_settings()
	var settings = state.game_environment
	settings[String(key)] = value
	state.game_environment = settings
	EventBus.world_state_changed.emit()


func create_game_event(event_type, payload = {}):
	return GameEventService.create_game_event(state, event_type, payload)


func resolve_game_event(event_id, result = {}):
	GameEventService.resolve_game_event(state, event_id, result)


func record_game_event(event_type, payload = {}):
	return GameEventService.record_game_event(state, event_type, payload)


func begin_travel_to_location(location_id):
	if state == null:
		return
	if not state.locations.has(location_id):
		EventBus.notice_requested.emit("地点不存在：%s" % location_id)
		return
	var location = state.get_location(location_id)
	if not bool(location.get("visible", true)):
		EventBus.notice_requested.emit("地点尚未发现：%s" % location_id)
		return
	state.target_location_id = location_id
	target_map_position = []
	EventBus.travel_started.emit(location_id)
	EventBus.notice_requested.emit("开始前往：%s" % String(location.get("name", location_id)))
	EventBus.world_state_changed.emit()


func begin_travel_to_position(position):
	if state == null:
		return
	state.target_location_id = ""
	target_map_position = [float(position.x), float(position.y)]
	EventBus.notice_requested.emit("开始前往地图位置。")
	EventBus.world_state_changed.emit()


func is_player_traveling():
	if state == null:
		return false
	return String(state.target_location_id) != "" or not target_map_position.is_empty()


func follow_map_position(position):
	if state == null:
		return
	state.target_location_id = ""
	target_map_position = [float(position.x), float(position.y)]


func get_item(item_id):
	return InventoryService.get_item(state, item_id)


func discover_item(item_id):
	InventoryService.discover_item(state, item_id)


func is_item_discovered(item_id):
	return InventoryService.is_item_discovered(state, item_id)


func get_codex_entries(category):
	return InventoryService.get_codex_entries(state, category)


func is_codex_discovered(entry_id):
	return InventoryService.is_codex_discovered(state, entry_id)


func reveal_all_codex():
	if state == null:
		return
	var discovered_items = []
	for item_id in state.items.keys():
		discovered_items.append(String(item_id))
	state.flags["discovered_item_ids"] = discovered_items
	var discovered_codex = []
	for entry_id in state.codex_entries.keys():
		discovered_codex.append(String(entry_id))
	state.flags["discovered_codex_ids"] = discovered_codex
	state.flags["debug_codex_revealed"] = true
	EventBus.notice_requested.emit("开发者调试器：图鉴已全开。")
	EventBus.world_state_changed.emit()


func hide_debug_revealed_codex():
	if state == null:
		return
	state.flags["debug_codex_revealed"] = false
	state.flags["discovered_item_ids"] = []
	state.flags["discovered_codex_ids"] = []
	state._initialize_discovery_flags()
	EventBus.notice_requested.emit("开发者调试器：已取消一键全开图鉴。")
	EventBus.world_state_changed.emit()


func is_debug_codex_revealed():
	if state == null:
		return false
	return bool(state.flags.get("debug_codex_revealed", false))


func toggle_debug_codex_reveal():
	if is_debug_codex_revealed():
		hide_debug_revealed_codex()
	else:
		reveal_all_codex()


func discover_codex(entry_id):
	InventoryService.discover_codex(state, entry_id)


func get_inventory():
	return InventoryService.get_inventory(state)


func get_companions():
	return WorldPetSystem.get_companions(state)


func _change_companion_count(item_id, delta):
	WorldPetSystem._change_companion_count(state, item_id, delta)


func get_equipment():
	return InventoryService.get_equipment(state)


func get_caravans():
	return CaravanSystem.get_caravans(state)


func get_industries_for_location(location_id):
	return WorldQueryService.get_industries_for_location(state, location_id)


func get_auction_listings_for_location(location_id):
	return AuctionSystem.get_auction_listings_for_location(state, location_id)


func get_inventory_weight():
	return EconomyBridge.get_inventory_weight(state)


func get_item_base_price(item_id):
	return EconomyBridge.get_item_base_price(state, item_id)


func get_max_carry_weight():
	return EconomyBridge.get_max_carry_weight(state)


func get_player_carried_money():
	return EconomyBridge.get_player_carried_money(state)


func get_local_home_money():
	return EconomyBridge.get_local_home_money(state)


func get_market_player_total_money():
	return EconomyBridge.get_market_player_total_money(state)


func spend_market_player_money(amount):
	return EconomyBridge.spend_market_player_money(state, amount)


func buy_item(item_id, amount):
	EconomyBridge.buy_item(state, item_id, amount)


func sell_item(item_id, amount):
	EconomyBridge.sell_item(state, item_id, amount)


func discard_item(item_id, amount):
	EconomyBridge.discard_item(state, item_id, amount)


func get_pet_capture_areas(location_id = ""):
	return WorldPetSystem.get_pet_capture_areas(state, location_id)


func attempt_pet_capture(area_id):
	return WorldPetSystem.attempt_pet_capture(state, area_id)


func get_total_market_stock(item_id):
	return EconomyBridge.get_total_market_stock(state, item_id)


func equip_item(item_id):
	TradeService.equip_item(state, item_id)


func unequip_item(slot):
	TradeService.unequip_item(state, slot)


func get_world_average_stock(item_id):
	return EconomyBridge.get_world_average_stock(state, item_id)


func get_market_price(location_id, item_id):
	return EconomyBridge.get_market_price(state, location_id, item_id)


func get_market_price_breakdown(location_id, item_id):
	return EconomyBridge.get_market_price_breakdown(state, location_id, item_id)


func preview_market_transaction(item_id, amount, is_buy):
	return EconomyBridge.preview_market_transaction(state, item_id, amount, is_buy)


func rob_caravan(caravan_id):
	CaravanSystem.rob_caravan(state, caravan_id)


func buy_from_caravan(caravan_id, item_id, amount):
	CaravanSystem.buy_from_caravan(state, caravan_id, item_id, amount)


func add_map_message(location_id, text):
	if state == null:
		return
	state.map_messages.append({"location_id": location_id, "text": text, "ttl": 2.2})
	while state.map_messages.size() > 16:
		state.map_messages.pop_front()


func auction_sell_item(item_id, amount, price_override = -1):
	AuctionSystem.auction_sell_item(state, item_id, amount, price_override)


func auction_buy_item(item_id, amount):
	AuctionSystem.auction_buy_item(state, item_id, amount)


func buy_auction_listing(listing_id, amount):
	AuctionSystem.buy_auction_listing(state, listing_id, amount)


func buy_auction_listing_with_price(listing_id, amount, price_override = -1):
	AuctionSystem.buy_auction_listing_with_price(state, listing_id, amount, price_override)


func advance_month():
	if state == null:
		push_warning("World.advance_month called with null state, skipping.")
		return
	_advance_month()
	EventBus.world_state_changed.emit()


func _advance_hour():
	state.current_hour += 1
	NpcScheduleSystem.update_npc_positions(state)
	MonthSettleSystem.settle_caravan_trade(state)
	MonthSettleSystem.settle_auction_listings(state)
	if state.current_hour >= 24:
		state.current_hour = 0
		_advance_day()
	EventBus.time_advanced.emit(state.current_year, state.current_month, state.current_day, state.current_hour)


func _advance_day():
	_settle_daily_family_life()
	state.current_day += 1
	if state.current_day > 30:
		state.current_day = 1
		_advance_month()


func _settle_daily_family_life():
	LifeCycleSystem.settle_daily_family_life(state)


func _settle_daily_pregnancies():
	LifeCycleSystem.settle_daily_pregnancies(state)


func _settle_daily_births():
	LifeCycleSystem.settle_daily_births(state)


func _create_child_from_parents(father_id, mother_id):
	LifeCycleSystem.create_child_from_parents(state, father_id, mother_id)


func _inherit_child_stats(father_stats, mother_stats, seed_text):
	return LifeCycleSystem.inherit_child_stats(state, father_stats, mother_stats, seed_text)


func _inherit_spiritual_root(father_root, mother_root, seed_text):
	return LifeCycleSystem.inherit_spiritual_root(state, father_root, mother_root, seed_text)


func _settle_annual_age_and_death():
	LifeCycleSystem.settle_annual_age_and_death(state)


func _mark_npc_dead(npc_id, reason):
	LifeCycleSystem.mark_npc_dead(state, npc_id, reason)


func _handle_player_death():
	LifeCycleSystem.handle_player_death(state)


func set_family_heir(family_id, npc_id):
	LifeCycleSystem.set_family_heir(state, family_id, npc_id)


func propose_marriage(npc_id):
	LifeCycleSystem.propose_marriage(state, npc_id)


func _advance_month():
	var family_before = state.get_player_family().get("resources", {}).duplicate(true)
	var player_money_before = int(state.personal_money.get("player", 0))
	state.current_month += 1
	if state.current_month > 12:
		state.current_month = 1
		state.current_year += 1
	VillageProductionSystem.settle_month(state)
	EconomySystem.settle_market_head_tax(state)
	CaravanLogisticsSystem.settle_month(state)
	EconomySystem.settle_industries(state)
	EconomySystem.manage_industry_investments(state)
	EconomySystem.settle_weapon_regulations(state)
	EconomySystem.settle_soldier_wages(state)
	MonthSettleSystem.settle_historical_events(state)
	MonthSettleSystem.settle_player_family_month(state)
	MonthSettleSystem.record_month_resource_summary(state, family_before, player_money_before)
	EventBus.month_advanced.emit(state.current_year, state.current_month)


func enter_location(location_id):
	if state == null:
		return
	if not state.locations.has(location_id):
		EventBus.notice_requested.emit("地点不存在：%s" % location_id)
		return
	state.current_location_id = location_id
	var location = state.get_location(location_id)
	if not location.is_empty():
		state.player_map_position = location.get("position", state.player_map_position)
	state.target_location_id = ""
	EventBus.location_entered.emit(location_id)
	EventBus.world_state_changed.emit()


func get_visible_locations():
	return WorldQueryService.get_visible_locations(state)


func get_location(location_id):
	return WorldQueryService.get_location(state, location_id)


func get_kingdom(kingdom_id):
	return WorldQueryService.get_kingdom(state, kingdom_id)


func get_family(family_id):
	return WorldQueryService.get_family(state, family_id)


## 计算粮食（所有食物类商品的总和）
func get_food_total(storage: Dictionary) -> int:
	return WorldQueryService.get_food_total(state, storage)


## 获取地点粮食（仓库+市场食物总和）
func get_location_food_total(loc_id: String) -> int:
	return WorldQueryService.get_location_food_total(state, loc_id)


## 获取王国粮食（国库+所有地点仓库食物总和）
func get_kingdom_food_total(kingdom_id: String) -> int:
	return WorldQueryService.get_kingdom_food_total(state, kingdom_id)


func get_families_for_kingdom(kingdom_id):
	return WorldQueryService.get_families_for_kingdom(state, kingdom_id)


func get_current_location():
	return WorldQueryService.get_current_location(state)


func get_npcs_for_location(location_id):
	return WorldQueryService.get_npcs_for_location(state, location_id)


func get_npcs_at_scene(location_id, scene_id):
	return WorldQueryService.get_npcs_at_scene(state, location_id, scene_id)


func get_npc(npc_id):
	return WorldQueryService.get_npc(state, npc_id)


func get_character_record(character_id: String) -> Dictionary:
	if character_id == "player_001":
		var npc: Dictionary = WorldQueryService.get_npc(state, "player_001")
		if npc.is_empty():
			npc = {}
		# 统一玩家格式
		var family: Dictionary = get_player_family()
		var kingdom: Dictionary = get_kingdom(String(family.get("kingdom_id", "")))
		npc["id"] = "player_001"
		npc["name"] = state.player_name
		npc["role"] = "%s族长" % String(family.get("name", "玩家家族"))
		npc["age"] = npc.get("age", 20)
		npc["gender"] = npc.get("gender", "男")
		npc["cultivation_stage"] = state.player_cultivation_stage
		npc["spiritual_root"] = state.player_spiritual_root
		npc["family_id"] = state.player_family_id
		npc["kingdom_id"] = String(family.get("kingdom_id", ""))
		npc["relation_to_player"] = 100
		npc["stats"] = npc.get("stats", {"wisdom": 50, "body": 50, "martial": 50, "riding": 50, "command": 50, "charm": 50})
		npc["equipment"] = get_equipment()
		npc["dialogue_profile"] = {"enabled": false}
		npc["offices"] = npc.get("offices", [])
		npc["current_scene"] = npc.get("current_scene", "player")
		npc["location_id"] = npc.get("location_id", state.current_location_id)
		npc["personal_money"] = get_player_carried_money()
		return npc
	else:
		var npc: Dictionary = WorldQueryService.get_npc(state, character_id)
		if npc.is_empty():
			return {}
		var record: Dictionary = npc.duplicate(true)
		record["id"] = character_id
		if not record.has("dialogue_profile"):
			record["dialogue_profile"] = {"enabled": true}
		return record


func get_all_npcs():
	return WorldQueryService.get_all_npcs(state)


func set_npc(npc_id, npc_data):
	NpcService.set_npc(state, npc_id, npc_data)


func give_item_to_npc(npc_id, item_id, amount):
	return NpcService.give_item_to_npc(state, npc_id, item_id, amount)


func give_money_to_npc(npc_id, amount):
	return NpcService.give_money_to_npc(state, npc_id, amount)


func _npc_gift_multiplier(npc, item):
	return WorldQueryService._npc_gift_multiplier(npc, item)


func get_pet_capture_config():
	return WorldPetSystem.get_pet_capture_config(state)


func get_pet_capture_plans():
	return WorldPetSystem.get_pet_capture_plans(state)


func get_pet_capture_remaining_this_month():
	return WorldPetSystem.get_pet_capture_remaining_this_month(state)


func consume_pet_capture_monthly_count():
	return WorldPetSystem.consume_pet_capture_monthly_count(state)


func add_captured_pet(item_id, grade = "普通"):
	return WorldPetSystem.add_captured_pet(state, item_id, grade)


func get_pet_instances():
	return WorldPetSystem.get_pet_instances(state)


func _build_pet_instance(item_id, grade, item):
	return WorldPetSystem._build_pet_instance(state, item_id, grade, item)


func get_pet_instance_price(item_id, individual_species_value):
	return WorldPetSystem.get_pet_instance_price(state, item_id, individual_species_value)


func add_player_stat_exp(stat_id, amount):
	NpcService.add_player_stat_exp(state, stat_id, amount)


func get_npc_opening(npc_id):
	return WorldQueryService.get_npc_opening(state, npc_id)


func send_npc_message(npc_id, player_text):
	if state == null:
		return ""
	var reply = WorldAIConfigSystem.send_npc_message(state, npc_id, player_text)
	EventBus.world_state_changed.emit()
	return reply


func build_npc_deepseek_payload(npc_id, player_text):
	return WorldAIConfigSystem.build_npc_deepseek_payload(state, npc_id, player_text)


func save_ai_dialogue_config(config):
	WorldAIConfigSystem.save_ai_dialogue_config(state, config)


func save_ai_config(config_key, config):
	WorldAIConfigSystem.save_ai_config(state, config_key, config)


func load_ai_dialogue_config():
	WorldAIConfigSystem.load_ai_dialogue_config(state)


func _load_ai_config_file(config_key, path):
	WorldAIConfigSystem._load_ai_config_file(state, config_key, path)


func commit_npc_ai_reply(npc_id, player_text, reply):
	if state == null:
		return
	WorldAIConfigSystem.commit_npc_ai_reply(state, npc_id, player_text, reply)
	EventBus.world_state_changed.emit()


func get_role_options_for_npc(npc_id):
	return WorldQueryService.get_role_options_for_npc(state, npc_id)


func can_interact_with_npc(npc_id):
	return WorldQueryService.can_interact_with_npc(state, npc_id)


func _is_player_near_tavern_npc(npc_id):
	return WorldQueryService._is_player_near_tavern_npc(state, npc_id)


func can_interact_with_caravan(caravan_id):
	return CaravanSystem.can_interact_with_caravan(state, caravan_id)


func test_ai_dialogue_connection():
	return WorldAIConfigSystem.test_ai_dialogue_connection(state)


func get_diplomacy_ai_prompt():
	return WorldAIConfigSystem.get_diplomacy_ai_prompt(state)


func get_butler_industry_ai_prompt():
	return WorldAIConfigSystem.get_butler_industry_ai_prompt(state)


func get_internal_affairs_ai_prompt():
	return WorldAIConfigSystem.get_internal_affairs_ai_prompt(state)


func get_raw_material_exploration_ai_prompt():
	return WorldAIConfigSystem.get_raw_material_exploration_ai_prompt(state)


func get_npc_dialogue_prompt():
	return WorldAIConfigSystem.get_npc_dialogue_prompt(state)


func _read_ai_prompt(relative_path, fallback):
	return WorldAIConfigSystem._read_ai_prompt(relative_path, fallback)


func get_npc_map_position(npc_id):
	return WorldQueryService.get_npc_map_position(state, npc_id)


func get_caravan_position(caravan_id):
	return CaravanSystem.get_caravan_position(state, caravan_id)



func buy_industry_blueprint(industry_id): IndustryService.buy_industry_blueprint(state, industry_id)

func _generic_industry_name(industry_name): return IndustryService.generic_industry_name(state, industry_name)

func apply_industry_blueprint(blueprint_id, reject_external_investment = false): IndustryService.apply_industry_blueprint(state, blueprint_id, reject_external_investment)

func create_butler_industry_blueprint(description): return IndustryService.create_butler_industry_blueprint(state, description)

func create_industry_line_upgrade_blueprint(industry_id, description): return IndustryService.create_industry_line_upgrade_blueprint(state, industry_id, description)

func apply_industry_line_upgrade(upgrade_id): IndustryService.apply_industry_line_upgrade(state, upgrade_id)

func discover_raw_material_by_butler(description): return IndustryService.discover_raw_material_by_butler(state, description)

func _guess_output_name(text, item_type): return IndustryService.guess_output_name(state, text, item_type)

func invest_industry(industry_id, amount): IndustryService.invest_industry(state, industry_id, amount)

func divest_industry(industry_id, amount): IndustryService.divest_industry(state, industry_id, amount)

func _redistribute_divested_player_share(industry, sold_value, old_expected): IndustryService.redistribute_divested_player_share(state, industry, sold_value, old_expected)


func request_family_money(amount):
	KingdomService.request_family_money(state, amount)


func transfer_player_family_money(amount):
	KingdomService.transfer_player_family_money(state, amount)


func is_player_king_of(kingdom_id):
	return WorldQueryService.is_player_king_of(state, kingdom_id)


func change_kingdom_tax(kingdom_id, tax_key, delta):
	KingdomService.change_kingdom_tax(state, kingdom_id, tax_key, delta)


func transfer_player_kingdom_money(kingdom_id, amount):
	KingdomService.transfer_player_kingdom_money(state, kingdom_id, amount)


func change_kingdom_position_salary(kingdom_id, index, delta):
	KingdomService.change_kingdom_position_salary(state, kingdom_id, index, delta)


func set_player_family_distribution_ratio(ratio):
	KingdomService.set_player_family_distribution_ratio(state, ratio)


func change_family_member_distribution(npc_id, delta):
	KingdomService.change_family_member_distribution(state, npc_id, delta)


func get_player_family():
	return WorldQueryService.get_player_family(state)


func get_team_count():
	return WorldQueryService.get_team_count(state)


func get_player_map_position():
	if state == null:
		return [0.0, 0.0]
	return state.player_map_position


func get_target_location_id():
	if state == null:
		return ""
	return String(state.target_location_id)


func get_player_home_location():
	if state == null:
		return {}
	return state.get_location(state.player_home_location_id)


func player_has_home_here():
	if state == null:
		return false
	return state.player_homes.has(state.current_location_id)


func buy_home_here():
	if state == null:
		return
	var location = get_current_location()
	var location_type = String(location.get("type", ""))
	if location_type != "town" and location_type != "village":
		EventBus.notice_requested.emit("只能在城镇或村庄购买住宅。")
		return
	if state.player_homes.has(state.current_location_id):
		EventBus.notice_requested.emit("此地已有住宅。")
		return
	var family = state.get_player_family()
	var resources = family.get("resources", {})
	if int(resources.get("money", 0)) < 300:
		EventBus.notice_requested.emit("购入住宅需要300金币。")
		return
	resources["money"] = int(resources.get("money", 0)) - 300
	family["resources"] = resources
	state.families[state.player_family_id] = family
	state.player_homes[state.current_location_id] = {"owner_family_id": state.player_family_id, "storage": {"money": 0, "food": 0, "grain": 0}, "treasury": 0, "level": 1}
	EventBus.notice_requested.emit("已在%s购入住宅。" % String(location.get("name", "此地")))
	EventBus.world_state_changed.emit()


func move_home_to_current_location():
	if state == null:
		return
	var location = get_current_location()
	var location_type = String(location.get("type", ""))
	if location_type != "town" and location_type != "village":
		EventBus.notice_requested.emit("只能把住宅搬迁到城镇或村庄。")
		return
	state.player_home_location_id = String(location.get("id", ""))
	EventBus.notice_requested.emit("住宅已搬迁到%s。" % String(location.get("name", "当前地点")))
	EventBus.world_state_changed.emit()


func transfer_between_home(resource_id, amount, to_home):
	if state == null:
		return
	var family = state.get_player_family()
	var resources = family.get("resources", {})
	var current = int(resources.get(resource_id, 0))
	if not state.player_homes.has(state.current_location_id):
		EventBus.notice_requested.emit("此地没有住宅。")
		return
	var home = state.player_homes[state.current_location_id]
	var storage = home.get("storage", {})
	var stored = int(storage.get(resource_id, 0))
	var value = max(0, int(amount))
	if to_home:
		value = min(value, current)
		resources[resource_id] = current - value
		storage[resource_id] = stored + value
	else:
		value = min(value, stored)
		resources[resource_id] = current + value
		storage[resource_id] = stored - value
	home["storage"] = storage
	state.player_homes[state.current_location_id] = home
	family["resources"] = resources
	state.families[state.player_family_id] = family
	EventBus.world_state_changed.emit()


func change_npc_relation(npc_id, delta):
	NpcService.change_npc_relation(state, npc_id, delta)


func relation_key(a, b):
	return WorldQueryService.relation_key(a, b)


func get_family_diplomacy(a, b):
	return KingdomService.get_family_diplomacy(state, a, b)


func get_kingdom_diplomacy(a, b):
	return KingdomService.get_kingdom_diplomacy(state, a, b)


func apply_family_diplomacy_action(a, b, action_name):
	KingdomService.apply_family_diplomacy_action(state, a, b, action_name)


func apply_kingdom_diplomacy_action(a, b, action_name, goods_id = ""):
	KingdomService.apply_kingdom_diplomacy_action(state, a, b, action_name, goods_id)


func _spread_kingdom_relation_to_families(a, b, delta):
	KingdomService._spread_kingdom_relation_to_families(state, a, b, delta)


func _family_status_from_value(value):
	return KingdomService._family_status_from_value(value)


func _kingdom_status_from_value(value):
	return KingdomService._kingdom_status_from_value(value)


func _add_diplomacy_event(kind, text):
	KingdomService._add_diplomacy_event(state, kind, text)


func invite_npc_to_team(npc_id):
	KingdomService.invite_npc_to_team(state, npc_id)


func _ensure_player_soldier_units():
	WorldSoldierSystem._ensure_player_soldier_units(state)


func _make_soldier_unit(type_id, count):
	return WorldSoldierSystem._make_soldier_unit(state, type_id, count)


func _sync_legacy_soldier_count():
	WorldSoldierSystem._sync_legacy_soldier_count(state)


func get_soldier_type(type_id):
	return WorldSoldierSystem.get_soldier_type(state, type_id)


func get_player_soldier_summary():
	return WorldSoldierSystem.get_player_soldier_summary(state)


func recruit_soldiers(amount):
	WorldSoldierSystem.recruit_soldiers(state, amount)


func recruit_soldiers_from_current_village(amount):
	if state == null:
		return false
	var location = get_current_location()
	if String(location.get("type", "")) != "village" and String(location.get("type", "")) != "sect_village":
		EventBus.notice_requested.emit("只能在村庄招募初始士兵。")
		return false
	var count = max(0, int(amount))
	var cfg = state.soldier_config.get("recruit", {})
	var cost = count * int(cfg.get("village_recruit_cost", 18))
	var households_cost = count * int(cfg.get("households_per_soldier", 1))
	if int(state.personal_money.get("player", 0)) < cost:
		EventBus.notice_requested.emit("个人资金不足，无法招募士兵。")
		return false
	if int(location.get("households", 0)) < households_cost:
		EventBus.notice_requested.emit("村庄户数不足，无法继续招募。")
		return false
	state.personal_money["player"] = int(state.personal_money.get("player", 0)) - cost
	location["households"] = max(0, int(location.get("households", 0)) - households_cost)
	location["market_gold"] = int(location.get("market_gold", 0)) + cost
	state.locations[String(location.get("id", state.current_location_id))] = location
	state.player_soldier_units.append(_make_soldier_unit("villager", count))
	_sync_legacy_soldier_count()
	EventBus.notice_requested.emit("已从%s招募村民兵%d名，花费%d金币，村庄户数-%d，金币进入村庄市集。" % [String(location.get("name", "村庄")), count, cost, households_cost])
	EventBus.world_state_changed.emit()
	return true


func upgrade_soldiers(from_type, to_type, count):
	return WorldSoldierSystem.upgrade_soldiers(state, from_type, to_type, count)


func get_display_date():
	return WorldQueryService.get_display_date(state)


func get_player_name():
	return WorldQueryService.get_player_name(state)


func _update_player_movement(delta):
	var target_id = String(state.target_location_id)
	if target_id == "" and target_map_position.is_empty():
		return
	var target_position = target_map_position
	if target_id != "":
		var target_location = state.get_location(target_id)
		if target_location.is_empty():
			state.target_location_id = ""
			return
		target_position = target_location.get("position", state.player_map_position)
	var current = Vector2(float(state.player_map_position[0]), float(state.player_map_position[1]))
	var target = Vector2(float(target_position[0]), float(target_position[1]))
	var distance = current.distance_to(target)
	if distance <= 2.0:
		_handle_arrival(target_id, target)
		return
	var speed = get_env_setting("map_move_speed", 58.0) * max(1.0, float(state.time_scale)) * get_player_mount_speed_multiplier()
	speed *= _get_road_speed_bonus(target_id)
	var next_position = current.move_toward(target, speed * delta)
	state.player_map_position = [next_position.x, next_position.y]
	# 移动中定期发现附近对象
	var discovery_accumulator: float = float(state.flags.get("discovery_accumulator", 0.0))
	discovery_accumulator += delta
	if discovery_accumulator >= 0.5:
		discovery_accumulator = 0.0
		_discover_nearby_locations()
		_discover_nearby_caravans()
		_discover_nearby_npcs()
	state.flags["discovery_accumulator"] = discovery_accumulator
	if next_position.distance_to(target) <= 2.0:
		_handle_arrival(target_id, target)


func _handle_arrival(target_id: String, target: Vector2):
	if target_id != "":
		enter_location(target_id)
		EventBus.travel_finished.emit(target_id)
		set_paused(true)
	else:
		state.player_map_position = [target.x, target.y]
		target_map_position = []
		set_paused(true)
		EventBus.notice_requested.emit("已抵达地图位置。")
		EventBus.map_position_reached.emit()
	_discover_nearby_locations()


func _get_road_speed_bonus(target_id):
	if target_id == "":
		return 1.0
	var current_location = get_current_location()
	for road in current_location.get("roads", []):
		if road is Dictionary:
			if String(road.get("to", "")) == target_id:
				return float(road.get("speed_bonus", 1.0))
		elif road is String and road == target_id:
			return 1.0
	return 1.0


func get_player_mount_speed_multiplier():
	if state == null:
		return 1.0
	var mount_id = String(state.equipment.get("mount", ""))
	if mount_id == "":
		return 1.0
	return get_mount_speed_multiplier_for_actor(mount_id, get_npc("player_001"))


func get_mount_speed_multiplier_for_actor(mount_id, actor):
	var mount = get_item(mount_id)
	var stats = mount.get("stats", {})
	var speed_bonus = float(stats.get("speed", 0))
	var travel_bonus = float(stats.get("travel", 0))
	var actor_stats = actor.get("stats", {}) if actor is Dictionary else {}
	var riding = float(actor_stats.get("riding", 0))
	var riding_factor = 1.0 + riding * 0.025
	var mount_bonus = speed_bonus * 0.08 + travel_bonus * 0.05
	return clamp(1.0 + mount_bonus * riding_factor, 1.0, 2.4)


func _discover_nearby_locations():
	if state == null:
		return
	var player_pos = Vector2(float(state.player_map_position[0]), float(state.player_map_position[1]))
	var changed = false
	for location_id in state.locations.keys():
		var location = state.locations[location_id]
		if bool(location.get("visible", false)):
			continue
		if not bool(location.get("discoverable", true)):
			continue
		var required_stage = String(location.get("requires_cultivation_stage", ""))
		if required_stage == "练气" and String(state.player_cultivation_stage) == "凡人":
			continue
		var pos_data = location.get("position", [0, 0])
		var pos = Vector2(float(pos_data[0]), float(pos_data[1]))
		var radius = float(location.get("discovery_radius", DISCOVERY_DISTANCE))
		if player_pos.distance_to(pos) <= radius:
			location["visible"] = true
			state.locations[location_id] = location
			changed = true
			EventBus.notice_requested.emit("发现地点：%s" % String(location.get("name", location_id)))
	if changed:
		EventBus.world_state_changed.emit()


func _discover_nearby_caravans():
	if state == null:
		return
	var player_pos = Vector2(float(state.player_map_position[0]), float(state.player_map_position[1]))
	var discovered = state.flags.get("discovered_caravan_ids", [])
	var changed = false
	for caravan_id in state.caravans.keys():
		if String(caravan_id) in discovered:
			continue
		var caravan: Dictionary = state.caravans[caravan_id]
		var c_pos = caravan.get("position", [0, 0])
		var pos = Vector2(float(c_pos[0]), float(c_pos[1]))
		if player_pos.distance_to(pos) <= 180.0:
			discovered.append(String(caravan_id))
			changed = true
			EventBus.notice_requested.emit("发现商队：%s" % String(caravan.get("name", caravan_id)))
	if changed:
		state.flags["discovered_caravan_ids"] = discovered
		EventBus.world_state_changed.emit()


func _discover_nearby_npcs():
	if state == null:
		return
	var player_pos = Vector2(float(state.player_map_position[0]), float(state.player_map_position[1]))
	var discovered = state.flags.get("discovered_npc_ids", [])
	var changed = false
	for npc_id in state.npcs.keys():
		if String(npc_id) in discovered:
			continue
		if String(npc_id) == "player_001":
			continue
		var npc: Dictionary = state.npcs[npc_id]
		var map_pos = npc.get("map_position", [])
		if not (map_pos is Array) or map_pos.size() < 2:
			continue
		var pos = Vector2(float(map_pos[0]), float(map_pos[1]))
		if player_pos.distance_to(pos) <= 58.0:
			discovered.append(String(npc_id))
			changed = true
			EventBus.notice_requested.emit("发现NPC：%s" % String(npc.get("name", npc_id)))
	if changed:
		state.flags["discovered_npc_ids"] = discovered
		EventBus.world_state_changed.emit()


## 获取地点产出配置
func get_location_production_profile(location_id: String) -> Dictionary:
	if state == null:
		return {}
	var loc: Dictionary = state.get_location(location_id)
	return loc.get("production_profile", {})


## 是否可以管理地点
func can_manage_location(location_id: String) -> bool:
	if state == null:
		return false
	var loc: Dictionary = state.get_location(location_id)
	if loc.is_empty():
		return false
	var player_id: String = "player_001"
	# 玩家是城主/村长
	if String(loc.get("lord_character_id", "")) == player_id:
		return true
	if String(loc.get("head_character_id", "")) == player_id:
		return true
	# 兼容旧字段
	if String(loc.get("owner_npc_id", "")) == player_id:
		return true
	if String(loc.get("governor_npc_id", "")) == player_id:
		return true
	# 玩家 offices 中有该地点的城主/村长职务
	var player_npc: Dictionary = state.get_npc(player_id)
	if player_npc.is_empty():
		return false
	var offices: Array = player_npc.get("offices", [])
	for office in offices:
		if office is Dictionary:
			if String(office.get("location_id", "")) == location_id:
				var title: String = String(office.get("title", ""))
				if title == "城主" or title == "村长":
					return true
	return false


## 设置地点产出权重
func set_location_production_weight(location_id: String, item_id: String, weight: int) -> bool:
	if not can_manage_location(location_id):
		EventBus.notice_requested.emit({"text": "无权调整本地资源产出"})
		return false
	if state == null:
		return false
	var loc: Dictionary = state.get_location(location_id)
	if loc.is_empty():
		return false
	var pp: Dictionary = loc.get("production_profile", {})
	if not bool(pp.get("enabled", false)):
		return false
	var resources: Array = pp.get("resources", [])
	# 找到目标 item
	var target_idx: int = -1
	for i in range(resources.size()):
		if String(resources[i].get("item_id", "")) == item_id:
			target_idx = i
			break
	if target_idx < 0:
		return false
	# 限制 weight 范围
	weight = clamp(weight, 0, 100)
	resources[target_idx]["weight"] = weight
	# 归一化其他权重
	state._normalize_production_weights(resources)
	loc["production_profile"] = pp
	state.locations[location_id] = loc
	EventBus.world_state_changed.emit()
	return true


## 获取地点驻军总数（兼容旧整数和新 Dictionary 格式）
func get_location_garrison_total(location_id: String) -> int:
	if state == null:
		return 0
	var loc: Dictionary = state.get_location(location_id)
	if loc.is_empty():
		return 0
	var garrison = loc.get("garrison", 0)
	if garrison is int:
		return int(garrison)
	if garrison is Dictionary:
		var soldiers: Dictionary = garrison.get("soldiers", {})
		var total: int = 0
		for soldier_type in soldiers:
			total += int(soldiers[soldier_type])
		return total
	return 0


## 获取地点驻军上限
func get_location_garrison_capacity(location_id: String) -> int:
	if state == null:
		return 0
	var loc: Dictionary = state.get_location(location_id)
	if loc.is_empty():
		return 0
	var garrison = loc.get("garrison", 0)
	if garrison is Dictionary:
		return int(garrison.get("max_capacity", 0))
	return 0


## 地点仓库操作
func get_location_warehouse(location_id: String) -> Dictionary:
	if state == null:
		return {}
	var loc: Dictionary = state.get_location(location_id)
	if loc.is_empty():
		return {}
	return loc.get("warehouse", {})


func set_location_warehouse_item(location_id: String, item_id: String, amount: int) -> void:
	if state == null:
		return
	var loc: Dictionary = state.get_location(location_id)
	if loc.is_empty():
		return
	var wh: Dictionary = loc.get("warehouse", {})
	wh[String(item_id)] = max(0, int(amount))
	loc["warehouse"] = wh
	state.locations[location_id] = loc
	EventBus.world_state_changed.emit()


## 地点金库操作
func get_location_treasury(location_id: String) -> int:
	if state == null:
		return 0
	var loc: Dictionary = state.get_location(location_id)
	if loc.is_empty():
		return 0
	return int(loc.get("treasury", 0))


func set_location_treasury(location_id: String, amount: int) -> void:
	if state == null:
		return
	var loc: Dictionary = state.get_location(location_id)
	if loc.is_empty():
		return
	loc["treasury"] = max(0, int(amount))
	state.locations[location_id] = loc
	EventBus.world_state_changed.emit()


## 地点税收操作
func get_location_tax_policy(location_id: String) -> Dictionary:
	if state == null:
		return {"mode": "follow_kingdom", "overrides": {}}
	var loc: Dictionary = state.get_location(location_id)
	if loc.is_empty():
		return {"mode": "follow_kingdom", "overrides": {}}
	return loc.get("tax_policy", {"mode": "follow_kingdom", "overrides": {}})


func set_location_tax_policy(location_id: String, policy: Dictionary) -> void:
	if state == null:
		return
	var loc: Dictionary = state.get_location(location_id)
	if loc.is_empty():
		return
	loc["tax_policy"] = policy
	state.locations[location_id] = loc
	EventBus.world_state_changed.emit()


## 归一化地点产出权重（公开代理）
func normalize_location_production_weights(location_id: String) -> void:
	if state == null:
		return
	var loc: Dictionary = state.get_location(location_id)
	if loc.is_empty():
		return
	var pp: Dictionary = loc.get("production_profile", {})
	var resources: Array = pp.get("resources", [])
	state._normalize_production_weights(resources)
	loc["production_profile"] = pp
	state.locations[location_id] = loc


## 获取 NPC 的职务列表
func get_npc_offices(npc_id: String) -> Array:
	if state == null:
		return []
	var npc: Dictionary = state.get_npc(npc_id)
	if npc.is_empty():
		return []
	return npc.get("offices", [])


## 设置 NPC 职务
func set_npc_office(npc_id: String, location_id: String, title: String) -> void:
	if state == null:
		return
	var npc: Dictionary = state.get_npc(npc_id)
	if npc.is_empty():
		return
	var offices: Array = npc.get("offices", [])
	# 移除同一地点的旧职务
	var new_offices: Array = []
	for office in offices:
		if office is Dictionary:
			if String(office.get("location_id", "")) != location_id:
				new_offices.append(office)
	new_offices.append({"location_id": location_id, "title": title})
	npc["offices"] = new_offices
	# 同步更新地点的管理者字段
	var loc: Dictionary = state.get_location(location_id)
	if not loc.is_empty():
		var loc_type: String = String(loc.get("type", ""))
		if title == "城主" and loc_type == "town":
			loc["lord_character_id"] = npc_id
			loc["lord_title"] = "城主"
		elif title == "村长" and (loc_type == "village" or loc_type == "sect_village"):
			loc["head_character_id"] = npc_id
			loc["head_title"] = "村长"
		# 兼容旧字段
		loc["governor_npc_id"] = npc_id
		loc["governor_title"] = title
		state.locations[location_id] = loc
	state.npcs[npc_id] = npc
	EventBus.world_state_changed.emit()


## 获取城镇市场 location_id（村庄映射到所属城镇）
func get_market_location_id(location_id: String) -> String:
	return CaravanService.get_market_location_id(state, location_id)


## 获取指定类型的商队
func get_caravans_by_type(caravan_type: String) -> Dictionary:
	var result = {}
	if state == null:
		return result
	for c_id in state.caravans:
		var c = state.caravans[c_id]
		if String(c.get("caravan_type", "")) == caravan_type:
			result[c_id] = c
	return result


## 获取王国的官商商队
func get_kingdom_caravans(kingdom_id: String) -> Array:
	var result = []
	if state == null:
		return result
	for c_id in state.caravans:
		var c = state.caravans[c_id]
		if String(c.get("caravan_type", "")) == "kingdom" and String(c.get("owner_id", "")) == kingdom_id:
			result.append(c)
	return result


## 获取家族的私商商队
func get_family_caravans(family_id: String) -> Array:
	var result = []
	if state == null:
		return result
	for c_id in state.caravans:
		var c = state.caravans[c_id]
		if String(c.get("caravan_type", "")) == "family" and String(c.get("owner_id", "")) == family_id:
			result.append(c)
	return result


## 移除 NPC 职务
func remove_npc_office(npc_id: String, location_id: String) -> void:
	if state == null:
		return
	var npc: Dictionary = state.get_npc(npc_id)
	if npc.is_empty():
		return
	var offices: Array = npc.get("offices", [])
	var new_offices: Array = []
	for office in offices:
		if office is Dictionary:
			if String(office.get("location_id", "")) != location_id:
				new_offices.append(office)
	npc["offices"] = new_offices
	# 如果该 NPC 是该地点的管理者，清除
	var loc: Dictionary = state.get_location(location_id)
	if not loc.is_empty():
		var loc_type: String = String(loc.get("type", ""))
		if String(loc.get("lord_character_id", "")) == npc_id and loc_type == "town":
			loc["lord_character_id"] = ""
		if String(loc.get("head_character_id", "")) == npc_id and (loc_type == "village" or loc_type == "sect_village"):
			loc["head_character_id"] = ""
		# 兼容旧字段
		if String(loc.get("governor_npc_id", "")) == npc_id:
			loc["governor_npc_id"] = ""
		state.locations[location_id] = loc
	state.npcs[npc_id] = npc
	EventBus.world_state_changed.emit()
