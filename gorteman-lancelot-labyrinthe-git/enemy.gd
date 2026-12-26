class_name Enemy
extends Sprite2D

const FRAME_TIME: float = 0.12
const HIT_SIZE: float = 14.0

@export var speed: float = 30.0
@export var distance: float = 54.0
@export var images: Array[Texture2D] = []

var side: int = 1
var travelled: float = 0.0
var index_image: int = 0
var time: float = 0.0

func _process(delta: float) -> void:
	move(delta)
	animate(delta)
	travelled += speed * delta
	if travelled >= distance:
		side = -side
		travelled = 0.0

func move(delta: float) -> void:
	position.x += speed * side * delta

func animate(delta: float) -> void:
	time += delta
	if time >= FRAME_TIME and images.size() > 0:
		time = 0.0
		index_image += 1
		if index_image >= images.size():
			index_image = 0
		texture = images[index_image]

func touches(player: Player) -> bool:
	var gap_x: float = position.x - player.position.x
	var gap_y: float = position.y - player.position.y
	var close_x: bool = gap_x > -HIT_SIZE and gap_x < HIT_SIZE
	var close_y: bool = gap_y > -HIT_SIZE and gap_y < HIT_SIZE
	return close_x and close_y
