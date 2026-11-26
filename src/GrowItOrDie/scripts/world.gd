extends Node2D

@onready var map: TileMapLayer = %Map
@export var scene_plante: PackedScene
@export var cultures: Array[CropData]
@export var graines_de_depart: Array[ItemData] 

var inventaire := Inventory.new()
var plantes: Dictionary = {}
var culture_choisie: CropData

func _ready() -> void:
	culture_choisie = cultures[0]
	for graine in graines_de_depart:
		inventaire.ajouter(graine, 5)
	%Hotbar.culture_changee.connect(func(c: CropData): culture_choisie = c)
	%Hotbar.setup(inventaire, cultures)
	
func _process(delta: float) -> void:
	pass


func cellule_depuis_monde(pos_world: Vector2) -> Vector2i:
	return map.local_to_map(map.to_local(pos_world))

func planter(pos_world: Vector2) -> void:
	var cellule := cellule_depuis_monde(pos_world)
	var data := map.get_cell_tile_data(cellule)
	if data == null or not data.get_custom_data("Farmable"):
		return
	if plantes.has(cellule) and is_instance_valid(plantes[cellule]):
		return
	if not inventaire.retirer(culture_choisie.graine):
		print("plus de graines de ", culture_choisie.nom)
		return
	var plante := scene_plante.instantiate() as Crops
	plante.position = map.map_to_local(cellule)
	map.add_child(plante)
	plante.init(culture_choisie)
	plantes[cellule] = plante

func recolter(pos_world: Vector2) -> void:
	var cellule := cellule_depuis_monde(pos_world)
	if not plantes.has(cellule) or not is_instance_valid(plantes[cellule]):
		return
	var plante: Crops = plantes[cellule]
	if not plante.est_mature():
		return
	plante.queue_free()
	inventaire.ajouter(plante.data.recolte)
	for item in inventaire.items:
		print(item.nom, " x", inventaire.items[item])
	plantes.erase(cellule)


func interagir(pos_world: Vector2) -> void:
	var cellule := cellule_depuis_monde(pos_world)
	if plantes.has(cellule) and is_instance_valid(plantes[cellule]):
		recolter(pos_world)
	else:
		planter(pos_world)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		interagir(get_global_mouse_position())
		
	if event.is_action_pressed("left_scroll"):
		%Hotbar.precedent()
	elif event.is_action_pressed("right_scroll"):
		%Hotbar.suivant()
		
		
