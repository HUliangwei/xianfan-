extends "res://tests/test_case.gd"

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")

func _initialize() -> void:
	var factory_exists := ResourceLoader.exists("res://scripts/ui/theme/ui_theme_factory.gd")
	check(factory_exists, "theme factory must exist")
	if factory_exists:
		var factory = load("res://scripts/ui/theme/ui_theme_factory.gd")
		var theme: Theme = factory.build_theme()
		check(theme.get_font_size("font_size", "Label") == 16, "label font size must be 16")
		check(theme.get_font_size("font_size", "Button") == 15, "button font size must be 15")
		check(theme.get_color("font_color", "Label") == Tokens.COLOR_PAPER, "label font color must use paper token")
		check(theme.get_color("font_color", "Button") == Tokens.COLOR_PAPER, "button font color must use paper token")
		check(theme.get_color("font_disabled_color", "Button") == Tokens.COLOR_DISABLED, "disabled button font color must use disabled token")
		check(theme.has_stylebox("normal", "Button"), "button normal style missing")
		check(theme.has_stylebox("hover", "Button"), "button hover style missing")
		check(theme.has_stylebox("pressed", "Button"), "button pressed style missing")
		check(theme.has_stylebox("disabled", "Button"), "button disabled style missing")
		check(theme.has_stylebox("focus", "Button"), "button focus style missing")
		var focus_style := theme.get_stylebox("focus", "Button") as StyleBoxFlat
		check(border_width_is(focus_style, Tokens.BORDER_FOCUS), "button focus border width must use focus border token")
		check(theme.has_stylebox("panel", "PanelContainer"), "panel container style missing")
		var panel_style := theme.get_stylebox("panel", "PanelContainer") as StyleBoxFlat
		check(panel_style != null and panel_style.bg_color == Tokens.COLOR_PANEL, "panel background must use panel token")
		check(panel_style != null and panel_style.border_color == Tokens.COLOR_COPPER, "panel border color must use copper token")
		check(border_width_is(panel_style, Tokens.BORDER), "panel border width must use border token")
		check(theme.has_stylebox("grabber_area", "HSlider"), "slider grabber area style missing")
		check(theme.has_stylebox("grabber_area_highlight", "HSlider"), "slider highlighted grabber area style missing")
	finish()

func border_width_is(style: StyleBoxFlat, width: int) -> bool:
	return style != null \
		and style.border_width_left == width \
		and style.border_width_top == width \
		and style.border_width_right == width \
		and style.border_width_bottom == width
