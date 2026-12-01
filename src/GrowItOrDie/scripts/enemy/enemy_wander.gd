class_name EnemyWander
extends BaseState

@export var enemy: Enemy
@export var duree_marche := Vector2(1.0, 3.0)
@export var duree_pause := Vector2(0.5, 2.0)

var direction := Vector2.ZERO
var chrono := 0.0
var en_pause := false

func enter() -> void:
	_commencer_marche()

func handle_inputs(_e: InputEvent) -> void: pass
func update(_d: float) -> void: pass
func exit() -> void: pass

func _commencer_marche() -> void:
	en_pause = false
	direction = Vector2.from_angle(randf() * TAU)
	chrono = randf_range(duree_marche.x, duree_marche.y)
	enemy.facing = direction
	enemy.play_anim("walk")

func _commencer_pause() -> void:
	en_pause = true
	chrono = randf_range(duree_pause.x, duree_pause.y)
	enemy.arreter()
	enemy.play_anim("idle")

func physics_update(delta: float) -> void:
	if enemy.joueur_dans_rayon(enemy.rayon_detection_joueur):
		Transitioned.emit(self, "FollowPlayer")
		return
	if enemy.plante_la_plus_proche(enemy.rayon_detection_plante) != null:
		Transitioned.emit(self, "FollowPlant")
		return
	chrono -= delta
	if en_pause:
		if chrono <= 0.0:
			_commencer_marche()
	else:
		enemy.velocity = direction * enemy.vitesse_marche
		if chrono <= 0.0 or enemy.is_on_wall():
			_commencer_pause()
