extends SceneTree

# 完善的UI页面验证脚本
# 1. 实例加入场景树，触发 _ready() 和 @onready
# 2. 检查所有 @onready % 节点是否成功绑定
# 3. 检查脚本中调用的外部方法是否存在
# 4. 截图保存到指定目录

var failures: Array[String] = []
var warnings: Array[String] = []
var _screenshot_dir := "D:\\Desktop\\TRAE\\xianfan-sanguo\\verify_picture2"
var _pages_to_verify: Array[String] = []
var _current_index := 0
var _viewport: SubViewport
var _root: Control
var _pending_frames := 0
var _page_instance: Control = null
var _page_name: String = ""


func _initialize() -> void:
	print("=== UI页面完善验证（含场景树 + 截图）===")
	
	DirAccess.make_dir_recursive_absolute(_screenshot_dir)
	
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(1920, 1080)
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	root.add_child(_viewport)
	
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_viewport.add_child(_root)
	
	var theme := Theme.new()
	theme.set_font_size("font_size", "Label", 16)
	theme.set_font_size("font_size", "Button", 15)
	theme.set_color("font_color", "Label", Color("ead9b8"))
	theme.set_color("font_color", "Button", Color("ead9b8"))
	theme.set_color("font_hover_color", "Button", Color("fff2cf"))
	theme.set_color("font_pressed_color", "Button", Color("ffd27a"))
	theme.set_color("font_disabled_color", "Button", Color("6e6559"))
	theme.set_stylebox("panel", "PanelContainer", _make_stylebox(Color("21160f"), Color("9b6d35"), 1, 6, 10))
	theme.set_stylebox("normal", "Button", _make_stylebox(Color("352116"), Color("76502b"), 1, 5, 8))
	theme.set_stylebox("hover", "Button", _make_stylebox(Color("49301d"), Color("d19a4b"), 1, 5, 8))
	theme.set_stylebox("pressed", "Button", _make_stylebox(Color("24150d"), Color("d19a4b"), 1, 5, 8))
	theme.set_stylebox("disabled", "Button", _make_stylebox(Color("211b17"), Color("4f4740"), 1, 5, 8))
	_root.theme = theme
	
	_pages_to_verify = [
		"res://scenes/ui/pages/system_page.tscn",
		"res://scenes/ui/pages/settings_page.tscn",
		"res://scenes/ui/pages/save_load_page.tscn",
		"res://scenes/ui/pages/task_page.tscn",
		"res://scenes/ui/pages/team_page.tscn",
		"res://scenes/ui/pages/inventory_page.tscn",
		"res://scenes/ui/pages/market_page.tscn",
		"res://scenes/ui/pages/character_page.tscn",
		"res://scenes/ui/pages/codex_page.tscn",
		"res://scenes/ui/pages/intel_page.tscn",
	]
	
	_static_verify_all()
	
	if failures.is_empty():
		print("\n=== 运行时验证（场景树级别）===")
		_verify_next_page()
	else:
		_finish()


func _make_stylebox(bg: Color, border: Color, width: int, radius: int, margin: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(width)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = margin
	sb.content_margin_right = margin
	sb.content_margin_top = margin
	sb.content_margin_bottom = margin
	return sb


func _static_verify_all() -> void:
	print("\n=== 静态验证（场景加载）===")
	
	var all_scenes := [
		"res://scenes/ui/pages/system_page.tscn",
		"res://scenes/ui/pages/settings_page.tscn",
		"res://scenes/ui/pages/character_page.tscn",
		"res://scenes/ui/pages/team_page.tscn",
		"res://scenes/ui/pages/inventory_page.tscn",
		"res://scenes/ui/pages/pet_page.tscn",
		"res://scenes/ui/pages/task_page.tscn",
		"res://scenes/ui/pages/market_page.tscn",
		"res://scenes/ui/pages/auction_page.tscn",
		"res://scenes/ui/pages/industry_page.tscn",
		"res://scenes/ui/pages/caravan_page.tscn",
		"res://scenes/ui/pages/family_page.tscn",
		"res://scenes/ui/pages/kingdom_page.tscn",
		"res://scenes/ui/pages/intelligence_page.tscn",
		"res://scenes/ui/pages/codex_page.tscn",
		"res://scenes/ui/pages/save_load_page.tscn",
		"res://scenes/ui/shell/game_shell.tscn",
		"res://scenes/ui/popups/base_popup.tscn",
		"res://scenes/ui/popups/confirm_dialog.tscn",
		"res://scenes/ui/popups/quantity_dialog.tscn",
		"res://scenes/ui/popups/item_detail_dialog.tscn",
		"res://scenes/ui/popups/npc_detail_dialog.tscn",
		"res://scenes/ui/popups/reward_dialog.tscn",
		"res://scenes/ui/popups/error_dialog.tscn",
		"res://scenes/ui/components/page_shell.tscn",
		"res://scenes/ui/components/item_row.tscn",
		"res://scenes/ui/components/entity_card.tscn",
		"res://scenes/ui/components/stat_row.tscn",
		"res://scenes/ui/components/empty_state.tscn",
		"res://scenes/ui/components/resource_entry.tscn",
		"res://scenes/ui/components/expandable_entry.tscn",
	]
	
	for path in all_scenes:
		_verify_scene_load(path)
	
	for path in _pages_to_verify:
		_verify_unique_names_in_tscn(path)


func _verify_scene_load(path: String) -> void:
	var scene = load(path)
	if scene == null:
		failures.append("无法加载: %s" % path)
		return
	if not scene is PackedScene:
		failures.append("不是PackedScene: %s" % path)
		return
	print("OK 加载: %s" % path)


func _verify_unique_names_in_tscn(scene_path: String) -> void:
	var scene_name := scene_path.get_file().get_basename()
	print("\n--- 检查 %s 的 unique_name 节点 ---" % scene_name)
	
	var file := FileAccess.open(scene_path, FileAccess.READ)
	if file == null:
		warnings.append("无法读取场景文件: %s" % scene_path)
		return
	var content := file.get_as_text()
	file.close()
	
	var script_path := _find_script_path(content, scene_path)
	if script_path == "":
		warnings.append("%s 未找到关联脚本" % scene_name)
		return
	
	var script_file := FileAccess.open(script_path, FileAccess.READ)
	if script_file == null:
		warnings.append("无法读取脚本: %s" % script_path)
		return
	var script_content := script_file.get_as_text()
	script_file.close()
	
	var unique_names: Array[String] = []
	for line in script_content.split("\n"):
		var stripped := line.strip_edges()
		if stripped.begins_with("@onready"):
			var regex := RegEx.new()
			regex.compile("%([A-Za-z_][A-Za-z0-9_]*)")
			var result := regex.search(stripped)
			if result != null:
				unique_names.append(result.get_string(1))
	
	if unique_names.is_empty():
		print("  无 @onready 引用")
		return
	
	for uname in unique_names:
		var node_pattern := '[node name="' + uname + '"'
		if content.find(node_pattern) == -1:
			failures.append(scene_name + ": 脚本引用 %" + uname + " 但场景中无此节点")
			continue
		
		var node_pos := content.find(node_pattern)
		var next_section := content.find("\n[node", node_pos + 1)
		if next_section == -1:
			next_section = content.length()
		var node_block := content.substr(node_pos, next_section - node_pos)
		
		if node_block.find("unique_name_in_owner = true") == -1:
			failures.append(scene_name + ": 节点 '" + uname + "' 缺少 unique_name_in_owner = true")
		else:
			print("  OK %" + uname + " 存在且标记 unique_name_in_owner")


func _find_script_path(tscn_content: String, tscn_path: String) -> String:
	var regex := RegEx.new()
	regex.compile('path="([^"]+\\.gd)"')
	var result := regex.search(tscn_content)
	if result != null:
		var rel_path := result.get_string(1)
		if rel_path.begins_with("res://"):
			return rel_path
		var dir := tscn_path.get_base_dir()
		return dir + "/" + rel_path
	return ""


func _verify_next_page() -> void:
	if _current_index >= _pages_to_verify.size():
		_finish()
		return
	
	var scene_path: String = _pages_to_verify[_current_index]
	_page_name = scene_path.get_file().get_basename()
	print("\n=== 运行时验证: %s ===" % _page_name)
	
	var scene = load(scene_path)
	if scene == null:
		failures.append("运行时: 无法加载 " + scene_path)
		_current_index += 1
		_verify_next_page()
		return
	
	_page_instance = scene.instantiate() as Control
	if _page_instance == null:
		failures.append("运行时: 无法实例化 " + scene_path)
		_current_index += 1
		_verify_next_page()
		return
	
	_page_instance.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_page_instance)
	
	_pending_frames = 3
	call_deferred("_wait_frames")


func _wait_frames() -> void:
	if _pending_frames > 0:
		_pending_frames -= 1
		call_deferred("_wait_frames")
		return
	
	_check_onready_bindings()
	_take_screenshot()
	
	if _page_instance != null:
		_page_instance.queue_free()
		_page_instance = null
	
	_current_index += 1
	call_deferred("_verify_next_page")


func _check_onready_bindings() -> void:
	if _page_instance == null:
		return
	
	var scr := _page_instance.get_script() as GDScript
	if scr == null:
		return
	
	var script_path := scr.resource_path
	if script_path == "":
		return
	
	var file := FileAccess.open(script_path, FileAccess.READ)
	if file == null:
		return
	var content := file.get_as_text()
	file.close()
	
	for line in content.split("\n"):
		var stripped := line.strip_edges()
		if not stripped.begins_with("@onready"):
			continue
		
		var var_regex := RegEx.new()
		var_regex.compile("var ([A-Za-z_][A-Za-z0-9_]*):")
		var var_result := var_regex.search(stripped)
		if var_result == null:
			continue
		var var_name: String = var_result.get_string(1)
		
		var pct_regex := RegEx.new()
		pct_regex.compile("%([A-Za-z_][A-Za-z0-9_]*)")
		var pct_result := pct_regex.search(stripped)
		if pct_result == null:
			continue
		var pct_name: String = pct_result.get_string(1)
		
		var value = _page_instance.get(var_name)
		if value == null:
			failures.append(_page_name + ": @onready " + var_name + " =%" + pct_name + " 绑定失败（节点未找到）")
		else:
			print("  OK @onready " + var_name + " =%" + pct_name + " 绑定成功 (" + value.get_class() + ")")
	
	_check_autoload_methods(content)


func _check_autoload_methods(script_content: String) -> void:
	var methods_to_check: Array[Dictionary] = []
	
	for line in script_content.split("\n"):
		var stripped := line.strip_edges()
		
		var am_regex := RegEx.new()
		am_regex.compile("AudioManager\\.(\\w+)\\(")
		var am_result := am_regex.search(stripped)
		if am_result != null:
			var method_name: String = am_result.get_string(1)
			methods_to_check.append({"target": "AudioManager", "method": method_name})
		
		var world_regex := RegEx.new()
		world_regex.compile("World\\.(\\w+)\\(")
		var world_result := world_regex.search(stripped)
		if world_result != null:
			var method_name: String = world_result.get_string(1)
			methods_to_check.append({"target": "World", "method": method_name})
	
	for item in methods_to_check:
		var target_name: String = item["target"]
		var method_name: String = item["method"]
		
		var target_node = root.get_node_or_null("/root/" + target_name)
		if target_node == null:
			warnings.append(_page_name + ": " + target_name + " 不存在（headless模式），跳过验证 " + method_name)
			continue
		if not target_node.has_method(method_name):
			failures.append(_page_name + ": " + target_name + "." + method_name + "() 方法不存在")
		else:
			print("  OK " + target_name + "." + method_name + "() 存在")


func _take_screenshot() -> void:
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	
	var image := _viewport.get_texture().get_image()
	if image == null:
		warnings.append(_page_name + ": 截图失败（headless模式不支持渲染截图，请在编辑器中运行查看）")
		return
	
	var save_path := _screenshot_dir + "/" + _page_name + ".png"
	var err := image.save_png(save_path)
	if err == OK:
		print("  截图已保存: " + save_path)
	else:
		warnings.append(_page_name + ": 截图保存失败 (错误码 " + str(err) + ")")


func _finish() -> void:
	print("\n========================================")
	print("=== 验证结果 ===")
	print("========================================")
	if failures.is_empty():
		print("PASS: 全部验证通过")
	else:
		print("FAIL: 发现 %d 个错误" % failures.size())
		for f in failures:
			print("  FAIL: " + f)
	if not warnings.is_empty():
		print("WARNING: %d 个警告" % warnings.size())
		for w in warnings:
			print("  WARN: " + w)
	
	var exit_code := 0 if failures.is_empty() else 1
	quit(exit_code)
