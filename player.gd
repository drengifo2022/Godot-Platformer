extends CharacterBody2D

const MAX_SPEED = 400.0
const ACCELERATION = 800.0
const JUMP_VELOCITY = -400.0
const WALL_JUMP_PUSH = 400.0
const WALL_JUMP_LOCK_TIME = 0.15

const MINI_HEIGHT := 40.0
const BIG_HEIGHT := 64.0
const MINI_SPRITE_Y := -14.0
const BIG_SPRITE_Y := -14.0
const BIG_WIDTH := 32.0

const INVULNERABLE_TIME := 1.5

var invulnerable := false

@export var big_frames: SpriteFrames  # assign big_frames.tres in the Inspector
@export var mini_frames: SpriteFrames
var is_big := false
@onready var collision: CollisionShape2D = $CollisionShape2D

var wall_jump_timer := 0.0
var coins := 0
@onready var coin_label: Label = $"../HUD/CoinLabel"
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	sprite.sprite_frames = mini_frames

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	# Count down the input lock.
	wall_jump_timer = maxf(wall_jump_timer - delta, 0.0)

	# Handle jump and wall jump
	if Input.is_action_just_pressed("ui_accept"):
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
		elif is_on_wall_only():
			velocity.y = JUMP_VELOCITY
			# The wall normal points away from the wall.
			velocity.x = get_wall_normal().x * WALL_JUMP_PUSH
			wall_jump_timer = WALL_JUMP_LOCK_TIME

	if wall_jump_timer == 0.0:
		var direction := Input.get_axis("ui_left", "ui_right")
		if direction:
			# When turning around, drop the old momentum so you don't slide.
			if velocity.x * direction < 0:
				velocity.x = 0.0
			# Build up speed gradually.
			velocity.x = move_toward(velocity.x, direction * MAX_SPEED, ACCELERATION * delta)
		else:
			# Stop immediately.
			velocity.x = 0.0

# Face the direction you're moving.
	if velocity.x != 0:
		sprite.flip_h = velocity.x > 0

	# Pick the animation.
	if wall_jump_timer > 0.0:
		sprite.play("wall_jump")
	elif not is_on_floor():
		if velocity.y < 0:
			sprite.play("jump")
		else:
			sprite.play("fall")
	elif velocity.x != 0:
		sprite.play("walk")
	else:
		sprite.play("idle")
	
	move_and_slide()
	
func grow() -> void:
	if is_big:
		return
	is_big = true
	_apply_size(BIG_HEIGHT, BIG_SPRITE_Y, big_frames)


func shrink() -> void:
	if not is_big:
		return
	is_big = false
	_apply_size(MINI_HEIGHT, MINI_SPRITE_Y, mini_frames)


func _apply_size(height: float, sprite_y: float, frames: SpriteFrames) -> void:
	sprite.sprite_frames = frames
	sprite.position.y = sprite_y

	var shape := RectangleShape2D.new()
	shape.size = Vector2(BIG_WIDTH, height)
	collision.shape = shape
	# Keep the bottom edge in the same place so the feet don't move.
	collision.position.y = (MINI_HEIGHT - height) / 2.0

func add_coin() -> void:
	coins += 1
	coin_label.text = "Coins: %d" % coins
	
func die() -> void:
	if invulnerable:
		return
	if is_big:
		shrink.call_deferred()
		_start_invulnerability()
	else:
		get_tree().reload_current_scene.call_deferred()


func _start_invulnerability() -> void:
	invulnerable = true

	# Flash red: 6 blinks spread across the whole invulnerable time.
	var tween := create_tween()
	for i in 6:
		tween.tween_property(sprite, "modulate", Color(1, 0.3, 0.3), INVULNERABLE_TIME / 12.0)
		tween.tween_property(sprite, "modulate", Color.WHITE, INVULNERABLE_TIME / 12.0)

	await tween.finished
	sprite.modulate = Color.WHITE
	invulnerable = false
