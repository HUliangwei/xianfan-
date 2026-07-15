extends PanelContainer

signal page_requested(page_id: StringName)

const BUTTON_PAGES := {
	"Character": &"character",
	"Team": &"team",
	"Inventory": &"inventory",
	"Pet": &"pet",
	"Intel": &"intelligence",
	"Market": &"market",
	"Family": &"family",
	"Kingdom": &"kingdom",
	"System": &"system",
}


func _ready() -> void:
	for button_name in BUTTON_PAGES:
		var button = find_child(button_name, true, false) as Button
		if button != null:
			button.pressed.connect(func(): page_requested.emit(BUTTON_PAGES[button_name]))
