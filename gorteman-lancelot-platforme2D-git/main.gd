extends Node2D

enum GameState { PLAYING, GAME_OVER, VICTORY }

const TILE: int = 18
const LEVEL_WIDTH: int = 60
const LEVEL_HEIGHT: int = 12
const KEYS_NEEDED: int = 5
const FIRST_LEVEL: String = "res://main.tscn"

@export var next_level: String = ""
@export var first_column: int = 0

@onready var ground: TileMapLayer = $Ground
@onready var player: Player = $Player
@onready var keys: Array[Node2D] = [$Keys/Key1, $Keys/Key2, $Keys/Key3, $Keys/Key4, $Keys/Key5]
@onready var enemies: Array[Enemy] = [$Enemies/Walker, $Enemies/Walker2, $Enemies/Walker3, $Enemies/Flyer, $Enemies/Spikeball, $Enemies/Spikeball2]

var level: Level
var collected: int = 0
var state: GameState = GameState.PLAYING

func _ready() -> void:
	level = Level.from_text(read_tilemap())
	shift_level()
	$HUD.update_keys(collected, KEYS_NEEDED)
	var start: Vector2i = ground.local_to_map(player.position)
	player.setup(level, start.x, start.y)
	player.life_changed.connect($HUD.update_life)
	player.has_died.connect(_on_player_died)
	player.moved.connect(_on_player_moved)
	$HUD/GameOver/Replay.pressed.connect(_on_replay_pressed)

func shift_level() -> void:
	var offset: int = -first_column * TILE
	$Background.position.x += offset
	$Door.position.x += offset
	ground.position.x += offset
	player.position.x += offset
	for key in keys:
		key.position.x += offset
	for enemy in enemies:
		enemy.position.x += offset

func _process(_delta: float) -> void:
	if state == GameState.PLAYING:
		check_enemies()

func change_state(new_state: GameState) -> void:
	state = new_state
	match state:
		GameState.GAME_OVER:
			$HUD.show_game_over()
		GameState.VICTORY:
			player.can_play = false
			$HUD.show_victory()

func check_enemies() -> void:
	for enemy in enemies:
		if enemy.touches(player):
			player.take_damage(1)
			break

func _on_player_died() -> void:
	change_state(GameState.GAME_OVER)

func _on_replay_pressed() -> void:
	if state == GameState.VICTORY:
		get_tree().change_scene_to_file(FIRST_LEVEL)
	else:
		get_tree().reload_current_scene()

func _on_player_moved() -> void:
	check_keys()
	check_door()

func check_keys() -> void:
	for key in keys:
		if is_player_on(key):
			keys.erase(key)
			key.queue_free()
			collected += 1
			$HUD.update_keys(collected, KEYS_NEEDED)
			if collected == KEYS_NEEDED:
				$HUD.show_message("La porte est ouverte !")
				$Door.open()
			break

func check_door() -> void:
	if collected == KEYS_NEEDED and is_player_on($Door):
		if next_level == "":
			change_state(GameState.VICTORY)
		else:
			get_tree().change_scene_to_file(next_level)

func is_player_on(node: Node2D) -> bool:
	var cell: Vector2i = ground.local_to_map(node.position)
	return cell.x == player.x and cell.y == player.y

func read_tilemap() -> String:
	var text: String = ""
	for y in range(LEVEL_HEIGHT):
		if y > 0:
			text += ";"
		for x in range(LEVEL_WIDTH):
			text += tile_char(x + first_column, y)
	return text

func tile_char(x: int, y: int) -> String:
	var data: TileData = ground.get_cell_tile_data(Vector2i(x, y))
	if data == null:
		return "."
	var kind: String = data.get_custom_data("kind")
	kind = kind.strip_edges()
	if kind == "":
		return "."
	return kind[0]
