extends UiPage
class_name CharacterPage

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")

const DialogueController = preload("res://scripts/ui/pages/character/character_dialogue_controller.gd")
const DetailController = preload("res://scripts/ui/pages/character/character_detail_controller.gd")
const DuelController = preload("res://scripts/ui/pages/character/character_duel_controller.gd")
const GiftController = preload("res://scripts/ui/pages/character/character_gift_controller.gd")

@onready var title_label: Label = %TitleLabel
@onready var close_button: Button = %CloseButton
@onready var dim: ColorRect = %Dim
@onready var npc_tab_bar: TabBar = %NpcTabBar
@onready var content_container: VBoxContainer = %ContentContainer

var _npc_id: String = "player_001"
var _is_player: bool = true
var _current_npc_tab: int = 0  # 0=对话互动, 1=详情
var _portrait_rect: TextureRect = null
var _model_rect: TextureRect = null
var duel_state: Dictionary = {}
var _force_interact: bool = false
var _wit_duel_timer_label: Label = null
var _wit_duel_remaining: float = 0.0
var _wit_duel_active: bool = false


func _ready() -> void:
	page_id = &"character"
	visible = false
	_apply_page_style()
	close_button.pressed.connect(func(): _play_ui_sound("ui_back"); close_requested.emit())
	npc_tab_bar.tab_changed.connect(_on_npc_tab_changed)


func _process(delta: float) -> void:
	if _wit_duel_active and _wit_duel_remaining > 0.0:
		_wit_duel_remaining -= delta
		if is_instance_valid(_wit_duel_timer_label):
			_wit_duel_timer_label.text = "剩余时间：%d秒" % maxi(0, ceili(_wit_duel_remaining))
		if _wit_duel_remaining <= 0.0:
			_wit_duel_active = false
			if not duel_state.get("finished", false):
				duel_state["finished"] = true
				World.change_npc_relation(duel_state.get("npc_id", ""), -4)
				_play_ui_sound("ui_back")
				if is_instance_valid(_wit_duel_timer_label):
					_wit_duel_timer_label.text = "时间耗尽，你输了！关系-4"


func on_show(context: Dictionary = {}) -> void:
	_cleanup_popups()
	_context = context.duplicate(true)
	_npc_id = String(context.get("npc_id", "player_001"))
	_is_player = _npc_id == "player_001"
	set_meta("_npc_id", _npc_id)
	set_meta("_is_player", _is_player)
	set_meta("_force_interact", _force_interact)
	_force_interact = false
	if context.has("force_interact"):
		_force_interact = context.get("force_interact", false)
	visible = true
	npc_tab_bar.visible = not _is_player
	if not _is_player:
		_current_npc_tab = int(context.get("tab", 0))
		npc_tab_bar.current_tab = _current_npc_tab
	refresh()
	_play_ui_sound("ui_open_panel")


func on_hide() -> void:
	visible = false
	_cleanup_popups()


func _cleanup_popups() -> void:
	var to_remove: Array = []
	for child in get_children():
		if child is ColorRect and child.name == "PopupDim":
			to_remove.append(child)
		elif child is PanelContainer and child.name == "PopupPanel":
			to_remove.append(child)
	for child in to_remove:
		remove_child(child)
		child.queue_free()


func refresh() -> void:
	if not is_node_ready():
		return
	var record: Dictionary = World.get_character_record(_npc_id)
	if record.is_empty():
		title_label.text = "角色"
		return
	title_label.text = String(record.get("name", "角色"))
	if _is_player:
		DetailController.show_detail_view(self, record)
	else:
		if _current_npc_tab == 0:
			DialogueController.show_dialogue_view(self, record)
		else:
			DetailController.show_detail_view(self, record)


func _on_npc_tab_changed(tab: int) -> void:
	_current_npc_tab = tab
	_play_ui_sound("ui_click")
	refresh()


# ============================================================
# NPC互动动作（被子控制器调用）
# ============================================================

func _npc_action(action_name: String) -> void:
	var npc: Dictionary = World.get_npc(_npc_id)
	match action_name:
		"对话":
			World.change_npc_relation(_npc_id, 1)
			action_requested.emit(&"notice", {"text": "%s与你交谈，关系略有提升。" % String(npc.get("name", "对方"))})
		"和好":
			World.change_npc_relation(_npc_id, 12)
			action_requested.emit(&"notice", {"text": "你主动向%s和好，关系提升。" % String(npc.get("name", "对方"))})
		"刺杀":
			World.change_npc_relation(_npc_id, -35)
			action_requested.emit(&"notice", {"text": "你对%s发动刺杀事件。正式战斗/暗杀判定稍后接入。" % String(npc.get("name", "对方"))})
		"劫掠":
			if not World.can_interact_with_npc(_npc_id):
				action_requested.emit(&"notice", {"text": "必须在NPC身边才能劫掠。"})
				return
			World.change_npc_relation(_npc_id, -18)
			action_requested.emit(&"notice", {"text": "你劫掠%s，关系下降。正式掉落与反击判定稍后接入。" % String(npc.get("name", "对方"))})
		"求婚":
			World.propose_marriage(_npc_id)
			refresh()
		"过户":
			action_requested.emit(&"notice", {"text": "你提出让%s过户到你的家族。正式判定稍后接入。" % String(npc.get("name", "对方"))})
		"招揽":
			action_requested.emit(&"notice", {"text": "你尝试招揽%s。正式判定稍后接入。" % String(npc.get("name", "对方"))})
		_:
			action_requested.emit(&"notice", {"text": "你对%s选择了%s。正式判定稍后接入。" % [String(npc.get("name", "对方")), action_name]})


func _locate_npc() -> void:
	action_requested.emit(&"locate_npc", {"npc_id": _npc_id})


func _invite_npc() -> void:
	if not World.can_interact_with_npc(_npc_id):
		action_requested.emit(&"notice", {"text": "必须在NPC身边才能邀请同行。"})
		return
	World.invite_npc_to_team(_npc_id)
	_play_ui_sound("ui_confirm_trade")
	refresh()


func _npc_role_option(option: String) -> void:
	if option == "产业蓝图构思":
		action_requested.emit(&"notice", {"text": "产业蓝图构思功能后续接入。"})
	elif option == "任命管家":
		_assign_steward()
	elif option == "撤换管家":
		_remove_steward()
	else:
		action_requested.emit(&"notice", {"text": "职位选项：%s。后续接入。" % option})


func _assign_steward() -> void:
	var npc: Dictionary = World.get_npc(_npc_id)
	var npc_family_id: String = String(npc.get("family_id", ""))
	var player_family: Dictionary = World.get_player_family()
	var player_family_id: String = String(player_family.get("id", ""))

	if npc_family_id != player_family_id:
		action_requested.emit(&"notice", {"text": "只能任命本家族成员为管家。"})
		return

	var current_steward_id = ""
	for fid in World.state.npcs.keys():
		var fnpc: Dictionary = World.get_npc(String(fid))
		if String(fnpc.get("role", "")) == "家族管家" and String(fnpc.get("family_id", "")) == player_family_id:
			current_steward_id = String(fid)
			break

	if current_steward_id != "":
		var old_steward: Dictionary = World.get_npc(current_steward_id)
		old_steward["role"] = "族民"
		if "管家" in old_steward.get("tags", []):
			old_steward["tags"].erase("管家")

	npc["role"] = "家族管家"
	if "管家" not in npc.get("tags", []):
		npc["tags"].append("管家")

	_play_ui_sound("ui_confirm_trade")
	action_requested.emit(&"notice", {"text": "已任命%s为家族管家。" % String(npc.get("name", _npc_id))})
	refresh()


func _remove_steward() -> void:
	var npc: Dictionary = World.get_npc(_npc_id)
	npc["role"] = "族民"
	if "管家" in npc.get("tags", []):
		npc["tags"].erase("管家")

	_play_ui_sound("ui_confirm_trade")
	action_requested.emit(&"notice", {"text": "已撤换%s的管家职位。" % String(npc.get("name", _npc_id))})
	refresh()


# ============================================================
# 辅助函数（被子控制器和本类共用）
# ============================================================

func _concept_text(name: String) -> String:
	var concepts = {
		"招揽": "招揽是尝试让NPC加入队伍、家族或阵营的标准事件。正式判定会读取关系、利益、家族立场、王国归属和AI对话承诺。",
		"过户": "过户是让NPC、资产、产业、村庄或城镇改变归属的标准事件。正式判定会关注合法性、价格、双方权力和见证人。",
		"求婚": "求婚是婚姻与联姻事件入口。它会影响夫妻关系、生育、家族外交和继承谱系。",
		"刺杀": "刺杀是高风险敌对事件。正式系统会读取仇恨、护卫、地点治安、情报暴露和失败反噬。",
		"和好": "和好是修复关系的标准事件。AI会判断道歉、赔偿、共同敌人和家族压力是否足以改变关系。",
		"切磋仙法": "切磋仙法属于修行事件，玩家为凡人时不可用。后续会读取境界、法术、灵根和法器。",
		"灵根": "灵根是角色感应、吸纳和转化天地灵气的先天资质。凡人也可以显示灵根字段，但只有通过灵根检测、仙门接触或修行事件后，灵根才会成为突破境界、学习仙术、使用法器和加入仙门的重要条件。",
	}
	return String(concepts.get(name, "该概念尚未补充说明。"))


func _apply_page_style() -> void:
	if title_label != null:
		title_label.add_theme_font_size_override("font_size", 28)
		title_label.add_theme_color_override("font_color", Tokens.COLOR_COPPER_BRIGHT)
	if close_button != null:
		close_button.add_theme_font_size_override("font_size", 14)


func _apply_btn_style(btn: Button) -> void:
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


func _clear(container: Node) -> void:
	for child in container.get_children():
		child.queue_free()


func _play_ui_sound(action_name: String) -> void:
	if Engine.has_singleton("AudioManager") or has_node("/root/AudioManager"):
		AudioManager.play(action_name)


# ============================================================
# 弹窗基础设施（被子控制器调用）
# ============================================================

func _create_popup(title_text: String, popup_size: Vector2 = Vector2(520, 400)) -> Dictionary:
	var dim_rect = ColorRect.new()
	dim_rect.name = "PopupDim"
	dim_rect.color = Color(0.035, 0.027, 0.021, 0.88)
	dim_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim_rect)

	var panel = PanelContainer.new()
	panel.name = "PopupPanel"
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	var parent_rect: Rect2 = Rect2(Vector2.ZERO, Vector2(800, 500))
	if get_parent() and get_parent() is Control:
		parent_rect = get_parent().get_global_rect()
	var max_w: float = parent_rect.size.x - 60
	var max_h: float = parent_rect.size.y - 60
	var final_size = Vector2(
		mini(popup_size.x, max_w),
		mini(popup_size.y, max_h)
	)
	panel.custom_minimum_size = final_size
	panel.offset_left = -final_size.x / 2
	panel.offset_right = final_size.x / 2
	panel.offset_top = -final_size.y / 2
	panel.offset_bottom = final_size.y / 2
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.13, 0.086, 0.059, 0.95)
	panel_style.border_color = Color(0.608, 0.427, 0.208, 1)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(6)
	panel.add_theme_stylebox_override("panel", panel_style)
	add_child(panel)

	var margin = MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 12)
	panel.add_child(margin)

	var scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(scroll)

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	vbox.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	scroll.add_child(vbox)

	var title = Label.new()
	title.text = title_text
	title.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	title.add_theme_font_size_override("font_size", 18)
	vbox.add_child(title)

	return {"dim": dim_rect, "panel": panel, "vbox": vbox, "margin": margin}


func _close_popup(popup_data: Dictionary) -> void:
	if popup_data.get("panel"):
		popup_data["panel"].queue_free()
	if popup_data.get("dim"):
		popup_data["dim"].queue_free()


func _popup_label(text: String) -> Label:
	var lbl = Label.new()
	lbl.text = text
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_color_override("font_color", Color(0.784, 0.722, 0.588, 1))
	lbl.add_theme_font_size_override("font_size", 14)
	return lbl


func _popup_copper_label(text: String) -> Label:
	var lbl = Label.new()
	lbl.text = text
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_color_override("font_color", Color(0.82, 0.604, 0.294, 1))
	lbl.add_theme_font_size_override("font_size", 14)
	return lbl
