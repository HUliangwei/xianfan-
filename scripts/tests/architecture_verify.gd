## 自动化架构验证脚本
## 从命令行运行: godot --headless --path <project> --script res://scripts/tests/architecture_verify.gd --quit
extends SceneTree

const Foundation = preload("res://scripts/foundation/foundation.gd")
const FeatureAuditService = preload("res://scripts/foundation/feature/feature_audit_service.gd")
const FeatureRouteRegistry = preload("res://scripts/foundation/feature/feature_route_registry.gd")
const FeatureMetadataService = preload("res://scripts/foundation/feature/feature_metadata_service.gd")
const UiPageRegistry = preload("res://scripts/ui/navigation/ui_page_registry.gd")
const PageRegistry = preload("res://scripts/ui/navigation/ui_page_registry.gd")

var _passed := 0
var _failed := 0
var _results: Array[Dictionary] = []


func _init() -> void:
	print("\n" + "=" .repeat(60))
	print("  Godot 自动化架构验证")
	print("=" .repeat(60))
	
	# Test 1: FeatureAudit
	_test("FeatureAudit 全链路审计", func() -> bool:
		var result = FeatureAuditService.audit_all()
		var errors: Array = result.get("errors", [])
		var warnings: Array = result.get("warnings", [])
		print("    routes: %d, metadata: %d, errors: %d, warnings: %d" % [
			result.get("route_count", 0),
			result.get("metadata_count", 0),
			errors.size(),
			warnings.size()
		])
		for e in errors:
			print("    [ERROR] %s" % e.get("message", ""))
		for w in warnings:
			print("    [WARN]  %s" % w.get("message", ""))
		return errors.size() == 0
	)
	
	# Test 2: Route Registry loads correctly
	_test("Route Registry 加载", func() -> bool:
		var registry = FeatureRouteRegistry.new()
		var all_routes = registry.get_all_routes()
		print("    注册路由数: %d" % all_routes.size())
		return all_routes.size() > 0
	)
	
	# Test 3: Feature Metadata loads correctly
	_test("Feature Metadata 加载", func() -> bool:
		var metadata = FeatureMetadataService.new()
		metadata.load_all()
		var all_meta = metadata.get_all_metadata()
		print("    功能元数据数: %d" % all_meta.size())
		return all_meta.size() > 0
	)
	
	# Test 4: UiPageRegistry has pages
	_test("UiPageRegistry 页面注册", func() -> bool:
		print("    注册页面: %s" % str(UiPageRegistry.PAGES.keys()))
		return UiPageRegistry.PAGES.size() > 0
	)
	
	# Test 5: Key pages registered
	_test("关键页面注册检查", func() -> bool:
		var required_pages = [
			&"character", &"market", &"auction", &"industry", &"family",
			&"kingdom", &"intel", &"system", &"settings", &"save_load",
			&"game_environment_page", &"feature_stub", &"military_transfer",
			&"location_service", &"service_npc", &"pet", &"caravan"
		]
		var missing: Array[StringName] = []
		for p in required_pages:
			if not UiPageRegistry.PAGES.has(p):
				missing.append(p)
		if missing.size() > 0:
			print("    缺失页面: %s" % str(missing))
			return false
		print("    全部 %d 个关键页面已注册" % required_pages.size())
		return true
	)
	
	# Test 6: FeatureStub page exists
	_test("FeatureStub 页面存在", func() -> bool:
		var page_id = &"feature_stub"
		if UiPageRegistry.PAGES.has(page_id):
			var scene_path: String = UiPageRegistry.PAGES[page_id]
			var exists = ResourceLoader.exists(scene_path)
			print("    FeatureStub 场景: %s (存在: %s)" % [scene_path, exists])
			return exists
		print("    FeatureStub 未注册")
		return false
	)
	
	# Test 7: Game Environment page exists
	_test("游戏环境参数页面存在", func() -> bool:
		var page_id = &"game_environment_page"
		if UiPageRegistry.PAGES.has(page_id):
			var scene_path: String = UiPageRegistry.PAGES[page_id]
			var exists = ResourceLoader.exists(scene_path)
			print("    环境参数场景: %s (存在: %s)" % [scene_path, exists])
			return exists
		print("    环境参数页未注册")
		return false
	)
	
	# Test 8: Foundation route -> page mapping consistency
	_test("Route-Page 映射一致性", func() -> bool:
		var registry = FeatureRouteRegistry.new()
		var metadata = FeatureMetadataService.new()
		metadata.load_all()
		var all_meta = metadata.get_all_metadata()
		var missing_pages: Array[String] = []
		for full_id in all_meta:
			var meta: Dictionary = all_meta[full_id]
			if meta.get("implemented", false):
				var page_id: String = meta.get("page_id", "")
				if page_id != "" and not UiPageRegistry.PAGES.has(StringName(page_id)):
					missing_pages.append("%s -> %s" % [full_id, page_id])
		if missing_pages.size() > 0:
			for m in missing_pages:
				print("    [MISS] %s" % m)
			return false
		print("    全部已实现功能的 page_id 均已注册")
		return true
	)
	
	# Test 9: Game Param files accessible
	_test("游戏参数文件可访问", func() -> bool:
		var files = [
			"res://data/foundation/game_params/default_game_params.json",
			"res://data/foundation/game_params/game_param_schema.json"
		]
		for f in files:
			if not ResourceLoader.exists(f):
				# Try FileAccess
				if not FileAccess.file_exists(f):
					print("    [MISS] %s" % f)
					return false
		print("    参数文件全部可访问")
		return true
	)
	
	# Test 10: FeatureGateway open_action routing
	_test("FeatureGateway 路由解析", func() -> bool:
		# Test that gateway correctly parses action strings
		# We can't fully test without a UI router, but we can verify the registry lookup
		var registry = FeatureRouteRegistry.new()
		
		# Test known implemented route
		var route1 = registry.get_route(&"system", &"environment")
		if route1.is_empty():
			print("    [FAIL] system.environment route 不存在")
			return false
		
		var route2 = registry.get_route(&"system", &"settings")
		if route2.is_empty():
			print("    [FAIL] system.settings route 不存在")
			return false
		
		var route3 = registry.get_route(&"incubator", &"sect")
		if not route3.is_empty() and route3.get("implemented", true):
			print("    [FAIL] incubator.sect 不应该是 implemented=true")
			return false
		
		print("    路由解析正常: system.environment ✓, system.settings ✓, incubator.sect (planned) ✓")
		return true
	)
	
	# Summary
	print("\n" + "-".repeat(60))
	print("  结果汇总: %d 通过, %d 失败" % [_passed, _failed])
	print("-".repeat(60))
	
	for r in _results:
		var icon = "PASS" if r.get("pass") else "FAIL"
		print("  [%s] %s" % [icon, r.get("name")])
	
	if _failed > 0:
		print("\n  ** 存在失败项，请检查 **")
	else:
		print("\n  ** 全部测试通过 **")
	
	print("=" .repeat(60) + "\n")
	
	quit()


func _test(name: String, test_fn: Callable) -> void:
	var result: bool = false
	var err = null
	# Wrap in try-catch equivalent
	if test_fn.is_valid():
		result = test_fn.call()
	else:
		result = false
	
	if result:
		_passed += 1
		_results.append({"name": name, "pass": true})
	else:
		_failed += 1
		_results.append({"name": name, "pass": false})
