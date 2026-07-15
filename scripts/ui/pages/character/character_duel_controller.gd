class_name CharacterDuelController
extends RefCounted

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")


static func show_martial_duel(page: Control, npc_id: String) -> void:
	if not World.can_interact_with_npc(npc_id):
		page.emit_signal("action_requested", &"notice", {"text": "必须在NPC身边才能武斗。"})
		return

	# 暂停NPC移动
	World.set_paused(true)

	var npc: Dictionary = World.get_npc(npc_id)
	var player: Dictionary = World.get_npc("player_001")
	var player_body: int = FormatUtils.stat_value(player.get("stats", {}), "body")
	var npc_body: int = FormatUtils.stat_value(npc.get("stats", {}), "body")

	var player_hp: int = maxi(3, ceili(float(player_body) / 18.0))
	var npc_hp: int = maxi(3, ceili(float(npc_body) / 18.0))

	page.duel_state = {
		"npc_id": npc_id,
		"npc_name": String(npc.get("name", "NPC")),
		"player_hp": player_hp,
		"player_max_hp": player_hp,
		"npc_hp": npc_hp,
		"npc_max_hp": npc_hp,
		"round": 0,
	}

	var popup = page._create_popup("武斗 - %s" % page.duel_state["npc_name"])
	var vbox: VBoxContainer = popup["vbox"]

	# 开始界面信息
	vbox.add_child(page._popup_label("双方血量："))
	var hp_info = Label.new()
	hp_info.text = "你：%d HP  vs  %s：%d HP" % [player_hp, page.duel_state["npc_name"], npc_hp]
	hp_info.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	hp_info.add_theme_font_size_override("font_size", 14)
	vbox.add_child(hp_info)

	vbox.add_child(page._popup_label("胜利奖励：武+15经验，关系+6"))
	vbox.add_child(page._popup_label("失败惩罚：关系-4，体力-5"))

	# 血量条区域（后续更新用）
	var player_hp_bar = ProgressBar.new()
	player_hp_bar.max_value = player_hp
	player_hp_bar.value = player_hp
	player_hp_bar.custom_minimum_size = Vector2(0, 20)
	vbox.add_child(player_hp_bar)
	var player_hp_label = Label.new()
	player_hp_label.text = "你：%d/%d" % [player_hp, player_hp]
	player_hp_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	vbox.add_child(player_hp_label)

	var npc_hp_bar = ProgressBar.new()
	npc_hp_bar.max_value = npc_hp
	npc_hp_bar.value = npc_hp
	npc_hp_bar.custom_minimum_size = Vector2(0, 20)
	vbox.add_child(npc_hp_bar)
	var npc_hp_label = Label.new()
	npc_hp_label.text = "%s：%d/%d" % [page.duel_state["npc_name"], npc_hp, npc_hp]
	npc_hp_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	vbox.add_child(npc_hp_label)

	# 回合信息
	var round_label = Label.new()
	round_label.text = ""
	round_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	round_label.add_theme_font_size_override("font_size", 14)
	vbox.add_child(round_label)

	# 石头剪刀布按钮
	var rps_row = HBoxContainer.new()
	rps_row.add_theme_constant_override("separation", 12)
	rps_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(rps_row)

	var choices = ["石头", "剪刀", "布"]
	for choice in choices:
		var btn = _make_button(page, choice)
		btn.custom_minimum_size = Vector2(80, 50)
		btn.pressed.connect(func():
			page._play_ui_sound("ui_click")
			_resolve_martial_round(page, choice, popup, player_hp_bar, player_hp_label, npc_hp_bar, npc_hp_label, round_label, rps_row)
		)
		rps_row.add_child(btn)

	# 返回按钮
	var back_btn = _make_button(page, "返回角色")
	back_btn.pressed.connect(func():
		page._play_ui_sound("ui_back")
		page._close_popup(popup)
		page.duel_state = {}
		World.set_paused(false)
	)
	vbox.add_child(back_btn)


static func _resolve_martial_round(page: Control, player_choice: String, popup: Dictionary, player_hp_bar: ProgressBar, player_hp_label: Label, npc_hp_bar: ProgressBar, npc_hp_label: Label, round_label: Label, rps_row: HBoxContainer) -> void:
	page.duel_state["round"] += 1
	var round_num: int = page.duel_state["round"]

	# NPC随机出招
	var npc_choices = ["石头", "剪刀", "布"]
	var npc_choice: String = npc_choices[randi() % npc_choices.size()]

	# 判定：石头>剪刀>布>石头
	var player_wins: bool = false
	var draw: bool = false
	if player_choice == npc_choice:
		draw = true
	elif (player_choice == "石头" and npc_choice == "剪刀") or \
		 (player_choice == "剪刀" and npc_choice == "布") or \
		 (player_choice == "布" and npc_choice == "石头"):
		player_wins = true

	var result_text: String = "第%d回合：你出【%s】，%s出【%s】" % [round_num, player_choice, page.duel_state["npc_name"], npc_choice]

	if draw:
		result_text += " —— 平局！"
		round_label.text = result_text
		return
	elif player_wins:
		page.duel_state["npc_hp"] -= 1
		result_text += " —— 你赢了！"
	else:
		page.duel_state["player_hp"] -= 1
		result_text += " —— 你输了！"

	round_label.text = result_text

	# 更新血量条
	player_hp_bar.value = page.duel_state["player_hp"]
	player_hp_label.text = "你：%d/%d" % [page.duel_state["player_hp"], page.duel_state["player_max_hp"]]
	npc_hp_bar.value = page.duel_state["npc_hp"]
	npc_hp_label.text = "%s：%d/%d" % [page.duel_state["npc_name"], page.duel_state["npc_hp"], page.duel_state["npc_max_hp"]]

	# 判定胜负
	if page.duel_state["npc_hp"] <= 0:
		# 玩家胜利
		World.add_player_stat_exp("martial", 15)
		World.change_npc_relation(page.duel_state["npc_id"], 6)
		page._play_ui_sound("ui_confirm_trade")
		round_label.text = result_text + "\n你获得了武斗胜利！武+15经验，关系+6"
		_disable_rps_buttons(rps_row)
		page.duel_state = {}
		return
	elif page.duel_state["player_hp"] <= 0:
		# 玩家失败
		World.change_npc_relation(page.duel_state["npc_id"], -4)
		World.state.player_vitality = maxi(0, World.state.player_vitality - 5)
		page._play_ui_sound("ui_back")
		round_label.text = result_text + "\n你战败了。关系-4，体力-5"
		_disable_rps_buttons(rps_row)
		page.duel_state = {}
		return


static func _disable_rps_buttons(rps_row: HBoxContainer) -> void:
	for child in rps_row.get_children():
		if child is Button:
			child.disabled = true


static func show_wit_duel(page: Control, npc_id: String) -> void:
	if not World.can_interact_with_npc(npc_id):
		page.emit_signal("action_requested", &"notice", {"text": "必须在NPC身边才能智斗。"})
		return

	# 暂停NPC移动
	World.set_paused(true)

	var npc: Dictionary = World.get_npc(npc_id)
	var player: Dictionary = World.get_npc("player_001")
	var player_wisdom: int = FormatUtils.stat_value(player.get("stats", {}), "wisdom")
	var npc_wisdom: int = FormatUtils.stat_value(npc.get("stats", {}), "wisdom")
	var time_limit: int = clampi(90 + (player_wisdom - npc_wisdom) * 2, 45, 180)

	# 数独弹窗使用较小尺寸
	var popup = page._create_popup("智斗 - %s" % String(npc.get("name", "NPC")), Vector2(280, 380))
	var vbox: VBoxContainer = popup["vbox"]

	vbox.add_child(page._popup_label("4x4数独挑战"))
	vbox.add_child(page._popup_label("时限：%d秒" % time_limit))
	vbox.add_child(page._popup_label("胜利：智+15，关系+6 | 失败：关系-4"))

	_start_wit_duel_game(page, npc_id, time_limit, popup)


static func _start_wit_duel_game(page: Control, npc_id: String, time_limit: int, popup: Dictionary) -> void:
	var vbox: VBoxContainer = popup["vbox"]

	# 清理可能存在的旧Timer
	for child in page.get_children():
		if child is Timer:
			child.stop()
			page.remove_child(child)
			child.queue_free()

	# 生成4x4数独
	var solution = _generate_4x4_sudoku()
	var puzzle = solution.duplicate(true)

	# 挖空一些格子（保留约8-10个提示）
	var cells_to_remove: int = 6
	var all_cells: Array = []
	for r in range(4):
		for c in range(4):
			all_cells.append(Vector2i(r, c))
	all_cells.shuffle()
	for i in range(min(cells_to_remove, all_cells.size())):
		var cell: Vector2i = all_cells[i]
		puzzle[cell.x][cell.y] = 0

	# 存储到duel_state
	page.duel_state = {
		"type": "wit",
		"npc_id": npc_id,
		"solution": solution,
		"puzzle": puzzle,
		"time_limit": time_limit,
		"finished": false,
	}

	# 倒计时标签
	var timer_label = Label.new()
	timer_label.text = "剩余时间：%d秒" % time_limit
	timer_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	timer_label.add_theme_font_size_override("font_size", 16)
	vbox.add_child(timer_label)
	page._wit_duel_timer_label = timer_label
	page._wit_duel_remaining = float(time_limit)
	page._wit_duel_active = true

	# 数独网格（在Timer之前声明，以便闭包可以访问）
	var grid = GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 3)
	grid.add_theme_constant_override("v_separation", 3)
	vbox.add_child(grid)

	# 结果标签（在Timer之前声明）
	var result_label = Label.new()
	result_label.text = ""
	result_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	result_label.add_theme_font_size_override("font_size", 14)
	vbox.add_child(result_label)

	var inputs: Array = []  # 存储 LineEdit 引用

	for r in range(4):
		for c in range(4):
			if puzzle[r][c] != 0:
				# 预填数字
				var lbl = Label.new()
				lbl.text = "%d" % puzzle[r][c]
				lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				lbl.custom_minimum_size = Vector2(40, 40)
				lbl.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
				lbl.add_theme_font_size_override("font_size", 20)
				var lbl_style = StyleBoxFlat.new()
				lbl_style.bg_color = Color(0.208, 0.133, 0.086, 0.7)
				lbl_style.border_color = Color(0.463, 0.314, 0.169, 0.6)
				lbl_style.set_border_width_all(1)
				lbl_style.set_corner_radius_all(2)
				lbl.add_theme_stylebox_override("normal", lbl_style)
				grid.add_child(lbl)
				inputs.append(null)
			else:
				# 空白格用 LineEdit
				var line_edit = LineEdit.new()
				line_edit.custom_minimum_size = Vector2(40, 40)
				line_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
				line_edit.placeholder_text = ""
				line_edit.max_length = 1
				line_edit.add_theme_font_size_override("font_size", 20)
				line_edit.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
				var le_style = StyleBoxFlat.new()
				le_style.bg_color = Color(0.13, 0.086, 0.059, 0.9)
				le_style.border_color = Color(0.608, 0.427, 0.208, 1)
				le_style.set_border_width_all(1)
				le_style.set_corner_radius_all(2)
				le_style.content_margin_left = 4.0
				le_style.content_margin_top = 4.0
				le_style.content_margin_right = 4.0
				le_style.content_margin_bottom = 4.0
				line_edit.add_theme_stylebox_override("normal", le_style)
				grid.add_child(line_edit)
				inputs.append(line_edit)

	page.duel_state["inputs"] = inputs

	# 按钮行
	var btn_row = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 8)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_row)

	var submit_btn = _make_button(page, "提交")
	submit_btn.pressed.connect(func():
		if page.duel_state.get("finished", false):
			return
		page.duel_state["finished"] = true
		page._wit_duel_active = false
		# 收集玩家输入
		var player_grid: Array = []
		var idx: int = 0
		for r in range(4):
			var row_arr: Array = []
			for c in range(4):
				if inputs[idx] == null:
					row_arr.append(puzzle[r][c])
				else:
					var val: int = int(inputs[idx].text.strip_edges())
					if val < 1 or val > 4:
						val = 0
					row_arr.append(val)
				idx += 1
			player_grid.append(row_arr)
		# 验证
		if _validate_4x4_sudoku(player_grid):
			World.add_player_stat_exp("wisdom", 15)
			World.change_npc_relation(npc_id, 6)
			page._play_ui_sound("ui_confirm_trade")
			result_label.text = "数独正确！智+15经验，关系+6"
		else:
			World.change_npc_relation(npc_id, -4)
			page._play_ui_sound("ui_back")
			result_label.text = "数独错误！关系-4"
		_disable_sudoku_inputs(grid)
	)
	btn_row.add_child(submit_btn)

	var back_btn = _make_button(page, "返回角色")
	back_btn.pressed.connect(func():
		page._play_ui_sound("ui_back")
		page._wit_duel_active = false
		if not page.duel_state.get("finished", false):
			page.duel_state["finished"] = true
		page._close_popup(popup)
		page.duel_state = {}
		World.set_paused(false)
	)
	btn_row.add_child(back_btn)


static func _generate_4x4_sudoku() -> Array:
	# 生成一个有效的4x4数独解
	# 使用简单的回溯法
	var grid: Array = [[0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0]]
	_solve_4x4_sudoku(grid)
	return grid


static func _solve_4x4_sudoku(grid: Array) -> bool:
	for r in range(4):
		for c in range(4):
			if grid[r][c] == 0:
				var nums: Array = [1, 2, 3, 4]
				nums.shuffle()
				for num in nums:
					if _is_valid_4x4_placement(grid, r, c, num):
						grid[r][c] = num
						if _solve_4x4_sudoku(grid):
							return true
						grid[r][c] = 0
				return false
	return true


static func _is_valid_4x4_placement(grid: Array, row: int, col: int, num: int) -> bool:
	# 检查行（跳过自身位置）
	for c in range(4):
		if c == col:
			continue
		if grid[row][c] == num:
			return false
	# 检查列（跳过自身位置）
	for r in range(4):
		if r == row:
			continue
		if grid[r][col] == num:
			return false
	# 检查2x2宫（跳过自身位置）
	var box_r: int = (row / 2) * 2
	var box_c: int = (col / 2) * 2
	for r in range(box_r, box_r + 2):
		for c in range(box_c, box_c + 2):
			if r == row and c == col:
				continue
			if grid[r][c] == num:
				return false
	return true


static func _validate_4x4_sudoku(grid: Array) -> bool:
	for r in range(4):
		for c in range(4):
			var val: int = grid[r][c]
			if val < 1 or val > 4:
				return false
			if not _is_valid_4x4_placement(grid, r, c, val):
				return false
	return true


static func _disable_sudoku_inputs(grid: GridContainer) -> void:
	for child in grid.get_children():
		if child is LineEdit:
			child.editable = false


static func _make_button(page: Control, text: String) -> Button:
	var btn = Button.new()
	btn.text = text
	page._apply_btn_style(btn)
	return btn
