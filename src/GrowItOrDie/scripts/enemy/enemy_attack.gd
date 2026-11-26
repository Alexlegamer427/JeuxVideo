class_name EnemyAttack
extends BaseState

@export var enemy : Enemy

func enter() -> void:
	enemy.velocity = Vector2.ZERO   
	enemy.play_anim("attack")
	enemy.get_animation_player().animation_finished.connect(_on_finished, CONNECT_ONE_SHOT)

func handle_inputs(_input_event: InputEvent) -> void: pass
func update(_delta: float) -> void: pass
func physics_update(_delta: float) -> void: pass
func exit() -> void: pass

func _on_finished(_anim_name: StringName) -> void:
	if Input.get_vector("left", "right", "up", "down") != Vector2.ZERO:
		Transitioned.emit(self, "Run")
	else:
		Transitioned.emit(self, "Idle")
