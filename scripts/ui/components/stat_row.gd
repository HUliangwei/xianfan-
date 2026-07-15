extends HBoxContainer
class_name StatRow

@onready var name_label: Label = %NameLabel
@onready var value_label: Label = %ValueLabel
@onready var bar: ProgressBar = %Bar

var _show_bar = false
var _max_value = 100.0


func setup(stat_name: String, value: int, max_val := 100, show_bar := false) -> void:
	_show_bar = show_bar
	_max_value = float(max_val)
	
	if name_label != null:
		name_label.text = stat_name
	
	if value_label != null:
		value_label.text = str(value)
	
	if bar != null:
		bar.visible = _show_bar
		if _show_bar:
			bar.max_value = _max_value
			bar.value = float(value)


func set_value(value: int) -> void:
	if value_label != null:
		value_label.text = str(value)
	if bar != null and _show_bar:
		bar.value = float(value)


func set_max_value(max_val: int) -> void:
	_max_value = float(max_val)
	if bar != null and _show_bar:
		bar.max_value = _max_value
