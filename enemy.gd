extends CharacterBody2D

const SPEED := 100.0

var direction := 1.0   # -1 moves left, 1 moves right

@onready var edge_check: RayCast2D = $EdgeCheck


func _ready() -> void:
	$Hurtbox.body_entered.connect(_on_hurtbox_body_entered)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Turn around at a wall or at the end of the platform.
	if is_on_floor() and (is_on_wall() or not edge_check.is_colliding()):
		_turn()

	velocity.x = direction * SPEED
	move_and_slide()


func _turn() -> void:
	direction *= -1.0
	# Move the edge check to the side the enemy is now facing.
	edge_check.position.x = absf(edge_check.position.x) * direction


func _on_hurtbox_body_entered(body: Node2D) -> void:
	if not body.has_method("take_damage"):
		return

	if body.has_method("can_stomp") and body.can_stomp(global_position.y - 10.0):
		body.bounce()
		$Hurtbox.set_deferred("monitoring", false)  # No double hits.
		queue_free()
	else:
		body.take_damage()
		
func hit() -> void:
	queue_free()
