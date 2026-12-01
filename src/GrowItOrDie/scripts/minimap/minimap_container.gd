extends Control

@onready var sub_viewport: SubViewport = %SubViewport
@onready var mini_cam: Camera2D = %MiniCam
@onready var minimapTile: TileMapLayer = %MinimapTile
@onready var spritePlayer: Sprite2D = %MiniPlayerSprite
@onready var racine_icones: Node2D = $MinimapPanel/MinimapContainer/SubViewport/Minimap

@export var map: TileMapLayer
@export var player: CharacterBody2D
@export var couleur_ennemi := Color(1, 0.2, 0.2)
@export var taille_icone := 6.0

var icones: Dictionary = {}   # ennemi -> Polygon2D

func _ready() -> void:
	if map:
		generate_minimap_tile()

func set_map(nouvelle_map: TileMapLayer) -> void:
	map = nouvelle_map
	minimapTile.clear()
	_vider_icones()
	generate_minimap_tile()

func generate_minimap_tile() -> void:
	for cell in map.get_used_cells():
		var id = map.get_cell_source_id(cell)
		var atlas = map.get_cell_atlas_coords(cell)
		minimapTile.set_cell(cell, id, atlas)

func _process(_delta: float) -> void:
	if map == null or not is_instance_valid(map) or not is_instance_valid(player):
		return
	var local_pos: Vector2 = map.to_local(player.global_position)
	mini_cam.position = minimapTile.to_global(local_pos)
	spritePlayer.position = mini_cam.position
	_maj_icones_ennemis()

func _maj_icones_ennemis() -> void:
	# une icône pour chaque nouvel ennemi
	for e in get_tree().get_nodes_in_group("ennemis"):
		if not icones.has(e):
			icones[e] = _creer_icone()
	# mise à jour des positions, et nettoyage des morts
	for e in icones.keys():
		var icone: Polygon2D = icones[e]
		if not is_instance_valid(e) or not e.is_in_group("ennemis"):
			icone.queue_free()
			icones.erase(e)
		else:
			icone.position = minimapTile.to_global(map.to_local(e.global_position))

func _creer_icone() -> Polygon2D:
	var p := Polygon2D.new()
	var r := taille_icone / 2.0
	p.polygon = PackedVector2Array([Vector2(-r, -r), Vector2(r, -r), Vector2(r, r), Vector2(-r, r)])
	p.color = couleur_ennemi
	p.visibility_layer = 2        # la couche que le minimap affiche
	racine_icones.add_child(p)
	return p

func _vider_icones() -> void:
	for icone in icones.values():
		icone.queue_free()
	icones.clear()
