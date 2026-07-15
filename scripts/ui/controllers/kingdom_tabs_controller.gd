# 子控制器 — 从 kingdom_controller.gd 拆分
# kingdom_tabs_controller.gd — 标签页路由和家族关系图
const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const ArtResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")

const FamilyTabsController = preload("res://scripts/ui/controllers/family_tabs_controller.gd")
const KingdomBusinessController = preload("res://scripts/ui/controllers/kingdom_business_controller.gd")


static func show_kingdom_info(screen, kingdom_id):
	if kingdom_id == "":
		screen._show_notice("该角色无王国。")
		return
	var kingdom = World.get_kingdom(kingdom_id)
	screen._show_modal("王国信息｜%s" % String(kingdom.get("name", kingdom_id)))
	screen._set_modal_restore(screen._show_kingdom_info.bind(kingdom_id))
	fill_kingdom_tab(screen, kingdom_id, "信息")


static func fill_kingdom_tab(screen, kingdom_id, tab):
	var kingdom = World.get_kingdom(kingdom_id)
	screen._clear_children(screen.modal_body)
	screen.modal_title.text = "王国信息｜%s｜%s" % [String(kingdom.get("name", kingdom_id)), tab]
	screen._set_modal_restore(screen._fill_kingdom_tab.bind(kingdom_id, tab))
	var tabs = HBoxContainer.new()
	screen.modal_body.add_child(tabs)
	screen._add_button(tabs, "信息", screen._fill_kingdom_tab.bind(kingdom_id, "信息"))
	screen._add_button(tabs, "全部王国", screen._show_all_kingdoms_tab.bind(kingdom_id))
	screen._add_button(tabs, "仓库", screen._fill_kingdom_tab.bind(kingdom_id, "仓库"))
	screen._add_button(tabs, "税收", screen._fill_kingdom_tab.bind(kingdom_id, "税收"))
	screen._add_button(tabs, "家族", screen._fill_kingdom_tab.bind(kingdom_id, "家族"))
	screen._add_button(tabs, "职位", screen._fill_kingdom_tab.bind(kingdom_id, "职位"))
	screen._add_button(tabs, "官商", screen._fill_kingdom_tab.bind(kingdom_id, "官商"))
	screen._add_button(tabs, "内政", screen._fill_kingdom_tab.bind(kingdom_id, "内政"))
	screen._add_button(tabs, "外交", screen._fill_kingdom_tab.bind(kingdom_id, "外交"))
	if tab == "职位":
		var pos_index = 0
		for pos in kingdom.get("positions", []):
			var npc = World.get_npc(String(pos.get("npc_id", "")))
			var row = HBoxContainer.new()
			row.add_theme_constant_override("separation", 6)
			screen.modal_body.add_child(row)
			var label = Label.new()
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			label.text = "%s：%s｜俸禄%d/月" % [String(pos.get("title", "")), String(npc.get("name", pos.get("npc_id", ""))), int(pos.get("salary", 20))]
			row.add_child(label)
			screen._add_button(row, "查看", screen._show_npc_card.bind(String(pos.get("npc_id", ""))))
			screen._add_button(row, "俸禄+10", KingdomBusinessController.change_position_salary.bind(screen, String(kingdom_id), pos_index, 10))
			screen._add_button(row, "俸禄-10", KingdomBusinessController.change_position_salary.bind(screen, String(kingdom_id), pos_index, -10))
			pos_index += 1
	elif tab == "家族":
		add_kingdom_family_graph(screen, kingdom_id)
	elif tab == "内政":
		KingdomBusinessController.add_kingdom_internal_affairs(screen, kingdom_id, kingdom)
	elif tab == "外交":
		KingdomBusinessController.add_kingdom_diplomacy(screen, kingdom_id, kingdom)
	elif tab == "官商":
		screen._add_label("官商属于王国，和家族商队没有本质区别，但资金、粮食和风险由王国金库承担。官商由统治者家族族长管理。")
		KingdomBusinessController.add_kingdom_raw_materials(screen, kingdom_id)
		screen._add_caravan_table({"kingdom_id": String(kingdom_id), "treasury_scope": "kingdom"})
	elif tab == "税收":
		KingdomBusinessController.add_kingdom_tax_tab(screen, kingdom_id, kingdom)
	elif tab == "仓库":
		var warehouse = kingdom.get("warehouse", {})
		var loc = World.get_location(String(warehouse.get("location_id", kingdom.get("capital_location_id", ""))))
		screen._add_label("王国仓库位于王国首都。首都与一般城镇无本质区别，但后续政策卡、官仓、征税和战争补给会获得特殊加成。\n首都：%s\n仓储内容：%s" % [String(loc.get("name", warehouse.get("location_id", "未知首都"))), FormatUtils.format_goods_dict(warehouse.get("storage", {}))])
	else:
		var res = kingdom.get("resources", {})
		var economy = kingdom.get("economy", {})
		var politics = kingdom.get("politics", {})
		screen._add_label("拥有城镇村庄：%s\n资源：金库 %d｜粮食 %d｜军队 %d\n税率：%d%%\n商贸政策：%s\n出口：%s\n进口：%s\n稳定 %d｜治安 %d｜军事压力 %d\n当前目标：%s\n\n%s" % [FormatUtils.format_kingdom_locations(kingdom_id), int(res.get("treasury", 0)), int(res.get("grain", 0)), int(res.get("troops", 0)), int(float(economy.get("tax_rate", 0.0)) * 100.0), String(economy.get("trade_policy", "未记录")), "、".join(economy.get("main_exports", [])), "、".join(economy.get("main_imports", [])), int(politics.get("stability", 0)), int(politics.get("public_order", 0)), int(politics.get("military_pressure", 0)), String(politics.get("current_goal", "未记录")), String(kingdom.get("description", ""))])
	screen._add_button(screen.modal_body, "关闭", screen._hide_modal)


static func show_all_kingdoms_tab(screen, current_kingdom_id = ""):
	screen._clear_children(screen.modal_body)
	screen.modal_title.text = "王国信息｜全部王国"
	screen._set_modal_restore(screen._show_all_kingdoms_tab.bind(current_kingdom_id))
	var tabs = HBoxContainer.new()
	screen.modal_body.add_child(tabs)
	screen._add_button(tabs, "信息", screen._fill_kingdom_tab.bind(current_kingdom_id, "信息"))
	screen._add_button(tabs, "全部王国", screen._show_all_kingdoms_tab.bind(current_kingdom_id))
	screen._add_button(tabs, "仓库", screen._fill_kingdom_tab.bind(current_kingdom_id, "仓库"))
	screen._add_button(tabs, "税收", screen._fill_kingdom_tab.bind(current_kingdom_id, "税收"))
	screen._add_button(tabs, "家族", screen._fill_kingdom_tab.bind(current_kingdom_id, "家族"))
	screen._add_button(tabs, "职位", screen._fill_kingdom_tab.bind(current_kingdom_id, "职位"))
	screen._add_button(tabs, "官商", screen._fill_kingdom_tab.bind(current_kingdom_id, "官商"))
	screen._add_button(tabs, "内政", screen._fill_kingdom_tab.bind(current_kingdom_id, "内政"))
	screen._add_button(tabs, "外交", screen._fill_kingdom_tab.bind(current_kingdom_id, "外交"))
	for kingdom_id in World.state.kingdoms.keys():
		var kingdom = World.get_kingdom(String(kingdom_id))
		var res = kingdom.get("resources", {})
		var politics = kingdom.get("politics", {})
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		screen.modal_body.add_child(row)
		var label = Label.new()
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.text = "%s｜都城/势力范围：%s｜金库%d｜粮食%d｜军队%d｜稳定%d｜治安%d｜目标：%s" % [
			String(kingdom.get("name", kingdom_id)),
			FormatUtils.format_kingdom_locations(String(kingdom_id)),
			int(res.get("treasury", 0)),
			int(res.get("grain", 0)),
			int(res.get("troops", 0)),
			int(politics.get("stability", 0)),
			int(politics.get("public_order", 0)),
			String(politics.get("current_goal", "未记录"))
		]
		row.add_child(label)
		screen._add_button(row, "打开", screen._fill_kingdom_tab.bind(String(kingdom_id), "信息"))
	screen._add_button(screen.modal_body, "关闭", screen._hide_modal)


static func add_kingdom_family_graph(screen, kingdom_id):
	var families = World.get_families_for_kingdom(kingdom_id)
	screen._add_label("王国家族关系图：每个小方块代表一个家族，方块之间的连线标签显示家族关系值。")
	var graph = Control.new()
	graph.custom_minimum_size = Vector2(760, 360)
	screen.modal_body.add_child(graph)
	var centers = {}
	var card_size = Vector2(150, 100)
	for i in range(families.size()):
		var family = families[i]
		var col = i % 4
		var row_index = int(i / 4)
		var pos = Vector2(30 + col * 180, 32 + row_index * 145)
		var panel = PanelContainer.new()
		panel.position = pos
		panel.custom_minimum_size = card_size
		graph.add_child(panel)
		centers[String(family.get("id", ""))] = pos + card_size * 0.5
		var box = VBoxContainer.new()
		box.add_theme_constant_override("separation", 3)
		panel.add_child(box)
		var head = World.get_npc(String(family.get("head_npc_id", "")))
		FamilyTabsController.add_npc_portrait_small(screen, box, head)
		var name_label = Label.new()
		name_label.text = "%s\n族长：%s" % [String(family.get("name", family.get("id", ""))), String(head.get("name", family.get("head_npc_id", "")))]
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(name_label)
		screen._add_button(box, "查看", screen._show_family_info.bind(String(family.get("id", ""))))
	var line_index = 0
	for i in range(families.size()):
		for j in range(i + 1, families.size()):
			var a = families[i]
			var b = families[j]
			var a_id = String(a.get("id", ""))
			var b_id = String(b.get("id", ""))
			var rel = World.get_family_diplomacy(a_id, b_id)
			var value = int(rel.get("value", 0))
			if value == 0 and j > i + 2:
				continue
			var start = centers.get(a_id, Vector2.ZERO)
			var finish = centers.get(b_id, Vector2.ZERO)
			var route = family_relation_route(start, finish, card_size, line_index)
			var line = Line2D.new()
			line.width = 2.0
			line.default_color = Color(0.85, 0.62, 0.28, 0.72)
			line.points = route
			graph.add_child(line)
			graph.move_child(line, 0)
			var rel_label = Label.new()
			rel_label.text = "%d" % value
			rel_label.add_theme_font_size_override("font_size", 13)
			rel_label.position = route[1] + (route[2] - route[1]) * 0.5 - Vector2(10, 12)
			graph.add_child(rel_label)
			rel_label.move_to_front()
			line_index += 1


static func family_relation_route(start, finish, card_size, line_index):
	var half = card_size * 0.5
	if abs(start.y - finish.y) < 70.0:
		var direction = 1.0
		if finish.x < start.x:
			direction = -1.0
		var p1 = start + Vector2(half.x * direction, 0)
		var p4 = finish - Vector2(half.x * direction, 0)
		var top_y = min(start.y, finish.y) - half.y - 22.0 - float(line_index % 4) * 14.0
		return PackedVector2Array([p1, Vector2(p1.x, top_y), Vector2(p4.x, top_y), p4])
	var vertical = 1.0
	if finish.y < start.y:
		vertical = -1.0
	var p_start = start + Vector2(0, half.y * vertical)
	var p_end = finish - Vector2(0, half.y * vertical)
	var side_x = max(start.x, finish.x) + half.x + 34.0 + float(line_index % 4) * 18.0
	return PackedVector2Array([p_start, Vector2(side_x, p_start.y), Vector2(side_x, p_end.y), p_end])
