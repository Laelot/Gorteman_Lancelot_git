class_name Flyer
extends Enemy

func move(delta: float) -> void:
	position.y -= speed * side * delta
