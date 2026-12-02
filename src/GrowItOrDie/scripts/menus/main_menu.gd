class_name MainMenu
extends Control

@onready var start_button : Button = %StartButton
@onready var options_button : Button = %OptionsButton
@onready var quit_button : Button = %QuitButton
@onready var options_menu : OptionsMenu = %OptionsMenu
@onready var menu_box : Control = $CenterContainer

func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	options_button.pressed.connect(_on_options_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	options_menu.closed.connect(_on_options_closed)
	start_button.grab_focus()

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/world.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
	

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



		
func _on_options_pressed() -> void:
	menu_box.hide()
	options_menu.open()

func _on_options_closed() -> void:
	menu_box.show()
	options_button.grab_focus()
