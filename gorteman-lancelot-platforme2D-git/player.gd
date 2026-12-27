class_name Player
extends Sprite2D

signal life_changed(new_life: int)
signal has_died
signal moved

const TILE: int = 18
const SPEED: float = 130.0
const GRAVITY: float = 700.0
const JUMP_SPEED: float = 280.0
const MAX_FALL: float = 400.0
const JUMP_WAIT: float = 0.12
const WALK_TIME: float = 0.12
const IDLE_TIME: float = 0.4

@export var images: Array[Texture2D] = []

var level: Level
var life: int = 3
var can_play: bool = true
var start: Vector2
var x: int = 0
var y: int = 0
var speed_y: float = 0.0
var jump_timer: float = 0.0
var index_image: int = 0
var time: float = 0.0

func setup(new_level: Level, start_x: int, start_y: int) -> void:
	level = new_level
	start = Vector2(start_x, start_y) * TILE + Vector2(9, 9)
	respawn()

func respawn() -> void:
	position = start
	speed_y = 0.0
	update_cell()

func take_damage(amount: int) -> void:
	life -= amount
	life_changed.emit(life)
	if life <= 0:
		has_died.emit()
	else:
		respawn()

func _process(delta: float) -> void:
	if life > 0 and can_play:
		if is_dead():
			take_damage(1)
		else:
			walk(delta)
			jump(delta)
			fall(delta)
			update_cell()
			moved.emit()
		if images.size() > 1:
			animate(delta)

func update_cell() -> void:
	x = int(position.x / TILE)
	y = int(position.y / TILE)

func walk(delta: float) -> void:
	var step: float = 0.0
	if Input.is_action_pressed("move_left"):
		step -= SPEED * delta
	if Input.is_action_pressed("move_right"):
		step += SPEED * delta
	position.x += step
	if touches_wall():
		position.x -= step

func jump(delta: float) -> void:
	jump_timer -= delta
	if Input.is_action_just_pressed("ui_accept"):
		jump_timer = JUMP_WAIT
	if jump_timer > 0 and on_ground():
		speed_y = -JUMP_SPEED
		jump_timer = 0.0

func fall(delta: float) -> void:
	speed_y += GRAVITY * delta
	if speed_y < 0 and not Input.is_action_pressed("ui_accept"):
		speed_y += GRAVITY * delta
	if speed_y > MAX_FALL:
		speed_y = MAX_FALL
	position.y += speed_y * delta
	if speed_y > 0 and on_ground():
		position.y = int((position.y + 9) / TILE) * TILE - 9
		speed_y = 0.0
	elif speed_y < 0 and touches_wall():
		position.y -= speed_y * delta
		speed_y = 0.0

func on_ground() -> bool:
	return is_wall(-6, 9) or is_wall(6, 9)

func touches_wall() -> bool:
	return is_wall(-6, -8) or is_wall(6, -8) or is_wall(-6, 8) or is_wall(6, 8)

func is_wall(dx: float, dy: float) -> bool:
	var px: float = position.x + dx
	var py: float = position.y + dy
	return px < 0 or level.get_tile(int(px / TILE), int(py / TILE)) == "#"

func is_dead() -> bool:
	var in_hole: bool = y >= level.rows.size() - 1
	var on_spikes: bool = level.get_tile(x, y) == "^"
	return in_hole or on_spikes

func animate(delta: float) -> void:
	time += delta
	if not on_ground():
		index_image = 1
	elif Input.is_action_pressed("move_left") or Input.is_action_pressed("move_right"):
		next_image(WALK_TIME)
	else:
		next_image(IDLE_TIME)
	texture = images[index_image]

func next_image(wait: float) -> void:
	if time >= wait:
		time = 0.0
		index_image += 1
		if index_image >= images.size():
			index_image = 0
