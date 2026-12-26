extends CanvasLayer

@onready var hearts: Array[Heart] = [$Heart1, $Heart2, $Heart3]

var is_game_over: bool = false

func _process(delta: float) -> void:
	if is_game_over:
		$GameOver.scale = $GameOver.scale.move_toward(Vector2(1, 1), 2.0 * delta)

func update_life(value: int) -> void:
	hearts[value].lose()

func update_keys(collected: int, total: int) -> void:
	$Label.text = "Clés : %s / %s" % [collected, total]

func show_message(message: String) -> void:
	$Label.text = message

func show_game_over() -> void:
	is_game_over = true
	$GameOver.scale = Vector2(0.1, 0.1)
	$GameOver.visible = true
