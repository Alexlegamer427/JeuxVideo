
extends Node

func _ready() -> void:
	print("=== TEST MANETTES ===")

	var controllers = Input.get_connected_joypads()

	print("Manettes détectées : ", controllers)

	for device in controllers:
		print("Manette ", device, " : ", Input.get_joy_name(device))
