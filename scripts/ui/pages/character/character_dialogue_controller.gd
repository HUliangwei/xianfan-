class_name CharacterDialogueController
extends RefCounted

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")

const STANDARD_EVENTS := ["招揽", "过户", "求婚", "刺杀", "和好", "切磋仙法"]


static func show_dialogue_view(page: Control, npc: Dictionary) -> void:
	page._clear(page.content_container)
	var can_interact: bool = page.get_meta("_force_interact") or World.can_interact_with_npc(page.get_meta("_npc_id"))

	var layout = HBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.content_container.add_child(layout)

	# === 左栏：头像 + 对话面板 + 标准事件 ===
	var left = VBoxContainer.new()
	left.custom_minimum_size = Vector2(420, 0)
	layout.add_child(left)

	# 头像
	page._portrait_rect = TextureRect.new()
	page._portrait_rect.custom_minimum_size = Vector2(400, 240)
	page._portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	page._portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	page._portrait_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var portrait_path = _get_npc_portrait_path(page, npc)
	var portrait_tex = _load_runtime_texture(portrait_path)
	if portrait_tex:
		page._portrait_rect.texture = portrait_tex
	left.add_child(page._portrait_rect)

	# 对话面板
	var dialogue_panel = PanelContainer.new()
	dialogue_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(dialogue_panel)
	var dp_style = StyleBoxFlat.new()
	dp_style.bg_color = Color(0.13, 0.086, 0.059, 0.85)
	dp_style.border_color = Color(0.463, 0.314, 0.169, 0.6)
	dp_style.set_border_width_all(1)
	dp_style.set_corner_radius_all(4)
	dp_style.content_margin_left = 8.0
	dp_style.content_margin_top = 6.0
	dp_style.content_margin_right = 8.0
	dp_style.content_margin_bottom = 6.0
	dialogue_panel.add_theme_stylebox_override("panel", dp_style)

	var dialogue_box = VBoxContainer.new()
	dialogue_box.add_theme_constant_override("separation", 5)
	dialogue_panel.add_child(dialogue_box)

	var dialogue_label = Label.new()
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dialogue_label.add_theme_color_override("font_color", Color("c8b896"))
	dialogue_label.add_theme_font_size_override("font_size", 14)
	dialogue_label.text = "%s：「%s」" % [String(npc.get("name", "NPC")), World.get_npc_opening(page.get_meta("_npc_id"))]
	dialogue_box.add_child(dialogue_label)

	# 输入行
	var input_row = HBoxContainer.new()
	input_row.add_theme_constant_override("separation", 6)
	dialogue_box.add_child(input_row)

	var input = LineEdit.new()
	input.placeholder_text = "输入你想对 NPC 说的话"
	input.editable = can_interact
	input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	input.text_submitted.connect(func(_text): _send_npc_dialogue(page, input, dialogue_label))
	input_row.add_child(input)

	var send_btn = _make_button(page, "发送")
	send_btn.pressed.connect(_send_npc_dialogue.bind(page, input, dialogue_label))
	if not can_interact:
		send_btn.disabled = true
		send_btn.tooltip_text = "必须在NPC身边才能对话。可先使用定位。"
	input_row.add_child(send_btn)

	# 标准事件网格
	_add_standard_event_grid(page, dialogue_box, can_interact)

	# === 右栏：NPC简要信息 + 操作按钮 ===
	var right = VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 8)
	layout.add_child(right)

	# 简要信息（精简，避免冗余）
	var family: Dictionary = World.get_family(String(npc.get("family_id", "")))
	var kingdom: Dictionary = World.get_kingdom(String(npc.get("kingdom_id", "")))
	var info_text = "%s｜%d岁｜%s\n%s｜灵根：%s\n%s·%s\nNPC位置：%s\n关系：%d" % [
		String(npc.get("role", "")),
		int(npc.get("age", 0)),
		String(npc.get("gender", "")),
		String(npc.get("cultivation_stage", "凡人")),
		String(npc.get("spiritual_root", "无灵根")),
		String(family.get("name", "")),
		String(kingdom.get("name", "")),
		_npc_location_summary(npc),
		int(npc.get("relation_to_player", 0)),
	]
	var info_label = Label.new()
	info_label.text = info_text
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.add_theme_color_override("font_color", Color("c8b896"))
	info_label.add_theme_font_size_override("font_size", 14)
	right.add_child(info_label)

	# 喜恶信息（带图标）
	var likes: Array = npc.get("gift_likes", [])
	var dislikes: Array = npc.get("gift_dislikes", [])
	# 如果喜恶为空，从当前市场商品随机初始化
	if likes.is_empty() and dislikes.is_empty():
		_init_npc_tastes(page, npc)
		likes = npc.get("gift_likes", [])
		dislikes = npc.get("gift_dislikes", [])

	# 好友/敌人（按关系值top3）
	var social_sep = HSeparator.new()
	right.add_child(social_sep)
	var social_box = HBoxContainer.new()
	social_box.add_theme_constant_override("separation", 16)
	right.add_child(social_box)
	# 好友
	var friend_box = VBoxContainer.new()
	friend_box.add_theme_constant_override("separation", 2)
	social_box.add_child(friend_box)
	var friend_title = Label.new()
	friend_title.text = "好友"
	friend_title.add_theme_color_override("font_color", Color(0.6, 0.85, 0.5, 1))
	friend_title.add_theme_font_size_override("font_size", 12)
	friend_box.add_child(friend_title)
	var friend_names = _get_top_relations(page.get_meta("_npc_id"), true, 3)
	if friend_names.is_empty():
		var fl = Label.new()
		fl.text = "无"
		fl.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
		fl.add_theme_font_size_override("font_size", 11)
		friend_box.add_child(fl)
	else:
		for fn in friend_names:
			var fl = Label.new()
			fl.text = String(fn)
			fl.add_theme_color_override("font_color", Color("c8b896"))
			fl.add_theme_font_size_override("font_size", 11)
			friend_box.add_child(fl)
	# 敌人
	var enemy_box = VBoxContainer.new()
	enemy_box.add_theme_constant_override("separation", 2)
	social_box.add_child(enemy_box)
	var enemy_title = Label.new()
	enemy_title.text = "敌人"
	enemy_title.add_theme_color_override("font_color", Color(0.85, 0.5, 0.5, 1))
	enemy_title.add_theme_font_size_override("font_size", 12)
	enemy_box.add_child(enemy_title)
	var enemy_names = _get_top_relations(page.get_meta("_npc_id"), false, 3)
	if enemy_names.is_empty():
		var el = Label.new()
		el.text = "无"
		el.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
		el.add_theme_font_size_override("font_size", 11)
		enemy_box.add_child(el)
	else:
		for en in enemy_names:
			var el = Label.new()
			el.text = String(en)
			el.add_theme_color_override("font_color", Color("c8b896"))
			el.add_theme_font_size_override("font_size", 11)
			enemy_box.add_child(el)

	# 喜恶展示
	if not likes.is_empty() or not dislikes.is_empty():
		var taste_box = HBoxContainer.new()
		taste_box.add_theme_constant_override("separation", 12)
		right.add_child(taste_box)
		# 喜好
		var like_box = VBoxContainer.new()
		like_box.add_theme_constant_override("separation", 2)
		taste_box.add_child(like_box)
		var like_title = Label.new()
		like_title.text = "喜好"
		like_title.add_theme_color_override("font_color", Color(0.6, 0.85, 0.5, 1))
		like_title.add_theme_font_size_override("font_size", 12)
		like_box.add_child(like_title)
		var like_row = HBoxContainer.new()
		like_row.add_theme_constant_override("separation", 4)
		like_box.add_child(like_row)
		for item_id in likes:
			var iid: String = String(item_id)
			var item: Dictionary = World.get_item(iid)
			var ibox = VBoxContainer.new()
			ibox.add_theme_constant_override("separation", 1)
			ibox.alignment = BoxContainer.ALIGNMENT_CENTER
			like_row.add_child(ibox)
			var icon = _create_small_item_icon(item, iid)
			ibox.add_child(icon)
			var iname = Label.new()
			iname.text = String(item.get("name", iid))
			iname.add_theme_color_override("font_color", Color("c8b896"))
			iname.add_theme_font_size_override("font_size", 10)
			iname.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			ibox.add_child(iname)
		# 厌恶
		var dislike_box = VBoxContainer.new()
		dislike_box.add_theme_constant_override("separation", 2)
		taste_box.add_child(dislike_box)
		var dislike_title = Label.new()
		dislike_title.text = "厌恶"
		dislike_title.add_theme_color_override("font_color", Color(0.85, 0.5, 0.5, 1))
		dislike_title.add_theme_font_size_override("font_size", 12)
		dislike_box.add_child(dislike_title)
		var dislike_row = HBoxContainer.new()
		dislike_row.add_theme_constant_override("separation", 4)
		dislike_box.add_child(dislike_row)
		for item_id in dislikes:
			var iid: String = String(item_id)
			var item: Dictionary = World.get_item(iid)
			var ibox = VBoxContainer.new()
			ibox.add_theme_constant_override("separation", 1)
			ibox.alignment = BoxContainer.ALIGNMENT_CENTER
			dislike_row.add_child(ibox)
			var icon = _create_small_item_icon(item, iid)
			ibox.add_child(icon)
			var iname = Label.new()
			iname.text = String(item.get("name", iid))
			iname.add_theme_color_override("font_color", Color("c8b896"))
			iname.add_theme_font_size_override("font_size", 10)
			iname.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			ibox.add_child(iname)

	# 链接按钮行
	var link_row = HBoxContainer.new()
	link_row.add_theme_constant_override("separation", 5)
	right.add_child(link_row)
	var family_btn = _make_link_button(page, "家族")
	family_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		page.emit_signal("action_requested", &"family", {"family_id": String(npc.get("family_id", ""))})
	)
	link_row.add_child(family_btn)
	var kingdom_btn = _make_link_button(page, "王国")
	kingdom_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		page.emit_signal("action_requested", &"kingdom", {"kingdom_id": String(npc.get("kingdom_id", ""))})
	)
	link_row.add_child(kingdom_btn)
	var linggen_btn = _make_link_button(page, "灵根")
	linggen_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		page.emit_signal("action_requested", &"concept_detail", {"title": "灵根", "text": page._concept_text("灵根")})
	)
	link_row.add_child(linggen_btn)

	# 分隔
	var sep = HSeparator.new()
	right.add_child(sep)

	# 操作按钮（两行排列）
	var btn_row1 = HBoxContainer.new()
	btn_row1.add_theme_constant_override("separation", 6)
	btn_row1.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_child(btn_row1)

	var locate_btn = _make_button(page, "定位")
	locate_btn.pressed.connect(func(): page._play_ui_sound("ui_click"); page._locate_npc())
	btn_row1.add_child(locate_btn)

	var invite_btn = _make_button(page, "邀请同行")
	invite_btn.pressed.connect(func(): page._play_ui_sound("ui_click"); page._invite_npc())
	if not can_interact:
		invite_btn.disabled = true
		invite_btn.tooltip_text = "必须在NPC身边才能邀请同行。"
	btn_row1.add_child(invite_btn)

	var gift_btn = _make_button(page, "送礼")
	gift_btn.pressed.connect(func(): page._play_ui_sound("ui_click"); CharacterGiftController.show_gift_dialog(page, page.get_meta("_npc_id")))
	if not can_interact:
		gift_btn.disabled = true
		gift_btn.tooltip_text = "必须在NPC身边才能送礼。"
	btn_row1.add_child(gift_btn)

	var btn_row2 = HBoxContainer.new()
	btn_row2.add_theme_constant_override("separation", 6)
	btn_row2.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_child(btn_row2)

	var martial_btn = _make_button(page, "武斗")
	martial_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		CharacterDuelController.show_martial_duel(page, page.get_meta("_npc_id"))
	)
	if not can_interact:
		martial_btn.disabled = true
		martial_btn.tooltip_text = "必须在NPC身边才能武斗。"
	btn_row2.add_child(martial_btn)

	var wit_btn = _make_button(page, "智斗")
	wit_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		CharacterDuelController.show_wit_duel(page, page.get_meta("_npc_id"))
	)
	if not can_interact:
		wit_btn.disabled = true
		wit_btn.tooltip_text = "必须在NPC身边才能智斗。"
	btn_row2.add_child(wit_btn)

	var loot_btn = _make_button(page, "劫掠")
	loot_btn.pressed.connect(func(): page._play_ui_sound("ui_click"); page._npc_action("劫掠"))
	if not can_interact:
		loot_btn.disabled = true
		loot_btn.tooltip_text = "必须在NPC身边才能劫掠。"
	btn_row2.add_child(loot_btn)

	# 职位选项（单独小区域）
	var role_options: Array = World.get_role_options_for_npc(page.get_meta("_npc_id"))
	if not role_options.is_empty():
		var role_sep = HSeparator.new()
		right.add_child(role_sep)
		var role_title = Label.new()
		role_title.text = "▸ 职位互动"
		role_title.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		role_title.add_theme_font_size_override("font_size", 13)
		right.add_child(role_title)
		var opt_row = HBoxContainer.new()
		opt_row.add_theme_constant_override("separation", 6)
		opt_row.alignment = BoxContainer.ALIGNMENT_CENTER
		right.add_child(opt_row)
		for option in role_options:
			var opt_btn = _make_button(page, String(option))
			if not can_interact:
				opt_btn.disabled = true
				opt_btn.tooltip_text = "必须在NPC身边才能互动。"
			else:
				opt_btn.pressed.connect(func():
					page._play_ui_sound("ui_click")
					page._npc_role_option(String(option))
				)
			opt_row.add_child(opt_btn)


static func _add_standard_event_grid(page: Control, parent: Control, can_interact: bool) -> void:
	var title = Label.new()
	title.text = "标准事件"
	title.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	title.add_theme_font_size_override("font_size", 13)
	parent.add_child(title)

	var grid = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	parent.add_child(grid)

	var is_mortal: bool = String(World.state.player_cultivation_stage) == "凡人"
	for action in STANDARD_EVENTS:
		var btn = _make_button(page, action)
		btn.custom_minimum_size = Vector2(90, 50)
		if not can_interact:
			btn.disabled = true
			btn.tooltip_text = "必须在NPC身边才能互动。"
		elif action == "切磋仙法" and is_mortal:
			btn.disabled = true
			btn.tooltip_text = "玩家仍是凡人，仙法相关互动不可用。"
		else:
			btn.pressed.connect(func():
				page._play_ui_sound("ui_click")
				_standard_event_action(page, action)
			)
		grid.add_child(btn)


static func _standard_event_action(page: Control, action: String) -> void:
	match action:
		"招揽":
			page._npc_action("招揽")
		"过户":
			page._npc_action("过户")
		"求婚":
			page._npc_action("求婚")
		"刺杀":
			page._npc_action("刺杀")
		"和好":
			page._npc_action("和好")
		"切磋仙法":
			page.emit_signal("action_requested", &"notice", {"text": "切磋仙法功能后续接入。"})
		_:
			page.emit_signal("action_requested", &"notice", {"text": "%s功能后续接入。" % action})


static func _send_npc_dialogue(page: Control, input: LineEdit, dialogue_label: Label) -> void:
	var text: String = input.text.strip_edges()
	if text == "":
		return
	var npc_name: String = String(World.get_npc(page.get_meta("_npc_id")).get("name", "NPC"))
	dialogue_label.text = "你：%s\n%s：思考中……" % [text, npc_name]
	input.text = ""
	page._play_ui_sound("ui_click")
	var reply: String = World.send_npc_message(page.get_meta("_npc_id"), text)
	dialogue_label.text = "你：%s\n%s：「%s」" % [text, npc_name, reply]


static func _init_npc_tastes(page: Control, npc: Dictionary) -> void:
	# 从当前市场商品中随机选择喜好和厌恶各3个
	var location: Dictionary = World.get_current_location()
	var goods: Dictionary = location.get("market_goods", {})
	var all_ids: Array = goods.keys()
	if all_ids.size() < 6:
		# 市场商品不足，从所有物品中补充
		for iid in World.get_inventory().keys():
			if not all_ids.has(iid):
				all_ids.append(iid)
	if all_ids.size() < 6:
		return
	all_ids.shuffle()
	var likes: Array = []
	var dislikes: Array = []
	for i in range(min(3, all_ids.size() / 2)):
		likes.append(all_ids[i])
	for i in range(min(3, all_ids.size() / 2)):
		var idx: int = all_ids.size() / 2 + i
		if idx < all_ids.size():
			dislikes.append(all_ids[idx])
	npc["gift_likes"] = likes
	npc["gift_dislikes"] = dislikes


static func _get_top_relations(npc_id: String, friends: bool, count: int) -> Array[String]:
	var all_npcs: Dictionary = World.get_all_npcs()
	var result: Array[String] = []
	for other_id in all_npcs.keys():
		var other: Dictionary = all_npcs[other_id]
		var oid: String = String(other_id)
		if oid == npc_id or oid == "player_001":
			continue
		var rel: int = int(other.get("relation_to_player", 0))
		if friends and rel > 0:
			result.append("%s(%d)" % [String(other.get("name", oid)), rel])
		elif not friends and rel < 0:
			result.append("%s(%d)" % [String(other.get("name", oid)), rel])
	result.sort_custom(func(a, b):
		var va: int = int(a.get_slice("(", -1).rstrip(")"))
		var vb: int = int(b.get_slice("(", -1).rstrip(")"))
		if friends:
			return va > vb
		else:
			return va < vb
	)
	if result.size() > count:
		result.resize(count)
	return result


static func _get_npc_portrait_path(page: Control, npc: Dictionary) -> String:
	var sprite_id: String = String(npc.get("character_sprite_id", ""))
	if sprite_id != "":
		var portrait: String = World.get_character_portrait_path(sprite_id)
		if portrait != "" and ResourceLoader.exists(portrait):
			return portrait
	var configured: String = String(npc.get("portrait", ""))
	if configured != "" and ResourceLoader.exists(configured):
		return configured
	var gender: String = String(npc.get("gender", ""))
	if gender == "女":
		return "res://assets/models2d/characters/extracted/generic-female/prop.png"
	return "res://assets/models2d/characters/extracted/generic-male/prop.png"


static func _load_runtime_texture(path: String) -> Texture2D:
	if path == "":
		return null
	if ResourceLoader.exists(path):
		return load(path)
	return null


static func _create_small_item_icon(item: Dictionary, item_id: String) -> TextureRect:
	var icon = TextureRect.new()
	icon.custom_minimum_size = Vector2(24, 24)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_SCALE
	var image_path: String = String(item.get("image", ""))
	if image_path != "" and ResourceLoader.exists(image_path):
		icon.texture = load(image_path)
	else:
		var id_path = "res://assets/items/%s.png" % item_id
		if ResourceLoader.exists(id_path):
			icon.texture = load(id_path)
	return icon


static func _npc_location_summary(npc: Dictionary) -> String:
	return FormatUtils.npc_location_summary(npc)


static func _make_button(page: Control, text: String) -> Button:
	var btn = Button.new()
	btn.text = text
	page._apply_btn_style(btn)
	return btn


static func _make_link_button(page: Control, text: String) -> Button:
	var btn = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(60, 30)
	page._apply_btn_style(btn)
	return btn
