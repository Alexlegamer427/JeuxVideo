extends Node2D

class_name Crops

@export var nb_stades: int = 5
@export var duree_min : float = 3 
@export var duree_max : float = 8

var duree_stade: float 

@onready var sprite : Sprite2D = $CropSprite

var stade :int = 0
var temps :float = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sprite.frame_coords = Vector2i(stade, 0) 
	duree_stade = randf_range(duree_min, duree_max)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if est_mature():
		return
	temps += delta
	
	if temps >= duree_stade:
		temps = 0.0
		duree_stade = randf_range(duree_min, duree_max)
		stade += 1
		sprite.frame_coords  = Vector2i(stade, 0) 

func est_mature() -> bool:
	return stade >= nb_stades - 1
