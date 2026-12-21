extends Node2D

const TILE_SIZE: int = 32
const LEVEL_1: String = "#########;#S..#..E#;#.#.###R#;#.#r....#;#########"

var level: Level


func _ready() -> void:
	level = Level.from_text(LEVEL_1)
	draw_level()
	print("Départ : ", level.start, " | Sortie : ", level.exit)


func draw_level() -> void:
	for y in range(level.rows.size()):
		for x in range(level.rows[y].length()):
			var tile := Label.new()
			tile.text = level.get_tile(x, y)
			tile.position = Vector2(x, y) * TILE_SIZE
			add_child(tile)
