extends Node2D

const TILE_SIZE: int = 18
const HALF_TILE: float = 9.0
const LEVEL_WIDTH: int = 40
const LEVEL_HEIGHT: int = 12
const STEP_TIME: float = 0.12
const JUMP_HEIGHT: int = 3

@onready var ground: TileMapLayer = $Ground
@onready var player: Sprite2D = $Player

var level: Level
var player_x: int = 0
var player_y: int = 0
var jump_left: int = 0
var step_timer: float = 0.0

func _ready() -> void:
	level = Level.from_text(read_tilemap())
	for row in level.rows:
		print(row)
	var start: Vector2i = ground.local_to_map(player.position)
	player_x = start.x
	player_y = start.y
	player.position = cell_to_position(player_x, player_y)

func read_tilemap() -> String:
	var text: String = ""
	for y in range(LEVEL_HEIGHT):
		if y > 0:
			text += ";"
		for x in range(LEVEL_WIDTH):
			text += tile_char(x, y)
	return text

func tile_char(x: int, y: int) -> String:
	var data: TileData = ground.get_cell_tile_data(Vector2i(x, y))
	if data == null:
		return "."
	var kind: String = data.get_custom_data("kind")
	if kind == "":
		return "."
	return kind

func _process(delta: float) -> void:
	# Espace : sauter
	if Input.is_action_just_pressed("jump") and is_on_ground():
		jump_left = JUMP_HEIGHT
	step_timer += delta
	if step_timer >= STEP_TIME:
		step_timer -= STEP_TIME
		do_step()
	var speed: float = TILE_SIZE / STEP_TIME
	player.position = player.position.move_toward(cell_to_position(player_x, player_y), speed * delta)

func do_step() -> void:
	# Q : gauche, D : droite
	if Input.is_action_pressed("move_left") and can_walk(player_x - 1, player_y):
		player_x -= 1
	elif Input.is_action_pressed("move_right") and can_walk(player_x + 1, player_y):
		player_x += 1
	if jump_left > 0:
		if can_walk(player_x, player_y - 1):
			player_y -= 1
			jump_left -= 1
		else:
			jump_left = 0
	elif not is_on_ground():
		player_y += 1

func is_on_ground() -> bool:
	return not can_walk(player_x, player_y + 1)

func can_walk(x: int, y: int) -> bool:
	return level.get_tile(x, y) != "#"

func cell_to_position(x: int, y: int) -> Vector2:
	return Vector2(x, y) * TILE_SIZE + Vector2(HALF_TILE, HALF_TILE)
