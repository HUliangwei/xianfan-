## 功能审计服务
## 检查功能登记完整性、一致性、架构合规性
## 规范检查项：
##   1. route 是否有 feature.json
##   2. feature.json 是否有 DESIGN.md
##   3. implemented=true 是否有 page_id
##   4. page_id 是否注册 UiPageRegistry
##   5. visible_in_concept=true 是否能在概念百科显示
##   6. service_files / ui_files / data_files 是否存在
##   7. 新增参数是否在 default_game_params.json
##   8. 新增参数是否在 game_param_schema.json
##   9. editable=true 参数是否显示在游戏环境参数
##  10. scripts/world 是否仍有非 World 职责文件（检查 wrapper 是否合规）
##  11. scripts/ui/controllers 是否仍有新增业务
##  12. Foundation 缺失目录是否已补齐
class_name FeatureAuditService
extends RefCounted

const FeatureRouteRegistry = preload("res://scripts/foundation/feature/feature_route_registry.gd")
const FeatureMetadataService = preload("res://scripts/foundation/feature/feature_metadata_service.gd")
const UiPageRegistry = preload("res://scripts/ui/navigation/ui_page_registry.gd")

## 审计结果（实例级别，用于非 static 上下文）
var errors: Array[Dictionary] = []
var warnings: Array[Dictionary] = []


## Foundation 系统目录清单
## 每个系统应有对应目录
const REQUIRED_SYSTEM_DIRS: Array[String] = [
	"res://scripts/economy",
	"res://scripts/character",
	"res://scripts/companions",
	"res://scripts/kingdom",
	"res://scripts/military",
	"res://scripts/family",
	"res://scripts/save",
	"res://scripts/foundation",
]

## scripts/world 中已迁移的文件清单
## 这些文件必须是 deprecated compatibility wrapper
const MIGRATED_WORLD_FILES: Array[String] = [
	"appearance_system.gd",
	"npc_service.gd",
	"pet_system.gd",
	"soldier_system.gd",
	"inventory_service.gd",
	"trade_service.gd",
	"auction_system.gd",
	"industry_service.gd",
	"industry_system.gd",
	"month_settle_system.gd",
	"kingdom_service.gd",
	"diplomacy_system.gd",
	"ai_config_system.gd",
	"caravan_system.gd",
]

## scripts/ui/controllers 中已知的历史控制器
## 不允许新增控制器文件，只允许这些已存在的兼容转发
const LEGACY_CONTROLLERS: Array[String] = [
	"main_menu_controller.gd",
	"home_controller.gd",
	"location_scene_controller.gd",
	"main_hud_controller.gd",
	"main_map_controller.gd",
	"location_service_controller.gd",
	"tavern_controller.gd",
	"intel_data_controller.gd",
	"kingdom_business_controller.gd",
	"main_ui_build_controller.gd",
	"war_battle_input_controller.gd",
	"debug_controller.gd",
	"main_modal_controller.gd",
	"family_business_controller.gd",
	"caravan_controller.gd",
	"market_controller.gd",
	"kingdom_tabs_controller.gd",
	"family_tabs_controller.gd",
	"intel_save_controller.gd",
	"intel_codex_controller.gd",
	"war_battle_logic_controller.gd",
	"war_battle_ui_controller.gd",
	"npc_gift_controller.gd",
	"npc_duel_controller.gd",
	"npc_dialogue_controller.gd",
]


## 执行完整审计
static func audit_all() -> Dictionary:
	var registry = FeatureRouteRegistry.new()
	var metadata = FeatureMetadataService.new()
	metadata.load_all()

	var audit_errors: Array[Dictionary] = []
	var audit_warnings: Array[Dictionary] = []

	# ---- 检查 1: route 是否有 feature.json ----
	var all_routes = registry.get_all_routes()
	for full_id in all_routes:
		var route = all_routes[full_id]
		var meta = metadata.get_metadata(full_id)
		if meta.is_empty():
			audit_errors.append({
				"type": "missing_metadata",
				"full_id": full_id,
				"message": "路由已登记但缺少 feature.json"
			})
		else:
			# ---- 检查 2: feature.json 是否有 DESIGN.md ----
			var feature_dir = meta.get("feature_dir", "")
			if feature_dir != "":
				var design_path = feature_dir + "/DESIGN.md"
				if not FileAccess.file_exists(design_path):
					audit_errors.append({
						"type": "missing_design_md",
						"full_id": full_id,
						"message": "缺少 DESIGN.md",
						"path": design_path
					})

		# ---- 检查 3: implemented=true 是否有 page_id ----
		if route.get("implemented", false):
			var route_page_id: String = String(route.get("page_id", ""))
			if route_page_id == "":
				audit_errors.append({
					"type": "route_missing_page_id",
					"full_id": full_id,
					"message": "route implemented=true 但未配置 page_id"
				})
			else:
				# ---- 检查 4: page_id 是否注册 UiPageRegistry ----
				if not UiPageRegistry.PAGES.has(StringName(route_page_id)):
					audit_errors.append({
						"type": "route_page_not_registered",
						"full_id": full_id,
						"message": "route page_id 未注册到 UiPageRegistry: %s" % route_page_id
					})

	# ---- 检查 feature.json 中 implemented=true 的功能 ----
	var all_metadata = metadata.get_all_metadata()
	for full_id in all_metadata:
		var meta = all_metadata[full_id]
		if meta.get("implemented", false):
			# 检查是否有 route
			if not all_routes.has(full_id):
				audit_errors.append({
					"type": "missing_route",
					"full_id": full_id,
					"message": "feature.json 标记 implemented=true 但路由中未登记"
				})

			# 检查 page_id（meta 层面）
			var page_id = meta.get("page_id", "")
			if page_id == "":
				audit_errors.append({
					"type": "missing_page_id",
					"full_id": full_id,
					"message": "implemented=true 但未配置 page_id"
				})
			elif not UiPageRegistry.PAGES.has(StringName(page_id)):
				audit_errors.append({
					"type": "page_not_registered",
					"full_id": full_id,
					"message": "page_id 未注册到 UiPageRegistry: %s" % page_id
				})

			# 检查 entry_sources
			var entry_sources = meta.get("entry_sources", [])
			var entry_points = meta.get("entry_points", [])
			if entry_sources.is_empty() and entry_points.is_empty():
				audit_warnings.append({
					"type": "empty_entry_sources",
					"full_id": full_id,
					"message": "implemented=true 但没有 entry_sources 或 entry_points"
				})

	# ---- 检查 5: visible_in_concept=true 是否能在概念百科显示 ----
	for full_id in all_metadata:
		var meta = all_metadata[full_id]
		if bool(meta.get("visible_in_concept", false)):
			# 必须有 display_name 才能在概念百科中显示
			if String(meta.get("display_name", "")).strip_edges() == "":
				audit_warnings.append({
					"type": "concept_missing_display_name",
					"full_id": full_id,
					"message": "visible_in_concept=true 但缺少 display_name"
				})
			# 如果标记了 implemented=true，还必须有 page_id
			if meta.get("implemented", false):
				if String(meta.get("page_id", "")) == "":
					audit_warnings.append({
						"type": "concept_implemented_no_page",
						"full_id": full_id,
						"message": "visible_in_concept=true 且 implemented=true 但缺少 page_id"
					})

	# ---- 检查 6: service_files / ui_files / data_files 是否存在 ----
	for full_id in all_metadata:
		var meta = all_metadata[full_id]
		for file_key in ["service_files", "ui_files", "data_files"]:
			var files = meta.get(file_key, [])
			for file_path in files:
				if not FileAccess.file_exists(String(file_path)) and not ResourceLoader.exists(String(file_path)):
					audit_warnings.append({
						"type": "file_not_found",
						"full_id": full_id,
						"message": "%s 引用的文件不存在: %s" % [file_key, file_path],
						"file_path": file_path
					})

	# ---- 检查 7 & 8 & 9: 游戏参数一致性 ----
	var default_params_path := "res://data/foundation/game_params/default_game_params.json"
	var schema_path := "res://data/foundation/game_params/game_param_schema.json"
	if not FileAccess.file_exists(default_params_path):
		audit_errors.append({
			"type": "missing_game_params",
			"full_id": "system.environment",
			"message": "缺少 default_game_params.json"
		})
	if not FileAccess.file_exists(schema_path):
		audit_errors.append({
			"type": "missing_game_param_schema",
			"full_id": "system.environment",
			"message": "缺少 game_param_schema.json"
		})
	if FileAccess.file_exists(default_params_path) and FileAccess.file_exists(schema_path):
		_audit_game_params(default_params_path, schema_path, audit_errors, audit_warnings)

	# ---- 检查 10: scripts/world 是否仍有非 World 职责文件 ----
	_audit_world_business_files(audit_errors, audit_warnings)

	# ---- 检查 11: scripts/ui/controllers 是否仍有新增业务 ----
	_audit_controllers_locked(audit_errors, audit_warnings)

	# ---- 检查 12: Foundation 缺失目录是否已补齐 ----
	_audit_foundation_dirs(audit_errors, audit_warnings)

	return {
		"errors": audit_errors,
		"warnings": audit_warnings,
		"route_count": all_routes.size(),
		"metadata_count": all_metadata.size()
	}


## 游戏参数一致性检查
## 检查 7: 新增参数是否在 default_game_params.json
## 检查 8: 新增参数是否在 game_param_schema.json
## 检查 9: editable=true 参数是否显示在游戏环境参数
static func _audit_game_params(default_path: String, schema_path: String, audit_errors: Array[Dictionary], audit_warnings: Array[Dictionary]) -> void:
	var defaults: Dictionary = _read_json(default_path)
	var schema: Dictionary = _read_json(schema_path)

	# 检查 7: default 中的参数必须在 schema 中有定义
	for key in defaults:
		if not schema.has(key):
			audit_errors.append({
				"type": "param_missing_schema",
				"full_id": "system.environment",
				"message": "参数缺少 schema: %s" % key
			})

	# 检查 8: schema 中的参数必须在 default 中有默认值
	for key in schema:
		var item = schema[key]
		if not defaults.has(key):
			audit_errors.append({
				"type": "param_missing_default",
				"full_id": "system.environment",
				"message": "schema 缺少默认值: %s" % key
			})

		# 检查 9: editable=true 参数必须显示在游戏环境参数页
		if item is Dictionary and bool(item.get("editable", false)) and not bool(item.get("visible_in_environment_page", false)):
			audit_warnings.append({
				"type": "editable_param_hidden",
				"full_id": "system.environment",
				"message": "可编辑参数未显示在环境参数页: %s" % key
			})


## 检查 10: scripts/world 中的业务文件是否已迁移为 deprecated wrapper
static func _audit_world_business_files(audit_errors: Array[Dictionary], audit_warnings: Array[Dictionary]) -> void:
	var non_wrapped: Array[String] = []
	var wrapper_issues: Array[String] = []
	for file_name in MIGRATED_WORLD_FILES:
		var world_path := "res://scripts/world/%s" % file_name
		if not FileAccess.file_exists(world_path):
			# 文件已完全移除（未保留 wrapper），记录为警告
			audit_warnings.append({
				"type": "world_wrapper_missing",
				"full_id": "world.migration",
				"message": "scripts/world/%s 不存在（应保留 deprecated wrapper）" % file_name
			})
			continue
		if not _is_deprecated_wrapper(world_path):
			non_wrapped.append(file_name)
		else:
			# wrapper 存在，检查是否合规（是否包含必要的 preload 和转发）
			var wrapper_text := FileAccess.get_file_as_string(world_path)
			if not wrapper_text.contains("preload"):
				wrapper_issues.append(file_name)

	if not non_wrapped.is_empty():
		audit_warnings.append({
			"type": "world_business_files_remaining",
			"full_id": "world.migration",
			"message": "scripts/world 仍保留待迁移业务文件（非 wrapper）: %s" % ", ".join(non_wrapped)
		})

	if not wrapper_issues.is_empty():
		audit_warnings.append({
			"type": "world_wrapper_no_preload",
			"full_id": "world.migration",
			"message": "scripts/world 中 wrapper 缺少 preload 转发: %s" % ", ".join(wrapper_issues)
		})


## 检查 11: scripts/ui/controllers 目录是否被冻结
## 不允许新增控制器，只允许已有的兼容转发
static func _audit_controllers_locked(audit_errors: Array[Dictionary], audit_warnings: Array[Dictionary]) -> void:
	var controllers_dir := "res://scripts/ui/controllers"
	var dir = DirAccess.open(controllers_dir)
	if dir == null:
		# 目录不存在不算错误（可能已完全迁移）
		return
	dir.list_dir_begin()
	var file_name = dir.get_next()
	var new_files: Array[String] = []
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".gd"):
			if not LEGACY_CONTROLLERS.has(file_name):
				new_files.append(file_name)
		file_name = dir.get_next()
	dir.list_dir_end()

	if not new_files.is_empty():
		audit_errors.append({
			"type": "controllers_new_file",
			"full_id": "system.foundation",
			"message": "scripts/ui/controllers/ 中存在非预期控制器（已冻结，不允许新增）: %s" % ", ".join(new_files)
		})


## 检查 12: Foundation 系统目录是否已补齐
static func _audit_foundation_dirs(audit_errors: Array[Dictionary], audit_warnings: Array[Dictionary]) -> void:
	for dir_path in REQUIRED_SYSTEM_DIRS:
		if not DirAccess.dir_exists_absolute(dir_path):
			audit_warnings.append({
				"type": "foundation_dir_missing",
				"full_id": "system.foundation",
				"message": "Foundation 系统目录缺失: %s" % dir_path
			})


## 轻量架构风险扫描（向后兼容，保持原有接口）
static func _audit_legacy_risks(audit_warnings: Array[Dictionary]) -> void:
	# 已拆分为更细粒度的检查方法
	# 此方法保留用于向后兼容
	var game_shell_path := "res://scripts/ui/shell/game_shell.gd"
	if FileAccess.file_exists(game_shell_path):
		var text := FileAccess.get_file_as_string(game_shell_path)
		if text.contains("open_page(&\"intel\""):
			audit_warnings.append({
				"type": "legacy_direct_open_page",
				"full_id": "system.foundation",
				"message": "game_shell.gd 仍存在直接 open_page(&\"intel\") 的兼容路径"
			})
	var main_screen_path := "res://scripts/ui/main_screen.gd"
	if FileAccess.file_exists(main_screen_path):
		var main_text := FileAccess.get_file_as_string(main_screen_path)
		if main_text.contains("scripts/ui/controllers"):
			audit_warnings.append({
				"type": "legacy_controllers_referenced",
				"full_id": "system.foundation",
				"message": "main_screen.gd 仍引用旧 scripts/ui/controllers"
			})


## 读取 JSON 文件
static func _read_json(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK:
		return {}
	var data = json.get_data()
	if data is Dictionary:
		return data
	return {}


## 检查文件是否为 deprecated compatibility wrapper
static func _is_deprecated_wrapper(path: String) -> bool:
	var text := FileAccess.get_file_as_string(path)
	return text.begins_with("# Deprecated compatibility wrapper.")
