class_name CharacterGiftController
extends RefCounted

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")


static func show_gift_dialog(page: Control, npc_id: String) -> void:
	_show_gift_dialog_impl(page, npc_id)


static func _show_gift_dialog_impl(page: Control, npc_id: String) -> void:
	if not World.can_interact_with_npc(npc_id):
		page.emit_signal("action_requested", &"notice", {"text": "必须在NPC身边才能送礼。"})
		return

	World.set_paused(true)
	var npc: Dictionary = World.get_npc(npc_id)
	var popup = page._create_popup("送礼 - %s" % String(npc.get("name", "NPC")))
	var vbox: VBoxContainer = popup["vbox"]

	# 喜好/厌恶信息
	var likes: Array = npc.get("gift_likes", [])
	var dislikes: Array = npc.get("gift_dislikes", [])
	var like_names: Array = []
	for lid in likes:
		var item: Dictionary = World.get_item(String(lid))
		like_names.append(String(item.get("name", String(lid))))
	var dislike_names: Array = []
	for did in dislikes:
		var item: Dictionary = World.get_item(String(did))
		dislike_names.append(String(item.get("name", String(did))))
	var taste_text = "喜好：%s\n厌恶：%s" % [
		(", ".join(like_names) if not like_names.is_empty() else "无"),
		(", ".join(dislike_names) if not dislike_names.is_empty() else "无"),
	]
	vbox.add_child(page._popup_label(taste_text))

	# 分隔
	var sep1 = HSeparator.new()
	vbox.add_child(sep1)

	# --- 金币赠送区域 ---
	vbox.add_child(page._popup_copper_label("赠送金币"))
	var money_row = HBoxContainer.new()
	money_row.add_theme_constant_override("separation", 6)
	vbox.add_child(money_row)

	var money_spin = SpinBox.new()
	money_spin.min_value = 1
	money_spin.max_value = 99999
	money_spin.step = 10
	money_spin.value = 100
	money_spin.custom_minimum_size = Vector2(100, 0)
	money_row.add_child(money_spin)

	var money_btn = _make_button(page, "赠送金币")
	money_btn.pressed.connect(func():
		var amount: int = int(money_spin.value)
		if amount <= 0:
			return
		World.give_money_to_npc(npc_id, amount)
		page._play_ui_sound("ui_confirm_trade")
		page._close_popup(popup)
		page.refresh()
	)
	money_row.add_child(money_btn)

	# 分隔
	var sep2 = HSeparator.new()
	vbox.add_child(sep2)

	# --- 背包物品赠送区域 ---
	vbox.add_child(page._popup_copper_label("赠送物品"))
	var inventory: Dictionary = World.get_inventory()
	if inventory.is_empty():
		vbox.add_child(page._popup_label("背包为空，没有可赠送的物品。"))
	else:
		var scroll = ScrollContainer.new()
		scroll.custom_minimum_size = Vector2(0, 200)
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		vbox.add_child(scroll)

		var inv_vbox = VBoxContainer.new()
		inv_vbox.add_theme_constant_override("separation", 4)
		scroll.add_child(inv_vbox)

		for item_id in inventory.keys():
			var iid: String = String(item_id)
			var item: Dictionary = World.get_item(iid)
			var item_name: String = String(item.get("name", iid))
			var item_count: int = int(inventory[item_id])
			var default_price: int = int(item.get("default_price", 10))

			# 效果倍率
			var multiplier: float = 1.0
			if likes.has(iid):
				multiplier = 1.5
			elif dislikes.has(iid):
				multiplier = 0.5
			var mult_text: String = ""
			if multiplier == 1.5:
				mult_text = " (喜好 x1.5)"
			elif multiplier == 0.5:
				mult_text = " (厌恶 x0.5)"

			var row = HBoxContainer.new()
			row.add_theme_constant_override("separation", 4)
			inv_vbox.add_child(row)

			var info_lbl = Label.new()
			info_lbl.text = "%s x%d / %d金%s" % [item_name, item_count, default_price, mult_text]
			info_lbl.custom_minimum_size = Vector2(220, 0)
			info_lbl.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
			info_lbl.add_theme_font_size_override("font_size", 12)
			row.add_child(info_lbl)

			var item_spin = SpinBox.new()
			item_spin.min_value = 1
			item_spin.max_value = item_count
			item_spin.step = 1
			item_spin.value = 1
			item_spin.custom_minimum_size = Vector2(70, 0)
			row.add_child(item_spin)

			var give_btn = _make_small_button(page, "赠送")
			var captured_iid = iid
			give_btn.pressed.connect(func():
				var amount: int = int(item_spin.value)
				if amount <= 0:
					return
				World.give_item_to_npc(npc_id, captured_iid, amount)
				page._play_ui_sound("ui_confirm_trade")
				page._close_popup(popup)
				page.refresh()
			)
			row.add_child(give_btn)

	# 返回角色按钮
	var back_btn = _make_button(page, "返回角色")
	back_btn.pressed.connect(func():
		page._play_ui_sound("ui_back")
		page._close_popup(popup)
		World.set_paused(false)
	)
	vbox.add_child(back_btn)


static func show_appearance_selector(page: Control) -> void:
	var npc: Dictionary = World.get_npc(page.get_meta("_npc_id"))
	if npc.is_empty():
		return
	var popup = page._create_popup("外观选择｜%s" % String(npc.get("name", page.get_meta("_npc_id"))), Vector2(860, 520))
	var vbox: VBoxContainer = popup["vbox"]

	var layout = HBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(layout)

	# 左侧：头像+立绘预览
	var left = VBoxContainer.new()
	left.custom_minimum_size = Vector2(280, 0)
	layout.add_child(left)
	_add_character_model_preview(page, left, page.get_meta("_npc_id"), Vector2(260, 300))

	# 右侧：选择网格 + 自定义路径
	var right = VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(right)

	# 预设选择区
	var preset_title = Label.new()
	preset_title.text = "预设角色（点击即同步更换头像、立绘、精灵表）"
	preset_title.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	preset_title.add_theme_font_size_override("font_size", 12)
	right.add_child(preset_title)

	var entries: Array = World.get_portrait_model_entries()
	var grid = GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	right.add_child(grid)
	for entry in entries:
		if entry is Dictionary:
			var entry_id: String = String(entry.get("id", ""))
			var label_text: String = String(entry.get("label", entry_id))
			var portrait_path: String = String(entry.get("portrait", ""))
			var model_path: String = String(entry.get("model", ""))
			var btn = Button.new()
			btn.custom_minimum_size = Vector2(120, 140)
			btn.text = label_text
			btn.tooltip_text = "%s\n头像: %s\n立绘: %s" % [label_text, portrait_path, model_path]
			if portrait_path != "" and ResourceLoader.exists(portrait_path):
				var tex: Texture2D = load(portrait_path) as Texture2D
				if tex:
					btn.icon = tex
					btn.expand_icon = true
			var captured_entry_id: String = entry_id
			btn.pressed.connect(func():
				page._play_ui_sound("ui_click")
				_apply_appearance_entry(page, captured_entry_id, popup)
			)
			grid.add_child(btn)

	# 分隔
	var sep = HSeparator.new()
	sep.custom_minimum_size = Vector2(0, 8)
	right.add_child(sep)

	# 自定义路径区
	var custom_title = Label.new()
	custom_title.text = "自定义资源路径（支持导入第三方资源）"
	custom_title.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	custom_title.add_theme_font_size_override("font_size", 12)
	right.add_child(custom_title)

	var custom_panel = PanelContainer.new()
	var cp_style = StyleBoxFlat.new()
	cp_style.bg_color = Color(0.13, 0.086, 0.059, 0.7)
	cp_style.border_color = Color(0.463, 0.314, 0.169, 0.4)
	cp_style.set_border_width_all(1)
	cp_style.set_corner_radius_all(4)
	cp_style.content_margin_left = 8.0
	cp_style.content_margin_top = 8.0
	cp_style.content_margin_right = 8.0
	cp_style.content_margin_bottom = 8.0
	custom_panel.add_theme_stylebox_override("panel", cp_style)
	right.add_child(custom_panel)

	var custom_box = VBoxContainer.new()
	custom_box.add_theme_constant_override("separation", 6)
	custom_panel.add_child(custom_box)

	# 头像路径
	var row_p = HBoxContainer.new()
	row_p.add_theme_constant_override("separation", 6)
	custom_box.add_child(row_p)
	var lbl_p = Label.new()
	lbl_p.custom_minimum_size = Vector2(60, 0)
	lbl_p.text = "头像："
	lbl_p.add_theme_color_override("font_color", Color("c8b896"))
	row_p.add_child(lbl_p)
	var input_portrait = LineEdit.new()
	input_portrait.placeholder_text = "res:// 或 user:// 路径"
	input_portrait.text = String(npc.get("portrait", ""))
	input_portrait.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row_p.add_child(input_portrait)

	# 立绘路径
	var row_m = HBoxContainer.new()
	row_m.add_theme_constant_override("separation", 6)
	custom_box.add_child(row_m)
	var lbl_m = Label.new()
	lbl_m.custom_minimum_size = Vector2(60, 0)
	lbl_m.text = "立绘："
	lbl_m.add_theme_color_override("font_color", Color("c8b896"))
	row_m.add_child(lbl_m)
	var input_model = LineEdit.new()
	input_model.placeholder_text = "res:// 或 user:// 路径"
	input_model.text = String(npc.get("model", ""))
	input_model.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row_m.add_child(input_model)

	# 精灵表基础路径
	var row_s = HBoxContainer.new()
	row_s.add_theme_constant_override("separation", 6)
	custom_box.add_child(row_s)
	var lbl_s = Label.new()
	lbl_s.custom_minimum_size = Vector2(60, 0)
	lbl_s.text = "精灵表："
	lbl_s.add_theme_color_override("font_color", Color("c8b896"))
	row_s.add_child(lbl_s)
	var input_sprites = LineEdit.new()
	input_sprites.placeholder_text = "基础路径（自动拼接动作名）"
	var existing_sprite_id: String = String(npc.get("character_sprite_id", ""))
	if existing_sprite_id != "":
		var sprite_data: Dictionary = World.get_character_sprite_data(existing_sprite_id)
		var first_sprite: String = String(sprite_data.get("sprites", {}).get("idle", ""))
		if first_sprite != "":
			input_sprites.text = first_sprite.replace("_idle.jpg", "").replace("_idle.png", "")
	input_sprites.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row_s.add_child(input_sprites)

	# 保存/清除按钮
	var btn_row = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 6)
	custom_box.add_child(btn_row)
	var save_custom_btn = _make_small_button(page, "保存自定义路径")
	save_custom_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		_save_custom_appearance_paths(page, input_portrait, input_model, input_sprites, popup)
	)
	btn_row.add_child(save_custom_btn)
	var clear_btn = _make_small_button(page, "清除预设绑定")
	clear_btn.pressed.connect(func():
		page._play_ui_sound("ui_click")
		_clear_sprite_binding(page, popup)
	)
	btn_row.add_child(clear_btn)

	# 返回按钮
	var back_btn = _make_button(page, "返回角色")
	back_btn.pressed.connect(func():
		page._play_ui_sound("ui_back")
		page._close_popup(popup)
		page.refresh()
	)
	vbox.add_child(back_btn)


static func _add_character_model_preview(page: Control, parent: Control, npc_id: String, size: Vector2) -> void:
	var npc: Dictionary = World.get_npc(npc_id)
	var portrait_path: String = ""
	var model_path: String = ""
	if not npc.is_empty():
		var sprite_id: String = String(npc.get("character_sprite_id", ""))
		if sprite_id != "":
			portrait_path = World.get_character_portrait_path(sprite_id)
			model_path = World.get_character_model_path(sprite_id)
		if portrait_path == "":
			portrait_path = String(npc.get("portrait", ""))
		if model_path == "":
			model_path = String(npc.get("model", ""))
	if portrait_path == "":
		portrait_path = "res://assets/models2d/characters/extracted/generic-male/prop.png"
	if model_path == "":
		model_path = "res://assets/models2d/characters/extracted/generic-male/prop.png"

	# 头像
	var portrait_panel = PanelContainer.new()
	portrait_panel.custom_minimum_size = Vector2(size.x, 80)
	var pp_style = StyleBoxFlat.new()
	pp_style.bg_color = Color(0.13, 0.086, 0.059, 0.7)
	pp_style.border_color = Color(0.463, 0.314, 0.169, 0.4)
	pp_style.set_border_width_all(1)
	pp_style.set_corner_radius_all(4)
	pp_style.content_margin_left = 4.0
	pp_style.content_margin_top = 4.0
	pp_style.content_margin_right = 4.0
	pp_style.content_margin_bottom = 4.0
	portrait_panel.add_theme_stylebox_override("panel", pp_style)
	parent.add_child(portrait_panel)

	var portrait_holder = Control.new()
	portrait_holder.custom_minimum_size = Vector2(size.x, 74)
	portrait_holder.clip_contents = true
	portrait_panel.add_child(portrait_holder)
	var portrait_tex: Texture2D = _load_runtime_texture(portrait_path)
	if portrait_tex:
		var portrait_rect = TextureRect.new()
		portrait_rect.texture = portrait_tex
		portrait_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		portrait_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait_rect.size = Vector2(size.x, 74)
		portrait_rect.custom_minimum_size = Vector2(size.x, 74)
		portrait_holder.add_child(portrait_rect)

	# 立绘
	var model_panel = PanelContainer.new()
	model_panel.custom_minimum_size = size
	var mp_style = StyleBoxFlat.new()
	mp_style.bg_color = Color(0.13, 0.086, 0.059, 0.7)
	mp_style.border_color = Color(0.463, 0.314, 0.169, 0.4)
	mp_style.set_border_width_all(1)
	mp_style.set_corner_radius_all(4)
	mp_style.content_margin_left = 6.0
	mp_style.content_margin_top = 6.0
	mp_style.content_margin_right = 6.0
	mp_style.content_margin_bottom = 6.0
	model_panel.add_theme_stylebox_override("panel", mp_style)
	parent.add_child(model_panel)

	var holder = Control.new()
	holder.custom_minimum_size = size
	holder.clip_contents = true
	model_panel.add_child(holder)
	var tex: Texture2D = _load_runtime_texture(model_path)
	if tex:
		var sprite = TextureRect.new()
		sprite.texture = tex
		sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sprite.size = size
		sprite.custom_minimum_size = size
		holder.add_child(sprite)
	else:
		var label = Label.new()
		label.text = "立绘预览"
		label.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4, 1))
		label.anchors_preset = Control.PRESET_CENTER
		holder.add_child(label)


static func _apply_appearance_entry(page: Control, entry_id: String, popup: Dictionary) -> void:
	var data: Dictionary = World.get_character_sprite_data(entry_id)
	if data.is_empty():
		return
	var npc: Dictionary = World.get_npc(page.get_meta("_npc_id"))
	if npc.is_empty():
		return
	npc["portrait"] = data.get("portrait", "")
	npc["model"] = data.get("model", "")
	npc["character_sprite_id"] = entry_id
	World.set_npc(page.get_meta("_npc_id"), npc)
	page.emit_signal("action_requested", &"notice", {"text": "已切换外观预设：%s" % entry_id})
	# 刷新选择器
	page._close_popup(popup)
	show_appearance_selector(page)


static func _save_custom_appearance_paths(page: Control, input_portrait: LineEdit, input_model: LineEdit, input_sprites: LineEdit, popup: Dictionary) -> void:
	var npc: Dictionary = World.get_npc(page.get_meta("_npc_id"))
	if npc.is_empty():
		return
	var portrait_path: String = input_portrait.text.strip_edges()
	var model_path: String = input_model.text.strip_edges()
	var sprite_base: String = input_sprites.text.strip_edges()
	npc["portrait"] = portrait_path
	npc["model"] = model_path
	if sprite_base != "":
		npc["custom_sprite_base"] = sprite_base
		var custom_sprites = {}
		for action in ["idle", "walk", "attack", "ride", "interact"]:
			var jpg_path: String = "%s_%s.jpg" % [sprite_base, action]
			var png_path: String = "%s_%s.png" % [sprite_base, action]
			if ResourceLoader.exists(jpg_path) or FileAccess.file_exists(ProjectSettings.globalize_path(jpg_path)):
				custom_sprites[action] = jpg_path
			elif ResourceLoader.exists(png_path) or FileAccess.file_exists(ProjectSettings.globalize_path(png_path)):
				custom_sprites[action] = png_path
		npc["custom_sprites"] = custom_sprites
		npc["character_sprite_id"] = ""
	else:
		if npc.has("custom_sprite_base"):
			npc.erase("custom_sprite_base")
		if npc.has("custom_sprites"):
			npc.erase("custom_sprites")
	World.set_npc(page.get_meta("_npc_id"), npc)
	page.emit_signal("action_requested", &"notice", {"text": "已保存自定义外观路径。"})
	page._close_popup(popup)
	show_appearance_selector(page)


static func _clear_sprite_binding(page: Control, popup: Dictionary) -> void:
	var npc: Dictionary = World.get_npc(page.get_meta("_npc_id"))
	if npc.is_empty():
		return
	npc["character_sprite_id"] = ""
	if npc.has("custom_sprite_base"):
		npc.erase("custom_sprite_base")
	if npc.has("custom_sprites"):
		npc.erase("custom_sprites")
	World.set_npc(page.get_meta("_npc_id"), npc)
	page.emit_signal("action_requested", &"notice", {"text": "已清除预设绑定，将使用NPC自身的portrait/model字段。"})
	page._close_popup(popup)
	show_appearance_selector(page)


static func show_diplomacy_panel(page: Control, npc_id: String) -> void:
	var npc: Dictionary = World.get_npc(npc_id)
	var family: Dictionary = World.get_family(String(npc.get("family_id", "")))
	var kingdom: Dictionary = World.get_kingdom(String(npc.get("kingdom_id", "")))

	var popup = page._create_popup("外交话术 - %s" % String(npc.get("name", "NPC")))
	var vbox: VBoxContainer = popup["vbox"]

	# NPC身份/家族/王国信息
	var info_text = "身份：%s\n家族：%s\n王国：%s" % [
		String(npc.get("role", "")),
		String(family.get("name", "无")),
		String(kingdom.get("name", "无")),
	]
	vbox.add_child(page._popup_label(info_text))

	# 分隔
	var sep = HSeparator.new()
	vbox.add_child(sep)

	vbox.add_child(page._popup_copper_label("选择策略："))

	# 5个策略按钮
	var strategies = [
		{"name": "欺骗", "desc": "通过谎言和伪装获取对方信任"},
		{"name": "恐吓", "desc": "以武力或势力威胁对方屈服"},
		{"name": "挑拨", "desc": "离间对方与盟友的关系"},
		{"name": "拉拢", "desc": "以利益或情感吸引对方归附"},
		{"name": "利诱", "desc": "以金钱或资源换取对方合作"},
	]

	var grid = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	vbox.add_child(grid)

	for strat in strategies:
		var btn = _make_button(page, strat["name"])
		btn.custom_minimum_size = Vector2(100, 50)
		btn.tooltip_text = String(strat["desc"])
		var strat_name: String = String(strat["name"])
		btn.pressed.connect(func():
			page._play_ui_sound("ui_click")
			page.emit_signal("action_requested", &"notice", {"text": "%s：外交话术功能后续由AI判定。" % strat_name})
		)
		grid.add_child(btn)

	# 返回按钮
	var back_btn = _make_button(page, "返回角色")
	back_btn.pressed.connect(func():
		page._play_ui_sound("ui_back")
		page._close_popup(popup)
	)
	vbox.add_child(back_btn)


static func _load_runtime_texture(path: String) -> Texture2D:
	if path == "":
		return null
	if ResourceLoader.exists(path):
		return load(path)
	return null


static func _make_button(page: Control, text: String) -> Button:
	var btn = Button.new()
	btn.text = text
	page._apply_btn_style(btn)
	return btn


static func _make_small_button(page: Control, text: String) -> Button:
	var btn = Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(0, 22)
	page._apply_btn_style(btn)
	return btn
