# 子控制器 — 从 npc_interaction_controller.gd 拆分
# 武斗 / 智斗相关（12 个函数）
const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const ArtResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")


# ─── 武斗：石头剪刀布 ────────────────────────────────────────────────────

static func _show_martial_duel_rps(ctx, npc_id):
	var npc = World.get_npc(String(npc_id))
	var player = World.get_npc("player_001")
	var player_hp = max(3, int(ceil(float(ctx._stat_value(player.get("stats", {}), "martial")) / 18.0)))
	var npc_hp = max(3, int(ceil(float(ctx._stat_value(npc.get("stats", {}), "martial")) / 18.0)))
	ctx._show_modal("武斗｜开始")
	ctx._set_modal_restore(ctx._show_npc_card.bind(String(npc_id)))
	ctx._add_label("对手%s\n你的武力值：%d｜对方武力值：%d\n胜利奖励：武力经验+15、好感+6。\n失败惩罚：好感-4、体力-5。" % [String(npc.get("name", npc_id)), player_hp, npc_hp])
	ctx._add_button(ctx.modal_body, "开始武斗", ctx._start_martial_duel_rps.bind(String(npc_id), player_hp, npc_hp))
	ctx._add_button(ctx.modal_body, "可用NPC", ctx._show_npc_card.bind(String(npc_id)))

static func _start_martial_duel_rps(ctx, npc_id, player_hp, npc_hp):
	ctx.npc_state.duel_state = {"type": "martial", "npc_id": String(npc_id), "player_hp": player_hp, "npc_hp": npc_hp}
	ctx._show_martial_duel_round()

static func _show_martial_duel_round(ctx):
	var npc_id = String(ctx.npc_state.duel_state.get("npc_id", ""))
	var npc = World.get_npc(npc_id)
	ctx._show_modal("武斗｜石头剪刀布")
	ctx._set_modal_restore(ctx._show_martial_duel_round)
	ctx._add_label("对手%s\n你的武力值：%d｜对方武力值：%d\n每轮选择石头、剪刀或布，输的一方扣1点武力值，先归零者失败。" % [String(npc.get("name", npc_id)), int(ctx.npc_state.duel_state.get("player_hp", 0)), int(ctx.npc_state.duel_state.get("npc_hp", 0))])
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	ctx.modal_body.add_child(row)
	for choice in ["石头", "剪刀", "布"]:
		ctx._add_button(row, choice, ctx._martial_duel_choose.bind(choice))
	ctx._add_button(ctx.modal_body, "可用NPC", ctx._show_npc_card.bind(npc_id))

static func _martial_duel_choose(ctx, choice):
	var npc_choice = ["石头", "剪刀", "布"][randi() % 3]
	var result = ctx._rps_result(String(choice), npc_choice)
	if result > 0:
		ctx.npc_state.duel_state["npc_hp"] = int(ctx.npc_state.duel_state.get("npc_hp", 0)) - 1
	elif result < 0:
		ctx.npc_state.duel_state["player_hp"] = int(ctx.npc_state.duel_state.get("player_hp", 0)) - 1
	if int(ctx.npc_state.duel_state.get("npc_hp", 0)) <= 0:
		ctx._apply_duel_reward(String(ctx.npc_state.duel_state.get("npc_id", "")), "martial", "胜利")
		return
	if int(ctx.npc_state.duel_state.get("player_hp", 0)) <= 0:
		ctx._apply_duel_failure(String(ctx.npc_state.duel_state.get("npc_id", "")), "武斗", "你出%s，对方出%s" % [String(choice), npc_choice])
		return
	ctx._show_martial_duel_round()
	ctx._add_label("上一轮你出%s，对方出%s%s" % [String(choice), npc_choice, "你胜" if result > 0 else ("你败" if result < 0 else "平局")])

static func _rps_result(ctx, a, b):
	if a == b:
		return 0
	if (a == "石头" and b == "剪刀") or (a == "剪刀" and b == "布") or (a == "布" and b == "石头"):
		return 1
	return -1


# ─── 智斗：数独 ──────────────────────────────────────────────────────────

static func _show_wit_duel_sudoku(ctx, npc_id):
	var npc = World.get_npc(String(npc_id))
	var player = World.get_npc("player_001")
	var player_wisdom = ctx._stat_value(player.get("stats", {}), "wisdom")
	var npc_wisdom = ctx._stat_value(npc.get("stats", {}), "wisdom")
	var limit = clampi(90 + (player_wisdom - npc_wisdom) * 2, 45, 180)
	ctx._show_modal("智斗｜开始")
	ctx._set_modal_restore(ctx._show_npc_card.bind(String(npc_id)))
	ctx._add_label("对手%s\n你的智力%d｜对方智力：%d｜数独时限：%d秒\n胜利奖励：智力经验+15、好感+6。\n失败惩罚：好感-4、智力经验不增加。" % [String(npc.get("name", npc_id)), player_wisdom, npc_wisdom, limit])
	ctx._add_button(ctx.modal_body, "开始智斗", ctx._start_wit_duel_sudoku.bind(String(npc_id), limit))
	ctx._add_button(ctx.modal_body, "可用NPC", ctx._show_npc_card.bind(String(npc_id)))

static func _start_wit_duel_sudoku(ctx, npc_id, limit):
	var npc = World.get_npc(String(npc_id))
	ctx._show_modal("智斗｜数独")
	ctx._set_modal_restore(ctx._show_wit_duel_sudoku.bind(npc_id))
	ctx.npc_state.duel_state = {"type": "wit", "npc_id": String(npc_id), "deadline": Time.get_ticks_msec() + limit * 1000}
	ctx._add_label("对手%s｜限时%d秒\n完成4×4数独即可智斗胜利。每行、每列、每2×2宫必须填入1-4。" % [String(npc.get("name", npc_id)), limit])
	var countdown = Label.new()
	countdown.text = "剩余时间：%d 秒" % int(limit)
	countdown.add_theme_color_override("font_color", Color(1.0, 0.78, 0.28))
	ctx.modal_body.add_child(countdown)
	ctx.call_deferred("_update_wit_countdown", countdown)
	var puzzle = [
		[1, 0, 0, 4],
		[0, 4, 1, 0],
		[0, 1, 4, 0],
		[4, 0, 0, 1]
	]
	var inputs = []
	var grid = GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 5)
	grid.add_theme_constant_override("v_separation", 5)
	ctx.modal_body.add_child(grid)
	for r in range(4):
		for c in range(4):
			var edit = LineEdit.new()
			edit.custom_minimum_size = Vector2(52, 44)
			edit.max_length = 1
			if int(puzzle[r][c]) != 0:
				edit.text = str(puzzle[r][c])
				edit.editable = false
			grid.add_child(edit)
			inputs.append(edit)
	ctx._add_button(ctx.modal_body, "提交答案", ctx._submit_wit_duel_sudoku.bind(String(npc_id), inputs))
	ctx._add_button(ctx.modal_body, "可用NPC", ctx._show_npc_card.bind(String(npc_id)))

static func _update_wit_countdown(ctx, label):
	# 不暂停执行，避免 main_screen.gd 的路由函数被 Godot 4 识别成协程。
	# 每秒通过 Timer 回调刷新一次倒计时。
	_update_wit_countdown_tick(ctx, label)

static func _update_wit_countdown_tick(ctx, label):
	if not is_instance_valid(ctx) or not is_instance_valid(label):
		return
	if ctx.modal_layer == null or not ctx.modal_layer.visible:
		return
	if ctx.main_modal_title == null or String(ctx.main_modal_title.text) != "智斗｜数独：":
		return
	var left = max(0, int(ceil(float(int(ctx.npc_state.duel_state.get("deadline", 0)) - Time.get_ticks_msec()) / 1000.0)))
	label.text = "剩余时间：%d 秒" % left
	if left <= 0:
		return
	var timer = ctx.get_tree().create_timer(1.0)
	timer.timeout.connect(func():
		_update_wit_countdown_tick(ctx, label)
	)

static func _submit_wit_duel_sudoku(ctx, npc_id, inputs):
	if Time.get_ticks_msec() > int(ctx.npc_state.duel_state.get("deadline", 0)):
		ctx._apply_duel_failure(String(npc_id), "智斗", "超时")
		return
	var answer = [1, 2, 3, 4, 3, 4, 1, 2, 2, 1, 4, 3, 4, 3, 2, 1]
	for i in range(answer.size()):
		if int(inputs[i].text) != int(answer[i]):
			ctx._apply_duel_failure(String(npc_id), "智斗", "数独未完成或答案不对")
			return
	ctx._apply_duel_reward(String(npc_id), "wisdom", "智斗")


# ─── 斗争结算 ──────────────────────────────────────────────────────────

static func _apply_duel_reward(ctx, npc_id, stat_id, label):
	World.add_player_stat_exp(String(stat_id), 15)
	World.change_npc_relation(String(npc_id), 6)
	ctx._show_modal("%s胜利" % String(label))
	ctx._add_label("%s胜利。\n胜利奖励%s经验+15，对方好感+6。\n后续任务和事件系统可监听该结果完成对应目标。" % [String(label), ctx._six_stat_label(String(stat_id))])
	ctx._add_button(ctx.modal_body, "可用NPC", ctx._show_npc_card.bind(String(npc_id)))

static func _apply_duel_failure(ctx, npc_id, label, reason):
	World.change_npc_relation(String(npc_id), -4)
	if String(label) == "武斗":
		World.state.player_vitality = max(0, int(World.state.player_vitality) - 5)
	ctx._show_modal("%s失败" % String(label))
	ctx._add_label("%s失败%s。\n失败惩罚：对方好感-4%s" % [String(label), String(reason), "，体力-5" if String(label) == "武斗" else ""])
	ctx._add_button(ctx.modal_body, "可用NPC", ctx._show_npc_card.bind(String(npc_id)))
