extends "res://tests/test_case.gd"


func _initialize() -> void:
	var foundation_path := "res://scripts/foundation/foundation.gd"
	check(ResourceLoader.exists(foundation_path), "Foundation script must exist")
	if ResourceLoader.exists(foundation_path):
		var foundation = load(foundation_path).new()
		check(foundation.has_method("open_action"), "Foundation must expose open_action")
		check(foundation.has_method("open_feature"), "Foundation must expose open_feature")
		check(foundation.has_method("has_feature"), "Foundation must expose has_feature")
		check(foundation.has_method("get_feature_descriptor"), "Foundation must expose get_feature_descriptor")

	var registry_path := "res://scripts/foundation/feature/feature_route_registry.gd"
	check(ResourceLoader.exists(registry_path), "FeatureRouteRegistry script must exist")
	if ResourceLoader.exists(registry_path):
		var registry = load(registry_path).new()
		check(not registry.get_route(&"system", &"environment").is_empty(), "system.environment route must exist")
		check(not registry.get_route(&"military", &"soldier_recruit").is_empty(), "military.soldier_recruit route must exist")
		check(not registry.get_route(&"family", &"private_caravan").is_empty(), "family.private_caravan route must exist")
		check(not registry.get_route(&"kingdom", &"official_caravan").is_empty(), "kingdom.official_caravan route must exist")
		check(not registry.get_route(&"intel", &"location_overview").is_empty(), "intel.location_overview route must exist")

	var page_registry_path := "res://scripts/ui/navigation/ui_page_registry.gd"
	check(ResourceLoader.exists(page_registry_path), "UiPageRegistry script must exist")
	if ResourceLoader.exists(page_registry_path):
		var page_registry = load(page_registry_path)
		check(page_registry.PAGES.has(&"game_environment_page"), "game_environment_page must be registered")

	var param_service_path := "res://scripts/foundation/core_features/environment/game_param_service.gd"
	check(ResourceLoader.exists(param_service_path), "GameParamService script must exist")
	if ResourceLoader.exists(param_service_path):
		var param_service = load(param_service_path)
		check(param_service.has_param("economy.market.base_price_multiplier"), "base price multiplier param must exist")
		check(param_service.get_float("economy.market.base_price_multiplier", 0.0) == 1.0, "base price multiplier must default to 1.0")

	check(FileAccess.file_exists("res://data/foundation/game_params/default_game_params.json"), "default_game_params.json must exist")
	check(FileAccess.file_exists("res://data/foundation/game_params/game_param_schema.json"), "game_param_schema.json must exist")
	finish()
