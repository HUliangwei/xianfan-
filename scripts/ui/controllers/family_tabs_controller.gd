# 子控制器 — 从 family_controller.gd 拆分
# family_tabs_controller.gd — 标签页路由和族谱图
const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const ArtResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")

const FamilyBusinessController = preload("res://scripts/ui/controllers/family_business_controller.gd")


static func show_family_info(screen, family_id):
	if family_id == "":
		screen._show_notice("该角色无家族。")
		return
	var family = World.get_family(family_id)
	screen._show_modal("家族信息｜%s" % String(family.get("name", family_id)))
	screen._set_modal_restore(screen._show_family_info.bind(family_id))
	fill_family_tab(screen, family_id, "成员")


static func fill_family_tab(screen, family_id, tab):
	var family = World.get_family(family_id)
	screen._clear_children(screen.modal_body)
	screen.modal_title.text = "家族信息｜%s｜%s" % [String(family.get("name", family_id)), tab]
	screen._set_modal_restore(screen._fill_family_tab.bind(family_id, tab))
	var tabs = HBoxContainer.new()
	screen.modal_body.add_child(tabs)
	screen._add_button(tabs, "信息", screen._fill_family_tab.bind(family_id, "信息"))
	screen._add_button(tabs, "全部家族", screen._show_all_families_tab.bind(family_id))
	screen._add_button(tabs, "仓库", screen._fill_family_tab.bind(family_id, "仓库"))
	screen._add_button(tabs, "产业", screen._fill_family_tab.bind(family_id, "产业"))
	screen._add_button(tabs, "住宅", screen._fill_family_tab.bind(family_id, "住宅"))
	screen._add_button(tabs, "成员", screen._fill_family_tab.bind(family_id, "成员"))
	screen._add_button(tabs, "私商", screen._fill_family_tab.bind(family_id, "私商"))
	screen._add_button(tabs, "族规", screen._fill_family_tab.bind(family_id, "族规"))
	screen._add_button(tabs, "外交", screen._fill_family_tab.bind(family_id, "外交"))
	if tab == "成员":
		add_family_genealogy_tab(screen, family_id, family)
	elif tab == "住宅":
		var text = "家族住宅所在地：%s" % FormatUtils.format_location_ids(family.get("residences", []))
		if family_id == World.state.player_family_id:
			text += "\n玩家住宅地点及所属人："
			for loc_id in World.state.player_homes.keys():
				var loc = World.get_location(String(loc_id))
				var home = World.state.player_homes[loc_id]
				text += "\n- %s｜所属：%s" % [String(loc.get("name", loc_id)), String(home.get("owner", ""))]
		screen._add_label(text)
		FamilyBusinessController.add_residence_npcs(screen, family)
	elif tab == "外交":
		FamilyBusinessController.add_family_diplomacy_tab(screen, family_id)
	elif tab == "私商":
		screen._add_label("家族商队与家族金库绑定。商队买卖路线按本月预计最大利润选择，路线收益和亏损会影响家族经营。")
		screen._add_caravan_table({"family_id": String(family_id), "treasury_scope": "family"})
	elif tab == "仓库":
		FamilyBusinessController.add_family_warehouse_tab(screen, family)
	elif tab == "产业":
		FamilyBusinessController.add_family_industry_tab(screen, family_id, family)
	elif tab == "族规":
		FamilyBusinessController.add_family_rule_tab(screen, family_id, family)
	else:
		var kingdom = World.get_kingdom(String(family.get("kingdom_id", "")))
		var res = family.get("resources", {})
		screen._add_label("门第：%s\n隶属王国：%s\n家族资金：金币 %d｜粮食 %d｜声望 %d\n拥有地点：%s\n经营方向：%s\n关系：%s\n\n%s" % [String(family.get("social_rank", family.get("title", ""))), String(kingdom.get("name", family.get("kingdom_id", ""))), int(res.get("money", 0)), int(res.get("food", 0)), int(res.get("reputation", 0)), FormatUtils.format_family_owned_locations(family_id), String(family.get("strategy", "未记录")), FormatUtils.format_relation_dict(family.get("relations", {})), String(family.get("description", ""))])
	screen._add_button(screen.modal_body, "关闭", screen._hide_modal)


static func show_all_families_tab(screen, current_family_id = ""):
	screen._clear_children(screen.modal_body)
	screen.modal_title.text = "家族信息｜全部家族"
	screen._set_modal_restore(screen._show_all_families_tab.bind(current_family_id))
	var tabs = HBoxContainer.new()
	screen.modal_body.add_child(tabs)
	screen._add_button(tabs, "信息", screen._fill_family_tab.bind(current_family_id, "信息"))
	screen._add_button(tabs, "全部家族", screen._show_all_families_tab.bind(current_family_id))
	screen._add_button(tabs, "仓库", screen._fill_family_tab.bind(current_family_id, "仓库"))
	screen._add_button(tabs, "产业", screen._fill_family_tab.bind(current_family_id, "产业"))
	screen._add_button(tabs, "住宅", screen._fill_family_tab.bind(current_family_id, "住宅"))
	screen._add_button(tabs, "成员", screen._fill_family_tab.bind(current_family_id, "成员"))
	screen._add_button(tabs, "私商", screen._fill_family_tab.bind(current_family_id, "私商"))
	screen._add_button(tabs, "族规", screen._fill_family_tab.bind(current_family_id, "族规"))
	screen._add_button(tabs, "外交", screen._fill_family_tab.bind(current_family_id, "外交"))
	for family_id in World.state.families.keys():
		var family = World.get_family(String(family_id))
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		screen.modal_body.add_child(row)
		var kingdom = World.get_kingdom(String(family.get("kingdom_id", "")))
		var label = Label.new()
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.text = "%s｜%s｜王国：%s｜成员%d" % [String(family.get("name", family_id)), String(family.get("title", "")), String(kingdom.get("name", family.get("kingdom_id", ""))), family.get("members", []).size()]
		row.add_child(label)
		screen._add_button(row, "打开", screen._show_family_info.bind(String(family_id)))
	screen._add_button(screen.modal_body, "关闭", screen._hide_modal)


static func add_family_genealogy_tab(screen, family_id, family):
	screen._add_label("族谱｜继承人：%s\n成员以关系图显示；每个方块包含头像、姓名、性别、年龄/寿命、灵根。当前主角默认有妻子，子女会连接到父母关系。" % FormatUtils.npc_display_name(String(family.get("heir_npc_id", ""))))
	add_genealogy_graph(screen, family_id, family)
	if String(family_id) == String(World.state.player_family_id):
		var heir_row = HBoxContainer.new()
		heir_row.add_theme_constant_override("separation", 8)
		screen.modal_body.add_child(heir_row)
		var heir_label = Label.new()
		heir_label.text = "指定继承人（仅男性）："
		heir_row.add_child(heir_label)
		var heir_select = OptionButton.new()
		var ids = []
		for member_id in family.get("members", []):
			var npc = World.get_npc(String(member_id))
			if String(npc.get("gender", "")) == "男" and not bool(npc.get("dead", false)):
				heir_select.add_item(String(npc.get("name", member_id)))
				ids.append(String(member_id))
				if String(member_id) == String(family.get("heir_npc_id", "")):
					heir_select.select(ids.size() - 1)
		heir_select.set_meta("npc_ids", ids)
		heir_row.add_child(heir_select)
		screen._add_button(heir_row, "保存继承人", screen._save_heir_from_select.bind(String(family_id), heir_select))
	screen._add_label("婚姻/生育：与异性NPC关系足够后可求婚；夫妻同队时每日有概率怀孕，后代寿命、能力和灵根继承父母。")


static func add_genealogy_graph(screen, family_id, family):
	var members = family.get("members", [])
	var depth_map = {}
	for member_id in members:
		genealogy_depth(String(member_id), family, depth_map)
	var rows = {}
	for member_id in members:
		var depth = int(depth_map.get(String(member_id), 0))
		var row_members = rows.get(depth, [])
		row_members.append(String(member_id))
		rows[depth] = row_members
	var graph = Control.new()
	graph.custom_minimum_size = Vector2(820, max(260, rows.keys().size() * 150 + 40))
	screen.modal_body.add_child(graph)
	var centers = {}
	var card_size = Vector2(178, 138)
	var sorted_depths = rows.keys()
	sorted_depths.sort()
	for depth in sorted_depths:
		var row_members = rows[depth]
		for i in range(row_members.size()):
			var member_id = String(row_members[i])
			var npc = World.get_npc(member_id)
			var pos = Vector2(28 + i * 215, 28 + int(depth) * 172)
			var panel = PanelContainer.new()
			panel.position = pos
			panel.custom_minimum_size = card_size
			graph.add_child(panel)
			centers[member_id] = pos + card_size * 0.5
			var box = VBoxContainer.new()
			box.add_theme_constant_override("separation", 2)
			panel.add_child(box)
			var head = HBoxContainer.new()
			head.add_theme_constant_override("separation", 6)
			box.add_child(head)
			add_npc_portrait_small(screen, head, npc)
			var text = Label.new()
			text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var spouse_text = ""
			if String(npc.get("spouse_id", "")) != "":
				spouse_text = "\n配偶：%s" % FormatUtils.npc_display_name(String(npc.get("spouse_id", "")))
			text.text = "%s\n%s｜%d/%d\n灵根：%s%s" % [String(npc.get("name", member_id)), String(npc.get("gender", "")), int(npc.get("age", 0)), int(npc.get("lifespan", 0)), String(npc.get("spiritual_root", "无灵根")), spouse_text]
			head.add_child(text)
			screen._add_button(box, "查看", screen._open_shell_page.bind(&"character", {"npc_id": member_id, "tab": 0}))
	for member_id in members:
		var child_center = centers.get(String(member_id), Vector2.ZERO)
		var npc = World.get_npc(String(member_id))
		for parent_id in npc.get("parents", []):
			if centers.has(String(parent_id)):
				add_genealogy_parent_line(graph, centers[String(parent_id)], child_center)
		var spouse_id = String(npc.get("spouse_id", ""))
		if spouse_id != "" and centers.has(spouse_id) and centers.has(String(member_id)) and String(member_id) < spouse_id:
			add_genealogy_spouse_line(graph, centers[String(member_id)], centers[spouse_id])


static func genealogy_depth(npc_id, family, depth_map):
	if depth_map.has(String(npc_id)):
		return int(depth_map[String(npc_id)])
	var npc = World.get_npc(String(npc_id))
	var depth = 0
	for parent_id in npc.get("parents", []):
		if family.get("members", []).has(String(parent_id)):
			depth = max(depth, genealogy_depth(String(parent_id), family, depth_map) + 1)
	depth_map[String(npc_id)] = depth
	return depth


static func add_genealogy_parent_line(graph, parent_center, child_center):
	var line = Line2D.new()
	line.width = 2.0
	line.default_color = Color(0.75, 0.5, 0.22, 0.8)
	var mid_y = (parent_center.y + child_center.y) * 0.5
	line.points = PackedVector2Array([parent_center + Vector2(0, 56), Vector2(parent_center.x, mid_y), Vector2(child_center.x, mid_y), child_center - Vector2(0, 56)])
	graph.add_child(line)
	graph.move_child(line, 0)


static func add_genealogy_spouse_line(graph, a, b):
	var line = Line2D.new()
	line.width = 2.0
	line.default_color = Color(0.9, 0.34, 0.34, 0.85)
	line.points = PackedVector2Array([a, b])
	graph.add_child(line)
	graph.move_child(line, 0)


static func add_genealogy_tree_item(screen, tree, parent_item, npc_id, family_id):
	var npc = World.get_npc(String(npc_id))
	if npc.is_empty():
		return
	var item = tree.create_item(parent_item)
	var name = String(npc.get("name", npc_id))
	if String(World.get_family(String(family_id)).get("heir_npc_id", "")) == String(npc_id):
		name += "（继承人）"
	if bool(npc.get("dead", false)):
		name += "（已故）"
	item.set_text(0, name)
	item.set_text(1, "%s｜%s" % [String(npc.get("gender", "")), String(npc.get("role", ""))])
	item.set_text(2, "%d/%d" % [int(npc.get("age", 0)), int(npc.get("lifespan", 0))])
	item.set_text(3, String(npc.get("spiritual_root", "无灵根")))
	item.set_text(4, FormatUtils.npc_display_name(String(npc.get("spouse_id", ""))))
	for child_id in npc.get("children", []):
		add_genealogy_tree_item(screen, tree, item, String(child_id), family_id)


static func add_genealogy_node(screen, npc_id, depth, family_id):
	var npc = World.get_npc(String(npc_id))
	if npc.is_empty():
		return
	var row = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	screen.modal_body.add_child(row)
	var indent = Label.new()
	var indent_text = ""
	for i in range(max(0, int(depth))):
		indent_text += "\u3000"
	indent.text = indent_text
	row.add_child(indent)
	add_npc_portrait_small(screen, row, npc)
	var label = Label.new()
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var heir_mark = ""
	if String(World.get_family(String(family_id)).get("heir_npc_id", "")) == String(npc_id):
		heir_mark = "｜继承人"
	var dead_mark = ""
	if bool(npc.get("dead", false)):
		dead_mark = "｜已故"
	label.text = "%s%s｜%s｜%s｜寿%d｜灵根：%s｜配偶：%s%s" % [String(npc.get("name", npc_id)), heir_mark, String(npc.get("gender", "")), String(npc.get("role", "")), int(npc.get("lifespan", 0)), String(npc.get("spiritual_root", "无灵根")), FormatUtils.npc_display_name(String(npc.get("spouse_id", ""))), dead_mark]
	row.add_child(label)
	screen._add_button(row, "查看", screen._open_shell_page.bind(&"character", {"npc_id": String(npc_id), "tab": 0}))
	if String(family_id) == String(World.state.player_family_id) and not bool(npc.get("dead", false)):
		screen._add_button(row, "指定继承人", screen._set_heir_and_reopen.bind(String(family_id), String(npc_id)))
	for child_id in npc.get("children", []):
		add_genealogy_node(screen, String(child_id), int(depth) + 1, family_id)


static func add_npc_portrait_small(screen, parent, npc):
	var tex = TextureRect.new()
	tex.custom_minimum_size = Vector2(42, 42)
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var path = String(npc.get("portrait", ""))
	if path == "" or (not ResourceLoader.exists(path) and not FileAccess.file_exists(ProjectSettings.globalize_path(path))):
		path = screen._get_npc_model_2d_path(npc)
	tex.texture = screen._load_runtime_texture(path)
	parent.add_child(tex)
