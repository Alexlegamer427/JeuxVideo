extends Node2D

var map: TileMapLayer
@export var niveaux: Array[PackedScene]
@export var scene_plante: PackedScene
@export var cultures: Array[CropData]
@export var graines_de_depart: Array[ItemData] 
@onready var player: Player = $Player
@onready var barre_vie = $UI/Healthbar

var niveau: Node = null
var index_niveau := -1
var transition_en_cours := false

var inventaire := Inventory.new()
var plantes: Dictionary = {}
var culture_choisie: CropData

func _ready() -> void:
	Scores.demarrer()
	culture_choisie = cultures[0]
	for graine in graines_de_depart:
		inventaire.ajouter(graine, 5)
	%Hotbar.culture_changee.connect(func(c: CropData): culture_choisie = c)
	%Hotbar.setup(inventaire, cultures)
	barre_vie.init_health(player.vie_max)
	player.vie_changee.connect(func(v, _m): barre_vie.current_health = v)
	player.mort.connect(_on_joueur_mort)
	charger_niveau(0, false)

func _process(delta: float) -> void:
	var mouse_speed := 800.0 
	var mouse_pos := get_viewport().get_mouse_position()
	var mouse_move := Vector2.ZERO

	if Input.is_action_pressed("mouse_right"):
		mouse_move.x += 1.0
	if Input.is_action_pressed("mouse_left"):
		mouse_move.x -= 1.0
	if Input.is_action_pressed("mouse_down"):
		mouse_move.y += 1.0
	if Input.is_action_pressed("mouse_up"):
		mouse_move.y -= 1.0

	if mouse_move != Vector2.ZERO:
		mouse_pos += mouse_move.normalized() * mouse_speed * delta
		var rect := get_viewport().get_visible_rect().size
		mouse_pos = mouse_pos.clamp(Vector2.ZERO, rect)
		get_viewport().warp_mouse(mouse_pos)
		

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
		return
	var plante := scene_plante.instantiate() as Crops
	plante.position = map.map_to_local(cellule)
	map.add_child(plante)
	plante.init(culture_choisie)
	plantes[cellule] = plante
	plante.tree_exited.connect(func():
		if plantes.get(cellule) == plante:
			plantes.erase(cellule)
	)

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
		
	if event.is_action_pressed("win"):
		Scores.terminer()
		get_tree().change_scene_to_file("res://scenes/menus/win_menu.tscn")
		
	if event.is_action_pressed("lose"):
		get_tree().change_scene_to_file("res://scenes/menus/quota_menu.tscn")


func _on_joueur_mort() -> void:
	Scores.en_cours = false          
	transition_en_cours = true
	await get_tree().create_timer(1.0).timeout
	await _fondu(1.0)
	get_tree().change_scene_to_file("res://scenes/menus/quota_menu.tscn")
		
		
func charger_niveau(index: int, avec_fondu := true) -> void:
	if index >= niveaux.size():
		Scores.terminer()
		transition_en_cours = true
		player.set_physics_process(false)
		await _fondu(1.0)
		get_tree().change_scene_to_file("res://scenes/menus/win_menu.tscn")
		return
	transition_en_cours = true
	player.set_physics_process(false)
	if avec_fondu:
		await _fondu(1.0)
	if niveau:
		var ancien := niveau
		ancien.queue_free()
		await ancien.tree_exited
	plantes.clear()
	index_niveau = index
	niveau = niveaux[index].instantiate()
	$LevelContainer.add_child(niveau)
	map = niveau.get_node_or_null("Map") as TileMapLayer
	if map == null:
		push_error("Le niveau '%s' n'a pas de TileMapLayer nommé 'Map'" % niveau.name)
		return
	$UI/Minimap.set_map(map)
	var depart := niveau.get_node_or_null("PlayerStart") as Node2D
	if depart:
		player.global_position = depart.global_position
	for p in get_tree().get_nodes_in_group("portes"):
		p.passage_demande.connect(_on_porte)
	if avec_fondu:
		await _fondu(0.0)
	if not player.est_mort:
		player.set_physics_process(true)
	transition_en_cours = false

func _on_porte(porte: Porte) -> void:
	if transition_en_cours:
		return
	if not porte.est_remplie(inventaire):
		return 

	if porte.consommer:
		for e in porte.exigences:
			if e.item:
				inventaire.retirer(e.item, e.quantite)
	var dest := porte.niveau_destination
	if dest < 0:
		dest = index_niveau + 1
	charger_niveau(dest)

func _fondu(alpha: float) -> void:
	var t := create_tween()
	t.tween_property(%Fade, "color:a", alpha, 0.4)
	await t.finished
