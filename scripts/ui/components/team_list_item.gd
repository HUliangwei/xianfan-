extends PanelContainer
class_name TeamListItem

signal selected(item: TeamListItem)
signal action_requested(action: String, data: Dictionary)

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")

enum ItemType { PLAYER, NPC, SOLDIER }

var _item_type: ItemType = ItemType.SOLDIER
var _item_data: Dictionary = {}
var _expanded = false

var header: HBoxContainer
var icon_rect: TextureRect
var name_label: Label
var count_label: Label
var expand_button: Button
var detail_panel: VBoxContainer
var detail_content: VBoxContainer


func _ready() -> void:
	_init_nodes()
	_expand_button_style()
	expand_button.pressed.connect(_toggle_expand)
	gui_input.connect(_on_gui_input)


func _init_nodes() -> void:
	if header != null:
		return
	header = get_node("VBox/Header") as HBoxContainer
	icon_rect = get_node("VBox/Header/IconRect") as TextureRect
	name_label = get_node("VBox/Header/NameLabel") as Label
	count_label = get_node("VBox/Header/CountLabel") as Label
	expand_button = get_node("VBox/Header/ExpandButton") as Button
	detail_panel = get_node("VBox/DetailPanel") as VBoxContainer
	detail_content = get_node("VBox/DetailPanel/Margin/DetailContent") as VBoxContainer


func setup(type: ItemType, data: Dictionary) -> void:
	_init_nodes()
	_item_type = type
	_item_data = data.duplicate(true)
	_update_header()
	_build_detail()


func get_item_type() -> ItemType:
	return _item_type


func get_item_data() -> Dictionary:
	return _item_data


func _update_header() -> void:
	match _item_type:
		ItemType.PLAYER:
			name_label.text = String(_item_data.get("name", "玩家"))
			count_label.text = ""
			expand_button.visible = false
			icon_rect.texture = load("res://assets/ui/icons/player.png")
		ItemType.NPC:
			name_label.text = "%s｜%s｜关系%d" % [
				String(_item_data.get("name", "NPC")),
				String(_item_data.get("role", "")),
				int(_item_data.get("relation_to_player", 0))
			]
			count_label.text = ""
			expand_button.visible = true
			icon_rect.texture = load("res://assets/ui/icons/npc.png")
		ItemType.SOLDIER:
			var count: int = int(_item_data.get("count", 0))
			name_label.text = String(_item_data.get("name", "士兵"))
			count_label.text = "×%d" % count
			expand_button.visible = true
			icon_rect.texture = load("res://assets/ui/icons/soldier.png")


func _build_detail() -> void:
	_clear(detail_content)
	match _item_type:
		ItemType.PLAYER:
			# 玩家不展开
			pass
		ItemType.NPC:
			# NPC：对话 + 分开
			var talk_btn = Button.new()
			talk_btn.text = "对话"
			talk_btn.pressed.connect(func(): action_requested.emit("npc_talk", _item_data))
			detail_content.add_child(talk_btn)
			var leave_btn = Button.new()
			leave_btn.text = "分开"
			leave_btn.pressed.connect(func(): action_requested.emit("npc_leave", _item_data))
			detail_content.add_child(leave_btn)
		ItemType.SOLDIER:
			# 士兵：解散滑条 + 进化选项
			var slider_label = Label.new()
			slider_label.text = "解散数量"
			detail_content.add_child(slider_label)
			var slider = HSlider.new()
			slider.max_value = int(_item_data.get("count", 0))
			slider.value = 0
			slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			detail_content.add_child(slider)
			var slider_value = Label.new()
			slider_value.text = "0"
			slider.value_changed.connect(func(v): slider_value.text = str(int(v)))
			detail_content.add_child(slider_value)
			var dismiss_btn = Button.new()
			dismiss_btn.text = "解散"
			dismiss_btn.pressed.connect(func(): action_requested.emit("soldier_dismiss", {"type_id": _item_data.get("type_id", ""), "count": int(slider.value)}))
			detail_content.add_child(dismiss_btn)
			for next_id in _item_data.get("can_upgrade_to", []):
				var next_name: String = String(next_id)
				var upgrade_btn = Button.new()
				upgrade_btn.text = "进化为 %s" % next_name
				upgrade_btn.pressed.connect(func(): action_requested.emit("soldier_upgrade", {"from": _item_data.get("type_id", ""), "to": next_id}))
				detail_content.add_child(upgrade_btn)


func _toggle_expand() -> void:
	_expanded = not _expanded
	detail_panel.visible = _expanded
	expand_button.text = "▼" if _expanded else "▶"


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		selected.emit(self)


func _expand_button_style() -> void:
	expand_button.add_theme_font_size_override("font_size", 12)
	expand_button.add_theme_color_override("font_color", Tokens.COLOR_PAPER)


func _clear(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()
