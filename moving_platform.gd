extends AnimatableBody2D

@export var move_offset := Vector2(200, 0)   # how far it travels from its start
@export var duration := 2.0                  # seconds for one way
@export var pause := 0.5                     # wait at each end


func _ready() -> void:
	var start := position
	var tween := create_tween().set_loops()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position", start + move_offset, duration)
	tween.tween_interval(pause)
	tween.tween_property(self, "position", start, duration)
	tween.tween_interval(pause)
