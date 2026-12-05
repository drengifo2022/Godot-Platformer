extends Area2D

func _draw() -> void:
	draw_circle(Vector2.ZERO, 16.0, Color.YELLOW)

func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	# Only things that can collect coins (the player) count.
	if body.has_method("add_coin"):
		body.add_coin()
		queue_free()  # Remove the coin.
