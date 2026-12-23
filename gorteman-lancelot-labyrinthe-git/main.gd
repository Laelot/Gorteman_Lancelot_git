extends Node2D

const LEVEL_WIDTH: int = 40
const LEVEL_HEIGHT: int = 12

@onready var ground: TileMapLayer = $Ground
@onready var player: Player = $Player

var level: Level

func _ready() -> void:
	level = Level.from_text(read_tilemap())
	for row in level.rows:
		print(row)
	var start: Vector2i = ground.local_to_map(player.position)
	print("Case du joueur : ", start.x, ",", start.y)
	player.setup(level, start.x, start.y)
	player.died.connect(_on_player_died)

func _on_player_died() -> void:
	print("Mort !")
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
