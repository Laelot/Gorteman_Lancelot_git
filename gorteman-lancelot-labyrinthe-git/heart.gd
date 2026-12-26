class_name Heart
extends Sprite2D

const FRAME_TIME: float = 0.2

@export var images: Array[Texture2D] = []

var losing: bool = false
var index_image: int = 0
var time: float = 0.0

func lose() -> void:
	losing = true

func _process(delta: float) -> void:
	if losing and index_image < images.size() - 1:
		time += delta
		if time >= FRAME_TIME:
			time = 0.0
			index_image += 1
			texture = images[index_image]
