class_name EnemyAttack
extends BaseState

@export var enemy: Enemy
@export var delai_coup := 0.4      # temps avant que le coup touche
@export var recuperation := 1.5    # pause après le coup

var chrono := 0.0
var a_frappe := false

func enter() -> void:
	enemy.arreter()
	chrono = 0.0
	a_frappe = false
	if is_instance_valid(enemy.cible):
		enemy.facing = enemy.global_position.direction_to(enemy.cible.global_position)
	enemy.play_anim("attack")

func handle_inputs(_e: InputEvent) -> void: pass
func update(_d: float) -> void: pass
func exit() -> void: pass

func physics_update(delta: float) -> void:
	chrono += delta
	if not a_frappe and chrono >= delai_coup:
		a_frappe = true
		_frapper()
	elif a_frappe and chrono >= delai_coup + recuperation:
		_suite()

func _frapper() -> void:
	var c := enemy.cible
	if is_instance_valid(c) and enemy.distance_a(c) <= enemy.portee_pour(c) * 1.5 and c.has_method("subir_degats"):
		c.subir_degats(enemy.degats)

func _suite() -> void:
	if enemy.joueur_dans_rayon(enemy.rayon_detection_joueur):
		Transitioned.emit(self, "FollowPlayer")
	elif is_instance_valid(enemy.cible) and enemy.distance_a(enemy.cible) <= enemy.portee_pour(enemy.cible):
		Transitioned.emit(self, "Attack")
	else:
		Transitioned.emit(self, "Wander")
