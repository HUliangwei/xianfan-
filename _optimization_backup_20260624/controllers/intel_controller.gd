# 路由器 — 从 intel_controller.gd 拆分
# 所有函数均为转发，实际逻辑在子控制器中。
# - IntelDataController: 数据情报（地点/市场/高官/商队+事件中心）
# - IntelCodexController: 图鉴/百科
# - IntelSaveController: 存档管理

const IntelDataController = preload("res://scripts/ui/controllers/intel_data_controller.gd")
const IntelCodexController = preload("res://scripts/ui/controllers/intel_codex_controller.gd")
const IntelSaveController = preload("res://scripts/ui/controllers/intel_save_controller.gd")

const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const SceneEntryCard = preload("res://scripts/ui/components/scene_entry_card.gd")
const LedgerShell = preload("res://scripts/ui/components/ledger_shell.gd")
const ArtResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")
const FamilyController = preload("res://scripts/ui/controllers/family_controller.gd")
const KingdomController = preload("res://scripts/ui/controllers/kingdom_controller.gd")
const MarketController = preload("res://scripts/ui/controllers/market_controller.gd")


# ── IntelDataController 转发 ──

static func _add_intel_tabs(ctx, parent):
	IntelDataController._add_intel_tabs(ctx, parent)

static func _show_locations_intel(ctx):
	IntelDataController._show_locations_intel(ctx)

static func _add_location_intel_row(ctx, location_id, indent):
	IntelDataController._add_location_intel_row(ctx, location_id, indent)

static func _add_location_intel_row_to(ctx, location_id, indent, parent):
	IntelDataController._add_location_intel_row_to(ctx, location_id, indent, parent)

static func _show_location_intel_detail(ctx, location_id):
	IntelDataController._show_location_intel_detail(ctx, location_id)

static func _locate_location_from_intel(ctx, location_id):
	IntelDataController._locate_location_from_intel(ctx, location_id)

static func _show_game_events_intel(ctx):
	IntelDataController._show_game_events_intel(ctx)

static func _show_market_intel(ctx):
	IntelDataController._show_market_intel(ctx)

static func _show_officials_intel(ctx):
	IntelDataController._show_officials_intel(ctx)

static func _official_diplomacy_permissions(ctx, title):
	return IntelDataController._official_diplomacy_permissions(ctx, title)

static func _request_weapon_regulation_from_official(ctx, kingdom_id, npc_id):
	IntelDataController._request_weapon_regulation_from_official(ctx, kingdom_id, npc_id)

static func _show_caravan_intel(ctx):
	IntelDataController._show_caravan_intel(ctx)

static func _locate_caravan_from_intel(ctx, caravan_id):
	IntelDataController._locate_caravan_from_intel(ctx, caravan_id)

# ── IntelCodexController 转发 ──

static func _show_concept_codex(ctx):
	IntelCodexController._show_concept_codex(ctx)

static func _show_concept_codex_category(ctx, category):
	IntelCodexController._show_concept_codex_category(ctx, category)

static func _show_concept_items(ctx):
	IntelCodexController._show_concept_items(ctx)

static func _show_concept_item_detail(ctx, item_id):
	IntelCodexController._show_concept_item_detail(ctx, item_id)

static func _show_concept_industries(ctx):
	IntelCodexController._show_concept_industries(ctx)

static func _goods_default_price_sum(ctx, goods):
	return IntelCodexController._goods_default_price_sum(ctx, goods)

static func _show_npc_codex(ctx):
	IntelCodexController._show_npc_codex(ctx)

static func _show_equipment_codex(ctx):
	IntelCodexController._show_equipment_codex(ctx)

static func _show_pet_codex(ctx):
	IntelCodexController._show_pet_codex(ctx)

static func _show_spell_codex(ctx):
	IntelCodexController._show_spell_codex(ctx)

static func _show_codex_category(ctx, category, title):
	IntelCodexController._show_codex_category(ctx, category, title)

# ── IntelSaveController 转发 ──

static func _show_new_game_dialog(ctx):
	IntelSaveController._show_new_game_dialog(ctx)

static func _confirm_new_game(ctx, family_input, player_input):
	IntelSaveController._confirm_new_game(ctx, family_input, player_input)

static func _show_save_dialog(ctx):
	IntelSaveController._show_save_dialog(ctx)

static func _confirm_save(ctx, save_input):
	IntelSaveController._confirm_save(ctx, save_input)

static func _show_load_dialog(ctx):
	IntelSaveController._show_load_dialog(ctx)

static func _confirm_load(ctx, slot_id):
	IntelSaveController._confirm_load(ctx, slot_id)

static func _confirm_delete_save(ctx, slot_id):
	IntelSaveController._confirm_delete_save(ctx, slot_id)
