extends HBoxContainer
class_name LedgerShell

var navigation: VBoxContainer
var content_scroll: ScrollContainer
var content: VBoxContainer
var detail_scroll: ScrollContainer
var detail: VBoxContainer

var _detail_requested = true

func _init() -> void:
    name = "LedgerShell"
    size_flags_horizontal = Control.SIZE_EXPAND_FILL
    size_flags_vertical = Control.SIZE_EXPAND_FILL
    add_theme_constant_override("separation", 12)

    navigation = VBoxContainer.new()
    navigation.name = "LedgerNavigation"
    navigation.custom_minimum_size.x = 180
    navigation.size_flags_vertical = Control.SIZE_EXPAND_FILL
    navigation.add_theme_constant_override("separation", 6)
    add_child(navigation)

    content_scroll = ScrollContainer.new()
    content_scroll.name = "LedgerContentScroll"
    content_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    content_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    add_child(content_scroll)

    content = VBoxContainer.new()
    content.name = "LedgerContent"
    content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    content_scroll.add_child(content)

    detail_scroll = ScrollContainer.new()
    detail_scroll.name = "LedgerDetailScroll"
    detail_scroll.custom_minimum_size.x = 320
    detail_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    add_child(detail_scroll)

    detail = VBoxContainer.new()
    detail.name = "LedgerDetail"
    detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    detail_scroll.add_child(detail)

func configure(show_detail: bool) -> void:
    _detail_requested = show_detail
    detail_scroll.visible = show_detail

func set_compact(compact: bool) -> void:
    navigation.custom_minimum_size.x = 146 if compact else 180
    detail_scroll.visible = _detail_requested and not compact

func set_navigation(items: Array, active_id: String) -> void:
    for child in navigation.get_children():
        navigation.remove_child(child)
        child.queue_free()
    for item in items:
        var button = Button.new()
        button.text = String(item.get("label", ""))
        button.disabled = String(item.get("id", "")) == active_id
        button.focus_mode = Control.FOCUS_ALL
        button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
        var callback: Callable = item.get("callback", Callable())
        if callback.is_valid():
            button.pressed.connect(callback)
        navigation.add_child(button)
