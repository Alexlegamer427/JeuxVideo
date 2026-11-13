extends Node2D

@onready var map: TileMapLayer = $Map
@export var scene_plante: PackedScene

var plantes: Dictionary = {}

func cellule_depuis_monde(pos_mouse: Vector2) -> Vector2i:
	return map.local_to_map(map.to_local(pos_mouse))

func planter(pos_mouse: Vector2) -> void:
	
	var cellule := cellule_depuis_monde(pos_mouse)
	var data := map.get_cell_tile_data(cellule)
	
	if data == null or not data.get_custom_data("Farmable"):
		return
		
	if plantes.has(cellule) and is_instance_valid(plantes[cellule]):
		return 
			
	var plante := scene_plante.instantiate() as Crops
	plante.position = map.map_to_local(cellule)
	map.add_child(plante)
	plantes[cellule] = plante

func _unhandled_input(event: InputEvent) -> void:
	
	if event.is_action_pressed("interact"):
		var pos_mouse := get_global_mouse_position()
		planter(pos_mouse)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
