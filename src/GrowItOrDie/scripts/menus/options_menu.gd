class_name OptionsMenu
extends Control

signal closed

@onready var volume_slider : HSlider = %VolumeSlider
@onready var back_button : Button = %BackButton
@onready var instruction_button : Button = %InstructionButton
@onready var instruction_menu : InstructionMenu = %InstructionMenu
@onready var menu_box : Control = %CenterContainer

var master_bus : int = AudioServer.get_bus_index("Master")

func _ready() -> void:
	volume_slider.value_changed.connect(_on_volume_changed)
	back_button.pressed.connect(_on_back_pressed)
	instruction_button.pressed.connect(_on_instruction_pressed)
	instruction_menu.closedInstruction.connect(_on_instruction_closed)

func open() -> void:
	instruction_menu.hide()
	menu_box.show()
	show()
	volume_slider.grab_focus()

func _on_volume_changed(value : float) -> void:
	AudioServer.set_bus_volume_db(master_bus, linear_to_db(value))

func _on_instruction_pressed() -> void:
	menu_box.hide()
	instruction_menu.open()

func _on_instruction_closed() -> void:
	menu_box.show()
	instruction_button.grab_focus()

func _on_back_pressed() -> void:
	hide()
	closed.emit()
	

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
