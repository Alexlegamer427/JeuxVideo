class_name CropData
extends Resource

@export var nom: String
@export var spritesheet: Texture2D
@export var nb_stades: int = 4
@export var duree_min: float = 4.0
@export var duree_max: float = 8.0
@export var ligne: int = 0
@export var start_column: int = 2 
@export var cell_size: Vector2i = Vector2i(16, 16)
@export var height_of_plant: int = 1 
@export var hit_before_destroyed: int = 2
@export var graine: ItemData
@export var recolte: ItemData
