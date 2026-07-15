extends Node
class_name UiRouter

const UiPageScript = preload("res://scripts/ui/navigation/ui_page.gd")

signal page_opened(page_id: StringName, page)
signal page_closed(page_id: StringName)

var page_host: Control
var current_page_id: StringName = &""
var current_page

var _registry: Dictionary = {}
var _cache: Dictionary = {}
var _history: Array[Dictionary] = []  # [{"page_id": StringName, "context": Dictionary}, ...]


func register_page(page_id: StringName, scene_path: String) -> void:
	_registry[page_id] = scene_path


func open_page(page_id: StringName, context: Dictionary = {}, remember_current := true):
	if page_host == null:
		push_error("UiRouter.page_host is not configured")
		return null
	if not _registry.has(page_id):
		push_error("UiRouter page is not registered: %s" % page_id)
		return null
	if current_page != null and current_page_id != page_id:
		if remember_current and current_page_id != &"":
			_history.append({"page_id": current_page_id, "context": current_page.get_meta("context", {}) if current_page.has_meta("context") else {}})
		current_page.on_hide()
	elif current_page != null and current_page_id == page_id:
		# 同一页面重新打开：刷新context（如切换NPC、切换force_interact等）
		current_page.on_hide()
	var page = _cache.get(page_id)
	if page == null or not is_instance_valid(page):
		var scene_path = String(_registry[page_id])
		var packed = load(scene_path) as PackedScene
		if packed == null:
			push_error("UiRouter cannot load page scene: %s" % scene_path)
			return null
		page = packed.instantiate()
		if page == null:
			push_error("Page root must extend UiPage: %s" % scene_path)
			return null
		page_host.add_child(page)
		if page.cache_policy != UiPageScript.CachePolicy.NO_CACHE:
			_cache[page_id] = page
		page.close_requested.connect(close_page)
	current_page = page
	current_page_id = page_id
	page.on_show(context)
	page_opened.emit(page_id, page)
	return page


func close_page() -> void:
	if current_page == null:
		return
	var closing_id = current_page_id
	var closing_page = current_page
	closing_page.on_hide()
	current_page = null
	current_page_id = &""
	if closing_page.cache_policy == UiPageScript.CachePolicy.NO_CACHE:
		closing_page.queue_free()
	page_closed.emit(closing_id)


func go_back():
	if _history.is_empty():
		close_page()
		return null
	var entry: Dictionary = _history.pop_back()
	var previous_id: StringName = entry.get("page_id", &"")
	var previous_context: Dictionary = entry.get("context", {})
	return open_page(previous_id, previous_context, false)


func clear_cache(include_persistent := false) -> void:
	close_page()
	_history.clear()
	for page_id in _cache.keys():
		var page = _cache[page_id]
		if page == null:
			continue
		if not include_persistent and page.cache_policy == UiPageScript.CachePolicy.PERSISTENT:
			continue
		page.reset_page_state()
		page.queue_free()
		_cache.erase(page_id)


func get_cached_page(page_id: StringName):
	return _cache.get(page_id)


func get_registered_page_ids() -> Array:
	return _registry.keys()
