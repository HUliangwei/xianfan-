extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	print("=== GameShell 加载验证 ===")
	
	# 验证所有页面场景可加载
	var pages := [
		"res://scenes/ui/pages/system_page.tscn",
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
		"res://scenes/ui/pages/settings_page.tscn",
		"res://scenes/ui/pages/save_load_page.tscn",
	]
	
	for path in pages:
		_verify_scene(path)
	
	# 验证 GameShell 场景
	_verify_scene("res://scenes/ui/shell/game_shell.tscn")
	
	# 验证弹窗场景
	var popups := [
		"res://scenes/ui/popups/base_popup.tscn",
		"res://scenes/ui/popups/confirm_dialog.tscn",
		"res://scenes/ui/popups/quantity_dialog.tscn",
		"res://scenes/ui/popups/item_detail_dialog.tscn",
		"res://scenes/ui/popups/npc_detail_dialog.tscn",
		"res://scenes/ui/popups/reward_dialog.tscn",
		"res://scenes/ui/popups/error_dialog.tscn",
	]
	for path in popups:
		_verify_scene(path)
	
	# 验证组件场景
	var components := [
		"res://scenes/ui/components/page_shell.tscn",
		"res://scenes/ui/components/item_row.tscn",
		"res://scenes/ui/components/entity_card.tscn",
		"res://scenes/ui/components/stat_row.tscn",
		"res://scenes/ui/components/empty_state.tscn",
		"res://scenes/ui/components/resource_entry.tscn",
	]
	for path in components:
		_verify_scene(path)
	
	# 验证系统页实例化并检查按钮样式
	print("\n=== 系统页样式验证 ===")
	_verify_system_page_styles()
	
	# 输出结果
	print("\n=== 验证结果 ===")
	if failures.is_empty():
		print("PASS: 全部场景加载验证通过")
		quit(0)
	else:
		for f in failures:
			print("FAIL: %s" % f)
		quit(1)


func _verify_scene(path: String) -> void:
	var scene = load(path)
	if scene == null:
		failures.append("无法加载: %s" % path)
		return
	if not scene is PackedScene:
		failures.append("不是PackedScene: %s" % path)
		return
	print("OK: %s" % path)


func _verify_system_page_styles() -> void:
	var scene = load("res://scenes/ui/pages/system_page.tscn")
	if scene == null:
		failures.append("系统页场景加载失败")
		return
	
	var instance = scene.instantiate()
	if instance == null:
		failures.append("系统页实例化失败")
		return
	
	# 检查面板是否有自定义StyleBox
	var frame = instance.find_child("Frame", true, false) as PanelContainer
	if frame != null:
		var panel_style = frame.get_theme_stylebox("panel")
		if panel_style != null and panel_style is StyleBoxFlat:
			var sb := panel_style as StyleBoxFlat
			if sb.border_width_left >= 2:
				print("OK 面板边框宽度: %dpx" % sb.border_width_left)
			else:
				print("WARNING 面板边框较细: %dpx" % sb.border_width_left)
		else:
			print("WARNING 面板未使用自定义StyleBoxFlat")
	
	# 检查按钮是否有自定义StyleBox
	var button_names := ["NewGameButton", "SaveButton", "LoadButton", "SettingsButton", "DebugButton"]
	for btn_name in button_names:
		var button = instance.find_child(btn_name, true, false) as Button
		if button != null:
			var normal_style = button.get_theme_stylebox("normal")
			if normal_style != null and normal_style is StyleBoxFlat:
				var sb := normal_style as StyleBoxFlat
				if sb.content_margin_left >= 12:
					print("OK 按钮 %s 内边距: %dpx" % [btn_name, sb.content_margin_left])
				else:
					print("WARNING 按钮 %s 内边距不足: %dpx" % [btn_name, sb.content_margin_left])
			else:
				print("WARNING 按钮 %s 未使用自定义StyleBox" % btn_name)
	
	# 检查标题颜色
	var title = instance.find_child("TitleLabel", true, false) as Label
	if title != null:
		var color = title.get_theme_color("font_color")
		if color.r > 0.7 and color.g > 0.5:
			print("OK 标题颜色: 铜色高亮")
		else:
			print("WARNING 标题颜色可能不够突出")
	
	instance.queue_free()
