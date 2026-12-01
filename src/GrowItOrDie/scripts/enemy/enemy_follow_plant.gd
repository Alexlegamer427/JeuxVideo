class_name EnemyFollowPlant
extends BaseState

@export var enemy: Enemy

func enter() -> void:
	enemy.cible = enemy.plante_la_plus_proche()
	enemy.play_anim("walk")

func handle_inputs(_e: InputEvent) -> void: pass
func update(_d: float) -> void: pass
func exit() -> void: pass

func physics_update(_delta: float) -> void:
	if enemy.joueur_dans_rayon(enemy.rayon_detection_joueur):
		Transitioned.emit(self, "FollowPlayer")
		return
	if not is_instance_valid(enemy.cible):
		enemy.cible = enemy.plante_la_plus_proche(enemy.rayon_detection_plante)
		if enemy.cible == null:
			Transitioned.emit(self, "Wander")
			return
	if enemy.distance_a(enemy.cible) <= enemy.portee_attaque:
		Transitioned.emit(self, "Attack")
		return
	enemy.aller_vers(enemy.cible.global_position, enemy.vitesse_marche)
