class_name PauseMenu
extends Control

@onready var resume_button : Button = %ResumeButton
@onready var options_button : Button = %OptionsButton
@onready var main_menu_button : Button = %MainMenuButton
@onready var options_menu : OptionsMenu = $OptionsMenu
@onready var menu_box : Control = $CenterContainer

func _ready() -> void:
	hide()
	resume_button.pressed.connect(resume)
	options_button.pressed.connect(_on_options_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	options_menu.closed.connect(_on_options_closed)

func _unhandled_input(event : InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if visible:
			resume()
		else:
			pause()
		get_viewport().set_input_as_handled()
		
	var focus = get_viewport().gui_get_focus_owner()
	if focus == null:
		return
		
	if event.is_action_pressed("down"):
		var voisin = focus.find_valid_focus_neighbor(SIDE_BOTTOM)
		if voisin: voisin.grab_focus()
	elif event.is_action_pressed("up"):
		var voisin = focus.find_valid_focus_neighbor(SIDE_TOP)
		if voisin: voisin.grab_focus()

func _on_options_pressed() -> void:
	menu_box.hide()
	options_menu.open()

func _on_options_closed() -> void:
	menu_box.show()
	options_button.grab_focus()

func pause() -> void:
	get_tree().paused = true
	options_menu.hide()
	menu_box.show()
	show()
	resume_button.grab_focus()

func resume() -> void:
	get_tree().paused = false
	options_menu.hide()
	menu_box.show()
	hide()

func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/menus/main_menu.tscn")
	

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
