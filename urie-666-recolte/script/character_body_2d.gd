extends CharacterBody2D


@export var speed : float = 500

func _ready() -> void:
	position.y = get_viewport_rect().size.y - 20
	position.x = get_viewport_rect().size.x / 2

func _physics_process(delta: float) -> void :
	var direction := Input.get_axis("ui_left", "ui_right")
	position.x += direction * speed * delta

	var largeur_ecran := get_viewport_rect().size.x
	position.x = clamp(position.x, 50, largeur_ecran - 50)
