extends Control
class_name BasePopup

signal accepted(payload: Dictionary)
signal cancelled
signal close_requested

@export var popup_title := "提示"
@export_multiline var popup_message := ""
@export var accept_text := "确认"
@export var cancel_text := "取消"

var context: Dictionary = {}

@onready var title_label: Label = %TitleLabel
@onready var message_label: Label = %MessageLabel
@onready var accept_button: Button = %AcceptButton
@onready var cancel_button: Button = %CancelButton


func _ready() -> void:
	title_label.text = popup_title
	message_label.text = popup_message
	accept_button.text = accept_text
	cancel_button.text = cancel_text
	accept_button.pressed.connect(func(): accepted.emit(context.duplicate(true)); close_requested.emit())
	cancel_button.pressed.connect(func(): cancelled.emit(); close_requested.emit())


func setup(data: Dictionary = {}) -> void:
	context = data.duplicate(true)
	if is_node_ready():
		message_label.text = String(data.get("message", popup_message))
