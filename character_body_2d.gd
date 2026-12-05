extends CharacterBody2D


const SPEED = 400.0
var sprite_half_size

func _ready() -> void:
	add_to_group("player")
	sprite_half_size = $BasketSprite.texture.get_size() * $BasketSprite.scale / 2.0
	var screen_size = get_viewport_rect().size
	position.x = screen_size.x / 2
	position.y = screen_size.y - sprite_half_size.y - 30

func _physics_process(delta: float) -> void:
	
	var dir := Input.get_axis("ui_left", "ui_right")
	position.x += dir * SPEED * delta
	move_and_slide()
	
	var screen_size = get_viewport_rect().size
	position = position.clamp(sprite_half_size, screen_size - sprite_half_size)
