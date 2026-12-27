class_name Level
extends RefCounted

var rows: Array[String] = []

static func from_text(text: String) -> Level:
	var level: Level = Level.new()
	for line in text.split(";"):
		level.rows.append(line)
	return level

func get_tile(x: int, y: int) -> String:
	if y < 0 or y >= rows.size():
		return "#"
	if x < 0 or x >= rows[y].length():
		return "#"
	return rows[y][x]
