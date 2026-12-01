class_name Player
extends CharacterBody2D

signal vie_changee(vie: int, vie_max: int)
signal mort

@export var vie_max := 100
@export var duree_invincibilite := 0.8
@export var degats := 1
@onready var hitbox: Area2D = %Hitbox
@export var delai_regen := 4.0      
@export var intervalle_regen := 1.25  
@export var quantite_regen := 1

var temps_sans_degats := 0.0
var chrono_regen := 0.0

var deja_touches: Array = []
var vie: int
var invincible := false
var est_mort := false
const SPEED := 90.0
var facing := Vector2.DOWN   

func _ready() -> void:
	vie = vie_max
	DebugOverlay.register_player(self)
	add_to_group("joueur")
	hitbox.monitoring = false
	hitbox.body_entered.connect(_on_hitbox_body_entered)
	
func _process(delta: float) -> void:
	if est_mort or vie >= vie_max:
		return
	temps_sans_degats += delta
	if temps_sans_degats < delai_regen:
		return
	chrono_regen += delta
	if chrono_regen >= intervalle_regen:
		chrono_regen = 0.0
		soigner(quantite_regen)
		
func soigner(n: int) -> void:
	vie = mini(vie + n, vie_max)
	vie_changee.emit(vie, vie_max)

func get_animation_player() -> AnimationPlayer:
	return $AnimationPlayer

func _physics_process(_delta: float) -> void:
	move_and_slide()


func move_input() -> Vector2:
	var dir := Input.get_vector("left", "right", "up", "down")
	velocity = dir * SPEED
	if dir != Vector2.ZERO:
		facing = dir
	return dir


func facing_name() -> String:
	if abs(facing.x) > abs(facing.y):
		return "right" if facing.x > 0 else "left"
	return "down" if facing.y > 0 else "up"


func play_anim(prefix: String) -> void:
	get_animation_player().play(prefix + "_" + facing_name())
	
	
func activer_hitbox() -> void:
	deja_touches.clear()
	hitbox.position = facing.normalized() * 14.0
	hitbox.monitoring = true

func desactiver_hitbox() -> void:
	hitbox.set_deferred("monitoring", false)

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body in deja_touches:
		return
	if body.is_in_group("ennemis") and body.has_method("subir_degats"):
		deja_touches.append(body)
		body.subir_degats(degats)
		
		
func subir_degats(n: int) -> void:
	if invincible or est_mort:
		return
	vie = maxi(vie - n, 0)
	vie_changee.emit(vie, vie_max)
	if vie <= 0:
		_mourir()
		return
	temps_sans_degats = 0.0
	chrono_regen = 0.0
	invincible = true
	var t := create_tween().set_loops()
	t.tween_property(self, "modulate:a", 0.3, 0.1)
	t.tween_property(self, "modulate:a", 1.0, 0.1)
	await get_tree().create_timer(duree_invincibilite).timeout
	t.kill()
	modulate.a = 1.0
	invincible = false
	
func _mourir() -> void:
	est_mort = true
	velocity = Vector2.ZERO
	set_physics_process(false)
	var machine := get_node_or_null("StateMachine")
	if machine:
		machine.process_mode = Node.PROCESS_MODE_DISABLED
	mort.emit()
