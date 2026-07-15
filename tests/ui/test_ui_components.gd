extends "res://tests/test_case.gd"

func _initialize() -> void:
    check(ResourceLoader.exists("res://scripts/ui/components/ledger_shell.gd"), "ledger shell missing")
    check(ResourceLoader.exists("res://scripts/ui/components/scene_entry_card.gd"), "scene card missing")
    if ResourceLoader.exists("res://scripts/ui/components/ledger_shell.gd"):
        var shell = load("res://scripts/ui/components/ledger_shell.gd").new()
        shell.configure(true)
        shell.set_navigation([
            {"id":"a","label":"甲","callback":Callable()},
            {"id":"b","label":"乙","callback":Callable()}
        ], "a")
        check(shell.navigation.get_child_count() == 2, "ledger navigation count mismatch")
        check(shell.detail_scroll.visible, "detail column must be visible")
        shell.set_compact(true)
        check(not shell.detail_scroll.visible, "compact ledger must hide detail column")
        shell.set_compact(false)
        check(shell.detail_scroll.visible, "expanded ledger must restore requested detail column")
        shell.configure(false)
        shell.set_compact(false)
        check(not shell.detail_scroll.visible, "ledger configured without detail must stay hidden")
        shell.set_navigation([{"id":"c","label":"丙","callback":Callable()}], "c")
        check(shell.navigation.get_child_count() == 1, "navigation rebuild must remove old buttons immediately")
        shell.free()
    if ResourceLoader.exists("res://scripts/ui/components/scene_entry_card.gd"):
        var card = load("res://scripts/ui/components/scene_entry_card.gd").new()
        card.setup({"id":"market","name":"市场"})
        check(card.text == "市场", "scene card label mismatch")
        check(card.icon != null, "scene card icon must load through fallback")
        check(card.expand_icon, "scene card icon must expand within layout")
        check(card.get_theme_constant("icon_max_width") == 38, "scene card icon width contract mismatch")
        card.free()
    finish()
