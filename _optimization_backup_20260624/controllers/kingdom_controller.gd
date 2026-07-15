extends RefCounted
class_name KingdomController

## 王国管理控制器 - 路由器（从 kingdom_controller.gd 拆分）
## 所有 static func 转发到子控制器

const KingdomTabsController = preload("res://scripts/ui/controllers/kingdom_tabs_controller.gd")
const KingdomBusinessController = preload("res://scripts/ui/controllers/kingdom_business_controller.gd")


static func show_kingdom_info(screen, kingdom_id):
	KingdomTabsController.show_kingdom_info(screen, kingdom_id)


static func fill_kingdom_tab(screen, kingdom_id, tab):
	KingdomTabsController.fill_kingdom_tab(screen, kingdom_id, tab)


static func show_all_kingdoms_tab(screen, current_kingdom_id = ""):
	KingdomTabsController.show_all_kingdoms_tab(screen, current_kingdom_id)


static func add_kingdom_family_graph(screen, kingdom_id):
	KingdomTabsController.add_kingdom_family_graph(screen, kingdom_id)


static func family_relation_route(start, finish, card_size, line_index):
	return KingdomTabsController.family_relation_route(start, finish, card_size, line_index)


static func change_position_salary(screen, kingdom_id, index, delta):
	KingdomBusinessController.change_position_salary(screen, kingdom_id, index, delta)


static func add_kingdom_tax_tab(screen, kingdom_id, kingdom):
	KingdomBusinessController.add_kingdom_tax_tab(screen, kingdom_id, kingdom)


static func add_tax_adjust_row(screen, title, key, display_value, step, kingdom_id, is_king):
	KingdomBusinessController.add_tax_adjust_row(screen, title, key, display_value, step, kingdom_id, is_king)


static func tax_slider_drag_ended(screen, value_changed, kingdom_id, key, slider):
	KingdomBusinessController.tax_slider_drag_ended(screen, value_changed, kingdom_id, key, slider)


static func change_kingdom_tax_and_reopen(screen, kingdom_id, key, delta):
	KingdomBusinessController.change_kingdom_tax_and_reopen(screen, kingdom_id, key, delta)


static func add_kingdom_money_transfer_controls(screen, kingdom_id, is_king):
	KingdomBusinessController.add_kingdom_money_transfer_controls(screen, kingdom_id, is_king)


static func on_kingdom_money_slider_changed(value, slider):
	KingdomBusinessController.on_kingdom_money_slider_changed(value, slider)


static func on_kingdom_money_slider_ended(screen, value_changed, slider):
	KingdomBusinessController.on_kingdom_money_slider_ended(screen, value_changed, slider)


static func add_kingdom_raw_materials(screen, kingdom_id):
	KingdomBusinessController.add_kingdom_raw_materials(screen, kingdom_id)


static func add_kingdom_internal_affairs(screen, kingdom_id, kingdom):
	KingdomBusinessController.add_kingdom_internal_affairs(screen, kingdom_id, kingdom)


static func toggle_policy_card(screen, kingdom_id, policy_id):
	KingdomBusinessController.toggle_policy_card(screen, kingdom_id, policy_id)


static func show_policy_proposal_dialog(screen, kingdom_id):
	KingdomBusinessController.show_policy_proposal_dialog(screen, kingdom_id)


static func create_balanced_policy_from_text(screen, kingdom_id, input):
	KingdomBusinessController.create_balanced_policy_from_text(screen, kingdom_id, input)


static func add_kingdom_diplomacy(screen, kingdom_id, kingdom):
	KingdomBusinessController.add_kingdom_diplomacy(screen, kingdom_id, kingdom)


static func kingdom_diplomacy_action(screen, a, b, action_name):
	KingdomBusinessController.kingdom_diplomacy_action(screen, a, b, action_name)
