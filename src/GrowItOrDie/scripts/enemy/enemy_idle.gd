class_name EnemyIdle
extends BaseState

@export var enemy: Enemy
@export var duree := Vector2(0.5, 1.5)   # temps d'attente avant de se promener

var chrono := 0.0

func enter() -> void:
	enemy.arreter()
	enemy.play_anim("idle")
	chrono = randf_range(duree.x, duree.y)

func handle_inputs(_e: InputEvent) -> void: pass
func update(_d: float) -> void: pass
func exit() -> void: pass

func physics_update(delta: float) -> void:
	if enemy.joueur_dans_rayon(enemy.rayon_detection_joueur):
		Transitioned.emit(self, "FollowPlayer")
		return
	if enemy.plante_la_plus_proche(enemy.rayon_detection_plante) != null:
		Transitioned.emit(self, "FollowPlant")
		return
	chrono -= delta
	if chrono <= 0.0:
		Transitioned.emit(self, "Wander")
