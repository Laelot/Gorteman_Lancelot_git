extends Node2D

const LEVEL_WIDTH: int = 40
const LEVEL_HEIGHT: int = 12
const KEYS_NEEDED: int = 5

@onready var keys: Array[Node2D] = [$Keys/Key1, $Keys/Key2, $Keys/Key3, $Keys/Key4, $Keys/Key5]

@onready var ground: TileMapLayer = $Ground
@onready var player: Player = $Player

var level: Level
var collected: int = 0

func _ready() -> void:
	level = Level.from_text(read_tilemap())
	print("Clés dans le tableau : ", keys.size())
	$HUD.update_keys(collected, KEYS_NEEDED)
	var start: Vector2i = ground.local_to_map(player.position)
	player.setup(level, start.x, start.y)
	player.died.connect(_on_player_died)
	player.moved.connect(_on_player_moved)

func _on_player_moved() -> void:
	for key in keys:
		var cell: Vector2i = ground.local_to_map(key.position)
		if cell.x == player.x and cell.y == player.y:
			keys.erase(key)
			key.queue_free()
			collected += 1
			$HUD.update_keys(collected, KEYS_NEEDED)
			break

func _on_player_died() -> void:
	get_tree().reload_current_scene()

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
