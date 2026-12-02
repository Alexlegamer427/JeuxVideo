class_name InstructionMenu
extends Control

signal closedInstruction

@onready var back_button : Button = %BacksButton

func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)

func open() -> void:
	show()
	back_button.grab_focus()

func _on_back_pressed() -> void:
	hide()
	closedInstruction.emit()


func _input(event):
	if event is InputEventMouseMotion:
		return

	if event is InputEventJoypadButton:
		if not event.pressed:
			return
	elif event is InputEventKey:
		if event.is_released():
			return
	else:
		return

	var focus := get_viewport().gui_get_focus_owner()
	if focus == null:
		return

	if InputMap.event_is_action(event, "down"):
		var next = focus.find_next_valid_focus()
		if next:
			next.grab_focus()
		get_viewport().set_input_as_handled()

	elif InputMap.event_is_action(event, "up"):
		var previous = focus.find_prev_valid_focus()
		if previous:
			previous.grab_focus()
		get_viewport().set_input_as_handled()
