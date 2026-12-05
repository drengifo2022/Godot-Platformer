extends Area2D

const SPEED := 500.0
const LIFETIME := 2.0

var direction := 1.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	# Disappear after a while if nothing is hit.
	await get_tree().create_timer(LIFETIME).timeout
	queue_free()


func _physics_process(delta: float) -> void:
	position.x += direction * SPEED * delta


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("hit"):
		body.hit()        # An enemy.
		queue_free()
	elif body is StaticBody2D or body is AnimatableBody2D or body is TileMapLayer:
		queue_free()      # A wall, ground or platform.
