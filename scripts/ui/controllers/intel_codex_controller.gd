# 子控制器 — 从 intel_controller.gd 拆分
# 图鉴/百科：概念百科 / 商品产业百科 / NPC百科 / 装备宠物仙法图鉴

const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const ArtResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")


static func _show_concept_codex(ctx):
	ctx._clear_children(ctx.modal_body)
	ctx.modal_title.text = "情报｜概念百科"
	ctx._set_modal_restore(ctx._show_concept_codex)
	var tabs = HBoxContainer.new()
	ctx.modal_body.add_child(tabs)
	ctx._add_intel_tabs(tabs)
	var intel_content = VBoxContainer.new()
	intel_content.name = "intel_content"
	ctx.modal_body.add_child(intel_content)
	ctx._add_label_to(intel_content, "概念百科整合商品、产业和标准事件说明。商品情报与市场详情共用同一商品界面。关闭或返回会回到概念百科。")
	var category_tabs = HBoxContainer.new()
	category_tabs.add_theme_constant_override("separation", 6)
	intel_content.add_child(category_tabs)
	ctx._add_button(category_tabs, "NPC互动", ctx._show_concept_codex_category.bind("npc_interaction"))
	ctx._add_button(category_tabs, "家族王国概念", ctx._show_concept_codex_category.bind("family_kingdom"))
	ctx._add_button(category_tabs, "市场商品", ctx._show_concept_codex_category.bind("market_goods"))
	ctx._add_button(category_tabs, "休息", ctx._show_concept_codex_category.bind("other"))
	ctx._show_concept_codex_category("npc_interaction")

static func _show_concept_codex_category(ctx, category):
	# 找到 intel_content 容器，只清除分类标签之后的内容
	var intel_content = ctx.modal_body.get_node_or_null("intel_content")
	if intel_content == null:
		return
	# intel_content 子节点：[0]=说明label, [1]=category_tabs, [2+]=内容
	var children = intel_content.get_children()
	for i in range(2, children.size()):
		intel_content.remove_child(children[i])
		children[i].queue_free()
	# 添加搜索
	var search_input = LineEdit.new()
	search_input.placeholder_text = "士兵气..."
	search_input.custom_minimum_size = Vector2(200, 0)
	intel_content.add_child(search_input)
	var list_container = VBoxContainer.new()
	list_container.add_theme_constant_override("separation", 4)
	intel_content.add_child(list_container)
	search_input.text_changed.connect(ctx._filter_list.bind(list_container, search_input))
	# 概念定义
	var npc_interaction_keywords = ["招揽", "过户", "求娶", "刺杀", "和好", "武斗", "智斗", "未知"]
	var family_kingdom_keywords = ["产业", "装备"]
	var market_goods_keywords = ["商品"]
	var all_categorized = [].duplicate()
	for arr in [npc_interaction_keywords, family_kingdom_keywords, market_goods_keywords]:
		all_categorized.append_array(arr)
	var other_keywords = ["灵根", "切磋仙法"]
	var filtered_names = []
	match String(category):
		"npc_interaction":
			filtered_names = npc_interaction_keywords.duplicate()
		"family_kingdom":
			filtered_names = family_kingdom_keywords.duplicate()
		"market_goods":
			filtered_names = market_goods_keywords.duplicate()
		"other":
			filtered_names = other_keywords.duplicate()
	var grid = GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	list_container.add_child(grid)
	for name in filtered_names:
		if name == "商品":
			var button = ctx._add_button(grid, name, ctx._show_concept_items)
			button.name = name
		elif name == "产业":
			var button = ctx._add_button(grid, name, ctx._show_concept_industries)
			button.name = name
		else:
			var button = ctx._add_button(grid, name, ctx._show_concept_detail.bind(name, ctx._concept_text(name), ctx._show_concept_codex))
			button.name = name
			if name == "切磋仙法" and ctx._is_player_mortal():
				button.disabled = true
				button.tooltip_text = "玩家仍是凡人，仙法概念暂不可展开。"

static func _show_concept_items(ctx):
	ctx._clear_children(ctx.modal_body)
	ctx.modal_title.text = "概念百科｜商品"
	ctx._set_modal_restore(ctx._show_concept_items)
	var tabs = HBoxContainer.new()
	ctx.modal_body.add_child(tabs)
	ctx._add_intel_tabs(tabs)
	ctx._add_label("商品包含基础资源、原料、加工品、装备和特殊物品。商品默认价由基础设定或原料合计得出，市场价会受库存、需求、政策和管制影响。")
	for item_id in World.state.items.keys():
		var item = World.get_item(String(item_id))
		if String(item.get("type", "")) == "pet":
			continue
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		ctx.modal_body.add_child(row)
		ctx._add_item_icon(row, item)
		var label = Label.new()
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.text = "%s｜类%s｜默认价%d｜原%s" % [String(item.get("name", item_id)), String(item.get("type", "")), World.get_item_base_price(String(item_id)), ctx._format_goods_dict(item.get("ingredients", {}))]
		row.add_child(label)
		ctx._add_button(row, "查看商品", ctx._show_concept_item_detail.bind(String(item_id)))
	ctx._add_button(ctx.modal_body, "返回概念百科", ctx._show_concept_codex)

static func _show_concept_item_detail(ctx, item_id):
	ctx._show_item_detail(String(item_id))
	ctx._set_modal_restore(ctx._show_concept_items)
	ctx._add_button(ctx.modal_body, "返回概念百科", ctx._show_concept_items)

static func _show_concept_industries(ctx):
	ctx._clear_children(ctx.modal_body)
	ctx.modal_title.text = "概念百科｜产业"
	ctx._set_modal_restore(ctx._show_concept_industries)
	var tabs = HBoxContainer.new()
	ctx.modal_body.add_child(tabs)
	ctx._add_intel_tabs(tabs)
	ctx._add_label("产业概念：产业线价格代表建立或扩张该产业的基础成本；原料按当地市场价消耗，产出按当地市场价出售。默认价格用于无市场上下文时估算成本与利润。")
	for industry_id in World.state.local_industries.keys():
		var industry = World.state.local_industries[industry_id]
		var input_goods = industry.get("input_goods", {})
		var output_goods = industry.get("output_goods", {})
		var input_default = ctx._goods_default_price_sum(input_goods)
		var output_default = ctx._goods_default_price_sum(output_goods)
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		ctx.modal_body.add_child(row)
		var label = Label.new()
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.text = "%s｜产业线价格%d｜原%s（默认价%d）｜产出%s（默认价%d）" % [String(industry.get("name", industry_id)), int(industry.get("line_price", 100)), ctx._format_goods_dict(input_goods), input_default, ctx._format_goods_dict(output_goods), output_default]
		row.add_child(label)
		ctx._add_button(row, "查看产业", func(): ctx._open_shell_page(&"industry", {"industry_id": String(industry_id)}))
	ctx._add_button(ctx.modal_body, "返回概念百科", ctx._show_concept_codex)

static func _goods_default_price_sum(ctx, goods):
	return FormatUtils.goods_default_price_sum(goods)

static func _show_npc_codex(ctx):
	ctx._clear_children(ctx.modal_body)
	ctx.modal_title.text = "情报｜NPC百科"
	ctx._set_modal_restore(ctx._show_npc_codex)
	var tabs = HBoxContainer.new()
	ctx.modal_body.add_child(tabs)
	ctx._add_intel_tabs(tabs)
	ctx._add_label("列出所有已见NPC的基本信息。点击情报可查看NPC完整详情页。")
	var search_input = LineEdit.new()
	search_input.placeholder_text = "可用NPC..."
	search_input.custom_minimum_size = Vector2(200, 0)
	ctx.modal_body.add_child(search_input)
	var list_container = VBoxContainer.new()
	list_container.add_theme_constant_override("separation", 4)
	ctx.modal_body.add_child(list_container)
	search_input.text_changed.connect(ctx._filter_list.bind(list_container, search_input))
	var npc_ids = []
	for npc_id in World.state.npcs.keys():
		npc_ids.append(String(npc_id))
	npc_ids.sort()
	for npc_id in npc_ids:
		var npc = World.get_npc(String(npc_id))
		if npc.is_empty():
			continue
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		row.name = String(npc.get("name", npc_id))
		list_container.add_child(row)
		var label = Label.new()
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.text = "%s｜身份：%s｜位阶%s｜关系：%d" % [
		String(npc.get("name", npc_id)),
		String(npc.get("role", "未知")),
			ctx._npc_location_summary(npc),
			int(npc.get("relation_to_player", 0))
		]
		row.add_child(label)
		ctx._add_button(row, "休息", func():
			ctx._open_shell_page(&"character", {"npc_id": String(npc_id), "tab": 1})
		)

static func _show_equipment_codex(ctx):
	ctx._clear_children(ctx.modal_body)
	ctx.modal_title.text = "情报｜武器防具图鉴"
	ctx._set_modal_restore(ctx._show_equipment_codex)
	var tabs = HBoxContainer.new()
	ctx.modal_body.add_child(tabs)
	ctx._add_intel_tabs(tabs)
	var search_input = LineEdit.new()
	search_input.placeholder_text = "搜索装备..."
	search_input.custom_minimum_size = Vector2(200, 0)
	ctx.modal_body.add_child(search_input)
	var list_container = VBoxContainer.new()
	list_container.add_theme_constant_override("separation", 4)
	ctx.modal_body.add_child(list_container)
	search_input.text_changed.connect(ctx._filter_list.bind(list_container, search_input))
	var hidden_count = 0
	for item_id in World.state.items.keys():
		var item = World.get_item(String(item_id))
		var item_type = String(item.get("type", ""))
		if item_type != "weapon" and item_type != "armor":
			continue
		if not World.is_item_discovered(String(item_id)):
			hidden_count += 1
			continue
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		row.name = String(item.get("name", item_id))
		list_container.add_child(row)
		ctx._add_item_icon(row, item)
		var label = Label.new()
		label.text = "%s｜类%s｜默认价%d｜重%.1f｜属%s" % [String(item.get("name", item_id)), item_type, int(item.get("base_price", 0)), float(item.get("weight", 0.0)), ctx._format_stats_dict(item.get("stats", {}))]
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(label)
		ctx._add_button(row, "休息", ctx._show_item_detail.bind(String(item_id)))
	if hidden_count > 0:
		ctx._add_label("已发现武器防具条%d。可通过获得、购买或开发/调试器解锁。" % hidden_count)
	ctx._add_button(ctx.modal_body, "关闭", ctx._hide_modal)

static func _show_pet_codex(ctx):
	ctx._show_codex_category("pet", "宠物图鉴")

static func _show_spell_codex(ctx):
	ctx._show_codex_category("spell", "仙法图鉴")

static func _show_codex_category(ctx, category, title):
	ctx._clear_children(ctx.modal_body)
	ctx.modal_title.text = "情报｜%s" % String(title)
	ctx._set_modal_restore(ctx._show_codex_category.bind(category, title))
	var tabs = HBoxContainer.new()
	ctx.modal_body.add_child(tabs)
	ctx._add_intel_tabs(tabs)
	var search_input = LineEdit.new()
	search_input.placeholder_text = "搜索..."
	search_input.custom_minimum_size = Vector2(200, 0)
	ctx.modal_body.add_child(search_input)
	var list_container = VBoxContainer.new()
	list_container.add_theme_constant_override("separation", 4)
	ctx.modal_body.add_child(list_container)
	search_input.text_changed.connect(ctx._filter_list.bind(list_container, search_input))
	var hidden_count = 0
	var visible_count = 0
	for entry in World.get_codex_entries(String(category)):
		var entry_id = String(entry.get("id", ""))
		if not World.is_codex_discovered(entry_id):
			hidden_count += 1
			continue
		visible_count += 1
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.name = String(entry.get("name", entry_id))
		list_container.add_child(row)
		ctx._add_item_icon(row, entry)
		var label = Label.new()
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var rideable_text = ""
		if String(category) == "pet":
			rideable_text = "坐骑：%s\n" % ("可" if bool(entry.get("is_rideable", false)) else "否")
		label.text = "%s｜品级%s｜来%s\n%s%s\n效果%s" % [String(entry.get("name", entry_id)), String(entry.get("rank", "未知")), String(entry.get("source", "未知")), rideable_text, String(entry.get("description", "")), ctx._format_stats_dict(entry.get("effects", {}))]
		row.add_child(label)
	if visible_count == 0:
		ctx._add_label("尚未发现相关图鉴。可通过探索、交易、任务或开发/调试器解锁。")
	if hidden_count > 0:
		ctx._add_label("已发现条目%d" % hidden_count)
	ctx._add_button(ctx.modal_body, "关闭", ctx._hide_modal)
