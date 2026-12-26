class_name Player
extends Sprite2D

signal died
signal moved

const TILE: int = 18
const STEP: float = 0.12

var level: Level
var x: int = 0
var y: int = 0
var jump: int = 0
var timer: float = 0.0

func setup(new_level: Level, start_x: int, start_y: int) -> void:
	level = new_level
	x = start_x
	y = start_y
	position = target()

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_accept") and wall(0, 1):
		jump = 3
	timer += delta
	if timer >= STEP:
		timer -= STEP
		if is_dead():
			died.emit()
		else:
			move()
	position = position.move_toward(target(), TILE / STEP * delta)

func move() -> void:
	if Input.is_action_pressed("move_left") and not wall(-1, 0):
		x -= 1
	elif Input.is_action_pressed("move_right") and not wall(1, 0):
		x += 1
	if jump > 0 and not wall(0, -1):
		y -= 1
		jump -= 1
	else:
		jump = 0
		if not wall(0, 1):
			y += 1
	moved.emit()

func is_dead() -> bool:
	var in_hole: bool = y >= level.rows.size() - 1
	var on_spikes: bool = level.get_tile(x, y) == "^"
	return in_hole or on_spikes

func wall(dx: int, dy: int) -> bool:
	return level.get_tile(x + dx, y + dy) == "#"

func target() -> Vector2:
	return Vector2(x, y) * TILE + Vector2(9, 9)
