extends SceneTree

var failures: Array[String] = []
var warnings: Array[String] = []

func _initialize() -> void:
	print("=== 系统页迁移验证 ===")
	
	# 1. 验证系统页脚本
	_verify_script("res://scripts/ui/pages/system_page.gd")
	
	# 2. 验证系统页场景
	_verify_scene("res://scenes/ui/pages/system_page.tscn")
	
	# 3. 验证系统页实例化
	_verify_page_instance("res://scenes/ui/pages/system_page.tscn", "SystemPage")
	
	# 4. 验证GameShell脚本
	_verify_script("res://scripts/ui/shell/game_shell.gd")
	
	# 5. 验证GameShell场景
	_verify_scene("res://scenes/ui/shell/game_shell.tscn")
	
	# 6. 验证所有组件
	_verify_script("res://scripts/ui/components/item_row.gd")
	_verify_script("res://scripts/ui/components/entity_card.gd")
	_verify_script("res://scripts/ui/components/stat_row.gd")
	_verify_script("res://scripts/ui/components/empty_state.gd")
	_verify_script("res://scripts/ui/components/resource_entry.gd")
	
	# 输出结果
	print("\n=== 验证结果 ===")
	if failures.is_empty():
		print("PASS: 系统页迁移验证通过")
		if not warnings.is_empty():
			for w in warnings:
				print("WARNING: %s" % w)
		quit(0)
	else:
		for f in failures:
			print("FAIL: %s" % f)
		quit(1)


func _verify_script(path: String) -> void:
	var script = load(path)
	if script == null:
		failures.append("无法加载脚本: %s" % path)
		return
	if not script is GDScript:
		failures.append("不是GDScript: %s" % path)
		return
	print("OK 脚本: %s" % path)


func _verify_scene(path: String) -> void:
	var scene = load(path)
	if scene == null:
		failures.append("无法加载场景: %s" % path)
		return
	if not scene is PackedScene:
		failures.append("不是PackedScene: %s" % path)
		return
	print("OK 场景: %s" % path)


func _verify_page_instance(scene_path: String, expected_class: String) -> void:
	var scene = load(scene_path)
	if scene == null:
		failures.append("无法实例化（加载失败）: %s" % scene_path)
		return
	
	var instance = scene.instantiate()
	if instance == null:
		failures.append("实例化失败: %s" % scene_path)
		return
	
	# 检查关键方法
	var required_methods := ["on_show", "on_hide", "refresh"]
	for method_name in required_methods:
		if not instance.has_method(method_name):
			failures.append("%s 缺少 %s() 方法" % [expected_class, method_name])
	
	# 检查关键信号
	if not instance.has_signal("close_requested"):
		warnings.append("%s 缺少 close_requested 信号" % expected_class)
	if not instance.has_signal("action_requested"):
		warnings.append("%s 缺少 action_requested 信号" % expected_class)
	
	# 检查关键节点
	var required_nodes := ["TitleLabel", "CloseButton", "ButtonContainer"]
	for node_name in required_nodes:
		var found := false
		for child in _get_all_children(instance):
			if child.name == node_name:
				found = true
				break
		if not found:
			failures.append("%s 缺少节点: %s" % [expected_class, node_name])
	
	# 检查按钮
	var expected_buttons := ["NewGameButton", "SaveButton", "LoadButton", "SettingsButton", "DebugButton"]
	for btn_name in expected_buttons:
		var found := false
		for child in _get_all_children(instance):
			if child.name == btn_name and child is Button:
				found = true
				break
		if not found:
			warnings.append("%s 缺少按钮: %s" % [expected_class, btn_name])
	
	instance.queue_free()
	print("OK 实例化: %s (%s)" % [scene_path, expected_class])


func _get_all_children(node: Node) -> Array[Node]:
	var result: Array[Node] = []
	for child in node.get_children():
		result.append(child)
		result.append_array(_get_all_children(child))
	return result
