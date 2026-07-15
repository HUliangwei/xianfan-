extends SceneTree

var failures: Array[String] = []
var warnings: Array[String] = []

func _initialize() -> void:
	print("=== UI组件验证开始 ===")
	
	# 验证组件脚本语法
	_verify_script("res://scripts/ui/components/item_row.gd")
	_verify_script("res://scripts/ui/components/entity_card.gd")
	_verify_script("res://scripts/ui/components/stat_row.gd")
	_verify_script("res://scripts/ui/components/empty_state.gd")
	_verify_script("res://scripts/ui/components/resource_entry.gd")
	
	# 验证场景文件可加载
	_verify_scene("res://scenes/ui/components/item_row.tscn")
	_verify_scene("res://scenes/ui/components/entity_card.tscn")
	_verify_scene("res://scenes/ui/components/stat_row.tscn")
	_verify_scene("res://scenes/ui/components/empty_state.tscn")
	_verify_scene("res://scenes/ui/components/resource_entry.tscn")
	
	# 验证组件实例化
	_verify_component_instance("res://scenes/ui/components/item_row.tscn", "ItemRow")
	_verify_component_instance("res://scenes/ui/components/entity_card.tscn", "EntityCard")
	_verify_component_instance("res://scenes/ui/components/stat_row.tscn", "StatRow")
	_verify_component_instance("res://scenes/ui/components/empty_state.tscn", "EmptyState")
	_verify_component_instance("res://scenes/ui/components/resource_entry.tscn", "ResourceEntry")
	
	# 输出结果
	print("\n=== 验证结果 ===")
	if failures.is_empty():
		print("PASS: 所有组件验证通过")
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


func _verify_component_instance(scene_path: String, expected_class: String) -> void:
	var scene = load(scene_path)
	if scene == null:
		failures.append("无法实例化（加载失败）: %s" % scene_path)
		return
	
	var instance = scene.instantiate()
	if instance == null:
		failures.append("实例化失败: %s" % scene_path)
		return
	
	# 检查是否有setup方法
	if not instance.has_method("setup"):
		warnings.append("%s 缺少 setup() 方法" % expected_class)
	
	# 检查关键节点
	var has_unique_names := false
	for child in _get_all_children(instance):
		if child.name.begins_with("%"):
			has_unique_names = true
			break
	
	if not has_unique_names:
		warnings.append("%s 没有使用 unique_name_in_owner 节点" % expected_class)
	
	instance.queue_free()
	print("OK 实例化: %s (%s)" % [scene_path, expected_class])


func _get_all_children(node: Node) -> Array[Node]:
	var result: Array[Node] = []
	for child in node.get_children():
		result.append(child)
		result.append_array(_get_all_children(child))
	return result
