extends UiPage
class_name FamilyPage

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const ExpandableEntry = preload("res://scripts/ui/components/expandable_entry.gd")
const ExpandableEntryScene = preload("res://scenes/ui/components/expandable_entry.tscn")

const FamilyInfoController = preload("res://scripts/ui/pages/family/family_info_controller.gd")
const FamilyMembersController = preload("res://scripts/ui/pages/family/family_members_controller.gd")
const FamilyWarehouseController = preload("res://scripts/ui/pages/family/family_warehouse_controller.gd")
const FamilyIndustriesController = preload("res://scripts/ui/pages/family/family_industries_controller.gd")
const FamilyRulesController = preload("res://scripts/ui/pages/family/family_rules_controller.gd")
const FamilyDiplomacyController = preload("res://scripts/ui/pages/family/family_diplomacy_controller.gd")
const FamilyPrivateCaravanController = preload("res://scripts/ui/pages/family/family_private_caravan_controller.gd")

const TAB_INFO = 0
const TAB_MEMBERS = 1
const TAB_WAREHOUSE = 2
const TAB_INDUSTRIES = 3
const TAB_RULES = 4
const TAB_DIPLOMACY = 5
const TAB_CARAVAN = 6

@onready var title_label: Label = %TitleLabel
@onready var close_button: Button = %CloseButton
@onready var dim: ColorRect = %Dim
@onready var content_container: VBoxContainer = %ContentContainer
@onready var tab_bar: TabBar = %TabBar

var _family_id: String = ""


func _ready() -> void:
	page_id = &"family"
	visible = false
	_apply_page_style()
	close_button.pressed.connect(func(): _play_ui_sound("ui_back"); close_requested.emit())
	tab_bar.tab_changed.connect(_on_tab_changed)


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	_family_id = String(_context.get("family_id", ""))
	if _family_id == "":
		_family_id = String(World.state.player_family_id)
	visible = true
	tab_bar.current_tab = TAB_INFO
	refresh()
	_play_ui_sound("ui_open_panel")


func on_hide() -> void:
	visible = false


func refresh() -> void:
	if not is_node_ready():
		return
	var family: Dictionary = World.get_family(_family_id)
	title_label.text = "家族｜%s" % String(family.get("name", _family_id))
	_clear(content_container)
	_render_current_tab()


func _on_tab_changed(tab: int) -> void:
	_play_ui_sound("ui_click")
	_clear(content_container)
	_render_current_tab()


func _render_current_tab() -> void:
	match tab_bar.current_tab:
		TAB_INFO:
			FamilyInfoController.render(self, _family_id)
		TAB_MEMBERS:
			FamilyMembersController.render(self, _family_id)
		TAB_WAREHOUSE:
			FamilyWarehouseController.render(self, _family_id)
		TAB_INDUSTRIES:
			FamilyIndustriesController.render(self, _family_id)
		TAB_RULES:
			FamilyRulesController.render(self, _family_id)
		TAB_DIPLOMACY:
			FamilyDiplomacyController.render(self, _family_id)
		TAB_CARAVAN:
			FamilyPrivateCaravanController.render(self, _family_id)


func _clear(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()


func _play_ui_sound(action_name: String) -> void:
	if Engine.has_singleton("AudioManager") or has_node("/root/AudioManager"):
		AudioManager.play(action_name)


func _apply_page_style() -> void:
	if title_label != null:
		title_label.add_theme_font_size_override("font_size", 28)
		title_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	if close_button != null:
		close_button.add_theme_font_size_override("font_size", 14)


func _open_character_page(npc_id: String) -> void:
	if has_signal("action_requested"):
		action_requested.emit(&"character", {"npc_id": npc_id, "tab": 0})
	else:
		var main_screen = get_tree().get_first_node_in_group("main_screen")
		if main_screen != null and main_screen.has_method("_open_shell_page"):
			main_screen._open_shell_page(&"character", {"npc_id": npc_id, "tab": 0})
