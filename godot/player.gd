extends CharacterBody2D

@onready var player_animation: AnimatedSprite2D = $playerAnimation

const SPEED = 300.0
#const JUMP_VELOCITY = -400.0
var screen_size: Vector2


func _ready() -> void:
	screen_size = get_viewport_rect().size
	position.x = screen_size.x / 2.0

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	#if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		#velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	#var direction := Input.get_axis("ui_left", "ui_right")
	
	var direction = Vector2.ZERO
	
	if Input.is_action_pressed("move_left"):
		direction = -1
	
	if Input.is_action_pressed("move_right"):
		direction = 1
	
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	flip_sprite()
	animation()
	
	move_and_slide()
	position = position.clamp(Vector2.ZERO, screen_size)


func flip_sprite():
	if velocity.x < 0:
		player_animation.flip_h = true
	
	elif velocity.x > 0:
		player_animation.flip_h = false

func animation():
	if velocity == Vector2.ZERO && is_on_floor():
		player_animation.play("idle")
	
	elif velocity != Vector2.ZERO && is_on_floor():
		player_animation.play("run")
