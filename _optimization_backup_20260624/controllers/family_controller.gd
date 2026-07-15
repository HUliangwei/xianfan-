extends RefCounted
class_name FamilyController

## 家族管理控制器 - 路由器（从 family_controller.gd 拆分）
## 所有 static func 转发到子控制器

const FamilyTabsController = preload("res://scripts/ui/controllers/family_tabs_controller.gd")
const FamilyBusinessController = preload("res://scripts/ui/controllers/family_business_controller.gd")


static func show_family_info(screen, family_id):
	FamilyTabsController.show_family_info(screen, family_id)


static func fill_family_tab(screen, family_id, tab):
	FamilyTabsController.fill_family_tab(screen, family_id, tab)


static func show_all_families_tab(screen, current_family_id = ""):
	FamilyTabsController.show_all_families_tab(screen, current_family_id)


static func add_family_genealogy_tab(screen, family_id, family):
	FamilyTabsController.add_family_genealogy_tab(screen, family_id, family)


static func add_genealogy_graph(screen, family_id, family):
	FamilyTabsController.add_genealogy_graph(screen, family_id, family)


static func genealogy_depth(npc_id, family, depth_map):
	return FamilyTabsController.genealogy_depth(npc_id, family, depth_map)


static func add_genealogy_parent_line(graph, parent_center, child_center):
	FamilyTabsController.add_genealogy_parent_line(graph, parent_center, child_center)


static func add_genealogy_spouse_line(graph, a, b):
	FamilyTabsController.add_genealogy_spouse_line(graph, a, b)


static func add_genealogy_tree_item(screen, tree, parent_item, npc_id, family_id):
	FamilyTabsController.add_genealogy_tree_item(screen, tree, parent_item, npc_id, family_id)


static func add_genealogy_node(screen, npc_id, depth, family_id):
	FamilyTabsController.add_genealogy_node(screen, npc_id, depth, family_id)


static func add_npc_portrait_small(screen, parent, npc):
	FamilyTabsController.add_npc_portrait_small(screen, parent, npc)


static func save_heir_from_select(screen, family_id, heir_select):
	FamilyBusinessController.save_heir_from_select(screen, family_id, heir_select)


static func set_heir_and_reopen(screen, family_id, npc_id):
	FamilyBusinessController.set_heir_and_reopen(screen, family_id, npc_id)


static func add_family_warehouse_tab(screen, family):
	FamilyBusinessController.add_family_warehouse_tab(screen, family)


static func add_residence_npcs(screen, family):
	FamilyBusinessController.add_residence_npcs(screen, family)


static func add_family_industry_tab(screen, family_id, family):
	FamilyBusinessController.add_family_industry_tab(screen, family_id, family)


static func change_member_distribution_in_industry_tab(screen, family_id, npc_id, delta):
	FamilyBusinessController.change_member_distribution_in_industry_tab(screen, family_id, npc_id, delta)


static func add_family_rule_tab(screen, family_id, family):
	FamilyBusinessController.add_family_rule_tab(screen, family_id, family)


static func toggle_family_rule(screen, family_id, rule_id):
	FamilyBusinessController.toggle_family_rule(screen, family_id, rule_id)


static func add_family_diplomacy_tab(screen, family_id):
	FamilyBusinessController.add_family_diplomacy_tab(screen, family_id)


static func family_diplomacy_action(screen, a, b, action_name):
	FamilyBusinessController.family_diplomacy_action(screen, a, b, action_name)


static func on_family_money_slider_changed(screen, value, slider):
	FamilyBusinessController.on_family_money_slider_changed(screen, value, slider)


static func on_family_money_slider_ended(screen, value_changed, slider):
	FamilyBusinessController.on_family_money_slider_ended(screen, value_changed, slider)
