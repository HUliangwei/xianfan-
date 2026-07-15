extends UiPage
class_name PalaceScenePage

const PalaceSceneService = preload("res://scripts/location/palace_scene_service.gd")

var _location_id: String = ""
var _kingdom_id: String = ""
var _selected_npc_id: String = ""
var _dialogue_text: String = "殿中肃然。"


func _ready() -> void:
	page_id = &"palace_scene"
	cache_policy = CachePolicy.NO_CACHE


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	set_meta("context", _context)
	_location_id = String(context.get("location_id", ""))
	_kingdom_id = String(context.get("kingdom_id", ""))
	visible = true
	refresh()


func on_hide() -> void:
	visible = false
	remove_meta("context")


func refresh() -> void:
	_clear_children(self)
	var ctx: Dictionary = PalaceSceneService.build_palace_context(_location_id, _kingdom_id)
	if not bool(ctx.get("is_capital", false)):
		_render_not_capital(ctx)
		return
	var root: VBoxContainer = VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 10)
	add_child(root)
	root.add_child(_make_label("%s王宫" % String(ctx.get("kingdom_name", _kingdom_id)), 22, Color(0.9, 0.76, 0.48, 1)))
	var body: HBoxContainer = HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 10)
	root.add_child(body)
	body.add_child(_official_panel("文官", ctx.get("civil_officials", []), String(ctx.get("capital_location_id", _location_id))))
	body.add_child(_corridor_panel())
	body.add_child(_official_panel("武官", ctx.get("military_officials", []), String(ctx.get("capital_location_id", _location_id))))
	root.add_child(_command_panel(ctx))


func _render_not_capital(ctx: Dictionary) -> void:
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel: PanelContainer = _make_panel()
	center.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(_make_label("此地不是王国首都，不能进入王宫。", 18, Color(0.9, 0.76, 0.48, 1)))
	box.add_child(_make_label("首都：%s" % String(ctx.get("capital_location_id", "无")), 14, Color("c8b896")))
	var back_btn: Button = Button.new()
	back_btn.text = "返回地点"
	back_btn.pressed.connect(_return_to_location_scene)
	box.add_child(back_btn)


func _official_panel(title: String, slots: Array, capital_location_id: String) -> Control:
	var panel: PanelContainer = _make_panel()
	panel.custom_minimum_size = Vector2(260, 0)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(_make_label(title, 18, Color(0.82, 0.604, 0.294, 1)))
	for slot in slots:
		if slot is Dictionary:
			var btn: Button = Button.new()
			var status_text: String = "（未到）"
			if bool(slot.get("at_capital", false)):
				status_text = "（在殿）"
			btn.text = "%s｜%s%s" % [
				String(slot.get("title", "")),
				String(slot.get("npc_name", "空缺")),
				status_text,
			]
			btn.disabled = not bool(slot.get("enabled", false))
			var npc_id: String = String(slot.get("npc_id", ""))
			btn.pressed.connect(func():
				_selected_npc_id = npc_id
				_dialogue_text = "正在与%s奏对。" % String(slot.get("npc_name", npc_id))
				refresh()
			)
			box.add_child(btn)
	return panel


func _corridor_panel() -> Control:
	var panel: PanelContainer = _make_panel()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var box: VBoxContainer = VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	box.add_child(_make_label("中庭过道", 18, Color(0.82, 0.604, 0.294, 1)))
	var npc_name: String = "暂无宣见 NPC"
	if _selected_npc_id != "":
		var npc: Dictionary = World.get_npc(_selected_npc_id)
		npc_name = String(npc.get("name", _selected_npc_id))
	box.add_child(_make_label(npc_name, 20, Color("c8b896")))
	var dialogue: Label = _make_label(_dialogue_text, 14, Color("c8b896"))
	dialogue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(dialogue)
	return panel


func _command_panel(ctx: Dictionary) -> Control:
	var panel: PanelContainer = _make_panel()
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	panel.add_child(row)
	_add_command(row, "准奏", func():
		_dialogue_text = "已准奏。"
		refresh()
	)
	_add_command(row, "启奏", func():
		_dialogue_text = "启奏事项暂以文本占位。"
		refresh()
	)
	_add_command(row, "不准", func():
		_dialogue_text = "已驳回。"
		refresh()
	)
	_add_command(row, "任免", func():
		action_requested.emit(&"kingdom.info", {"kingdom_id": _kingdom_id})
	)
	_add_command(row, "问国", func():
		action_requested.emit(&"kingdom.info", {"kingdom_id": _kingdom_id})
	)
	_add_command(row, "召回", func():
		var result: Dictionary = PalaceSceneService.recall_official(_selected_npc_id, String(ctx.get("capital_location_id", _location_id)))
		_dialogue_text = String(result.get("message", "未选择官员。"))
		refresh()
	)
	_add_command(row, "宣见", func():
		var result: Dictionary = PalaceSceneService.summon_npc(_selected_npc_id, String(ctx.get("capital_location_id", _location_id)))
		_dialogue_text = String(result.get("message", "未选择 NPC。"))
		refresh()
	)
	_add_command(row, "国库", func():
		action_requested.emit(&"kingdom.info", {"kingdom_id": _kingdom_id, "tab": "warehouse"})
	)
	_add_command(row, "返回", func():
		_return_to_location_scene()
	)
	return panel


func _return_to_location_scene() -> void:
	close_requested.emit()


func _add_command(parent: Control, text: String, callback: Callable) -> void:
	var btn: Button = Button.new()
	btn.text = text
	btn.pressed.connect(callback)
	parent.add_child(btn)


func _make_panel() -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = Color(0.10, 0.07, 0.05, 0.94)
	style.border_color = Color(0.58, 0.40, 0.20, 0.8)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 14.0
	style.content_margin_top = 12.0
	style.content_margin_right = 14.0
	style.content_margin_bottom = 12.0
	panel.add_theme_stylebox_override("panel", style)
	return panel


func _make_label(text: String, size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


func _clear_children(node: Node) -> void:
	for child in node.get_children():
		child.queue_free()
