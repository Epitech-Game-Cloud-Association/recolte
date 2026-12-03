extends CharacterBody2D


const SPEED = 300.0
var sprite_half_size

func _ready() -> void:
	sprite_half_size = $BasketSprite.texture.get_size() * $BasketSprite.scale / 2.0
	var screen_size = get_viewport_rect().size
	position.x = screen_size.x / 2
	position.y = screen_size.y - sprite_half_size.y - 30

func _physics_process(delta: float) -> void:
	
	var dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	position += dir * SPEED * delta
	move_and_slide()
	
	var screen_size = get_viewport_rect().size
	position = position.clamp(sprite_half_size, screen_size - sprite_half_size)
