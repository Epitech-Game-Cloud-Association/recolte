extends CharacterBody2D

@export var speed : float = 400.0

func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("ui_left", "ui_right")
	
	velocity.x = direction  * speed
	velocity.y = 0
	
	move_and_slide()
	position.x = clamp(position.x, 00.0, 1100.0)
