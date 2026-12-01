extends Node2D


@export var scene_ennemi: PackedScene

func _on_timer_spawn_timeout() -> void:
	var points := get_children().filter(func(n): return n is Marker2D)
	if points.is_empty() or scene_ennemi == null:
		return
	var e := scene_ennemi.instantiate() as Enemy
	e.global_position = points.pick_random().global_position
	get_parent().add_child(e)
