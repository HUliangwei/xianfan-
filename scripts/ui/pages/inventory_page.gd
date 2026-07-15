extends UiPage
class_name InventoryPage

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")

const EQUIP_SLOT_NAMES := {"weapon": "武器", "armor": "防具", "mount": "坐骑", "accessory": "饰品"}

@onready var title_label: Label = %TitleLabel
@onready var close_button: Button = %CloseButton
@onready var money_label: Label = %MoneyLabel
@onready var weight_label: Label = %WeightLabel
@onready var discard_panel: VBoxContainer = %DiscardPanel
@onready var equip_panel: VBoxContainer = %EquipPanel
@onready var model_container: VBoxContainer = %ModelContainer
@onready var char_name_label: Label = %CharNameLabel
@onready var prev_char_btn: Button = %PrevCharButton
@onready var next_char_btn: Button = %NextCharButton
@onready var backpack_list: VBoxContainer = %BackpackList
@onready var backpack_scroll: ScrollContainer = %BackpackScroll
@onready var dim: ColorRect = %Dim

var _pending_discard: Dictionary = {}
var _char_list: Array[Dictionary] = []
var _char_index: int = 0
var _model_rect: TextureRect = null


func _ready() -> void:
	page_id = &"inventory"
	visible = false
	_apply_page_style()
	close_button.pressed.connect(func(): _play_ui_sound("ui_back"); close_requested.emit())
	prev_char_btn.pressed.connect(_on_prev_char)
	next_char_btn.pressed.connect(_on_next_char)
	_init_model()


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	visible = true
	_build_char_list()
	_char_index = 0
	refresh()
	_play_ui_sound("ui_open_panel")


func on_hide() -> void:
	visible = false


func refresh() -> void:
	if not is_node_ready():
		return
	title_label.text = "背包"
	money_label.text = "金币：%d" % World.get_player_carried_money()
	weight_label.text = "负重 %.1f / %.1f" % [World.get_inventory_weight(), World.get_max_carry_weight()]
	_refresh_discard_panel()
	_refresh_equip_panel()
	_refresh_backpack_list()


func _apply_page_style() -> void:
	if title_label != null:
		title_label.add_theme_font_size_override("font_size", 28)
		title_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	if close_button != null:
		close_button.add_theme_font_size_override("font_size", 14)
	if money_label != null:
		money_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		money_label.add_theme_font_size_override("font_size", 14)
	if weight_label != null:
		weight_label.add_theme_color_override("font_color", Color("c8b896"))
		weight_label.add_theme_font_size_override("font_size", 13)
	if char_name_label != null:
		char_name_label.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
		char_name_label.add_theme_font_size_override("font_size", 15)


func _init_model() -> void:
	_model_rect = TextureRect.new()
	_model_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_model_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_model_rect.custom_minimum_size = Vector2(120, 180)
	_model_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_model_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	model_container.add_child(_model_rect)


func _build_char_list() -> void:
	_char_list.clear()
	# 玩家
	var player_npc: Dictionary = World.get_npc("player_001")
	_char_list.append({"npc_id": "player_001", "name": String(player_npc.get("name", "玩家")), "is_player": true})
	# 同行NPC
	for npc_id in World.state.followers:
		var npc: Dictionary = World.get_npc(String(npc_id))
		_char_list.append({"npc_id": String(npc_id), "name": String(npc.get("name", npc_id)), "is_player": false})


func _on_prev_char() -> void:
	if _char_list.size() <= 1:
		return
	_play_ui_sound("ui_click")
	_char_index = (_char_index - 1 + _char_list.size()) % _char_list.size()
	_refresh_equip_panel()


func _on_next_char() -> void:
	if _char_list.size() <= 1:
		return
	_play_ui_sound("ui_click")
	_char_index = (_char_index + 1) % _char_list.size()
	_refresh_equip_panel()


func _get_current_char() -> Dictionary:
	if _char_list.is_empty():
		return {}
	return _char_list[_char_index]


func _get_current_equipment() -> Dictionary:
	var char_data: Dictionary = _get_current_char()
	if char_data.get("is_player", false):
		return World.get_equipment()
	var npc: Dictionary = World.get_npc(String(char_data.get("npc_id", "")))
	return npc.get("equipment", {})


func _refresh_discard_panel() -> void:
	_clear(discard_panel)
	if _pending_discard.is_empty():
		var label = Label.new()
		label.text = "待丢弃：无"
		label.add_theme_color_override("font_color", Color("c8b896"))
		label.add_theme_font_size_override("font_size", 13)
		discard_panel.add_child(label)
	else:
		for item_id in _pending_discard:
			var item: Dictionary = World.get_item(String(item_id))
			var label = Label.new()
			label.text = "%s × %d" % [String(item.get("name", item_id)), int(_pending_discard[item_id])]
			label.add_theme_color_override("font_color", Color("c8b896"))
			label.add_theme_font_size_override("font_size", 13)
			discard_panel.add_child(label)
	var btn_row = HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 6)
	discard_panel.add_child(btn_row)
	var confirm_btn = Button.new()
	confirm_btn.text = "确定丢弃"
	confirm_btn.pressed.connect(_on_confirm_discard)
	_apply_btn_style(confirm_btn)
	btn_row.add_child(confirm_btn)
	var cancel_btn = Button.new()
	cancel_btn.text = "取消丢弃"
	cancel_btn.pressed.connect(_on_cancel_discard)
	_apply_btn_style(cancel_btn)
	btn_row.add_child(cancel_btn)


func _refresh_equip_panel() -> void:
	_clear(equip_panel)
	var char_data: Dictionary = _get_current_char()
	char_name_label.text = String(char_data.get("name", ""))
	_update_model(String(char_data.get("npc_id", "")))

	var equipment: Dictionary = _get_current_equipment()
	for slot_name in ["weapon", "armor", "mount", "accessory"]:
		var item_id: String = String(equipment.get(slot_name, ""))
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		equip_panel.add_child(row)

		# 装备图标
		var icon_btn = Button.new()
		icon_btn.custom_minimum_size = Vector2(36, 36)
		icon_btn.flat = true
		if item_id != "":
			var icon_path = "res://assets/items/" + item_id + ".png"
			if ResourceLoader.exists(icon_path):
				icon_btn.icon = load(icon_path)
				icon_btn.expand_icon = true
			else:
				icon_btn.text = "◆"
		else:
			icon_btn.text = "○"
			icon_btn.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4, 1))
		var icon_style = StyleBoxFlat.new()
		icon_style.bg_color = Color(0.208, 0.133, 0.086, 0.7)
		icon_style.border_color = Color(0.463, 0.314, 0.169, 0.6)
		icon_style.set_border_width_all(1)
		icon_style.set_corner_radius_all(4)
		icon_btn.add_theme_stylebox_override("normal", icon_style)
		row.add_child(icon_btn)

		# 槽位名
		var slot_label = Label.new()
		slot_label.text = String(EQUIP_SLOT_NAMES.get(slot_name, slot_name))
		slot_label.custom_minimum_size = Vector2(36, 0)
		slot_label.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
		slot_label.add_theme_font_size_override("font_size", 13)
		row.add_child(slot_label)

		if item_id != "":
			var item: Dictionary = World.get_item(item_id)
			var item_label = Label.new()
			item_label.text = String(item.get("name", item_id))
			item_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			item_label.add_theme_color_override("font_color", Color("c8b896"))
			item_label.add_theme_font_size_override("font_size", 13)
			row.add_child(item_label)
			# 卸载按钮
			var unequip_btn = Button.new()
			unequip_btn.text = "卸下"
			unequip_btn.pressed.connect(_on_unequip.bind(slot_name))
			_apply_btn_style(unequip_btn)
			row.add_child(unequip_btn)
		else:
			var empty_label = Label.new()
			empty_label.text = "空"
			empty_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			empty_label.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4, 1))
			empty_label.add_theme_font_size_override("font_size", 13)
			row.add_child(empty_label)


func _update_model(npc_id: String) -> void:
	if _model_rect == null or npc_id == "":
		if _model_rect != null:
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


func _refresh_backpack_list() -> void:
	_clear(backpack_list)
	var inventory: Dictionary = World.get_inventory()
	for item_id in inventory.keys():
		var count: int = int(inventory[item_id])
		if count <= 0:
			continue
		_add_item_row(String(item_id), count)


func _add_item_row(item_id: String, count: int) -> void:
	var item: Dictionary = World.get_item(item_id)
	var row = PanelContainer.new()
	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_bottom", 4)
	row.add_child(margin)
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	margin.add_child(hbox)

	var name_label = Label.new()
	name_label.text = "%s × %d" % [String(item.get("name", item_id)), count]
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.add_theme_color_override("font_color", Color("c8b896"))
	name_label.add_theme_font_size_override("font_size", 14)
	hbox.add_child(name_label)

	var weight_label = Label.new()
	weight_label.text = "单重%.1f" % float(item.get("weight", 0.0))
	weight_label.custom_minimum_size = Vector2(56, 0)
	weight_label.add_theme_color_override("font_color", Color(0.6, 0.55, 0.48, 1))
	weight_label.add_theme_font_size_override("font_size", 12)
	hbox.add_child(weight_label)

	var slider = HSlider.new()
	slider.min_value = 1
	slider.max_value = max(1, count)
	slider.value = 1
	slider.custom_minimum_size = Vector2(60, 0)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(func(_v): _play_ui_sound("market_slider_tick"))
	hbox.add_child(slider)

	var discard_btn = Button.new()
	discard_btn.text = "丢弃"
	discard_btn.pressed.connect(_on_discard.bind(item_id, slider))
	_apply_btn_style(discard_btn)
	hbox.add_child(discard_btn)

	var equip_slot: String = String(item.get("equip_slot", ""))
	if equip_slot != "":
		var equip_btn = Button.new()
		equip_btn.text = "装备"
		equip_btn.pressed.connect(_on_equip.bind(item_id))
		_apply_btn_style(equip_btn)
		hbox.add_child(equip_btn)

	var detail_btn = Button.new()
	detail_btn.text = "详情"
	detail_btn.pressed.connect(_on_item_detail.bind(item_id))
	_apply_btn_style(detail_btn)
	hbox.add_child(detail_btn)

	backpack_list.add_child(row)


func _on_discard(item_id: String, slider: HSlider) -> void:
	var available: int = int(World.get_inventory().get(item_id, 0)) - int(_pending_discard.get(item_id, 0))
	var count: int = min(max(0, int(slider.value)), max(0, available))
	if count <= 0:
		_play_ui_sound("ui_error")
		return
	_pending_discard[item_id] = int(_pending_discard.get(item_id, 0)) + count
	_play_ui_sound("ui_confirm_trade")
	refresh()


func _on_confirm_discard() -> void:
	for item_id in _pending_discard:
		World.discard_item(String(item_id), int(_pending_discard[item_id]))
	_pending_discard.clear()
	_play_ui_sound("ui_confirm_trade")
	refresh()


func _on_cancel_discard() -> void:
	_pending_discard.clear()
	refresh()


func _on_equip(item_id: String) -> void:
	World.equip_item(item_id)
	_play_ui_sound("ui_confirm_trade")
	refresh()


func _on_unequip(slot_name: String) -> void:
	var char_data: Dictionary = _get_current_char()
	if char_data.get("is_player", false):
		World.unequip_item(slot_name)
	else:
		var npc_id: String = String(char_data.get("npc_id", ""))
		var npc: Dictionary = World.get_npc(npc_id)
		var item_id: String = String(npc.get("equipment", {}).get(slot_name, ""))
		if item_id != "":
			npc["equipment"][slot_name] = ""
			World.state.inventory[item_id] = int(World.state.inventory.get(item_id, 0)) + 1
	_play_ui_sound("ui_confirm_trade")
	refresh()


func _on_item_detail(item_id: String) -> void:
	_play_ui_sound("ui_open_panel")
	action_requested.emit(&"item_detail", {"item_id": item_id})


func _apply_btn_style(btn: Button) -> void:
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.208, 0.133, 0.086, 0.9)
	style.border_color = Color(0.463, 0.314, 0.169, 1)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 10.0
	style.content_margin_top = 6.0
	style.content_margin_right = 10.0
	style.content_margin_bottom = 6.0
	btn.add_theme_stylebox_override("normal", style)
	var hover = StyleBoxFlat.new()
	hover.bg_color = Color(0.286, 0.188, 0.114, 0.95)
	hover.border_color = Color(0.82, 0.604, 0.294, 1)
	hover.set_border_width_all(1)
	hover.set_corner_radius_all(4)
	hover.content_margin_left = 10.0
	hover.content_margin_top = 6.0
	hover.content_margin_right = 10.0
	hover.content_margin_bottom = 6.0
	btn.add_theme_stylebox_override("hover", hover)


func _clear(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()


func _play_ui_sound(action_name: String) -> void:
	if Engine.has_singleton("AudioManager") or has_node("/root/AudioManager"):
		AudioManager.play(action_name)
