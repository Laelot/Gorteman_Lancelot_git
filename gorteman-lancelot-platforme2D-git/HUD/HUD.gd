extends CanvasLayer

@onready var hearts: Array[Heart] = [$Heart1, $Heart2, $Heart3]

var is_screen_open: bool = false

func _ready() -> void:
	$GameOver.visible = false

func _process(delta: float) -> void:
	if is_screen_open:
		$GameOver.scale = $GameOver.scale.move_toward(Vector2(1, 1), 2.0 * delta)

func update_life(value: int) -> void:
	hearts[value].lose()

func update_keys(collected: int, total: int) -> void:
	$Label.text = "Clés : %s / %s" % [collected, total]

func show_message(message: String) -> void:
	$Label.text = message

func show_game_over() -> void:
	show_screen("GAME OVER", "Rejouer")

func show_victory() -> void:
	show_screen("BRAVO !", "Recommencer")

func show_screen(title: String, button: String) -> void:
	$GameOver/Title.text = title
	$GameOver/Replay.text = button
	$GameOver.scale = Vector2(0.1, 0.1)
	$GameOver.visible = true
	is_screen_open = true
