class_name ScoreEntry
extends Resource

@export var nom := ""
@export var temps := 0.0
@export var date := ""

func _init(p_nom := "", p_temps := 0.0) -> void:
	nom = p_nom
	temps = p_temps
