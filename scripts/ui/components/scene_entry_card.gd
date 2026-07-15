extends Button
class_name SceneEntryCard

const Resolver = preload("res://scripts/ui/art/art_asset_resolver.gd")
const CARD_PATHS := {
    "residence": "res://assets/cards/residence.png",
    "market": "res://assets/cards/market.png",
    "tavern": "res://assets/cards/tavern.png",
    "home": "res://assets/cards/home.png",
    "industry": "res://assets/cards/industry_park.png",
    "leave": "res://assets/cards/leave.png",
    "magistrate_office": "res://assets/cards/magistrate_office.png",
    "auction": "res://assets/cards/auction.png",
    "village_head_home": "res://assets/cards/village_head_home.png",
    "pet_capture": "res://assets/cards/pet_capture.png",
    "village_production": "res://assets/cards/village_production.png"
}

func _init() -> void:
    custom_minimum_size = Vector2(104, 78)
    focus_mode = Control.FOCUS_ALL
    mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
    expand_icon = true
    add_theme_constant_override("icon_max_width", 38)
    add_theme_font_size_override("font_size", 13)

func setup(card: Dictionary) -> void:
    var card_id = String(card.get("id", ""))
    text = String(card.get("name", ""))
    tooltip_text = String(card.get("tooltip", card.get("description", text)))
    icon = Resolver.load_texture(String(CARD_PATHS.get(card_id, "")), "card")
    set_meta("card_id", card_id)
