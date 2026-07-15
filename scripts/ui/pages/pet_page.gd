extends UiPage
class_name PetPage

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const ExpandableEntry = preload("res://scripts/ui/components/expandable_entry.gd")

const PetListController = preload("res://scripts/ui/pages/pet/pet_list_controller.gd")
const PetDetailController = preload("res://scripts/ui/pages/pet/pet_detail_controller.gd")
const PetCaptureController = preload("res://scripts/ui/pages/pet/pet_capture_controller.gd")

@onready var title_label: Label = %TitleLabel
@onready var close_button: Button = %CloseButton
@onready var dim: ColorRect = %Dim
@onready var content_container: VBoxContainer = %ContentContainer

var _detail_overlay: PanelContainer = null
var pet_match_state: Dictionary = {}
var pet_reward_queue: Array = []
var _capture_popup: Control = null


func _ready() -> void:
	page_id = &"pet"
	visible = false
	_apply_page_style()
	close_button.pressed.connect(func(): _play_ui_sound("ui_back"); close_requested.emit())


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	visible = true
	refresh()
	# 处理 action context
	var action: String = String(_context.get("action", ""))
	match action:
		"pet_capture":
			PetCaptureController.show_pet_capture(self)
	_play_ui_sound("ui_open_panel")


func on_hide() -> void:
	visible = false
	PetDetailController._remove_detail_overlay(self)


func refresh() -> void:
	PetListController.refresh(self)


# ============================================================
# 共用组件（供子控制器调用）
# ============================================================

func _make_section_header(text: String) -> Label:
	var label = Label.new()
	label.text = "── %s ──" % text
	label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	label.add_theme_font_size_override("font_size", 15)
	return label


func _add_item_icon(parent: Control, item: Dictionary, item_id: String) -> void:
	var icon = TextureRect.new()
	icon.custom_minimum_size = Vector2(40, 40)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_SCALE
	var image_path: String = String(item.get("image", ""))
	if image_path != "" and ResourceLoader.exists(image_path):
		icon.texture = load(image_path)
	else:
		var id_path = "res://assets/items/%s.png" % item_id
		if ResourceLoader.exists(id_path):
			icon.texture = load(id_path)
		else:
			var codex_path = "res://assets/codex/pets/%s.png" % item_id.replace("pet_", "")
			if ResourceLoader.exists(codex_path):
				icon.texture = load(codex_path)
	parent.add_child(icon)


func _format_rarity(rarity: String) -> String:
	match rarity:
		"common": return "普通"
		"uncommon": return "优秀"
		"rare": return "稀有"
		"legendary": return "传说"
		_: return rarity


func _is_mount_item(item: Dictionary) -> bool:
	if String(item.get("type", "")) == "mount":
		return true
	if bool(item.get("is_rideable", false)):
		return true
	var stats = item.get("stats", {})
	if float(stats.get("riding", 0)) > 0.0:
		return true
	return false


func _apply_page_style() -> void:
	if title_label != null:
		title_label.add_theme_font_size_override("font_size", 28)
		title_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	if close_button != null:
		close_button.add_theme_font_size_override("font_size", 14)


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


func _clear(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()


func _play_ui_sound(action_name: String) -> void:
	if Engine.has_singleton("AudioManager") or has_node("/root/AudioManager"):
		AudioManager.play(action_name)
