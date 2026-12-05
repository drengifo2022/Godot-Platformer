extends CharacterBody2D

const MAX_SPEED = 400.0
const ACCELERATION = 800.0
const JUMP_VELOCITY = -400.0
const WALL_JUMP_PUSH = 300.0
const WALL_JUMP_LOCK_TIME = 0.15
const PLAYER_HEIGHT = 40.0

const INVULNERABLE_TIME := 1.5

const FIREBALL := preload("res://fireball.tscn")
const SHOOT_COOLDOWN := 0.3

const MAX_HEALTH := 3

var health := MAX_HEALTH
@onready var health_label: Label = $"../HUD/HealthLabel"

var invulnerable := false

@export var big_frames: SpriteFrames  # assign big_frames.tres in the Inspector
@export var mini_frames: SpriteFrames
var is_big := false
@onready var color_rect: ColorRect = $ColorRect
@onready var collision: CollisionShape2D = $CollisionShape2D

var wall_jump_timer := 0.0
var coins := 0
@onready var coin_label: Label = $"../HUD/CoinLabel"

var facing := 1.0
var shoot_timer := 0.0

func _ready() -> void:
	_update_health_label()
	
func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	# Count down the input lock>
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

	if velocity.x != 0:
		facing = signf(velocity.x)
		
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
			
	shoot_timer = maxf(shoot_timer - delta, 0.0)
	if Input.is_action_just_pressed("shoot") and shoot_timer == 0.0:
		_shoot()
		
	move_and_slide()
	
func add_coin() -> void:
	coins += 1
	coin_label.text = "Coins: %d" % coins
	
func take_damage(amount: int = 1) -> void:
	if invulnerable:
		return
	health -= amount
	_update_health_label()
	if health <= 0:
		die()
	else:
		_start_invulnerability()
		
func heal(amount: int = 1) -> void:
	health = mini(health + amount, MAX_HEALTH)
	_update_health_label()


func die() -> void:
	get_tree().reload_current_scene.call_deferred()


func _update_health_label() -> void:
	health_label.text = "Health: %d" % health
	
func can_stomp(enemy_y: float) -> bool:
	var feet_y := global_position.y + PLAYER_HEIGHT / 2.0
	return velocity.y > 0.0 and feet_y < enemy_y


func bounce() -> void:
	velocity.y = JUMP_VELOCITY * 0.6

func _shoot() -> void:
	shoot_timer = SHOOT_COOLDOWN
	var fireball := FIREBALL.instantiate()
	fireball.direction = facing
	get_parent().add_child(fireball)
	fireball.global_position = global_position + Vector2(facing * 24.0, 0.0)

func _start_invulnerability() -> void:
	invulnerable = true

	# Flash red: 6 blinks spread across the whole invulnerable time.
	var original := color_rect.color
	var tween := create_tween()
	for i in 6:
		tween.tween_property(color_rect, "color", Color.WHITE, INVULNERABLE_TIME / 12.0)
		tween.tween_property(color_rect, "color", original, INVULNERABLE_TIME / 12.0)

	await tween.finished
	color_rect.color = original
	invulnerable = false
