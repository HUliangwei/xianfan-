extends Control

@onready var message_label: Label = %MessageLabel


func show_message(message: String, duration := 2.5) -> void:
	message_label.text = message
	visible = true
	var tween = create_tween()
	tween.tween_interval(duration)
	tween.tween_property(self, "modulate:a", 0.0, 0.35)
	tween.tween_callback(func():
		visible = false
		modulate.a = 1.0
	)
