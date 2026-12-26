class_name Cloud
extends Node2D

const START_X: float = -40.0
const END_X: float = 760.0

@export var speed: float = 8.0

func _process(delta: float) -> void:
	position.x += speed * delta
	if position.x > END_X:
		position.x = START_X
