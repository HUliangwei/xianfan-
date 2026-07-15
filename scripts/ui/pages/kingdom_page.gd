extends UiPage
class_name KingdomPage

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const ExpandableEntry = preload("res://scripts/ui/components/expandable_entry.gd")

const InfoCtrl        = preload("res://scripts/ui/pages/kingdom/kingdom_info_controller.gd")
const WarehouseCtrl   = preload("res://scripts/ui/pages/kingdom/kingdom_warehouse_controller.gd")
const TaxCtrl         = preload("res://scripts/ui/pages/kingdom/kingdom_tax_controller.gd")
const InternalCtrl    = preload("res://scripts/ui/pages/kingdom/kingdom_internal_affairs_controller.gd")
const OfficialCtrl    = preload("res://scripts/ui/pages/kingdom/kingdom_official_commerce_controller.gd")
const FamilyCtrl      = preload("res://scripts/ui/pages/kingdom/kingdom_family_controller.gd")
const PositionCtrl    = preload("res://scripts/ui/pages/kingdom/kingdom_position_controller.gd")
const DiplomacyCtrl   = preload("res://scripts/ui/pages/kingdom/kingdom_diplomacy_controller.gd")
const LocationsCtrl   = preload("res://scripts/ui/pages/kingdom/kingdom_locations_controller.gd")
const ResourcesCtrl   = preload("res://scripts/ui/pages/kingdom/kingdom_resources_controller.gd")

@onready var title_label: Label = %TitleLabel
@onready var close_button: Button = %CloseButton
@onready var dim: ColorRect = %Dim
@onready var content_container: VBoxContainer = %ContentContainer
@onready var tab_bar: TabBar = %TabBar

var _current_kingdom_id: String = ""
var _current_tab: int = 0


func _ready() -> void:
	page_id = &"kingdom"
	visible = false
	_apply_page_style()
	close_button.pressed.connect(func(): _play_ui_sound("ui_back"); close_requested.emit())
	tab_bar.tab_changed.connect(_on_tab_changed)


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	_current_kingdom_id = String(_context.get("kingdom_id", ""))
	if _current_kingdom_id == "":
		var player: Dictionary = World.get_npc("player_001")
		_current_kingdom_id = String(player.get("kingdom_id", ""))
	visible = true
	refresh()
	_play_ui_sound("ui_open_panel")


func on_hide() -> void:
	visible = false


func refresh() -> void:
	if not is_node_ready():
		return
	var kingdom: Dictionary = World.get_kingdom(_current_kingdom_id)
	title_label.text = "王国｜%s" % String(kingdom.get("name", _current_kingdom_id))
	_clear(content_container)
	_render_current_tab()


func _on_tab_changed(tab_index: int) -> void:
	_current_tab = tab_index
	refresh()


func _render_current_tab() -> void:
	match _current_tab:
		0: InfoCtrl.render(self)
		1: WarehouseCtrl.render(self)
		2: TaxCtrl.render(self)
		3: InternalCtrl.render(self)
		4: OfficialCtrl.render(self)
		5: FamilyCtrl.render(self)
		6: PositionCtrl.render(self)
		7: DiplomacyCtrl.render(self)
		8: LocationsCtrl.render(self)
		9: ResourcesCtrl.render(self)


# ============================================================
# 共用组件
# ============================================================

func _make_row_panel() -> PanelContainer:
	var row = PanelContainer.new()
	var row_style = StyleBoxFlat.new()
	row_style.bg_color = Color(0.13, 0.086, 0.059, 0.6)
	row_style.border_color = Color(0.463, 0.314, 0.169, 0.5)
	row_style.set_border_width_all(1)
	row_style.set_corner_radius_all(4)
	row_style.content_margin_left = 10.0
	row_style.content_margin_top = 6.0
	row_style.content_margin_right = 10.0
	row_style.content_margin_bottom = 6.0
	row.add_theme_stylebox_override("panel", row_style)
	return row


func _add_desc_label(text: String) -> void:
	var label = Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5, 1))
	label.add_theme_font_size_override("font_size", 13)
	content_container.add_child(label)


func _show_notice(message: String) -> void:
	_add_desc_label("提示：%s" % message)


func _make_button(text: String) -> Button:
	var btn = Button.new()
	btn.text = text
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.208, 0.133, 0.086, 0.9)
	style.border_color = Color(0.463, 0.314, 0.169, 1)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 10.0
	style.content_margin_top = 4.0
	style.content_margin_right = 10.0
	style.content_margin_bottom = 4.0
	btn.add_theme_stylebox_override("normal", style)
	var hover = StyleBoxFlat.new()
	hover.bg_color = Color(0.286, 0.188, 0.114, 0.95)
	hover.border_color = Color(0.82, 0.604, 0.294, 1)
	hover.set_border_width_all(1)
	hover.set_corner_radius_all(4)
	hover.content_margin_left = 10.0
	hover.content_margin_top = 4.0
	hover.content_margin_right = 10.0
	hover.content_margin_bottom = 4.0
	btn.add_theme_stylebox_override("hover", hover)
	return btn


func _apply_page_style() -> void:
	if title_label != null:
		title_label.add_theme_font_size_override("font_size", 28)
		title_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	if close_button != null:
		close_button.add_theme_font_size_override("font_size", 14)


func _create_entry() -> ExpandableEntry:
	var entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
	var entry: ExpandableEntry = entry_scene.instantiate() as ExpandableEntry
	return entry


func _clear(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()


func _play_ui_sound(action_name: String) -> void:
	if Engine.has_singleton("AudioManager") or has_node("/root/AudioManager"):
		AudioManager.play(action_name)
