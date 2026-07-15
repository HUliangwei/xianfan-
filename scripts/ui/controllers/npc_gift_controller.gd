# 子控制器 — 从 npc_interaction_controller.gd 拆分
# 送礼 / 交互 / 事件 / 外交 / 管家 + 通用工具（23 个函数）
const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const ArtResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")


# ─── 送礼 ────────────────────────────────────────────────────────────────

static func _show_gift_dialog(ctx, npc_id):
	if not World.can_interact_with_npc(String(npc_id)):
		ctx._show_notice("必须在NPC附近才能送礼。")
		return
	var npc = World.get_npc(String(npc_id))
	ctx._show_modal("送礼：%s" % String(npc.get("name", npc_id)))
	ctx._set_modal_restore(ctx._show_npc_card.bind(npc_id))
	ctx._add_label("NPC喜好%s｜厌恶：%s\n喜欢的商品按默认价折算效果提升；厌恶的商品效果降低。商品进入NPC背包，金币进入NPC所属资金。" % [ctx._format_gift_tags(npc.get("gift_likes", [])), ctx._format_gift_tags(npc.get("gift_dislikes", []))])
	var money_row = HBoxContainer.new()
	money_row.add_theme_constant_override("separation", 6)
	ctx.modal_body.add_child(money_row)
	var money_input = SpinBox.new()
	money_input.min_value = 0
	money_input.max_value = max(1, World.get_market_player_total_money())
	money_input.step = 10
	money_input.value = 0
	money_input.custom_minimum_size = Vector2(120, 0)
	money_row.add_child(money_input)
	ctx._add_button(money_row, "赠金币", ctx._give_money_gift_to_npc.bind(String(npc_id), money_input))
	var inventory = World.state.inventory
	var has_any = false
	for item_id in inventory.keys():
		var amount = int(inventory[item_id])
		if amount <= 0:
			continue
		has_any = true
		var item = World.get_item(String(item_id))
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		ctx.modal_body.add_child(row)
		ctx._add_item_icon(row, item)
		var label = Label.new()
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var multiplier = ctx._gift_preview_multiplier(npc, item)
		label.text = "%s × %d｜默认价%d｜效果倍率 %.2f" % [String(item.get("name", item_id)), amount, World.get_item_base_price(String(item_id)), multiplier]
		row.add_child(label)
		var amount_input = SpinBox.new()
		amount_input.min_value = 1
		amount_input.max_value = amount
		amount_input.step = 1
		amount_input.value = 1
		amount_input.custom_minimum_size = Vector2(90, 0)
		row.add_child(amount_input)
		ctx._add_button(row, "赠送", ctx._give_gift_to_npc.bind(String(npc_id), String(item_id), amount_input))
	if not has_any:
		ctx._add_label("背包中没有可赠送的物品。")
	ctx._add_button(ctx.modal_body, "返回角色", ctx._show_npc_card.bind(npc_id))

static func _give_gift_to_npc(ctx, npc_id, item_id, amount_input):
	var result = World.give_item_to_npc(String(npc_id), String(item_id), int(amount_input.value))
	if not bool(result.get("ok", false)):
		ctx._show_notice(String(result.get("message", "赠送失败。")))
		return
	ctx._show_notice("已赠送%s，有效价%d，关系提升%d。" % [String(World.get_item(String(item_id)).get("name", item_id)), int(result.get("effective_value", 0)), int(result.get("relation_gain", 0))])
	ctx._show_gift_dialog(String(npc_id))

static func _give_money_gift_to_npc(ctx, npc_id, money_input):
	var result = World.give_money_to_npc(String(npc_id), int(money_input.value))
	if not bool(result.get("ok", false)):
		ctx._show_notice(String(result.get("message", "赠送失败。")))
		return
	ctx._show_notice("已赠送金%d，关系提升%d。" % [int(result.get("value", 0)), int(result.get("relation_gain", 0))])
	ctx._show_gift_dialog(String(npc_id))

static func _format_gift_tags(ctx, tags):
	return FormatUtils.format_gift_tags(tags)

static func _gift_preview_multiplier(ctx, npc, item):
	var item_id = String(item.get("id", ""))
	var item_type = String(item.get("type", ""))
	var likes = npc.get("gift_likes", [])
	var dislikes = npc.get("gift_dislikes", [])
	if likes.has(item_id) or likes.has(item_type):
		return 1.6
	if dislikes.has(item_id) or dislikes.has(item_type):
		return 0.45
	return 1.0


# ─── 事件网格 ───────────────────────────────────────────────────────────

static func _add_npc_standard_event_grid(ctx, parent, npc_id):
	var title = Label.new()
	title.text = "标准事件"
	parent.add_child(title)
	var grid = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	parent.add_child(grid)
	for action in ["招揽", "过户", "求娶", "刺杀", "和好", "切磋仙法"]:
		var button = Button.new()
		button.text = action
		button.custom_minimum_size = Vector2(96, 58)
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		if action == "切磋仙法" and ctx._is_player_mortal():
			button.disabled = true
			button.tooltip_text = "玩家仍是凡人，仙法相关互动不可用。"
		else:
			button.pressed.connect(ctx._play_ui_sound.bind(action))
			button.pressed.connect(ctx._show_concept_detail.bind(action, ctx._concept_text(action), ctx._show_npc_card.bind(npc_id)))
		grid.add_child(button)

static func _npc_action(ctx, npc_id, action_name):
	var npc = World.get_npc(npc_id)
	if action_name == "交谈":
		World.change_npc_relation(npc_id, 1)
		ctx._show_notice("%s与你交谈，关系略有提升。" % String(npc.get("name", "对方")))
	elif action_name == "和好":
		World.change_npc_relation(npc_id, 12)
		ctx._show_notice("你主动向%s和好，关系提升。" % String(npc.get("name", "对方")))
	elif action_name == "刺杀":
		World.change_npc_relation(npc_id, -35)
		ctx._show_notice("你对%s发动刺杀事件。正式战斗/暗杀判定稍后接入。" % String(npc.get("name", "对方")))
	elif action_name == "未知":
		if not World.can_interact_with_npc(String(npc_id)):
			ctx._show_notice("必须在NPC附近才能掠夺。")
			return
		World.change_npc_relation(npc_id, -18)
		ctx._show_notice("你劫掠%s，关系下降。正式掉落与反击判定稍后接入。" % String(npc.get("name", "对方")))
	elif action_name == "求娶":
		World.propose_marriage(npc_id)
		ctx._show_npc_card(npc_id)
	elif action_name == "休息":
		ctx._show_notice("你提出将%s过户到你的家族。正式判定稍后接入。" % String(npc.get("name", "对方")))
	else:
		ctx._show_notice("你对%s选择%s。正式判定稍后接入。" % [String(npc.get("name", "对方")), action_name])

static func _is_player_mortal(ctx):
	return String(World.state.player_cultivation_stage) == "休息"


# ─── 外交 / 管家 ─────────────────────────────────────────────────────────

static func _show_npc_diplomacy_panel(ctx, npc_id):
	var npc = World.get_npc(npc_id)
	ctx._show_modal("外交话术：%s" % String(npc.get("name", npc_id)))
	ctx._set_modal_restore(ctx._show_npc_diplomacy_panel.bind(npc_id))
	ctx._add_label("外交AI判断基准：NPC信息、所属王国信息、NPC当前事件信息。玩家可以利用信息进行欺骗、挑拨、恐吓、利诱或合纵连横。")
	ctx._add_label("职务%s｜家族：%s｜王国：%s\n可发：联姻、断盟、世仇、释怨、拉拢转国、贸易协定、运输、位阶战游说、停战游说、运输建设、走私牵线、资产转让谈判。" % [String(npc.get("role", "")), String(World.get_family(String(npc.get("family_id", ""))).get("name", npc.get("family_id", ""))), String(World.get_kingdom(String(npc.get("kingdom_id", ""))).get("name", npc.get("kingdom_id", "")))])
	for tactic in ["欺骗", "恐吓", "挑拨", "拉拢", "利诱"]:
		ctx._add_button(ctx.modal_body, tactic, ctx._diplomacy_ai_prototype_action.bind(npc_id, tactic))
	ctx._add_button(ctx.modal_body, "返回角色", ctx._show_npc_card.bind(npc_id))

static func _diplomacy_ai_prototype_action(ctx, npc_id, tactic):
	var npc = World.get_npc(npc_id)
	ctx._show_notice("外交AI原型：你%s使用%s。正式接入后将获取NPC信息并判定成败。" % [String(npc.get("name", npc_id)), String(tactic)])
	ctx._show_npc_diplomacy_panel(npc_id)

static func _show_butler_industry_ai_panel(ctx, npc_id):
	var npc = World.get_npc(npc_id)
	ctx._show_modal("管家AI｜产业蓝图")
	ctx._set_modal_restore(ctx._show_butler_industry_ai_panel.bind(npc_id))
	ctx._add_label("管家AI提示词：\n%s" % World.get_butler_industry_ai_prompt())

	var input = TextEdit.new()
	input.custom_minimum_size = Vector2(0, 120)
	input.placeholder_text = "描述你想要的产业、器械、原材料探索。例如：用铁和木材做复合弓；探索适合造纸的树，改进现有产业线降低成本。"
	ctx.modal_body.add_child(input)
	ctx._add_button(ctx.modal_body, "创建产业/蓝图", ctx._create_butler_blueprint_from_input.bind(input))
	ctx._add_button(ctx.modal_body, "探索原材料", ctx._discover_raw_material_from_input.bind(input))
	ctx._add_button(ctx.modal_body, "返回角色", ctx._show_npc_card.bind(npc_id))

static func _create_butler_blueprint_from_input(ctx, input):
	World.create_butler_industry_blueprint(input.text)
	ctx._open_shell_page(&"industry")

static func _discover_raw_material_from_input(ctx, input):
	World.discover_raw_material_by_butler(input.text)
	ctx._show_market_intel()

static func _invite_npc_to_team(ctx, npc_id):
	World.invite_npc_to_team(npc_id)
	ctx._open_shell_page(&"military_transfer")


# ─── 通用工具 ────────────────────────────────────────────────────────────

static func _format_inventory_with_descriptions(ctx, inventory):
	return FormatUtils.format_inventory_with_descriptions(inventory)

static func _set_button_enabled(ctx, button, enabled, tooltip_text = ""):
	UiHelpers.set_button_enabled(button, enabled, tooltip_text)

static func _npc_location_summary(ctx, npc):
	return FormatUtils.npc_location_summary(npc)

static func _locate_npc_from_card(ctx, npc_id):
	var npc = World.get_npc(String(npc_id))
	if npc.is_empty():
		return
	ctx._hide_modal()
	if String(npc.get("current_scene", "")) == "map":
		ctx.mode = "map"
		World.follow_map_position(ctx._raw_map_vector(World.get_npc_map_position(String(npc_id))))
		ctx._focus_map_on_world_position(World.get_npc_map_position(String(npc_id)))
		ctx._refresh_all()
		ctx._show_notice("已切回大地图视野，并聚焦%s当前位置。" % String(npc.get("name", npc_id)))
		return
	var location_id = String(npc.get("location_id", ""))
	ctx.mode = "map"
	World.set_paused(true)
	if location_id != "":
		var location = World.get_location(location_id)
		ctx._focus_map_on_world_position(location.get("position", World.get_player_map_position()))
	ctx._refresh_all()
	ctx._show_notice("已切回大地图视野，并聚焦%s在地点：%s。" % [String(npc.get("name", npc_id)), ctx._npc_location_summary(npc)])

static func _add_equipment_links(ctx, parent, equipment):
	var panel = PanelContainer.new()
	parent.add_child(panel)
	var box = VBoxContainer.new()
	ctx._margin(panel, 6).add_child(box)
	var title = Label.new()
	title.text = "装备查看"
	box.add_child(title)
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	for slot in ["weapon", "armor", "mount", "accessory"]:
		var item_id = String(equipment.get(slot, ""))
		var text = ctx._equipment_slot_name(slot)
		if item_id != "":
			text += "、" + ctx._item_name(item_id)
			ctx._add_button(row, text, ctx._show_item_detail.bind(item_id))
		else:
			ctx._add_button(row, text, ctx._show_concept_detail.bind("装备", "装备分为武器、防具、坐骑、饰品。装备可以提供六维属性或特殊事件修正，后续会接入打造、掉落、持久和专属词条。"))

static func _manual_invite_npc(ctx, npc_id):
	if not World.can_interact_with_npc(String(npc_id)):
		ctx._show_notice("必须在NPC附近才能邀请同行。")
		return
	ctx._invite_npc_to_team(String(npc_id))

static func _get_npc_model_2d_path(ctx, npc):
	# 优先通过character_sprite_id查找匹配立绘模型
	var sprite_id = String(npc.get("character_sprite_id", ""))
	if sprite_id != "":
		var model = World.get_character_model_path(sprite_id)
		if model != "" and ResourceLoader.exists(model):
			return model
	# 检查自定义精灵（支持外部立绘）
	var custom_sprites = npc.get("custom_sprites", {})
	if custom_sprites is Dictionary:
		var idle_sprite = String(custom_sprites.get("idle", ""))
		if idle_sprite != "" and (ResourceLoader.exists(idle_sprite) or FileAccess.file_exists(ProjectSettings.globalize_path(idle_sprite))):
			return idle_sprite
	# 其他直接用npc.model_2d
	var configured = String(npc.get("model_2d", ""))
	if configured != "" and (ResourceLoader.exists(configured) or FileAccess.file_exists(ProjectSettings.globalize_path(configured))):
		return configured
	# 其他用npc.model（立绘路径）
	var model_path = String(npc.get("model", ""))
	if model_path != "" and ResourceLoader.exists(model_path):
		return model_path
	# 按角色类型回到特殊立绘
	var role = String(npc.get("role", ""))
	if role.contains("专属") or role.contains("效忠") or role.contains("标准"):
		return "res://assets/models2d/characters/extracted/taoist-qingpao/prop.png"
	# 按性别回到通用立绘
	if String(npc.get("gender", "")) == "男":
		return "res://assets/models2d/characters/extracted/generic-female/prop.png"
	return "res://assets/models2d/characters/extracted/generic-male/prop.png"

static func _get_npc_portrait_path(ctx, npc):
	var sprite_id = String(npc.get("character_sprite_id", ""))
	if sprite_id != "":
		var portrait = World.get_character_portrait_path(sprite_id)
		if portrait != "" and ResourceLoader.exists(portrait):
			return portrait
	var configured = String(npc.get("portrait", ""))
	if configured != "" and ResourceLoader.exists(configured):
		return configured
	var gender = String(npc.get("gender", ""))
	if gender == "男":
		return "res://assets/models2d/characters/extracted/generic-female/prop.png"
	return "res://assets/models2d/characters/extracted/generic-male/prop.png"

static func _load_runtime_texture(ctx, path):
	var res_path = String(path)
	if res_path == "":
		return null
	if ResourceLoader.exists(res_path):
		return load(res_path)
	var image_path = ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(image_path):
		return null
	var image = Image.new()
	if image.load(image_path) != OK:
		return null
	return ImageTexture.create_from_image(image)
