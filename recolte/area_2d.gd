extends Area2D

@export var speed: Vector2 = Vector2(0, 300)

func _ready() -> void:
	al_pos()

func _process(delta: float) -> void:
	position += speed * delta
	if position.y >= get_viewport_rect().size.y:
		al_pos()

func al_pos() -> void:
	position.y = 0
	position.x = randf_range(0, get_viewport_rect().size.x)
