extends RefCounted
class_name UiCachePolicy

const UiPageScript = preload("res://scripts/ui/navigation/ui_page.gd")

const PERMANENT := UiPageScript.CachePolicy.PERSISTENT
const FEATURE_PAGE := UiPageScript.CachePolicy.CACHE_AFTER_OPEN
const LOCATION_SCENE := UiPageScript.CachePolicy.CACHE_WHILE_LOCATION_ACTIVE
const TRANSIENT := UiPageScript.CachePolicy.NO_CACHE
