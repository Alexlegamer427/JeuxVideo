extends ProgressBar

@onready var timer: Timer = $Timer
@onready var damage_bar: ProgressBar = $DamageBar

var current_health := 0.0 : set = _set_health

func _set_health(new_health: float) -> void:
	var prev_health := current_health
	current_health = clampf(new_health, 0.0, max_value)
	value = current_health
	if current_health < prev_health:
		timer.start()
	else:
		damage_bar.value = current_health

func init_health(p_health: float) -> void:
	max_value = p_health
	value = p_health
	damage_bar.max_value = p_health
	damage_bar.value = p_health
	current_health = p_health

func _on_timer_timeout() -> void:
	damage_bar.value = current_health
