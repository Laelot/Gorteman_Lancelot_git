class_name SpikeBall
extends Enemy

const TURN_SPEED: float = 4.0

func animate(delta: float) -> void:
	rotation += TURN_SPEED * side * delta
