extends Control
class_name PopupHost

signal popup_opened(popup)
signal popup_closed

var _stack: Array = []


func show_popup(scene_path: String, context: Dictionary = {}):
	var packed = load(scene_path) as PackedScene
	if packed == null:
		push_error("PopupHost cannot load popup scene: %s" % scene_path)
		return null
	var popup = packed.instantiate()
	if popup == null:
		push_error("Popup root must extend BasePopup: %s" % scene_path)
		return null
	if not _stack.is_empty():
		_stack[-1].visible = false
	add_child(popup)
	_stack.append(popup)
	popup.setup(context)
	popup.close_requested.connect(close_top)
	popup_opened.emit(popup)
	return popup


func close_top() -> void:
	if _stack.is_empty():
		return
	var popup = _stack.pop_back()
	popup.queue_free()
	if not _stack.is_empty():
		_stack[-1].visible = true
	popup_closed.emit()


func clear() -> void:
	while not _stack.is_empty():
		var popup = _stack.pop_back()
		popup.queue_free()


func has_popup() -> bool:
	return not _stack.is_empty()
