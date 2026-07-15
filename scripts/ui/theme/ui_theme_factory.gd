extends RefCounted
class_name UiThemeFactory

const Tokens = preload("res://scripts/ui/theme/ui_tokens.gd")

static func build_theme() -> Theme:
	var theme = Theme.new()
	theme.set_font_size("font_size", "Label", 16)
	theme.set_font_size("font_size", "Button", 15)
	theme.set_color("font_color", "Label", Tokens.COLOR_PAPER)
	theme.set_color("font_color", "Button", Tokens.COLOR_PAPER)
	theme.set_color("font_hover_color", "Button", Color("fff2cf"))
	theme.set_color("font_pressed_color", "Button", Color("ffd27a"))
	theme.set_color("font_disabled_color", "Button", Tokens.COLOR_DISABLED)
	theme.set_stylebox("panel", "PanelContainer", stylebox(Tokens.COLOR_PANEL, Tokens.COLOR_COPPER, Tokens.BORDER, 6, 10))
	theme.set_stylebox("normal", "Button", stylebox(Color("352116"), Color("76502b"), Tokens.BORDER, Tokens.RADIUS, Tokens.SPACE_SM))
	theme.set_stylebox("hover", "Button", stylebox(Color("49301d"), Tokens.COLOR_COPPER_BRIGHT, Tokens.BORDER, Tokens.RADIUS, Tokens.SPACE_SM))
	theme.set_stylebox("pressed", "Button", stylebox(Color("24150d"), Tokens.COLOR_COPPER_BRIGHT, Tokens.BORDER, Tokens.RADIUS, Tokens.SPACE_SM))
	theme.set_stylebox("disabled", "Button", stylebox(Color("211b17"), Color("4f4740"), Tokens.BORDER, Tokens.RADIUS, Tokens.SPACE_SM))
	theme.set_stylebox("focus", "Button", stylebox(Tokens.COLOR_TRANSPARENT, Tokens.COLOR_COPPER_BRIGHT, Tokens.BORDER_FOCUS, Tokens.RADIUS, Tokens.SPACE_SM))
	theme.set_stylebox("grabber_area", "HSlider", stylebox(Color("4b3322"), Color("76502b"), Tokens.BORDER, 4, 2))
	theme.set_stylebox("grabber_area_highlight", "HSlider", stylebox(Color("754820"), Tokens.COLOR_COPPER_BRIGHT, Tokens.BORDER, 4, 2))
	return theme

static func stylebox(bg: Color, border: Color, width: int, radius: int, margin: int) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = margin
	style.content_margin_right = margin
	style.content_margin_top = margin
	style.content_margin_bottom = margin
	return style
