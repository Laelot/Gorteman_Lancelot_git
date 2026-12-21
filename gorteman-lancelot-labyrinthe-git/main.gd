extends Node2D

const TILE_SIZE: int = 18
const STEP_TIME: float = 0.12
const JUMP_HEIGHT: int = 3
const LEVEL_1: String = "....................;....................;..........k.........;........#####.......;...k...........k....;..####......#####...;S.............^^...D;####################"

@export var ground_texture: Texture2D
@export var key_texture: Texture2D
@export var spikes_texture: Texture2D
@export var door_texture: Texture2D

@onready var tiles: Node2D = $Tiles
@onready var player: Sprite2D = $Player

var level: Level
var player_x: int = 0
var player_y: int = 0
var jump_left: int = 0
var step_timer: float = 0.0

func _ready() -> void:
	level = Level.from_text(LEVEL_1)
	draw_level()
	player_x = level.start_x
	player_y = level.start_y
	player.position = cell_to_position(player_x, player_y)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_accept") and is_on_ground():
		jump_left = JUMP_HEIGHT
	step_timer += delta
	if step_timer >= STEP_TIME:
		step_timer -= STEP_TIME
		do_step()
	var speed: float = TILE_SIZE / STEP_TIME
	player.position = player.position.move_toward(cell_to_position(player_x, player_y), speed * delta)

func do_step() -> void:
	if Input.is_action_pressed("ui_left") and can_walk(player_x - 1, player_y):
		player_x -= 1
	elif Input.is_action_pressed("ui_right") and can_walk(player_x + 1, player_y):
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
	return Vector2(x, y) * TILE_SIZE

func draw_level() -> void:
	for y in range(level.rows.size()):
		for x in range(level.rows[y].length()):
			var tile := level.get_tile(x, y)
			if tile == "." or tile == "S":
				continue
			var sprite := Sprite2D.new()
			match tile:
				"#":
					sprite.texture = ground_texture
				"k":
					sprite.texture = key_texture
				"^":
					sprite.texture = spikes_texture
				"D":
					sprite.texture = door_texture
			sprite.position = cell_to_position(x, y)
			tiles.add_child(sprite)
