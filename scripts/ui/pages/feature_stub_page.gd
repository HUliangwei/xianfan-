## 功能未接入/失败兜底页面
## 当功能无法正常打开时，统一显示此页面
extends UiPage
class_name FeatureStubPage

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const FeatureMetadataService = preload("res://scripts/foundation/feature/feature_metadata_service.gd")

var _is_developer_mode: bool = false
var _meta_service: FeatureMetadataService = null

@onready var title_label: RichTextLabel = %StubTitle
@onready var reason_label: RichTextLabel = %StubReason
@onready var detail_label: RichTextLabel = %StubDetail
@onready var info_panel: PanelContainer = %InfoPanel
@onready var info_label: RichTextLabel = %InfoLabel
@onready var debug_panel: PanelContainer = %DebugPanel
@onready var debug_info: RichTextLabel = %DebugInfo
@onready var back_button: Button = %BackButton


func _ready() -> void:
	page_id = &"feature_stub"
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_meta_service = FeatureMetadataService.new()
	if back_button != null:
		back_button.pressed.connect(func(): _play_ui_sound("ui_back"); close_requested.emit())


func on_show(context: Dictionary = {}) -> void:
	_context = context.duplicate(true)
	visible = true
	_play_ui_sound("ui_open_panel")
	_refresh_display()


func on_hide() -> void:
	visible = false


func refresh() -> void:
	_refresh_display()


func _refresh_display() -> void:
	if title_label == null:
		return

	var reason: String = _context.get("stub_reason", "功能访问失败")
	var detail: String = _context.get("stub_detail", "")
	var system_id: String = _context.get("stub_system_id", "")
	var feature_id: String = _context.get("stub_feature_id", "")
	var full_id: String = system_id + "." + feature_id if system_id != "" and feature_id != "" else ""

	# 查询元数据
	var meta: Dictionary = {}
	if full_id != "" and _meta_service != null:
		meta = _meta_service.get_metadata(full_id)

	# 检查是否在开发者模式
	_is_developer_mode = OS.is_debug_build() or _context.get("developer_mode", false)

	# 标题：使用元数据中的名称，或默认 reason
	var display_name: String = str(meta.get("display_name", meta.get("name", "")))
	if display_name != "":
		title_label.text = "[center]%s[/center]" % display_name
	else:
		title_label.text = "[center]%s[/center]" % reason

	# 副标题：full_id + 系统名
	var system_name: String = _system_display_name(system_id)
	var subtitle: String = ""
	if full_id != "":
		subtitle = "[center][color=#8f8676]%s[/color] ｜ %s[/center]" % [full_id, system_name]
	else:
		subtitle = "[center][color=#8f8676]%s[/color][/center]" % system_name
	if reason_label != null:
		reason_label.text = subtitle
	else:
		detail_label.text = subtitle

	# 详情面板
	if info_panel != null and info_label != null:
		var info_text := ""
		info_text += "[b]失败原因：[/b][color=#9f4638]%s[/color]\n" % reason
		if detail != "":
			info_text += "[b]详细信息：[/b]%s\n" % detail

		# implemented 状态
		var implemented: bool = bool(meta.get("implemented", false))
		var impl_text: String = "已接入" if implemented else "尚未接入"
		var impl_color: String = "#8fd17f" if implemented else "#9f4638"
		info_text += "[b]实现状态：[/b][color=%s]%s[/color]\n" % [impl_color, impl_text]

		# required_context
		var required: Array = _context.get("stub_required_context", meta.get("required_context", []))
		if not required.is_empty():
			info_text += "[b]必需参数：[/b][color=#ffcc00]%s[/color]\n" % ", ".join(required)

		# entry_sources
		var entry_sources: Array = meta.get("entry_sources", [])
		if not entry_sources.is_empty():
			info_text += "[b]入口来源：[/b]%s\n" % ", ".join(entry_sources)

		# 当前 context
		var current_ctx: Dictionary = _context.get("original_context", {})
		if not current_ctx.is_empty():
			info_text += "[b]当前参数：[/b]%s\n" % str(current_ctx)

		info_label.text = info_text
		info_panel.visible = true

	# 调试面板
	if debug_panel != null:
		debug_panel.visible = _is_developer_mode

	if _is_developer_mode and debug_info != null:
		var debug_text: String = ""
		debug_text += "[color=#aaaaaa]=== FeatureStub 调试信息 ===[/color]\n"
		debug_text += "system_id: [color=#ffcc00]%s[/color]\n" % system_id
		debug_text += "feature_id: [color=#ffcc00]%s[/color]\n" % feature_id
		debug_text += "full_id: [color=#ffcc00]%s[/color]\n" % full_id
		debug_text += "page_id: [color=#ffcc00]%s[/color]\n" % _context.get("stub_page_id", "")

		var required: Array = _context.get("stub_required_context", [])
		if not required.is_empty():
			debug_text += "required_context: [color=#ffcc00]%s[/color]\n" % ", ".join(required)

		var received: Array = _context.get("stub_received_context_keys", [])
		if not received.is_empty():
			debug_text += "received_context_keys: [color=#ffcc00]%s[/color]\n" % ", ".join(received)

		var permission: String = _context.get("stub_permission_rule", "")
		if permission != "":
			debug_text += "permission_rule: [color=#ffcc00]%s[/color]\n" % permission

		if not meta.is_empty():
			debug_text += "\n[color=#aaaaaa]=== feature.json 元数据 ===[/color]\n"
			for key in ["name", "display_name", "description", "implementation_status", "visible_in_concept", "visible_to_player"]:
				if meta.has(key):
					debug_text += "%s: [color=#ffcc00]%s[/color]\n" % [key, str(meta.get(key, ""))]

		debug_info.text = debug_text


func _system_display_name(system_id: String) -> String:
	match system_id:
		"system":
			return "基础系统"
		"economy":
			return "经济系统"
		"military":
			return "军事系统"
		"character":
			return "角色系统"
		"location":
			return "地点系统"
		"family":
			return "家族系统"
		"kingdom":
			return "王国系统"
		"intel":
			return "情报系统"
		"incubator":
			return "孵化器系统"
		"companions":
			return "宠物系统"
		"":
			return "未知系统"
		_:
			return system_id


func _on_back_button_pressed() -> void:
	_play_ui_sound("ui_back")
	close_requested.emit()


func _play_ui_sound(action_name: String) -> void:
	if Engine.has_singleton("AudioManager") or has_node("/root/AudioManager"):
		AudioManager.play(action_name)
