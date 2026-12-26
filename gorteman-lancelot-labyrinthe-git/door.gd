class_name Door
extends Sprite2D

const OPEN_SPEED: float = 1.5

var is_open: bool = false

func open() -> void:
	is_open = true

func _process(delta: float) -> void:
	if is_open:
		scale = scale.move_toward(Vector2(0.2, 1), OPEN_SPEED * delta)
