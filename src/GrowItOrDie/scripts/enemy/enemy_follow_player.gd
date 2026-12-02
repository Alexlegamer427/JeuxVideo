class_name EnemyFollowPlayer
extends BaseState

@export var enemy: Enemy

func enter() -> void:
	enemy.cible = enemy.joueur
	enemy.play_anim("walk")

func handle_inputs(_e: InputEvent) -> void: pass
func update(_d: float) -> void: pass
func exit() -> void: pass

func physics_update(_delta: float) -> void:
	if not enemy.joueur_dans_rayon(enemy.rayon_perte_joueur):
		Transitioned.emit(self, "Wander")
		return
	if enemy.distance_a(enemy.joueur) <= enemy.portee_joueur:
		Transitioned.emit(self, "Attack")
		return
	enemy.aller_vers(enemy.joueur.global_position, enemy.vitesse_course)
