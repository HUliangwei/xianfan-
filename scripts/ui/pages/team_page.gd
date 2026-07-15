extends UiPage
class_name TeamPage

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const ExpandableEntry = preload("res://scripts/ui/components/expandable_entry.gd")

const EQUIP_SLOT_NAMES := {"weapon": "武器", "armor": "防具", "mount": "坐骑", "accessory": "饰品"}

@onready var title_label: Label = %TitleLabel
@onready var close_button: Button = %CloseButton
@onready var left_panel: VBoxContainer = %LeftPanel
@onready var right_panel: VBoxContainer = %RightPanel
@onready var member_list: VBoxContainer = %MemberList
@onready var train_button: Button = %TrainButton
@onready var dim: ColorRect = %Dim
@onready var model_container: VBoxContainer = %ModelContainer
@onready var equip_container: VBoxContainer = %EquipContainer
@onready var detail_button: Button = %DetailButton

var _selected_entry: ExpandableEntry = null
var _selected_type: String = ""  # "player", "npc", "soldier"
var _selected_data: Dictionary = {}
var _model_rect: TextureRect = null


func _ready() -> void:
	page_id = &"team"
	visible = false
	_apply_page_style()
	close_button.pressed.connect(func(): _play_ui_sound("ui_back"); close_requested.emit())
	train_button.pressed.connect(_on_train)
	detail_button.pressed.connect(_on_detail)
	_init_model()


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	visible = true
	refresh()
	_play_ui_sound("ui_open_panel")


func on_hide() -> void:
	visible = false


func refresh() -> void:
	if not is_node_ready():
		return
	title_label.text = "队伍"
	_refresh_member_list()
	if _selected_entry == null:
		_select_first_entry()


func _apply_page_style() -> void:
	if title_label != null:
		title_label.add_theme_font_size_override("font_size", 28)
		title_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	if close_button != null:
		close_button.add_theme_font_size_override("font_size", 14)


func _init_model() -> void:
	_model_rect = TextureRect.new()
	_model_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_model_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_model_rect.custom_minimum_size = Vector2(160, 240)
	_model_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_model_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	model_container.add_child(_model_rect)


func _refresh_member_list() -> void:
	_clear(member_list)

	# 玩家条目
	var player_npc: Dictionary = World.get_npc("player_001")
	_add_member_entry("player", {
		"name": String(player_npc.get("name", "玩家")),
		"npc_id": "player_001"
	}, member_list)

	# NPC随从条目
	for npc_id in World.state.followers:
		var npc: Dictionary = World.get_npc(String(npc_id))
		_add_member_entry("npc", {
			"name": String(npc.get("name", npc_id)),
			"role": String(npc.get("role", "")),
			"relation_to_player": int(npc.get("relation_to_player", 0)),
			"npc_id": npc_id
		}, member_list)

	# 士兵条目
	var summary: Dictionary = World.get_player_soldier_summary()
	for type_id in summary.keys():
		var t: Dictionary = World.get_soldier_type(String(type_id))
		_add_member_entry("soldier", {
			"name": String(t.get("name", type_id)),
			"count": int(summary[type_id]),
			"type_id": type_id,
			"tier": int(t.get("tier", 0)),
			"hp": int(t.get("hp", 0)),
			"martial": int(t.get("martial", 0)),
			"salary": int(t.get("salary", 0)),
			"food": int(t.get("food", 0)),
			"can_upgrade_to": t.get("can_upgrade_to", [])
		}, member_list)


func _add_member_entry(type: String, data: Dictionary, parent: Control) -> void:
	var entry_scene = load("res://scenes/ui/components/expandable_entry.tscn") as PackedScene
	var entry: ExpandableEntry = entry_scene.instantiate() as ExpandableEntry
	entry.name = String(data.get("name", "未知"))

	# Header 内容
	var icon = TextureRect.new()
	icon.custom_minimum_size = Vector2(24, 24)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_SCALE
	match type:
		"player":
			if ResourceLoader.exists("res://assets/ui/icons/player.png"):
				icon.texture = load("res://assets/ui/icons/player.png")
		"npc":
			if ResourceLoader.exists("res://assets/ui/icons/npc.png"):
				icon.texture = load("res://assets/ui/icons/npc.png")
		"soldier":
			if ResourceLoader.exists("res://assets/ui/icons/soldier.png"):
				icon.texture = load("res://assets/ui/icons/soldier.png")

	var header_label = Label.new()
	header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_label.add_theme_color_override("font_color", Color("c8b896"))
	header_label.add_theme_font_size_override("font_size", 14)

	match type:
		"player":
			header_label.text = String(data.get("name", "玩家"))
			entry.set_expandable(false)
		"npc":
			header_label.text = "%s｜%s｜关系%d" % [
				String(data.get("name", "NPC")),
				String(data.get("role", "")),
				int(data.get("relation_to_player", 0))
			]
		"soldier":
			var count: int = int(data.get("count", 0))
			header_label.text = "%s" % String(data.get("name", "士兵"))
			var count_label = Label.new()
			count_label.text = "×%d" % count
			count_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
			count_label.add_theme_font_size_override("font_size", 14)
			entry.set_header([icon, header_label, count_label])
			# 士兵展开内容
			_build_soldier_detail(entry, data)
			# 点击选中
			entry.header_clicked.connect(func(e): _on_entry_selected(e, type, data))
			parent.add_child(entry)
			return

	entry.set_header([icon, header_label])

	# NPC展开内容
	if type == "npc":
		var npc_id: String = String(data.get("npc_id", ""))
		var talk_btn = _make_button("对话")
		talk_btn.pressed.connect(func():
			_play_ui_sound("ui_click")
			action_requested.emit(&"character", {"npc_id": npc_id})
		)
		entry.add_detail(talk_btn)
		var leave_btn = _make_button("分开")
		leave_btn.pressed.connect(func():
			_play_ui_sound("ui_back")
			action_requested.emit(&"notice", {"text": "分开功能后续接入。"})
		)
		entry.add_detail(leave_btn)

	# 点击选中
	entry.header_clicked.connect(func(e): _on_entry_selected(e, type, data))
	parent.add_child(entry)


func _build_soldier_detail(entry: ExpandableEntry, data: Dictionary) -> void:
	# 解散滑条
	var slider_label = Label.new()
	slider_label.text = "解散数量"
	slider_label.add_theme_color_override("font_color", Color("c8b896"))
	slider_label.add_theme_font_size_override("font_size", 13)
	entry.add_detail(slider_label)

	var slider = HSlider.new()
	slider.max_value = int(data.get("count", 0))
	slider.value = 0
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	entry.add_detail(slider)

	var slider_value = Label.new()
	slider_value.text = "0"
	slider_value.add_theme_color_override("font_color", Color("c8b896"))
	slider_value.add_theme_font_size_override("font_size", 13)
	slider.value_changed.connect(func(v): slider_value.text = str(int(v)))
	entry.add_detail(slider_value)

	var dismiss_btn = _make_button("解散")
	dismiss_btn.pressed.connect(func():
		_play_ui_sound("ui_back")
		action_requested.emit(&"notice", {"text": "解散功能后续接入。"})
	)
	entry.add_detail(dismiss_btn)

	# 进化选项
	for next_id in data.get("can_upgrade_to", []):
		var next_name: String = String(next_id)
		var upgrade_btn = _make_button("进化为 %s" % next_name)
		upgrade_btn.pressed.connect(func():
			World.upgrade_soldiers(String(data.get("type_id", "")), next_id, 5)
			_play_ui_sound("ui_confirm_trade")
			refresh()
		)
		entry.add_detail(upgrade_btn)


func _select_first_entry() -> void:
	if member_list.get_child_count() > 0:
		var first = member_list.get_child(0)
		if first is ExpandableEntry:
			_on_entry_selected(first, "player", {"npc_id": "player_001"})


func _on_entry_selected(entry: ExpandableEntry, type: String, data: Dictionary) -> void:
	_selected_entry = entry
	_selected_type = type
	_selected_data = data
	_update_left_panel()


func _update_left_panel() -> void:
	match _selected_type:
		"player":
			_update_model("player_001")
			_update_equipment(World.get_equipment())
			detail_button.text = "玩家详情"
		"npc":
			var npc_id: String = String(_selected_data.get("npc_id", ""))
			_update_model(npc_id)
			var npc: Dictionary = World.get_npc(npc_id)
			_update_equipment(npc.get("equipment", {}))
			detail_button.text = "角色详情"
		"soldier":
			_update_model("")
			_clear(equip_container)
			detail_button.text = "兵种详情"


func _update_model(npc_id: String) -> void:
	if _model_rect == null:
		return
	if npc_id == "":
		_model_rect.texture = null
		return
	var model_path = _get_npc_model_path(npc_id)
	if model_path != "" and ResourceLoader.exists(model_path):
		_model_rect.texture = load(model_path)
	else:
		var fallback = "res://assets/ui/icons/player.png"
		if ResourceLoader.exists(fallback):
			_model_rect.texture = load(fallback)


func _get_npc_model_path(npc_id: String) -> String:
	var npc: Dictionary = World.get_npc(npc_id)
	var sprite_id: String = String(npc.get("character_sprite_id", ""))
	if sprite_id != "":
		var model: String = World.get_character_model_path(sprite_id)
		if model != "" and ResourceLoader.exists(model):
			return model
	var custom_sprites = npc.get("custom_sprites", {})
	if custom_sprites is Dictionary:
		var idle: String = String(custom_sprites.get("idle", ""))
		if idle != "" and ResourceLoader.exists(idle):
			return idle
	var configured: String = String(npc.get("model_2d", ""))
	if configured != "" and ResourceLoader.exists(configured):
		return configured
	var model_path: String = String(npc.get("model", ""))
	if model_path != "" and ResourceLoader.exists(model_path):
		return model_path
	var role: String = String(npc.get("role", ""))
	if role.contains("道人") or role.contains("散修") or role.contains("仙门"):
		return "res://assets/models2d/characters/extracted/taoist-qingpao/prop.png"
	if String(npc.get("gender", "")) == "女":
		return "res://assets/models2d/characters/extracted/generic-female/prop.png"
	return "res://assets/models2d/characters/extracted/generic-male/prop.png"


func _update_equipment(equipment: Dictionary) -> void:
	_clear(equip_container)
	var grid = GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	equip_container.add_child(grid)
	for slot_name in ["weapon", "armor", "mount", "accessory"]:
		var slot_label = Label.new()
		slot_label.text = String(EQUIP_SLOT_NAMES.get(slot_name, slot_name))
		slot_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		slot_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
		slot_label.add_theme_font_size_override("font_size", 11)
		grid.add_child(slot_label)

		var item_id: String = String(equipment.get(slot_name, ""))
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(48, 48)
		btn.flat = true
		if item_id != "":
			var item: Dictionary = World.get_item(item_id)
			btn.text = String(item.get("name", item_id))
		else:
			btn.text = "空"
			btn.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4, 1))
		var style = StyleBoxFlat.new()
		style.bg_color = Color(0.208, 0.133, 0.086, 0.7)
		style.border_color = Color(0.463, 0.314, 0.169, 0.6)
		style.set_border_width_all(1)
		style.set_corner_radius_all(4)
		btn.add_theme_stylebox_override("normal", style)
		grid.add_child(btn)


func _on_detail() -> void:
	if _selected_entry == null:
		return
	match _selected_type:
		"player":
			_play_ui_sound("ui_open_panel")
			action_requested.emit(&"character", {"npc_id": "player_001", "is_player": true})
		"npc":
			_play_ui_sound("ui_open_panel")
			action_requested.emit(&"character", {"npc_id": _selected_data.get("npc_id", "")})
		"soldier":
			_play_ui_sound("ui_open_panel")
			pass


func _on_train() -> void:
	_play_ui_sound("ui_click")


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
