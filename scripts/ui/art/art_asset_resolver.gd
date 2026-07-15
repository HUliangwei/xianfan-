extends RefCounted
class_name ArtAssetResolver

const FALLBACKS := {
    "scene": "res://assets/scenes/mystery_background.png",
    "card": "res://assets/cards/residence.png",
    "portrait": "res://assets/models2d/characters/extracted/player-xu-xuan/prop.png",
    "item": "res://assets/items/grain.png",
    "marker": "res://assets/locations/mystery_icon.png",
    "ui": "res://assets/locations/estate_icon.png"
}

static func resolve(path: String, kind: String) -> String:
    if path != "" and ResourceLoader.exists(path):
        return path
    return String(FALLBACKS.get(kind, FALLBACKS["ui"]))

static func load_texture(path: String, kind: String) -> Texture2D:
    var resolved = resolve(path, kind)
    var resource = load(resolved)
    if resource is Texture2D:
        return resource as Texture2D
    var fallback_path = String(FALLBACKS.get(kind, FALLBACKS["ui"]))
    var fallback_resource = load(fallback_path)
    if fallback_resource is Texture2D:
        return fallback_resource as Texture2D
    push_error("Texture fallback is not a Texture2D: %s" % fallback_path)
    return null
