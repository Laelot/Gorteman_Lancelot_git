class_name Level
extends RefCounted

var rows: Array[String] = []
var start_x: int = 0
var start_y: int = 0
var exit_x: int = 0
var exit_y: int = 0


static func from_text(text: String) -> Level:
	var level := Level.new()
	for line in text.split(";"):
		level.rows.append(line.strip_edges())
	for y in range(level.rows.size()):
		for x in range(level.rows[y].length()):
			match level.rows[y][x]:
				"S":
					level.start_x = x
					level.start_y = y
				"E":
					level.exit_x = x
					level.exit_y = y
	return level


func get_tile(x: int, y: int) -> String:
	if y < 0 or y >= rows.size():
		return "#"
	if x < 0 or x >= rows[y].length():
		return "#"
	return rows[y][x]
