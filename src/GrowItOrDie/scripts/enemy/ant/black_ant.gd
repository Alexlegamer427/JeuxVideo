extends CharacterBody2D
class_name Enemy

@export var vitesse_marche := 25.0
@export var vitesse_course := 30.0
@export var portee_joueur := 30.0
@export var rayon_detection_joueur := 70.0
@export var rayon_perte_joueur := 100.0   
@export var rayon_detection_plante := 140.0
@export var portee_attaque := 40.0
@export var degats := 1
@export var vie_max := 2
@export var scene_drop: PackedScene
@export var drops_possibles: Array[ItemData]
@export var chance_drop := 0.7
@export var drop_min := 1
@export var drop_max := 2
var vie: int

var facing := Vector2.DOWN
var cible: Node2D = null
var joueur: Node2D = null

func _ready() -> void:
	joueur = get_tree().get_first_node_in_group("joueur") as Node2D
	add_to_group("ennemis")
	vie = vie_max

func _physics_process(_delta: float) -> void:
	move_and_slide()

func aller_vers(pos: Vector2, vitesse: float) -> void:
	var dir := global_position.direction_to(pos)
	velocity = dir * vitesse
	if dir != Vector2.ZERO:
		facing = dir

func arreter() -> void:
	velocity = Vector2.ZERO

func distance_a(n: Node2D) -> float:
	return global_position.distance_to(n.global_position)

func joueur_dans_rayon(rayon: float) -> bool:
	return is_instance_valid(joueur) and distance_a(joueur) <= rayon

func plante_la_plus_proche(rayon: float = INF) -> Node2D:
	var meilleure: Node2D = null
	var d_min := rayon
	for p in get_tree().get_nodes_in_group("plantes"):
		var d := distance_a(p)
		if d <= d_min:
			d_min = d
			meilleure = p
	return meilleure

func facing_name() -> String:
	if abs(facing.x) > abs(facing.y):
		return "right" if facing.x > 0 else "left"
	return "down" if facing.y > 0 else "up"

func play_anim(prefix: String) -> void:
	var ap := get_node_or_null("AnimationPlayer") as AnimationPlayer
	if ap == null:
		return
	var nom := prefix + "_" + facing_name()
	if ap.has_animation(nom):
		ap.play(nom)
		
		
func subir_degats(n: int) -> void:
	print("je subi du deja")
	vie -= n
	if vie <= 0:
		mourir()
		return
	modulate = Color(1, 0.4, 0.4)
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.2)

func mourir() -> void:
	remove_from_group("ennemis")      
	set_physics_process(false)
	$StateMachine.process_mode = Node.PROCESS_MODE_DISABLED
	$CollisionShape2D.set_deferred("disabled", true)
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, 0.3)
	t.tween_callback(queue_free)
	call_deferred("lacher_drop")
	
	
func lacher_drop() -> void:
	if scene_drop == null or drops_possibles.is_empty():
		return
	if randf() > chance_drop:
		return
	var item: ItemData = drops_possibles.pick_random()
	var p := scene_drop.instantiate() as Pickup
	get_parent().add_child(p)
	p.global_position = global_position
	p.init(item, randi_range(drop_min, drop_max))
	
func portee_pour(c: Node2D) -> float:
	return portee_joueur if c == joueur else portee_attaque
