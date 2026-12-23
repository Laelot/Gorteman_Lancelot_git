extends CanvasLayer

func update_keys(collected: int, total: int) -> void:
	$Label.text = "Clés : %s / %s" % [collected, total]
