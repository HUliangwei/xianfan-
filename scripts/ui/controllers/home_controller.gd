# 子控制器 — 从 location_services_controller.gd 拆分
# 住宅 + 休息 + 村庄资源点 + 村管/城管

const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const ArtResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")


# ── 住宅 ──

static func _show_player_home(ctx):
	ctx._show_modal("玩家住宅")
	ctx._set_modal_restore(ctx._show_player_home)
	if not World.player_has_home_here():
		ctx._add_label("当前地点没有玩家住宅。是否花费100金币购买住宅？")
		ctx._add_button(ctx.modal_body, "购买住宅", ctx._buy_home_here)
		ctx._add_button(ctx.modal_body, "关闭", ctx._hide_modal)
		return
	var home = World.get_current_location()
	var family = World.get_player_family()
	var res = family.get("resources", {})
	var local_home = World.state.player_homes.get(World.state.current_location_id, {})
	var storage = local_home.get("storage", {})
	ctx._add_label("住宅所在地%s\n随身金币%d｜家族资%d｜随行粮%d｜背包粮%d｜体力%d\n宅内存钱%d｜本宅存粮%d" % [String(home.get("name", "住宅")), World.get_player_carried_money(), int(res.get("money", 0)), int(res.get("food", 0)), int(World.state.inventory.get("grain", 0)), int(World.state.player_vitality), int(storage.get("money", 0)), int(storage.get("food", 0))])
	ctx._add_button(ctx.modal_body, "存入100", ctx._home_transfer.bind("money", 100, true))
	ctx._add_button(ctx.modal_body, "取出100", ctx._home_transfer.bind("money", 100, false))
	ctx._add_button(ctx.modal_body, "存入100", ctx._home_transfer.bind("food", 100, true))
	ctx._add_button(ctx.modal_body, "取出100", ctx._home_transfer.bind("food", 100, false))
	ctx._add_button(ctx.modal_body, "关闭", ctx._hide_modal)

static func _home_transfer(ctx, resource_id, amount, to_home):
	World.transfer_between_home(resource_id, amount, to_home)
	ctx._show_player_home()

static func _move_home_here(ctx):
	World.move_home_to_current_location()
	ctx._show_player_home()

static func _buy_home_here(ctx):
	World.buy_home_here()
	ctx._show_player_home()

# ── 休息 ──

static func _show_rest_screen(ctx):
	ctx._hide_modal()
	ctx.npc_state.resting_active = true
	World.set_paused(false)
	ctx.mode = "map"
	ctx._refresh_all()
	ctx._show_notice("开始停留休息。每日恢复10点体力，消耗%d金币。" % ctx.npc_state.resting_cost_per_day)

static func _stop_resting(ctx):
	ctx.npc_state.resting_active = false
	ctx._show_notice("停止停留休息。")

static func _process_rest_daily(ctx):
	# _process / _refresh_realtime 检测	# 检测日期变化，如果正在休息，恢复体力并扣钱
	pass

# ── 村庄资源点 ──

static func _show_village_production_screen(ctx):
	ctx._show_modal("资源点")
	ctx._set_modal_restore(ctx._show_village_production_screen)
	var loc = World.get_current_location()
	var loc_name = String(loc.get("name", "村庄"))
	ctx._add_label("%s资源点" % loc_name)
	var raw_out = loc.get("raw_outputs", {})
	if raw_out is Dictionary and not raw_out.is_empty():
		ctx._add_label("资源产出")
		for oid in raw_out:
			var oitem = World.get_item(String(oid))
			var oname = String(oitem.get("name", oid))
			var ow = float(raw_out[oid])
			ctx._add_label("%s：权%.0f%%" % [oname, ow])

		var def_out = ctx._generate_default_village_outputs_for_display(loc)
		if not def_out.is_empty():
			ctx._add_label("资源产出")
			for oid in def_out:
				var oitem = World.get_item(String(oid))
				var oname = String(oitem.get("name", oid))
				ctx._add_label("%s：权%.0f%%" % [oname, float(def_out[oid])])

			ctx._add_label("暂无资源产出。")
	ctx._add_button(ctx.modal_body, "关闭", ctx._hide_modal)

static func _generate_default_village_outputs_for_display(ctx, loc: Dictionary) -> Dictionary:
	var outputs = {}
	var loc_name = String(loc.get("name", ""))
	if loc_name.find("村") >= 0 or loc_name.find("村庄") >= 0:
		outputs["grain"] = 60.0
		outputs["herb"] = 40.0
	elif loc_name.find("镇") >= 0 or loc_name.find("城镇") >= 0:
		outputs["ore"] = 70.0
		outputs["stone"] = 30.0
	elif loc_name.find("城") >= 0 or loc_name.find("城市") >= 0:
		outputs["timber"] = 65.0
		outputs["herb"] = 35.0
	elif loc_name.find("关") >= 0 or loc_name.find("关卡") >= 0:
		outputs["fish"] = 60.0
		outputs["herb"] = 40.0
	else:
		outputs["grain"] = 50.0
		outputs["herb"] = 30.0
		outputs["timber"] = 20.0
	return outputs

static func _adjust_village_raw_output(ctx, location_id, item_id, delta):
	var location = World.state.locations.get(String(location_id), {})
	var outputs = location.get("raw_outputs", {})
	outputs[String(item_id)] = max(1, int(outputs.get(String(item_id), 1)) + int(delta))
	location["raw_outputs"] = outputs
	World.state.locations[String(location_id)] = location
	ctx._show_village_production_screen()

# ── 村管/城管 ──

static func _show_village_head_quick_menu(ctx):
	var location: Dictionary = World.get_current_location()
	var location_id: String = String(location.get("id", ""))
	var can_manage: bool = World.can_manage_location(location_id)
	ctx._show_modal("村管府")
	ctx._set_modal_restore(ctx._show_village_head_quick_menu)
	var garrison_total: int = World.get_location_garrison_total(location_id)
	var garrison_cap: int = World.get_location_garrison_capacity(location_id)
	ctx._add_label("%s村管府\n户口%d｜驻军%d/%d" % [
		String(location.get("name", "")),
		int(location.get("households", 0)),
		garrison_total, garrison_cap
	])
	ctx._add_button(ctx.modal_body, "查看村庄资源点", func():
		ctx._hide_modal()
		ctx._show_village_production_screen()
	)
	if can_manage:
		ctx._add_button(ctx.modal_body, "调整产出权重", func():
			ctx._hide_modal()
			ctx._show_village_production_screen()
		)
	ctx._add_button(ctx.modal_body, "查看村庄库存", func():
		ctx._hide_modal()
		ctx._show_notice(_location_inventory_text(location))
	)
	ctx._add_button(ctx.modal_body, "查看村庄驻军", func():
		ctx._hide_modal()
		ctx._show_notice("驻军：%d/%d" % [garrison_total, garrison_cap])
	)
	if can_manage:
		ctx._add_button(ctx.modal_body, "调配驻军", func():
			ctx._hide_modal()
			ctx._show_notice("驻军调配功能后续接入。当前驻军：%d/%d" % [garrison_total, garrison_cap])
		)
	var owner_id: String = String(location.get("owner_npc_id", ""))
	var owner_name: String = "无"
	if owner_id != "":
		var owner: Dictionary = World.get_npc(owner_id)
		if not owner.is_empty():
			owner_name = String(owner.get("name", owner_id))
	ctx._add_button(ctx.modal_body, "查看所属者", func():
		ctx._hide_modal()
		ctx._show_notice("所属者：%s" % owner_name)
	)
	ctx._add_button(ctx.modal_body, "离开", ctx._hide_modal)

static func _location_inventory_text(location: Dictionary) -> String:
	var storage: Dictionary = location.get("storage", {})
	var market_goods: Dictionary = location.get("market_goods", {})
	var parts: Array = []
	for item_id in storage:
		var amount: int = int(storage[item_id])
		if amount > 0:
			var item: Dictionary = World.get_item(String(item_id))
			parts.append("%s:%d" % [String(item.get("name", item_id)), amount])
	for item_id in market_goods:
		var amount: int = int(market_goods[item_id])
		if amount > 0:
			var item: Dictionary = World.get_item(String(item_id))
			parts.append("%s:%d(市)" % [String(item.get("name", item_id)), amount])
	if parts.is_empty():
		return "库存为空"
	return "库存：" + "、".join(parts)

static func _show_town_lord_quick_menu(ctx):
	var location: Dictionary = World.get_current_location()
	var location_id: String = String(location.get("id", ""))
	var can_manage: bool = World.can_manage_location(location_id)
	ctx._show_modal("城管府")
	ctx._set_modal_restore(ctx._show_town_lord_quick_menu)
	var garrison_total: int = World.get_location_garrison_total(location_id)
	var garrison_cap: int = World.get_location_garrison_capacity(location_id)
	ctx._add_label("%s城管府\n驻军%d/%d" % [
		String(location.get("name", "")),
		garrison_total, garrison_cap
	])
	ctx._add_button(ctx.modal_body, "查看城镇驻军", func():
		ctx._hide_modal()
		ctx._open_shell_page(&"military_transfer", {
			"left_type": "location_garrison",
			"left_data": {"location_id": location_id},
			"right_type": "player_team",
			"right_data": {},
			"allowed_panels": ["location_garrison", "player_team", "disband"],
		})
	)
	if can_manage:
		ctx._add_button(ctx.modal_body, "调配驻军", func():
			ctx._hide_modal()
			ctx._open_shell_page(&"military_transfer", {
				"left_type": "location_garrison",
				"left_data": {"location_id": location_id},
				"right_type": "player_team",
				"right_data": {},
				"allowed_panels": ["location_garrison", "player_team", "disband"],
			})
		)
	ctx._add_button(ctx.modal_body, "地点税收", func():
		ctx._hide_modal()
		ctx._open_shell_page(&"location_service", {"location_id": location_id, "sub_panel": "tax"})
	)
	ctx._add_button(ctx.modal_body, "地点仓库", func():
		ctx._hide_modal()
		ctx._open_shell_page(&"location_service", {"location_id": location_id, "sub_panel": "warehouse"})
	)
	ctx._add_button(ctx.modal_body, "地点信息", func():
		ctx._hide_modal()
		ctx._open_shell_page(&"location_service", {"location_id": location_id, "sub_panel": "info"})
	)
	ctx._add_button(ctx.modal_body, "离开", ctx._hide_modal)
