extends RefCounted
class_name UiPageRegistry

const PAGES := {
	&"character": "res://scenes/ui/pages/character_page.tscn",
	&"team": "res://scenes/ui/pages/team_page.tscn",
	&"inventory": "res://scenes/ui/pages/inventory_page.tscn",
	&"pet": "res://scenes/ui/pages/pet_page.tscn",
	&"task": "res://scenes/ui/pages/task_page.tscn",
	&"market": "res://scenes/ui/pages/market_page.tscn",
	&"auction": "res://scenes/ui/pages/auction_page.tscn",
	&"industry": "res://scenes/ui/pages/industry_page.tscn",
	&"caravan": "res://scenes/ui/pages/caravan_page.tscn",
	&"family": "res://scenes/ui/pages/family_page.tscn",
	&"kingdom": "res://scenes/ui/pages/kingdom_page.tscn",
	&"intelligence": "res://scenes/ui/pages/intel_page.tscn",
	&"intel": "res://scenes/ui/pages/intel_page.tscn",
	&"codex": "res://scenes/ui/pages/intel_page.tscn",
	&"system": "res://scenes/ui/pages/system_page.tscn",
	&"settings": "res://scenes/ui/pages/settings_page.tscn",
	&"game_environment_page": "res://scenes/ui/pages/game_environment_page.tscn",
	&"save_load": "res://scenes/ui/pages/save_load_page.tscn",
	&"chronicle": "res://scenes/ui/pages/chronicle_page.tscn",
	&"war_battle": "res://scenes/battle/war_battle_screen.tscn",
	&"service_npc": "res://scenes/ui/pages/service_npc_panel.tscn",
	&"location_scene": "res://scenes/location/location_scene.tscn",
	&"location_service": "res://scenes/ui/pages/location_service_page.tscn",
	&"palace_scene": "res://scenes/location/palace_scene.tscn",
	&"village_outskirts": "res://scenes/location/village_outskirts_page.tscn",
	&"tavern": "res://scenes/location/tavern_page.tscn",
	&"military_transfer": "res://scenes/ui/pages/military_transfer_page.tscn",
	&"feature_stub": "res://scenes/ui/pages/feature_stub_page.tscn",
}


static func register_all(router) -> void:
	for page_id in PAGES:
		router.register_page(page_id, PAGES[page_id])
