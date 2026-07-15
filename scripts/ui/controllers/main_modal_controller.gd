# Auto-split from main_screen.gd.
#
# Design rule:
# - main_screen.gd remains the public router/facade.
# - Controller methods are static and receive `ctx`, the MainScreen instance.
# - This keeps existing callbacks and external calls compatible while reducing file size.

const UiThemeFactory = preload("res://scripts/ui/theme/ui_theme_factory.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiKit = preload("res://scripts/ui/components/ui_kit.gd")
const SceneEntryCard = preload("res://scripts/ui/components/scene_entry_card.gd")
const LedgerShell = preload("res://scripts/ui/components/ledger_shell.gd")
const ArtResolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const FormatUtils = preload("res://scripts/ui/helpers/format_utils.gd")
const UiHelpers = preload("res://scripts/ui/helpers/ui_helpers.gd")


static func _show_modal(ctx, title, push_previous = true):
	var entering_sub_modal = not ctx.modal_state.restoring and not ctx.modal_state.using_sub and ctx.modal_layer.visible and ctx.main_modal_title != null and String(ctx.main_modal_title.text) == "酒馆" and String(title) != "酒馆"
	if entering_sub_modal:
		ctx.modal_state.using_sub = true
		ctx.modal_title = ctx.sub_modal_title
		ctx.modal_body = ctx.sub_modal_body
	elif not ctx.modal_state.using_sub:
		ctx.modal_title = ctx.main_modal_title
		ctx.modal_body = ctx.main_modal_body
	if push_previous and not entering_sub_modal and not ctx.modal_state.restoring and ctx.modal_layer.visible and String(ctx.modal_title.text) != String(title) and ctx.modal_state.current_restore.is_valid():
		ctx.modal_state.return_stack.append(ctx.modal_state.current_restore)
	ctx._clear_children(ctx.modal_body)
	ctx.modal_title.text = title
	ctx.modal_state.current_restore = Callable()
	if ctx.modal_state.using_sub:
		ctx.sub_modal_layer.visible = true
		ctx.sub_modal_layer.move_to_front()
	elif title == "酒馆":
		ctx.modal_layer.offset_left = 0
		ctx.modal_layer.offset_top = 0
		ctx.modal_layer.offset_right = 0
		ctx.modal_layer.offset_bottom = 0
	else:
		ctx.modal_layer.offset_left = 24
		ctx.modal_layer.offset_top = 24
		ctx.modal_layer.offset_right = -24
		ctx.modal_layer.offset_bottom = -24
	ctx.modal_layer.visible = true
	if title == "酒馆":
		ctx.scene_panel.visible = false
	ctx.modal_layer.move_to_front()
	if ctx.modal_state.using_sub:
		ctx.sub_modal_layer.move_to_front()

static func _hide_modal(ctx):
	if not ctx.modal_state.return_stack.is_empty():
		var restore = ctx.modal_state.return_stack.pop_back()
		if restore.is_valid():
			ctx.modal_state.restoring = true
			restore.call()
			ctx.modal_state.restoring = false
			return
	if ctx.modal_state.using_sub:
		ctx._close_sub_modal()
		return
	ctx._close_modal()

static func _close_modal(ctx):
	ctx._restore_system_pause_if_needed()
	ctx._close_sub_modal()
	ctx.modal_state.return_stack.clear()
	ctx.modal_state.current_restore = Callable()
	ctx.modal_state.restoring = false
	ctx.modal_layer.visible = false
	ctx._refresh_all()

static func _set_modal_restore(ctx, callable):
	ctx.modal_state.current_restore = callable

static func _close_sub_modal(ctx):
	if ctx.sub_modal_layer == null:
		return
	ctx.sub_modal_layer.visible = false
	ctx._clear_children(ctx.sub_modal_body)
	ctx.modal_state.using_sub = false
	ctx.modal_title = ctx.main_modal_title
	ctx.modal_body = ctx.main_modal_body
	ctx.modal_state.return_stack.clear()
	ctx.modal_state.current_restore = Callable()

static func _add_label(ctx, text):
	return UiHelpers.add_label(text, ctx.modal_body)

static func _add_recent_records(ctx, title, records):
	UiHelpers.add_recent_records(title, records, ctx.modal_body)

static func _add_line_edit(ctx, parent, label_text, default_text):
	return UiHelpers.add_line_edit(parent, label_text, default_text)

static func _show_notice(ctx, message):
	if ctx.notice_label != null:
		ctx.notice_label.text = "提示：%s" % message
		ctx._play_notice_sound(message)
		ctx._play_ui_click()

static func _filter_list(ctx, input, list_container):
	var keyword = String(input.text).strip_edges().to_lower()
	for child in list_container.get_children():
		if child is Control:
			if keyword == "":
				child.visible = true
			else:
				child.visible = child.name.to_lower().find(keyword) >= 0

static func _clear_children(ctx, node):
	UiHelpers.clear_children(node)
