extends Camera2D

@onready var player: Node2D = $"../player_iteration_1"


func _physics_process(_delta: float) -> void:
	# Size of the area the camera can see, in game pixels.
	var view_size := get_viewport_rect().size / zoom
	var half := view_size / 2.0
	# How far the player is from the center of the view.
	var distance := player.global_position - global_position

	# Right and left
	if distance.x > half.x:
		global_position.x += view_size.x
	elif distance.x < -half.x:
		global_position.x -= view_size.x

	# Down and up (positive Y is down)
	if distance.y > half.y:
		global_position.y += view_size.y
	elif distance.y < -half.y:
		global_position.y -= view_size.y
