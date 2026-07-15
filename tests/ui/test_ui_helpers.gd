extends "res://tests/test_case.gd"

func _initialize() -> void:
    for path in [
        "res://scripts/ui/art/art_asset_resolver.gd",
        "res://scripts/ui/art/ui_icon_registry.gd",
        "res://scripts/ui/components/ui_kit.gd"
    ]:
        check(ResourceLoader.exists(path), "%s must exist" % path)
    if ResourceLoader.exists("res://scripts/ui/art/art_asset_resolver.gd"):
        var resolver = load("res://scripts/ui/art/art_asset_resolver.gd")
        check(resolver.resolve("res://missing.png", "portrait") == resolver.FALLBACKS["portrait"], "portrait fallback mismatch")
        check(resolver.resolve("res://missing.png", "unknown") == resolver.FALLBACKS["ui"], "unknown kind must use ui fallback")
        check(resolver.load_texture("res://missing.png", "card") != null, "card fallback must load")
        check(resolver.load_texture("res://scripts/ui/art/art_asset_resolver.gd", "ui") != null, "non-texture resource must use ui fallback")
    if ResourceLoader.exists("res://scripts/ui/art/ui_icon_registry.gd"):
        var icons = load("res://scripts/ui/art/ui_icon_registry.gd")
        check(icons.path_for_label("个人金币 100") == "res://assets/ui/icons/personal_coin.png", "money icon mapping mismatch")
        check(icons.path_for_label("玩家任务") == "res://assets/ui/icons/quest.png", "equal-length icon keys must use lexical order")
    if ResourceLoader.exists("res://scripts/ui/components/ui_kit.gd"):
        var kit = load("res://scripts/ui/components/ui_kit.gd")
        var pressed: Array[bool] = []
        var callback := func(): pressed.append(true)
        var button: Button = kit.make_button("个人金币 100", callback, "primary")
        check(button.focus_mode == Control.FOCUS_ALL, "button must support keyboard focus")
        check(button.mouse_default_cursor_shape == Control.CURSOR_POINTING_HAND, "button cursor mismatch")
        check(button.icon != null, "mapped button icon must load through fallback")
        check(button.expand_icon, "button icon must expand within its layout")
        check(button.get_theme_constant("icon_max_width") == 24, "button icon width theme constant mismatch")
        button.pressed.emit()
        check(pressed == [true], "button callback must run")
        button.free()
        var row: HBoxContainer = kit.make_stat_segment("个人金币 100", "余额说明")
        check(row.tooltip_text == "余额说明", "stat tooltip mismatch")
        check(row.mouse_filter == Control.MOUSE_FILTER_STOP, "stat row mouse filter mismatch")
        check(row.get_child_count() >= 2, "stat row must include icon and label")
        if row.get_child_count() >= 2:
            var icon := row.get_child(0) as TextureRect
            var label := row.get_child(1) as Label
            check(icon != null and icon.texture != null, "stat icon must load")
            check(icon != null and icon.custom_minimum_size == Vector2(20, 20), "stat icon size mismatch")
            check(label != null and label.text == "个人金币 100", "stat label mismatch")
        row.free()
    finish()
